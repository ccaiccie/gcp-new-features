output "safety_mode_active" {
  description = "True when both enable_hybrid_neg and enable_load_balancer are false (zero billable resources created)."
  value       = !(var.enable_hybrid_neg || var.enable_load_balancer || var.create_vpc)
}

output "hybrid_neg_id" {
  description = "ID of the hybrid connectivity NEG when enable_hybrid_neg is true."
  value       = var.enable_hybrid_neg ? google_compute_network_endpoint_group.hybrid_neg[0].id : null
}

output "hybrid_endpoints_configured" {
  description = "List of configured non-GCP IP:port endpoints."
  value       = var.enable_hybrid_neg ? [for k, v in google_compute_network_endpoint.hybrid_endpoints : "${v.ip_address}:${v.port}"] : []
}

output "backend_service_id" {
  description = "ID of the backend service when both enable_hybrid_neg and enable_load_balancer are true."
  value       = (var.enable_hybrid_neg && var.enable_load_balancer) ? google_compute_backend_service.hybrid_backend[0].id : null
}

output "load_balancer_ip" {
  description = "External IP address of the global forwarding rule when enabled."
  value       = (var.enable_hybrid_neg && var.enable_load_balancer) ? google_compute_global_forwarding_rule.hybrid_forwarding_rule[0].ip_address : null
}
