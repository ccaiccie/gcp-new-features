locals {
  create_network = var.enable_network
  create_dns     = var.enable_network && var.enable_dns
  create_router  = var.enable_network && var.enable_router
}

# ==============================================================================
# 1. VPC Network and Subnet (gated by var.enable_network)
# ==============================================================================

resource "google_compute_network" "hybrid_vpc" {
  count = local.create_network ? 1 : 0

  name                    = var.network_name
  auto_create_subnetworks = false
  routing_mode            = var.dynamic_routing_mode
  description             = "VPC network for Google Cloud DNS and Cloud Router hybrid lab"
}

resource "google_compute_subnetwork" "hybrid_subnet" {
  count = local.create_network ? 1 : 0

  name          = "${var.network_name}-subnet-1"
  ip_cidr_range = var.subnet_cidr
  region        = var.region
  network       = google_compute_network.hybrid_vpc[0].id
}

# ==============================================================================
# 2. Cloud DNS: Private Zone, Records, Inbound Server Policy, Forwarding Zone
#    (gated by var.enable_network && var.enable_dns)
# ==============================================================================

resource "google_dns_managed_zone" "private_zone" {
  count = local.create_dns ? 1 : 0

  name        = "lab-example-internal"
  dns_name    = var.private_zone_dns_name
  description = "Private DNS zone scoped to the hybrid lab VPC"
  visibility  = "private"

  private_visibility_config {
    networks {
      network_url = google_compute_network.hybrid_vpc[0].id
    }
  }
}

resource "google_dns_record_set" "app_a" {
  count = local.create_dns ? 1 : 0

  managed_zone = google_dns_managed_zone.private_zone[0].name
  name         = "app.${var.private_zone_dns_name}"
  type         = "A"
  ttl          = 300
  rrdatas      = ["10.10.0.10"]
}

resource "google_dns_record_set" "db_a" {
  count = local.create_dns ? 1 : 0

  managed_zone = google_dns_managed_zone.private_zone[0].name
  name         = "db.${var.private_zone_dns_name}"
  type         = "A"
  ttl          = 300
  rrdatas      = ["10.10.0.20"]
}

resource "google_dns_record_set" "api_cname" {
  count = local.create_dns ? 1 : 0

  managed_zone = google_dns_managed_zone.private_zone[0].name
  name         = "api.${var.private_zone_dns_name}"
  type         = "CNAME"
  ttl          = 300
  rrdatas      = ["app.${var.private_zone_dns_name}"]
}

resource "google_dns_record_set" "zone_txt" {
  count = local.create_dns ? 1 : 0

  managed_zone = google_dns_managed_zone.private_zone[0].name
  name         = var.private_zone_dns_name
  type         = "TXT"
  ttl          = 300
  rrdatas      = ["\"v=lab-example-internal\""]
}

resource "google_dns_policy" "inbound_forwarding" {
  count = local.create_dns ? 1 : 0

  name                      = "hybrid-lab-inbound-policy"
  description               = "Enables Cloud DNS inbound query forwarding and query logging for the lab VPC"
  enable_inbound_forwarding = true
  enable_logging            = true

  networks {
    network_url = google_compute_network.hybrid_vpc[0].id
  }
}

resource "google_dns_managed_zone" "forwarding_zone" {
  count = local.create_dns ? 1 : 0

  name        = "onprem-example-com"
  dns_name    = var.forwarding_zone_dns_name
  description = "Outbound forwarding zone to on-premises DNS servers over private routing"
  visibility  = "private"

  private_visibility_config {
    networks {
      network_url = google_compute_network.hybrid_vpc[0].id
    }
  }

  forwarding_config {
    dynamic "target_name_servers" {
      for_each = var.onprem_dns_targets
      content {
        ipv4_address    = target_name_servers.value
        forwarding_path = "private"
      }
    }
  }
}

# ==============================================================================
# 3. Cloud Router, HA VPN Gateway/Tunnel, and BGP Session Configuration
#    (gated by var.enable_network && var.enable_router)
# ==============================================================================

resource "google_compute_router" "hybrid_router" {
  count = local.create_router ? 1 : 0

  name        = "${var.network_name}-router"
  region      = var.region
  network     = google_compute_network.hybrid_vpc[0].id
  description = "Cloud Router BGP speaker advertising VPC subnets and Cloud DNS outbound egress range"

  bgp {
    asn                = var.cloud_router_asn
    keepalive_interval = 20
    advertise_mode     = "CUSTOM"
    advertised_groups  = ["ALL_SUBNETS"]

    advertised_ip_ranges {
      range       = "35.199.192.0/19"
      description = "Cloud DNS outbound forwarding source range for return routing"
    }
  }
}

resource "google_compute_ha_vpn_gateway" "hybrid_vpn" {
  count = local.create_router ? 1 : 0

  name    = "${var.network_name}-ha-vpn"
  region  = var.region
  network = google_compute_network.hybrid_vpc[0].id
}

resource "google_compute_external_vpn_gateway" "onprem_gateway" {
  count = local.create_router ? 1 : 0

  name            = "${var.network_name}-onprem-gw"
  redundancy_type = "SINGLE_IP_INTERNALLY_REDUNDANT"
  description     = "Example on-premises peer VPN gateway using an RFC 5737 documentation IP"

  interface {
    id         = 0
    ip_address = var.peer_gateway_ip
  }
}

resource "google_compute_vpn_tunnel" "to_onprem" {
  count = local.create_router ? 1 : 0

  name                            = "${var.network_name}-tunnel-0"
  region                          = var.region
  vpn_gateway                     = google_compute_ha_vpn_gateway.hybrid_vpn[0].id
  vpn_gateway_interface           = 0
  peer_external_gateway           = google_compute_external_vpn_gateway.onprem_gateway[0].id
  peer_external_gateway_interface = 0
  router                          = google_compute_router.hybrid_router[0].id
  ike_version                     = 2
  shared_secret                   = var.vpn_shared_secret
}

resource "google_compute_router_interface" "bgp_if0" {
  count = local.create_router ? 1 : 0

  name       = "if-tunnel-0"
  router     = google_compute_router.hybrid_router[0].name
  region     = var.region
  ip_range   = var.bgp_interface_cidr
  vpn_tunnel = google_compute_vpn_tunnel.to_onprem[0].name
}

resource "google_compute_router_peer" "onprem_peer0" {
  count = local.create_router ? 1 : 0

  name                      = "bgp-peer-onprem-0"
  router                    = google_compute_router.hybrid_router[0].name
  region                    = var.region
  interface                 = google_compute_router_interface.bgp_if0[0].name
  peer_ip_address           = var.bgp_peer_ip
  peer_asn                  = var.peer_asn
  advertised_route_priority = var.bgp_advertised_route_priority

  bfd {
    session_initialization_mode = "PASSIVE"
    min_transmit_interval       = 1000
    min_receive_interval        = 1000
    multiplier                  = 5
  }
}
