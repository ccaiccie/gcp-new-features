variable "project_id" {
  description = "Google Cloud consumer project ID."
  type        = string
}

variable "region" {
  description = "Region for the Private Service Connect NEG. Must match the target service attachment region."
  type        = string
  default     = "us-central1"
}

variable "enable_psc_backend" {
  description = "Safety flag: set to true to create the Private Service Connect NEG. Default false creates zero billable PSC backend resources."
  type        = bool
  default     = false
}

variable "enable_load_balancer" {
  description = "Safety flag: set to true to create the Global External Application Load Balancer resources (global IP, backend service, URL map, HTTPS proxy, forwarding rule). Default false creates zero billable load balancer resources."
  type        = bool
  default     = false
}

variable "name_prefix" {
  description = "Prefix applied to consumer resources created by this lab."
  type        = string
  default     = "psc-backend-lab"
}

variable "network_self_link" {
  description = "Self link or name of the consumer VPC network for the PSC NEG (must be a different VPC than the producer service attachment)."
  type        = string
  default     = "default"
}

variable "subnetwork_self_link" {
  description = "Self link or name of the consumer subnet in the same region as the PSC target service."
  type        = string
  default     = "default"
}

variable "psc_target_service" {
  description = "Target service attachment URI (projects/SERVICE_PROJECT/regions/REGION/serviceAttachments/SERVICE_NAME) or supported Google API endpoint (for example, storage.googleapis.com)."
  type        = string
  default     = ""
}

variable "producer_port" {
  description = "Optional producer port when targeting an Internal passthrough Network Load Balancer service attachment that uses multiple ports. Leave empty if not needed."
  type        = string
  default     = ""
}

variable "backend_protocol" {
  description = "Protocol used by the Global External Application Load Balancer backend service (HTTP, HTTPS, or HTTP2)."
  type        = string
  default     = "HTTPS"

  validation {
    condition     = contains(["HTTP", "HTTPS", "HTTP2"], var.backend_protocol)
    error_message = "backend_protocol must be one of HTTP, HTTPS, or HTTP2."
  }
}

variable "ssl_certificate_self_link" {
  description = "Self link of an existing SSL certificate resource required when enable_load_balancer is true."
  type        = string
  default     = ""
}

variable "cloud_armor_security_policy" {
  description = "Optional Cloud Armor security policy name or self link to attach to the backend service."
  type        = string
  default     = null
}

variable "ssl_policy_self_link" {
  description = "Optional SSL policy self link to attach to the target HTTPS proxy."
  type        = string
  default     = null
}
