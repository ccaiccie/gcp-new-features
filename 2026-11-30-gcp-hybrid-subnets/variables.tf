variable "project_id" {
  description = "Google Cloud project ID. Replace the placeholder before opting in to resource creation."
  type        = string
  default     = "your-gcp-project-id"
}

variable "region" {
  description = "Google Cloud region. Per official docs, the hybrid subnet, Cloud Router, and HA VPN or Interconnect attachments must all reside in the same region."
  type        = string
  default     = "us-central1"
}

variable "enable_vpc" {
  description = "Set to true to create a custom-mode VPC network. Defaults to false for zero-cost safety."
  type        = bool
  default     = false
}

variable "enable_hybrid_subnet" {
  description = "Set to true to create the VPC subnet with hybrid subnet routing configured. Defaults to false so no billable Hybrid Subnet is created unless opted in."
  type        = bool
  default     = false
}

variable "enable_firewall_rule" {
  description = "Set to true to create an ingress allow firewall rule for the shared CIDR block (TCP/ICMP) as documented in Prepare for Hybrid Subnets connectivity. Defaults to false."
  type        = bool
  default     = false
}

variable "enable_cloud_router" {
  description = "Set to true to create a regional Cloud Router configured for custom BGP route advertisements. Defaults to false."
  type        = bool
  default     = false
}

variable "vpc_name" {
  description = "Name of the custom-mode VPC network to create (when enable_vpc = true) or reference."
  type        = string
  default     = "hybrid-migration-vpc"
}

variable "subnet_name" {
  description = "Name of the VPC subnet sharing the on-premises CIDR block."
  type        = string
  default     = "hybrid-migration-subnet"
}

variable "shared_cidr_block" {
  description = "Primary IPv4 CIDR block matching the on-premises subnet being migrated (RFC 5737 documentation example by default)."
  type        = string
  default     = "192.0.2.0/24"
}

variable "allow_subnet_cidr_routes_overlap" {
  description = "Controls Hybrid Subnet routing on google_compute_subnetwork. Set true during migration, then false to disable hybrid subnet routing once migration completes."
  type        = bool
  default     = true
}

variable "cloud_router_name" {
  description = "Name of the regional Cloud Router used for BGP sessions to on-premises."
  type        = string
  default     = "hybrid-migration-router"
}

variable "cloud_router_asn" {
  description = "Private BGP ASN for the Cloud Router (64512-65534 or 4200000000-4294967294)."
  type        = number
  default     = 64512
}

variable "migrated_vm_custom_advertisements" {
  description = "List of more-specific CIDR blocks (such as /32 host routes for migrated VMs) advertised via Cloud Router custom advertisement."
  type = list(object({
    range       = string
    description = string
  }))
  default = []
}
