locals {
  create_global_neg = var.enable_global_internet_neg
  create_global_lb  = var.enable_global_internet_neg && var.enable_global_lb_frontend
}

# -----------------------------------------------------------------------------
# Global Internet NEG (INTERNET_FQDN_PORT)
# Official docs: 1 endpoint per global Internet NEG, 1 Internet NEG per backend
# service, Premium tier only, no health checks on GFE-based load balancers.
# -----------------------------------------------------------------------------

resource "google_compute_global_network_endpoint_group" "external_origin" {
  count                 = local.create_global_neg ? 1 : 0
  name                  = "${var.name_prefix}-global-neg"
  network_endpoint_type = "INTERNET_FQDN_PORT"
  default_port          = var.external_backend_port
}

resource "google_compute_global_network_endpoint" "external_origin_endpoint" {
  count                         = local.create_global_neg ? 1 : 0
  global_network_endpoint_group = google_compute_global_network_endpoint_group.external_origin[0].name
  fqdn                          = var.external_backend_fqdn
  port                          = var.external_backend_port
}

# -----------------------------------------------------------------------------
# Optional Global External / Classic Application Load Balancer Components
# Note: Backend service with a global Internet NEG cannot reference a health
# check and cannot mix other backend types (e.g., zonal NEGs or instance groups).
# -----------------------------------------------------------------------------

resource "google_compute_global_address" "lb_ip" {
  count      = local.create_global_lb ? 1 : 0
  name       = "${var.name_prefix}-global-ip"
  ip_version = "IPV4"
}

resource "google_compute_backend_service" "external_backend" {
  count                 = local.create_global_lb ? 1 : 0
  name                  = "${var.name_prefix}-backend-svc"
  protocol              = var.backend_protocol
  load_balancing_scheme = var.load_balancing_scheme
  enable_cdn            = var.enable_cdn

  custom_request_headers = var.enable_custom_request_header ? [
    "Host: ${var.custom_host_header}"
  ] : []

  backend {
    group = google_compute_global_network_endpoint_group.external_origin[0].id
  }
}

resource "google_compute_url_map" "lb_url_map" {
  count           = local.create_global_lb ? 1 : 0
  name            = "${var.name_prefix}-url-map"
  default_service = google_compute_backend_service.external_backend[0].id
}

# HTTP target proxy shown for simple lab validation without requiring a custom
# domain and Google-managed SSL certificate. For real HTTPS frontends, attach a
# certificate map or Google-managed SSL certificate to a target_https_proxy.
resource "google_compute_target_http_proxy" "lb_http_proxy" {
  count   = local.create_global_lb ? 1 : 0
  name    = "${var.name_prefix}-http-proxy"
  url_map = google_compute_url_map.lb_url_map[0].id
}

resource "google_compute_global_forwarding_rule" "lb_forwarding_rule" {
  count                 = local.create_global_lb ? 1 : 0
  name                  = "${var.name_prefix}-http-fwd-rule"
  ip_address            = google_compute_global_address.lb_ip[0].id
  ip_protocol           = "TCP"
  port_range            = "80"
  load_balancing_scheme = var.load_balancing_scheme
  target                = google_compute_target_http_proxy.lb_http_proxy[0].id
}

# -----------------------------------------------------------------------------
# Optional Regional Internet NEG (INTERNET_FQDN_PORT)
# Official docs: Regional Internet NEGs are powered by managed Envoy proxies,
# require a port per endpoint, support up to 256 endpoints per NEG, and up to
# 50 NEGs per regional backend service.
# -----------------------------------------------------------------------------

resource "google_compute_region_network_endpoint_group" "regional_external_origin" {
  count                 = var.enable_regional_internet_neg ? 1 : 0
  name                  = "${var.name_prefix}-regional-neg"
  region                = var.region
  network_endpoint_type = "INTERNET_FQDN_PORT"
}

resource "google_compute_region_network_endpoint" "regional_external_origin_endpoint" {
  count                         = var.enable_regional_internet_neg ? 1 : 0
  region                        = var.region
  region_network_endpoint_group = google_compute_region_network_endpoint_group.regional_external_origin[0].name
  fqdn                          = var.external_backend_fqdn
  port                          = var.external_backend_port
}
