# Safe-by-default Google Cloud Network Service Tiers lab.
# Every enable_* flag defaults to false so `terraform apply` creates zero
# billable resources unless you explicitly opt in.

resource "google_compute_project_default_network_tier" "project_default" {
  count        = var.enable_project_default_tier ? 1 : 0
  project      = var.project_id
  network_tier = var.project_default_network_tier
}

resource "google_compute_address" "standard_ip" {
  count        = var.enable_standard_static_ip || var.enable_standard_forwarding_rule ? 1 : 0
  project      = var.project_id
  name         = "${var.name_prefix}-standard-ip"
  region       = var.region
  address_type = "EXTERNAL"
  network_tier = "STANDARD"
}

resource "google_compute_address" "premium_ip" {
  count        = var.enable_premium_static_ip ? 1 : 0
  project      = var.project_id
  name         = "${var.name_prefix}-premium-ip"
  region       = var.region
  address_type = "EXTERNAL"
  network_tier = "PREMIUM"
}

resource "google_compute_instance_template" "standard_template" {
  count        = var.enable_standard_instance_template ? 1 : 0
  project      = var.project_id
  name_prefix  = "${var.name_prefix}-std-tpl-"
  machine_type = "e2-micro"

  disk {
    source_image = "debian-cloud/debian-12"
    auto_delete  = true
    boot         = true
  }

  network_interface {
    network = "default"
    access_config {
      network_tier = "STANDARD"
    }
  }

  lifecycle {
    create_before_destroy = true
  }
}

resource "google_compute_network" "lab_vpc" {
  count                   = var.enable_standard_forwarding_rule ? 1 : 0
  project                 = var.project_id
  name                    = "${var.name_prefix}-vpc"
  auto_create_subnetworks = false
}

resource "google_compute_subnetwork" "lab_subnet" {
  count         = var.enable_standard_forwarding_rule ? 1 : 0
  project       = var.project_id
  name          = "${var.name_prefix}-subnet"
  region        = var.region
  network       = google_compute_network.lab_vpc[0].id
  ip_cidr_range = "10.200.10.0/24"
}

resource "google_compute_instance" "standard_target_vm" {
  count        = var.enable_standard_forwarding_rule ? 1 : 0
  project      = var.project_id
  name         = "${var.name_prefix}-target-vm"
  zone         = var.zone
  machine_type = "e2-micro"

  boot_disk {
    initialize_params {
      image = "debian-cloud/debian-12"
    }
  }

  network_interface {
    subnetwork = google_compute_subnetwork.lab_subnet[0].id
  }
}

resource "google_compute_target_instance" "standard_target" {
  count    = var.enable_standard_forwarding_rule ? 1 : 0
  project  = var.project_id
  name     = "${var.name_prefix}-target-instance"
  zone     = var.zone
  instance = google_compute_instance.standard_target_vm[0].id
}

resource "google_compute_forwarding_rule" "standard_fr" {
  count                 = var.enable_standard_forwarding_rule ? 1 : 0
  project               = var.project_id
  name                  = "${var.name_prefix}-standard-fr"
  region                = var.region
  load_balancing_scheme = "EXTERNAL"
  ip_protocol           = "TCP"
  port_range            = "80"
  ip_address            = google_compute_address.standard_ip[0].address
  target                = google_compute_target_instance.standard_target[0].id
  network_tier          = "STANDARD"
}
