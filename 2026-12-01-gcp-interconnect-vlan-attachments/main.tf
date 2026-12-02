# Safe-by-default Dedicated Interconnect VLAN Attachment Lab
#
# By default, all enable_* flags are false and `terraform apply` creates ZERO
# resources and incurs ZERO charges.
#
# WARNING: Never point this lab at a production Dedicated Interconnect or
# modify production VLAN attachments. Billing for a VLAN attachment starts when
# you create it and stops when you delete it.

locals {
  create_vpc_and_router  = var.enable_vpc_and_router
  create_vlan_attachment = var.enable_vpc_and_router && var.enable_vlan_attachment && var.interconnect_self_link != ""
  create_bgp_session     = local.create_vlan_attachment && var.enable_bgp_session
}

resource "google_compute_network" "lab_vpc" {
  count                   = local.create_vpc_and_router ? 1 : 0
  name                    = var.vpc_name
  auto_create_subnetworks = false
  routing_mode            = var.vpc_routing_mode
  mtu                     = var.vpc_mtu
}

resource "google_compute_router" "lab_router" {
  count   = local.create_vpc_and_router ? 1 : 0
  name    = var.router_name
  region  = var.region
  network = google_compute_network.lab_vpc[0].id

  bgp {
    asn = var.cloud_router_asn
  }
}

resource "google_compute_interconnect_attachment" "dedicated_vlan" {
  count         = local.create_vlan_attachment ? 1 : 0
  name          = var.attachment_name
  region        = var.region
  type          = "DEDICATED"
  interconnect  = var.interconnect_self_link
  router        = google_compute_router.lab_router[0].id
  bandwidth     = var.attachment_bandwidth
  mtu           = tostring(var.vpc_mtu)
  stack_type    = var.attachment_stack_type
  vlan_tag8021q = var.vlan_tag8021q

  candidate_subnets = length(var.candidate_subnets) > 0 ? var.candidate_subnets : null
  admin_enabled     = true
  description       = "Lab Dedicated Interconnect VLAN attachment (safe-by-default opt-in)"
}

resource "google_compute_router_interface" "vlan_ipv4_if" {
  count                   = local.create_bgp_session ? 1 : 0
  name                    = "${var.attachment_name}-if-v4"
  router                  = google_compute_router.lab_router[0].name
  region                  = var.region
  interconnect_attachment = google_compute_interconnect_attachment.dedicated_vlan[0].name
}

resource "google_compute_router_peer" "vlan_ipv4_peer" {
  count                     = local.create_bgp_session ? 1 : 0
  name                      = "${var.attachment_name}-peer-v4"
  router                    = google_compute_router.lab_router[0].name
  region                    = var.region
  interface                 = google_compute_router_interface.vlan_ipv4_if[0].name
  peer_asn                  = var.peer_asn
  advertised_route_priority = var.advertised_route_priority
  peer_ip_address           = split("/", google_compute_interconnect_attachment.dedicated_vlan[0].customer_router_ip_address)[0]
}
