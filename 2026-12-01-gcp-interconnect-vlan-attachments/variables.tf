variable "project_id" {
  description = "Google Cloud project ID for the lab (never use a production project)."
  type        = string
  default     = "example-lab-project-id"
}

variable "region" {
  description = "Google Cloud region for the Cloud Router and VLAN attachment."
  type        = string
  default     = "us-central1"
}

variable "enable_vpc_and_router" {
  description = "Opt-in flag to create a sample VPC network and Cloud Router. Defaults to false (zero resources created)."
  type        = bool
  default     = false
}

variable "enable_vlan_attachment" {
  description = "Opt-in flag to create a billable Dedicated Interconnect VLAN attachment. Requires enable_vpc_and_router = true and an existing non-production Dedicated Interconnect self_link. Defaults to false."
  type        = bool
  default     = false
}

variable "enable_bgp_session" {
  description = "Opt-in flag to configure the Cloud Router interface and BGP peer for the VLAN attachment. Requires enable_vlan_attachment = true. Defaults to false."
  type        = bool
  default     = false
}

variable "vpc_name" {
  description = "Name of the lab VPC network."
  type        = string
  default     = "interconnect-lab-vpc"
}

variable "vpc_routing_mode" {
  description = "VPC dynamic routing mode: REGIONAL or GLOBAL (GLOBAL is required when reaching subnets in other regions)."
  type        = string
  default     = "GLOBAL"

  validation {
    condition     = contains(["REGIONAL", "GLOBAL"], var.vpc_routing_mode)
    error_message = "vpc_routing_mode must be REGIONAL or GLOBAL."
  }
}

variable "vpc_mtu" {
  description = "MTU for the VPC network and VLAN attachment (1440, 1460, 1500, or 8896)."
  type        = number
  default     = 1460

  validation {
    condition     = contains([1440, 1460, 1500, 8896], var.vpc_mtu)
    error_message = "vpc_mtu must be one of 1440, 1460, 1500, or 8896."
  }
}

variable "router_name" {
  description = "Name of the Cloud Router associated with the VLAN attachment."
  type        = string
  default     = "interconnect-lab-router"
}

variable "cloud_router_asn" {
  description = "Cloud Router BGP ASN (16550 or private ASN 64512-65534 / 4200000000-4294967294)."
  type        = number
  default     = 65001

  validation {
    condition = (
      var.cloud_router_asn == 16550 ||
      (var.cloud_router_asn >= 64512 && var.cloud_router_asn <= 65534) ||
      (var.cloud_router_asn >= 4200000000 && var.cloud_router_asn <= 4294967294)
    )
    error_message = "cloud_router_asn must be 16550 or a valid private ASN."
  }
}

variable "interconnect_self_link" {
  description = "Self-link of an existing, tested, non-production Dedicated Interconnect connection. Never point this at a production interconnect."
  type        = string
  default     = ""
}

variable "attachment_name" {
  description = "Name of the Dedicated Interconnect VLAN attachment."
  type        = string
  default     = "lab-dedicated-vlan-att-1"
}

variable "attachment_bandwidth" {
  description = "Configured capacity tier for the VLAN attachment (default 10 Gbps: BPS_10G)."
  type        = string
  default     = "BPS_10G"

  validation {
    condition = contains([
      "BPS_50M", "BPS_100M", "BPS_200M", "BPS_300M", "BPS_400M", "BPS_500M",
      "BPS_1G", "BPS_2G", "BPS_5G", "BPS_10G", "BPS_20G", "BPS_50G",
      "BPS_100G", "BPS_400G"
    ], var.attachment_bandwidth)
    error_message = "attachment_bandwidth must be a valid Dedicated Interconnect capacity tier."
  }
}

variable "attachment_stack_type" {
  description = "Stack type for the unencrypted VLAN attachment: IPV4_ONLY (default) or IPV4_IPV6."
  type        = string
  default     = "IPV4_ONLY"

  validation {
    condition     = contains(["IPV4_ONLY", "IPV4_IPV6"], var.attachment_stack_type)
    error_message = "attachment_stack_type must be IPV4_ONLY or IPV4_IPV6."
  }
}

variable "vlan_tag8021q" {
  description = "Optional 802.1Q VLAN ID (2-4093). Leave null to let Google Cloud auto-allocate an unused VLAN ID."
  type        = number
  default     = null

  validation {
    condition     = var.vlan_tag8021q == null || (var.vlan_tag8021q >= 2 && var.vlan_tag8021q <= 4093)
    error_message = "vlan_tag8021q must be null or between 2 and 4093."
  }
}

variable "candidate_subnets" {
  description = "Optional list of up to 16 IPv4 link-local prefixes inside 169.254.0.0/16 (/29 or shorter) for BGP peering."
  type        = list(string)
  default     = ["169.254.100.0/29"]
}

variable "peer_asn" {
  description = "BGP ASN of the on-premises peer router."
  type        = number
  default     = 65002
}

variable "advertised_route_priority" {
  description = "Base MED value (0-65535) for routes advertised by Cloud Router over this BGP session."
  type        = number
  default     = 100
}
