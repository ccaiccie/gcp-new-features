variable "project_id" {
  description = "Google Cloud project ID for the lab (replace with a non-production sandbox project ID)."
  type        = string
  default     = "your-gcp-sandbox-project-id"
}

variable "enable_public_zone" {
  description = "Set to true to create the lab Cloud DNS managed public zone. Defaults to false so apply creates zero billable resources."
  type        = bool
  default     = false
}

variable "enable_dnssec" {
  description = "Set to true (along with enable_public_zone = true) to turn DNSSEC on for the lab zone. Never point this at a production zone."
  type        = bool
  default     = false
}

variable "enable_custom_key_specs" {
  description = "Set to true to pass explicit KSK and ZSK algorithm and key-length specs instead of Cloud DNS defaults (RSASHA256 2048/1024)."
  type        = bool
  default     = false
}

variable "enable_sample_records" {
  description = "Set to true (with enable_public_zone = true) to create a sample RFC 5737 A record and CAA record."
  type        = bool
  default     = false
}

variable "enable_delegated_subdomain_zone" {
  description = "Set to true to create a separate child public zone for practicing DNSSEC subdomain delegation."
  type        = bool
  default     = false
}

variable "zone_name" {
  description = "Cloud DNS managed zone resource name."
  type        = string
  default     = "dnssec-lab-zone"
}

variable "dns_name" {
  description = "DNS suffix for the lab zone (must end with a trailing dot). Use a non-production test domain."
  type        = string
  default     = "dnssec-lab.example.com."
}

variable "subdomain_zone_name" {
  description = "Cloud DNS managed zone resource name for the optional delegated subdomain."
  type        = string
  default     = "dnssec-lab-sub-zone"
}

variable "subdomain_dns_name" {
  description = "DNS suffix for the optional delegated subdomain zone (must end with a trailing dot)."
  type        = string
  default     = "sub.dnssec-lab.example.com."
}

variable "dnssec_state" {
  description = "DNSSEC state when enable_dnssec is true: on, off, or transfer."
  type        = string
  default     = "on"

  validation {
    condition     = contains(["on", "off", "transfer"], var.dnssec_state)
    error_message = "dnssec_state must be one of: on, off, transfer."
  }
}

variable "non_existence" {
  description = "Denial-of-existence mechanism per official Cloud DNS docs: nsec3 (default) or nsec."
  type        = string
  default     = "nsec3"

  validation {
    condition     = contains(["nsec3", "nsec"], var.non_existence)
    error_message = "non_existence must be either nsec3 or nsec."
  }
}

variable "ksk_algorithm" {
  description = "KSK signing algorithm when enable_custom_key_specs is true."
  type        = string
  default     = "ecdsap256sha256"

  validation {
    condition     = contains(["rsasha256", "rsasha512", "ecdsap256sha256", "ecdsap384sha384"], var.ksk_algorithm)
    error_message = "ksk_algorithm must be one of: rsasha256, rsasha512, ecdsap256sha256, ecdsap384sha384."
  }
}

variable "ksk_key_length" {
  description = "KSK key length in bits when enable_custom_key_specs is true (2048 for RSA, 256 for ECDSAP256, 384 for ECDSAP384)."
  type        = number
  default     = 256
}

variable "zsk_algorithm" {
  description = "ZSK signing algorithm when enable_custom_key_specs is true."
  type        = string
  default     = "ecdsap256sha256"

  validation {
    condition     = contains(["rsasha256", "rsasha512", "ecdsap256sha256", "ecdsap384sha384"], var.zsk_algorithm)
    error_message = "zsk_algorithm must be one of: rsasha256, rsasha512, ecdsap256sha256, ecdsap384sha384."
  }
}

variable "zsk_key_length" {
  description = "ZSK key length in bits when enable_custom_key_specs is true (1024 or 2048 for RSA, 256 for ECDSAP256, 384 for ECDSAP384)."
  type        = number
  default     = 256
}

variable "sample_record_ttl" {
  description = "TTL in seconds for sample records. Official Cloud DNS guidance recommends avoiding TTLs longer than 259200 (3 days)."
  type        = number
  default     = 3600

  validation {
    condition     = var.sample_record_ttl >= 60 && var.sample_record_ttl <= 259200
    error_message = "sample_record_ttl should be between 60 and 259200 seconds (3 days) per Cloud DNS DNSSEC guidance."
  }
}
