output "safety_status" {
  description = "Summary of opt-in flags. All flags default to false so terraform apply creates zero billable resources."
  value = {
    enable_apis              = var.enable_apis
    enable_network           = var.enable_network
    enable_flow_logs         = var.enable_flow_logs
    enable_gke_cluster       = var.enable_gke_cluster
    enable_connectivity_test = var.enable_connectivity_test
  }
}

output "required_namespace_labels" {
  description = "Documented Kubernetes namespace labels to enroll a namespace in GKE ambient networking and Layer 4 metrics."
  value = {
    dataplane_mode = "networking.gke.io/dataplane-mode=ambient"
    l4_metrics     = "networking.gke.io/ambient-network-metrics=enabled"
  }
}

output "required_viewer_roles" {
  description = "Documented IAM roles to view resources, App Hub details, and GKE details in Network Services Monitoring."
  value = [
    "roles/monitoring.viewer",
    "roles/apphub.viewer",
    "roles/container.viewer",
  ]
}

output "next_cli_commands" {
  description = "Documented gcloud and kubectl commands to finish enabling ambient networking and Layer 4 metrics after opting in."
  value = [
    "gcloud container clusters update ${var.cluster_name} --enable-ambient-networking --enable-fleet --location=${var.region}",
    "gcloud container clusters get-credentials ${var.cluster_name} --location=${var.region}",
    "kubectl get daemonset -n gke-managed-ambient",
    "kubectl label namespace ambient-test networking.gke.io/dataplane-mode=ambient",
    "kubectl label namespace ambient-test networking.gke.io/ambient-network-metrics=enabled",
    "kubectl get namespace ambient-test --show-labels",
  ]
}
