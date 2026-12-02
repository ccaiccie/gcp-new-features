variable "project_id" {
  description = "Google Cloud project ID. Replace the placeholder before opting in to create resources."
  type        = string
  default     = "example-gcp-project-id"
}

variable "region" {
  description = "Google Cloud region used for the optional regional SSL policy."
  type        = string
  default     = "us-central1"
}

variable "name_prefix" {
  description = "Prefix applied to SSL policy resource names created when you opt in."
  type        = string
  default     = "ssl-policy-lab"
}

variable "enable_global_restricted_policy" {
  description = "Opt-in flag to create a global SSL policy with the RESTRICTED profile and TLS 1.2 minimum."
  type        = bool
  default     = false
}

variable "enable_global_tls13_policy" {
  description = "Opt-in flag to create a global SSL policy with the RESTRICTED profile and TLS 1.3 minimum."
  type        = bool
  default     = false
}

variable "enable_global_fips_policy" {
  description = "Opt-in flag to create a global SSL policy with the FIPS_202205 profile and TLS 1.2 minimum."
  type        = bool
  default     = false
}

variable "enable_regional_modern_policy" {
  description = "Opt-in flag to create a regional SSL policy with the MODERN profile and TLS 1.2 minimum."
  type        = bool
  default     = false
}

variable "enable_global_custom_policy" {
  description = "Opt-in flag to create a global SSL policy with a CUSTOM profile selecting AES-GCM ECDHE cipher suites."
  type        = bool
  default     = false
}
