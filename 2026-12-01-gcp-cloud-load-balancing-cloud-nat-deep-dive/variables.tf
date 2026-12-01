variable "project_id" {
  description = "Google Cloud project ID. Only needed if you opt in to creating resources."
  type        = string
  default     = "example-project-id"
}

variable "region" {
  description = "Google Cloud region for the Internal Passthrough NLB and Cloud NAT resources."
  type        = string
  default     = "us-central1"
}

variable "name_prefix" {
  description = "Prefix applied to lab resource names."
  type        = string
  default     = "nt-lb-nat"
}

variable "subnet_cidr" {
  description = "Primary IPv4 CIDR range for the lab subnet."
  type        = string
  default     = "10.40.10.0/24"
}

variable "enable_load_balancer" {
  description = "Safe-by-default guard: keep false so a default apply creates zero billable load balancer forwarding rules."
  type        = bool
  default     = false
}

variable "enable_cloud_nat" {
  description = "Safe-by-default guard: keep false so a default apply creates zero billable Cloud NAT gateways, routers, or external IP addresses."
  type        = bool
  default     = false
}

variable "nat_manual_ip_count" {
  description = "Number of manual regional external static IPv4 addresses allocated to Cloud NAT when enable_cloud_nat is true."
  type        = number
  default     = 1

  validation {
    condition     = var.nat_manual_ip_count >= 1 && var.nat_manual_ip_count <= 300
    error_message = "Manual NAT IP count must be between 1 and 300 (official per-gateway manual IP limit)."
  }
}

variable "enable_dynamic_port_allocation" {
  description = "Enable dynamic port allocation on the Cloud NAT gateway (recommended when egress demand varies across VMs)."
  type        = bool
  default     = true
}

variable "nat_min_ports_per_vm" {
  description = "Minimum source ports allocated per VM instance (default 64 static; 32 minimum power of 2 for dynamic)."
  type        = number
  default     = 64
}

variable "nat_max_ports_per_vm" {
  description = "Maximum source ports per VM when dynamic port allocation is enabled (power of 2, up to 65536)."
  type        = number
  default     = 1024
}

variable "nat_log_filter" {
  description = "Cloud NAT log filter sent to Cloud Logging: ERRORS_ONLY, TRANSLATIONS_ONLY, or ALL."
  type        = string
  default     = "ALL"

  validation {
    condition     = contains(["ERRORS_ONLY", "TRANSLATIONS_ONLY", "ALL"], var.nat_log_filter)
    error_message = "nat_log_filter must be ERRORS_ONLY, TRANSLATIONS_ONLY, or ALL."
  }
}
