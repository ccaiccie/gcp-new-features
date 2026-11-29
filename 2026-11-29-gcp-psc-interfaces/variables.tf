variable "consumer_project_id" {
  description = "Google Cloud project ID for the consumer VPC and network attachment."
  type        = string
}

variable "producer_project_id" {
  description = "Google Cloud project ID for the producer VPC and VM with a PSC interface."
  type        = string
}

variable "region" {
  description = "Google Cloud region where both subnets and the network attachment are created."
  type        = string
  default     = "us-central1"
}

variable "zone" {
  description = "Compute Engine zone for the producer VM (must be inside var.region)."
  type        = string
  default     = "us-central1-a"
}

variable "enable_network_attachment" {
  description = "Safe-by-default gate. Keep false to create zero billable network attachment or VPC resources."
  type        = bool
  default     = false
}

variable "enable_psc_interface" {
  description = "Safe-by-default gate. Keep false to create zero billable producer VM or PSC interface resources."
  type        = bool
  default     = false
}

variable "use_dynamic_psc_interface" {
  description = "When true, attaches the PSC interface as a Dynamic NIC with var.dynamic_vlan_id (Linux guest OS only)."
  type        = bool
  default     = false
}

variable "dynamic_vlan_id" {
  description = "VLAN ID (2-255) used when use_dynamic_psc_interface is true."
  type        = number
  default     = 10

  validation {
    condition     = var.dynamic_vlan_id >= 2 && var.dynamic_vlan_id <= 255
    error_message = "dynamic_vlan_id must be an integer between 2 and 255."
  }
}

variable "connection_preference" {
  description = "Network attachment connection preference: ACCEPT_MANUAL or ACCEPT_AUTOMATIC."
  type        = string
  default     = "ACCEPT_MANUAL"

  validation {
    condition     = contains(["ACCEPT_MANUAL", "ACCEPT_AUTOMATIC"], var.connection_preference)
    error_message = "connection_preference must be ACCEPT_MANUAL or ACCEPT_AUTOMATIC."
  }
}

variable "producer_subnet_cidr" {
  description = "Non-overlapping IPv4 CIDR for the producer subnet."
  type        = string
  default     = "10.10.0.0/24"
}

variable "consumer_subnet_cidr" {
  description = "Non-overlapping IPv4 CIDR for the consumer subnet used by the network attachment."
  type        = string
  default     = "10.20.0.0/24"
}

variable "machine_type" {
  description = "Compute Engine machine type for the producer VM (must support at least 2 vCPUs for multi-NIC)."
  type        = string
  default     = "e2-medium"
}
