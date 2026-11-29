variable "project_id" {
  description = "Sandbox Google Cloud project ID where VPC, CA pool, and TLS inspection resources live."
  type        = string
}

variable "organization_id" {
  description = "Google Cloud Organization ID (numeric string) required for organization-level firewall endpoints and security profile groups."
  type        = string
  default     = ""
}

variable "billing_project_id" {
  description = "Project ID billed for the Cloud NGFW firewall endpoint. Defaults to var.project_id if empty."
  type        = string
  default     = ""
}

variable "region" {
  description = "Google Cloud region for the regional CA pool, optional trust config, and TLS inspection policy."
  type        = string
  default     = "us-central1"
}

variable "zone" {
  description = "Google Cloud zone (inside var.region) for the zonal Cloud NGFW firewall endpoint and association."
  type        = string
  default     = "us-central1-a"
}

variable "name_prefix" {
  description = "Short prefix for all lab resource names."
  type        = string
  default     = "ngfw-tls-lab"
}

variable "subnet_cidr" {
  description = "RFC 1918 subnet CIDR for the sandbox VPC."
  type        = string
  default     = "10.200.10.0/24"
}

# ---------------------------------------------------------------------------
# Safe-by-default cost-control feature flags (ALL default to false)
# A default terraform apply creates ZERO billable CA pools, TLS policies,
# or Cloud NGFW firewall endpoints.
# ---------------------------------------------------------------------------

variable "enable_ca_pool" {
  description = "BILLABLE: Create a Certificate Authority Service CA pool (DevOps tier) and root CA."
  type        = bool
  default     = false
}

variable "enable_trust_config" {
  description = "OPTIONAL: Create a regional Certificate Manager trust config from trust_anchor_pem."
  type        = bool
  default     = false
}

variable "trust_anchor_pem" {
  description = "PEM-encoded root certificate for the optional trust config (used when enable_trust_config = true)."
  type        = string
  default     = ""
  sensitive   = true
}

variable "enable_tls_inspection" {
  description = "BILLABLE (requires enable_ca_pool = true): Create the regional TLS inspection policy."
  type        = bool
  default     = false
}

variable "enable_firewall_endpoint" {
  description = "BILLABLE ($1.75/hour per zonal endpoint + per-GiB inspection): Create firewall endpoint, association, security profile group, and tls_inspect rule."
  type        = bool
  default     = false
}

variable "min_tls_version" {
  description = "Minimum TLS version for the TLS inspection policy: TLS_1_0, TLS_1_1, or TLS_1_2."
  type        = string
  default     = "TLS_1_2"

  validation {
    condition     = contains(["TLS_1_0", "TLS_1_1", "TLS_1_2"], var.min_tls_version)
    error_message = "min_tls_version must be TLS_1_0, TLS_1_1, or TLS_1_2."
  }
}

variable "tls_feature_profile" {
  description = "Cipher suite profile: PROFILE_COMPATIBLE, PROFILE_MODERN, PROFILE_RESTRICTED, or PROFILE_CUSTOM."
  type        = string
  default     = "PROFILE_MODERN"

  validation {
    condition     = contains(["PROFILE_COMPATIBLE", "PROFILE_MODERN", "PROFILE_RESTRICTED", "PROFILE_CUSTOM"], var.tls_feature_profile)
    error_message = "tls_feature_profile must be PROFILE_COMPATIBLE, PROFILE_MODERN, PROFILE_RESTRICTED, or PROFILE_CUSTOM."
  }
}

variable "exclude_public_ca_set" {
  description = "Set true to trust ONLY private CAs in the trust config (exclude Google public CA set)."
  type        = bool
  default     = false
}
