output "lab_safety_status" {
  description = "Shows whether billable/active resources are enabled in this workspace."
  value = (
    var.enable_network_foundation && var.enable_service_connection_policy
    ? "ACTIVE: VPC, subnet, and Service Connection Policy are enabled. Remember to decommission any managed service instances and run terraform destroy when done."
    : "SAFE DEFAULT: enable_service_connection_policy is false (or enable_network_foundation is false). Zero service connection policies, PSC endpoints, or managed service instances will be created."
  )
}

output "service_connection_policy_id" {
  description = "Resource ID of the created Service Connection Policy (null when disabled)."
  value       = try(google_network_connectivity_service_connection_policy.policy[0].id, null)
}

output "service_connection_policy_etag" {
  description = "Server-computed ETag of the Service Connection Policy (null when disabled)."
  value       = try(google_network_connectivity_service_connection_policy.policy[0].etag, null)
}

output "psc_connections" {
  description = "Automated Private Service Connect connections tracked by this policy."
  value       = try(google_network_connectivity_service_connection_policy.policy[0].psc_connections, [])
}
