output "safety_status" {
  description = "Summary of which opt-in flags are active in this Terraform configuration."
  value = {
    enable_vpc_and_router  = var.enable_vpc_and_router
    enable_vlan_attachment = var.enable_vlan_attachment
    enable_bgp_session     = var.enable_bgp_session
    billable_attachment    = local.create_vlan_attachment
  }
}

output "planned_attachment_summary" {
  description = "Planned Dedicated Interconnect VLAN attachment parameters."
  value = {
    project_id        = var.project_id
    region            = var.region
    vpc_name          = var.vpc_name
    vpc_routing_mode  = var.vpc_routing_mode
    mtu               = var.vpc_mtu
    cloud_router_asn  = var.cloud_router_asn
    attachment_name   = var.attachment_name
    bandwidth         = var.attachment_bandwidth
    stack_type        = var.attachment_stack_type
    vlan_tag8021q     = var.vlan_tag8021q
    candidate_subnets = var.candidate_subnets
  }
}

output "allocated_attachment_values" {
  description = "Allocated VLAN ID and BGP peering addresses when enable_vlan_attachment = true."
  value = local.create_vlan_attachment ? {
    vlan_tag8021q              = google_compute_interconnect_attachment.dedicated_vlan[0].vlan_tag8021q
    cloud_router_ip_address    = google_compute_interconnect_attachment.dedicated_vlan[0].cloud_router_ip_address
    customer_router_ip_address = google_compute_interconnect_attachment.dedicated_vlan[0].customer_router_ip_address
    state                      = google_compute_interconnect_attachment.dedicated_vlan[0].state
  } : null
}
