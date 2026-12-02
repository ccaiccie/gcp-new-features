output "planned_network_profile_name" {
  description = "Computed network profile resource name based on zone and network_profile_type."
  value       = local.network_profile_name
}

output "planned_network_profile_uri" {
  description = "Computed network profile self-link URI used when enable_profiled_vpc is true."
  value       = local.network_profile_uri
}

output "safety_summary" {
  description = "Shows which optional resources are enabled. All flags default to false for zero-cost dry runs."
  value = {
    enable_regular_vpc          = var.enable_regular_vpc
    enable_profiled_vpc         = var.enable_profiled_vpc
    enable_roce_firewall_policy = var.enable_roce_firewall_policy
    planned_mtu_bytes           = var.rdma_mtu
    ipv4_subnet_eligible        = var.network_profile_type != "vpc-roce-metal"
  }
}

output "profiled_vpc_self_link" {
  description = "Self-link of the created RDMA-profiled VPC network, or null when disabled."
  value       = var.enable_profiled_vpc ? google_compute_network.profiled_vpc[0].self_link : null
}

output "regular_vpc_self_link" {
  description = "Self-link of the created regular VPC network, or null when disabled."
  value       = var.enable_regular_vpc ? google_compute_network.regular_vpc[0].self_link : null
}
