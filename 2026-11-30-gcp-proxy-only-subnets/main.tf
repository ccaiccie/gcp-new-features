# Safe-by-default Google Cloud proxy-only subnets lab.
# Every resource is gated behind an enable_* boolean that defaults to false.
# No billable load balancers, VMs, external IPs, or Cloud NAT resources are defined here.

resource "google_compute_network" "lab_vpc" {
  count = var.enable_vpc ? 1 : 0

  name                     = var.network_name
  auto_create_subnetworks  = false
  enable_ula_internal_ipv6 = var.enable_ula_internal_ipv6
}

# 1. ACTIVE regional proxy-only subnet (REGIONAL_MANAGED_PROXY)
# Powers regional external/internal ALB, regional external/internal proxy NLB,
# Secure Web Proxy, and Cloud DNS Outbound Endpoints (Preview).
resource "google_compute_subnetwork" "regional_proxy_active" {
  count = var.enable_vpc && var.enable_regional_proxy_subnet ? 1 : 0

  name          = var.regional_proxy_subnet_name
  region        = var.region
  network       = google_compute_network.lab_vpc[0].id
  ip_cidr_range = var.regional_proxy_cidr
  purpose       = "REGIONAL_MANAGED_PROXY"
  role          = "ACTIVE"
  stack_type    = var.proxy_subnet_stack_type
}

# 2. Optional BACKUP regional proxy-only subnet (for zero-downtime replacement)
# Official rule: a BACKUP proxy-only subnet can only be created after an ACTIVE one exists.
resource "google_compute_subnetwork" "regional_proxy_backup" {
  count = var.enable_vpc && var.enable_regional_proxy_subnet && var.enable_backup_regional_proxy_subnet ? 1 : 0

  name          = var.backup_regional_proxy_subnet_name
  region        = var.region
  network       = google_compute_network.lab_vpc[0].id
  ip_cidr_range = var.backup_regional_proxy_cidr
  purpose       = "REGIONAL_MANAGED_PROXY"
  role          = "BACKUP"
  stack_type    = var.proxy_subnet_stack_type

  depends_on = [google_compute_subnetwork.regional_proxy_active]
}

# 3. Optional ACTIVE cross-region proxy-only subnet (GLOBAL_MANAGED_PROXY)
# Powers cross-region internal Application Load Balancer and
# cross-region internal proxy Network Load Balancer.
resource "google_compute_subnetwork" "global_proxy_active" {
  count = var.enable_vpc && var.enable_global_proxy_subnet ? 1 : 0

  name          = var.global_proxy_subnet_name
  region        = var.region
  network       = google_compute_network.lab_vpc[0].id
  ip_cidr_range = var.global_proxy_cidr
  purpose       = "GLOBAL_MANAGED_PROXY"
  role          = "ACTIVE"
  stack_type    = var.proxy_subnet_stack_type
}

# 4. Optional ingress allow firewall rule so backend VMs accept connections
# sourced from the regional proxy-only subnet(s).
resource "google_compute_firewall" "allow_from_regional_proxies" {
  count = var.enable_vpc && var.enable_regional_proxy_subnet && var.enable_backend_firewall_rule ? 1 : 0

  name      = "${var.network_name}-allow-regional-proxies"
  network   = google_compute_network.lab_vpc[0].id
  direction = "INGRESS"
  priority  = 1000

  source_ranges = compact([
    var.regional_proxy_cidr,
    var.enable_backup_regional_proxy_subnet ? var.backup_regional_proxy_cidr : "",
  ])

  target_tags = var.backend_target_tags

  allow {
    protocol = "tcp"
    ports    = var.backend_ports
  }
}
