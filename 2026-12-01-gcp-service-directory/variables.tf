variable "project_id" {
  description = "Non-production Google Cloud sandbox project ID. Never use a production project."
  type        = string
  default     = "sandbox-sd-lab-project"
}

variable "location" {
  description = "Google Cloud region for the Service Directory namespace (regional resource)."
  type        = string
  default     = "us-east1"
}

variable "enable_apis" {
  description = "Opt-in flag to enable servicedirectory.googleapis.com and dns.googleapis.com. Defaults to false."
  type        = bool
  default     = false
}

variable "enable_namespace" {
  description = "Opt-in flag to create the Service Directory namespace. Defaults to false."
  type        = bool
  default     = false
}

variable "enable_service" {
  description = "Opt-in flag to create the Service Directory service inside the namespace. Requires enable_namespace = true. Defaults to false."
  type        = bool
  default     = false
}

variable "enable_endpoints" {
  description = "Opt-in flag to register Service Directory endpoints under the service. Requires enable_service = true. Defaults to false."
  type        = bool
  default     = false
}

variable "enable_dns_zone" {
  description = "Opt-in flag to create a Cloud DNS private Service Directory zone linked to the namespace. Requires enable_namespace = true and a valid vpc_network_self_link. Defaults to false."
  type        = bool
  default     = false
}

variable "namespace_id" {
  description = "Namespace ID (unique per project and region)."
  type        = string
  default     = "lab-backend-ns"
}

variable "service_id" {
  description = "Service ID inside the namespace."
  type        = string
  default     = "payments"
}

variable "service_annotations" {
  description = "Optional key-value annotations on the Service Directory service (total dictionary limit 2000 chars per official docs)."
  type        = map(string)
  default = {
    env       = "lab"
    use_https = "true"
  }
}

variable "endpoints" {
  description = "Map of endpoints (valid IPv4/IPv6 address and port 0-65535) to register when enable_endpoints = true."
  type = map(object({
    address     = string
    port        = number
    annotations = map(string)
  }))
  default = {
    "payments-ep-1" = {
      address = "10.10.20.11"
      port    = 8443
      annotations = {
        role = "primary"
      }
    }
    "payments-ep-2" = {
      address = "10.10.20.12"
      port    = 8443
      annotations = {
        role = "secondary"
      }
    }
  }
}

variable "dns_zone_name" {
  description = "Cloud DNS managed zone resource name (Service Directory private zone)."
  type        = string
  default     = "sd-lab-zone"
}

variable "dns_domain_name" {
  description = "DNS suffix for the Service Directory private zone (must end with a trailing dot)."
  type        = string
  default     = "sd.lab.internal."
}

variable "vpc_network_self_link" {
  description = "Self link of the sandbox VPC network allowed to query the Service Directory DNS zone (same project)."
  type        = string
  default     = ""
}
