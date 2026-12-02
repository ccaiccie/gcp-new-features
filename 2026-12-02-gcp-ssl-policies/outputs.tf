output "lab_safety_summary" {
  description = "Shows which optional SSL policies are enabled. All flags default to false."
  value = {
    enable_global_restricted_policy = var.enable_global_restricted_policy
    enable_global_tls13_policy      = var.enable_global_tls13_policy
    enable_global_fips_policy       = var.enable_global_fips_policy
    enable_regional_modern_policy   = var.enable_regional_modern_policy
    enable_global_custom_policy     = var.enable_global_custom_policy
    load_balancers_defined          = false
    target_proxies_defined          = false
    ssl_certificates_defined        = false
    forwarding_rules_defined        = false
  }
}

output "global_restricted_policy_self_link" {
  description = "Self-link of the optional global RESTRICTED (TLS 1.2) SSL policy, or null when disabled."
  value       = try(google_compute_ssl_policy.global_restricted[0].self_link, null)
}

output "global_tls13_policy_self_link" {
  description = "Self-link of the optional global RESTRICTED (TLS 1.3) SSL policy, or null when disabled."
  value       = try(google_compute_ssl_policy.global_tls13[0].self_link, null)
}

output "global_fips_policy_self_link" {
  description = "Self-link of the optional global FIPS_202205 (TLS 1.2) SSL policy, or null when disabled."
  value       = try(google_compute_ssl_policy.global_fips[0].self_link, null)
}

output "regional_modern_policy_self_link" {
  description = "Self-link of the optional regional MODERN (TLS 1.2) SSL policy, or null when disabled."
  value       = try(google_compute_region_ssl_policy.regional_modern[0].self_link, null)
}

output "global_custom_policy_self_link" {
  description = "Self-link of the optional global CUSTOM (TLS 1.2) SSL policy, or null when disabled."
  value       = try(google_compute_ssl_policy.global_custom[0].self_link, null)
}
