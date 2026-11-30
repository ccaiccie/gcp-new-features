variable "project_id" {
  description = "Google Cloud project ID. Only used when one or more opt-in creation flags are set to true."
  type        = string
  default     = "example-project-id"
}

variable "region" {
  description = "Default Google Cloud region for provider configuration."
  type        = string
  default     = "us-central1"
}

variable "enable_vpc_network" {
  description = "Opt-in flag to create a dedicated custom-mode lab VPC network. Defaults to false so terraform apply creates zero resources."
  type        = bool
  default     = false
}

variable "enable_vpc_allow_rule" {
  description = "Opt-in flag to create a VPC allow ingress rule (TCP 443). Requires enable_vpc_network = true."
  type        = bool
  default     = false
}

variable "enable_vpc_deny_rule" {
  description = "Opt-in flag to create a VPC deny ingress rule (TCP 23). Requires enable_vpc_network = true."
  type        = bool
  default     = false
}

variable "enable_vpc_rule_logging" {
  description = "Opt-in flag to attach a log_config block to the created VPC firewall rules. Cloud Logging ingestion and storage can incur charges."
  type        = bool
  default     = false
}

variable "vpc_logging_metadata" {
  description = "Metadata mode for google_compute_firewall log_config: INCLUDE_ALL_METADATA (default) or EXCLUDE_ALL_METADATA (reduces storage)."
  type        = string
  default     = "INCLUDE_ALL_METADATA"

  validation {
    condition     = contains(["INCLUDE_ALL_METADATA", "EXCLUDE_ALL_METADATA"], var.vpc_logging_metadata)
    error_message = "vpc_logging_metadata must be either INCLUDE_ALL_METADATA or EXCLUDE_ALL_METADATA."
  }
}

variable "enable_network_firewall_policy" {
  description = "Opt-in flag to create a global network firewall policy and a sample ingress rule. Defaults to false."
  type        = bool
  default     = false
}

variable "enable_policy_rule_logging" {
  description = "Opt-in flag to enable logging on the global network firewall policy rule. Defaults to false."
  type        = bool
  default     = false
}

variable "enable_log_sink" {
  description = "Opt-in flag to create a Cloud Logging project sink for firewall logs. Defaults to false."
  type        = bool
  default     = false
}

variable "log_sink_destination" {
  description = "Destination URI for the optional Cloud Logging sink (for example, storage.googleapis.com/YOUR_BUCKET). Only used if enable_log_sink = true."
  type        = string
  default     = ""
}

variable "lab_prefix" {
  description = "Name prefix for optional lab resources."
  type        = string
  default     = "fw-log-lab"
}

variable "allow_source_ranges" {
  description = "Source IPv4 CIDR ranges for the sample TCP 443 allow rule."
  type        = list(string)
  default     = ["35.235.240.0/20"]
}

variable "deny_source_ranges" {
  description = "Source IPv4 CIDR ranges for the sample TCP 23 deny rule."
  type        = list(string)
  default     = ["0.0.0.0/0"]
}
