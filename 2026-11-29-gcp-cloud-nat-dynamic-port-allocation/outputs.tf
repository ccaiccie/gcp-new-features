output "vpc_name" {
  description = "Name of the lab VPC if created, otherwise null."
  value       = try(google_compute_network.lab_vpc[0].name, null)
}

output "subnet_name" {
  description = "Name of the lab subnet if created, otherwise null."
  value       = try(google_compute_subnetwork.lab_subnet[0].name, null)
}

output "cloud_router_name" {
  description = "Name of the Cloud Router if created, otherwise null."
  value       = try(google_compute_router.lab_router[0].name, null)
}

output "cloud_nat_name" {
  description = "Name of the Cloud NAT gateway if created, otherwise null."
  value       = try(google_compute_router_nat.lab_nat[0].name, null)
}

output "cloud_nat_port_mode" {
  description = "Effective port allocation and mapping mode selected by variables."
  value = (
    !local.create_nat ? "DISABLED (safe default - no Cloud NAT created)" :
    var.enable_dynamic_port_allocation ? "DYNAMIC_PORT_ALLOCATION (min=${var.min_ports_per_vm}, max=${var.max_ports_per_vm}, EIM=false)" :
    var.enable_endpoint_independent_mapping ? "STATIC_PORT_ALLOCATION + EIM (ports=${var.min_ports_per_vm}, EIM=true)" :
    "STATIC_PORT_ALLOCATION (ports=${var.min_ports_per_vm}, EIM=false)"
  )
}
