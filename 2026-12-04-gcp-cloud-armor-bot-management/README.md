# Cloud Armor Bot Management: reCAPTCHA Challenges, Tokens and Safe Lab

A safe-by-default Google Cloud Armor bot management lab covering:

- **Manual challenge (`GOOGLE_RECAPTCHA`)**: security policy redirect to the reCAPTCHA challenge page and the `recaptcha-ca-e` exemption cookie (web only).
- **Frictionless assessment**: inline edge decryption of reCAPTCHA action-tokens (`X-Recaptcha-Token`, web/iOS/Android, 30-minute default validity) and session-tokens (`recaptcha-ca-t`, web only).
- **Custom reCAPTCHA WAF site keys**: associating `CHALLENGE_PAGE`, `ACTION_TOKEN`, and `SESSION_TOKEN` keys (`waf_service = "CA"`) for metrics visibility and token-theft protection.
- **External 302 redirect (`EXTERNAL_302`)** and **decorate request (`header_action`)** on `allow` rules, including the header-overwrite caution.
- **Rate limiting keyed on exemption cookie or token** (`recaptcha-ca-e`, `X-Recaptcha-Token`, `recaptcha-ca-t`) and combined allow / challenge / deny rule ordering.
- **Request logging**: inspecting `enforcedSecurityPolicy`, `configuredAction`, `outcome`, and reCAPTCHA token score fields in Cloud Logging.

## Safety and Cost Notice

- **Zero billable resources by default**: Every `enable_*` variable in `variables.tf` defaults to `false`. Running `terraform plan` or `terraform apply` with defaults creates **zero** Google Cloud resources.
- **Dry-run CLI script**: `cli-walkthrough.sh` defaults to `EXECUTE=0` and prints official `gcloud` commands without contacting Google Cloud.
- **No load balancer created**: This lab does not create a load balancer or backend service. Attaching the policy to an existing backend service stays behind `enable_backend_attachment = false`.
- **Pricing**: Prices vary by tier and region. Cloud Armor security policies, rules, and evaluated requests, as well as reCAPTCHA assessments beyond free tiers, can incur charges. Always check the official Cloud Armor and reCAPTCHA pricing pages before opting in to create any resource.
- **Placeholder values only**: All project IDs, domains, site keys, IP addresses (`198.51.100.42`, RFC 5737), and log entries in this lab are fictional examples.

## Files in This Lab

- `versions.tf` — Terraform and `hashicorp/google` provider constraints.
- `variables.tf` — All inputs and safe-by-default `enable_*` opt-in flags.
- `main.tf` — `google_recaptcha_enterprise_key` (`waf_settings`) and `google_compute_security_policy` (`recaptcha_options_config`, `expr_options.recaptcha_options`, `redirect_options`, `header_action`, `rate_limit_options`).
- `outputs.tf` — Safety flag summary and optional resource links.
- `terraform.tfvars.example` — Template variable file with all flags set to `false`.
- `cli-walkthrough.sh` — Official `gcloud` command walkthrough (`EXECUTE=0` dry-run by default).
- `sample-armor-log.json` — Fictional, redacted Cloud Armor request log entry.
- `.gitignore` — Excludes Terraform state, `.terraform/`, and local variable files.

## Quick Local Validation (No Cloud Account Required)

```bash
terraform fmt -check
terraform init -backend=false
terraform validate
bash cli-walkthrough.sh
```

## Official Documentation Sources

All links below were verified as first-hop HTTP 200 official pages:

- [Cloud Armor Bot Management Overview](https://docs.cloud.google.com/armor/docs/bot-management)
- [Configure Cloud Armor Bot Management](https://docs.cloud.google.com/armor/docs/configure-bot-management)
- [Google Cloud Armor Overview](https://docs.cloud.google.com/armor/docs/cloud-armor-overview)
- [Cloud Armor Security Policy Overview](https://docs.cloud.google.com/armor/docs/security-policy-overview)
- [Cloud Armor Request Logging](https://docs.cloud.google.com/armor/docs/request-logging)
- [Google Cloud Armor Pricing](https://cloud.google.com/armor/pricing)
- [reCAPTCHA Overview](https://docs.cloud.google.com/recaptcha/docs/overview)
- [reCAPTCHA for WAF Overview](https://docs.cloud.google.com/recaptcha/docs/waf-overview)
- [Implement reCAPTCHA for Cloud Armor](https://docs.cloud.google.com/recaptcha/docs/implement-waf-ca)
- [Create reCAPTCHA Keys for Websites](https://docs.cloud.google.com/recaptcha/docs/create-key-website)
- [reCAPTCHA Product & Pricing](https://cloud.google.com/security/products/recaptcha)
- [gcloud compute security-policies create](https://docs.cloud.google.com/sdk/gcloud/reference/compute/security-policies/create)
- [gcloud compute security-policies update](https://docs.cloud.google.com/sdk/gcloud/reference/compute/security-policies/update)
- [gcloud compute security-policies rules create](https://docs.cloud.google.com/sdk/gcloud/reference/compute/security-policies/rules/create)
- [gcloud recaptcha keys create](https://docs.cloud.google.com/sdk/gcloud/reference/recaptcha/keys/create)
- [Terraform google_compute_security_policy](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/compute_security_policy)
- [Terraform google_recaptcha_enterprise_key](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/recaptcha_enterprise_key)
- [Terraform google_compute_backend_service](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/compute_backend_service)
