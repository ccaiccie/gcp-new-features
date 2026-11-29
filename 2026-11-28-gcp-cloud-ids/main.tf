# Cloud IDS Practice Lab
#
# COST WARNING:
# Cloud IDS bills $1.50 USD per hour for each running endpoint until it is deleted,
# plus $0.07 USD per gigabyte inspected (Packet Mirroring is included in that per-GB price).
# Both enable_cloud_ids and enable_packet_mirroring default to false so a default
# terraform plan/apply will NOT create billable Cloud IDS resources.

resource "google_compute_network" "lab_vpc" {
  name                    = var.vpc_name
  auto_create_subnetworks = false
}

resource "google_compute_subnetwork" "lab_subnet" {
  name          = var.subnet_name
  ip_cidr_range = var.subnet_cidr
  region        = var.region
  network       = google_compute_network.lab_vpc.id
}

# Private Services Access allocation (RFC 1918 range required for Cloud IDS)
resource "google_compute_global_address" "psa_range" {
  count         = var.enable_cloud_ids ? 1 : 0
  name          = var.psa_range_name
  purpose       = "VPC_PEERING"
  address_type  = "INTERNAL"
  prefix_length = var.psa_prefix_length
  network       = google_compute_network.lab_vpc.id
}

resource "google_service_networking_connection" "private_service_connection" {
  count                   = var.enable_cloud_ids ? 1 : 0
  network                 = google_compute_network.lab_vpc.id
  service                 = "servicenetworking.googleapis.com"
  reserved_peering_ranges = [google_compute_global_address.psa_range[0].name]
}

# Billable Cloud IDS endpoint (zonal resource; creation typically takes 10-20 minutes)
resource "google_cloud_ids_endpoint" "lab_endpoint" {
  count             = var.enable_cloud_ids ? 1 : 0
  name              = var.endpoint_name
  location          = var.zone
  network           = google_compute_network.lab_vpc.id
  severity          = var.severity
  description       = "Practice lab Cloud IDS endpoint (delete immediately after testing)"
  threat_exceptions = var.threat_exceptions
  deletion_policy   = "DELETE"

  depends_on = [google_service_networking_connection.private_service_connection]
}

# Tightly scoped Packet Mirroring policy attached to the Cloud IDS endpoint
resource "google_compute_packet_mirroring" "lab_mirror" {
  count       = (var.enable_cloud_ids && var.enable_packet_mirroring) ? 1 : 0
  name        = var.mirror_policy_name
  region      = var.region
  description = "Tightly scoped packet mirroring policy for Cloud IDS lab"
  enable      = "TRUE"

  network {
    url = google_compute_network.lab_vpc.id
  }

  collector_ilb {
    url = google_cloud_ids_endpoint.lab_endpoint[0].endpoint_forwarding_rule
  }

  mirrored_resources {
    subnetworks {
      url = google_compute_subnetwork.lab_subnet.id
    }
    tags = var.mirror_tags
  }

  filter {
    ip_protocols = var.filter_protocols
    cidr_ranges  = var.filter_cidr_ranges
    direction    = var.filter_direction
  }
}
