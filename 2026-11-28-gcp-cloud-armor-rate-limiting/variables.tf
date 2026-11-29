variable "project_id" {
  description = "Google Cloud project ID where the lab resources will be created."
  type        = string
}

variable "region" {
  description = "Google Cloud region for the lab subnet and backend instance group."
  type        = string
  default     = "us-central1"
}

variable "zone" {
  description = "Google Cloud zone for the sample backend instance group."
  type        = string
  default     = "us-central1-a"
}

variable "name_prefix" {
  description = "Prefix applied to all lab resource names."
  type        = string
  default     = "ca-ratelimit-lab"
}

variable "create_billable_lb_and_policy" {
  description = <<-EOT
    COST WARNING: Setting this to true creates a Compute Engine e2-micro backend,
    a Global External Application Load Balancer, and a Google Cloud Armor
    security policy. These resources bill until you destroy them.
    Defaults to false so a default terraform apply creates only the free VPC,
    subnet, and health-check firewall rule.
  EOT
  type        = bool
  default     = false
}

variable "rate_limit_count" {
  description = "Requests allowed per client IP within rate_limit_interval_sec (1 to 1,000,000 for throttle)."
  type        = number
  default     = 100
}

variable "rate_limit_interval_sec" {
  description = "Threshold interval in seconds. Must be 10, 30, 60, 120, 180, 240, 300, 600, 900, 1200, 1800, 2700, or 3600."
  type        = number
  default     = 60
}

variable "rule_preview_mode" {
  description = "Keep true to evaluate and log the rate-limit rule without blocking live traffic. Set false to enforce."
  type        = bool
  default     = true
}
