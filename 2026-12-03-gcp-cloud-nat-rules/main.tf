locals {
  create_nat = var.enable_vpc && var.enable_nat_gateway
}

resource "google_compute_network" "lab_vpc" {
  count                   = var.enable_vpc ? 1 : 0
  name                    = "${var.name_prefix}-vpc"
  auto_create_subnetworks = false
}

resource "google_compute_subnetwork" "lab_subnet" {
  count         = var.enable_vpc ? 1 : 0
  name          = "${var.name_prefix}-subnet-a"
  region        = var.region
  network       = google_compute_network.lab_vpc[0].id
  ip_cidr_range = var.subnet_cidr
}

resource "google_compute_router" "lab_router" {
  count   = var.enable_vpc ? 1 : 0
  name    = "${var.name_prefix}-router"
  region  = var.region
  network = google_compute_network.lab_vpc[0].id
}

# Manual external IPv4 addresses (required: NAT rules require MANUAL_ONLY and non-overlapping IPs)
resource "google_compute_address" "default_rule_ip" {
  count        = local.create_nat ? 1 : 0
  name         = "${var.name_prefix}-ip-default"
  region       = var.region
  network_tier = "PREMIUM"
}

resource "google_compute_address" "dest_rule_100_ip" {
  count        = local.create_nat && var.enable_destination_rules ? 1 : 0
  name         = "${var.name_prefix}-ip-dest-100"
  region       = var.region
  network_tier = "PREMIUM"
}

resource "google_compute_address" "dest_rule_200_ip" {
  count        = local.create_nat && var.enable_destination_rules ? 1 : 0
  name         = "${var.name_prefix}-ip-dest-200"
  region       = var.region
  network_tier = "PREMIUM"
}

resource "google_compute_address" "source_rule_300_ip" {
  count        = local.create_nat && var.enable_source_rules ? 1 : 0
  name         = "${var.name_prefix}-ip-src-300"
  region       = var.region
  network_tier = "PREMIUM"
}

resource "google_compute_router_nat" "lab_nat" {
  count  = local.create_nat ? 1 : 0
  name   = "${var.name_prefix}-gateway"
  router = google_compute_router.lab_router[0].name
  region = var.region

  # Official specification: Cloud NAT rules require MANUAL_ONLY and EIM disabled.
  nat_ip_allocate_option              = "MANUAL_ONLY"
  nat_ips                             = [google_compute_address.default_rule_ip[0].self_link]
  enable_endpoint_independent_mapping = false
  min_ports_per_vm                    = var.min_ports_per_vm

  source_subnetwork_ip_ranges_to_nat = "LIST_OF_SUBNETWORKS"

  subnetwork {
    name                    = google_compute_subnetwork.lab_subnet[0].id
    source_ip_ranges_to_nat = ["ALL_IP_RANGES"]
  }

  # Destination-based rule 100: match single RFC 5737 test IPv4 destination
  dynamic "rules" {
    for_each = var.enable_destination_rules ? [1] : []
    content {
      rule_number = 100
      description = "Use dedicated NAT IP for destination 198.51.100.10"
      match       = "destination.ip == \"198.51.100.10\""
      action {
        source_nat_active_ips = [google_compute_address.dest_rule_100_ip[0].self_link]
      }
    }
  }

  # Destination-based rule 200: match RFC 5737 test IPv4 CIDR destination
  dynamic "rules" {
    for_each = var.enable_destination_rules ? [1] : []
    content {
      rule_number = 200
      description = "Use dedicated NAT IP for destination range 198.51.100.20/30"
      match       = "inIpRange(destination.ip, \"198.51.100.20/30\")"
      action {
        source_nat_active_ips = [google_compute_address.dest_rule_200_ip[0].self_link]
      }
    }
  }

  # Source-based rule 300: match specific source IPv4 CIDR (cannot combine source & destination in one Public NAT rule)
  dynamic "rules" {
    for_each = var.enable_source_rules ? [1] : []
    content {
      rule_number = 300
      description = "Use dedicated NAT IP for source range 10.10.1.0/25"
      match       = "inIpRange(source.ip, \"10.10.1.0/25\")"
      action {
        source_nat_active_ips = [google_compute_address.source_rule_300_ip[0].self_link]
      }
    }
  }
}
