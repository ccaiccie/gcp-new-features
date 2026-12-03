output "planned_resource_names" {
  description = "Deterministic names used by this lab (no billable resources are created while enable_* flags remain false)."
  value = {
    vpc                = local.vpc_name
    subnet             = local.subnet_name
    primary_ip         = local.primary_ip_name
    secondary_ip       = local.secondary_ip_name
    regional_boot_disk = local.regional_disk_name
    instance           = local.instance_name
    ha_controller      = local.controller_name
  }
}

output "billable_resources_enabled" {
  description = "Shows whether any opt-in billable flags are enabled."
  value = {
    enable_network       = var.enable_network
    enable_instance      = var.enable_instance
    enable_ha_controller = var.enable_ha_controller
  }
}

output "primary_static_internal_ip" {
  description = "Reserved static internal IP in the primary zone (null when enable_network is false)."
  value       = var.enable_network ? google_compute_address.primary_internal[0].address : null
}

output "secondary_static_internal_ip" {
  description = "Reserved static internal IP in the secondary zone (null when enable_network is false)."
  value       = var.enable_network ? google_compute_address.secondary_internal[0].address : null
}
