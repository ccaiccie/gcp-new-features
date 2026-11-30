variable "project_id" {
  description = "Google Cloud project ID (only used if you opt in to creating resources)."
  type        = string
  default     = "example-project-id"
}

variable "region" {
  description = "Google Cloud region for the Cloud Router and existing Interconnect VLAN attachment."
  type        = string
  default     = "us-central1"
}

variable "network_name" {
  description = "Existing VPC network name or self_link for the Cloud Router."
  type        = string
  default     = "default"
}

# ==============================================================================
# SAFE-BY-DEFAULT OPT-IN FLAGS (all default to false = zero resources created)
# ==============================================================================

variable "create_cloud_router" {
  description = "Set to true to create a Cloud Router. Defaults to false so terraform apply creates zero resources."
  type        = bool
  default     = false
}

variable "create_bgp_peer" {
  description = "Set to true to attach a Cloud Router interface and BGP peer to an EXISTING Dataplane v2 Interconnect VLAN attachment. Defaults to false."
  type        = bool
  default     = false
}

variable "enable_bfd" {
  description = "Set to true to set BFD session_initialization_mode to ACTIVE on the BGP peer (requires create_bgp_peer = true and a Dataplane v2 VLAN attachment). Defaults to false."
  type        = bool
  default     = false
}

# ==============================================================================
# CLOUD ROUTER & BGP PEER PARAMETERS
# ==============================================================================

variable "router_name" {
  description = "Name of the Cloud Router."
  type        = string
  default     = "cr-bfd-lab"
}

variable "cloud_router_asn" {
  description = "BGP ASN for Google Cloud Router (16550 for Partner Interconnect, or private 64512-65534 for Dedicated Interconnect)."
  type        = number
  default     = 64512
}

variable "interconnect_attachment_name" {
  description = "Name or self_link of an EXISTING Dedicated or Partner Interconnect VLAN attachment running Dataplane version 2."
  type        = string
  default     = ""
}

variable "router_interface_name" {
  description = "Name of the Cloud Router interface bound to the VLAN attachment."
  type        = string
  default     = "if-interconnect-bfd"
}

variable "router_interface_ip_range" {
  description = "Link-local CIDR (e.g., 169.254.10.1/29) assigned to the Cloud Router interface."
  type        = string
  default     = "169.254.10.1/29"
}

variable "bgp_peer_name" {
  description = "Name of the BGP peer on the Cloud Router."
  type        = string
  default     = "peer-onprem-bfd"
}

variable "peer_ip_address" {
  description = "Link-local IP address of the on-premises BGP peer router."
  type        = string
  default     = "169.254.10.2"
}

variable "peer_asn" {
  description = "BGP ASN of the on-premises peer router."
  type        = number
  default     = 65001
}

variable "advertised_route_priority" {
  description = "Base priority (MED) for routes advertised to the peer."
  type        = number
  default     = 100
}

# ==============================================================================
# OFFICIAL BFD TIMER PARAMETERS (Cloud Router minima & defaults)
# ==============================================================================

variable "bfd_min_transmit_interval" {
  description = "Minimum transmit interval in milliseconds. Official Cloud Router default and minimum is 1000 ms."
  type        = number
  default     = 1000

  validation {
    condition     = var.bfd_min_transmit_interval >= 1000 && var.bfd_min_transmit_interval <= 30000
    error_message = "Cloud Router does not support a BFD transmit interval shorter than 1000 ms (valid range: 1000-30000 ms)."
  }
}

variable "bfd_min_receive_interval" {
  description = "Minimum receive interval in milliseconds. Official Cloud Router default and minimum is 1000 ms."
  type        = number
  default     = 1000

  validation {
    condition     = var.bfd_min_receive_interval >= 1000 && var.bfd_min_receive_interval <= 30000
    error_message = "Cloud Router does not support a BFD receive interval shorter than 1000 ms (valid range: 1000-30000 ms)."
  }
}

variable "bfd_multiplier" {
  description = "Number of consecutive missed BFD control packets before declaring failure. Official default is 5 (1000 ms x 5 = 5 seconds)."
  type        = number
  default     = 5

  validation {
    condition     = var.bfd_multiplier >= 5 && var.bfd_multiplier <= 16
    error_message = "Official Cloud Router guidance requires a BFD multiplier of at least 5 (range 5-16) so detection time is at least 5 seconds."
  }
}
