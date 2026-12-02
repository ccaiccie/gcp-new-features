# Cloud NGFW tiers practice lab — Essentials + Standard by default.
# Optional Cloud NGFW Enterprise IPS is gated by var.enable_enterprise_ips (default false).
#
# Evaluation order taught by this lab (BEFORE_CLASSIC_FIREWALL on the VPC):
#   1. Hierarchical firewall policies (org, then folders top-down) — not created here
#   2. Regional system firewall policies (Google-managed)
#   3. Global network firewall policy (this lab)
#   4. Regional network firewall policy (this lab)
#   5. Classic VPC firewall rules (none created here)
#   6. Implied actions (deny ingress to VM NICs, allow egress)
# Per https://docs.cloud.google.com/firewall/docs/firewall-policies-rule-eval-order
#
# Do not run terraform apply in an unattended agent session. The project owner
# runs plan, apply, verification, and destroy personally when ready.

locals {
  effective_billing_project = var.billing_project_id != "" ? var.billing_project_id : var.project_id
  required_apis = [
    "compute.googleapis.com",
    "networksecurity.googleapis.com",
    "iap.googleapis.com",
    "iam.googleapis.com",
    "logging.googleapis.com",
    "cloudresourcemanager.googleapis.com",
  ]
}

data "google_project" "current" {
  project_id = var.project_id
}

resource "google_project_service" "required" {
  for_each                   = var.enable_apis ? toset(local.required_apis) : toset([])
  project                    = var.project_id
  service                    = each.value
  disable_on_destroy         = false
  disable_dependent_services = false
}

# ------------------------------------------------------------------------------
# Isolated VPC, private subnet, optional Cloud Router / Cloud NAT
# ------------------------------------------------------------------------------

resource "google_compute_network" "lab_vpc" {
  name                                      = "${var.name_prefix}-vpc"
  auto_create_subnetworks                   = false
  routing_mode                              = "GLOBAL"
  network_firewall_policy_enforcement_order = "BEFORE_CLASSIC_FIREWALL"

  depends_on = [google_project_service.required]
}

resource "google_compute_subnetwork" "lab_subnet" {
  name                     = "${var.name_prefix}-subnet"
  region                   = var.region
  network                  = google_compute_network.lab_vpc.id
  ip_cidr_range            = var.subnet_cidr
  private_ip_google_access = true
}

resource "google_compute_router" "lab_router" {
  count   = var.enable_cloud_nat ? 1 : 0
  name    = "${var.name_prefix}-router"
  region  = var.region
  network = google_compute_network.lab_vpc.id
}

resource "google_compute_router_nat" "lab_nat" {
  count                              = var.enable_cloud_nat ? 1 : 0
  name                               = "${var.name_prefix}-nat"
  router                             = google_compute_router.lab_router[0].name
  region                             = var.region
  nat_ip_allocate_option             = "AUTO_ONLY"
  source_subnetwork_ip_ranges_to_nat = "LIST_OF_SUBNETWORKS"

  subnetwork {
    name                    = google_compute_subnetwork.lab_subnet.id
    source_ip_ranges_to_nat = ["ALL_IP_RANGES"]
  }

  log_config {
    enable = true
    filter = "ERRORS_ONLY"
  }
}

# ------------------------------------------------------------------------------
# IAM-governed Secure Tags (Cloud NGFW Essentials)
# Project-scoped GCE_FIREWALL tag key bound to this lab VPC, plus a "web" value.
# Unlike legacy network tags, Secure Tags are IAM-controlled and use unique IDs.
# ------------------------------------------------------------------------------

resource "google_tags_tag_key" "role" {
  parent      = "projects/${var.project_id}"
  short_name  = "${var.name_prefix}-role"
  description = "Cloud NGFW lab Secure Tag key (GCE_FIREWALL) for micro-segmentation"
  purpose     = "GCE_FIREWALL"

  purpose_data = {
    network = "${var.project_id}/${google_compute_network.lab_vpc.name}"
  }
}

resource "google_tags_tag_value" "web" {
  parent      = google_tags_tag_key.role.id
  short_name  = "web"
  description = "Lab workload role: web"
}

# ------------------------------------------------------------------------------
# Optional IAP-only test VM (no external IP), tagged "web"
# ------------------------------------------------------------------------------

resource "google_service_account" "lab_vm" {
  count        = var.enable_lab_vm ? 1 : 0
  account_id   = "${var.name_prefix}-vm"
  display_name = "Cloud NGFW tiers lab VM"
}

