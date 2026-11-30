# Safe-by-default lab for Google Cloud Firewall Rules Logging and
# Firewall Policy Rules Logging.
#
# All enable_* flags default to false, so `terraform apply` creates zero
# VPC networks, firewall rules, firewall policies, or log sinks unless you
# explicitly opt in.

resource "google_compute_network" "lab_vpc" {
  count = var.enable_vpc_network ? 1 : 0

  name                    = "${var.lab_prefix}-vpc"
  auto_create_subnetworks = false
}

# VPC Firewall Allow Rule (TCP 443)
# Uses the official log_config block (not the deprecated enable_logging argument).
resource "google_compute_firewall" "allow_https_ingress" {
  count = var.enable_vpc_network && var.enable_vpc_allow_rule ? 1 : 0

  name        = "${var.lab_prefix}-allow-https-ingress"
  network     = google_compute_network.lab_vpc[0].self_link
  direction   = "INGRESS"
  priority    = 1000
  description = "Lab allow rule for TCP 443 with optional Firewall Rules Logging"

  source_ranges = var.allow_source_ranges
  target_tags   = ["fw-log-demo"]

  allow {
    protocol = "tcp"
    ports    = ["443"]
  }

  dynamic "log_config" {
    for_each = var.enable_vpc_rule_logging ? [1] : []
    content {
      metadata = var.vpc_logging_metadata
    }
  }
}

# VPC Firewall Deny Rule (TCP 23)
# Demonstrates deny + logging (failed connection attempts repeated every 5 seconds
# while packets continue on a denied 5-tuple).
resource "google_compute_firewall" "deny_telnet_ingress" {
  count = var.enable_vpc_network && var.enable_vpc_deny_rule ? 1 : 0

  name        = "${var.lab_prefix}-deny-telnet-ingress"
  network     = google_compute_network.lab_vpc[0].self_link
  direction   = "INGRESS"
  priority    = 900
  description = "Lab deny rule for TCP 23 with optional Firewall Rules Logging"

  source_ranges = var.deny_source_ranges
  target_tags   = ["fw-log-demo"]

  deny {
    protocol = "tcp"
    ports    = ["23"]
  }

  dynamic "log_config" {
    for_each = var.enable_vpc_rule_logging ? [1] : []
    content {
      metadata = var.vpc_logging_metadata
    }
  }
}

# Global Network Firewall Policy + Policy Rule
# Logging is configured directly on the policy rule via enable_logging.
resource "google_compute_network_firewall_policy" "lab_policy" {
  count = var.enable_network_firewall_policy ? 1 : 0

  name        = "${var.lab_prefix}-global-policy"
  description = "Opt-in global network firewall policy for firewall policy rules logging lab"
}

resource "google_compute_network_firewall_policy_rule" "lab_policy_allow_https" {
  count = var.enable_network_firewall_policy ? 1 : 0

  firewall_policy = google_compute_network_firewall_policy.lab_policy[0].name
  priority        = 1000
  rule_name       = "${var.lab_prefix}-policy-allow-https"
  description     = "Opt-in policy rule for TCP 443 with optional logging"
  direction       = "INGRESS"
  action          = "allow"
  disabled        = false
  enable_logging  = var.enable_policy_rule_logging

  match {
    src_ip_ranges = var.allow_source_ranges

    layer4_configs {
      ip_protocol = "tcp"
      ports       = ["443"]
    }
  }
}

# Optional Cloud Logging Sink for Firewall Logs
resource "google_logging_project_sink" "firewall_logs_sink" {
  count = var.enable_log_sink && var.log_sink_destination != "" ? 1 : 0

  name        = "${var.lab_prefix}-firewall-sink"
  destination = var.log_sink_destination
  filter      = "logName:\"projects/${var.project_id}/logs/compute.googleapis.com%2Ffirewall\""

  unique_writer_identity = true
}
