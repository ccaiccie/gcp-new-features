output "global_health_check_self_link" {
  description = "Self-link of the optional global HTTP health check, or null when disabled."
  value       = var.enable_global_health_check ? google_compute_health_check.global_http[0].self_link : null
}

output "regional_health_check_self_link" {
  description = "Self-link of the optional regional TCP health check, or null when disabled."
  value       = var.enable_regional_health_check ? google_compute_region_health_check.regional_tcp[0].self_link : null
}

output "logging_enabled" {
  description = "Whether log_config.enable is set to true for enabled lab health checks."
  value       = var.enable_health_check_logging
}

output "logs_explorer_base_filter" {
  description = "Documented Cloud Logging base filter for health check transition logs in the configured project."
  value       = "logName=\"projects/${var.project_id}/logs/compute.googleapis.com%2Fhealthchecks\""
}
