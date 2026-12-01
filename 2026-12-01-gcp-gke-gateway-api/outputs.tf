output "safe_mode_status" {
  description = "Confirms whether any billable resource flags are enabled."
  value = {
    enable_network           = var.enable_network
    enable_proxy_only_subnet = var.enable_proxy_only_subnet
    enable_gke_cluster       = var.enable_gke_cluster
    resources_planned        = (var.enable_network ? 2 : 0) + (var.enable_network && var.enable_proxy_only_subnet ? 1 : 0) + (var.enable_network && var.enable_gke_cluster ? 1 : 0)
  }
}

output "vpc_network_name" {
  description = "VPC network name when enable_network is true."
  value       = var.enable_network ? google_compute_network.lab_vpc[0].name : null
}

output "proxy_only_subnet_name" {
  description = "Proxy-only subnet name when enable_network and enable_proxy_only_subnet are true."
  value       = var.enable_network && var.enable_proxy_only_subnet ? google_compute_subnetwork.proxy_only[0].name : null
}

output "gke_cluster_name" {
  description = "GKE cluster name when enable_network and enable_gke_cluster are true."
  value       = var.enable_network && var.enable_gke_cluster ? google_container_cluster.lab_gke[0].name : null
}