resource "google_compute_instance" "lab_vm" {
  count        = var.enable_lab_vm ? 1 : 0
  name         = "${var.name_prefix}-vm"
  machine_type = "e2-micro"
  zone         = var.zone

  boot_disk {
    initialize_params {
      image = "debian-cloud/debian-12"
      size  = 10
      type  = "pd-standard"
    }
  }

  network_interface {
    subnetwork = google_compute_subnetwork.lab_subnet.id
    # No access_config: the VM has no external IP. Use IAP SSH.
  }

  service_account {
    email  = google_service_account.lab_vm[0].email
    scopes = ["https://www.googleapis.com/auth/logging.write"]
  }

  metadata = {
    enable-oslogin = "TRUE"
  }

  shielded_instance_config {
    enable_secure_boot          = true
    enable_vtpm                 = true
    enable_integrity_monitoring = true
  }

  # Attach the IAM-governed Secure Tag at creation time.
  params {
    resource_manager_tags = {
      (google_tags_tag_key.role.id) = google_tags_tag_value.web.id
    }
  }

  allow_stopping_for_update = true
}

# ------------------------------------------------------------------------------
# Project-scoped global Address Group (Cloud NGFW Essentials)
# Location must be global to match the global network firewall policy.
# ------------------------------------------------------------------------------

resource "google_network_security_address_group" "trusted_egress" {
  name        = "${var.name_prefix}-trusted-egress"
  parent      = "projects/${var.project_id}"
  location    = "global"
  description = "Reusable IPv4 address group for Essentials-tier egress rules"
  type        = "IPV4"
  capacity    = 100
  items       = var.trusted_egress_cidrs
}

# ------------------------------------------------------------------------------
# Global network firewall policy + VPC association
# ------------------------------------------------------------------------------

resource "google_compute_network_firewall_policy" "global" {
  name        = "${var.name_prefix}-global"
  description = "Global network firewall policy for the Cloud NGFW tiers lab"
}

resource "google_compute_network_firewall_policy_association" "global" {
  name              = "${var.name_prefix}-global-assoc"
  attachment_target = google_compute_network.lab_vpc.id
  firewall_policy   = google_compute_network_firewall_policy.global.name
}

# Priority 100 (Essentials): allow IAP SSH to VMs tagged "web".
resource "google_compute_network_firewall_policy_rule" "allow_iap_ssh" {
  firewall_policy = google_compute_network_firewall_policy.global.name
  priority        = 100
  rule_name       = "allow-iap-ssh-to-web"
  description     = "Essentials: allow ingress SSH from Identity-Aware Proxy to Secure Tag role=web"
  direction       = "INGRESS"
  action          = "allow"
  enable_logging  = true
  disabled        = false

  target_secure_tags {
    name = google_tags_tag_value.web.id
  }

  match {
    src_ip_ranges = ["35.235.240.0/20"]

    layer4_configs {
      ip_protocol = "tcp"
      ports       = ["22"]
    }
  }
}

