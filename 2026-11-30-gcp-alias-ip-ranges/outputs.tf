output "lab_safety_summary" {
  description = "Shows whether billable resources are enabled. All flags default to false."
  value = {
    enable_network     = var.enable_network
    enable_vm          = var.enable_vm
    enable_external_ip = var.enable_external_ip
    creates_resources  = local.create_network || local.create_vm
  }
}

output "vpc_network_self_link" {
  description = "Self link of the lab VPC network (null when enable_network = false)."
  value       = local.create_network ? google_compute_network.lab_vpc[0].self_link : null
}

output "subnet_self_link" {
  description = "Self link of the lab subnetwork with its secondary IP range (null when enable_network = false)."
  value       = local.create_network ? google_compute_subnetwork.lab_subnet[0].self_link : null
}

output "vm_primary_internal_ip" {
  description = "Primary internal IPv4 address of the optional VM (null when enable_vm = false)."
  value       = local.create_vm ? google_compute_instance.lab_vm[0].network_interface[0].network_ip : null
}

output "vm_alias_ip_ranges" {
  description = "Configured alias IP ranges on nic0 of the optional VM (empty when enable_vm = false)."
  value       = local.create_vm ? google_compute_instance.lab_vm[0].network_interface[0].alias_ip_range : []
}
