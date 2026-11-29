output "billable_resources_enabled" {
  description = "Indicates whether billable Cloud Armor or backend service resources are enabled."
  value = {
    enable_security_policy = var.enable_security_policy
    enable_backend_service = var.enable_backend_service
  }
}

output "security_policy_name" {
  description = "Name of the created Cloud Armor security policy (null when disabled)."
  value       = try(google_compute_security_policy.waf_demo[0].name, null)
}

output "security_policy_self_link" {
  description = "Self link of the created Cloud Armor security policy (null when disabled)."
  value       = try(google_compute_security_policy.waf_demo[0].self_link, null)
}

output "backend_service_name" {
  description = "Name of the optional backend service attached to the policy (null when disabled)."
  value       = try(google_compute_backend_service.demo_backend[0].name, null)
}

output "configured_sqli_expression" {
  description = "Generated evaluatePreconfiguredWaf expression for SQLi (CRS 4.22)."
  value       = local.sqli_expression
}
