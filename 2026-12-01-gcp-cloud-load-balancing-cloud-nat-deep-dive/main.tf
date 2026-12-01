locals {
  create_network = var.enable_load_balancer || var.enable_cloud_nat
}

# ---------------------------------------------------------------------------
# Shared VPC & Subnet Skeleton (created only if a billable module is opted in)
# ---------------------------------------------------------------------------
resource "google_compute_network" "lab" {
  count                   = local.create_network ? 1 : 0
  name                    = "${var.name_prefix}-vpc"
  auto_create_subnetworks = false
}

resource "google_compute_subnetwork" "lab" {
  count                    = local.create_network ? 1 : 0
  name                     = "${var.name_prefix}-subnet"
  region                   = var.region
  network                  = google_compute_network.lab[0].id
  ip_cidr_range            = var.subnet_cidr
  private_ip_google_access = true
}

# ---------------------------------------------------------------------------
# Part 1: Internal Passthrough Network Load Balancer Skeleton
# Billable forwarding rule is gated behind var.enable_load_balancer (default false)
# ---------------------------------------------------------------------------
resource "google_compute_firewall" "allow_health_checks" {
  count   = var.enable_load_balancer ? 1 : 0
  name    = "${var.name_prefix}-allow-hc"
  network = google_compute_network.lab[0].id

  direction = "INGRESS"
  # Official IPv4 health check probe range for internal passthrough NLB backends
  source_ranges = ["35.191.0.0/16"]
  target_tags   = ["ilb-backend"]

  allow {
    protocol = "tcp"
    ports    = ["80"]
  }
}

resource "google_compute_region_health_check" "ilb_tcp" {
  count  = var.enable_load_balancer ? 1 : 0
  name   = "${var.name_prefix}-ilb-hc"
  region = var.region

  check_interval_sec  = 5
  timeout_sec         = 5
  healthy_threshold   = 2
  unhealthy_threshold = 2

  tcp_health_check {
    port = 80
  }

  log_config {
    enable = true
  }
}

resource "google_compute_region_backend_service" "ilb" {
  count                 = var.enable_load_balancer ? 1 : 0
  name                  = "${var.name_prefix}-ilb-backend-svc"
  region                = var.region
  protocol              = "TCP"
  load_balancing_scheme = "INTERNAL"
  network               = google_compute_network.lab[0].id
  health_checks         = [google_compute_region_health_check.ilb_tcp[0].id]
  session_affinity      = "NONE"

  # Attach your primary (and optional failover) instance groups or GCE_VM_IP zonal NEGs here.
  # Example:
  # backend {
  #   group    = google_compute_instance_group.primary.id
  #   failover = false
  # }
}

resource "google_compute_forwarding_rule" "ilb" {
  count                 = var.enable_load_balancer ? 1 : 0
  name                  = "${var.name_prefix}-ilb-fwd-rule"
  region                = var.region
  load_balancing_scheme = "INTERNAL"
  ip_protocol           = "TCP"
  ports                 = ["80"]
  network               = google_compute_network.lab[0].id
  subnetwork            = google_compute_subnetwork.lab[0].id
  backend_service       = google_compute_region_backend_service.ilb[0].id
  allow_global_access   = false
}

# ---------------------------------------------------------------------------
# Part 2: Cloud Router + Cloud NAT Skeleton (Manual NAT IPs + Logging)
# Billable NAT gateway & static IPs are gated behind var.enable_cloud_nat (default false)
# ---------------------------------------------------------------------------
resource "google_compute_router" "nat_router" {
  count   = var.enable_cloud_nat ? 1 : 0
  name    = "${var.name_prefix}-router"
  region  = var.region
  network = google_compute_network.lab[0].id
}

resource "google_compute_address" "nat_ip" {
  count        = var.enable_cloud_nat ? var.nat_manual_ip_count : 0
  name         = "${var.name_prefix}-nat-ip-${count.index}"
  region       = var.region
  address_type = "EXTERNAL"
  network_tier = "PREMIUM"

  lifecycle {
    create_before_destroy = true
  }
}

resource "google_compute_router_nat" "outbound" {
  count  = var.enable_cloud_nat ? 1 : 0
  name   = "${var.name_prefix}-cloud-nat"
  router = google_compute_router.nat_router[0].name
  region = google_compute_router.nat_router[0].region

  nat_ip_allocate_option = "MANUAL_ONLY"
  nat_ips                = google_compute_address.nat_ip[*].self_link

  source_subnetwork_ip_ranges_to_nat = "LIST_OF_SUBNETWORKS"
  subnetwork {
    name                    = google_compute_subnetwork.lab[0].id
    source_ip_ranges_to_nat = ["ALL_IP_RANGES"]
  }

  enable_dynamic_port_allocation = var.enable_dynamic_port_allocation
  min_ports_per_vm               = var.nat_min_ports_per_vm
  max_ports_per_vm               = var.enable_dynamic_port_allocation ? var.nat_max_ports_per_vm : null

  log_config {
    enable = true
    filter = var.nat_log_filter
  }
}
