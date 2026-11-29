variable "project_id" {
  description = "Google Cloud project ID for the opt-in lab."
  type        = string
  default     = "your-gcp-project-id"
}

variable "region" {
  description = "Compute Engine region for the VPC subnet, Cloud Router, static IPs, and Cloud NAT gateway."
  type        = string
  default     = "us-central1"
}

variable "zone" {
  description = "Compute Engine zone for the optional low-cost zonal GKE Standard cluster."
  type        = string
  default     = "us-central1-a"
}

variable "name_prefix" {
  description = "Prefix applied to lab resource names."
  type        = string
  default     = "gnat-lab"
}

variable "enable_network" {
  description = "Set to true to create the VPC, subnet, Cloud Router, and static external IP addresses. Default false creates zero billable resources."
  type        = bool
  default     = false
}

variable "enable_private_nat_subnets" {
  description = "Set to true (with enable_network = true) to also create two /29 PRIVATE_NAT purpose subnets for Private Granular NAT testing."
  type        = bool
  default     = false
}

variable "enable_cluster" {
  description = "Set to true (with enable_network = true) to create a minimal VPC-native GKE Standard cluster with Dataplane V2. Default false creates zero billable GKE resources."
  type        = bool
  default     = false
}

variable "enable_granular_nat" {
  description = "Opt-in flag indicating you intend to enable GKE Granular NAT (Preview) via the accompanying gcloud script. Default false."
  type        = bool
  default     = false
}

variable "gke_version" {
  description = "GKE cluster version. Granular NAT (Preview) requires 1.37.1-gke.2611000 or later."
  type        = string
  default     = "1.37.1-gke.2611000"
}

variable "node_machine_type" {
  description = "Compute Engine machine type for the single-node lab node pool."
  type        = string
  default     = "e2-medium"
}
