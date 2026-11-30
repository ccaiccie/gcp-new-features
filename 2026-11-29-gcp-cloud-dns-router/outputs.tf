output "vpc_network_self_link" {
  description = "Self-link of the hybrid lab VPC network (null when enable_network is false)."
  value       = try(google_compute_network.hybrid_vpc[0].self_link, null)
}

output "subnet_cidr_range" {
  description = "Primary IPv4 CIDR range of the lab subnet (null when enable_network is false)."
  value       = try(google_compute_subnetwork.hybrid_subnet[0].ip_cidr_range, null)
}

output "private_zone_name" {
  description = "Name of the Cloud DNS private managed zone (null when enable_dns is false)."
  value       = try(google_dns_managed_zone.private_zone[0].name, null)
}

output "forwarding_zone_name" {
  description = "Name of the Cloud DNS outbound forwarding zone (null when enable_dns is false)."
  value       = try(google_dns_managed_zone.forwarding_zone[0].name, null)
}

output "inbound_dns_policy_name" {
  description = "Name of the Cloud DNS inbound server policy (null when enable_dns is false)."
  value       = try(google_dns_policy.inbound_forwarding[0].name, null)
}

output "cloud_router_name" {
  description = "Name of the Cloud Router (null when enable_router is false)."
  value       = try(google_compute_router.hybrid_router[0].name, null)
}

output "cloud_router_bgp_asn" {
  description = "Configured Google-side BGP ASN on the Cloud Router (null when enable_router is false)."
  value       = try(google_compute_router.hybrid_router[0].bgp[0].asn, null)
}

output "bgp_peer_name" {
  description = "Name of the configured Cloud Router BGP peer (null when enable_router is false)."
  value       = try(google_compute_router_peer.onprem_peer0[0].name, null)
}
