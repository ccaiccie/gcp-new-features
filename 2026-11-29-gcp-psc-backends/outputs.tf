output "psc_backend_enabled" {
  description = "Whether the Private Service Connect NEG resource is enabled."
  value       = local.create_neg
}

output "load_balancer_enabled" {
  description = "Whether the Global External Application Load Balancer resources are enabled."
  value       = local.create_lb
}

output "psc_neg_id" {
  description = "Resource ID of the Private Service Connect NEG, if created."
  value       = local.create_neg ? google_compute_region_network_endpoint_group.psc_neg[0].id : null
}

output "load_balancer_ip_address" {
  description = "Reserved global external IPv4 address of the load balancer, if created."
  value       = local.create_lb ? google_compute_global_address.lb_ip[0].address : null
}

output "backend_service_id" {
  description = "Resource ID of the global backend service, if created."
  value       = local.create_lb ? google_compute_backend_service.psc_backend_service[0].id : null
}
