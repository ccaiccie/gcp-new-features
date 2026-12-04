output "safety_status" {
  description = "Confirms whether any billable resource flags are enabled."
  value = {
    enable_project_services     = var.enable_project_services
    enable_network_edge_policy  = var.enable_network_edge_policy
    enable_network_edge_service = var.enable_network_edge_service
    enable_custom_rules_policy  = var.enable_custom_rules_policy
    enable_vm_attachment        = var.enable_vm_attachment
  }
}

output "network_ddos_policy_self_link" {
  description = "Self link of the regional CLOUD_ARMOR_NETWORK policy for Advanced network DDoS protection (null when disabled)."
  value       = var.enable_network_edge_policy ? google_compute_region_security_policy.network_ddos[0].self_link : null
}

output "network_edge_security_service_id" {
  description = "Resource ID of the regional Network Edge Security Service (null when disabled)."
  value       = (var.enable_network_edge_policy && var.enable_network_edge_service) ? google_compute_network_edge_security_service.regional_service[0].id : null
}

output "custom_rules_policy_self_link" {
  description = "Self link of the separate regional CLOUD_ARMOR_NETWORK policy for custom rules and byte-offset filtering (null when disabled)."
  value       = var.enable_custom_rules_policy ? google_compute_region_security_policy.custom_rules[0].self_link : null
}

output "vm_attachment_command" {
  description = "Official gcloud command to attach the custom rules policy to the optional VM NIC (only populated when both custom rules policy and VM are enabled)."
  value = (var.enable_custom_rules_policy && var.enable_vm_attachment) ? (
    "gcloud beta compute instances network-interfaces update ${google_compute_instance.lab_vm[0].name} --security-policy=${google_compute_region_security_policy.custom_rules[0].name} --security-policy-region=${var.region} --network-interface=nic0 --zone=${var.zone}"
  ) : null
}
