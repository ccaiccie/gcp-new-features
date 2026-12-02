variable "project_id" {
  description = "Target non-production Google Cloud project ID."
  type        = string
  default     = "example-lab-project-id"
}

variable "region" {
  description = "Google Cloud region for regional Network Service Tiers resources."
  type        = string
  default     = "us-central1"
}

variable "zone" {
  description = "Google Cloud zone within var.region for optional target instance resources."
  type        = string
  default     = "us-central1-a"
}

variable "name_prefix" {
  description = "Prefix applied to lab resource names."
  type        = string
  default     = "nst-lab"
}

variable "project_default_network_tier" {
  description = "Project default network tier when enable_project_default_tier is true (PREMIUM or STANDARD)."
  type        = string
  default     = "PREMIUM"

  validation {
    condition     = contains(["PREMIUM", "STANDARD"], var.project_default_network_tier)
    error_message = "project_default_network_tier must be either PREMIUM or STANDARD."
  }
}

variable "enable_project_default_tier" {
  description = "Opt-in flag to manage the project-level default network tier. Keep false in production."
  type        = bool
  default     = false
}

variable "enable_standard_static_ip" {
  description = "Opt-in flag to reserve a Standard Tier regional static external IPv4 address."
  type        = bool
  default     = false
}

variable "enable_premium_static_ip" {
  description = "Opt-in flag to reserve a Premium Tier regional static external IPv4 address for side-by-side comparison."
  type        = bool
  default     = false
}

variable "enable_standard_instance_template" {
  description = "Opt-in flag to create a Compute Engine instance template configured with Standard Tier on nic0."
  type        = bool
  default     = false
}

variable "enable_standard_forwarding_rule" {
  description = "Opt-in flag to create a minimal regional VPC, VM, target instance, and Standard Tier regional forwarding rule."
  type        = bool
  default     = false
}
