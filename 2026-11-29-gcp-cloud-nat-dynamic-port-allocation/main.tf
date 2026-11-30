locals {
  create_vpc    = var.enable_vpc
  create_router = var.enable_vpc && var.enable_cloud_router
  create_nat    = var.enable_vpc && var.enable_cloud_router && var.enable_cloud_nat
}

resource "google_compute_network" "lab_vpc" {
  count                   = local.create_vpc ? 1 : 0
  name                    = "${var.name_prefix}-vpc"
  auto_create_subnetworks = false
}

resource "google_compute_subnetwork" "lab_subnet" {
  count                    = local.create_vpc ? 1 : 0
  name                     = "${var.name_prefix}-subnet"
  region                   = var.region
  network                  = google_compute_network.lab_vpc[0].id
  ip_cidr_range            = var.subnet_cidr
  private_ip_google_access = true
}

resource "google_compute_router" "lab_router" {
  count   = local.create_router ? 1 : 0
  name    = "${var.name_prefix}-router"
  region  = var.region
  network = google_compute_network.lab_vpc[0].id
}

resource "google_compute_router_nat" "lab_nat" {
  count  = local.create_nat ? 1 : 0
  name   = "${var.name_prefix}-nat"
  router = google_compute_router.lab_router[0].name
  region = google_compute_router.lab_router[0].region

  nat_ip_allocate_option             = "AUTO_ONLY"
  source_subnetwork_ip_ranges_to_nat = "LIST_OF_SUBNETWORKS"

  subnetwork {
    name                    = google_compute_subnetwork.lab_subnet[0].id
    source_ip_ranges_to_nat = ["ALL_IP_RANGES"]
  }

  # Public NAT defaults to static port allocation (enable_dynamic_port_allocation = false)
  # and endpoint-independent mapping disabled (enable_endpoint_independent_mapping = false).
  # Never enable both DPA and EIM on the same gateway.
  enable_dynamic_port_allocation      = var.enable_dynamic_port_allocation
  enable_endpoint_independent_mapping = var.enable_endpoint_independent_mapping

  min_ports_per_vm = var.min_ports_per_vm
  max_ports_per_vm = var.enable_dynamic_port_allocation ? var.max_ports_per_vm : null

  tcp_established_idle_timeout_sec = var.tcp_established_idle_timeout_sec
  tcp_transitory_idle_timeout_sec  = var.tcp_transitory_idle_timeout_sec
  tcp_time_wait_timeout_sec        = var.tcp_time_wait_timeout_sec
  udp_idle_timeout_sec             = var.udp_idle_timeout_sec
  icmp_idle_timeout_sec            = var.icmp_idle_timeout_sec

  log_config {
    enable = true
    filter = "ERRORS_ONLY"
  }

  lifecycle {
    precondition {
      condition     = !(var.enable_dynamic_port_allocation && var.enable_endpoint_independent_mapping)
      error_message = "Cloud NAT does not allow enable_dynamic_port_allocation and enable_endpoint_independent_mapping to be true at the same time."
    }

    precondition {
      condition     = !var.enable_dynamic_port_allocation || (var.max_ports_per_vm > var.min_ports_per_vm)
      error_message = "When enable_dynamic_port_allocation is true, max_ports_per_vm must be greater than min_ports_per_vm."
    }
  }
}
