output "detector_enabled" {
  description = "Whether the DNS Armor threat detector was created in this workspace."
  value       = var.enable_dns_armor_detector
}

output "detector_id" {
  description = "Resource ID of the DNS Armor threat detector (null when disabled)."
  value       = var.enable_dns_armor_detector ? google_network_security_dns_threat_detector.default[0].id : null
}

output "excluded_networks" {
  description = "VPC networks excluded from DNS Armor inspection."
  value       = var.enable_dns_armor_detector ? google_network_security_dns_threat_detector.default[0].excluded_networks : []
}

output "logs_explorer_filter" {
  description = "Cloud Logging Logs Explorer filter for viewing DNS Armor threat findings."
  value       = "resource.type=\"networksecurity.googleapis.com/DnsThreatDetector\""
}
