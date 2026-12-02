output "project_id" {
  description = "Project where the lab was configured."
  value       = var.project_id
}

output "vpc_name" {
  description = "Name of the lab VPC network."
  value       = google_compute_network.lab_vpc.name
}

output "vpc_enforcement_order" {
  description = "Network firewall policy enforcement order set on the lab VPC."
  value       = google_compute_network.lab_vpc.network_firewall_policy_enforcement_order
}

output "subnet_name" {
  description = "Name of the private lab subnet."
  value       = google_compute_subnetwork.lab_subnet.name
}

output "address_group_id" {
  description = "Resource ID of the project-scoped global address group."
  value       = google_network_security_address_group.trusted_egress.id
}

output "secure_tag_key_id" {
  description = "Resource ID of the GCE_FIREWALL Secure Tag key."
  value       = google_tags_tag_key.role.id
}

output "secure_tag_value_web_id" {
  description = "Resource ID of the web Secure Tag value."
  value       = google_tags_tag_value.web.id
}

output "global_firewall_policy_name" {
  description = "Name of the global network firewall policy."
  value       = google_compute_network_firewall_policy.global.name
}

output "regional_firewall_policy_name" {
  description = "Name of the regional network firewall policy."
  value       = google_compute_region_network_firewall_policy.regional.name
}

output "vm_name" {
  description = "Name of the IAP-only lab VM, or null if enable_lab_vm is false."
  value       = var.enable_lab_vm ? google_compute_instance.lab_vm[0].name : null
}

output "vm_internal_ip" {
  description = "Primary internal IPv4 address of the lab VM, or null if enable_lab_vm is false."
  value       = var.enable_lab_vm ? google_compute_instance.lab_vm[0].network_interface[0].network_ip : null
}

output "iap_ssh_command" {
  description = "Command to SSH to the private lab VM through Identity-Aware Proxy."
  value       = var.enable_lab_vm ? "gcloud compute ssh ${google_compute_instance.lab_vm[0].name} --zone=${var.zone} --tunnel-through-iap --project=${var.project_id}" : "Lab VM was not created (enable_lab_vm = false)."
}

output "enterprise_ips_enabled" {
  description = "Whether Cloud NGFW Enterprise IPS resources were requested."
  value       = var.enable_enterprise_ips
}

output "firewall_endpoint_id" {
  description = "ID of the zonal firewall endpoint, or null when enable_enterprise_ips is false."
  value       = var.enable_enterprise_ips ? google_network_security_firewall_endpoint.zonal[0].id : null
}

output "logging_query" {
  description = "Cloud Logging query to inspect Firewall Rules Logging for this lab VPC."
  value       = "resource.type=\"gce_subnetwork\"\nlogName=\"projects/${var.project_id}/logs/compute.googleapis.com%2Ffirewall\"\njsonPayload.rule_details.reference:\"${var.name_prefix}\""
}

output "next_steps" {
  description = "Verification commands after a successful apply (run these personally; do not skip terraform destroy when finished)."
  value       = <<-EOT
    gcloud compute networks describe ${google_compute_network.lab_vpc.name} --project=${var.project_id} --format='value(networkFirewallPolicyEnforcementOrder)'
    gcloud compute network-firewall-policies describe ${google_compute_network_firewall_policy.global.name} --global --project=${var.project_id}
    gcloud compute network-firewall-policies get-effective-firewalls --network=${google_compute_network.lab_vpc.name} --project=${var.project_id}
    ${var.enable_lab_vm ? "gcloud compute instances get-effective-firewalls ${google_compute_instance.lab_vm[0].name} --zone=${var.zone} --project=${var.project_id}" : "# lab VM disabled"}
  EOT
}
