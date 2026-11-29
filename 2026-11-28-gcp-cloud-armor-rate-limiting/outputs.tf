output "vpc_name" {
  description = "Name of the lab VPC network."
  value       = google_compute_network.lab_vpc.name
}

output "billable_resources_enabled" {
  description = "Whether the billable External Application Load Balancer and Cloud Armor policy were created."
  value       = var.create_billable_lb_and_policy
}

output "load_balancer_ip" {
  description = "External IPv4 address of the Global External Application Load Balancer (null when billable resources are disabled)."
  value       = var.create_billable_lb_and_policy ? google_compute_global_address.lb_ip[0].address : null
}

output "security_policy_name" {
  description = "Name of the Cloud Armor security policy (null when billable resources are disabled)."
  value       = var.create_billable_lb_and_policy ? google_compute_security_policy.rate_limit_policy[0].name : null
}
