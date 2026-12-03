variable "project_id" {
  description = "Google Cloud project ID where the serverless NEG and load balancer resources would be created."
  type        = string
  default     = "example-gcp-project-id"
}

variable "primary_region" {
  description = "Primary Google Cloud region matching the deployed Cloud Run service."
  type        = string
  default     = "us-central1"
}

variable "secondary_region" {
  description = "Optional secondary Google Cloud region for multi-region Cloud Run serverless NEG failover."
  type        = string
  default     = "europe-west1"
}

variable "name_prefix" {
  description = "Prefix applied to all lab resource names."
  type        = string
  default     = "sneg-lab"
}

variable "cloud_run_service_name" {
  description = "Name of an existing Cloud Run service in the same project and region."
  type        = string
  default     = "demo-web-service"
}

variable "use_url_mask" {
  description = "When true, configure the serverless NEG with a URL mask instead of a single Cloud Run service name."
  type        = bool
  default     = false
}

variable "url_mask" {
  description = "URL mask template used when use_url_mask is true (for example, example.com/<service>)."
  type        = string
  default     = "app.example.com/<service>"
}

variable "domain_name" {
  description = "Custom domain name for the Google-managed SSL certificate."
  type        = string
  default     = "app.example.com"
}

# ---------------------------------------------------------------------------
# Safe-by-default feature flags: ALL default to false so terraform apply
# creates zero billable resources unless the student explicitly opts in.
# ---------------------------------------------------------------------------

variable "enable_static_ip" {
  description = "Opt-in flag to reserve a global static external IPv4 address (billable when unused)."
  type        = bool
  default     = false
}

variable "enable_serverless_neg" {
  description = "Opt-in flag to create the primary regional serverless NEG."
  type        = bool
  default     = false
}

variable "enable_multi_region" {
  description = "Opt-in flag to create a second regional serverless NEG in secondary_region (requires enable_serverless_neg)."
  type        = bool
  default     = false
}

variable "enable_backend_service" {
  description = "Opt-in flag to create the global external Application Load Balancer backend service."
  type        = bool
  default     = false
}

variable "enable_cdn" {
  description = "Opt-in flag to enable Cloud CDN on the backend service."
  type        = bool
  default     = false
}

variable "enable_outlier_detection" {
  description = "Opt-in flag to enable consecutive 5xx / gateway error outlier detection on the global backend service."
  type        = bool
  default     = false
}

variable "enable_ssl_certificate" {
  description = "Opt-in flag to create a Google-managed SSL certificate resource."
  type        = bool
  default     = false
}

variable "enable_url_map_and_frontend" {
  description = "Opt-in flag to create the URL map, target HTTPS proxy, and global forwarding rule (billable)."
  type        = bool
  default     = false
}
