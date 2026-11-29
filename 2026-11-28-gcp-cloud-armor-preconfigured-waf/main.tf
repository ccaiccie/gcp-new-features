locals {
  sqli_opt_out_clause = length(var.opt_out_sqli_rule_ids) > 0 ? format(
    ", 'opt_out_rule_ids': [%s]",
    join(", ", [for id in var.opt_out_sqli_rule_ids : format("'%s'", id)])
  ) : ""

  sqli_expression = format(
    "evaluatePreconfiguredWaf('sqli-v422-stable', {'sensitivity': %d%s})",
    var.waf_sensitivity,
    local.sqli_opt_out_clause
  )

  xss_expression = format(
    "evaluatePreconfiguredWaf('xss-v422-stable', {'sensitivity': %d})",
    var.waf_sensitivity
  )

  lfi_expression = format(
    "evaluatePreconfiguredWaf('lfi-v422-stable', {'sensitivity': %d})",
    var.waf_sensitivity
  )

  rce_expression = format(
    "evaluatePreconfiguredWaf('rce-v422-stable', {'sensitivity': %d})",
    var.waf_sensitivity
  )
}

resource "google_compute_security_policy" "waf_demo" {
  count       = var.enable_security_policy ? 1 : 0
  name        = var.policy_name
  description = "Cloud Armor preconfigured WAF policy using OWASP CRS 4.22"
  type        = "CLOUD_ARMOR"

  advanced_options_config {
    json_parsing = "STANDARD"
    log_level    = "VERBOSE"
  }

  # Optional canary rule in preview mode at a higher priority (lower number)
  # per official Cloud Armor best practices.
  rule {
    action      = "deny(403)"
    priority    = 900
    preview     = true
    description = "OWASP CRS 4.22 SQLi canary rule in preview mode"

    match {
      expr {
        expression = "evaluatePreconfiguredWaf('sqli-v422-canary', {'sensitivity': ${var.waf_sensitivity}})"
      }
    }
  }

  # Stable SQLi rule (CRS 4.22) with optional signature opt-outs and field exclusion
  rule {
    action      = "deny(403)"
    priority    = 1000
    preview     = var.enable_preview_mode
    description = "OWASP CRS 4.22 SQL injection protection"

    match {
      expr {
        expression = local.sqli_expression
      }
    }

    dynamic "preconfigured_waf_config" {
      for_each = var.enable_request_field_exclusion ? [1] : []
      content {
        exclusion {
          target_rule_set = "sqli-v422-stable"
          request_header {
            operator = "EQUALS"
            value    = "x-custom-safe-header"
          }
        }
      }
    }
  }

  # Stable XSS rule (CRS 4.22)
  rule {
    action      = "deny(403)"
    priority    = 1100
    preview     = var.enable_preview_mode
    description = "OWASP CRS 4.22 cross-site scripting protection"

    match {
      expr {
        expression = local.xss_expression
      }
    }
  }

  # Stable LFI rule (CRS 4.22)
  rule {
    action      = "deny(403)"
    priority    = 1200
    preview     = var.enable_preview_mode
    description = "OWASP CRS 4.22 local file inclusion protection"

    match {
      expr {
        expression = local.lfi_expression
      }
    }
  }

  # Stable RCE rule (CRS 4.22)
  rule {
    action      = "deny(403)"
    priority    = 1300
    preview     = var.enable_preview_mode
    description = "OWASP CRS 4.22 remote code execution protection"

    match {
      expr {
        expression = local.rce_expression
      }
    }
  }

  # Default rule (priority 2147483647)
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
}

resource "google_compute_health_check" "demo_http" {
  count = var.enable_security_policy && var.enable_backend_service ? 1 : 0
  name  = "${var.policy_name}-hc"

  http_health_check {
    port = 80
  }
}

resource "google_compute_backend_service" "demo_backend" {
  count                 = var.enable_security_policy && var.enable_backend_service ? 1 : 0
  name                  = "${var.policy_name}-backend"
  protocol              = "HTTP"
  load_balancing_scheme = "EXTERNAL_MANAGED"
  health_checks         = [google_compute_health_check.demo_http[0].id]
  security_policy       = google_compute_security_policy.waf_demo[0].id

  log_config {
    enable      = true
    sample_rate = 1.0
  }
}
