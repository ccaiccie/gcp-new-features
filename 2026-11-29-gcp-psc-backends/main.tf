# Safe-by-default Terraform lab for Google Cloud Private Service Connect backends.
# With default variables (enable_psc_backend = false, enable_load_balancer = false),
# terraform apply creates ZERO billable load balancer or PSC backend resources.

locals {
  create_neg = var.enable_psc_backend && var.psc_target_service != ""
  create_lb  = var.enable_load_balancer && local.create_neg && var.ssl_certificate_self_link != ""
}

# 1. Regional Private Service Connect NEG (consumes one /32 IP from the consumer subnet)
resource "google_compute_region_network_endpoint_group" "psc_neg" {
  count                 = local.create_neg ? 1 : 0
  name                  = "${var.name_prefix}-neg"
  region                = var.region
  network_endpoint_type = "PRIVATE_SERVICE_CONNECT"
  psc_target_service    = var.psc_target_service
  network               = var.network_self_link
  subnetwork            = var.subnetwork_self_link

  dynamic "psc_data" {
    for_each = var.producer_port != "" ? [var.producer_port] : []
    content {
      producer_port = psc_data.value
    }
  }
}

# 2. Global External IPv4 Address (Premium Tier)
resource "google_compute_global_address" "lb_ip" {
  count      = local.create_lb ? 1 : 0
  name       = "${var.name_prefix}-ip"
  ip_version = "IPV4"
}

# 3. Global Backend Service (EXTERNAL_MANAGED)
# Note: Official GCP docs specify that backend services with PSC NEGs do NOT support
# health checks or session affinity, and cannot mix PSC NEGs with other NEG types.
resource "google_compute_backend_service" "psc_backend_service" {
  count                 = local.create_lb ? 1 : 0
  name                  = "${var.name_prefix}-bs"
  load_balancing_scheme = "EXTERNAL_MANAGED"
  protocol              = var.backend_protocol
  security_policy       = var.cloud_armor_security_policy

  backend {
    group = google_compute_region_network_endpoint_group.psc_neg[0].id
  }
}

# 4. Global URL Map
resource "google_compute_url_map" "psc_url_map" {
  count           = local.create_lb ? 1 : 0
  name            = "${var.name_prefix}-url-map"
  default_service = google_compute_backend_service.psc_backend_service[0].id
}

# 5. Global Target HTTPS Proxy
resource "google_compute_target_https_proxy" "psc_https_proxy" {
  count            = local.create_lb ? 1 : 0
  name             = "${var.name_prefix}-https-proxy"
  url_map          = google_compute_url_map.psc_url_map[0].id
  ssl_certificates = [var.ssl_certificate_self_link]
  ssl_policy       = var.ssl_policy_self_link
}

# 6. Global Forwarding Rule (EXTERNAL_MANAGED, PREMIUM tier, port 443)
resource "google_compute_global_forwarding_rule" "psc_forwarding_rule" {
  count                 = local.create_lb ? 1 : 0
  name                  = "${var.name_prefix}-fr"
  load_balancing_scheme = "EXTERNAL_MANAGED"
  network_tier          = "PREMIUM"
  ip_address            = google_compute_global_address.lb_ip[0].id
  target                = google_compute_target_https_proxy.psc_https_proxy[0].id
  port_range            = "443"
}
