# -----------------------------------------------------------------------------
# Free networking foundation (created even when create_billable_lb_and_policy = false)
# -----------------------------------------------------------------------------

resource "google_compute_network" "lab_vpc" {
  name                    = "${var.name_prefix}-vpc"
  auto_create_subnetworks = false
}

resource "google_compute_subnetwork" "lab_subnet" {
  name          = "${var.name_prefix}-subnet"
  region        = var.region
  network       = google_compute_network.lab_vpc.id
  ip_cidr_range = "10.20.0.0/24"
}

resource "google_compute_firewall" "allow_lb_health_checks" {
  name    = "${var.name_prefix}-allow-hc"
  network = google_compute_network.lab_vpc.id

  allow {
    protocol = "tcp"
    ports    = ["80"]
  }

  # Google Cloud load balancer and health check probe ranges
  source_ranges = ["130.211.0.0/22", "35.191.0.0/16"]
  target_tags   = ["${var.name_prefix}-web"]
}

# -----------------------------------------------------------------------------
# Billable resources (OPT-IN ONLY: create_billable_lb_and_policy = true)
# COST WARNING: The backend VM, Global External Application Load Balancer, and
# Cloud Armor security policy incur Google Cloud charges until destroyed.
# -----------------------------------------------------------------------------

resource "google_compute_security_policy" "rate_limit_policy" {
  count       = var.create_billable_lb_and_policy ? 1 : 0
  name        = "${var.name_prefix}-policy"
  description = "Cloud Armor backend security policy with a rate-limiting throttle rule"
  type        = "CLOUD_ARMOR"

  rule {
    action      = "throttle"
    priority    = 1000
    preview     = var.rule_preview_mode
    description = "Throttle per client IP in preview mode before enforcing"

    match {
      versioned_expr = "SRC_IPS_V1"
      config {
        src_ip_ranges = ["*"]
      }
    }

    rate_limit_options {
      conform_action = "allow"
      exceed_action  = "deny(429)"
      enforce_on_key = "IP"

      rate_limit_threshold {
        count        = var.rate_limit_count
        interval_sec = var.rate_limit_interval_sec
      }
    }
  }

  rule {
    action      = "allow"
    priority    = 2147483647
    description = "Default allow rule"

    match {
      versioned_expr = "SRC_IPS_V1"
      config {
        src_ip_ranges = ["*"]
      }
    }
  }
}

resource "google_compute_instance_template" "web" {
  count        = var.create_billable_lb_and_policy ? 1 : 0
  name_prefix  = "${var.name_prefix}-tpl-"
  machine_type = "e2-micro"
  tags         = ["${var.name_prefix}-web"]

  disk {
    source_image = "projects/debian-cloud/global/images/family/debian-12"
    auto_delete  = true
    boot         = true
  }

  network_interface {
    subnetwork = google_compute_subnetwork.lab_subnet.id
    access_config {}
  }

  metadata_startup_script = <<-EOT
    #!/bin/bash
    apt-get update -y
    apt-get install -y nginx
    echo "Cloud Armor Rate Limiting Lab Backend" > /var/www/html/index.html
    systemctl enable --now nginx
  EOT

  lifecycle {
    create_before_destroy = true
  }
}

resource "google_compute_instance_group_manager" "web" {
  count              = var.create_billable_lb_and_policy ? 1 : 0
  name               = "${var.name_prefix}-mig"
  base_instance_name = "${var.name_prefix}-web"
  zone               = var.zone
  target_size        = 1

  version {
    instance_template = google_compute_instance_template.web[0].id
  }

  named_port {
    name = "http"
    port = 80
  }
}

resource "google_compute_health_check" "http" {
  count = var.create_billable_lb_and_policy ? 1 : 0
  name  = "${var.name_prefix}-hc"

  http_health_check {
    port = 80
  }
}

resource "google_compute_backend_service" "web" {
  count                 = var.create_billable_lb_and_policy ? 1 : 0
  name                  = "${var.name_prefix}-backend"
  protocol              = "HTTP"
  port_name             = "http"
  load_balancing_scheme = "EXTERNAL_MANAGED"
  timeout_sec           = 30

  health_checks = [google_compute_health_check.http[0].id]

  backend {
    group = google_compute_instance_group_manager.web[0].instance_group
  }

  security_policy = google_compute_security_policy.rate_limit_policy[0].id

  # Backend logging is disabled by default; enable with sample_rate = 1.0 to see every Cloud Armor evaluation
  log_config {
    enable      = true
    sample_rate = 1.0
  }
}

resource "google_compute_url_map" "web" {
  count           = var.create_billable_lb_and_policy ? 1 : 0
  name            = "${var.name_prefix}-urlmap"
  default_service = google_compute_backend_service.web[0].id
}

resource "google_compute_target_http_proxy" "web" {
  count   = var.create_billable_lb_and_policy ? 1 : 0
  name    = "${var.name_prefix}-proxy"
  url_map = google_compute_url_map.web[0].id
}

resource "google_compute_global_address" "lb_ip" {
  count = var.create_billable_lb_and_policy ? 1 : 0
  name  = "${var.name_prefix}-ip"
}

resource "google_compute_global_forwarding_rule" "http" {
  count                 = var.create_billable_lb_and_policy ? 1 : 0
  name                  = "${var.name_prefix}-fr"
  ip_protocol           = "TCP"
  load_balancing_scheme = "EXTERNAL_MANAGED"
  port_range            = "80"
  target                = google_compute_target_http_proxy.web[0].id
  ip_address            = google_compute_global_address.lb_ip[0].id
}
