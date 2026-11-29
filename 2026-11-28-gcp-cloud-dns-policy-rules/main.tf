terraform {
  required_version = ">= 1.5.0"

  required_providers {
    google = {
      source  = "hashicorp/google"
      version = ">= 5.0.0"
    }
    google-beta = {
      source  = "hashicorp/google-beta"
      version = ">= 5.0.0"
    }
  }
}

provider "google" {
  project = var.project_id
}

provider "google-beta" {
  project = var.project_id
}

# Look up an existing VPC network so terraform destroy never removes your VPC.
data "google_compute_network" "target" {
  count   = var.create_response_policy ? 1 : 0
  name    = var.vpc_network_name
  project = var.project_id
}

# Cloud DNS Response Policy (created ONLY when create_response_policy = true).
# Official limit: at most 1 response policy per VPC network.
resource "google_dns_response_policy" "demo" {
  count = var.create_response_policy ? 1 : 0

  project              = var.project_id
  response_policy_name = var.response_policy_name
  description          = var.response_policy_description

  networks {
    network_url = data.google_compute_network.target[0].id
  }
}

# Wildcard local-data rule returning an RFC 5737 documentation IP (192.0.2.10).
resource "google_dns_response_policy_rule" "wildcard_local_data" {
  count = var.create_response_policy ? 1 : 0

  project         = var.project_id
  response_policy = google_dns_response_policy.demo[0].response_policy_name
  rule_name       = "wildcard-local-data-rule"
  dns_name        = var.wildcard_dns_name

  local_data {
    local_datas {
      name    = var.wildcard_dns_name
      type    = "A"
      ttl     = 300
      rrdatas = var.local_data_ipv4_addresses
    }
  }
}

# Exact-match bypass (passthru) rule exempting a single FQDN from the wildcard above.
# Note: The `behavior` attribute is marked Beta in the HashiCorp Google provider docs,
# so this resource explicitly uses `provider = google-beta`.
resource "google_dns_response_policy_rule" "exact_bypass" {
  count    = var.create_response_policy ? 1 : 0
  provider = google-beta

  project         = var.project_id
  response_policy = google_dns_response_policy.demo[0].response_policy_name
  rule_name       = "exact-bypass-rule"
  dns_name        = var.bypass_dns_name
  behavior        = "bypassResponsePolicy"
}
