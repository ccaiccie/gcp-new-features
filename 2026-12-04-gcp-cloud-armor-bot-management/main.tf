locals {
  required_apis = toset([
    "compute.googleapis.com",
    "recaptchaenterprise.googleapis.com",
  ])

  challenge_site_key = var.enable_recaptcha_keys ? google_recaptcha_enterprise_key.challenge_page[0].name : null
  action_site_keys   = var.enable_recaptcha_keys ? [google_recaptcha_enterprise_key.action_token[0].name] : []
  session_site_keys  = var.enable_recaptcha_keys ? [google_recaptcha_enterprise_key.session_token[0].name] : []
}

# 1. Optional API enablement (off by default)
resource "google_project_service" "apis" {
  for_each           = var.enable_project_services ? local.required_apis : toset([])
  project            = var.project_id
  service            = each.value
  disable_on_destroy = false
}

# 2. Optional reCAPTCHA WAF site keys for Cloud Armor (off by default)
resource "google_recaptcha_enterprise_key" "challenge_page" {
  count        = var.enable_recaptcha_keys ? 1 : 0
  project      = var.project_id
  display_name = "${var.policy_name}-challenge-key"

  waf_settings {
    waf_feature = "CHALLENGE_PAGE"
    waf_service = "CA"
  }

  web_settings {
    integration_type              = "INVISIBLE"
    allow_all_domains             = false
    allowed_domains               = var.allowed_domains
    challenge_security_preference = "BALANCE"
  }

  depends_on = [google_project_service.apis]
}

resource "google_recaptcha_enterprise_key" "action_token" {
  count        = var.enable_recaptcha_keys ? 1 : 0
  project      = var.project_id
  display_name = "${var.policy_name}-action-key"

  waf_settings {
    waf_feature = "ACTION_TOKEN"
    waf_service = "CA"
  }

  web_settings {
    integration_type  = "SCORE"
    allow_all_domains = false
    allowed_domains   = var.allowed_domains
  }

  depends_on = [google_project_service.apis]
}

resource "google_recaptcha_enterprise_key" "session_token" {
  count        = var.enable_recaptcha_keys ? 1 : 0
  project      = var.project_id
  display_name = "${var.policy_name}-session-key"

  waf_settings {
    waf_feature = "SESSION_TOKEN"
    waf_service = "CA"
  }

  web_settings {
    integration_type  = "SCORE"
    allow_all_domains = false
    allowed_domains   = var.allowed_domains
  }

  depends_on = [google_project_service.apis]
}

