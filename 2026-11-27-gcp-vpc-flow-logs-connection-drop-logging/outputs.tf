output "vpc_name" {
  value = google_compute_network.lab_vpc.name
}

output "subnet_name" {
  value = google_compute_subnetwork.lab_subnet.name
}

output "client_vm_internal_ip" {
  value = google_compute_instance.client_vm.network_interface[0].network_ip
}

output "target_vm_internal_ip" {
  value = google_compute_instance.target_vm.network_interface[0].network_ip
}

output "subnet_flow_logs_config_id" {
  value = google_network_management_vpc_flow_logs_config.subnet_config.vpc_flow_logs_config_id
}

output "network_flow_logs_config_id" {
  value = google_network_management_vpc_flow_logs_config.network_config.vpc_flow_logs_config_id
}

output "enable_tcp_connection_logging_cmd" {
  description = "Run this gcloud command after terraform apply to enable TCP connection logging on the subnet config."
  value       = "gcloud network-management vpc-flow-logs-configs update ${google_network_management_vpc_flow_logs_config.subnet_config.vpc_flow_logs_config_id} --location=global --connection-logging=enabled --project=${var.project_id}"
}

output "pause_subnet_flow_logs_cmd" {
  description = "Run this gcloud command to pause subnet flow log collection immediately."
  value       = "gcloud network-management vpc-flow-logs-configs update ${google_network_management_vpc_flow_logs_config.subnet_config.vpc_flow_logs_config_id} --location=global --state=disabled --project=${var.project_id}"
}
