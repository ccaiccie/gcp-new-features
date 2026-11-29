locals {
  create_lb          = var.enable_load_balancer
  create_traffic_ext = var.enable_load_balancer && var.enable_service_extension
  create_route_ext   = var.enable_load_balancer && var.enable_route_extension
  create_authz_ext   = var.enable_load_balancer && var.enable_authz_extension
  create_any_ext     = local.create_traffic_ext || local.create_route_ext || local.create_authz_ext

  effective_callout_service = (
    var.callout_backend_service_self_link != ""
    ? var.callout_backend_service_self_link
    : try(google_compute_region_backend_service.callout[0].self_link, "")
  )
}

# ---------------------------------------------------------------------------
# Regional Internal Application Load Balancer (opt-in via enable_load_balancer)
# ---------------------------------------------------------------------------

resource "google_compute_network" "lab" {
  count                   = local.create_lb ? 1 : 0
  name                    = "${var.prefix}-vpc"
  auto_create_subnetworks = false
}

resource "google_compute_subnetwork" "proxy_only" {
  count         = local.create_lb ? 1 : 0
  name          = "${var.prefix}-proxy-subnet"
  ip_cidr_range = "10.10.0.0/24"
  region        = var.region
  purpose       = "REGIONAL_MANAGED_PROXY"
  role          = "ACTIVE"
  network       = google_compute_network.lab[0].id
}

resource "google_compute_subnetwork" "backend" {
  count         = local.create_lb ? 1 : 0
  name          = "${var.prefix}-backend-subnet"
  ip_cidr_range = "10.10.1.0/24"
  region        = var.region
  network       = google_compute_network.lab[0].id

  depends_on = [google_compute_subnetwork.proxy_only]
}

resource "google_compute_region_health_check" "app" {
  count  = local.create_lb ? 1 : 0
  name   = "${var.prefix}-app-hc"
  region = var.region

  http_health_check {
    port = 80
  }
}

resource "google_compute_region_backend_service" "app" {
  count                 = local.create_lb ? 1 : 0
  name                  = "${var.prefix}-app-backend"
  region                = var.region
  protocol              = "HTTP"
  load_balancing_scheme = "INTERNAL_MANAGED"
  timeout_sec           = 10
  health_checks         = [google_compute_region_health_check.app[0].id]
}

resource "google_compute_region_url_map" "lab" {
  count           = local.create_lb ? 1 : 0
  name            = "${var.prefix}-url-map"
  region          = var.region
  default_service = google_compute_region_backend_service.app[0].id
}

resource "google_compute_region_target_http_proxy" "lab" {
  count   = local.create_lb ? 1 : 0
  name    = "${var.prefix}-http-proxy"
  region  = var.region
  url_map = google_compute_region_url_map.lab[0].id
}

resource "google_compute_forwarding_rule" "lab" {
  count                 = local.create_lb ? 1 : 0
  name                  = "${var.prefix}-fr"
  region                = var.region
  ip_protocol           = "TCP"
  load_balancing_scheme = "INTERNAL_MANAGED"
  port_range            = "80"
  target                = google_compute_region_target_http_proxy.lab[0].id
  network               = google_compute_network.lab[0].id
  subnetwork            = google_compute_subnetwork.backend[0].id
  network_tier          = "PREMIUM"

  depends_on = [google_compute_subnetwork.proxy_only]
}

# Same-project HTTP2 callout backend service placeholder (no VMs created by default)
resource "google_compute_region_health_check" "callout" {
  count  = (local.create_any_ext && var.callout_backend_service_self_link == "") ? 1 : 0
  name   = "${var.prefix}-callout-hc"
  region = var.region

  http_health_check {
    port = 80
  }
}

resource "google_compute_region_backend_service" "callout" {
  count                 = (local.create_any_ext && var.callout_backend_service_self_link == "") ? 1 : 0
  name                  = "${var.prefix}-callout-backend"
  region                = var.region
  protocol              = "HTTP2"
  port_name             = "grpc"
  load_balancing_scheme = "INTERNAL_MANAGED"
  timeout_sec           = 10
  health_checks         = [google_compute_region_health_check.callout[0].id]
}

# ---------------------------------------------------------------------------
# Service Extensions (opt-in via enable_service_extension / route / authz)
# Same-project rule: callout backend service must be in the same project as
# the forwarding rule. One route, one traffic, one authz per forwarding rule.
# ---------------------------------------------------------------------------

resource "google_network_services_lb_traffic_extension" "lab" {
  count                 = local.create_traffic_ext ? 1 : 0
  name                  = "${var.prefix}-traffic-ext"
  description           = "Lab traffic extension on regional internal Application Load Balancer"
  location              = var.region
  load_balancing_scheme = "INTERNAL_MANAGED"
  forwarding_rules      = [google_compute_forwarding_rule.lab[0].self_link]

  extension_chains {
    name = "chain1"

    match_condition {
      cel_expression = "request.path.startsWith('/api')"
    }

    extensions {
      name               = "traffic-callout-1"
      authority          = var.callout_authority
      service            = local.effective_callout_service
      timeout            = var.callout_timeout
      fail_open          = var.fail_open
      supported_events   = ["REQUEST_HEADERS", "RESPONSE_HEADERS"]
      forward_headers    = ["x-request-id"]
      forward_attributes = ["request.host", "request.path"]
    }
  }
}

resource "google_network_services_lb_route_extension" "lab" {
  count                 = local.create_route_ext ? 1 : 0
  name                  = "${var.prefix}-route-ext"
  description           = "Lab route extension on regional internal Application Load Balancer"
  location              = var.region
  load_balancing_scheme = "INTERNAL_MANAGED"
  forwarding_rules      = [google_compute_forwarding_rule.lab[0].self_link]

  extension_chains {
    name = "route-chain1"

    match_condition {
      cel_expression = "request.path.startsWith('/route-test')"
    }

    extensions {
      name               = "route-callout-1"
      authority          = var.callout_authority
      service            = local.effective_callout_service
      timeout            = var.callout_timeout
      fail_open          = var.fail_open
      forward_headers    = ["x-tenant-id"]
      forward_attributes = ["request.host", "request.path"]
    }
  }
}

resource "google_network_services_authz_extension" "lab" {
  count                 = local.create_authz_ext ? 1 : 0
  name                  = "${var.prefix}-authz-ext"
  description           = "Lab authorization extension delegating decisions to a custom engine"
  location              = var.region
  load_balancing_scheme = "INTERNAL_MANAGED"
  authority             = var.callout_authority
  service               = local.effective_callout_service
  timeout               = var.callout_timeout
  fail_open             = var.fail_open
  wire_format           = var.authz_wire_format
  forward_headers       = ["Authorization"]
}
