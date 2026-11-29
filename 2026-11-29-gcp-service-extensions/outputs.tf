output "lab_status" {
  description = "Summary of which lab components are enabled. All default to false for zero cost."
  value = {
    enable_load_balancer     = var.enable_load_balancer
    enable_service_extension = var.enable_service_extension
    enable_route_extension   = var.enable_route_extension
    enable_authz_extension   = var.enable_authz_extension
    fail_open                = var.fail_open
    note                     = var.enable_load_balancer ? "Opt-in enabled. Remember to run terraform destroy when finished." : "Safe-by-default mode: zero billable resources planned."
  }
}

output "forwarding_rule_self_link" {
  description = "Self link of the lab forwarding rule when enable_load_balancer = true."
  value       = try(google_compute_forwarding_rule.lab[0].self_link, null)
}

output "traffic_extension_id" {
  description = "Resource ID of the LbTrafficExtension when enabled."
  value       = try(google_network_services_lb_traffic_extension.lab[0].id, null)
}

output "route_extension_id" {
  description = "Resource ID of the LbRouteExtension when enabled."
  value       = try(google_network_services_lb_route_extension.lab[0].id, null)
}

output "authz_extension_id" {
  description = "Resource ID of the AuthzExtension when enabled."
  value       = try(google_network_services_authz_extension.lab[0].id, null)
}
