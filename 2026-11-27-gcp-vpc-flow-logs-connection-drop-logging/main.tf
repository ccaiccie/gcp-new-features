# Enable required APIs (Compute Engine and Network Management)
resource "google_project_service" "compute" {
  service            = "compute.googleapis.com"
  disable_on_destroy = false
}

resource "google_project_service" "networkmanagement" {
  service            = "networkmanagement.googleapis.com"
  disable_on_destroy = false
}

# Custom-mode VPC and single regional subnet
resource "google_compute_network" "lab_vpc" {
  name                    = "${var.prefix}-vpc"
  auto_create_subnetworks = false
  depends_on              = [google_project_service.compute]
}

resource "google_compute_subnetwork" "lab_subnet" {
  name                     = "${var.prefix}-subnet"
  ip_cidr_range            = var.subnet_cidr
  region                   = var.region
  network                  = google_compute_network.lab_vpc.id
  private_ip_google_access = true
}

# Firewall rules:
# 1. Allow SSH via Identity-Aware Proxy (IAP) so VMs need no public IPs
resource "google_compute_firewall" "allow_iap_ssh" {
  name      = "${var.prefix}-allow-iap-ssh"
  network   = google_compute_network.lab_vpc.name
  direction = "INGRESS"
  priority  = 1000

  allow {
    protocol = "tcp"
    ports    = ["22"]
  }

  source_ranges = ["35.235.240.0/20"]
}

# 2. Allow internal lab traffic between client-vm and target-vm
resource "google_compute_firewall" "allow_internal" {
  name      = "${var.prefix}-allow-internal"
  network   = google_compute_network.lab_vpc.name
  direction = "INGRESS"
  priority  = 1000

  allow {
    protocol = "tcp"
    ports    = ["80", "443", "8080"]
  }

  allow {
    protocol = "icmp"
  }

  source_ranges = [var.subnet_cidr]
}

# 3. Deliberate egress deny rule on TCP 8443 from client-vm to generate FIREWALL_DENY drop records
resource "google_compute_firewall" "deny_egress_8443" {
  name      = "${var.prefix}-deny-egress-8443"
  network   = google_compute_network.lab_vpc.name
  direction = "EGRESS"
  priority  = 900

  deny {
    protocol = "tcp"
    ports    = ["8443"]
  }

  destination_ranges = ["0.0.0.0/0"]
  target_tags        = ["flow-client"]
}

# Cloud Router + Cloud NAT with a deliberately small min_ports_per_vm to demonstrate NAT_OUT_OF_PORTS
resource "google_compute_router" "lab_router" {
  name    = "${var.prefix}-router"
  region  = var.region
  network = google_compute_network.lab_vpc.id
}

resource "google_compute_router_nat" "lab_nat" {
  name                               = "${var.prefix}-nat"
  router                             = google_compute_router.lab_router.name
  region                             = var.region
  nat_ip_allocate_option             = "AUTO_ONLY"
  source_subnetwork_ip_ranges_to_nat = "LIST_OF_SUBNETWORKS"

  subnetwork {
    name                    = google_compute_subnetwork.lab_subnet.id
    source_ip_ranges_to_nat = ["ALL_IP_RANGES"]
  }

  # Static port allocation with a tiny per-VM budget (64 ports) so parallel outbound
  # connections quickly trigger NAT_OUT_OF_PORTS in VPC Flow Logs dropped-traffic records.
  enable_dynamic_port_allocation = false
  min_ports_per_vm               = var.nat_min_ports_per_vm
}

# Two private VM instances (no external IPs; outbound internet uses Cloud NAT)
resource "google_compute_instance" "client_vm" {
  name         = "${var.prefix}-client"
  machine_type = var.machine_type
  zone         = var.zone
  tags         = ["flow-client"]

  boot_disk {
    initialize_params {
      image = "debian-cloud/debian-12"
    }
  }

  network_interface {
    subnetwork = google_compute_subnetwork.lab_subnet.id
  }

  metadata_startup_script = <<-EOT
    #!/bin/bash
    apt-get update -qq && apt-get install -y -qq curl netcat-openbsd >/dev/null 2>&1 || true
  EOT
}

resource "google_compute_instance" "target_vm" {
  name         = "${var.prefix}-target"
  machine_type = var.machine_type
  zone         = var.zone
  tags         = ["flow-target"]

  boot_disk {
    initialize_params {
      image = "debian-cloud/debian-12"
    }
  }

  network_interface {
    subnetwork = google_compute_subnetwork.lab_subnet.id
  }

  # Lightweight HTTP listener on port 8080 for internal TCP connection-logging tests
  metadata_startup_script = <<-EOT
    #!/bin/bash
    nohup python3 -m http.server 8080 >/var/log/lab-http.log 2>&1 &
  EOT
}

# Network Management API VPC Flow Logs configuration — Subnet scope (ENABLED)
# KNOWN PROVIDER GAP (as of Nov 27, 2026): google_network_management_vpc_flow_logs_config
# does not yet expose a TCP connection logging argument. Enable TCP connection logging
# after apply using gcloud or the Network Management REST API (see README.md).
resource "google_network_management_vpc_flow_logs_config" "subnet_config" {
  vpc_flow_logs_config_id = "${var.prefix}-subnet-flows"
  location                = "global"
  subnet                  = "projects/${var.project_id}/regions/${var.region}/subnetworks/${google_compute_subnetwork.lab_subnet.name}"
  state                   = "ENABLED"
  aggregation_interval    = var.aggregation_interval
  flow_sampling           = var.flow_sampling
  metadata                = var.metadata
  filter_expr             = var.subnet_filter_expr

  depends_on = [google_project_service.networkmanagement]
}

# Network Management API VPC Flow Logs configuration — VPC Network scope
# Defaults to DISABLED so you do not generate duplicate logs alongside subnet_config.
# Set network_flow_logs_state = "ENABLED" (and pause subnet_config) to test network scope.
resource "google_network_management_vpc_flow_logs_config" "network_config" {
  vpc_flow_logs_config_id = "${var.prefix}-network-flows"
  location                = "global"
  network                 = "projects/${var.project_id}/global/networks/${google_compute_network.lab_vpc.name}"
  state                   = var.network_flow_logs_state
  aggregation_interval    = var.aggregation_interval
  flow_sampling           = var.flow_sampling
  metadata                = var.metadata
  filter_expr             = var.network_filter_expr

  depends_on = [google_project_service.networkmanagement]
}
