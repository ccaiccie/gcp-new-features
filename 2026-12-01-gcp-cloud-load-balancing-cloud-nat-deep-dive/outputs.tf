output "safe_mode_status" {
  description = "Confirms whether paid Load Balancing or Cloud NAT resources are enabled."
  value = {
    enable_load_balancer = var.enable_load_balancer
    enable_cloud_nat     = var.enable_cloud_nat
    billable_resources   = (var.enable_load_balancer || var.enable_cloud_nat) ? "ENABLED — remember to run terraform destroy the same day" : "NONE (safe-by-default mode)"
  }
}

output "internal_nlb_ip" {
  description = "Internal IP address assigned to the Internal Passthrough Network Load Balancer forwarding rule."
  value       = var.enable_load_balancer ? google_compute_forwarding_rule.ilb[0].ip_address : null
}

output "cloud_nat_manual_ips" {
  description = "Manual external IPv4 addresses reserved for the Cloud NAT gateway."
  value       = var.enable_cloud_nat ? google_compute_address.nat_ip[*].address : []
}
