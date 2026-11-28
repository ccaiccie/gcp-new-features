output "source_service_url" {
  description = "HTTPS URL of the source Cloud Run service."
  value       = google_cloud_run_v2_service.source.uri
}

output "destination_service_url" {
  description = "HTTPS URL of the IAM-protected destination Cloud Run service."
  value       = google_cloud_run_v2_service.destination.uri
}

output "source_service_account" {
  description = "Service account email attached to the source Cloud Run service."
  value       = google_service_account.source_sa.email
}

output "next_gcloud_commands" {
  description = "gcloud beta commands to enable ambient networking (global scope) and create the express link."
  value       = <<-EOT
    # 1. Enable ambient networking (global scope) on the source service
    gcloud beta run services update ${var.source_service_name} \
      --ambient-networking \
      --ambient-scope=global \
      --region=${var.region} \
      --project=${var.project_id}

    # 2. Create the express link (with custom hostname my-backend)
    gcloud beta network-services express-links create ${var.express_link_name} \
      --location=global \
      --project=${var.project_id} \
      --source-services=//run.googleapis.com/projects/${var.project_id}/locations/${var.region}/services/${var.source_service_name} \
      --destination-services=//run.googleapis.com/projects/${var.project_id}/locations/${var.region}/services/${var.destination_service_name} \
      --matches-hostname="my-backend"
  EOT
}
