variable "project_id" {
  description = "Placeholder GCP project ID. Replace with your own test project ID only if you opt in."
  type        = string
  default     = "example-bot-lab-project"
}

variable "region" {
  description = "Default GCP region for provider configuration."
  type        = string
  default     = "us-central1"
}

variable "policy_name" {
  description = "Name of the Cloud Armor backend security policy."
  type        = string
  default     = "bot-mgmt-demo-policy"
}

variable "allowed_domains" {
  description = "Web domains permitted to use the reCAPTCHA WAF site keys."
  type        = list(string)
  default     = ["app.example.com"]
}

variable "protected_path" {
  description = "Application path protected by the bot management rules."
  type        = string
  default     = "/login.html"
}

variable "external_redirect_target" {
  description = "Alternative URL for an optional EXTERNAL_302 redirect rule."
  type        = string
  default     = "https://www.example.com/maintenance"
}

variable "existing_backend_service_name" {
  description = "Name of an existing global external Application Load Balancer backend service (placeholder)."
  type        = string
  default     = "example-existing-backend-service"
}

# ---------------------------------------------------------------------------
# Safe-by-default opt-in flags. Every flag defaults to false so terraform apply
# creates zero billable Google Cloud resources unless a student opts in.
# ---------------------------------------------------------------------------

variable "enable_project_services" {
  description = "Opt in to enable compute.googleapis.com and recaptchaenterprise.googleapis.com."
  type        = bool
  default     = false
}

variable "enable_recaptcha_keys" {
  description = "Opt in to create reCAPTCHA WAF site keys (CHALLENGE_PAGE, ACTION_TOKEN, SESSION_TOKEN)."
  type        = bool
  default     = false
}

variable "enable_security_policy" {
  description = "Opt in to create the Cloud Armor backend security policy."
  type        = bool
  default     = false
}

variable "enable_challenge_rule" {
  description = "Opt in to include the GOOGLE_RECAPTCHA manual challenge redirect rule and EXTERNAL_302 example rule."
  type        = bool
  default     = false
}

variable "enable_token_rules" {
  description = "Opt in to include frictionless action-token and session-token evaluation rules."
  type        = bool
  default     = false
}

variable "enable_rate_limit_rule" {
  description = "Opt in to include rate limiting rules keyed on X-Recaptcha-Token and recaptcha-ca-e."
  type        = bool
  default     = false
}

variable "enable_decorate_rule" {
  description = "Opt in to include an allow rule with header_action (decorate request)."
  type        = bool
  default     = false
}

variable "enable_backend_attachment" {
  description = "Opt in to emit the attachment target for an existing backend service (does not create a load balancer)."
  type        = bool
  default     = false
}
