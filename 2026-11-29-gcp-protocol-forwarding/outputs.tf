output "lab_enabled" {
  description = "Shows whether billable protocol forwarding resources are currently enabled."
  value = {
    enable_network             = var.enable_network
    enable_protocol_forwarding = var.enable_protocol_forwarding
    forwarding_mode            = var.forwarding_mode
  }
}

output "target_instance_self_link" {
  description = "Self link of the zonal target instance (null when disabled)."
  value       = try(google_compute_target_instance.this[0].self_link, null)
}

output "external_forwarding_rule_ip" {
  description = "Regional external IPv4 address of the external protocol forwarding rule (null when disabled)."
  value       = try(google_compute_forwarding_rule.external_pf[0].ip_address, null)
}

output "internal_forwarding_rule_ip" {
  description = "Regional internal IPv4 address of the internal protocol forwarding rule (null when disabled)."
  value       = try(google_compute_forwarding_rule.internal_pf[0].ip_address, null)
}
