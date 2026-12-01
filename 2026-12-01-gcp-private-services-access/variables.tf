variable "project_id" {
  description = "Non-production Google Cloud project ID for the lab. Never target a production project."
  type        = string
  default     = "your-nonprod-project-id"
}

variable "region" {
  description = "Google Cloud region for the lab subnet."
  type        = string
  default     = "us-central1"
}

variable "network_name" {
  description = "Name of the dedicated custom-mode lab VPC network."
  type        = string
  default     = "psa-lab-vpc"
}

variable "subnet_cidr" {
  description = "Primary IPv4 CIDR block for the lab subnet (must not overlap the allocated PSA range)."
  type        = string
  default     = "10.40.0.0/24"
}

variable "allocated_range_name" {
  description = "Name for the global internal IPv4 allocation (follows Google's naming convention)."
  type        = string
  default     = "google-managed-services-psa-lab-vpc"
}

variable "allocated_range_address" {
  description = "Starting IPv4 address for the allocated range. Avoid 172.17.0.0/16 and auto-mode 10.128.0.0/9."
  type        = string
  default     = "10.240.0.0"
}

variable "allocated_range_prefix_length" {
  description = "Prefix length for the allocated range. Official minimum for Google services is /24; recommended is /16."
  type        = number
  default     = 16

  validation {
    condition     = var.allocated_range_prefix_length >= 16 && var.allocated_range_prefix_length <= 24
    error_message = "Prefix length must be between 16 (recommended) and 24 (minimum for Google services)."
  }
}

variable "dns_peering_suffix" {
  description = "Private DNS suffix (with trailing dot) to share with the service producer. Note: Cloud SQL does not support DNS peering."
  type        = string
  default     = "lab.internal."
}

# ==============================================================================
# Safe-by-default opt-in flags (ALL default to false -> zero resources created)
# ==============================================================================

variable "enable_service_networking_api" {
  description = "Opt in to enable servicenetworking.googleapis.com in the target project."
  type        = bool
  default     = false
}

variable "enable_vpc" {
  description = "Opt in to create a dedicated non-production custom-mode VPC and subnet."
  type        = bool
  default     = false
}

variable "enable_allocated_range" {
  description = "Opt in to allocate the global internal VPC_PEERING IPv4 range (requires enable_vpc = true)."
  type        = bool
  default     = false
}

variable "enable_private_connection" {
  description = "Opt in to create the private services access connection to servicenetworking.googleapis.com (requires enable_vpc and enable_allocated_range)."
  type        = bool
  default     = false
}

variable "enable_export_custom_routes" {
  description = "Opt in to export custom routes across the service-networking peering for hybrid connectivity (requires enable_private_connection)."
  type        = bool
  default     = false
}

variable "enable_peered_dns_domain" {
  description = "Opt in to peer a private DNS suffix with the service producer (requires enable_private_connection; not supported by Cloud SQL)."
  type        = bool
  default     = false
}
