output "lab_safety_status" {
  description = "Shows whether any Cloud DNS resources are enabled."
  value = {
    enable_public_zone              = var.enable_public_zone
    enable_dnssec                   = var.enable_dnssec
    enable_custom_key_specs         = var.enable_custom_key_specs
    enable_sample_records           = var.enable_sample_records
    enable_delegated_subdomain_zone = var.enable_delegated_subdomain_zone
  }
}

output "lab_zone_name_servers" {
  description = "Assigned Cloud DNS name servers when enable_public_zone is true."
  value       = var.enable_public_zone ? google_dns_managed_zone.lab_public_zone[0].name_servers : []
}

output "lab_zone_dnssec_state" {
  description = "Configured DNSSEC state on the lab public zone."
  value       = var.enable_public_zone ? google_dns_managed_zone.lab_public_zone[0].dnssec_config[0].state : "not_created"
}

output "delegated_subdomain_name_servers" {
  description = "Assigned Cloud DNS name servers for the optional delegated subdomain zone."
  value       = var.enable_delegated_subdomain_zone ? google_dns_managed_zone.delegated_subdomain[0].name_servers : []
}
