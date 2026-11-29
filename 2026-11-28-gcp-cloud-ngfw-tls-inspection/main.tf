locals {
  effective_billing_project = var.billing_project_id != "" ? var.billing_project_id : var.project_id
}

data "google_project" "current" {
  project_id = var.project_id
}

# ---------------------------------------------------------------------------
# Baseline sandbox VPC (zero hourly charge on its own)
# ---------------------------------------------------------------------------

resource "google_compute_network" "lab_vpc" {
  name                    = "${var.name_prefix}-vpc"
  auto_create_subnetworks = false
  mtu                     = 1460
}

resource "google_compute_subnetwork" "lab_subnet" {
  name          = "${var.name_prefix}-subnet"
  ip_cidr_range = var.subnet_cidr
  region        = var.region
  network       = google_compute_network.lab_vpc.id
}

# ---------------------------------------------------------------------------
# 1. Certificate Authority Service CA Pool + Root CA (opt-in, BILLABLE)
# Official rule: Do NOT attach issuance policies or name constraints to the
# CA pool, and keep max_issuer_path_length >= 1 so Cloud NGFW can mint
# short-lived intermediate CAs every 24 hours.
# ---------------------------------------------------------------------------

resource "google_privateca_ca_pool" "tls_pool" {
  count    = var.enable_ca_pool ? 1 : 0
  name     = "${var.name_prefix}-ca-pool"
  location = var.region
  tier     = "DEVOPS"

  publishing_options {
    publish_ca_cert = true
    publish_crl     = false
  }
}

resource "google_privateca_certificate_authority" "tls_root_ca" {
  count                    = var.enable_ca_pool ? 1 : 0
  pool                     = google_privateca_ca_pool.tls_pool[0].name
  certificate_authority_id = "${var.name_prefix}-root-ca"
  location                 = var.region
  type                     = "SELF_SIGNED"
  deletion_protection      = false
  skip_grace_period        = true

  config {
    subject_config {
      subject {
        organization = "Example Lab Network"
        common_name  = "Example Lab NGFW Inspection Root CA"
      }
    }
    x509_config {
      ca_options {
        is_ca                  = true
        max_issuer_path_length = 1
      }
      key_usage {
        base_key_usage {
          cert_sign = true
          crl_sign  = true
        }
        extended_key_usage {
          server_auth = true
        }
      }
    }
  }

  key_spec {
    algorithm = "RSA_PKCS1_4096_SHA256"
  }
}

resource "google_privateca_ca_pool_iam_member" "networksecurity_requester" {
  count   = var.enable_ca_pool ? 1 : 0
  ca_pool = google_privateca_ca_pool.tls_pool[0].id
  role    = "roles/privateca.certificateRequester"
  member  = "serviceAccount:service-${data.google_project.current.number}@gcp-sa-networksecurity.iam.gserviceaccount.com"
}

# ---------------------------------------------------------------------------
# 2. Optional Regional Trust Config (Certificate Manager)
# Must be in the SAME region as the TLS inspection policy.
# ---------------------------------------------------------------------------

resource "google_certificate_manager_trust_config" "private_backends" {
  count       = var.enable_trust_config && var.trust_anchor_pem != "" ? 1 : 0
  name        = "${var.name_prefix}-trust-config"
  location    = var.region
  description = "Optional private backend trust anchors for Cloud NGFW TLS inspection"

  trust_stores {
    trust_anchors {
      pem_certificate = var.trust_anchor_pem
    }
  }
}

# ---------------------------------------------------------------------------
# 3. Regional TLS Inspection Policy (opt-in, requires enable_ca_pool = true)
# ---------------------------------------------------------------------------

