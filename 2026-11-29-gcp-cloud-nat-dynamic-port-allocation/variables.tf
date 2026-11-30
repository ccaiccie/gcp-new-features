variable "project_id" {
  description = "Your Google Cloud project ID. Replace with your own project before enabling resources."
  type        = string
  default     = "your-gcp-project-id"
}

variable "region" {
  description = "Google Cloud region for the subnet, Cloud Router, and Cloud NAT gateway."
  type        = string
  default     = "us-central1"
}

variable "name_prefix" {
  description = "Prefix for lab resources."
  type        = string
  default     = "cnat-dpa-lab"
}

variable "subnet_cidr" {
  description = "Primary IPv4 CIDR block for the lab subnet."
  type        = string
  default     = "10.29.0.0/24"
}

variable "enable_vpc" {
  description = "Safe-by-default opt-in: set true to create the lab VPC and subnet."
  type        = bool
  default     = false
}

variable "enable_cloud_router" {
  description = "Safe-by-default opt-in: set true (with enable_vpc = true) to create the Cloud Router."
  type        = bool
  default     = false
}

variable "enable_cloud_nat" {
  description = "Safe-by-default opt-in: set true (with enable_vpc and enable_cloud_router) to create the Public Cloud NAT gateway."
  type        = bool
  default     = false
}

variable "enable_dynamic_port_allocation" {
  description = "Enable Dynamic Port Allocation (DPA) on the Public Cloud NAT gateway. Mutually exclusive with enable_endpoint_independent_mapping."
  type        = bool
  default     = false
}

variable "enable_endpoint_independent_mapping" {
  description = "Enable RFC 5128 Endpoint-Independent Mapping (EIM) on Public Cloud NAT. Requires static port allocation (enable_dynamic_port_allocation = false)."
  type        = bool
  default     = false
}

variable "min_ports_per_vm" {
  description = "Minimum source ports per VM. Must be a power of 2 in the documented range (32 to 32768 for DPA; default 64 for static, 32 for DPA)."
  type        = number
  default     = 64

  validation {
    condition     = contains([32, 64, 128, 256, 512, 1024, 2048, 4096, 8192, 16384, 32768], var.min_ports_per_vm)
    error_message = "min_ports_per_vm must be a power of 2 between 32 and 32768."
  }
}

variable "max_ports_per_vm" {
  description = "Maximum source ports per VM when enable_dynamic_port_allocation = true. Must be a power of 2 between 64 and 65536 and greater than min_ports_per_vm."
  type        = number
  default     = 4096

  validation {
    condition     = contains([64, 128, 256, 512, 1024, 2048, 4096, 8192, 16384, 32768, 65536], var.max_ports_per_vm)
    error_message = "max_ports_per_vm must be a power of 2 between 64 and 65536."
  }
}

variable "tcp_established_idle_timeout_sec" {
  description = "Official Cloud NAT default: 1200 seconds (20 minutes)."
  type        = number
  default     = 1200
}

variable "tcp_transitory_idle_timeout_sec" {
  description = "Official Cloud NAT default: 30 seconds."
  type        = number
  default     = 30
}

variable "tcp_time_wait_timeout_sec" {
  description = "Official Cloud NAT default: 30 seconds for newer gateways (120 seconds on older gateways)."
  type        = number
  default     = 30
}

variable "udp_idle_timeout_sec" {
  description = "Official Cloud NAT default: 30 seconds."
  type        = number
  default     = 30
}

variable "icmp_idle_timeout_sec" {
  description = "Official Cloud NAT default: 30 seconds (Public NAT only)."
  type        = number
  default     = 30
}