# 3. Optional Cloud Armor backend security policy (off by default)
resource "google_compute_security_policy" "bot_policy" {
  count       = var.enable_security_policy ? 1 : 0
  project     = var.project_id
  name        = var.policy_name
  description = "Safe-by-default Cloud Armor bot management lab policy"
  type        = "CLOUD_ARMOR"

  # Associate your own CHALLENGE_PAGE site key so metrics are visible.
  dynamic "recaptcha_options_config" {
    for_each = local.challenge_site_key != null ? [local.challenge_site_key] : []
    content {
      redirect_site_key = recaptcha_options_config.value
    }
  }

  # Priority 1000: High-score action-token rate-limited allow (prevents token reuse)
  dynamic "rule" {
    for_each = var.enable_token_rules && var.enable_rate_limit_rule ? [1] : []
    content {
      action      = "throttle"
      priority    = 1000
      description = "Allow high-score action-token requests up to 1 use per 30 minutes per token"

      match {
        expr {
          expression = "request.path.matches(\"${var.protected_path}\") && token.recaptcha_action.valid && token.recaptcha_action.score >= 0.8"
        }
        dynamic "expr_options" {
          for_each = length(local.action_site_keys) > 0 ? [1] : []
          content {
            recaptcha_options {
              action_token_site_keys = local.action_site_keys
            }
          }
        }
      }

      rate_limit_options {
        conform_action      = "allow"
        exceed_action       = "deny(429)"
        enforce_on_key      = "HTTP_HEADER"
        enforce_on_key_name = "X-Recaptcha-Token"

        rate_limit_threshold {
          count        = 1
          interval_sec = 1800
        }
      }
    }
  }

  # Priority 1050: High-score action-token allow (when token rules enabled without rate limiting)
  dynamic "rule" {
    for_each = var.enable_token_rules && !var.enable_rate_limit_rule ? [1] : []
    content {
      action      = "allow"
      priority    = 1050
      description = "Allow high-score action-token requests on the protected path"

      match {
        expr {
          expression = "request.path.matches(\"${var.protected_path}\") && token.recaptcha_action.valid && token.recaptcha_action.score >= 0.8"
        }
        dynamic "expr_options" {
          for_each = length(local.action_site_keys) > 0 ? [1] : []
          content {
            recaptcha_options {
              action_token_site_keys = local.action_site_keys
            }
          }
        }
      }
    }
  }

  # Priority 1100: Valid exemption cookie rate-limited allow (prevents cookie abuse)
  dynamic "rule" {
    for_each = var.enable_rate_limit_rule ? [1] : []
    content {
      action      = "throttle"
      priority    = 1100
      description = "Allow requests with a valid exemption cookie under the per-cookie threshold"

      match {
        expr {
          expression = "request.path.matches(\"${var.protected_path}\") && token.recaptcha_exemption.valid"
        }
      }

      rate_limit_options {
        conform_action      = "allow"
        exceed_action       = "deny(429)"
        enforce_on_key      = "HTTP_COOKIE"
        enforce_on_key_name = "recaptcha-ca-e"

        rate_limit_threshold {
          count        = 10
          interval_sec = 60
        }
      }
    }
  }

  # Priority 1200: Manual challenge redirect (GOOGLE_RECAPTCHA) for medium-score or unchallenged traffic
  dynamic "rule" {
    for_each = var.enable_challenge_rule ? [1] : []
    content {
      action      = "redirect"
      priority    = 1200
      description = "Redirect protected path requests to the reCAPTCHA manual challenge page"

      match {
        expr {
          expression = "request.path.matches(\"${var.protected_path}\") && !token.recaptcha_exemption.valid"
        }
      }

      redirect_options {
        type = "GOOGLE_RECAPTCHA"
      }
    }
  }

  # Priority 1300: Decorate request (static custom headers on an allow rule only)
  dynamic "rule" {
    for_each = var.enable_decorate_rule ? [1] : []
    content {
      action      = "allow"
      priority    = 1300
      description = "Allow low-score session-token requests with a custom warning header for downstream analysis"

      match {
        expr {
          expression = "request.path.matches(\"/preview\") && token.recaptcha_session.valid && token.recaptcha_session.score < 0.3"
        }
        dynamic "expr_options" {
          for_each = length(local.session_site_keys) > 0 ? [1] : []
          content {
            recaptcha_options {
              session_token_site_keys = local.session_site_keys
            }
          }
        }
      }

      header_action {
        request_headers_to_adds {
          header_name  = "X-Bot-Risk-Tag"
          header_value = "low-score-review"
        }
      }
    }
  }

  # Priority 1400: External 302 redirect example
  dynamic "rule" {
    for_each = var.enable_challenge_rule ? [1] : []
    content {
      action      = "redirect"
      priority    = 1400
      description = "Example EXTERNAL_302 redirect for a legacy path"

      match {
        expr {
          expression = "request.path.matches(\"/legacy-login\")"
        }
      }

      redirect_options {
        type   = "EXTERNAL_302"
        target = var.external_redirect_target
      }
    }
  }

  # Default rule (required by Cloud Armor at priority 2147483647)
  rule {
    action      = "allow"
    priority    = 2147483647
    description = "Default allow rule"

    match {
      versioned_expr = "SRC_IPS_V1"
      config {
        src_ip_ranges = ["*"]
      }
    }
  }

  depends_on = [google_project_service.apis]
}

# 4. Placeholder for attaching to an EXISTING backend service without creating an LB.
resource "terraform_data" "backend_attachment_plan" {
  count = var.enable_backend_attachment && var.enable_security_policy ? 1 : 0

  input = {
    backend_service = var.existing_backend_service_name
    security_policy = google_compute_security_policy.bot_policy[0].name
    gcloud_command  = "gcloud compute backend-services update ${var.existing_backend_service_name} --global --security-policy=${google_compute_security_policy.bot_policy[0].name} --project=${var.project_id}"
  }
}
