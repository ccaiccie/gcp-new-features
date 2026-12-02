provider "google" {
  project = var.project_id
  region  = var.region
}

# 1. Required APIs (disabled by default)
resource "google_project_service" "compute_api" {
  count              = var.enable_apis ? 1 : 0
  project            = var.project_id
  service            = "compute.googleapis.com"
  disable_on_destroy = false
}

resource "google_project_service" "vpcaccess_api" {
  count              = var.enable_apis ? 1 : 0
  project            = var.project_id
  service            = "vpcaccess.googleapis.com"
  disable_on_destroy = false
}

# 2. Custom-mode VPC network and dedicated /28 PRIVATE subnet (disabled by default)
resource "google_compute_network" "lab_vpc" {
  count                   = var.enable_network ? 1 : 0
  project                 = var.project_id
  name                    = var.network_name
  auto_create_subnetworks = false
  mtu                     = 1460

  depends_on = [google_project_service.compute_api]
}

resource "google_compute_subnetwork" "connector_subnet" {
  count         = var.enable_network ? 1 : 0
  project       = var.project_id
  name          = var.subnet_name
  region        = var.region
  network       = google_compute_network.lab_vpc[0].id
  ip_cidr_range = var.subnet_cidr
  purpose       = "PRIVATE"
}

# 3. Serverless VPC Access connector (billable VM instances - disabled by default)
# WARNING: Connectors incur ongoing Compute Engine VM charges and do not scale in
# automatically after scaling out. Keep enable_connector = false unless testing in
# an isolated non-production sandbox and run terraform destroy immediately after.
resource "google_vpc_access_connector" "lab_connector" {
  count         = var.enable_connector && var.enable_network ? 1 : 0
  project       = var.project_id
  name          = var.connector_name
  region        = var.region
  machine_type  = var.machine_type
  min_instances = var.min_instances
  max_instances = var.max_instances

  subnet {
    name       = google_compute_subnetwork.connector_subnet[0].name
    project_id = var.project_id
  }

  depends_on = [google_project_service.vpcaccess_api]
}

# 4. Example restrictive firewall rule (disabled by default)
# Per official docs, custom rules restricting connector access MUST use a priority
# higher than 100 so they do not conflict with Google-managed priority 100 rules.
resource "google_compute_firewall" "allow_connector_to_internal_app" {
  count       = var.enable_restrictive_firewall && var.enable_network ? 1 : 0
  project     = var.project_id
  name        = "${var.connector_name}-allow-app-443"
  network     = google_compute_network.lab_vpc[0].id
  direction   = "INGRESS"
  priority    = 200
  source_tags = ["vpc-connector-${var.region}-${var.connector_name}"]
  target_tags = ["internal-app-backend"]

  allow {
    protocol = "tcp"
    ports    = ["443"]
  }
}
