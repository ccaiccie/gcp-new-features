output "safety_status" {
  description = "Confirms whether any billable opt-in flags are enabled."
  value = {
    enable_required_apis       = var.enable_required_apis
    enable_vpc_network         = var.enable_vpc_network
    enable_proxy_only_subnet   = var.enable_proxy_only_subnet
    enable_sandbox_gke_cluster = var.enable_sandbox_gke_cluster
    zero_cost_default_active = !(
      var.enable_required_apis ||
      var.enable_vpc_network ||
      var.enable_proxy_only_subnet ||
      var.enable_sandbox_gke_cluster
    )
  }
}

output "vpc_network_id" {
  description = "Sandbox VPC network ID (null when enable_vpc_network is false)."
  value       = try(google_compute_network.sandbox_vpc[0].id, null)
}

output "proxy_only_subnet_id" {
  description = "REGIONAL_MANAGED_PROXY subnet ID (null when enable_proxy_only_subnet is false)."
  value       = try(google_compute_subnetwork.proxy_only[0].id, null)
}

output "sandbox_gke_cluster_name" {
  description = "Sandbox GKE cluster name (null when enable_sandbox_gke_cluster is false)."
  value       = try(google_container_cluster.sandbox[0].name, null)
}

output "next_step_cli_walkthrough" {
  description = "Reminder for preview CRDs and beta CLI commands not yet covered by Terraform."
  value       = "Run 'bash ./cli-walkthrough.sh' (defaults to EXECUTE=0 dry-run) to inspect GCPAgentGateway, GCPAuthzPolicy, GCPEgressPolicy, GCPExtensionBinding, and Model Armor commands."
}
