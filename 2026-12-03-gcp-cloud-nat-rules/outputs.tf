output "safety_status" {
  description = "Indicates whether any billable resources are enabled."
  value = (
    var.enable_vpc || var.enable_nat_gateway
    ? "OPTED IN: Billable GCP resources are enabled. Run terraform destroy when finished."
    : "SAFE DEFAULT: All enable_* flags are false; zero billable resources will be created."
  )
}

output "nat_gateway_name" {
  description = "Name of the Public Cloud NAT gateway if enabled."
  value       = local.create_nat ? google_compute_router_nat.lab_nat[0].name : null
}

output "configured_rule_priorities" {
  description = "List of custom rule priorities enabled in this configuration (default rule 65001 is always implicit on Public NAT)."
  value = compact([
    var.enable_destination_rules ? "100 (destination.ip == 198.51.100.10)" : "",
    var.enable_destination_rules ? "200 (inIpRange destination.ip 198.51.100.20/30)" : "",
    var.enable_source_rules ? "300 (inIpRange source.ip 10.10.1.0/25)" : "",
  ])
}
