output "lab_mode" {
  description = "Indicates whether any billable GCP resources are enabled."
  value       = (var.enable_network || var.enable_firewall_rules || var.enable_collector_ilb || var.enable_packet_mirroring_policy) ? "opt-in-enabled" : "safe-zero-resources"
}

output "vpc_network_id" {
  description = "ID of the lab VPC network (null when enable_network is false)."
  value       = var.enable_network ? google_compute_network.lab_vpc[0].id : null
}

output "collector_forwarding_rule_id" {
  description = "ID of the collector forwarding rule (null when disabled)."
  value       = (var.enable_network && var.enable_collector_ilb) ? google_compute_forwarding_rule.collector_fr[0].id : null
}

output "packet_mirroring_policy_id" {
  description = "ID of the Packet Mirroring policy (null when disabled)."
  value       = (var.enable_network && var.enable_collector_ilb && var.enable_packet_mirroring_policy) ? google_compute_packet_mirroring.policy[0].id : null
}
