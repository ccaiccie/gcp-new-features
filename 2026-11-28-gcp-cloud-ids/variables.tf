variable "project_id" {
  description = "Your Google Cloud project ID."
  type        = string
}

variable "region" {
  description = "Google Cloud region for the subnet and Packet Mirroring policy."
  type        = string
  default     = "us-central1"
}

variable "zone" {
  description = "Google Cloud zone for the Cloud IDS endpoint (zonal resource inspecting traffic across its region)."
  type        = string
  default     = "us-central1-a"
}

variable "vpc_name" {
  description = "Name of the lab VPC network."
  type        = string
  default     = "cloud-ids-lab-vpc"
}

variable "subnet_name" {
  description = "Name of the lab subnetwork."
  type        = string
  default     = "cloud-ids-lab-subnet"
}

variable "subnet_cidr" {
  description = "RFC 1918 CIDR range for the lab subnetwork."
  type        = string
  default     = "10.20.0.0/24"
}

variable "psa_range_name" {
  description = "Name of the allocated RFC 1918 IP range for Private Services Access (VPC_PEERING)."
  type        = string
  default     = "cloud-ids-psa-range"
}

variable "psa_prefix_length" {
  description = "Prefix length for the Private Services Access allocation (e.g., 16 for /16)."
  type        = number
  default     = 16
}

variable "enable_cloud_ids" {
  description = "SAFETY OPT-IN: Must be set to true to create the billable Cloud IDS endpoint ($1.50/hour per endpoint + $0.07/GB inspected). Defaults to false."
  type        = bool
  default     = false
}

variable "enable_packet_mirroring" {
  description = "SAFETY OPT-IN: Must be set to true (along with enable_cloud_ids = true) to attach the Packet Mirroring policy. Defaults to false."
  type        = bool
  default     = false
}

variable "endpoint_name" {
  description = "Name of the Cloud IDS endpoint (1-63 chars, lowercase letters, digits, hyphens)."
  type        = string
  default     = "cloud-ids-lab-endpoint"
}

variable "severity" {
  description = "Minimum alert severity level reported by the Cloud IDS endpoint."
  type        = string
  default     = "INFORMATIONAL"

  validation {
    condition     = contains(["INFORMATIONAL", "LOW", "MEDIUM", "HIGH", "CRITICAL"], var.severity)
    error_message = "severity must be one of: INFORMATIONAL, LOW, MEDIUM, HIGH, CRITICAL."
  }
}

variable "threat_exceptions" {
  description = "Optional list of Palo Alto Networks threat IDs to exempt from alerting (maximum 99 IDs per endpoint)."
  type        = list(string)
  default     = []

  validation {
    condition     = length(var.threat_exceptions) <= 99
    error_message = "Cloud IDS supports at most 99 threat_exceptions per endpoint."
  }
}

variable "mirror_policy_name" {
  description = "Name of the tightly scoped Packet Mirroring policy."
  type        = string
  default     = "cloud-ids-lab-mirror-policy"
}

variable "mirror_tags" {
  description = "Network tags used to scope mirrored VMs (max 5 tags per policy)."
  type        = list(string)
  default     = ["ids-inspected"]

  validation {
    condition     = length(var.mirror_tags) <= 5
    error_message = "Packet Mirroring supports at most 5 network tags per policy."
  }
}

variable "filter_protocols" {
  description = "IP protocols to mirror (e.g., tcp, udp, icmp). Ranges x protocols must be <= 30."
  type        = list(string)
  default     = ["tcp"]
}

variable "filter_cidr_ranges" {
  description = "IPv4 CIDR ranges to mirror. Keep narrow in lab tests to control per-GB inspection charges."
  type        = list(string)
  default     = ["0.0.0.0/0"]
}

variable "filter_direction" {
  description = "Direction of mirrored traffic: INGRESS, EGRESS, or BOTH."
  type        = string
  default     = "BOTH"

  validation {
    condition     = contains(["INGRESS", "EGRESS", "BOTH"], var.filter_direction)
    error_message = "filter_direction must be one of: INGRESS, EGRESS, BOTH."
  }
}
