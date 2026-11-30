# ==============================================================================
# Safe-by-Default Google Cloud Router BFD Lab
#
# By default, create_cloud_router = false, create_bgp_peer = false, and
# enable_bfd = false. Running `terraform apply` with defaults creates ZERO
# Google Cloud resources and incurs ZERO charges.
#
# Prerequisites before opting in:
# 1. An existing Dedicated Interconnect or Partner Interconnect VLAN attachment
#    verified to run Cloud Interconnect Dataplane version 2 (`dataplaneVersion: 2`).
# 2. A matching on-premises router configured for BFD single-hop mode with
#    compatible timers (1000 ms transmit, 1000 ms receive, multiplier 5).
# ==============================================================================

locals {
  bfd_mode = var.enable_bfd ? "ACTIVE" : "DISABLED"
}

resource "google_compute_router" "bfd_lab" {
  count   = var.create_cloud_router ? 1 : 0
  name    = var.router_name
  region  = var.region
  network = var.network_name

  bgp {
    asn = var.cloud_router_asn
  }
}

resource "google_compute_router_interface" "interconnect_if" {
  count                   = var.create_cloud_router && var.create_bgp_peer ? 1 : 0
  name                    = var.router_interface_name
  router                  = google_compute_router.bfd_lab[0].name
  region                  = var.region
  ip_range                = var.router_interface_ip_range
  interconnect_attachment = var.interconnect_attachment_name
}

resource "google_compute_router_peer" "onprem_bfd" {
  count                     = var.create_cloud_router && var.create_bgp_peer ? 1 : 0
  name                      = var.bgp_peer_name
  router                    = google_compute_router.bfd_lab[0].name
  region                    = var.region
  peer_ip_address           = var.peer_ip_address
  peer_asn                  = var.peer_asn
  advertised_route_priority = var.advertised_route_priority
  interface                 = google_compute_router_interface.interconnect_if[0].name

  bfd {
    session_initialization_mode = local.bfd_mode
    min_transmit_interval       = var.bfd_min_transmit_interval
    min_receive_interval        = var.bfd_min_receive_interval
    multiplier                  = var.bfd_multiplier
  }
}
