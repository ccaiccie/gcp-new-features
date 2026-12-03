# Safe-by-default GCP Packet Mirroring lab.
# All enable_* flags default to false so terraform apply creates zero billable resources
# unless a student explicitly opts in.

resource "google_compute_network" "lab_vpc" {
  count                   = var.enable_network ? 1 : 0
  name                    = "${var.name_prefix}-vpc"
  auto_create_subnetworks = false
}

resource "google_compute_subnetwork" "mirrored_subnet" {
  count         = var.enable_network ? 1 : 0
  name          = "${var.name_prefix}-mirrored-subnet"
  ip_cidr_range = var.mirrored_subnet_cidr
  region        = var.region
  network       = google_compute_network.lab_vpc[0].id
}

resource "google_compute_subnetwork" "collector_subnet" {
  count         = var.enable_network ? 1 : 0
  name          = "${var.name_prefix}-collector-subnet"
  ip_cidr_range = var.collector_subnet_cidr
  region        = var.region
  network       = google_compute_network.lab_vpc[0].id
}

# Documented firewall rule: allow mirrored traffic to collector instances
# (collector VMs should have internal IP addresses only).
resource "google_compute_firewall" "allow_mirrored_to_collector" {
  count   = var.enable_network && var.enable_firewall_rules ? 1 : 0
  name    = "${var.name_prefix}-allow-mirrored-ingress"
  network = google_compute_network.lab_vpc[0].id

  direction     = "INGRESS"
  source_ranges = [var.mirrored_subnet_cidr]
  target_tags   = ["collector-vm"]

  allow {
    protocol = "all"
  }
}

# Documented firewall rule: allow Google Cloud IPv4 health check probes.
resource "google_compute_firewall" "allow_gcp_health_checks" {
  count   = var.enable_network && var.enable_firewall_rules ? 1 : 0
  name    = "${var.name_prefix}-allow-health-checks"
  network = google_compute_network.lab_vpc[0].id

  direction     = "INGRESS"
  source_ranges = ["130.211.0.0/22", "35.191.0.0/16"]
  target_tags   = ["collector-vm"]

  allow {
    protocol = "tcp"
    ports    = ["80"]
  }
}

resource "google_compute_health_check" "collector_hc" {
  count = var.enable_collector_ilb ? 1 : 0
  name  = "${var.name_prefix}-collector-hc"

  tcp_health_check {
    port = "80"
  }
}

resource "google_compute_instance_group" "collector_ig" {
  count   = var.enable_network && var.enable_collector_ilb ? 1 : 0
  name    = "${var.name_prefix}-collector-ig"
  zone    = var.zone
  network = google_compute_network.lab_vpc[0].id
}

# Official requirement: session_affinity = NONE (5-tuple hash) and subsetting disabled.
resource "google_compute_region_backend_service" "collector_backend" {
  count                 = var.enable_network && var.enable_collector_ilb ? 1 : 0
  name                  = "${var.name_prefix}-collector-backend"
  region                = var.region
  protocol              = "TCP"
  load_balancing_scheme = "INTERNAL"
  session_affinity      = "NONE"
  health_checks         = [google_compute_health_check.collector_hc[0].id]

  backend {
    group = google_compute_instance_group.collector_ig[0].id
  }
}

# Official requirement: is_mirroring_collector = true must be set at creation time.
resource "google_compute_forwarding_rule" "collector_fr" {
  count                  = var.enable_network && var.enable_collector_ilb ? 1 : 0
  name                   = "${var.name_prefix}-collector-fr"
  region                 = var.region
  load_balancing_scheme  = "INTERNAL"
  all_ports              = true
  network                = google_compute_network.lab_vpc[0].id
  subnetwork             = google_compute_subnetwork.collector_subnet[0].id
  backend_service        = google_compute_region_backend_service.collector_backend[0].id
  is_mirroring_collector = true
}

resource "google_compute_packet_mirroring" "policy" {
  count       = var.enable_network && var.enable_collector_ilb && var.enable_packet_mirroring_policy ? 1 : 0
  name        = "${var.name_prefix}-policy"
  description = "Official docs Packet Mirroring lab policy"
  region      = var.region
  priority    = 1000

  network {
    url = google_compute_network.lab_vpc[0].id
  }

  collector_ilb {
    url = google_compute_forwarding_rule.collector_fr[0].id
  }

  mirrored_resources {
    subnetworks {
      url = google_compute_subnetwork.mirrored_subnet[0].id
    }
    tags = var.mirrored_tags
  }

  filter {
    ip_protocols = var.filter_ip_protocols
    cidr_ranges  = var.filter_cidr_ranges
    direction    = var.filter_direction
  }
}
