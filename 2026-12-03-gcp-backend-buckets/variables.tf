variable "project_id" {
  description = "Google Cloud project ID where resources are created if you opt in."
  type        = string
  default     = "your-gcp-project-id"
}

variable "primary_region" {
  description = "Default provider region and location for the default Cloud Storage bucket (official example uses europe-north1)."
  type        = string
  default     = "europe-north1"
}

variable "prefix_bucket_region" {
  description = "Location for the second Cloud Storage bucket serving the /love-to-fetch/* path prefix (official example uses us-east1)."
  type        = string
  default     = "us-east1"
}

variable "name_prefix" {
  description = "Short lowercase prefix for load balancer and backend bucket resource names."
  type        = string
  default     = "bb-lab"
}

variable "load_balancing_scheme" {
  description = "Forwarding rule scheme when enable_load_balancer is true: EXTERNAL_MANAGED (Global external Application Load Balancer) or EXTERNAL (Classic Application Load Balancer)."
  type        = string
  default     = "EXTERNAL_MANAGED"

  validation {
    condition     = contains(["EXTERNAL_MANAGED", "EXTERNAL"], var.load_balancing_scheme)
    error_message = "load_balancing_scheme must be EXTERNAL_MANAGED or EXTERNAL."
  }
}

variable "cdn_cache_mode" {
  description = "Cloud CDN cache mode when enable_cloud_cdn is true: CACHE_ALL_STATIC, FORCE_CACHE_ALL, or USE_ORIGIN_HEADERS."
  type        = string
  default     = "CACHE_ALL_STATIC"

  validation {
    condition     = contains(["CACHE_ALL_STATIC", "FORCE_CACHE_ALL", "USE_ORIGIN_HEADERS"], var.cdn_cache_mode)
    error_message = "cdn_cache_mode must be CACHE_ALL_STATIC, FORCE_CACHE_ALL, or USE_ORIGIN_HEADERS."
  }
}

variable "cdn_default_ttl_seconds" {
  description = "Default TTL in seconds when enable_cloud_cdn is true and cdn_cache_mode is not USE_ORIGIN_HEADERS."
  type        = number
  default     = 3600
}

variable "cdn_client_ttl_seconds" {
  description = "Client TTL in seconds when enable_cloud_cdn is true and cdn_cache_mode is not USE_ORIGIN_HEADERS."
  type        = number
  default     = 3600
}

variable "cdn_max_ttl_seconds" {
  description = "Maximum TTL in seconds when enable_cloud_cdn is true and cdn_cache_mode is not USE_ORIGIN_HEADERS."
  type        = number
  default     = 86400
}

# Safe-by-default opt-in flags (all default false -> zero billable resources)

variable "enable_project_services" {
  description = "Opt in to enable required Google Cloud APIs (compute.googleapis.com, storage.googleapis.com)."
  type        = bool
  default     = false
}

variable "enable_bucket" {
  description = "Opt in to create the two Cloud Storage buckets (default bucket and /love-to-fetch/* bucket)."
  type        = bool
  default     = false
}

variable "enable_public_bucket_read" {
  description = "Opt in to grant allUsers roles/storage.objectViewer on the lab buckets. Keep false unless you intentionally test public static delivery with non-sensitive sample files."
  type        = bool
  default     = false
}

variable "enable_backend_bucket" {
  description = "Opt in to create the two google_compute_backend_bucket resources (requires enable_bucket = true)."
  type        = bool
  default     = false
}

variable "enable_cloud_cdn" {
  description = "Opt in to enable Cloud CDN on the backend buckets (requires enable_backend_bucket = true)."
  type        = bool
  default     = false
}

variable "enable_url_map" {
  description = "Opt in to create the URL map routing /love-to-fetch/* to the second backend bucket and all other paths to the default backend bucket (requires enable_backend_bucket = true)."
  type        = bool
  default     = false
}

variable "enable_load_balancer" {
  description = "Opt in to create the global external IP address, target HTTP proxy, and global forwarding rule (requires enable_url_map = true). Creates billable load balancer resources."
  type        = bool
  default     = false
}
