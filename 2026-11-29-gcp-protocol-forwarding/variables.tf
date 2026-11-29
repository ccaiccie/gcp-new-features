variable "project_id" {
  description = "Google Cloud project ID. Only required if you opt in by setting enable_network = true."
  type        = string
  default     = "example-gcp-project-id"
}

variable "region" {
  description = "Google Cloud region for the subnet, static addresses, and regional forwarding rules."
  type        = string
  default     = "us-central1"
}

variable "zone" {
  description = "Google Cloud zone within var.region for the VM and zonal target instance."
  type        = string
  default     = "us-central1-a"
}

variable "name_prefix" {
  description = "Prefix applied to all lab resource names."
  type        = string
  default     = "pf-lab"
}

variable "enable_network" {
  description = "Safe-by-default switch. Keep false so a default apply creates zero VPC, subnet, or firewall resources."
  type        = bool
  default     = false
}

variable "enable_protocol_forwarding" {
  description = "Safe-by-default switch. Keep false so a default apply creates zero billable VM, target instance, address, or forwarding rule resources."
  type        = bool
  default     = false
}

variable "forwarding_mode" {
  description = "Protocol forwarding mode when enabled: EXTERNAL, INTERNAL, or BOTH."
  type        = string
  default     = "EXTERNAL"

  validation {
    condition     = contains(["EXTERNAL", "INTERNAL", "BOTH"], var.forwarding_mode)
    error_message = "forwarding_mode must be EXTERNAL, INTERNAL, or BOTH."
  }
}

variable "subnet_cidr" {
  description = "Primary IPv4 CIDR range for the custom-mode lab subnet."
  type        = string
  default     = "10.240.10.0/24"
}

variable "machine_type" {
  description = "Compute Engine machine type for the single target VM when enabled."
  type        = string
  default     = "e2-micro"
}

variable "allowed_source_cidrs" {
  description = "Source IPv4 CIDRs allowed to reach TCP port 80 on the target VM. Restrict to your own public IP/32 in real tests."
  type        = list(string)
  default     = ["198.51.100.0/24"]
}
