output "safe_mode_active" {
  description = "True when all resource-creation flags are false and terraform apply creates zero billable resources."
  value       = !(var.enable_network || var.enable_instance_group || var.enable_backend_service)
}

output "effective_connection_draining_timeout_sec" {
  description = "Effective connection draining timeout (0 when enable_connection_draining is false; 0..3600 when enabled)."
  value       = local.effective_draining_timeout_sec
}

output "network_name" {
  description = "Created VPC network name, or null when enable_network is false."
  value       = local.create_network ? google_compute_network.lab[0].name : null
}

output "managed_instance_group" {
  description = "Created managed instance group self link, or null when disabled."
  value       = local.create_instance_group ? google_compute_instance_group_manager.backend[0].instance_group : null
}

output "backend_service_name" {
  description = "Created regional backend service name, or null when enable_backend_service is false."
  value       = local.create_backend_service ? google_compute_region_backend_service.lab[0].name : null
}
