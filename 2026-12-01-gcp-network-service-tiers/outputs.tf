output "enabled_flags" {
  description = "Summary of opt-in lab flags (all false by default)."
  value = {
    enable_project_default_tier       = var.enable_project_default_tier
    enable_standard_static_ip         = var.enable_standard_static_ip
    enable_premium_static_ip          = var.enable_premium_static_ip
    enable_standard_instance_template = var.enable_standard_instance_template
    enable_standard_forwarding_rule   = var.enable_standard_forwarding_rule
  }
}

output "standard_static_ip" {
  description = "Reserved Standard Tier regional external IPv4 address, if enabled."
  value       = try(google_compute_address.standard_ip[0].address, null)
}

output "premium_static_ip" {
  description = "Reserved Premium Tier regional external IPv4 address, if enabled."
  value       = try(google_compute_address.premium_ip[0].address, null)
}

output "standard_instance_template_self_link" {
  description = "Self link of the Standard Tier instance template, if enabled."
  value       = try(google_compute_instance_template.standard_template[0].self_link, null)
}

output "standard_forwarding_rule_self_link" {
  description = "Self link of the Standard Tier regional forwarding rule, if enabled."
  value       = try(google_compute_forwarding_rule.standard_fr[0].self_link, null)
}
