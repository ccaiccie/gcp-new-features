output "lab_mode_summary" {
  description = "Shows which billable resource groups are enabled."
  value = {
    enable_network             = var.enable_network
    enable_private_nat_subnets = var.enable_private_nat_subnets
    enable_cluster             = var.enable_cluster
    enable_granular_nat        = var.enable_granular_nat
  }
}

output "vpc_network_name" {
  description = "Name of the lab VPC network (null when enable_network = false)."
  value       = var.enable_network ? google_compute_network.lab[0].name : null
}

output "cloud_router_self_link" {
  description = "Cloud Router resource path for CloudNATGateway spec.cloudRouter.name."
  value       = var.enable_network ? "projects/${var.project_id}/regions/${var.region}/routers/${google_compute_router.lab[0].name}" : null
}

output "reserved_nat_ips" {
  description = "Reserved static external IP addresses for Public Granular NAT verification."
  value = var.enable_network ? {
    nat_ip_default = google_compute_address.nat_ip_default[0].address
    nat_ip_1       = google_compute_address.nat_ip_1[0].address
    nat_ip_2       = google_compute_address.nat_ip_2[0].address
  } : null
}

output "next_steps_gcloud" {
  description = "Exact gcloud commands to enable Granular NAT (Preview) when enable_granular_nat = true."
  value = var.enable_network && var.enable_cluster && var.enable_granular_nat ? [
    "gcloud container clusters update ${local.cluster_name} --zone=${var.zone} --network-suite=STANDARD",
    "gcloud container clusters update ${local.cluster_name} --zone=${var.zone} --enable-granular-nat",
    "gcloud container clusters get-credentials ${local.cluster_name} --zone=${var.zone}"
  ] : ["Safe-by-default mode active: set enable_network, enable_cluster, and enable_granular_nat to true to opt in."]
}
