# Safe-by-default Terraform baseline for GKE Agent Governance.
#
# All enable_* flags default to false so `terraform apply` creates ZERO billable
# resources unless the student explicitly opts in.
#
# Preview CRDs (GCPAgentGateway, GCPAuthzPolicy, GCPEgressPolicy, GCPBackend,
# GCPExtensionBinding) and beta CLI workflows (agent-gateways, service-extensions,
# model-armor templates) do not have stable dedicated Terraform resources yet;
# inspect and dry-run them in cli-walkthrough.sh (EXECUTE=0 by default).

locals {
  required_services = toset([
    "container.googleapis.com",
    "compute.googleapis.com",
    "networkservices.googleapis.com",
    "networksecurity.googleapis.com",
    "serviceextensions.googleapis.com",
    "modelarmor.googleapis.com",
    "certificatemanager.googleapis.com",
    "privateca.googleapis.com",
    "iap.googleapis.com",
  ])
}

resource "google_project_service" "agent_governance_apis" {
  for_each = var.enable_required_apis ? local.required_services : toset([])

  project            = var.project_id
  service            = each.value
  disable_on_destroy = false
}

resource "google_compute_network" "sandbox_vpc" {
  count = var.enable_vpc_network ? 1 : 0

  name                    = var.network_name
  auto_create_subnetworks = false
}

resource "google_compute_subnetwork" "gke_nodes" {
  count = var.enable_vpc_network ? 1 : 0

  name                     = "${var.network_name}-nodes"
  ip_cidr_range            = var.gke_subnet_cidr
  region                   = var.region
  network                  = google_compute_network.sandbox_vpc[0].id
  private_ip_google_access = true
}

resource "google_compute_subnetwork" "proxy_only" {
  count = (var.enable_vpc_network && var.enable_proxy_only_subnet) ? 1 : 0

  name          = "${var.network_name}-proxy-only"
  ip_cidr_range = var.proxy_only_subnet_cidr
  region        = var.region
  network       = google_compute_network.sandbox_vpc[0].id
  purpose       = "REGIONAL_MANAGED_PROXY"
  role          = "ACTIVE"
}

resource "google_container_cluster" "sandbox" {
  count = (var.enable_vpc_network && var.enable_sandbox_gke_cluster) ? 1 : 0

  name     = var.gke_cluster_name
  location = var.region

  # Per official docs, GKE Agent Governance requires GKE 1.37.1-gke.1697000 or later.
  enable_autopilot = true
  network          = google_compute_network.sandbox_vpc[0].id
  subnetwork       = google_compute_subnetwork.gke_nodes[0].id

  deletion_protection = false
}
