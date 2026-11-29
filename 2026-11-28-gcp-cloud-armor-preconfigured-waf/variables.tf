variable "project_id" {
  description = "Google Cloud project ID for your sandbox lab."
  type        = string
  default     = "your-sandbox-project-id"
}

variable "region" {
  description = "Default Google Cloud region for provider configuration."
  type        = string
  default     = "us-central1"
}

variable "policy_name" {
  description = "Name of the Cloud Armor backend security policy."
  type        = string
  default     = "demo-preconfigured-waf-policy"
}

variable "enable_security_policy" {
  description = "Safe-by-default guard. Keep false to create zero billable Cloud Armor resources. Set true only when ready to deploy in a sandbox."
  type        = bool
  default     = false
}

variable "enable_backend_service" {
  description = "Safe-by-default guard. Keep false to avoid creating a billable Compute Engine backend service and health check."
  type        = bool
  default     = false
}

variable "enable_preview_mode" {
  description = "When true, preconfigured WAF rules log matches in preview mode without blocking traffic."
  type        = bool
  default     = true
}

variable "waf_sensitivity" {
  description = "Cloud Armor preconfigured WAF sensitivity level (0 through 4). Level 1 is the official recommended starting point."
  type        = number
  default     = 1

  validation {
    condition     = var.waf_sensitivity >= 0 && var.waf_sensitivity <= 4 && floor(var.waf_sensitivity) == var.waf_sensitivity
    error_message = "waf_sensitivity must be an integer between 0 and 4."
  }
}

variable "opt_out_sqli_rule_ids" {
  description = "Optional list of CRS 4.22 SQLi signature IDs to opt out (for example, owasp-crs-v042200-id942350-sqli)."
  type        = list(string)
  default     = []
}

variable "enable_request_field_exclusion" {
  description = "When true, attaches a sample request header exclusion to the SQLi preconfigured WAF rule."
  type        = bool
  default     = false
}
