variable "project_id" {
  description = "Google Cloud project ID. Replace with your own lab project ID only when opting in."
  type        = string
  default     = "example-lab-project-id"
}

variable "region" {
  description = "Google Cloud region for the Cloud Router."
  type        = string
  default     = "us-central1"
}

variable "enable_network" {
  description = "Safe-by-default guard. Keep false so terraform apply creates zero VPC networks unless you explicitly opt in."
  type        = bool
  default     = false
}

variable "enable_router" {
  description = "Safe-by-default guard. Keep false so terraform apply creates zero Cloud Routers unless you explicitly opt in (requires enable_network = true)."
  type        = bool
  default     = false
}

variable "network_name" {
  description = "Name of the custom-mode VPC network created when enable_network is true."
  type        = string
  default     = "cr-adv-routes-lab-vpc"
}

variable "routing_mode" {
  description = "VPC dynamic routing mode: REGIONAL or GLOBAL."
  type        = string
  default     = "REGIONAL"

  validation {
    condition     = contains(["REGIONAL", "GLOBAL"], var.routing_mode)
    error_message = "routing_mode must be either REGIONAL or GLOBAL."
  }
}

variable "router_name" {
  description = "Name of the Cloud Router created when enable_network and enable_router are true."
  type        = string
  default     = "cr-adv-routes-lab-router"
}

variable "router_asn" {
  description = "Private BGP ASN for the Cloud Router (64512-65534 or 4200000000-4294967294; 16550 for Partner Interconnect)."
  type        = number
  default     = 64514
}

variable "advertise_mode" {
  description = "Cloud Router BGP advertisement mode: DEFAULT or CUSTOM."
  type        = string
  default     = "CUSTOM"

  validation {
    condition     = contains(["DEFAULT", "CUSTOM"], var.advertise_mode)
    error_message = "advertise_mode must be either DEFAULT or CUSTOM."
  }
}

variable "include_all_subnets" {
  description = "When advertise_mode is CUSTOM, include the ALL_SUBNETS predefined group alongside custom IP ranges."
  type        = bool
  default     = true
}

variable "custom_advertised_ip_ranges" {
  description = "List of unique custom CIDR ranges to advertise when advertise_mode is CUSTOM (max 200 per BGP session)."
  type = list(object({
    range       = string
    description = string
  }))
  default = [
    {
      range       = "199.36.153.4/30"
      description = "Private Google Access restricted.googleapis.com VIPs"
    },
    {
      range       = "35.199.192.0/19"
      description = "Cloud DNS forwarding source range"
    },
    {
      range       = "10.240.0.0/16"
      description = "Lab summary prefix example"
    }
  ]
}
