output "safe_mode_summary" {
  description = "Shows which optional lab resources are enabled. All flags default to false."
  value = {
    enable_vpc_network             = var.enable_vpc_network
    enable_vpc_allow_rule          = var.enable_vpc_allow_rule
    enable_vpc_deny_rule           = var.enable_vpc_deny_rule
    enable_vpc_rule_logging        = var.enable_vpc_rule_logging
    vpc_logging_metadata           = var.vpc_logging_metadata
    enable_network_firewall_policy = var.enable_network_firewall_policy
    enable_policy_rule_logging     = var.enable_policy_rule_logging
    enable_log_sink                = var.enable_log_sink
  }
}

output "vpc_network_name" {
  description = "Created VPC network name, or null when enable_vpc_network is false."
  value       = try(google_compute_network.lab_vpc[0].name, null)
}

output "vpc_allow_rule_name" {
  description = "Created VPC allow rule name, or null when not enabled."
  value       = try(google_compute_firewall.allow_https_ingress[0].name, null)
}

output "vpc_deny_rule_name" {
  description = "Created VPC deny rule name, or null when not enabled."
  value       = try(google_compute_firewall.deny_telnet_ingress[0].name, null)
}

output "network_firewall_policy_name" {
  description = "Created global network firewall policy name, or null when not enabled."
  value       = try(google_compute_network_firewall_policy.lab_policy[0].name, null)
}

output "firewall_log_sink_writer" {
  description = "Writer identity of the optional firewall log sink, or null when not enabled."
  value       = try(google_logging_project_sink.firewall_logs_sink[0].writer_identity, null)
}
