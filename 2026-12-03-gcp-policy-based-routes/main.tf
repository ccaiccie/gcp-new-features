provider "google" {
  project = var.project_id
  region  = var.region
}

resource "google_compute_network" "demo" {
  count                   = var.enable_vpc ? 1 : 0
  name                    = var.network_name
  auto_create_subnetworks = false
}

resource "google_compute_subnetwork" "workloads" {
  count                    = var.enable_vpc ? 1 : 0
  name                     = "${var.network_name}-workloads"
  ip_cidr_range            = var.workload_subnet_cidr
  region                   = var.region
  network                  = google_compute_network.demo[0].id
  private_ip_google_access = true
}

resource "google_compute_subnetwork" "appliances" {
  count         = var.enable_vpc ? 1 : 0
  name          = "${var.network_name}-appliances"
  ip_cidr_range = var.appliance_subnet_cidr
  region        = var.region
  network       = google_compute_network.demo[0].id
}

# Per official docs (Use policy-based routes), a policy-based route can reference
# a dedicated internal IP address from the VPC network (unused or already assigned
# to an internal passthrough Network Load Balancer forwarding rule).
# Shared VIPs (SHARED_LOADBALANCER_VIP) are not supported.
resource "google_compute_address" "ilb_vip" {
  count        = var.enable_vpc && var.enable_ilb_placeholder_ip ? 1 : 0
  name         = "${var.network_name}-ilb-vip"
  region       = var.region
  subnetwork   = google_compute_subnetwork.appliances[0].id
  address_type = "INTERNAL"
  address      = var.ilb_next_hop_ip
  purpose      = "GCE_ENDPOINT"
}

# Policy-based route redirecting tagged VM TCP traffic to an internal passthrough NLB IP.
# Remember: policy-based routes are immutable after creation (delete and recreate to change).
resource "google_network_connectivity_policy_based_route" "redirect_to_ilb" {
  count       = var.enable_vpc && var.enable_pbr_ilb_redirect ? 1 : 0
  name        = "${var.network_name}-pbr-ilb-redirect"
  description = "Redirect tagged workload traffic matching source, destination, and protocol to internal passthrough NLB."
  network     = google_compute_network.demo[0].id
  priority    = var.redirect_priority

  filter {
    protocol_version = "IPV4"
    ip_protocol      = var.ip_protocol
    src_range        = var.source_range
    dest_range       = var.destination_range
  }

  virtual_machine {
    tags = var.target_tags
  }

  next_hop_ilb_ip = var.ilb_next_hop_ip
}

# Higher-priority policy-based route that skips other policy-based routes (DEFAULT_ROUTING)
# so traffic to Private Google Access VIPs (private.googleapis.com: 199.36.153.8/30)
# proceeds to normal VPC routing order per official best practices.
resource "google_network_connectivity_policy_based_route" "skip_other_pbr" {
  count       = var.enable_vpc && var.enable_pbr_skip_bypass ? 1 : 0
  name        = "${var.network_name}-pbr-skip-google-apis"
  description = "Skip other policy-based routes for Private Google Access VIP range."
  network     = google_compute_network.demo[0].id
  priority    = var.bypass_priority

  filter {
    protocol_version = "IPV4"
    ip_protocol      = "ALL"
    src_range        = var.source_range
    dest_range       = var.bypass_destination_range
  }

  virtual_machine {
    tags = var.target_tags
  }

  next_hop_other_routes = "DEFAULT_ROUTING"
}
