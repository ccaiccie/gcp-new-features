output "lab_safety_status" {
  description = "Confirms whether any billable resources are enabled in the current configuration."
  value = (
    var.enable_static_ip ||
    var.enable_serverless_neg ||
    var.enable_multi_region ||
    var.enable_backend_service ||
    var.enable_ssl_certificate ||
    var.enable_url_map_and_frontend
  ) ? "OPT-IN ENABLED: review terraform plan carefully before applying." : "SAFE DEFAULT: all enable_* flags are false; zero resources will be created."
}

output "static_ipv4_address" {
  description = "Reserved global static external IPv4 address (null when enable_static_ip is false)."
  value       = var.enable_static_ip ? google_compute_global_address.lb_ip[0].address : null
}

output "primary_serverless_neg_id" {
  description = "Self-link ID of the primary regional serverless NEG (null when disabled)."
  value       = local.create_primary_neg ? google_compute_region_network_endpoint_group.primary[0].id : null
}

output "secondary_serverless_neg_id" {
  description = "Self-link ID of the secondary regional serverless NEG (null when disabled)."
  value       = local.create_secondary_neg ? google_compute_region_network_endpoint_group.secondary[0].id : null
}

output "backend_service_id" {
  description = "Self-link ID of the global backend service (null when disabled)."
  value       = local.create_backend ? google_compute_backend_service.serverless_backend[0].id : null
}

output "forwarding_rule_name" {
  description = "Name of the global HTTPS forwarding rule (null when disabled)."
  value       = local.create_frontend ? google_compute_global_forwarding_rule.lb_https_rule[0].name : null
}
