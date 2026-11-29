# ------------------------------------------------------------------------------
# Custom VPC network, private subnet, Cloud Router, and Cloud NAT
# ------------------------------------------------------------------------------
resource "google_compute_network" "lab_vpc" {
  name                                      = "${var.prefix}-vpc"
  auto_create_subnetworks                   = false
  network_firewall_policy_enforcement_order = "BEFORE_CLASSIC_FIREWALL"
}

resource "google_compute_subnetwork" "lab_subnet" {
  name                     = "${var.prefix}-subnet"
  region                   = var.region
  network                  = google_compute_network.lab_vpc.id
  ip_cidr_range            = var.subnet_cidr
  private_ip_google_access = true
}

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
  source_subnetwork_ip_ranges_to_nat = "ALL_SUBNETWORKS_ALL_IP_RANGES"
}

# ------------------------------------------------------------------------------
# Small private lab VM (no external IP address; reach via IAP SSH)
# ------------------------------------------------------------------------------
resource "google_compute_instance" "lab_vm" {
  name         = "${var.prefix}-vm"
  machine_type = "e2-micro"
  zone         = var.zone

  boot_disk {
    initialize_params {
      image = "debian-cloud/debian-12"
      size  = 10
    }
  }

  network_interface {
    subnetwork = google_compute_subnetwork.lab_subnet.id
    # Intentionally omitted access_config so the VM has no external IP address.
  }

  metadata = {
    enable-oslogin = "TRUE"
  }
}

# ------------------------------------------------------------------------------
# Project-scoped Global Address Group (Cloud NGFW Essentials - free tier)
# Note: location ("global") must match the global network firewall policy.
# ------------------------------------------------------------------------------
resource "google_network_security_address_group" "trusted_egress" {
  name        = "${var.prefix}-trusted-egress"
  parent      = "projects/${var.project_id}"
  location    = "global"
  description = "Reusable IPv4 address group for lab egress rules"
  type        = "IPV4"
  capacity    = 100
  items       = var.trusted_egress_cidrs
}

# ------------------------------------------------------------------------------
# Global Network Firewall Policy and VPC Association
# ------------------------------------------------------------------------------
resource "google_compute_network_firewall_policy" "lab_policy" {
  name        = "${var.prefix}-policy"
  description = "Global network firewall policy demonstrating Cloud NGFW rule objects"
}

resource "google_compute_network_firewall_policy_association" "lab_assoc" {
  name              = "${var.prefix}-assoc"
  attachment_target = google_compute_network.lab_vpc.id
  firewall_policy   = google_compute_network_firewall_policy.lab_policy.name
}

# ------------------------------------------------------------------------------
# Essentials-tier rules (no Cloud NGFW data processing charge)
# ------------------------------------------------------------------------------

# Priority 100: Allow SSH via Identity-Aware Proxy (35.235.240.0/20)
resource "google_compute_network_firewall_policy_rule" "allow_iap_ssh" {
  firewall_policy = google_compute_network_firewall_policy.lab_policy.name
  priority        = 100
  rule_name       = "allow-iap-ssh"
  description     = "Allow ingress SSH from Identity-Aware Proxy TCP forwarding range"
  direction       = "INGRESS"
  action          = "allow"
  enable_logging  = true
  disabled        = false

  match {
    src_ip_ranges = ["35.235.240.0/20"]

    layer4_configs {
      ip_protocol = "tcp"
      ports       = ["22"]
    }
  }
}

# Priority 200: Allow HTTPS egress to the reusable Address Group (Essentials tier)
resource "google_compute_network_firewall_policy_rule" "allow_address_group_egress" {
  firewall_policy = google_compute_network_firewall_policy.lab_policy.name
  priority        = 200
  rule_name       = "allow-address-group-egress"
  description     = "Allow HTTPS egress to project-scoped global address group"
  direction       = "EGRESS"
  action          = "allow"
  enable_logging  = true
  disabled        = false

  match {
    dest_address_groups = [google_network_security_address_group.trusted_egress.id]

    layer4_configs {
      ip_protocol = "tcp"
      ports       = ["443"]
    }
  }
}

# ------------------------------------------------------------------------------
# Cloud NGFW Standard rules (OPT-IN ONLY: bills $0.0193 / GiB north-south)
# ------------------------------------------------------------------------------

# Priority 600: Allow HTTPS egress to specific FQDN objects (Standard tier)
resource "google_compute_network_firewall_policy_rule" "allow_fqdn_egress" {
  count           = var.enable_ngfw_standard_rules ? 1 : 0
  firewall_policy = google_compute_network_firewall_policy.lab_policy.name
  priority        = 600
  rule_name       = "allow-fqdn-egress"
  description     = "Allow HTTPS egress to specified FQDN objects (Cloud NGFW Standard)"
  direction       = "EGRESS"
  action          = "allow"
  enable_logging  = true
  disabled        = false

  match {
    dest_fqdns = var.allowed_egress_fqdns

    layer4_configs {
      ip_protocol = "tcp"
      ports       = ["443"]
    }
  }
}

# Priority 650: Deny egress to specific geolocation country codes (Standard tier)
resource "google_compute_network_firewall_policy_rule" "deny_geolocation_egress" {
  count           = var.enable_ngfw_standard_rules ? 1 : 0
  firewall_policy = google_compute_network_firewall_policy.lab_policy.name
  priority        = 650
  rule_name       = "deny-geolocation-egress"
  description     = "Deny egress to specified ISO 3166-1 alpha-2 country codes (Cloud NGFW Standard)"
  direction       = "EGRESS"
  action          = "deny"
  enable_logging  = true
  disabled        = false

  match {
    dest_region_codes = var.denied_egress_region_codes

    layer4_configs {
      ip_protocol = "all"
    }
  }
}

# Priority 700: Explicit deny-all egress catch-all (enabled only with Standard rules)
resource "google_compute_network_firewall_policy_rule" "deny_other_egress" {
  count           = var.enable_ngfw_standard_rules ? 1 : 0
  firewall_policy = google_compute_network_firewall_policy.lab_policy.name
  priority        = 700
  rule_name       = "deny-other-egress"
  description     = "Deny remaining IPv4 egress so only explicitly allowed objects succeed"
  direction       = "EGRESS"
  action          = "deny"
  enable_logging  = true
  disabled        = false

  match {
    dest_ip_ranges = ["0.0.0.0/0"]

    layer4_configs {
      ip_protocol = "all"
    }
  }
}
