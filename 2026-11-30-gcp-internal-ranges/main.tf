locals {
  # Use the lab VPC when created, otherwise fall back to a user-supplied VPC self_link.
  target_network = var.enable_vpc_network ? google_compute_network.lab_vpc[0].id : var.existing_network_self_link

  any_range_enabled = (
    var.enable_specific_ipv4_range ||
    var.enable_auto_ipv4_range ||
    var.enable_external_ipv6_range ||
    var.enable_overlap_ipv4_range ||
    var.enable_peer_ipv4_range
  )
}

# 1. Optional Custom-Mode VPC Network (disabled by default)
resource "google_compute_network" "lab_vpc" {
  count = var.enable_vpc_network ? 1 : 0

  name                    = "${var.name_prefix}-vpc"
  auto_create_subnetworks = false
  description             = "Opt-in custom-mode VPC for Google Cloud internal ranges lab"
}

# 2. Specific-CIDR IPv4 Internal Range (FOR_VPC, FOR_SELF, optionally immutable)
resource "google_network_connectivity_internal_range" "specific_ipv4" {
  count = var.enable_specific_ipv4_range ? 1 : 0

  name          = "${var.name_prefix}-specific-ipv4"
  description   = "Specific IPv4 block reserved for VPC subnets (FOR_VPC, FOR_SELF)"
  network       = local.target_network
  usage         = "FOR_VPC"
  peering       = "FOR_SELF"
  ip_cidr_range = var.specific_ipv4_cidr
  immutable     = var.specific_ipv4_immutable

  labels = {
    lab     = "gcp-internal-ranges"
    managed = "terraform"
  }
}

# 3. Automatically Allocated IPv4 Internal Range (prefix_length + target + exclude)
# Note: exclude_cidr_ranges cannot be updated after creation.
resource "google_network_connectivity_internal_range" "auto_ipv4" {
  count = var.enable_auto_ipv4_range ? 1 : 0

  name                = "${var.name_prefix}-auto-ipv4"
  description         = "Automatically allocated IPv4 range with target pool and excluded CIDRs"
  network             = local.target_network
  usage               = "FOR_VPC"
  peering             = "FOR_SELF"
  prefix_length       = var.auto_ipv4_prefix_length
  target_cidr_range   = var.auto_ipv4_target_cidrs
  exclude_cidr_ranges = var.auto_ipv4_exclude_cidrs

  labels = {
    lab     = "gcp-internal-ranges"
    managed = "terraform"
  }
}

# 4. Specific-CIDR IPv6 Internal Range (obeys all official IPv6 limits)
# Official limits: usage MUST be EXTERNAL_TO_VPC, peering MUST be FOR_SELF,
# ip_cidr_range MUST be a specific IPv6 CIDR, and overlaps MUST be omitted/empty.
resource "google_network_connectivity_internal_range" "external_ipv6" {
  count = var.enable_external_ipv6_range ? 1 : 0

  name          = "${var.name_prefix}-external-ipv6"
  description   = "Specific IPv6 external reservation (EXTERNAL_TO_VPC, FOR_SELF)"
  network       = local.target_network
  usage         = "EXTERNAL_TO_VPC"
  peering       = "FOR_SELF"
  ip_cidr_range = var.external_ipv6_cidr

  labels = {
    lab     = "gcp-internal-ranges"
    managed = "terraform"
  }
}

# 5. Overlap-Enabled IPv4 Internal Range (explicit overlap enum)
resource "google_network_connectivity_internal_range" "overlap_ipv4" {
  count = var.enable_overlap_ipv4_range ? 1 : 0

  name          = "${var.name_prefix}-overlap-ipv4"
  description   = "IPv4 internal range explicitly allowing route overlap"
  network       = local.target_network
  usage         = "FOR_VPC"
  peering       = "FOR_SELF"
  ip_cidr_range = var.overlap_ipv4_cidr
  overlaps      = var.overlap_modes

  labels = {
    lab     = "gcp-internal-ranges"
    managed = "terraform"
  }
}

# 6. Peered-Network IPv4 Internal Range (FOR_PEER)
resource "google_network_connectivity_internal_range" "peer_ipv4" {
  count = var.enable_peer_ipv4_range ? 1 : 0

  name          = "${var.name_prefix}-peer-ipv4"
  description   = "IPv4 block reserved for a peered VPC network (FOR_PEER)"
  network       = local.target_network
  usage         = "FOR_VPC"
  peering       = "FOR_PEER"
  ip_cidr_range = var.peer_ipv4_cidr

  labels = {
    lab     = "gcp-internal-ranges"
    managed = "terraform"
  }
}
