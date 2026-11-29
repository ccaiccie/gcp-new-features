terraform {
  required_version = ">= 1.5.0"

  required_providers {
    google = {
      source  = "hashicorp/google"
      version = ">= 6.0.0"
    }
  }
}

provider "google" {
  project = var.project_id
  region  = var.region
}

# Enable the Network Security API only when the viewer explicitly opts in.
resource "google_project_service" "network_security" {
  count              = var.enable_dns_armor_detector ? 1 : 0
  project            = var.project_id
  service            = "networksecurity.googleapis.com"
  disable_on_destroy = false
}

# Optional sample VPC network to demonstrate excluding a VPC from DNS Armor.
resource "google_compute_network" "excluded_sample_vpc" {
  count                   = var.enable_dns_armor_detector && var.create_sample_excluded_vpc ? 1 : 0
  project                 = var.project_id
  name                    = var.sample_excluded_vpc_name
  auto_create_subnetworks = false
}

locals {
  effective_excluded_networks = concat(
    var.excluded_networks,
    var.enable_dns_armor_detector && var.create_sample_excluded_vpc ? [google_compute_network.excluded_sample_vpc[0].id] : []
  )
}

# DNS Armor Threat Detector (one per project, global location, INFOBLOX provider).
# COST WARNING: Disabled by default. Set enable_dns_armor_detector = true only when
# you are ready to incur usage-based DNS Armor and Cloud Logging charges.
resource "google_network_security_dns_threat_detector" "default" {
  count                    = var.enable_dns_armor_detector ? 1 : 0
  project                  = var.project_id
  name                     = var.detector_name
  location                 = "global"
  threat_detector_provider = "INFOBLOX"
  excluded_networks        = local.effective_excluded_networks
  labels                   = var.labels
  deletion_policy          = "DELETE"

  depends_on = [google_project_service.network_security]
}
