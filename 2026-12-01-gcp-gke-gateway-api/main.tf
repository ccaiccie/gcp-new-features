# Safe-by-default GKE Gateway API lab infrastructure.
# Every enable_* flag defaults to false so `terraform apply` creates zero
# billable resources unless the student explicitly opts in.

resource "google_compute_network" "lab_vpc" {
  count                   = var.enable_network ? 1 : 0
  name                    = var.network_name
  auto_create_subnetworks = false
}

resource "google_compute_subnetwork" "gke_nodes" {
  count         = var.enable_network ? 1 : 0
  name          = "${var.network_name}-nodes"
  region        = var.region
  network       = google_compute_network.lab_vpc[0].id
  ip_cidr_range = var.node_subnet_cidr

  secondary_ip_range {
    range_name    = "gke-pods"
    ip_cidr_range = var.pods_secondary_cidr
  }

  secondary_ip_range {
    range_name    = "gke-services"
    ip_cidr_range = var.services_secondary_cidr
  }
}

# Required for regional or cross-region GatewayClasses (for example gke-l7-rilb
# and gke-l7-regional-external-managed). Recommended mask is /23 (no longer than /26).
resource "google_compute_subnetwork" "proxy_only" {
  count         = var.enable_network && var.enable_proxy_only_subnet ? 1 : 0
  name          = "${var.network_name}-proxy-only"
  region        = var.region
  network       = google_compute_network.lab_vpc[0].id
  ip_cidr_range = var.proxy_only_subnet_cidr
  purpose       = "REGIONAL_MANAGED_PROXY"
  role          = "ACTIVE"
}

# VPC-native GKE Autopilot cluster with Gateway API Standard release channel.
# Per official docs, Gateway API requires a VPC-native cluster and the
# HttpLoadBalancing add-on (enabled by default on Autopilot).
resource "google_container_cluster" "lab_gke" {
  count            = var.enable_network && var.enable_gke_cluster ? 1 : 0
  name             = var.cluster_name
  location         = var.region
  enable_autopilot = true

  network    = google_compute_network.lab_vpc[0].id
  subnetwork = google_compute_subnetwork.gke_nodes[0].id

  ip_allocation_policy {
    cluster_secondary_range_name  = "gke-pods"
    services_secondary_range_name = "gke-services"
  }

  gateway_api_config {
    channel = "CHANNEL_STANDARD"
  }

  deletion_protection = false
}
