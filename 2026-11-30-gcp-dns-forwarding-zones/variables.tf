variable "project_id" {
  description = "Google Cloud project ID (placeholder by default; replace when opting in)."
  type        = string
  default     = "example-gcp-project-id"
}

variable "region" {
  description = "Default Google Cloud region for provider context."
  type        = string
  default     = "us-central1"
}

variable "existing_vpc_self_link" {
  description = "Self-link or full resource URL of an existing VPC network to attach to the forwarding zone or server policy when enabled."
  type        = string
  default     = "projects/example-gcp-project-id/global/networks/default"
}

variable "enable_forwarding_zone" {
  description = "Set to true to create the Cloud DNS private forwarding zone. Defaults to false (zero resources created)."
  type        = bool
  default     = false
}

variable "enable_dns_server_policy" {
  description = "Set to true to create the Cloud DNS server policy. Defaults to false (zero resources created)."
  type        = bool
  default     = false
}

variable "enable_inbound_forwarding" {
  description = "When enable_dns_server_policy is true, enable inbound DNS forwarding entry points in VPC subnets. Defaults to false."
  type        = bool
  default     = false
}

variable "enable_outbound_alternative_name_servers" {
  description = "When enable_dns_server_policy is true, configure outbound alternative name servers (overrides default VPC resolution). Defaults to false."
  type        = bool
  default     = false
}

variable "enable_dns_query_logging" {
  description = "When enable_dns_server_policy is true, enable Cloud DNS query logging. Defaults to false."
  type        = bool
  default     = false
}

variable "forwarding_zone_name" {
  description = "Resource name for the Cloud DNS private forwarding zone."
  type        = string
  default     = "corp-onprem-forwarding"
}

variable "forwarding_dns_name" {
  description = "DNS suffix (must end with a trailing dot) to forward to target name servers."
  type        = string
  default     = "corp.example.internal."
}

variable "forwarding_target_servers" {
  description = "List of documentation/example target name servers for the forwarding zone (RFC 1918 / RFC 5737 examples only)."
  type = list(object({
    ipv4_address    = string
    forwarding_path = string
  }))
  default = [
    {
      ipv4_address    = "10.250.0.53"
      forwarding_path = "private"
    },
    {
      ipv4_address    = "192.0.2.53"
      forwarding_path = "default"
    }
  ]

  validation {
    condition = alltrue([
      for t in var.forwarding_target_servers : contains(["default", "private"], t.forwarding_path)
    ])
    error_message = "Each forwarding_path must be either \"default\" (standard routing) or \"private\" (private routing)."
  }
}

variable "dns_policy_name" {
  description = "Resource name for the Cloud DNS server policy."
  type        = string
  default     = "hybrid-dns-server-policy"
}

variable "alternative_name_servers" {
  description = "Documentation/example alternative name servers used when enable_outbound_alternative_name_servers is true."
  type = list(object({
    ipv4_address    = string
    forwarding_path = string
  }))
  default = [
    {
      ipv4_address    = "172.16.10.53"
      forwarding_path = "private"
    },
    {
      ipv4_address    = "172.16.10.54"
      forwarding_path = "private"
    }
  ]

  validation {
    condition = alltrue([
      for t in var.alternative_name_servers : contains(["default", "private"], t.forwarding_path)
    ])
    error_message = "Each forwarding_path must be either \"default\" or \"private\"."
  }
}
