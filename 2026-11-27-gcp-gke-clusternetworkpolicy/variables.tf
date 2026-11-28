variable "project_id" {
  type        = string
  description = "Google Cloud Project ID"
}

variable "region" {
  type        = string
  description = "Target Google Cloud region (for example, us-west4 or us-central1)"
  default     = "us-west4"
}

variable "zone" {
  type        = string
  description = "Target Google Cloud zone for cluster nodes"
  default     = "us-west4-a"
}

variable "network_name" {
  type        = string
  description = "Custom VPC network name"
  default     = "cnp-demo-vpc"
}

variable "subnet_name" {
  type        = string
  description = "Private subnetwork name"
  default     = "cnp-main-subnet"
}

variable "cluster_name" {
  type        = string
  description = "GKE Standard cluster name"
  default     = "cnp-demo-cluster"
}

variable "enable_tpu_pool" {
  type        = bool
  description = "Set to true to provision the optional Cloud TPU v5e node pool (ct5lp-hightpu-4t, 2x2 slice) from the official codelab. Leave false for the low-cost CPU-only policy lab."
  default     = false
}
