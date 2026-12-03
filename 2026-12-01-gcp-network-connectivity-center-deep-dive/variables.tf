variable "project_id" {
  description = "Google Cloud project ID for the Network Connectivity Center lab."
  type        = string
}

variable "region" {
  description = "Default Google Cloud region for optional subnet examples."
  type        = string
  default     = "us-central1"
}

variable "enable_hub" {
  description = "Safe-by-default switch. Leave false so a default apply creates zero NCC hubs."
  type        = bool
  default     = false
}

variable "enable_vpc_spoke" {
  description = "Safe-by-default switch. Leave false so a default apply creates zero VPC spokes (avoids active spoke hourly charges)."
  type        = bool
  default     = false
}

variable "hub_name" {
  description = "Immutable name for the Network Connectivity Center hub."
  type        = string
  default     = "ncc-lab-hub"
}

variable "preset_topology" {
  description = "Immutable hub preset topology (MESH, STAR, or HYBRID_INSPECTION). Defaults to MESH."
  type        = string
  default     = "MESH"

  validation {
    condition     = contains(["MESH", "STAR", "HYBRID_INSPECTION"], var.preset_topology)
    error_message = "preset_topology must be one of MESH, STAR, or HYBRID_INSPECTION."
  }
}

variable "vpc_name" {
  description = "Custom-mode VPC network name for the VPC spoke skeleton (auto-mode VPCs are unsupported as VPC spokes)."
  type        = string
  default     = "ncc-lab-workload-vpc"
}

variable "vpc_spoke_name" {
  description = "Immutable name for the VPC spoke."
  type        = string
  default     = "ncc-lab-vpc-spoke"
}

variable "include_export_ranges" {
  description = "Optional IPv4/IPv6 CIDR ranges or keywords (up to 16 total filters per VPC spoke) to export to the hub."
  type        = list(string)
  default     = []
}

variable "exclude_export_ranges" {
  description = "Optional CIDR ranges (up to 16 total filters per VPC spoke) to exclude from hub export."
  type        = list(string)
  default     = []
}

variable "labels" {
  description = "Labels applied to lab resources for cost tracking and cleanup."
  type        = map(string)
  default = {
    environment = "lab"
    lesson      = "gcp-ncc-deep-dive"
    managed_by  = "terraform"
  }
}