resource "google_network_security_tls_inspection_policy" "lab_policy" {
  count                 = var.enable_tls_inspection && var.enable_ca_pool ? 1 : 0
  name                  = "${var.name_prefix}-tls-policy"
  location              = var.region
  description           = "Regional Cloud NGFW TLS inspection policy"
  ca_pool               = google_privateca_ca_pool.tls_pool[0].id
  min_tls_version       = var.min_tls_version
  tls_feature_profile   = var.tls_feature_profile
  exclude_public_ca_set = var.exclude_public_ca_set
  trust_config          = length(google_certificate_manager_trust_config.private_backends) > 0 ? google_certificate_manager_trust_config.private_backends[0].id : null

  depends_on = [
    google_privateca_certificate_authority.tls_root_ca,
    google_privateca_ca_pool_iam_member.networksecurity_requester,
  ]
}

# ---------------------------------------------------------------------------
# 4. Cloud NGFW Enterprise Firewall Endpoint, Association, Security Profile
#    Group, and Network Firewall Policy Rule with tls_inspect = true
#    (opt-in, BILLABLE: $1.75/hr per zonal endpoint + $0.0193/GiB inspected)
# ---------------------------------------------------------------------------

resource "google_network_security_security_profile" "threat_prevention" {
  count       = var.enable_firewall_endpoint && var.organization_id != "" ? 1 : 0
  name        = "${var.name_prefix}-tp-profile"
  parent      = "organizations/${var.organization_id}"
  location    = "global"
  type        = "THREAT_PREVENTION"
  description = "Cloud NGFW threat prevention security profile"
}

resource "google_network_security_security_profile_group" "threat_group" {
  count                     = var.enable_firewall_endpoint && var.organization_id != "" ? 1 : 0
  name                      = "${var.name_prefix}-spg"
  parent                    = "organizations/${var.organization_id}"
  location                  = "global"
  description               = "Security profile group for Layer 7 + TLS inspection"
  threat_prevention_profile = google_network_security_security_profile.threat_prevention[0].id
}

resource "google_network_security_firewall_endpoint" "zonal_endpoint" {
  count              = var.enable_firewall_endpoint && var.organization_id != "" ? 1 : 0
  name               = "${var.name_prefix}-endpoint"
  parent             = "organizations/${var.organization_id}"
  location           = var.zone
  billing_project_id = local.effective_billing_project
}

resource "google_network_security_firewall_endpoint_association" "vpc_assoc" {
  count                 = var.enable_firewall_endpoint && var.organization_id != "" ? 1 : 0
  name                  = "${var.name_prefix}-assoc"
  parent                = "projects/${var.project_id}"
  location              = var.zone
  network               = google_compute_network.lab_vpc.id
  firewall_endpoint     = google_network_security_firewall_endpoint.zonal_endpoint[0].id
  tls_inspection_policy = length(google_network_security_tls_inspection_policy.lab_policy) > 0 ? google_network_security_tls_inspection_policy.lab_policy[0].id : null
}

resource "google_compute_network_firewall_policy" "global_policy" {
  count       = var.enable_firewall_endpoint ? 1 : 0
  name        = "${var.name_prefix}-nfp"
  description = "Global network firewall policy for Cloud NGFW TLS inspection lab"
}

resource "google_compute_network_firewall_policy_association" "nfp_vpc_assoc" {
  count             = var.enable_firewall_endpoint ? 1 : 0
  name              = "${var.name_prefix}-nfp-assoc"
  attachment_target = google_compute_network.lab_vpc.id
  firewall_policy   = google_compute_network_firewall_policy.global_policy[0].name
}

resource "google_compute_network_firewall_policy_rule" "egress_tls_inspect" {
  count                  = var.enable_firewall_endpoint && var.organization_id != "" ? 1 : 0
  firewall_policy        = google_compute_network_firewall_policy.global_policy[0].name
  priority               = 1000
  rule_name              = "egress-https-tls-inspect"
  description            = "Apply Layer 7 threat prevention with TLS inspection on egress TCP 443"
  direction              = "EGRESS"
  action                 = "apply_security_profile_group"
  security_profile_group = "//networksecurity.googleapis.com/${google_network_security_security_profile_group.threat_group[0].id}"
  tls_inspect            = var.enable_tls_inspection
  enable_logging         = true

  match {
    dest_ip_ranges = ["0.0.0.0/0"]
    layer4_configs {
      ip_protocol = "tcp"
      ports       = ["443"]
    }
  }
}
