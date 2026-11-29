output "vpc_name" {
  description = "Name of the lab VPC network."
  value       = google_compute_network.lab_vpc.name
}

output "vm_name" {
  description = "Name of the private lab VM."
  value       = google_compute_instance.lab_vm.name
}

output "vm_internal_ip" {
  description = "Primary internal IPv4 address of the lab VM."
  value       = google_compute_instance.lab_vm.network_interface[0].network_ip
}

output "address_group_id" {
  description = "Full resource ID of the project-scoped global address group."
  value       = google_network_security_address_group.trusted_egress.id
}

output "firewall_policy_name" {
  description = "Name of the global network firewall policy."
  value       = google_compute_network_firewall_policy.lab_policy.name
}

output "ngfw_standard_rules_enabled" {
  description = "Whether the billable Cloud NGFW Standard rules (FQDN + Geolocation) are enabled."
  value       = var.enable_ngfw_standard_rules
}

output "iap_ssh_command" {
  description = "Command to connect to the private lab VM through Identity-Aware Proxy."
  value       = "gcloud compute ssh ${google_compute_instance.lab_vm.name} --zone=${var.zone} --tunnel-through-iap --project=${var.project_id}"
}
