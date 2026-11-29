output "opt_in_enabled" {
  description = "Indicates whether create_response_policy was opted in."
  value       = var.create_response_policy
}

output "response_policy_id" {
  description = "Resource ID of the created Cloud DNS response policy, or null when opt-in is false."
  value       = var.create_response_policy ? google_dns_response_policy.demo[0].id : null
}

output "wildcard_rule_id" {
  description = "Resource ID of the wildcard local-data rule, or null when opt-in is false."
  value       = var.create_response_policy ? google_dns_response_policy_rule.wildcard_local_data[0].id : null
}

output "bypass_rule_id" {
  description = "Resource ID of the exact-match bypass rule, or null when opt-in is false."
  value       = var.create_response_policy ? google_dns_response_policy_rule.exact_bypass[0].id : null
}
