variable "project_id" {
  description = "Google Cloud project ID. Replace the placeholder before opting in to deploy."
  type        = string
  default     = "your-gcp-project-id"
}

variable "region" {
  description = "Google Cloud region supported by Regional Cloud Service Mesh and GKE ambient networking."
  type        = string
  default     = "us-central1"
}

variable "cluster_name" {
  description = "Name for the optional GKE cluster."
  type        = string
  default     = "nsm-ambient-lab"
}

variable "network_name" {
  description = "Name for the optional dedicated VPC network."
  type        = string
  default     = "nsm-ambient-vpc"
}

variable "subnet_name" {
  description = "Name for the optional dedicated subnet."
  type        = string
  default     = "nsm-ambient-subnet"
}

variable "subnet_cidr" {
  description = "Primary IPv4 CIDR range for the optional subnet (RFC 1918 lab range)."
  type        = string
  default     = "10.42.0.0/20"
}

variable "enable_apis" {
  description = "Opt-in flag to enable required Google Cloud APIs. Defaults to false (zero changes)."
  type        = bool
  default     = false
}

variable "enable_network" {
  description = "Opt-in flag to create the dedicated VPC network and subnet. Defaults to false (zero billable resources)."
  type        = bool
  default     = false
}

variable "enable_flow_logs" {
  description = "Opt-in flag to enable VPC Flow Logs on the lab subnet when enable_network is true. Can incur Cloud Logging ingestion/storage charges. Defaults to false."
  type        = bool
  default     = false
}

variable "enable_gke_cluster" {
  description = "Opt-in flag to create a billable GKE cluster (e2-standard-4, Dataplane V2, Fleet, Gateway API, Workload Identity). Defaults to false."
  type        = bool
  default     = false
}

variable "enable_connectivity_test" {
  description = "Opt-in flag to create an example Network Intelligence Center Connectivity Test. Defaults to false."
  type        = bool
  default     = false
}

variable "connectivity_test_source_ip" {
  description = "Placeholder source IPv4 address for the optional Connectivity Test (RFC 5737 documentation range)."
  type        = string
  default     = "192.0.2.10"
}

variable "connectivity_test_dest_ip" {
  description = "Placeholder destination IPv4 address for the optional Connectivity Test (RFC 5737 documentation range)."
  type        = string
  default     = "198.51.100.20"
}
