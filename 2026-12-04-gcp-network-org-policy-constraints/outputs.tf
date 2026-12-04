output "policy_parent" {
  description = "Configured parent resource for organization policies."
  value       = var.policy_parent
}

output "enabled_guardrails" {
  description = "Map showing which optional lab resources are enabled (all default to false)."
  value = {
    vm_external_ip_access        = var.enable_external_ip_constraint
    restrict_vpc_peering         = var.enable_vpc_peering_constraint
    restrict_cloud_nat_usage     = var.enable_cloud_nat_constraint
    restrict_load_balancer_types = var.enable_load_balancer_type_constraint
    skip_default_network         = var.enable_skip_default_network_constraint
    protocol_forwarding_dry_run  = var.enable_dry_run
    custom_constraint            = var.enable_custom_constraint
  }
}

output "created_policy_names" {
  description = "Names of any organization policies created when flags are opted in."
  value = compact([
    try(google_org_policy_policy.vm_external_ip_access[0].name, ""),
    try(google_org_policy_policy.restrict_vpc_peering[0].name, ""),
    try(google_org_policy_policy.restrict_cloud_nat_usage[0].name, ""),
    try(google_org_policy_policy.restrict_lb_types[0].name, ""),
    try(google_org_policy_policy.skip_default_network[0].name, ""),
    try(google_org_policy_policy.protocol_forwarding_dry_run[0].name, ""),
    try(google_org_policy_custom_constraint.deny_auto_create_subnetworks[0].name, ""),
  ])
}
