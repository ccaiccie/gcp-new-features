variable "project_id" {
  description = "Google Cloud project ID where resources will be created when flags are enabled."
  type        = string
  default     = "example-hybrid-neg-project"
}

variable "region" {
  description = "Google Cloud region closest to the on-premises or other-cloud endpoints."
  type        = string
  default     = "us-central1"
}

variable "zone" {
  description = "Google Cloud zone for the zonal hybrid connectivity NEG (choose a zone that minimizes distance to your external endpoints)."
  type        = string
  default     = "us-central1-a"
}

variable "network_name" {
  description = "Name of the VPC network connected to Cloud VPN or Cloud Interconnect with global dynamic routing enabled."
  type        = string
  default     = "hybrid-demo-vpc"
}

variable "create_vpc" {
  description = "Set to true to create a demo VPC with GLOBAL dynamic routing mode. Defaults to false so a default apply creates zero resources."
  type        = bool
  default     = false
}

variable "enable_hybrid_neg" {
  description = "Set to true to create the zonal hybrid connectivity NEG (NON_GCP_PRIVATE_IP_PORT) and its external endpoints. Defaults to false for safety."
  type        = bool
  default     = false
}

variable "enable_load_balancer" {
  description = "Set to true (along with enable_hybrid_neg) to create the global external Application Load Balancer components (billable forwarding rule and data processing). Defaults to false for safety."
  type        = bool
  default     = false
}

variable "hybrid_neg_name" {
  description = "Name for the hybrid connectivity network endpoint group."
  type        = string
  default     = "onprem-app-hybrid-neg"
}

variable "default_port" {
  description = "Default port for endpoints in the hybrid connectivity NEG."
  type        = number
  default     = 8080
}

variable "hybrid_endpoints" {
  description = "Map of non-Google Cloud IP:port endpoints reachable over Cloud VPN, Cloud Interconnect, or Router appliance VMs. Must not overlap with GCP VPC subnets."
  type = map(object({
    ip_address = string
    port       = number
  }))
  default = {
    onprem-app-1 = {
      ip_address = "10.200.10.10"
      port       = 8080
    }
    onprem-app-2 = {
      ip_address = "10.200.10.11"
      port       = 8080
    }
  }
}

variable "max_rate_per_endpoint" {
  description = "Maximum requests per second per endpoint for RATE balancing mode (required for Application Load Balancers with hybrid NEGs)."
  type        = number
  default     = 100
}
