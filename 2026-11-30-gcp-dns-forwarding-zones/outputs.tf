output "forwarding_zone_enabled" {
  description = "Whether the Cloud DNS forwarding zone is enabled."
  value       = var.enable_forwarding_zone
}

output "forwarding_zone_name" {
  description = "Name of the created Cloud DNS forwarding zone, or null when disabled."
  value       = var.enable_forwarding_zone ? google_dns_managed_zone.forwarding_zone[0].name : null
}

output "forwarding_zone_dns_name" {
  description = "DNS suffix of the created forwarding zone, or null when disabled."
  value       = var.enable_forwarding_zone ? google_dns_managed_zone.forwarding_zone[0].dns_name : null
}

output "dns_server_policy_enabled" {
  description = "Whether the Cloud DNS server policy is enabled."
  value       = var.enable_dns_server_policy
}

output "dns_server_policy_name" {
  description = "Name of the created Cloud DNS server policy, or null when disabled."
  value       = var.enable_dns_server_policy ? google_dns_policy.server_policy[0].name : null
}

output "dns_source_range_reminder" {
  description = "Official Google Cloud DNS forwarding source range for private targets (Types 1 and 2)."
  value       = "35.199.192.0/19"
}
