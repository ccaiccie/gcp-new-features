variable "project_id" {
  description = "Google Cloud project ID. Replace the placeholder before opting in to resource creation."
  type        = string
  default     = "example-project-id"
}

variable "region" {
  description = "Google Cloud region for the subnet, health check, managed instance group, and regional backend service."
  type        = string
  default     = "us-central1"
}

variable "zone" {
  description = "Google Cloud zone for the zonal managed instance group."
  type        = string
  default     = "us-central1-a"
}

variable "name_prefix" {
  description = "Prefix applied to all lab resource names."
  type        = string
  default     = "cd-lab"
}

variable "subnet_cidr" {
  description = "Private IPv4 CIDR block for the lab subnet."
  type        = string
  default     = "10.240.10.0/24"
}

variable "machine_type" {
  description = "Compute Engine machine type for the managed instance group template."
  type        = string
  default     = "e2-micro"
}

variable "mig_target_size" {
  description = "Target instance count for the zonal managed instance group when enabled."
  type        = number
  default     = 2

  validation {
    condition     = var.mig_target_size >= 0 && var.mig_target_size <= 5
    error_message = "Keep mig_target_size between 0 and 5 for this learning lab."
  }
}

variable "enable_network" {
  description = "Set to true to create the custom VPC network, subnet, and health-check firewall rule. Defaults to false for zero cost."
  type        = bool
  default     = false
}

variable "enable_instance_group" {
  description = "Set to true (along with enable_network) to create the instance template and zonal managed instance group. Defaults to false for zero cost."
  type        = bool
  default     = false
}

variable "enable_backend_service" {
  description = "Set to true to create the regional health check and regional backend service. Defaults to false for zero cost."
  type        = bool
  default     = false
}

variable "enable_connection_draining" {
  description = "Set to true to apply connection_draining_timeout_sec on the backend service; when false, timeout is 0 (disabled)."
  type        = bool
  default     = false
}

variable "connection_draining_timeout_sec" {
  description = "Connection draining timeout in seconds (official range: 0 to 3600 inclusive; 0 disables draining)."
  type        = number
  default     = 300

  validation {
    condition     = var.connection_draining_timeout_sec >= 0 && var.connection_draining_timeout_sec <= 3600 && floor(var.connection_draining_timeout_sec) == var.connection_draining_timeout_sec
    error_message = "connection_draining_timeout_sec must be an integer from 0 to 3600 seconds, inclusive."
  }
}

variable "backend_service_protocol" {
  description = "Protocol for the regional backend service (HTTP, HTTPS, HTTP2, TCP, SSL, or UDP)."
  type        = string
  default     = "HTTP"

  validation {
    condition     = contains(["HTTP", "HTTPS", "HTTP2", "TCP", "SSL", "UDP"], var.backend_service_protocol)
    error_message = "backend_service_protocol must be one of HTTP, HTTPS, HTTP2, TCP, SSL, or UDP."
  }
}

variable "load_balancing_scheme" {
  description = "Load balancing scheme for the regional backend service (INTERNAL_MANAGED, EXTERNAL_MANAGED, or INTERNAL)."
  type        = string
  default     = "INTERNAL_MANAGED"

  validation {
    condition     = contains(["INTERNAL_MANAGED", "EXTERNAL_MANAGED", "INTERNAL"], var.load_balancing_scheme)
    error_message = "load_balancing_scheme must be INTERNAL_MANAGED, EXTERNAL_MANAGED, or INTERNAL."
  }
}
