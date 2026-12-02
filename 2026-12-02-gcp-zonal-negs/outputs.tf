output "safe_by_default_status" {
  description = "Shows which optional lab components are enabled."
  value = {
    enable_network            = var.enable_network
    enable_gce_vm_ip_port_neg = var.enable_gce_vm_ip_port_neg
    enable_gce_vm_ip_neg      = var.enable_gce_vm_ip_neg
    enable_sample_endpoints   = var.enable_sample_endpoints
  }
}

output "gce_vm_ip_port_neg_name" {
  description = "Name of the GCE_VM_IP_PORT zonal NEG, if created."
  value       = length(google_compute_network_endpoint_group.ip_port) > 0 ? google_compute_network_endpoint_group.ip_port[0].name : "disabled"
}

output "gce_vm_ip_neg_name" {
  description = "Name of the GCE_VM_IP zonal NEG, if created."
  value       = length(google_compute_network_endpoint_group.ip_only) > 0 ? google_compute_network_endpoint_group.ip_only[0].name : "disabled"
}

output "health_check_name" {
  description = "Name of the USE_SERVING_PORT HTTP health check, if created."
  value       = length(google_compute_health_check.serving_port) > 0 ? google_compute_health_check.serving_port[0].name : "disabled"
}

output "sample_vm_internal_ip" {
  description = "Primary internal IPv4 address of the optional sample VM, if created."
  value       = length(google_compute_instance.sample_vm) > 0 ? google_compute_instance.sample_vm[0].network_interface[0].network_ip : "disabled"
}
