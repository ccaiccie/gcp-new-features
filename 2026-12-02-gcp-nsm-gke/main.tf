locals {
  required_apis = [
    "telemetry.googleapis.com",
    "monitoring.googleapis.com",
    "logging.googleapis.com",
    "container.googleapis.com",
    "compute.googleapis.com",
    "gkehub.googleapis.com",
    "privateca.googleapis.com",
    "trafficdirector.googleapis.com",
    "networkservices.googleapis.com",
    "networksecurity.googleapis.com",
    "networkmanagement.googleapis.com",
    "apphub.googleapis.com",
  ]
}

resource "google_project_service" "required" {
  for_each = var.enable_apis ? toset(local.required_apis) : toset([])

  project            = var.project_id
  service            = each.value
  disable_on_destroy = false
}

resource "google_compute_network" "lab_vpc" {
  count = var.enable_network ? 1 : 0

  project                 = var.project_id
  name                    = var.network_name
  auto_create_subnetworks = false
}

resource "google_compute_subnetwork" "lab_subnet" {
  count = var.enable_network ? 1 : 0

  project       = var.project_id
  name          = var.subnet_name
  region        = var.region
  network       = google_compute_network.lab_vpc[0].id
  ip_cidr_range = var.subnet_cidr

  dynamic "log_config" {
    for_each = var.enable_flow_logs ? [1] : []
    content {
      aggregation_interval = "INTERVAL_5_SEC"
      flow_sampling        = 0.5
      metadata             = "INCLUDE_ALL_METADATA"
    }
  }
}

# Billable GKE cluster scaffold meeting documented ambient-networking prerequisites:
# - Dataplane V2 (ADVANCED_DATAPATH)
# - Fleet membership
# - Gateway API (CHANNEL_STANDARD)
# - Workload Identity (PROJECT_ID.svc.id.goog)
# - Rapid release channel (for GKE 1.36.4-gke.1391000 or later)
# - Machine type e2-standard-4 or larger
# After creating the cluster, enable ambient networking via gcloud CLI:
#   gcloud container clusters update <CLUSTER_NAME> --enable-ambient-networking --enable-fleet --location=<REGION>
resource "google_container_cluster" "ambient_lab" {
  count = var.enable_gke_cluster ? 1 : 0

  project  = var.project_id
  name     = var.cluster_name
  location = var.region

  remove_default_node_pool = true
  initial_node_count       = 1
  deletion_protection      = false

  network    = var.enable_network ? google_compute_network.lab_vpc[0].id : "default"
  subnetwork = var.enable_network ? google_compute_subnetwork.lab_subnet[0].id : null

  datapath_provider = "ADVANCED_DATAPATH"

  release_channel {
    channel = "RAPID"
  }

  fleet {
    project = var.project_id
  }

  gateway_api_config {
    channel = "CHANNEL_STANDARD"
  }

  workload_identity_config {
    workload_pool = "${var.project_id}.svc.id.goog"
  }
}

resource "google_container_node_pool" "ambient_nodes" {
  count = var.enable_gke_cluster ? 1 : 0

  project    = var.project_id
  name       = "${var.cluster_name}-pool"
  location   = var.region
  cluster    = google_container_cluster.ambient_lab[0].name
  node_count = 1

  node_config {
    machine_type = "e2-standard-4"
    oauth_scopes = [
      "https://www.googleapis.com/auth/cloud-platform",
    ]
  }
}

resource "google_network_management_connectivity_test" "ambient_triage" {
  count = var.enable_connectivity_test ? 1 : 0

  project     = var.project_id
  name        = "${var.cluster_name}-triage-test"
  description = "Example Connectivity Test for triaging GKE ambient networking drops or timeouts."
  protocol    = "TCP"

  source {
    ip_address = var.connectivity_test_source_ip
    network    = var.enable_network ? google_compute_network.lab_vpc[0].id : "projects/${var.project_id}/global/networks/default"
  }

  destination {
    ip_address = var.connectivity_test_dest_ip
    port       = 80
    network    = var.enable_network ? google_compute_network.lab_vpc[0].id : "projects/${var.project_id}/global/networks/default"
  }
}
