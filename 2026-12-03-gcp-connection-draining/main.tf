locals {
  create_network         = var.enable_network
  create_instance_group  = var.enable_network && var.enable_instance_group
  create_backend_service = var.enable_backend_service

  effective_draining_timeout_sec = var.enable_connection_draining ? var.connection_draining_timeout_sec : 0
}

resource "google_compute_network" "lab" {
  count                   = local.create_network ? 1 : 0
  name                    = "${var.name_prefix}-vpc"
  auto_create_subnetworks = false
}

resource "google_compute_subnetwork" "lab" {
  count         = local.create_network ? 1 : 0
  name          = "${var.name_prefix}-subnet"
  ip_cidr_range = var.subnet_cidr
  region        = var.region
  network       = google_compute_network.lab[0].id
}

# Allow Google Cloud load balancer health check probers to reach backend VMs.
resource "google_compute_firewall" "allow_health_check" {
  count   = local.create_network ? 1 : 0
  name    = "${var.name_prefix}-allow-hc"
  network = google_compute_network.lab[0].name

  direction     = "INGRESS"
  source_ranges = ["130.211.0.0/22", "35.191.0.0/16"]
  target_tags   = ["${var.name_prefix}-backend"]

  allow {
    protocol = "tcp"
    ports    = ["80"]
  }
}

resource "google_compute_instance_template" "backend" {
  count        = local.create_instance_group ? 1 : 0
  name_prefix  = "${var.name_prefix}-tpl-"
  machine_type = var.machine_type
  tags         = ["${var.name_prefix}-backend"]

  disk {
    source_image = "debian-cloud/debian-12"
    auto_delete  = true
    boot         = true
  }

  network_interface {
    subnetwork = google_compute_subnetwork.lab[0].id
  }

  metadata_startup_script = <<-EOT
    #!/usr/bin/env bash
    set -euo pipefail
    apt-get update -y
    apt-get install -y python3
    mkdir -p /var/www/drain-demo
    cat <<'HTML' > /var/www/drain-demo/index.html
    ok - connection draining lab backend
    HTML
    nohup python3 -m http.server 80 --directory /var/www/drain-demo >/var/log/drain-demo.log 2>&1 &
  EOT

  lifecycle {
    create_before_destroy = true
  }
}

resource "google_compute_instance_group_manager" "backend" {
  count              = local.create_instance_group ? 1 : 0
  name               = "${var.name_prefix}-mig"
  base_instance_name = "${var.name_prefix}-vm"
  zone               = var.zone
  target_size        = var.mig_target_size

  version {
    instance_template = google_compute_instance_template.backend[0].id
  }

  named_port {
    name = "http"
    port = 80
  }
}

resource "google_compute_region_health_check" "http" {
  count               = local.create_backend_service ? 1 : 0
  name                = "${var.name_prefix}-hc"
  region              = var.region
  check_interval_sec  = 10
  timeout_sec         = 5
  healthy_threshold   = 2
  unhealthy_threshold = 3

  http_health_check {
    port         = 80
    request_path = "/"
  }
}

resource "google_compute_region_backend_service" "lab" {
  count                           = local.create_backend_service ? 1 : 0
  name                            = "${var.name_prefix}-bs"
  region                          = var.region
  protocol                        = var.backend_service_protocol
  load_balancing_scheme           = var.load_balancing_scheme
  port_name                       = var.backend_service_protocol == "HTTP" || var.backend_service_protocol == "HTTPS" || var.backend_service_protocol == "HTTP2" ? "http" : null
  health_checks                   = [google_compute_region_health_check.http[0].id]
  connection_draining_timeout_sec = local.effective_draining_timeout_sec

  dynamic "backend" {
    for_each = local.create_instance_group ? [1] : []
    content {
      group           = google_compute_instance_group_manager.backend[0].instance_group
      balancing_mode  = var.load_balancing_scheme == "INTERNAL" ? "CONNECTION" : "UTILIZATION"
      capacity_scaler = var.load_balancing_scheme == "INTERNAL" ? null : 1.0
    }
  }
}
