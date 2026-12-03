variable "project_id" {
  description = "Google Cloud project ID (placeholder; no resources are created while enable_* flags are false)."
  type        = string
  default     = "example-nat-rules-lab"
}

variable "region" {
  description = "Google Cloud region for the Cloud Router and Cloud NAT gateway."
  type        = string
  default     = "us-central1"
}

variable "name_prefix" {
  description = "Name prefix for lab resources."
  type        = string
  default     = "nat-rules-lab"
}

variable "subnet_cidr" {
  description = "Primary IPv4 CIDR range for the custom lab subnet."
  type        = string
  default     = "10.10.1.0/24"
}

variable "min_ports_per_vm" {
  description = "Minimum ports per VM allocated independently per NAT rule (including the default rule)."
  type        = number
  default     = 1024
}

# ---------------------------------------------------------------------------
# Cost & Safety Flags (ALL default to false -> zero billable resources)
# ---------------------------------------------------------------------------

variable "enable_vpc" {
  description = "Opt-in flag to create the custom VPC network, subnet, and Cloud Router. Defaults to false."
  type        = bool
  default     = false
}

variable "enable_nat_gateway" {
  description = "Opt-in flag to reserve manual external IPv4 addresses and create the Public Cloud NAT gateway. Requires enable_vpc = true. Defaults to false."
  type        = bool
  default     = false
}

variable "enable_destination_rules" {
  description = "Opt-in flag to attach destination-based Public NAT rules (priorities 100 and 200) to the gateway. Defaults to false."
  type        = bool
  default     = false
}

variable "enable_source_rules" {
  description = "Opt-in flag to attach a source-based Public NAT rule (priority 300) to the gateway. Defaults to false."
  type        = bool
  default     = false
}
