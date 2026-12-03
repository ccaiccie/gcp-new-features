# Safe-by-default lab for Compute Engine High Availability Controllers (Feature Preview).
# All enable_* flags default to false, so terraform apply creates ZERO billable resources
# unless you explicitly opt in.
#
# Cost & Safety Warning:
# - Regional Persistent Disk / Hyperdisk Balanced High Availability costs 2x zonal storage
#   because data is synchronously replicated across two zones.
# - If you convert zonal disks at HA controller create time, detached zonal disks are NOT
#   deleted automatically and continue billing until you delete them.
# - Automatic secondary-zone capacity guarantee fee is waived only during Preview.

locals {
  vpc_name           = "${var.name_prefix}-vpc"
  subnet_name        = "${var.name_prefix}-subnet"
  primary_ip_name    = "${var.name_prefix}-primary-ip"
  secondary_ip_name  = "${var.name_prefix}-secondary-ip"
  regional_disk_name = "${var.name_prefix}-boot-reg"
  instance_name      = "${var.name_prefix}-vm"
  controller_name    = "${var.name_prefix}-controller"
}

resource "google_compute_network" "lab" {
  count                   = var.enable_network ? 1 : 0
  name                    = local.vpc_name
  auto_create_subnetworks = false
}

resource "google_compute_subnetwork" "lab" {
  count         = var.enable_network ? 1 : 0
  name          = local.subnet_name
  ip_cidr_range = var.subnet_cidr
  region        = var.region
  network       = google_compute_network.lab[0].id
}

# Google recommends reserving static internal IP addresses in both zones
# because an HA controller does not reserve or convert ephemeral addresses.
resource "google_compute_address" "primary_internal" {
  count        = var.enable_network ? 1 : 0
  name         = local.primary_ip_name
  region       = var.region
  address_type = "INTERNAL"
  subnetwork   = google_compute_subnetwork.lab[0].id
}

resource "google_compute_address" "secondary_internal" {
  count        = var.enable_network ? 1 : 0
  name         = local.secondary_ip_name
  region       = var.region
  address_type = "INTERNAL"
  subnetwork   = google_compute_subnetwork.lab[0].id
}

# Regional Balanced Persistent Disk whose replica_zones match the controller's
# primary and secondary zones in the same region.
resource "google_compute_region_disk" "boot" {
  count         = var.enable_instance ? 1 : 0
  name          = local.regional_disk_name
  type          = "pd-balanced"
  region        = var.region
  size          = var.boot_disk_size_gb
  image         = var.boot_image
  replica_zones = [var.primary_zone, var.secondary_zone]
}

# Single stateful VM meeting official HA controller requirements:
# - Supported machine type (not f1-micro, g1-small, -metal, or Local SSD types)
# - Regional Balanced Persistent Disk boot volume matching both controller zones
# - automatic_restart = true
# - deletion_protection = false
# - No Local SSD, no max_run_duration, standard on-demand provisioning
resource "google_compute_instance" "stateful_vm" {
  count               = var.enable_instance && var.enable_network ? 1 : 0
  name                = local.instance_name
  machine_type        = var.machine_type
  zone                = var.primary_zone
  deletion_protection = false

  boot_disk {
    source      = google_compute_region_disk.boot[0].self_link
    auto_delete = false
  }

  network_interface {
    subnetwork = google_compute_subnetwork.lab[0].id
    network_ip = google_compute_address.primary_internal[0].address
  }

  scheduling {
    automatic_restart   = true
    on_host_maintenance = "MIGRATE"
    provisioning_model  = "STANDARD"
  }
}

# ------------------------------------------------------------------------------
# Official Preview Terraform Resource Reference (google-nightly provider)
# ------------------------------------------------------------------------------
# Per https://docs.cloud.google.com/compute/docs/instances/create-ha-controller,
# the google_compute_ha_controller resource currently requires provider = google-nightly.
# Because google-nightly is not published on the standard public registry, this lab
# keeps enable_ha_controller = false by default and documents the exact official
# gcloud preview compute ha-controllers workflow in cli-walkthrough.sh and README.md.
#
# Official on-demand capacity shape (from Google Cloud docs):
#
# resource "google_compute_ha_controller" "ha_controller" {
#   count               = var.enable_ha_controller ? 1 : 0
#   provider            = google-nightly
#   name                = local.controller_name
#   description         = "HA Controller Safe Lab Example (manual-only)"
#   region              = var.region
#   instance_name       = google_compute_instance.stateful_vm[0].name
#   failover_initiation = "MANUAL_ONLY"
#
#   networking_auto_configuration {
#     internal {
#       stack_type = "IPV4_ONLY"
#     }
#   }
#
#   zone_configuration {
#     zone = var.primary_zone
#   }
#
#   zone_configuration {
#     zone = var.secondary_zone
#   }
#
#   # To recreate the VM, Compute Engine must delete the HA controller first.
#   lifecycle {
#     replace_triggered_by = [
#       google_compute_instance.stateful_vm[0].id
#     ]
#   }
# }
