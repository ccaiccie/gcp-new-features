output "enabled_flags" {
  description = "Summary of active opt-in flags for this Terraform run."
  value = {
    enable_project_services   = var.enable_project_services
    enable_bucket             = var.enable_bucket
    enable_public_bucket_read = var.enable_public_bucket_read
    enable_backend_bucket     = var.enable_backend_bucket
    enable_cloud_cdn          = var.enable_cloud_cdn
    enable_url_map            = var.enable_url_map
    enable_load_balancer      = var.enable_load_balancer
  }
}

output "default_bucket_name" {
  description = "Name of the default Cloud Storage bucket (null when enable_bucket is false)."
  value       = try(google_storage_bucket.default_assets[0].name, null)
}

output "fetch_bucket_name" {
  description = "Name of the /love-to-fetch/* Cloud Storage bucket (null when enable_bucket is false)."
  value       = try(google_storage_bucket.fetch_assets[0].name, null)
}

output "default_backend_bucket_name" {
  description = "Name of the default backend bucket (null when enable_backend_bucket is false)."
  value       = try(google_compute_backend_bucket.default_backend[0].name, null)
}

output "fetch_backend_bucket_name" {
  description = "Name of the /love-to-fetch/* backend bucket (null when enable_backend_bucket is false)."
  value       = try(google_compute_backend_bucket.fetch_backend[0].name, null)
}

output "url_map_name" {
  description = "Name of the URL map (null when enable_url_map is false)."
  value       = try(google_compute_url_map.static_frontend[0].name, null)
}

output "load_balancer_ip" {
  description = "Reserved global external IPv4 address (null when enable_load_balancer is false)."
  value       = try(google_compute_global_address.lb_ip[0].address, null)
}
