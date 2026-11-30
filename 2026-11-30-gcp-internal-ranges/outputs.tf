output "safety_status" {
  description = "Confirms whether any resources were enabled."
  value = local.any_range_enabled || var.enable_vpc_network ? (
    "Opt-in resources enabled. Review terraform plan carefully before applying."
    ) : (
    "SAFE DEFAULT: All enable_* flags are false. Zero networks and zero internal ranges will be created."
  )
}

output "lab_vpc_name" {
  description = "Name of the opt-in lab VPC network, if created."
  value       = var.enable_vpc_network ? google_compute_network.lab_vpc[0].name : null
}

output "specific_ipv4_cidr" {
  description = "Allocated CIDR of the specific IPv4 internal range, if created."
  value       = var.enable_specific_ipv4_range ? google_network_connectivity_internal_range.specific_ipv4[0].ip_cidr_range : null
}

output "auto_ipv4_allocated_cidr" {
  description = "CIDR automatically allocated by Google Cloud for auto_ipv4, if created."
  value       = var.enable_auto_ipv4_range ? google_network_connectivity_internal_range.auto_ipv4[0].ip_cidr_range : null
}

output "external_ipv6_cidr" {
  description = "Specific IPv6 CIDR reserved for external use, if created."
  value       = var.enable_external_ipv6_range ? google_network_connectivity_internal_range.external_ipv6[0].ip_cidr_range : null
}

output "overlap_ipv4_cidr" {
  description = "CIDR of the overlap-enabled IPv4 internal range, if created."
  value       = var.enable_overlap_ipv4_range ? google_network_connectivity_internal_range.overlap_ipv4[0].ip_cidr_range : null
}

output "peer_ipv4_cidr" {
  description = "CIDR of the FOR_PEER IPv4 internal range, if created."
  value       = var.enable_peer_ipv4_range ? google_network_connectivity_internal_range.peer_ipv4[0].ip_cidr_range : null
}
