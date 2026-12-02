variable "project_id" {
  description = "Google Cloud project ID where the lab VPC, tags, firewall policies, and optional test VM are created."
  type        = string
}

variable "org_id" {
  description = "Numeric Google Cloud organization ID. Required only when enable_enterprise_ips is true (organization-scoped firewall endpoints and security profiles)."
  type        = string
  default     = ""
}

variable "billing_project_id" {
  description = "Project billed for a Cloud NGFW Enterprise firewall endpoint. Defaults to var.project_id when empty. Required for organization-scoped endpoints when enable_enterprise_ips is true."
  type        = string
  default     = ""
}

variable "region" {
  description = "Google Cloud region for the subnet, Cloud Router, Cloud NAT, and regional network firewall policy."
  type        = string
  default     = "us-central1"
}

variable "zone" {
  description = "Google Cloud zone (inside var.region) for the IAP-only lab VM and the optional zonal Cloud NGFW firewall endpoint."
  type        = string
  default     = "us-central1-a"
}

variable "name_prefix" {
  description = "Short prefix for lab resource names (lowercase letters, digits, hyphens)."
  type        = string
  default     = "ngfw-tiers-lab"

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{2,28}[a-z0-9]$", var.name_prefix))
    error_message = "name_prefix must be 4-30 characters, start with a letter, and contain only lowercase letters, digits, and hyphens."
  }
}

variable "subnet_cidr" {
  description = "Primary IPv4 CIDR block for the private lab subnet."
  type        = string
  default     = "10.20.0.0/24"
}

variable "trusted_egress_cidrs" {
  description = "IPv4 CIDR items stored in the project-scoped global address group (Cloud NGFW Essentials). Defaults to RFC 5737 documentation ranges for a safe structure demo."
  type        = list(string)
  default     = ["192.0.2.10/32", "198.51.100.0/24"]
}

variable "allowed_egress_fqdns" {
  description = "Destination FQDNs allowed on TCP 443 by the Cloud NGFW Standard allow rule. Use standard FQDN format (at least two labels, no wildcards), per the official FQDN objects docs."
  type        = list(string)
  default     = ["example.com", "www.example.com"]
}

variable "denied_egress_region_codes" {
  description = "ISO 3166-1 alpha-2 country codes denied on egress by the Cloud NGFW Standard geolocation rule."
  type        = list(string)
  default     = ["CU", "IR"]
}

variable "enable_apis" {
  description = "Enable required project APIs (compute, networksecurity, IAP, IAM, logging, cloudresourcemanager). Defaults to false so a default apply is safe. Set true when you are ready to run the live demo."
  type        = bool
  default     = false
}

variable "enable_cloud_nat" {
  description = "Create a Cloud Router and Cloud NAT so the private VM can reach the internet without an external IP. NAT has its own Compute Engine networking charges; destroy the lab when finished. Defaults to false so a default apply creates no NAT gateway."
  type        = bool
  default     = false
}

variable "enable_lab_vm" {
  description = "Create a small e2-micro Debian VM with no external IP (IAP SSH only), tagged with the lab Secure Tag. The VM has Compute Engine charges while it exists. Defaults to false so a default apply creates no VM."
  type        = bool
  default     = false
}

variable "enable_enterprise_ips" {
  description = <<-EOT
    COST WARNING: Create Cloud NGFW Enterprise Layer 7 IPS resources (zonal firewall endpoint, endpoint association, threat-prevention security profile with severity overrides, security profile group, and an apply_security_profile_group rule). Per the official Cloud NGFW pricing page, Enterprise bills an hourly charge per deployed firewall endpoint and a per-gibibyte charge for inspected north-south and east-west traffic. Requires org_id. Defaults to false so a default apply creates no Enterprise firewall endpoint.
  EOT
  type        = bool
  default     = false
}
