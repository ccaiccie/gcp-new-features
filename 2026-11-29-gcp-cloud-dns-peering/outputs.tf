output "producer_vpc_id" {
  description = "Self link / ID of the producer VPC network (null when enable_network = false)."
  value       = try(google_compute_network.producer_vpc[0].id, null)
}

output "consumer_vpc_id" {
  description = "Self link / ID of the consumer VPC network (null when enable_network = false)."
  value       = try(google_compute_network.consumer_vpc[0].id, null)
}

output "producer_private_zone" {
  description = "Name of the authoritative private DNS zone in the producer VPC."
  value       = try(google_dns_managed_zone.producer_private_zone[0].name, null)
}

output "consumer_peering_zone" {
  description = "Name of the one-way Cloud DNS peering zone targeting the producer VPC."
  value       = try(google_dns_managed_zone.consumer_peering_zone[0].name, null)
}

output "sample_record_fqdn" {
  description = "Sample FQDN created in the producer private zone."
  value       = try(google_dns_record_set.producer_app_a[0].name, null)
}

output "inbound_server_policy" {
  description = "Name of the optional inbound DNS server policy on the producer VPC."
  value       = try(google_dns_policy.producer_inbound_policy[0].name, null)
}
