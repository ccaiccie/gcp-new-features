# Safe-by-default Google Cloud Serverless NEG + External Application Load Balancer lab.
# Every resource is gated behind an enable_* variable that defaults to false.
# Running terraform plan or terraform apply with default values creates ZERO resources.

locals {
  create_primary_neg   = var.enable_serverless_neg
  create_secondary_neg = var.enable_serverless_neg && var.enable_multi_region
  create_backend       = var.enable_backend_service && var.enable_serverless_neg
  create_frontend      = var.enable_url_map_and_frontend && local.create_backend && var.enable_static_ip && var.enable_ssl_certificate

  serverless_negs = concat(
    local.create_primary_neg ? [google_compute_region_network_endpoint_group.primary[0].id] : [],
    local.create_secondary_neg ? [google_compute_region_network_endpoint_group.secondary[0].id] : []
  )
}

# 1. Global static external IPv4 address (Premium tier required for multi-region serverless NEGs)
resource "google_compute_global_address" "lb_ip" {
  count        = var.enable_static_ip ? 1 : 0
  name         = "${var.name_prefix}-ip"
  ip_version   = "IPV4"
  address_type = "EXTERNAL"
}

# 2. Primary regional Serverless NEG (must be in same project and region as the Cloud Run service)
resource "google_compute_region_network_endpoint_group" "primary" {
  count                 = local.create_primary_neg ? 1 : 0
  name                  = "${var.name_prefix}-neg-${var.primary_region}"
  region                = var.primary_region
  network_endpoint_type = "SERVERLESS"

  cloud_run {
    service  = var.use_url_mask ? null : var.cloud_run_service_name
    url_mask = var.use_url_mask ? var.url_mask : null
  }
}

# 3. Optional secondary regional Serverless NEG for multi-region Cloud Run routing
resource "google_compute_region_network_endpoint_group" "secondary" {
  count                 = local.create_secondary_neg ? 1 : 0
  name                  = "${var.name_prefix}-neg-${var.secondary_region}"
  region                = var.secondary_region
  network_endpoint_type = "SERVERLESS"

  cloud_run {
    service  = var.use_url_mask ? null : var.cloud_run_service_name
    url_mask = var.use_url_mask ? var.url_mask : null
  }
}

# 4. Global backend service (no health checks, no custom timeout_sec, no balancing_mode)
resource "google_compute_backend_service" "serverless_backend" {
  count                 = local.create_backend ? 1 : 0
  name                  = "${var.name_prefix}-backend"
  load_balancing_scheme = "EXTERNAL_MANAGED"
  protocol              = "HTTP"
  enable_cdn            = var.enable_cdn

  custom_request_headers = [
    "X-Client-Region:{client_region}",
    "X-Client-City:{client_city}"
  ]

  dynamic "backend" {
    for_each = local.serverless_negs
    content {
      group = backend.value
    }
  }

  dynamic "outlier_detection" {
    for_each = var.enable_outlier_detection ? [1] : []
    content {
      consecutive_gateway_failure = 5
      base_ejection_time {
        seconds = 180
      }
      interval {
        seconds = 10
      }
      max_ejection_percent = 50
    }
  }

  log_config {
    enable      = true
    sample_rate = 1.0
  }
}

# 5. Google-managed SSL certificate (classic Compute Engine SSL certificate resource)
resource "google_compute_managed_ssl_certificate" "lb_cert" {
  count = var.enable_ssl_certificate ? 1 : 0
  name  = "${var.name_prefix}-cert"

  managed {
    domains = [var.domain_name]
  }
}

# 6. URL map routing incoming requests to the serverless backend service
resource "google_compute_url_map" "lb_url_map" {
  count           = local.create_frontend ? 1 : 0
  name            = "${var.name_prefix}-url-map"
  default_service = google_compute_backend_service.serverless_backend[0].id
}

# 7. Target HTTPS proxy holding the SSL certificate and pointing to the URL map
resource "google_compute_target_https_proxy" "lb_https_proxy" {
  count            = local.create_frontend ? 1 : 0
  name             = "${var.name_prefix}-https-proxy"
  url_map          = google_compute_url_map.lb_url_map[0].id
  ssl_certificates = [google_compute_managed_ssl_certificate.lb_cert[0].id]
}

# 8. Global forwarding rule binding the static IPv4 address on port 443 to the target proxy
resource "google_compute_global_forwarding_rule" "lb_https_rule" {
  count                 = local.create_frontend ? 1 : 0
  name                  = "${var.name_prefix}-https-rule"
  load_balancing_scheme = "EXTERNAL_MANAGED"
  ip_protocol           = "TCP"
  port_range            = "443"
  ip_address            = google_compute_global_address.lb_ip[0].id
  target                = google_compute_target_https_proxy.lb_https_proxy[0].id
}
