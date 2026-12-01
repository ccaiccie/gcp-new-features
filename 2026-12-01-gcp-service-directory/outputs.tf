output "lab_mode" {
  description = "Confirms whether the lab is in safe dry-run mode (zero resources created)."
  value       = (!var.enable_apis && !var.enable_namespace && !var.enable_service && !var.enable_endpoints && !var.enable_dns_zone) ? "SAFE_DEFAULT_ZERO_RESOURCES" : "OPT_IN_ACTIVE"
}

output "namespace_name" {
  description = "Full resource name of the Service Directory namespace, if created."
  value       = try(google_service_directory_namespace.lab[0].id, null)
}

output "service_name" {
  description = "Full resource name of the Service Directory service, if created."
  value       = try(google_service_directory_service.lab[0].id, null)
}

output "endpoint_names" {
  description = "Map of registered Service Directory endpoint resource names, if created."
  value       = { for k, ep in google_service_directory_endpoint.lab : k => ep.id }
}

output "dns_zone_name" {
  description = "Cloud DNS Service Directory private zone name, if created."
  value       = try(google_dns_managed_zone.service_directory_zone[0].name, null)
}

output "expected_dns_a_query" {
  description = "Expected A/AAAA DNS query format per official docs: SERVICE_NAME.ZONE_DOMAIN_NAME."
  value       = "${var.service_id}.${var.dns_domain_name}"
}

output "expected_dns_srv_query" {
  description = "Expected SRV DNS query format per official docs: _SERVICE_NAME._tcp.SERVICE_NAME.ZONE_DOMAIN_NAME."
  value       = "_${var.service_id}._tcp.${var.service_id}.${var.dns_domain_name}"
}
