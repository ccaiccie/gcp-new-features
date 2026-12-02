variable "project_id" {
  description = "Google Cloud project ID for the isolated lab environment."
  type        = string
  default     = ""
}

variable "region" {
  description = "Google Cloud region for the lab subnet."
  type        = string
  default     = "us-central1"
}

variable "zone" {
  description = "Google Cloud zone for zonal NEGs and the optional sample VM (must be inside var.region)."
  type        = string
  default     = "us-central1-a"
}

variable "name_prefix" {
  description = "Prefix applied to all lab resource names."
  type        = string
  default     = "lab-zonal-neg"
}

variable "subnet_cidr" {
  description = "RFC 1918 CIDR range for the isolated custom-mode lab subnet."
  type        = string
  default     = "10.200.10.0/24"
}

variable "default_port" {
  description = "Default port for the GCE_VM_IP_PORT zonal NEG (not supported on GCE_VM_IP NEGs)."
  type        = number
  default     = 8080
}

variable "enable_network" {
  description = "Set true to create an isolated custom-mode VPC network and subnet. Defaults to false."
  type        = bool
  default     = false
}

variable "enable_gce_vm_ip_port_neg" {
  description = "Set true (with enable_network = true) to create a GCE_VM_IP_PORT zonal NEG and a USE_SERVING_PORT health check. Defaults to false."
  type        = bool
  default     = false
}

variable "enable_gce_vm_ip_neg" {
  description = "Set true (with enable_network = true) to create a GCE_VM_IP zonal NEG for passthrough Network Load Balancers. Defaults to false."
  type        = bool
  default     = false
}

variable "enable_sample_endpoints" {
  description = "Set true (with enable_network = true and at least one NEG enabled) to create a small e2-micro VM and register endpoints. Defaults to false."
  type        = bool
  default     = false
}
