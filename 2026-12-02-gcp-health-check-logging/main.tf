# Safe-by-default Cloud Load Balancing health check logging lab.
# All enable_* flags default to false so `terraform apply` creates zero resources
# unless the student explicitly opts in.

resource "google_compute_health_check" "global_http" {
  count = var.enable_global_health_check ? 1 : 0

  name                = "${var.name_prefix}-global-http"
  description         = "Lab global HTTP health check with configurable logging"
  check_interval_sec  = var.check_interval_sec
  timeout_sec         = var.timeout_sec
  healthy_threshold   = var.healthy_threshold
  unhealthy_threshold = var.unhealthy_threshold

  http_health_check {
    port         = var.http_port
    request_path = var.http_request_path
  }

  log_config {
    enable = var.enable_health_check_logging
  }
}

resource "google_compute_region_health_check" "regional_tcp" {
  count = var.enable_regional_health_check ? 1 : 0

  name                = "${var.name_prefix}-regional-tcp"
  region              = var.region
  description         = "Lab regional TCP health check with configurable logging"
  check_interval_sec  = var.check_interval_sec
  timeout_sec         = var.timeout_sec
  healthy_threshold   = var.healthy_threshold
  unhealthy_threshold = var.unhealthy_threshold

  tcp_health_check {
    port = var.tcp_port
  }

  log_config {
    enable = var.enable_health_check_logging
  }
}
