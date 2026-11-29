output "vpc_network_id" {
  description = "Sandbox VPC network ID."
  value       = google_compute_network.lab_vpc.id
}

output "ca_pool_id" {
  description = "CA pool ID (null when enable_ca_pool = false)."
  value       = try(google_privateca_ca_pool.tls_pool[0].id, null)
}

output "tls_inspection_policy_id" {
  description = "Regional TLS inspection policy ID (null when disabled)."
  value       = try(google_network_security_tls_inspection_policy.lab_policy[0].id, null)
}

output "firewall_endpoint_id" {
  description = "Zonal firewall endpoint ID (null when enable_firewall_endpoint = false)."
  value       = try(google_network_security_firewall_endpoint.zonal_endpoint[0].id, null)
}

output "firewall_endpoint_association_id" {
  description = "Firewall endpoint association ID (null when disabled)."
  value       = try(google_network_security_firewall_endpoint_association.vpc_assoc[0].id, null)
}
