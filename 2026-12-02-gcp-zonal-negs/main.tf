locals {
  create_ip_port_neg = var.enable_network && var.enable_gce_vm_ip_port_neg
  create_ip_only_neg = var.enable_network && var.enable_gce_vm_ip_neg
  create_sample_vm   = var.enable_network && var.enable_sample_endpoints && (var.enable_gce_vm_ip_port_neg || var.enable_gce_vm_ip_neg)
}

# Isolated custom-mode VPC network (zonal NEGs cannot use legacy networks)
resource "google_compute_network" "lab_vpc" {
  count                   = var.enable_network ? 1 : 0
  name                    = "${var.name_prefix}-vpc"
  auto_create_subnetworks = false
}

# Subnet in the same region as the zonal NEGs
resource "google_compute_subnetwork" "lab_subnet" {
  count         = var.enable_network ? 1 : 0
  name          = "${var.name_prefix}-subnet"
  ip_cidr_range = var.subnet_cidr
  region        = var.region
  network       = google_compute_network.lab_vpc[0].id
}

# Zonal NEG with GCE_VM_IP_PORT endpoints (for Application LBs and proxy Network LBs)
resource "google_compute_network_endpoint_group" "ip_port" {
  count                 = local.create_ip_port_neg ? 1 : 0
  name                  = "${var.name_prefix}-ip-port"
  network               = google_compute_network.lab_vpc[0].id
  subnetwork            = google_compute_subnetwork.lab_subnet[0].id
  default_port          = var.default_port
  zone                  = var.zone
  network_endpoint_type = "GCE_VM_IP_PORT"
}

# Centralized HTTP health check configured to probe each endpoint's serving port
resource "google_compute_health_check" "serving_port" {
  count = local.create_ip_port_neg ? 1 : 0
  name  = "${var.name_prefix}-hc-serving-port"

  http_health_check {
    port_specification = "USE_SERVING_PORT"
  }
}

# Zonal NEG with GCE_VM_IP endpoints (for passthrough Network LBs; default_port is not supported)
resource "google_compute_network_endpoint_group" "ip_only" {
  count                 = local.create_ip_only_neg ? 1 : 0
  name                  = "${var.name_prefix}-ip-only"
  network               = google_compute_network.lab_vpc[0].id
  subnetwork            = google_compute_subnetwork.lab_subnet[0].id
  zone                  = var.zone
  network_endpoint_type = "GCE_VM_IP"
}

# Optional sample Compute Engine VM in the same zone and subnet as the zonal NEGs
resource "google_compute_instance" "sample_vm" {
  count        = local.create_sample_vm ? 1 : 0
  name         = "${var.name_prefix}-vm-1"
  machine_type = "e2-micro"
  zone         = var.zone

  boot_disk {
    initialize_params {
      image = "debian-cloud/debian-12"
    }
  }

  network_interface {
    network    = google_compute_network.lab_vpc[0].id
    subnetwork = google_compute_subnetwork.lab_subnet[0].id
  }

  tags = ["lab-zonal-neg-backend"]
}

# Register the sample VM's primary internal IPv4 + default_port in the GCE_VM_IP_PORT NEG
resource "google_compute_network_endpoint" "ip_port_endpoint" {
  count                  = local.create_ip_port_neg && local.create_sample_vm ? 1 : 0
  network_endpoint_group = google_compute_network_endpoint_group.ip_port[0].name
  zone                   = var.zone
  instance               = google_compute_instance.sample_vm[0].name
  ip_address             = google_compute_instance.sample_vm[0].network_interface[0].network_ip
  port                   = var.default_port
}

# Register the sample VM's primary internal IPv4 (no port) in the GCE_VM_IP NEG
resource "google_compute_network_endpoint" "ip_only_endpoint" {
  count                  = local.create_ip_only_neg && local.create_sample_vm ? 1 : 0
  network_endpoint_group = google_compute_network_endpoint_group.ip_only[0].name
  zone                   = var.zone
  instance               = google_compute_instance.sample_vm[0].name
  ip_address             = google_compute_instance.sample_vm[0].network_interface[0].network_ip
}
