variable "project_id" {
  description = "Google Cloud project ID (must already use zonal DNS before creating an HA controller)."
  type        = string
  default     = "example-project-id"
}

variable "region" {
  description = "Google Cloud region containing both the primary and secondary zones."
  type        = string
  default     = "us-central1"
}

variable "primary_zone" {
  description = "Primary zone where the VM initially runs."
  type        = string
  default     = "us-central1-a"
}

variable "secondary_zone" {
  description = "Secondary zone in the same region for failover."
  type        = string
  default     = "us-central1-b"
}

variable "name_prefix" {
  description = "Short prefix for lab resource names."
  type        = string
  default     = "hac-lab"
}

variable "subnet_cidr" {
  description = "RFC 5737 documentation CIDR by default; replace with your private VPC range if opting in."
  type        = string
  default     = "198.51.100.0/24"
}

variable "machine_type" {
  description = "Supported machine type (do not use f1-micro, g1-small, bare metal -metal, or Local SSD types)."
  type        = string
  default     = "e2-small"
}

variable "boot_disk_size_gb" {
  description = "Size in GiB for the regional Balanced Persistent Disk boot volume."
  type        = number
  default     = 20
}

variable "boot_image" {
  description = "Source image for the regional boot disk."
  type        = string
  default     = "debian-cloud/debian-12"
}

variable "enable_network" {
  description = "Opt-in flag to create the lab VPC, subnet, and recommended static internal IP addresses. Defaults to false."
  type        = bool
  default     = false
}

variable "enable_instance" {
  description = "Opt-in flag to create the regional Balanced Persistent Disk and single VM in the primary zone. Defaults to false."
  type        = bool
  default     = false
}

variable "enable_ha_controller" {
  description = "Opt-in flag documenting HA controller readiness. Defaults to false. Official google_compute_ha_controller requires provider = google-nightly during Preview; see README.md and cli-walkthrough.sh."
  type        = bool
  default     = false
}
