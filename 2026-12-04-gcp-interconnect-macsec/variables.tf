variable "project_id" {
  description = "Target Google Cloud project ID. Replace with your own lab project only if you opt in."
  type        = string
  default     = "example-macsec-lab-project"
}

variable "enable_project_services" {
  description = "Opt-in flag to enable compute.googleapis.com. Defaults to false so apply creates zero resources."
  type        = bool
  default     = false
}

variable "enable_interconnect" {
  description = "Opt-in flag to order a real Dedicated Interconnect port. Defaults to false to prevent billable orders."
  type        = bool
  default     = false
}

variable "enable_macsec_keys" {
  description = "Opt-in flag to attach the macsec pre_shared_keys block on the Interconnect. Defaults to false."
  type        = bool
  default     = false
}

variable "enable_macsec" {
  description = "Opt-in flag to set macsec_enabled = true. Requires enable_macsec_keys = true and an on-prem router configured first."
  type        = bool
  default     = false
}

variable "fail_open" {
  description = "When false (default), enforces must-secure (fail-closed). Set true (should-secure) only for testing or troubleshooting, never production."
  type        = bool
  default     = false
}

variable "interconnect_name" {
  description = "RFC1035 name for the Cloud Interconnect resource."
  type        = string
  default     = "sample-macsec-interconnect"
}

variable "location" {
  description = "Full or partial URL of a MACsec-capable InterconnectLocation."
  type        = string
  default     = "https://www.googleapis.com/compute/v1/projects/example-macsec-lab-project/global/interconnectLocations/iad-zone1-1"
}

variable "link_type" {
  description = "Physical port speed: LINK_TYPE_ETHERNET_100G_LR (default MACsec-capable), LINK_TYPE_ETHERNET_400G_LR4, or LINK_TYPE_ETHERNET_10G_LR (requires account team enablement)."
  type        = string
  default     = "LINK_TYPE_ETHERNET_100G_LR"

  validation {
    condition = contains([
      "LINK_TYPE_ETHERNET_10G_LR",
      "LINK_TYPE_ETHERNET_100G_LR",
      "LINK_TYPE_ETHERNET_400G_LR4"
    ], var.link_type)
    error_message = "link_type must be LINK_TYPE_ETHERNET_10G_LR, LINK_TYPE_ETHERNET_100G_LR, or LINK_TYPE_ETHERNET_400G_LR4."
  }
}

variable "requested_link_count" {
  description = "Number of physical links in the bundle."
  type        = number
  default     = 1
}

variable "customer_name" {
  description = "Organization name printed on the Letter of Authorization (LOA)."
  type        = string
  default     = "Example Network Lab"
}

variable "noc_contact_email" {
  description = "NOC contact email for Interconnect maintenance notifications."
  type        = string
  default     = "noc@example.invalid"
}

variable "pre_shared_keys" {
  description = "Key names and RFC3339 start times (max 5 keys; consecutive start_time values must increase and be at least 6 hours apart). Never put CAK or CKN values in Terraform."
  type = list(object({
    name       = string
    start_time = optional(string)
  }))
  default = [
    {
      name       = "sample-key-name"
      start_time = "2026-12-04T00:00:00Z"
    }
  ]

  validation {
    condition     = length(var.pre_shared_keys) >= 1 && length(var.pre_shared_keys) <= 5
    error_message = "Cloud Interconnect MACsec supports between 1 and 5 pre-shared keys per connection."
  }
}
