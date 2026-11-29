# Safe-by-default Google Cloud Private Service Connect (PSC) Interface Lab
# Default: enable_network_attachment = false and enable_psc_interface = false
# A default `terraform apply` creates ZERO billable resources.

locals {
  create_attachment = var.enable_network_attachment
  create_producer   = var.enable_network_attachment && var.enable_psc_interface
}

# ------------------------------------------------------------------------------
# Consumer side: VPC, Subnet, and Network Attachment
# ------------------------------------------------------------------------------
resource "google_compute_network" "consumer_vpc" {
  count                   = local.create_attachment ? 1 : 0
  provider                = google.consumer
  name                    = "psc-lab-consumer-vpc"
  auto_create_subnetworks = false
}

resource "google_compute_subnetwork" "consumer_subnet" {
  count         = local.create_attachment ? 1 : 0
  provider      = google.consumer
  name          = "psc-lab-consumer-subnet"
  region        = var.region
  network       = google_compute_network.consumer_vpc[0].id
  ip_cidr_range = var.consumer_subnet_cidr
}

resource "google_compute_network_attachment" "consumer_attachment" {
  count                 = local.create_attachment ? 1 : 0
  provider              = google.consumer
  name                  = "psc-lab-network-attachment"
  region                = var.region
  connection_preference = var.connection_preference
  subnetworks           = [google_compute_subnetwork.consumer_subnet[0].id]

  producer_accept_lists = var.connection_preference == "ACCEPT_MANUAL" ? [
    var.producer_project_id
  ] : null
}

# ------------------------------------------------------------------------------
# Producer side: VPC, Subnet, and Multi-NIC VM with PSC Interface
# ------------------------------------------------------------------------------
resource "google_compute_network" "producer_vpc" {
  count                   = local.create_producer ? 1 : 0
  provider                = google.producer
  name                    = "psc-lab-producer-vpc"
  auto_create_subnetworks = false
}

resource "google_compute_subnetwork" "producer_subnet" {
  count         = local.create_producer ? 1 : 0
  provider      = google.producer
  name          = "psc-lab-producer-subnet"
  region        = var.region
  network       = google_compute_network.producer_vpc[0].id
  ip_cidr_range = var.producer_subnet_cidr
}

resource "google_compute_firewall" "producer_iap_ssh" {
  count     = local.create_producer ? 1 : 0
  provider  = google.producer
  name      = "psc-lab-allow-iap-ssh"
  network   = google_compute_network.producer_vpc[0].name
  direction = "INGRESS"

  allow {
    protocol = "tcp"
    ports    = ["22"]
  }

  # Identity-Aware Proxy (IAP) TCP forwarding range
  source_ranges = ["35.235.240.0/20"]
  target_tags   = ["psc-producer-vm"]
}

resource "google_compute_instance" "producer_vm" {
  count        = local.create_producer ? 1 : 0
  provider     = google.producer
  name         = "psc-lab-producer-vm"
  machine_type = var.machine_type
  zone         = var.zone
  tags         = ["psc-producer-vm"]

  boot_disk {
    initialize_params {
      image = "debian-cloud/debian-12"
    }
  }

  # nic0: default interface on the producer subnet (no external IP)
  network_interface {
    subnetwork = google_compute_subnetwork.producer_subnet[0].id
  }

  # Second interface: Private Service Connect interface targeting the consumer network attachment
  # Note: When use_dynamic_psc_interface = false, this creates a virtual PSC interface (nic1).
  # Dynamic PSC interfaces use vlan on the network_interface block or gcloud network-interfaces add.
  network_interface {
    network_attachment = google_compute_network_attachment.consumer_attachment[0].id
    stack_type         = "IPV4_ONLY"
  }

  allow_stopping_for_update = true
}
