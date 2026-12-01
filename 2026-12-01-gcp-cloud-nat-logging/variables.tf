variable "project_id" {
  description = "Dedicated non-production Google Cloud project ID for the lab."
  type        = string
  default     = "example-lab-project"
}

variable "region" {
  description = "Google Cloud region for the isolated lab subnet, Cloud Router, and Cloud NAT gateway."
  type        = string
  default     = "us-central1"
}

variable "name_prefix" {
  description = "Prefix applied to all lab resource names."
  type        = string
  default     = "natlog-lab"
}

variable "enable_lab_network" {
  description = "Opt-in flag to create an isolated lab VPC, subnet, and Cloud Router. Defaults to false (zero billable resources)."
  type        = bool
  default     = false
}

variable "enable_cloud_nat" {
  description = "Opt-in flag to create the lab Cloud NAT gateway (requires enable_lab_network = true). Defaults to false."
  type        = bool
  default     = false
}

variable "enable_nat_logging" {
  description = "Opt-in flag to enable Cloud NAT logging on the lab gateway. Defaults to false."
  type        = bool
  default     = false
}

variable "nat_log_filter" {
  description = "Cloud NAT log filter when logging is enabled: ERRORS_ONLY (recommended default), TRANSLATIONS_ONLY, or ALL."
  type        = string
  default     = "ERRORS_ONLY"

  validation {
    condition     = contains(["ERRORS_ONLY", "TRANSLATIONS_ONLY", "ALL"], var.nat_log_filter)
    error_message = "nat_log_filter must be one of ERRORS_ONLY, TRANSLATIONS_ONLY, or ALL."
  }
}

variable "enable_dropped_log_metric" {
  description = "Opt-in flag to create a Cloud Logging log-based counter metric for dropped Cloud NAT allocations. Defaults to false."
  type        = bool
  default     = false
}

variable "enable_monitoring_alert" {
  description = "Opt-in flag to create a Cloud Monitoring alert policy for router.googleapis.com/nat/nat_allocation_failed. Defaults to false."
  type        = bool
  default     = false
}
