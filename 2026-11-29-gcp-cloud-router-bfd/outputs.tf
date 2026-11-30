output "safety_status" {
  description = "Confirms whether any resources are enabled in the current configuration."
  value = (
    var.create_cloud_router || var.create_bgp_peer || var.enable_bfd
    ? "OPT-IN ENABLED: Review terraform plan carefully before applying."
    : "SAFE DEFAULT: All creation and BFD flags are false. Zero billable resources will be created."
  )
}

output "configured_bfd_mode" {
  description = "Effective BFD session_initialization_mode when a BGP peer is created."
  value       = local.bfd_mode
}

output "effective_detection_time_ms" {
  description = "Local BFD detection time in milliseconds (min_transmit_interval x multiplier)."
  value       = var.bfd_min_transmit_interval * var.bfd_multiplier
}

output "cloud_router_name" {
  description = "Name of the created Cloud Router, or null when create_cloud_router is false."
  value       = var.create_cloud_router ? google_compute_router.bfd_lab[0].name : null
}

output "bgp_peer_name" {
  description = "Name of the created BGP peer, or null when create_bgp_peer is false."
  value       = var.create_cloud_router && var.create_bgp_peer ? google_compute_router_peer.onprem_bfd[0].name : null
}
