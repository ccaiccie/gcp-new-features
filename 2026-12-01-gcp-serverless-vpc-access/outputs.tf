output "safety_mode" {
  description = "Confirms whether the lab is in zero-cost safe-by-default mode."
  value = (
    !var.enable_apis &&
    !var.enable_network &&
    !var.enable_connector &&
    !var.enable_restrictive_firewall
  ) ? "SAFE_BY_DEFAULT: zero billable resources will be created." : "OPT_IN_ACTIVE: review terraform plan carefully before applying."
}

output "vpc_network_id" {
  description = "Self-link/ID of the lab VPC network if created."
  value       = try(google_compute_network.lab_vpc[0].id, null)
}

output "connector_subnet_id" {
  description = "Self-link/ID of the dedicated /28 subnet if created."
  value       = try(google_compute_subnetwork.connector_subnet[0].id, null)
}

output "connector_id" {
  description = "Resource ID of the Serverless VPC Access connector if created."
  value       = try(google_vpc_access_connector.lab_connector[0].id, null)
}

output "connector_state" {
  description = "Operational state of the connector (expected READY once provisioned)."
  value       = try(google_vpc_access_connector.lab_connector[0].state, null)
}

output "connector_network_tags" {
  description = "Automatic network tags assigned by Google Cloud to the connector."
  value = [
    "vpc-connector",
    "vpc-connector-${var.region}-${var.connector_name}",
  ]
}
