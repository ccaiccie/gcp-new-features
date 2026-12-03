variable "project_id" {
  description = "GCP project ID where lab resources would be created if opt-in flags are enabled."
  type        = string
  default     = "example-packet-mirroring-lab"
}

variable "region" {
  description = "Google Cloud region for the VPC subnets, collector ILB, and Packet Mirroring policy."
  type        = string
  default     = "us-central1"
}

variable "zone" {
  description = "Google Cloud zone for optional collector instance group resources."
  type        = string
  default     = "us-central1-a"
}

variable "name_prefix" {
  description = "Prefix applied to all lab resource names."
  type        = string
  default     = "pm-lab"
}

variable "mirrored_subnet_cidr" {
  description = "RFC 5737 documentation IPv4 CIDR for the mirrored workload subnet."
  type        = string
  default     = "192.0.2.0/24"
}

variable "collector_subnet_cidr" {
  description = "RFC 5737 documentation IPv4 CIDR for the collector subnet."
  type        = string
  default     = "198.51.100.0/24"
}

variable "filter_cidr_ranges" {
  description = "IPv4 or IPv6 CIDR ranges to mirror. Defaults to RFC 5737 documentation range."
  type        = list(string)
  default     = ["192.0.2.0/24"]
}

variable "filter_ip_protocols" {
  description = "Layer 4 protocols to mirror (tcp, udp, icmp, esp, ah, ipip, sctp, or IANA number)."
  type        = list(string)
  default     = ["tcp", "icmp"]
}

variable "filter_direction" {
  description = "Direction of traffic to mirror relative to the VM: BOTH, INGRESS, or EGRESS."
  type        = string
  default     = "BOTH"

  validation {
    condition     = contains(["BOTH", "INGRESS", "EGRESS"], var.filter_direction)
    error_message = "filter_direction must be one of BOTH, INGRESS, or EGRESS."
  }
}

variable "mirrored_tags" {
  description = "Network tags selecting Compute Engine VMs to mirror (max 5 tags per policy)."
  type        = list(string)
  default     = ["mirrored-workload"]
}

variable "enable_network" {
  description = "Opt-in flag to create the VPC network and subnets. Defaults to false (zero billable resources)."
  type        = bool
  default     = false
}

variable "enable_firewall_rules" {
  description = "Opt-in flag to create collector ingress and GCP health check firewall rules. Defaults to false."
  type        = bool
  default     = false
}

variable "enable_collector_ilb" {
  description = "Opt-in flag to create the collector instance group, health check, backend service, and mirroring-enabled forwarding rule. Defaults to false."
  type        = bool
  default     = false
}

variable "enable_packet_mirroring_policy" {
  description = "Opt-in flag to create the google_compute_packet_mirroring policy. Requires enable_network and enable_collector_ilb. Defaults to false."
  type        = bool
  default     = false
}
