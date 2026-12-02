locals {
  # Official network profile naming format: <ZONE>-<profile-type>
  # Examples: us-central1-b-vpc-falcon, us-central1-b-vpc-roce, us-central1-b-vpc-roce-metal
  network_profile_name = "${var.zone}-${var.network_profile_type}"
  network_profile_uri  = "https://www.googleapis.com/compute/v1/projects/${var.project_id}/global/networkProfiles/${local.network_profile_name}"

  # RoCE bare-metal (roce-metal) blocks user subnet creation and auto-provides one /48 IPv6-only subnet.
  can_create_ipv4_rdma_subnet = var.enable_profiled_vpc && var.network_profile_type != "vpc-roce-metal"

  # Cloud NGFW RDMA_ROCE_POLICY is supported only on RoCE VPC networks for VM instances (vpc-roce).
  can_create_roce_fw_policy = var.enable_roce_firewall_policy && var.enable_profiled_vpc && var.network_profile_type == "vpc-roce"
}

# 1. Optional companion regular VPC network (no network_profile attribute).
# Required for non-RDMA interfaces (gVNIC or IDPF) such as nic0.
resource "google_compute_network" "regular_vpc" {
  count                   = var.enable_regular_vpc ? 1 : 0
  name                    = var.regular_vpc_name
  auto_create_subnetworks = false
  description             = "Companion regular VPC network (no network profile) for non-RDMA nic0 interfaces."
}

resource "google_compute_subnetwork" "regular_subnet" {
  count         = var.enable_regular_vpc ? 1 : 0
  name          = "${var.regular_vpc_name}-subnet"
  ip_cidr_range = var.regular_subnet_cidr
  region        = var.region
  network       = google_compute_network.regular_vpc[0].id
}

# 2. Optional RDMA-profiled VPC network.
# Per official docs: network_profile can ONLY be set at VPC create time and cannot be changed later.
# Auto mode subnets are blocked on RDMA-profiled VPCs, so auto_create_subnetworks must be false.
resource "google_compute_network" "profiled_vpc" {
  count                   = var.enable_profiled_vpc ? 1 : 0
  name                    = var.profiled_vpc_name
  auto_create_subnetworks = false
  mtu                     = var.rdma_mtu
  network_profile         = local.network_profile_uri
  description             = "RDMA-profiled VPC network bound at create time to ${local.network_profile_name}."
}

# Subnet in the region that contains the network profile's zone.
# Created only for vpc-falcon or vpc-roce (not vpc-roce-metal, where allowSubnetworkCreation is blocked).
resource "google_compute_subnetwork" "rdma_subnet" {
  count         = local.can_create_ipv4_rdma_subnet ? 1 : 0
  name          = "${var.profiled_vpc_name}-subnet"
  ip_cidr_range = var.rdma_subnet_cidr
  region        = var.region
  network       = google_compute_network.profiled_vpc[0].id
}

# 3. Optional regional Cloud NGFW policy for RoCE VM VPC networks (RDMA_ROCE_POLICY).
# Not supported on Falcon VPCs or RoCE bare-metal VPCs.
resource "google_compute_region_network_firewall_policy" "roce_policy" {
  count       = local.can_create_roce_fw_policy ? 1 : 0
  name        = "${var.profiled_vpc_name}-roce-fw-policy"
  region      = var.region
  policy_type = "RDMA_ROCE_POLICY"
  description = "Regional RDMA_ROCE_POLICY firewall policy for RoCE VM VPC network."
}

resource "google_compute_region_network_firewall_policy_association" "roce_policy_assoc" {
  count             = local.can_create_roce_fw_policy ? 1 : 0
  name              = "${var.profiled_vpc_name}-roce-fw-assoc"
  region            = var.region
  attachment_target = google_compute_network.profiled_vpc[0].id
  firewall_policy   = google_compute_region_network_firewall_policy.roce_policy[0].id
}
