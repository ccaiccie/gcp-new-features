variable "project_id" {
  description = "Google Cloud project ID (placeholder default; set your own project ID before enabling resources)."
  type        = string
  default     = "your-gcp-project-id"
}

variable "region" {
  description = "Google Cloud region for the VPC subnetwork."
  type        = string
  default     = "us-central1"
}

variable "zone" {
  description = "Google Cloud zone for the optional Compute Engine VM."
  type        = string
  default     = "us-central1-a"
}

variable "name_prefix" {
  description = "Prefix applied to lab resource names."
  type        = string
  default     = "alias-ip-lab"
}

variable "enable_network" {
  description = "Set to true to create the custom-mode VPC network and subnet with a secondary IPv4 range."
  type        = bool
  default     = false
}

variable "enable_vm" {
  description = "Set to true (alongside enable_network) to create a billable Compute Engine VM with alias_ip_range blocks."
  type        = bool
  default     = false
}

variable "enable_external_ip" {
  description = "Set to true to attach an ephemeral external IP (access_config) to the optional VM. Defaults to false."
  type        = bool
  default     = false
}

variable "primary_subnet_cidr" {
  description = "Primary IPv4 CIDR range for the custom-mode subnetwork."
  type        = string
  default     = "10.20.0.0/24"
}

variable "secondary_range_name" {
  description = "Name of the subnetwork secondary IPv4 range used for alias IP allocation."
  type        = string
  default     = "services-secondary"
}

variable "secondary_subnet_cidr" {
  description = "Secondary IPv4 CIDR range on the subnetwork."
  type        = string
  default     = "10.30.0.0/20"
}

variable "primary_alias_cidr" {
  description = "Alias IP CIDR allocated from the subnet primary IPv4 range."
  type        = string
  default     = "10.20.0.100/32"
}

variable "secondary_alias_cidr" {
  description = "Alias IP CIDR allocated from the named subnet secondary IPv4 range."
  type        = string
  default     = "10.30.1.0/28"
}

variable "vm_machine_type" {
  description = "Machine type for the optional Compute Engine VM (billable when enable_vm = true)."
  type        = string
  default     = "e2-micro"
}

variable "vm_image" {
  description = "Boot disk image for the optional Compute Engine VM."
  type        = string
  default     = "debian-cloud/debian-12"
}
