variable "project_id" {
  description = "Google Cloud project ID. Replace with your own project ID before opting in."
  type        = string
  default     = "example-gcp-project-id"
}

variable "region" {
  description = "Google Cloud region for the example subnets and internal address."
  type        = string
  default     = "us-central1"
}

variable "network_name" {
  description = "Name of the custom-mode VPC network."
  type        = string
  default     = "pbr-demo-vpc"
}

variable "enable_vpc" {
  description = "Set to true to create the custom-mode VPC network and example subnets."
  type        = bool
  default     = false
}

variable "enable_ilb_placeholder_ip" {
  description = "Set to true (with enable_vpc = true) to reserve a static internal IP for an internal passthrough Network Load Balancer forwarding rule."
  type        = bool
  default     = false
}

variable "enable_pbr_ilb_redirect" {
  description = "Set to true (with enable_vpc = true) to create the policy-based route that redirects matching traffic to the next-hop internal passthrough Network Load Balancer IP."
  type        = bool
  default     = false
}

variable "enable_pbr_skip_bypass" {
  description = "Set to true (with enable_vpc = true) to create a higher-priority policy-based route that skips other policy-based routes (DEFAULT_ROUTING) for Private Google Access VIPs."
  type        = bool
  default     = false
}

variable "workload_subnet_cidr" {
  description = "Primary IPv4 CIDR range for the workload subnet."
  type        = string
  default     = "10.20.1.0/24"
}

variable "appliance_subnet_cidr" {
  description = "Primary IPv4 CIDR range for the appliance / internal passthrough NLB subnet."
  type        = string
  default     = "10.20.2.0/24"
}

variable "ilb_next_hop_ip" {
  description = "Dedicated internal IPv4 address (no prefix length) for the internal passthrough Network Load Balancer forwarding rule."
  type        = string
  default     = "10.20.2.10"
}

variable "source_range" {
  description = "Source IPv4 CIDR range matched by the redirect policy-based route."
  type        = string
  default     = "10.20.1.0/24"
}

variable "destination_range" {
  description = "Destination IPv4 CIDR range matched by the redirect policy-based route (RFC 5737 documentation range by default)."
  type        = string
  default     = "198.51.100.0/24"
}

variable "bypass_destination_range" {
  description = "Destination IPv4 CIDR range for the higher-priority DEFAULT_ROUTING bypass route (private.googleapis.com VIP range per official docs)."
  type        = string
  default     = "199.36.153.8/30"
}

variable "ip_protocol" {
  description = "IP protocol filter for the redirect policy-based route: ALL, TCP, or UDP."
  type        = string
  default     = "TCP"

  validation {
    condition     = contains(["ALL", "TCP", "UDP"], var.ip_protocol)
    error_message = "ip_protocol must be one of ALL, TCP, or UDP per official GCP policy-based routes documentation."
  }
}

variable "target_tags" {
  description = "Network tags selecting which VM instances the policy-based routes apply to."
  type        = list(string)
  default     = ["app-tier"]
}

variable "redirect_priority" {
  description = "Unique priority for the redirect policy-based route (lower number = higher priority)."
  type        = number
  default     = 1000
}

variable "bypass_priority" {
  description = "Unique higher priority for the skip-other-policy-based-routes bypass route."
  type        = number
  default     = 500
}
