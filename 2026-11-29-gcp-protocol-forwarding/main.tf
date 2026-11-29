locals {
  create_net      = var.enable_network
  create_pf       = var.enable_network && var.enable_protocol_forwarding
  create_external = local.create_pf && contains(["EXTERNAL", "BOTH"], var.forwarding_mode)
  create_internal = local.create_pf && contains(["INTERNAL", "BOTH"], var.forwarding_mode)
}

# 1. Custom-mode VPC network and regional subnet (opt-in)
resource "google_compute_network" "lab_vpc" {
  count                   = local.create_net ? 1 : 0
  name                    = "${var.name_prefix}-vpc"
  auto_create_subnetworks = false
}

resource "google_compute_subnetwork" "lab_subnet" {
  count         = local.create_net ? 1 : 0
  name          = "${var.name_prefix}-subnet"
  region        = var.region
  network       = google_compute_network.lab_vpc[0].id
  ip_cidr_range = var.subnet_cidr
}

# 2. Ingress firewall rule allowing TCP/80 to the target VM tag
resource "google_compute_firewall" "allow_http" {
  count   = local.create_net ? 1 : 0
  name    = "${var.name_prefix}-allow-http"
  network = google_compute_network.lab_vpc[0].id

  allow {
    protocol = "tcp"
    ports    = ["80"]
  }

  source_ranges = var.allowed_source_cidrs
  target_tags   = ["${var.name_prefix}-target"]
}

# 3. Single Compute Engine VM (no managed instance group, no load-balancer health check)
resource "google_compute_instance" "target_vm" {
  count        = local.create_pf ? 1 : 0
  name         = "${var.name_prefix}-vm-1"
  machine_type = var.machine_type
  zone         = var.zone
  tags         = ["${var.name_prefix}-target"]

  boot_disk {
    initialize_params {
      image = "debian-cloud/debian-12"
    }
  }

  network_interface {
    subnetwork = google_compute_subnetwork.lab_subnet[0].id
  }

  metadata_startup_script = <<-EOT
    #!/bin/bash
    apt-get update -y
    apt-get install -y apache2
    vm_name="$(curl -s -H "Metadata-Flavor:Google" http://169.254.169.254/computeMetadata/v1/instance/name)"
    echo "Page served from: $${vm_name}" > /var/www/html/index.html
    systemctl restart apache2
  EOT
}

# 4. Zonal Target Instance pointing to exactly one VM in the same zone
resource "google_compute_target_instance" "this" {
  count    = local.create_pf ? 1 : 0
  name     = "${var.name_prefix}-target-instance"
  zone     = var.zone
  instance = google_compute_instance.target_vm[0].id
}

# 5A. External Protocol Forwarding: regional static external IPv4 + regional EXTERNAL forwarding rule
resource "google_compute_address" "external_ip" {
  count        = local.create_external ? 1 : 0
  name         = "${var.name_prefix}-ext-ip"
  region       = var.region
  address_type = "EXTERNAL"
  network_tier = "PREMIUM"
}

resource "google_compute_forwarding_rule" "external_pf" {
  count                 = local.create_external ? 1 : 0
  name                  = "${var.name_prefix}-ext-fr-tcp80"
  region                = var.region
  load_balancing_scheme = "EXTERNAL"
  network_tier          = "PREMIUM"
  ip_protocol           = "TCP"
  port_range            = "80"
  ip_address            = google_compute_address.external_ip[0].address
  target                = google_compute_target_instance.this[0].id
}

# 5B. Internal Protocol Forwarding: regional static internal IPv4 + regional INTERNAL forwarding rule
resource "google_compute_address" "internal_ip" {
  count        = local.create_internal ? 1 : 0
  name         = "${var.name_prefix}-int-ip"
  region       = var.region
  subnetwork   = google_compute_subnetwork.lab_subnet[0].id
  address_type = "INTERNAL"
}

resource "google_compute_forwarding_rule" "internal_pf" {
  count                 = local.create_internal ? 1 : 0
  name                  = "${var.name_prefix}-int-fr-tcp80"
  region                = var.region
  load_balancing_scheme = "INTERNAL"
  ip_protocol           = "TCP"
  ports                 = ["80"]
  network               = google_compute_network.lab_vpc[0].id
  subnetwork            = google_compute_subnetwork.lab_subnet[0].id
  ip_address            = google_compute_address.internal_ip[0].address
  target                = google_compute_target_instance.this[0].id
}
