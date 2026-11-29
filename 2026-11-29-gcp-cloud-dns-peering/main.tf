terraform {
  required_version = ">= 1.5.0"

  required_providers {
    google = {
      source  = "hashicorp/google"
      version = ">= 5.0.0"
    }
  }
}

provider "google" {
  project = var.project_id
  region  = var.region
}

# ------------------------------------------------------------------------------
# Optional VPC networks & subnets (default: disabled -> zero resources created)
# ------------------------------------------------------------------------------
resource "google_compute_network" "producer_vpc" {
  count                   = var.enable_network ? 1 : 0
  name                    = "${var.name_prefix}-producer-vpc"
  auto_create_subnetworks = false
}

resource "google_compute_subnetwork" "producer_subnet" {
  count         = var.enable_network ? 1 : 0
  name          = "${var.name_prefix}-producer-subnet"
  ip_cidr_range = var.producer_subnet_cidr
  region        = var.region
  network       = google_compute_network.producer_vpc[0].id
}

resource "google_compute_network" "consumer_vpc" {
  count                   = var.enable_network ? 1 : 0
  name                    = "${var.name_prefix}-consumer-vpc"
  auto_create_subnetworks = false
}

resource "google_compute_subnetwork" "consumer_subnet" {
  count         = var.enable_network ? 1 : 0
  name          = "${var.name_prefix}-consumer-subnet"
  ip_cidr_range = var.consumer_subnet_cidr
  region        = var.region
  network       = google_compute_network.consumer_vpc[0].id
}

# ------------------------------------------------------------------------------
# Optional Cloud DNS private zone (producer) + peering zone (consumer -> producer)
# Requires both enable_network = true and enable_dns_peering = true
# ------------------------------------------------------------------------------
locals {
  create_peering_stack = var.enable_network && var.enable_dns_peering
  create_inbound_stack = var.enable_network && var.enable_inbound_policy
}

resource "google_dns_managed_zone" "producer_private_zone" {
  count       = local.create_peering_stack ? 1 : 0
  name        = "${var.name_prefix}-producer-zone"
  dns_name    = var.private_dns_name
  description = "Authoritative private zone visible to producer VPC"
  visibility  = "private"

  private_visibility_config {
    networks {
      network_url = google_compute_network.producer_vpc[0].id
    }
  }
}

resource "google_dns_record_set" "producer_app_a" {
  count        = local.create_peering_stack ? 1 : 0
  name         = "app.${var.private_dns_name}"
  managed_zone = google_dns_managed_zone.producer_private_zone[0].name
  type         = "A"
  ttl          = 300
  rrdatas      = [var.sample_app_ip]
}

resource "google_dns_managed_zone" "consumer_peering_zone" {
  count       = local.create_peering_stack ? 1 : 0
  name        = "${var.name_prefix}-peering-zone"
  dns_name    = var.private_dns_name
  description = "One-way Cloud DNS peering zone from consumer VPC to producer VPC"
  visibility  = "private"

  private_visibility_config {
    networks {
      network_url = google_compute_network.consumer_vpc[0].id
    }
  }

  peering_config {
    target_network {
      network_url = google_compute_network.producer_vpc[0].id
    }
  }
}

# ------------------------------------------------------------------------------
# Optional Inbound DNS Server Policy on producer VPC (one policy max per VPC)
# ------------------------------------------------------------------------------
resource "google_dns_policy" "producer_inbound_policy" {
  count                     = local.create_inbound_stack ? 1 : 0
  name                      = "${var.name_prefix}-inbound-policy"
  description               = "Enables regional inbound DNS forwarder entry points on producer VPC"
  enable_inbound_forwarding = true
  enable_logging            = var.enable_dns_logging

  networks {
    network_url = google_compute_network.producer_vpc[0].id
  }
}
