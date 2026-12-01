output "safe_mode_active" {
  description = "True when all resource-creating flags are false (zero resources deployed)."
  value = !(
    var.enable_service_networking_api ||
    var.enable_vpc ||
    var.enable_allocated_range ||
    var.enable_private_connection ||
    var.enable_export_custom_routes ||
    var.enable_peered_dns_domain
  )
}

output "planned_allocated_cidr" {
  description = "CIDR block configured for the private services access range."
  value       = "${var.allocated_range_address}/${var.allocated_range_prefix_length}"
}

output "vpc_id" {
  description = "ID of the lab VPC network, if enabled."
  value       = var.enable_vpc ? google_compute_network.lab_vpc[0].id : null
}

output "allocated_range_name" {
  description = "Name of the allocated global internal address range, if enabled."
  value       = (var.enable_vpc && var.enable_allocated_range) ? google_compute_global_address.psa_range[0].name : null
}

output "peering_name" {
  description = "VPC Network Peering name created by Service Networking, if enabled."
  value       = (var.enable_vpc && var.enable_allocated_range && var.enable_private_connection) ? google_service_networking_connection.psa_connection[0].peering : null
}
