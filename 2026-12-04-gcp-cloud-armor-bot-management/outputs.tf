output "safety_status" {
  description = "Shows which optional modules are enabled (all default to false)."
  value = {
    enable_project_services   = var.enable_project_services
    enable_recaptcha_keys     = var.enable_recaptcha_keys
    enable_security_policy    = var.enable_security_policy
    enable_challenge_rule     = var.enable_challenge_rule
    enable_token_rules        = var.enable_token_rules
    enable_rate_limit_rule    = var.enable_rate_limit_rule
    enable_decorate_rule      = var.enable_decorate_rule
    enable_backend_attachment = var.enable_backend_attachment
  }
}

output "security_policy_self_link" {
  description = "Self link of the Cloud Armor security policy when enable_security_policy is true."
  value       = var.enable_security_policy ? google_compute_security_policy.bot_policy[0].self_link : null
}

output "recaptcha_key_names" {
  description = "Resource names of the reCAPTCHA WAF site keys when enable_recaptcha_keys is true."
  value = var.enable_recaptcha_keys ? {
    challenge_page = google_recaptcha_enterprise_key.challenge_page[0].name
    action_token   = google_recaptcha_enterprise_key.action_token[0].name
    session_token  = google_recaptcha_enterprise_key.session_token[0].name
  } : null
}

output "backend_attachment_command" {
  description = "Command to attach the policy to an existing backend service when opted in."
  value       = var.enable_backend_attachment && var.enable_security_policy ? terraform_data.backend_attachment_plan[0].output.gcloud_command : null
}
