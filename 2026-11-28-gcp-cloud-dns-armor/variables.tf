variable "project_id" {
  description = "Google Cloud project ID where DNS Armor will be configured."
  type        = string
}

variable "region" {
  description = "Default Google Cloud region for the provider (DNS Armor detector location is always global)."
  type        = string
  default     = "us-central1"
}

variable "enable_dns_armor_detector" {
  description = "OPT-IN SAFETY SWITCH (default false). DNS Armor bills by official usage units until removed, and threat findings also incur Cloud Logging storage charges. Set to true only when you are ready to test and destroy promptly."
  type        = bool
  default     = false
}

variable "detector_name" {
  description = "Name for the project-level DNS Armor threat detector (one detector per project)."
  type        = string
  default     = "lab-dns-armor-detector"
}

variable "excluded_networks" {
  description = "Optional list of existing VPC network self-links or resource IDs to exclude (format: projects/{project}/global/networks/{name}, up to 100 networks)."
  type        = list(string)
  default     = []
}

variable "create_sample_excluded_vpc" {
  description = "Optionally create an empty sample VPC network and add it to excluded_networks to demonstrate VPC exclusions."
  type        = bool
  default     = false
}

variable "sample_excluded_vpc_name" {
  description = "Name of the optional sample excluded VPC network."
  type        = string
  default     = "lab-dns-armor-excluded-vpc"
}

variable "labels" {
  description = "Optional labels to apply to the DNS Armor threat detector."
  type        = map(string)
  default = {
    environment = "lab"
    managed_by  = "terraform"
  }
}
