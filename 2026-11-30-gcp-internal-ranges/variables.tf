variable "project_id" {
  description = "Google Cloud project ID where resources are created if you opt in."
  type        = string
  default     = "example-project-id"
}

variable "region" {
  description = "Default Google Cloud region for the provider."
  type        = string
  default     = "us-central1"
}

variable "name_prefix" {
  description = "Prefix applied to opt-in VPC and internal range names."
  type        = string
  default     = "nt-ipam"
}

# ------------------------------------------------------------------------------
# SAFE-BY-DEFAULT FEATURE FLAGS (all default to false)
# Running terraform apply with defaults creates ZERO networks and ZERO ranges.
# ------------------------------------------------------------------------------

variable "enable_vpc_network" {
  description = "Set true to create a custom-mode lab VPC network."
  type        = bool
  default     = false
}

variable "existing_network_self_link" {
  description = "Optional self_link or full name of an existing VPC network if enable_vpc_network is false."
  type        = string
  default     = ""
}

variable "enable_specific_ipv4_range" {
  description = "Set true to create a specific-CIDR IPv4 internal range (FOR_VPC, FOR_SELF)."
  type        = bool
  default     = false
}

variable "enable_auto_ipv4_range" {
  description = "Set true to create an automatically allocated IPv4 internal range with target and exclude CIDRs."
  type        = bool
  default     = false
}

variable "enable_external_ipv6_range" {
  description = "Set true to create a specific-CIDR IPv6 internal range (EXTERNAL_TO_VPC, FOR_SELF, no overlaps)."
  type        = bool
  default     = false
}

variable "enable_overlap_ipv4_range" {
  description = "Set true to create an IPv4 internal range with explicit OVERLAP_ROUTE_RANGE allowed."
  type        = bool
  default     = false
}

variable "enable_peer_ipv4_range" {
  description = "Set true to create an IPv4 internal range reserved FOR_PEER."
  type        = bool
  default     = false
}

# ------------------------------------------------------------------------------
# RANGE PARAMETERS (used only when the corresponding enable_* flag is true)
# ------------------------------------------------------------------------------

variable "specific_ipv4_cidr" {
  description = "Specific IPv4 CIDR block for the FOR_VPC / FOR_SELF range."
  type        = string
  default     = "10.20.0.0/20"
}

variable "specific_ipv4_immutable" {
  description = "Lock CIDR and overlap configuration at creation time. Cannot be changed after creation."
  type        = bool
  default     = true
}

variable "auto_ipv4_prefix_length" {
  description = "Prefix length for automatic IPv4 allocation."
  type        = number
  default     = 24
}

variable "auto_ipv4_target_cidrs" {
  description = "Optional target CIDR blocks for automatic IPv4 allocation. Omit to use official VPC defaults."
  type        = list(string)
  default     = ["10.30.0.0/16"]
}

variable "auto_ipv4_exclude_cidrs" {
  description = "Optional IPv4 CIDR blocks excluded from automatic allocation. Cannot be updated after creation."
  type        = list(string)
  default     = ["10.30.0.0/24", "10.30.1.0/24"]
}

variable "external_ipv6_cidr" {
  description = "Specific IPv6 CIDR block (official IPv6 internal ranges require EXTERNAL_TO_VPC and FOR_SELF)."
  type        = string
  default     = "fd20:10:20::/48"
}

variable "overlap_ipv4_cidr" {
  description = "Specific IPv4 CIDR block for the overlap-enabled example."
  type        = string
  default     = "10.40.0.0/22"
}

variable "overlap_modes" {
  description = "Official overlap enum values (OVERLAP_ROUTE_RANGE, OVERLAP_EXISTING_SUBNET_RANGE)."
  type        = list(string)
  default     = ["OVERLAP_ROUTE_RANGE"]

  validation {
    condition = alltrue([
      for o in var.overlap_modes :
      contains(["OVERLAP_ROUTE_RANGE", "OVERLAP_EXISTING_SUBNET_RANGE"], o)
    ])
    error_message = "overlap_modes may only contain OVERLAP_ROUTE_RANGE or OVERLAP_EXISTING_SUBNET_RANGE."
  }
}

variable "peer_ipv4_cidr" {
  description = "Specific IPv4 CIDR block reserved for a peered VPC network (FOR_PEER)."
  type        = string
  default     = "10.50.0.0/20"
}
