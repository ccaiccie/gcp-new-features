# Safe-by-default lab for Google Cloud Router Custom Advertised Routes.
# Both enable_network and enable_router default to false, so running
# `terraform apply` creates ZERO resources unless you explicitly opt in.
# No billable Interconnect VLAN attachments or HA VPN tunnels are created.

resource "google_compute_network" "lab_vpc" {
  count = var.enable_network ? 1 : 0

  name                    = var.network_name
  auto_create_subnetworks = false
  routing_mode            = var.routing_mode
}

resource "google_compute_router" "lab_router" {
  count = var.enable_network && var.enable_router ? 1 : 0

  name    = var.router_name
  region  = var.region
  network = google_compute_network.lab_vpc[0].id

  bgp {
    asn            = var.router_asn
    advertise_mode = var.advertise_mode

    advertised_groups = (
      var.advertise_mode == "CUSTOM" && var.include_all_subnets
      ? ["ALL_SUBNETS"]
      : []
    )

    dynamic "advertised_ip_ranges" {
      for_each = var.advertise_mode == "CUSTOM" ? var.custom_advertised_ip_ranges : []
      content {
        range       = advertised_ip_ranges.value.range
        description = advertised_ip_ranges.value.description
      }
    }
  }
}

# -----------------------------------------------------------------------------
# Reference pattern: Per-BGP-Session Override & Advertised Route Priority (MED)
# -----------------------------------------------------------------------------
# A google_compute_router_peer requires an active interface bound to a Cloud
# Interconnect VLAN attachment or HA VPN tunnel, so it is shown here as a
# reference pattern and is NOT provisioned by this zero-cost lab:
#
# resource "google_compute_router_peer" "primary_peer" {
#   name                      = "primary-bgp-peer"
#   router                    = google_compute_router.lab_router[0].name
#   region                    = var.region
#   interface                 = "if-primary-tunnel-or-vlan"
#   peer_ip_address           = "169.254.1.2"
#   peer_asn                  = 65001
#   advertised_route_priority = 100 # Lower MED wins (0-65535; keep 0-200 for regional preference)
#   advertise_mode            = "CUSTOM"
#   advertised_groups         = ["ALL_SUBNETS"]
#
#   advertised_ip_ranges {
#     range       = "199.36.153.4/30"
#     description = "Private Google Access restricted VIPs"
#   }
# }
