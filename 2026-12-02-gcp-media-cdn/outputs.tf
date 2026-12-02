output "safe_mode_status" {
  description = "Confirms whether all billable resource opt-in flags are disabled."
  value       = local.active_opt_in_count == 0 ? "SAFE_BY_DEFAULT: zero billable resources enabled" : "OPT_IN_ACTIVE: ${local.active_opt_in_count} opt-in flag(s) enabled"
}

output "origin_name" {
  description = "Created primary EdgeCacheOrigin name (null when enable_origin = false)."
  value       = var.enable_origin ? google_network_services_edge_cache_origin.primary[0].name : null
}

output "service_ipv4_addresses" {
  description = "Assigned dedicated Anycast IPv4 addresses (empty when enable_service = false)."
  value       = var.enable_service && var.enable_origin ? google_network_services_edge_cache_service.media[0].ipv4_addresses : []
}

output "service_ipv6_addresses" {
  description = "Assigned dedicated Anycast IPv6 addresses (empty when enable_service = false)."
  value       = var.enable_service && var.enable_origin ? google_network_services_edge_cache_service.media[0].ipv6_addresses : []
}
