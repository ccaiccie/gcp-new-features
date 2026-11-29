# Safe-by-default Google Cloud Hybrid Connectivity NEG Lab
#
# By default, create_vpc, enable_hybrid_neg, and enable_load_balancer are all false.
# Running `terraform apply` with default values creates ZERO billable resources and
# does not require a live on-premises Cloud VPN or Cloud Interconnect circuit.

locals {
  vpc_self_link = var.create_vpc ? google_compute_network.hybrid_vpc[0].id : "projects/${var.project_id}/global/networks/${var.network_name}"
  deploy_lb     = var.enable_hybrid_neg && var.enable_load_balancer
}

# Optional VPC with GLOBAL dynamic routing mode (required for hybrid connectivity NEGs;
# regional dynamic routing and static routes are not supported).
resource "google_compute_network" "hybrid_vpc" {
  count                   = var.create_vpc ? 1 : 0
  name                    = var.network_name
  auto_create_subnetworks = false
  routing_mode            = "GLOBAL"
}

# Zonal Hybrid Connectivity Network Endpoint Group (NON_GCP_PRIVATE_IP_PORT)
resource "google_compute_network_endpoint_group" "hybrid_neg" {
  count                 = var.enable_hybrid_neg ? 1 : 0
  name                  = var.hybrid_neg_name
  network               = local.vpc_self_link
  zone                  = var.zone
  default_port          = var.default_port
  network_endpoint_type = "NON_GCP_PRIVATE_IP_PORT"
}

# Individual non-GCP IP:port endpoints (no `instance` attribute because targets are outside GCP)
resource "google_compute_network_endpoint" "hybrid_endpoints" {
  for_each               = var.enable_hybrid_neg ? var.hybrid_endpoints : {}
  network_endpoint_group = google_compute_network_endpoint_group.hybrid_neg[0].name
  zone                   = var.zone
  ip_address             = each.value.ip_address
  port                   = each.value.port
}

# Centralized HTTP health check for Global External Application Load Balancer.
# Remember: Cloud Router must advertise 35.191.0.0/16 and 130.211.0.0/22 to on-premises,
# and on-premises firewalls must allow ingress from those ranges to your endpoints.
resource "google_compute_health_check" "hybrid_http_hc" {
  count               = local.deploy_lb ? 1 : 0
  name                = "${var.hybrid_neg_name}-hc"
  check_interval_sec  = 15
  timeout_sec         = 5
  healthy_threshold   = 2
  unhealthy_threshold = 3

  http_health_check {
    port_specification = "USE_SERVING_PORT"
    request_path       = "/"
  }
}

# Global External Application Load Balancer Backend Service (EXTERNAL_MANAGED + RATE)
resource "google_compute_backend_service" "hybrid_backend" {
  count                 = local.deploy_lb ? 1 : 0
  name                  = "${var.hybrid_neg_name}-backend"
  protocol              = "HTTP"
  load_balancing_scheme = "EXTERNAL_MANAGED"
  timeout_sec           = 30
  health_checks         = [google_compute_health_check.hybrid_http_hc[0].id]

  backend {
    group                 = google_compute_network_endpoint_group.hybrid_neg[0].id
    balancing_mode        = "RATE"
    max_rate_per_endpoint = var.max_rate_per_endpoint
    capacity_scaler       = 1.0
  }
}

resource "google_compute_url_map" "hybrid_url_map" {
  count           = local.deploy_lb ? 1 : 0
  name            = "${var.hybrid_neg_name}-url-map"
  default_service = google_compute_backend_service.hybrid_backend[0].id
}

resource "google_compute_target_http_proxy" "hybrid_http_proxy" {
  count   = local.deploy_lb ? 1 : 0
  name    = "${var.hybrid_neg_name}-http-proxy"
  url_map = google_compute_url_map.hybrid_url_map[0].id
}

# Billable resource when enabled: Global forwarding rule
resource "google_compute_global_forwarding_rule" "hybrid_forwarding_rule" {
  count                 = local.deploy_lb ? 1 : 0
  name                  = "${var.hybrid_neg_name}-http-rule"
  load_balancing_scheme = "EXTERNAL_MANAGED"
  ip_protocol           = "TCP"
  port_range            = "80"
  target                = google_compute_target_http_proxy.hybrid_http_proxy[0].id
}
