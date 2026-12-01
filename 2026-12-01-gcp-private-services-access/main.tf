# Safe-by-default Google Cloud Private Services Access lab.
# All enable_* flags default to false so terraform apply creates zero resources
# unless you explicitly opt in on a dedicated non-production project.

provider "google" {
  project = var.project_id
  region  = var.region
}

locals {
  create_allocated_range    = var.enable_vpc && var.enable_allocated_range
  create_private_connection = local.create_allocated_range && var.enable_private_connection
  create_routes_config      = local.create_private_connection && var.enable_export_custom_routes
  create_dns_peering        = local.create_private_connection && var.enable_peered_dns_domain
}

# 1. Optional: Enable the Service Networking API
resource "google_project_service" "servicenetworking" {
  count              = var.enable_service_networking_api ? 1 : 0
  project            = var.project_id
  service            = "servicenetworking.googleapis.com"
  disable_on_destroy = false
}

# 2. Optional: Dedicated non-production custom-mode VPC network
resource "google_compute_network" "lab_vpc" {
  count                   = var.enable_vpc ? 1 : 0
  name                    = var.network_name
  auto_create_subnetworks = false
}

resource "google_compute_subnetwork" "lab_subnet" {
  count         = var.enable_vpc ? 1 : 0
  name          = "${var.network_name}-subnet"
  ip_cidr_range = var.subnet_cidr
  region        = var.region
  network       = google_compute_network.lab_vpc[0].id
}

# 3. Optional: Allocated global internal IPv4 range for VPC_PEERING
resource "google_compute_global_address" "psa_range" {
  count         = local.create_allocated_range ? 1 : 0
  name          = var.allocated_range_name
  purpose       = "VPC_PEERING"
  address_type  = "INTERNAL"
  address       = var.allocated_range_address
  prefix_length = var.allocated_range_prefix_length
  network       = google_compute_network.lab_vpc[0].id
  description   = "Allocated range for Google-managed private services access (lab)"
}

# 4. Optional: Private services access connection (VPC Network Peering via Service Networking)
resource "google_service_networking_connection" "psa_connection" {
  count                   = local.create_private_connection ? 1 : 0
  network                 = google_compute_network.lab_vpc[0].id
  service                 = "servicenetworking.googleapis.com"
  reserved_peering_ranges = [google_compute_global_address.psa_range[0].name]

  depends_on = [google_project_service.servicenetworking]
}

# 5. Optional: Export custom routes for hybrid connectivity (Cloud VPN / Interconnect)
# Caution: Avoid exporting custom routes that overlap Private Google Access ranges,
# or enable VPC Service Controls on the connection per official docs.
resource "google_compute_network_peering_routes_config" "psa_routes" {
  count                = local.create_routes_config ? 1 : 0
  peering              = google_service_networking_connection.psa_connection[0].peering
  network              = google_compute_network.lab_vpc[0].name
  import_custom_routes = false
  export_custom_routes = true
}

# 6. Optional: Share a private Cloud DNS zone with the service producer
# Note: Cloud SQL does not support DNS peering per the official docs.
resource "google_service_networking_peered_dns_domain" "psa_dns" {
  count      = local.create_dns_peering ? 1 : 0
  project    = var.project_id
  name       = "psa-lab-dns-peering"
  network    = google_compute_network.lab_vpc[0].name
  dns_suffix = var.dns_peering_suffix
  service    = "servicenetworking.googleapis.com"

  depends_on = [google_service_networking_connection.psa_connection]
}
