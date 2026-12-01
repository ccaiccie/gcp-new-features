output "safe_by_default_status" {
  description = "Confirms whether any billable lab resources are enabled."
  value = (
    var.enable_lab_network ||
    var.enable_cloud_nat ||
    var.enable_nat_logging ||
    var.enable_dropped_log_metric ||
    var.enable_monitoring_alert
  ) ? "OPT_IN_ENABLED" : "SAFE_DRY_RUN_ZERO_RESOURCES"
}

output "nat_gateway_name" {
  description = "Name of the lab Cloud NAT gateway when created."
  value       = length(google_compute_router_nat.lab_nat) > 0 ? google_compute_router_nat.lab_nat[0].name : null
}

output "nat_log_filter" {
  description = "Configured Cloud NAT log filter when logging is enabled."
  value       = var.enable_nat_logging ? var.nat_log_filter : "DISABLED"
}

output "logs_explorer_query_dropped" {
  description = "Logs Explorer query for Cloud NAT dropped egress allocations."
  value       = "resource.type=\"nat_gateway\" AND logName=\"projects/${var.project_id}/logs/compute.googleapis.com%2Fnat_flows\" AND jsonPayload.allocation_status=\"DROPPED\""
}

output "gcloud_read_logs_command" {
  description = "Official gcloud command to read recent Cloud NAT log entries."
  value       = "gcloud logging read 'resource.type=nat_gateway' --project=${var.project_id} --limit=10 --format=json"
}

output "monitoring_alert_policy_name" {
  description = "Resource name of the Cloud Monitoring alert policy when created."
  value       = length(google_monitoring_alert_policy.nat_allocation_failed) > 0 ? google_monitoring_alert_policy.nat_allocation_failed[0].name : null
}
