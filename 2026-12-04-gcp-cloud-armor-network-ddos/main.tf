# Safe-by-default lab for Google Cloud Armor Network DDoS Protection
# and Network Edge Security Policies.
#
# All enable_* flags default to false so terraform apply creates ZERO
# billable resources unless a student explicitly opts in.
#
# IMPORTANT: Cloud Armor Enterprise is a paid subscription. This lab NEVER
# enrolls a project in Cloud Armor Enterprise. You must have an active
# Cloud Armor Enterprise subscription and project enrollment before enabling
# Advanced network DDoS protection or custom network edge rules.

locals {
  required_apis = toset([
    "compute.googleapis.com",
    "networksecurity.googleapis.com",
  ])
}

resource "google_project_service" "required" {
  for_each = var.enable_project_services ? local.required_apis : toset([])

  project            = var.project_id
  service            = each.value
  disable_on_destroy = false
}

# ---------------------------------------------------------------------------
# 1. Regional CLOUD_ARMOR_NETWORK policy for Advanced Network DDoS protection
#    Note: Per official documentation, a policy used for Advanced network DDoS
#    protection cannot take custom rules; custom rules require a separate policy.
# ---------------------------------------------------------------------------
resource "google_compute_region_security_policy" "network_ddos" {
  count = var.enable_network_edge_policy ? 1 : 0

  project     = var.project_id
  region      = var.region
  name        = var.ddos_policy_name
  description = "Regional CLOUD_ARMOR_NETWORK policy for network DDoS protection (safe lab)."
  type        = "CLOUD_ARMOR_NETWORK"

  ddos_protection_config {
    ddos_protection = var.ddos_protection_mode
  }

  depends_on = [google_project_service.required]
}

# ---------------------------------------------------------------------------
# 2. Regional Network Edge Security Service referencing the DDoS policy
#    Attaching the policy here activates Advanced network DDoS protection for
#    regional external passthrough Network Load Balancers, protocol forwarding,
#    and VMs with public IP addresses in var.region.
# ---------------------------------------------------------------------------
resource "google_compute_network_edge_security_service" "regional_service" {
  count = (var.enable_network_edge_policy && var.enable_network_edge_service) ? 1 : 0

  project         = var.project_id
  region          = var.region
  name            = var.edge_service_name
  description     = "Regional network edge security service activating network DDoS protection."
  security_policy = google_compute_region_security_policy.network_ddos[0].self_link

  depends_on = [google_compute_region_security_policy.network_ddos]
}

# ---------------------------------------------------------------------------
# 3. Separate Regional CLOUD_ARMOR_NETWORK policy for Custom Rules &
#    Byte-Offset Filtering (up to 8 user-defined fields per policy, 1-4 bytes)
# ---------------------------------------------------------------------------
resource "google_compute_region_security_policy" "custom_rules" {
  count = var.enable_custom_rules_policy ? 1 : 0

  project     = var.project_id
  region      = var.region
  name        = var.custom_rules_policy_name
  description = "Separate CLOUD_ARMOR_NETWORK policy for custom edge rules and byte-offset filtering."
  type        = "CLOUD_ARMOR_NETWORK"

  user_defined_fields {
    name   = "udp_sig_offset_8"
    base   = "UDP"
    offset = 8
    size   = 2
    mask   = "0xFFFF"
  }

  user_defined_fields {
    name   = "tcp_sig_offset_20"
    base   = "TCP"
    offset = 20
    size   = 4
    mask   = "0xFFFFFFFF"
  }

  depends_on = [
    google_project_service.required,
    google_compute_network_edge_security_service.regional_service,
  ]
}

# Default rule (priority 2147483647) changed from allow to deny per official guide.
resource "google_compute_region_security_policy_rule" "custom_default_deny" {
  count = var.enable_custom_rules_policy ? 1 : 0

  project         = var.project_id
  region          = var.region
  security_policy = google_compute_region_security_policy.custom_rules[0].name
  description     = "Default deny rule for traffic not matched by explicit allow rules."
  priority        = 2147483647
  action          = "deny"
  preview         = var.custom_rule_preview

  match {
    versioned_expr = "SRC_IPS_V1"
    config {
      src_ip_ranges = ["*"]
    }
  }
}

# Sample custom allow rule using RFC 5737 documentation source CIDRs and a byte-offset UDF.
resource "google_compute_region_security_policy_rule" "allow_trusted_udp_sig" {
  count = var.enable_custom_rules_policy ? 1 : 0

  project         = var.project_id
  region          = var.region
  security_policy = google_compute_region_security_policy.custom_rules[0].name
  description     = "Allow trusted RFC 5737 source ranges matching sample UDP byte-offset signature."
  priority        = 1000
  action          = "allow"
  preview         = var.custom_rule_preview

  network_match {
    src_ip_ranges = var.allowed_source_cidrs
    ip_protocols  = ["udp"]
    dest_ports    = ["443"]

    user_defined_fields {
      name   = "udp_sig_offset_8"
      values = ["0x1234"]
    }
  }
}

# ---------------------------------------------------------------------------
# 4. Optional isolated VPC + e2-micro VM placeholder (disabled by default)
#    Demonstrates a VM with a public IP that can be attached to the custom
#    network edge policy using gcloud beta compute instances network-interfaces update.
#    Note: VM instances using Dynamic NICs are not supported.
# ---------------------------------------------------------------------------
resource "google_compute_network" "lab_vpc" {
  count = var.enable_vm_attachment ? 1 : 0

  project                 = var.project_id
  name                    = "lab-armor-edge-vpc"
  auto_create_subnetworks = false

  depends_on = [google_project_service.required]
}

resource "google_compute_subnetwork" "lab_subnet" {
  count = var.enable_vm_attachment ? 1 : 0

  project       = var.project_id
  name          = "lab-armor-edge-subnet"
  region        = var.region
  network       = google_compute_network.lab_vpc[0].id
  ip_cidr_range = "192.0.2.0/24"
}

resource "google_compute_instance" "lab_vm" {
  count = var.enable_vm_attachment ? 1 : 0

  project      = var.project_id
  name         = "lab-armor-edge-vm"
  machine_type = "e2-micro"
  zone         = var.zone

  boot_disk {
    initialize_params {
      image = "projects/debian-cloud/global/images/family/debian-12"
    }
  }

  network_interface {
    subnetwork = google_compute_subnetwork.lab_subnet[0].id
    access_config {}
  }

  metadata = {
    enable-oslogin = "TRUE"
  }
}
