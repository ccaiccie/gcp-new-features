output "vpc_network_id" {
  description = "ID of the lab VPC network."
  value       = google_compute_network.lab_vpc.id
}

output "subnet_id" {
  description = "ID of the lab subnetwork."
  value       = google_compute_subnetwork.lab_subnet.id
}

output "cloud_ids_enabled" {
  description = "Whether the billable Cloud IDS endpoint is enabled."
  value       = var.enable_cloud_ids
}

output "ids_endpoint_id" {
  description = "Resource ID of the Cloud IDS endpoint (null when enable_cloud_ids = false)."
  value       = var.enable_cloud_ids ? google_cloud_ids_endpoint.lab_endpoint[0].id : null
}

output "ids_endpoint_forwarding_rule" {
  description = "Forwarding rule URL used as the Packet Mirroring collector_ilb target."
  value       = var.enable_cloud_ids ? google_cloud_ids_endpoint.lab_endpoint[0].endpoint_forwarding_rule : null
}

output "ids_endpoint_ip" {
  description = "Internal IP address of the Cloud IDS endpoint."
  value       = var.enable_cloud_ids ? google_cloud_ids_endpoint.lab_endpoint[0].endpoint_ip : null
}

output "packet_mirroring_id" {
  description = "Resource ID of the Packet Mirroring policy (null when disabled)."
  value       = (var.enable_cloud_ids && var.enable_packet_mirroring) ? google_compute_packet_mirroring.lab_mirror[0].id : null
}
