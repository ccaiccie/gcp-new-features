variable "project_id" {
  description = "Google Cloud project ID (placeholder by default; no resources are created while enable_* flags remain false)."
  type        = string
  default     = "your-gcp-project-id"
}

variable "region" {
  description = "Google Cloud region that contains the zone of the chosen RDMA network profile."
  type        = string
  default     = "us-central1"
}

variable "zone" {
  description = "Google Cloud zone where the target RDMA network profile is available (verify with gcloud compute network-profiles list)."
  type        = string
  default     = "us-central1-b"
}

variable "network_profile_type" {
  description = "RDMA network profile suffix: vpc-falcon (IRDMA), vpc-roce (MRDMA VM), or vpc-roce-metal (MRDMA bare metal)."
  type        = string
  default     = "vpc-falcon"

  validation {
    condition     = contains(["vpc-falcon", "vpc-roce", "vpc-roce-metal"], var.network_profile_type)
    error_message = "network_profile_type must be one of: vpc-falcon, vpc-roce, vpc-roce-metal."
  }
}

variable "regular_vpc_name" {
  description = "Name for the optional regular VPC network (no network profile) used for non-RDMA gVNIC/IDPF interfaces."
  type        = string
  default     = "lab-regular-vpc"
}

variable "profiled_vpc_name" {
  description = "Name for the optional RDMA-profiled VPC network."
  type        = string
  default     = "lab-rdma-profiled-vpc"
}

variable "regular_subnet_cidr" {
  description = "Primary IPv4 CIDR for the optional regular VPC subnet."
  type        = string
  default     = "10.240.10.0/24"
}

variable "rdma_subnet_cidr" {
  description = "Primary IPv4 CIDR for the optional Falcon or RoCE VM RDMA subnet (not used for roce-metal, which auto-provides one /48 IPv6-only subnet)."
  type        = string
  default     = "10.240.20.0/24"
}

variable "rdma_mtu" {
  description = "MTU in bytes for the profiled RDMA VPC network. Official docs recommend and default to 8896 bytes."
  type        = number
  default     = 8896

  validation {
    condition     = var.rdma_mtu >= 1300 && var.rdma_mtu <= 8896
    error_message = "rdma_mtu must be between 1300 and 8896 bytes."
  }
}

variable "enable_regular_vpc" {
  description = "Opt-in flag to create the companion regular VPC network and subnet. Defaults to false (safe-by-default)."
  type        = bool
  default     = false
}

variable "enable_profiled_vpc" {
  description = "Opt-in flag to create the RDMA-profiled VPC network (and an IPv4 subnet when using vpc-falcon or vpc-roce). Defaults to false (safe-by-default)."
  type        = bool
  default     = false
}

variable "enable_roce_firewall_policy" {
  description = "Opt-in flag to create a regional RDMA_ROCE_POLICY firewall policy for a vpc-roce VM network. Defaults to false (safe-by-default)."
  type        = bool
  default     = false
}
