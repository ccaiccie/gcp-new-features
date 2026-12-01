variable "project_id" {
  description = "Dedicated non-production Google Cloud sandbox project ID."
  type        = string
  default     = "your-sandbox-project-id"
}

variable "region" {
  description = "Google Cloud region for the VPC subnets and GKE cluster."
  type        = string
  default     = "us-central1"
}

variable "network_name" {
  description = "Name of the custom VPC network for the lab."
  type        = string
  default     = "gke-gateway-lab-vpc"
}

variable "node_subnet_cidr" {
  description = "Primary IPv4 CIDR for GKE nodes."
  type        = string
  default     = "10.20.0.0/20"
}

variable "pods_secondary_cidr" {
  description = "Secondary IPv4 CIDR for VPC-native GKE Pods."
  type        = string
  default     = "10.24.0.0/14"
}

variable "services_secondary_cidr" {
  description = "Secondary IPv4 CIDR for VPC-native GKE Services."
  type        = string
  default     = "10.28.0.0/20"
}

variable "proxy_only_subnet_cidr" {
  description = "IPv4 CIDR for the REGIONAL_MANAGED_PROXY subnet (minimum /26, recommended /23 per official docs)."
  type        = string
  default     = "10.30.0.0/23"
}

variable "cluster_name" {
  description = "Name of the sandbox GKE cluster."
  type        = string
  default     = "gke-gateway-lab-cluster"
}

variable "enable_network" {
  description = "Safe-by-default flag. Set to true only in a sandbox project to create the VPC and node subnet."
  type        = bool
  default     = false
}

variable "enable_proxy_only_subnet" {
  description = "Safe-by-default flag. Set to true to create the REGIONAL_MANAGED_PROXY subnet required for regional Gateways."
  type        = bool
  default     = false
}

variable "enable_gke_cluster" {
  description = "Safe-by-default flag. Set to true only in a sandbox project to create a VPC-native GKE Autopilot cluster with Gateway API enabled."
  type        = bool
  default     = false
}
