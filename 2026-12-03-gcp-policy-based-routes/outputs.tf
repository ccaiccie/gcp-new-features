output "lab_mode" {
  description = "Indicates whether any billable or cloud resources are enabled."
  value       = var.enable_vpc ? "OPT_IN_ENABLED" : "SAFE_DRY_RUN_ZERO_RESOURCES"
}

output "vpc_network_id" {
  description = "Self-link/ID of the demo VPC network when enable_vpc is true."
  value       = try(google_compute_network.demo[0].id, null)
}

output "ilb_placeholder_ip" {
  description = "Reserved internal IPv4 address when enable_ilb_placeholder_ip is true."
  value       = try(google_compute_address.ilb_vip[0].address, null)
}

output "pbr_redirect_name" {
  description = "Name of the redirect policy-based route when enable_pbr_ilb_redirect is true."
  value       = try(google_network_connectivity_policy_based_route.redirect_to_ilb[0].name, null)
}

output "pbr_skip_bypass_name" {
  description = "Name of the DEFAULT_ROUTING bypass policy-based route when enable_pbr_skip_bypass is true."
  value       = try(google_network_connectivity_policy_based_route.skip_other_pbr[0].name, null)
}
