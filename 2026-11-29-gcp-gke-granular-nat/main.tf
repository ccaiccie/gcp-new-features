locals {
  vpc_name            = "${var.name_prefix}-vpc"
  subnet_name         = "${var.name_prefix}-subnet"
  router_name         = "${var.name_prefix}-router"
  cluster_name        = "${var.name_prefix}-cluster"
  pods_range_name     = "${var.name_prefix}-pods"
  services_range_name = "${var.name_prefix}-services"
}

# -----------------------------------------------------------------------------
# VPC Network, Subnet (VPC-native secondary ranges), Cloud Router, Static IPs
# All gated behind var.enable_network (default: false -> zero billable resources)
# -----------------------------------------------------------------------------

resource "google_compute_network" "lab" {
  count                   = var.enable_network ? 1 : 0
  name                    = local.vpc_name
  auto_create_subnetworks = false
}

resource "google_compute_subnetwork" "lab" {
  count         = var.enable_network ? 1 : 0
  name          = local.subnet_name
  region        = var.region
  network       = google_compute_network.lab[0].id
  ip_cidr_range = "10.10.0.0/24"

  secondary_ip_range {
    range_name    = local.pods_range_name
    ip_cidr_range = "10.20.0.0/16"
  }

  secondary_ip_range {
    range_name    = local.services_range_name
    ip_cidr_range = "10.30.0.0/20"
  }
}

# GKE Granular NAT does NOT automatically create the Cloud Router.
resource "google_compute_router" "lab" {
  count   = var.enable_network ? 1 : 0
  name    = local.router_name
  region  = var.region
  network = google_compute_network.lab[0].id
}

# Reserved regional static external IP addresses for Public Granular NAT:
# nat-ip-default (gateway default), nat-ip-1 (ns-red), nat-ip-2 (ns-green).
resource "google_compute_address" "nat_ip_default" {
  count  = var.enable_network ? 1 : 0
  name   = "nat-ip-default"
  region = var.region
}

resource "google_compute_address" "nat_ip_1" {
  count  = var.enable_network ? 1 : 0
  name   = "nat-ip-1"
  region = var.region
}

resource "google_compute_address" "nat_ip_2" {
  count  = var.enable_network ? 1 : 0
  name   = "nat-ip-2"
  region = var.region
}

# Optional Private NAT subnets (purpose = PRIVATE_NAT) for hybrid / NCC testing.
resource "google_compute_subnetwork" "private_nat_1" {
  count         = var.enable_network && var.enable_private_nat_subnets ? 1 : 0
  name          = "private-nat-subnet-1"
  region        = var.region
  network       = google_compute_network.lab[0].id
  ip_cidr_range = "10.0.0.0/29"
  purpose       = "PRIVATE_NAT"
}

resource "google_compute_subnetwork" "private_nat_2" {
  count         = var.enable_network && var.enable_private_nat_subnets ? 1 : 0
  name          = "private-nat-subnet-2"
  region        = var.region
  network       = google_compute_network.lab[0].id
  ip_cidr_range = "10.0.1.0/29"
  purpose       = "PRIVATE_NAT"
}

# -----------------------------------------------------------------------------
# Minimal VPC-Native GKE Standard Cluster with Dataplane V2
# Gated behind var.enable_cluster && var.enable_network (default: false)
#
# NOTE (Preview): Native Terraform arguments for --enable-granular-nat and
# --network-suite=STANDARD are pending in terraform-provider-google.
# After creating this base cluster (or instead of Terraform cluster creation),
# run scripts/enable-granular-nat.sh to enable Granular NAT via gcloud.
# -----------------------------------------------------------------------------

resource "google_container_cluster" "lab" {
  count               = var.enable_network && var.enable_cluster ? 1 : 0
  name                = local.cluster_name
  location            = var.zone
  min_master_version  = var.gke_version
  network             = google_compute_network.lab[0].id
  subnetwork          = google_compute_subnetwork.lab[0].id
  datapath_provider   = "ADVANCED_DATAPATH"
  deletion_protection = false

  ip_allocation_policy {
    cluster_secondary_range_name  = local.pods_range_name
    services_secondary_range_name = local.services_range_name
  }

  initial_node_count = 1

  node_config {
    machine_type = var.node_machine_type
    disk_size_gb = 30
    disk_type    = "pd-standard"
    oauth_scopes = ["https://www.googleapis.com/auth/cloud-platform"]
  }
}
