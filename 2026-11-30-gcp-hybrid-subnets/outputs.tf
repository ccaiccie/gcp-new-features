output "safety_status" {
  description = "Confirms whether any billable or cloud resources are opted in."
  value = {
    enable_vpc           = var.enable_vpc
    enable_hybrid_subnet = var.enable_hybrid_subnet
    enable_firewall_rule = var.enable_firewall_rule
    enable_cloud_router  = var.enable_cloud_router
  }
}

output "vpc_id" {
  description = "VPC network ID if created by this lab."
  value       = var.enable_vpc ? google_compute_network.hybrid_vpc[0].id : null
}

output "hybrid_subnet_id" {
  description = "Hybrid Subnet ID if created by this lab."
  value       = var.enable_hybrid_subnet ? google_compute_subnetwork.hybrid_subnet[0].id : null
}

output "hybrid_subnet_overlap_enabled" {
  description = "Current allow_subnet_cidr_routes_overlap setting on the subnet if created."
  value       = var.enable_hybrid_subnet ? google_compute_subnetwork.hybrid_subnet[0].allow_subnet_cidr_routes_overlap : null
}

output "cloud_router_id" {
  description = "Cloud Router ID if created by this lab."
  value       = var.enable_cloud_router ? google_compute_router.hybrid_router[0].id : null
}
