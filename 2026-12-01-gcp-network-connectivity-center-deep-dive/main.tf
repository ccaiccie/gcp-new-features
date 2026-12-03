# Safe-by-default Network Connectivity Center Hub & VPC Spoke Skeleton
#
# By default, enable_hub = false and enable_vpc_spoke = false.
# Running `terraform apply` with defaults creates ZERO resources and incurs $0.

resource "google_network_connectivity_hub" "lab_hub" {
  count = var.enable_hub ? 1 : 0

  name            = var.hub_name
  description     = "Safe-by-default Network Connectivity Center lab hub"
  policy_mode     = "PRESET"
  preset_topology = var.preset_topology
  export_psc      = false
  labels          = var.labels
}

# Custom-mode VPC network (auto-mode VPC networks are not supported as VPC spokes).
resource "google_compute_network" "workload_vpc" {
  count = var.enable_hub && var.enable_vpc_spoke ? 1 : 0

  name                    = var.vpc_name
  auto_create_subnetworks = false
  routing_mode            = "REGIONAL"
  description             = "Custom-mode workload VPC for NCC VPC spoke walkthrough"
}

# VPC Spoke skeleton attached to the hub (global location).
# NOTE: Active VPC spokes bill $0.10/hour per official Google Cloud pricing.
# Always run `terraform destroy` the same day if you enable this in a sandbox project.
resource "google_network_connectivity_spoke" "workload_vpc_spoke" {
  count = var.enable_hub && var.enable_vpc_spoke ? 1 : 0

  name        = var.vpc_spoke_name
  location    = "global"
  description = "Workload VPC spoke linked to the NCC lab hub"
  hub         = google_network_connectivity_hub.lab_hub[0].id
  labels      = var.labels

  linked_vpc_network {
    uri                   = google_compute_network.workload_vpc[0].self_link
    include_export_ranges = length(var.include_export_ranges) > 0 ? var.include_export_ranges : null
    exclude_export_ranges = length(var.exclude_export_ranges) > 0 ? var.exclude_export_ranges : null
  }
}