# Priority 200 (Essentials): allow HTTPS egress to the reusable address group.
resource "google_compute_network_firewall_policy_rule" "allow_address_group_egress" {
  firewall_policy = google_compute_network_firewall_policy.global.name
  priority        = 200
  rule_name       = "allow-address-group-https-egress"
  description     = "Essentials: allow HTTPS egress to the project-scoped address group"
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

# Priority 400 (Standard): deny ingress from Google Threat Intelligence known-malicious IPs.
resource "google_compute_network_firewall_policy_rule" "deny_threat_intel_ingress" {
  firewall_policy = google_compute_network_firewall_policy.global.name
  priority        = 400
  rule_name       = "deny-threat-intel-ingress"
  description     = "Standard: deny ingress from iplist-known-malicious-ips"
  direction       = "INGRESS"
  action          = "deny"
  enable_logging  = true
  disabled        = false

  match {
    src_threat_intelligences = ["iplist-known-malicious-ips"]

    layer4_configs {
      ip_protocol = "all"
    }
  }
}

# Priority 410 (Standard): deny egress to Google Threat Intelligence known-malicious IPs.
resource "google_compute_network_firewall_policy_rule" "deny_threat_intel_egress" {
  firewall_policy = google_compute_network_firewall_policy.global.name
  priority        = 410
  rule_name       = "deny-threat-intel-egress"
  description     = "Standard: deny egress to iplist-known-malicious-ips"
  direction       = "EGRESS"
  action          = "deny"
  enable_logging  = true
  disabled        = false

  match {
    dest_threat_intelligences = ["iplist-known-malicious-ips"]

    layer4_configs {
      ip_protocol = "all"
    }
  }
}

# Priority 500 (Standard): deny egress to selected geolocation country codes.
resource "google_compute_network_firewall_policy_rule" "deny_geolocation_egress" {
  firewall_policy = google_compute_network_firewall_policy.global.name
  priority        = 500
  rule_name       = "deny-geolocation-egress"
  description     = "Standard: deny egress to selected ISO 3166-1 alpha-2 country codes"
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

# Priority 600 (Standard): allow HTTPS egress to specific FQDN objects.
# Higher-priority Essentials and Threat Intelligence / geolocation denies are
# evaluated first, so Standard data-processing charges apply only to flows
# that actually match these Standard rules (north-south only, per official pricing).
resource "google_compute_network_firewall_policy_rule" "allow_fqdn_egress" {
  firewall_policy = google_compute_network_firewall_policy.global.name
  priority        = 600
  rule_name       = "allow-fqdn-https-egress"
  description     = "Standard: allow HTTPS egress to listed FQDN objects"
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

# ------------------------------------------------------------------------------
# Regional network firewall policy — evaluated AFTER the global policy when
# enforcement order is BEFORE_CLASSIC_FIREWALL and no earlier rule matched.
# ------------------------------------------------------------------------------

resource "google_compute_region_network_firewall_policy" "regional" {
  name        = "${var.name_prefix}-regional"
  region      = var.region
  description = "Regional network firewall policy for evaluation-order demo"
}

resource "google_compute_region_network_firewall_policy_association" "regional" {
  name              = "${var.name_prefix}-regional-assoc"
  region            = var.region
  attachment_target = google_compute_network.lab_vpc.id
  firewall_policy   = google_compute_region_network_firewall_policy.regional.name
}

# Priority 1000 (Essentials): allow HTTP egress in this region if the global
# policy did not already match (global FQDN/address-group rules are TCP 443).
resource "google_compute_region_network_firewall_policy_rule" "allow_http_egress" {
  firewall_policy = google_compute_region_network_firewall_policy.regional.name
  region          = var.region
  priority        = 1000
  rule_name       = "allow-http-egress"
  description     = "Essentials: allow HTTP egress after the global policy (evaluation-order demo)"
  direction       = "EGRESS"
  action          = "allow"
  enable_logging  = true
  disabled        = false

  match {
    dest_ip_ranges = ["0.0.0.0/0"]

    layer4_configs {
      ip_protocol = "tcp"
      ports       = ["80"]
    }
  }
}

# ------------------------------------------------------------------------------
# Optional Cloud NGFW Enterprise: zonal firewall endpoint, IPS profile, SPG
# ------------------------------------------------------------------------------

resource "google_network_security_security_profile" "threat_prevention" {
  count       = var.enable_enterprise_ips ? 1 : 0
  name        = "${var.name_prefix}-tp-profile"
  parent      = "organizations/${var.org_id}"
  location    = "global"
  type        = "THREAT_PREVENTION"
  description = "Cloud NGFW Enterprise threat prevention profile with severity overrides"

  threat_prevention_profile {
    severity_overrides {
      severity = "INFORMATIONAL"
      action   = "ALERT"
    }

    severity_overrides {
      severity = "LOW"
      action   = "ALERT"
    }

    severity_overrides {
      severity = "MEDIUM"
      action   = "ALERT"
    }

    severity_overrides {
      severity = "HIGH"
      action   = "DENY"
    }

    severity_overrides {
      severity = "CRITICAL"
      action   = "DENY"
    }
  }

  lifecycle {
    precondition {
      condition     = var.org_id != ""
      error_message = "org_id must be set to your numeric organization ID when enable_enterprise_ips is true."
    }
  }
}

resource "google_network_security_security_profile_group" "threat_group" {
  count                     = var.enable_enterprise_ips ? 1 : 0
  name                      = "${var.name_prefix}-spg"
  parent                    = "organizations/${var.org_id}"
  location                  = "global"
  description               = "Security profile group for Cloud NGFW Enterprise IPS"
  threat_prevention_profile = google_network_security_security_profile.threat_prevention[0].id
}

resource "google_network_security_firewall_endpoint" "zonal" {
  count              = var.enable_enterprise_ips ? 1 : 0
  name               = "${var.name_prefix}-endpoint"
  parent             = "organizations/${var.org_id}"
  location           = var.zone
  billing_project_id = local.effective_billing_project
}

resource "google_network_security_firewall_endpoint_association" "vpc" {
  count             = var.enable_enterprise_ips ? 1 : 0
  name              = "${var.name_prefix}-endpoint-assoc"
  parent            = "projects/${var.project_id}"
  location          = var.zone
  network           = google_compute_network.lab_vpc.id
  firewall_endpoint = google_network_security_firewall_endpoint.zonal[0].id
}

# Priority 700 (Enterprise): inspect remaining HTTPS egress that was not
# already allowed or denied by higher-priority Essentials/Standard rules
# (for example, FQDN allow at 600 still handles example.com without IPS).
# tls_inspect stays false here; TLS inspection needs a CA pool and is covered
# in the separate Cloud NGFW TLS inspection lecture.
resource "google_compute_network_firewall_policy_rule" "inspect_https_egress" {
  count                  = var.enable_enterprise_ips ? 1 : 0
  firewall_policy        = google_compute_network_firewall_policy.global.name
  priority               = 700
  rule_name              = "inspect-https-egress-ips"
  description            = "Enterprise: apply threat-prevention IPS to remaining HTTPS egress"
  direction              = "EGRESS"
  action                 = "apply_security_profile_group"
  security_profile_group = "//networksecurity.googleapis.com/${google_network_security_security_profile_group.threat_group[0].id}"
  tls_inspect            = false
  enable_logging         = true
  disabled               = false

  match {
    dest_ip_ranges = ["0.0.0.0/0"]

    layer4_configs {
      ip_protocol = "tcp"
      ports       = ["443"]
    }
  }

  depends_on = [google_network_security_firewall_endpoint_association.vpc]
}
