output "enabled_modules" {
  description = "Summary of opt-in flags (all false by default for zero billable resources)."
  value = {
    enable_kms_pqc_sign        = var.enable_kms_pqc_sign
    enable_kem_key             = var.enable_kem_key
    enable_quantum_safe_import = var.enable_quantum_safe_import
    enable_ssl_policy          = var.enable_ssl_policy
    enable_org_policy          = var.enable_org_policy
    enable_load_balancer       = var.enable_load_balancer
  }
}

output "kms_pqc_sign_key_id" {
  description = "Resource ID of the optional Cloud KMS PQC signing key."
  value       = try(google_kms_crypto_key.pqc_sign[0].id, null)
}

output "kms_pqc_kem_key_id" {
  description = "Resource ID of the optional Cloud KMS PQC KEM key."
  value       = try(google_kms_crypto_key.pqc_kem[0].id, null)
}

output "kms_hpke_import_job_id" {
  description = "Resource ID of the optional Cloud KMS Preview HPKE import job."
  value       = try(google_kms_key_ring_import_job.pqc_hpke_import[0].id, null)
}

output "ssl_policy_self_link" {
  description = "Self link of the optional TLS 1.3 RESTRICTED SSL policy."
  value       = try(google_compute_ssl_policy.tls13_restricted[0].self_link, null)
}

output "org_policy_name" {
  description = "Resource name of the optional gcp.restrictTLSVersion organization policy."
  value       = try(google_org_policy_policy.restrict_tls_version[0].name, null)
}

output "load_balancer_ip" {
  description = "External IP address of the optional Global External Application Load Balancer."
  value       = try(google_compute_global_address.pqc_lb_ip[0].address, null)
}
