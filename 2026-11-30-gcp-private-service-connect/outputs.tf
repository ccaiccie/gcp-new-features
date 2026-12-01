output "lab_mode" {
  description = "Confirms whether paid PSC resources are enabled."
  value       = local.create_psc ? "ACTIVE (billable PSC resources enabled - run terraform destroy when finished)" : "SAFE DEFAULT (0 billable PSC endpoints or forwarding rules created)"
}

output "consumer_endpoint_ip" {
  description = "Internal IPv4 address of the consumer Private Service Connect endpoint."
  value       = local.create_psc ? google_compute_address.consumer_endpoint_ip[0].address : null
}

output "consumer_endpoint_psc_connection_id" {
  description = "PSC connection ID of the consumer forwarding rule."
  value       = local.create_psc ? google_compute_forwarding_rule.consumer_psc_endpoint[0].psc_connection_id : null
}

output "producer_service_attachment_self_link" {
  description = "Self link of the producer Private Service Connect service attachment."
  value       = local.create_psc ? google_compute_service_attachment.producer_attachment[0].self_link : null
}

output "service_fqdn" {
  description = "Consumer private DNS name when enable_dns is true."
  value       = local.create_dns ? google_dns_record_set.consumer_endpoint_a[0].name : null
}
