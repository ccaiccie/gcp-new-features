variable "project_id" {
  description = "Google Cloud project ID. Replace the placeholder before enabling any resources."
  type        = string
  default     = "example-project-id"
}

variable "region" {
  description = "Google Cloud region for the subnet, Cloud Router, and HA VPN gateway."
  type        = string
  default     = "us-central1"
}

# ------------------------------------------------------------------------------
# Safe-by-default feature flags (ALL default to false)
# A bare `terraform plan` or `terraform apply` creates zero resources.
# ------------------------------------------------------------------------------

variable "enable_network" {
  description = "Set to true to create the VPC network and subnet."
  type        = bool
  default     = false
}

variable "enable_dns" {
  description = "Set to true (along with enable_network = true) to create the Cloud DNS private zone, sample records, inbound server policy, and forwarding zone."
  type        = bool
  default     = false
}

variable "enable_router" {
  description = "Set to true (along with enable_network = true) to create the Cloud Router, HA VPN gateway, tunnel, and BGP session configuration."
  type        = bool
  default     = false
}

# ------------------------------------------------------------------------------
# Network settings
# ------------------------------------------------------------------------------

variable "network_name" {
  description = "Name of the VPC network."
  type        = string
  default     = "hybrid-lab-vpc"
}

variable "subnet_cidr" {
  description = "Primary IPv4 CIDR range for the lab subnet (RFC 1918)."
  type        = string
  default     = "10.10.0.0/24"
}

variable "dynamic_routing_mode" {
  description = "VPC dynamic routing mode: REGIONAL or GLOBAL."
  type        = string
  default     = "REGIONAL"

  validation {
    condition     = contains(["REGIONAL", "GLOBAL"], var.dynamic_routing_mode)
    error_message = "dynamic_routing_mode must be either REGIONAL or GLOBAL."
  }
}

# ------------------------------------------------------------------------------
# Cloud DNS settings
# ------------------------------------------------------------------------------

variable "private_zone_dns_name" {
  description = "DNS suffix for the Cloud DNS private managed zone (must end with a trailing dot)."
  type        = string
  default     = "lab.example.internal."
}

variable "forwarding_zone_dns_name" {
  description = "DNS suffix for the Cloud DNS forwarding zone (must end with a trailing dot)."
  type        = string
  default     = "onprem.example.com."
}

variable "onprem_dns_targets" {
  description = "List of target DNS server IPv4 addresses for the forwarding zone. Defaults use RFC 5737 TEST-NET-2 documentation placeholders; replace with reachable on-premises RFC 1918 DNS server IPs before applying because Cloud DNS prohibits RFC 5737 targets at runtime."
  type        = list(string)
  default     = ["198.51.100.53", "198.51.100.54"]
}

# ------------------------------------------------------------------------------
# Cloud Router & BGP session settings
# ------------------------------------------------------------------------------

variable "cloud_router_asn" {
  description = "Google-side private ASN for Cloud Router (64512-65534 or 4200000000-4294967294; Partner Interconnect requires 16550)."
  type        = number
  default     = 64512
}

variable "peer_asn" {
  description = "On-premises BGP peer ASN (public or private ASN not matching cloud_router_asn)."
  type        = number
  default     = 65001
}

variable "peer_gateway_ip" {
  description = "External IPv4 address of the on-premises VPN gateway. Default uses an RFC 5737 TEST-NET-3 documentation address."
  type        = string
  default     = "203.0.113.1"
}

variable "bgp_interface_cidr" {
  description = "Link-local /30 IPv4 CIDR for the Cloud Router BGP interface (169.254.0.0/16)."
  type        = string
  default     = "169.254.1.1/30"
}

variable "bgp_peer_ip" {
  description = "Link-local IPv4 address of the on-premises BGP peer inside the /30 tunnel range."
  type        = string
  default     = "169.254.1.2"
}

variable "bgp_advertised_route_priority" {
  description = "Base advertised priority (populates BGP MED, 0-65535, default 100; lower is preferred)."
  type        = number
  default     = 100
}

variable "vpn_shared_secret" {
  description = "IKEv2 pre-shared key for the HA VPN tunnel. Supply via TF_VAR_vpn_shared_secret or a local untracked tfvars file when enabling the router lab."
  type        = string
  sensitive   = true
  default     = "replace-before-apply-placeholder"
}
