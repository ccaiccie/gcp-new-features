output "lab_mode" {
  description = "Confirms whether billable NCC spoke resources are enabled."
  value = (
    var.enable_hub && var.enable_vpc_spoke
    ? "ACTIVE (hub + VPC spoke enabled — run terraform destroy the same day!)"
    : (var.enable_hub ? "HUB_ONLY (no spokes enabled)" : "SAFE_DEFAULT (zero resources created)")
  )
}

output "hub_id" {
  description = "ID of the Network Connectivity Center hub, if created."
  value       = var.enable_hub ? google_network_connectivity_hub.lab_hub[0].id : null
}

output "vpc_spoke_id" {
  description = "ID of the VPC spoke, if created."
  value       = var.enable_hub && var.enable_vpc_spoke ? google_network_connectivity_spoke.workload_vpc_spoke[0].id : null
}

output "workload_vpc_self_link" {
  description = "Self link of the custom-mode workload VPC, if created."
  value       = var.enable_hub && var.enable_vpc_spoke ? google_compute_network.workload_vpc[0].self_link : null
}
