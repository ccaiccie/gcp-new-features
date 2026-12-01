output "vpc_network_id" {
  description = "ID of the lab VPC network (null when enable_vpc = false)."
  value       = try(google_compute_network.lab_vpc[0].id, null)
}

output "regional_proxy_active_self_link" {
  description = "Self link of the ACTIVE REGIONAL_MANAGED_PROXY subnet."
  value       = try(google_compute_subnetwork.regional_proxy_active[0].self_link, null)
}

output "regional_proxy_backup_self_link" {
  description = "Self link of the optional BACKUP REGIONAL_MANAGED_PROXY subnet."
  value       = try(google_compute_subnetwork.regional_proxy_backup[0].self_link, null)
}

output "global_proxy_active_self_link" {
  description = "Self link of the optional ACTIVE GLOBAL_MANAGED_PROXY subnet."
  value       = try(google_compute_subnetwork.global_proxy_active[0].self_link, null)
}

output "backend_firewall_rule_name" {
  description = "Name of the optional ingress allow firewall rule for Envoy proxies."
  value       = try(google_compute_firewall.allow_from_regional_proxies[0].name, null)
}
