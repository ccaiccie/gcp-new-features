output "lab_safety_status" {
  description = "Confirms whether live resources are enabled or safely disabled."
  value = (
    var.enable_network && var.enable_router
    ? "OPTED IN: VPC network and Cloud Router enabled"
    : "SAFE DEFAULT: Zero billable resources created (enable_network and enable_router are false)"
  )
}

output "network_self_link" {
  description = "Self link of the lab VPC network (null when enable_network is false)."
  value       = try(google_compute_network.lab_vpc[0].self_link, null)
}

output "router_name" {
  description = "Name of the lab Cloud Router (null when enable_router is false)."
  value       = try(google_compute_router.lab_router[0].name, null)
}

output "configured_advertise_mode" {
  description = "Requested Cloud Router advertisement mode."
  value       = var.advertise_mode
}

output "configured_custom_ranges" {
  description = "Configured custom advertised IP ranges."
  value       = var.custom_advertised_ip_ranges
}
