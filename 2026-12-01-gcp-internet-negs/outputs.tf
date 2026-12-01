output "global_internet_neg_name" {
  description = "Name of the Global Internet NEG (null when enable_global_internet_neg is false)."
  value       = try(google_compute_global_network_endpoint_group.external_origin[0].name, null)
}

output "global_lb_ipv4_address" {
  description = "Reserved global static IPv4 address for the load balancer frontend (null when disabled)."
  value       = try(google_compute_global_address.lb_ip[0].address, null)
}

output "regional_internet_neg_name" {
  description = "Name of the Regional Internet NEG (null when enable_regional_internet_neg is false)."
  value       = try(google_compute_region_network_endpoint_group.regional_external_origin[0].name, null)
}

output "google_egress_allowlist_lookup" {
  description = "Official DNS TXT record to query for Google egress IP ranges used by Global Internet NEGs."
  value       = "nslookup -q=TXT _cloud-eoips.googleusercontent.com 8.8.8.8"
}
