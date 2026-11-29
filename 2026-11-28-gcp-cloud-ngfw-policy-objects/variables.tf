variable "project_id" {
  description = "Google Cloud project ID where the lab resources will be created."
  type        = string
}

variable "region" {
  description = "Google Cloud region for the subnet, Cloud Router, Cloud NAT, and VM."
  type        = string
  default     = "us-central1"
}

variable "zone" {
  description = "Google Cloud zone for the lab VM."
  type        = string
  default     = "us-central1-a"
}

variable "prefix" {
  description = "Short prefix for lab resource names (lowercase letters, digits, hyphens)."
  type        = string
  default     = "ngfw-obj-lab"
}

variable "subnet_cidr" {
  description = "Primary IPv4 CIDR block for the private lab subnet."
  type        = string
  default     = "10.10.0.0/24"
}

variable "trusted_egress_cidrs" {
  description = "RFC 5737 documentation CIDR items stored in the project-scoped address group."
  type        = list(string)
  default     = ["192.0.2.10/32", "198.51.100.0/24"]
}

variable "enable_ngfw_standard_rules" {
  description = <<-EOT
    COST WARNING: Cloud NGFW Standard rules (FQDN objects and geolocation objects) bill for
    north-south data processing evaluated by those rules ($0.0193 per GiB evaluated as of the
    official Cloud NGFW pricing page), regardless of whether traffic is allowed or denied.
    Defaults to false so only Essentials-tier (free) firewall rules are created until you opt in.
  EOT
  type        = bool
  default     = false
}

variable "allowed_egress_fqdns" {
  description = "Destination FQDNs allowed on TCP 443 when enable_ngfw_standard_rules is true. Must follow standard FQDN format (at least two labels, no wildcards)."
  type        = list(string)
  default     = ["example.com"]
}

variable "denied_egress_region_codes" {
  description = "ISO 3166-1 alpha-2 two-letter country codes denied on egress when enable_ngfw_standard_rules is true."
  type        = list(string)
  default     = ["SG", "PL"]
}
