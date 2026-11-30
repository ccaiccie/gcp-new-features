locals {
  create_network = var.enable_network
  create_vm      = var.enable_network && var.enable_vm
}

resource "google_compute_network" "lab_vpc" {
  count                   = local.create_network ? 1 : 0
  name                    = "${var.name_prefix}-vpc"
  auto_create_subnetworks = false
}

resource "google_compute_subnetwork" "lab_subnet" {
  count         = local.create_network ? 1 : 0
  name          = "${var.name_prefix}-subnet"
  ip_cidr_range = var.primary_subnet_cidr
  region        = var.region
  network       = google_compute_network.lab_vpc[0].id

  secondary_ip_range {
    range_name    = var.secondary_range_name
    ip_cidr_range = var.secondary_subnet_cidr
  }
}

resource "google_compute_instance" "lab_vm" {
  count        = local.create_vm ? 1 : 0
  name         = "${var.name_prefix}-vm"
  machine_type = var.vm_machine_type
  zone         = var.zone

  boot_disk {
    initialize_params {
      image = var.vm_image
    }
  }

  network_interface {
    subnetwork = google_compute_subnetwork.lab_subnet[0].id

    # Alias IP range drawn from the subnet primary IPv4 range
    alias_ip_range {
      ip_cidr_range = var.primary_alias_cidr
    }

    # Alias IP range drawn from the named subnet secondary IPv4 range
    alias_ip_range {
      subnetwork_range_name = var.secondary_range_name
      ip_cidr_range         = var.secondary_alias_cidr
    }

    # Optional ephemeral external IP, disabled by default
    dynamic "access_config" {
      for_each = var.enable_external_ip ? [1] : []
      content {}
    }
  }

  metadata = {
    lab-topic = "gcp-alias-ip-ranges"
  }
}
