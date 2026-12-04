output "safe_mode_active" {
  description = "True when no billable Interconnect resource is enabled."
  value       = !var.enable_interconnect
}

output "interconnect_name" {
  description = "Name of the Interconnect resource when enable_interconnect = true, otherwise null."
  value       = try(google_compute_interconnect.macsec_demo[0].name, null)
}

output "macsec_enabled" {
  description = "Whether MACsec enforcement is requested on the Interconnect."
  value       = try(google_compute_interconnect.macsec_demo[0].macsec_enabled, false)
}

output "fail_open_policy" {
  description = "Effective security policy label: should-secure (fail-open) or must-secure (fail-closed)."
  value       = var.fail_open ? "should-secure (fail-open, testing only)" : "must-secure (fail-closed, default)"
}

output "key_names_only" {
  description = "Placeholder key names configured in Terraform. Real CAK and CKN values are generated server-side and never output here."
  value       = [for k in var.pre_shared_keys : k.name]
}
