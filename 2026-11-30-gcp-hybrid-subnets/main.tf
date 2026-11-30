locals {
  vpc_self_link_or_name = var.enable_vpc ? google_compute_network.hybrid_vpc[0].id : var.vpc_name
}

# Custom-mode VPC network (created only when enable_vpc = true)
resource "google_compute_network" "hybrid_vpc" {
  count                   = var.enable_vpc ? 1 : 0
  name                    = var.vpc_name
  auto_create_subnetworks = false
}

# VPC subnet with Hybrid Subnet routing controlled by allow_subnet_cidr_routes_overlap.
# Per official docs:
# - Must be in the same region as the Cloud Router and HA VPN / Interconnect attachments.
# - Primary IPv4 range matches the shared on-premises CIDR block.
# - Hybrid Subnets only support IPv4 (stack_type = "IPV4_ONLY").
# - Disable allow_subnet_cidr_routes_overlap once migration completes to restore standard routing
#   and avoid ongoing Hybrid Subnet charges.
resource "google_compute_subnetwork" "hybrid_subnet" {
  count                            = var.enable_hybrid_subnet ? 1 : 0
  name                             = var.subnet_name
  region                           = var.region
  network                          = local.vpc_self_link_or_name
  ip_cidr_range                    = var.shared_cidr_block
  stack_type                       = "IPV4_ONLY"
  allow_subnet_cidr_routes_overlap = var.allow_subnet_cidr_routes_overlap
}

# Ingress allow firewall rule for internal traffic across the shared CIDR block (opt-in).
resource "google_compute_firewall" "allow_shared_cidr" {
  count   = var.enable_firewall_rule ? 1 : 0
  name    = "${var.subnet_name}-allow-shared-cidr"
  network = local.vpc_self_link_or_name

  direction = "INGRESS"

  allow {
    protocol = "tcp"
  }

  allow {
    protocol = "icmp"
  }

  source_ranges = [var.shared_cidr_block]
  description   = "Allow internal TCP and ICMP traffic across the Hybrid Subnets shared CIDR block during migration."
}

# Regional Cloud Router configured for CUSTOM route advertisement (opt-in).
# Per official docs, advertise only more-specific routes (for example /32 per migrated VM)
# while Hybrid Subnet routing is active so on-premises proxy ARP and longest-prefix match work.
resource "google_compute_router" "hybrid_router" {
  count   = var.enable_cloud_router ? 1 : 0
  name    = var.cloud_router_name
  region  = var.region
  network = local.vpc_self_link_or_name

  bgp {
    asn            = var.cloud_router_asn
    advertise_mode = "CUSTOM"

    dynamic "advertised_ip_ranges" {
      for_each = var.migrated_vm_custom_advertisements
      content {
        range       = advertised_ip_ranges.value.range
        description = advertised_ip_ranges.value.description
      }
    }
  }
}
