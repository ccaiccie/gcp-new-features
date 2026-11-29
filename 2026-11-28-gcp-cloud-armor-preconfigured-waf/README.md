# Google Cloud Armor Preconfigured WAF Rules — Practice Lab

A safe-by-default Terraform and `gcloud` practice lab for **Google Cloud Armor preconfigured WAF rules** using **OWASP ModSecurity Core Rule Set (CRS) 4.22**, `evaluatePreconfiguredWaf()`, sensitivity levels (`0`–`4`), signature opt-out/opt-in tuning, preview mode, and request field exclusions.

## Cost Warning

> **Important:** Cloud Armor security policies, rules, request processing, and related Cloud Load Balancing backend services **bill until they are deleted**, per the official [Google Cloud Armor Pricing](https://cloud.google.com/armor/pricing) page:
> - **Cloud Armor Standard (pay-as-you-go):**
>   - Security policies: `$0.006849315 / hour` (approx. `$5.00 / policy / month`)
>   - Rules: `$0.001369863 / hour` (approx. `$1.00 / rule / month`)
>   - Requests (global policies): `$0.75 / 1,000,000 requests` (regional policies: `$0.60 / 1,000,000 requests`)
> - **Cloud Armor Enterprise:** hourly subscription (`Paygo` at `$0.273972603 / hour` or `Annual` at `$4.109589041 / hour`) plus per-GiB data processing fees. Note that creating a hierarchical security policy in a project not enrolled in Cloud Armor Enterprise automatically enrolls that project in Cloud Armor Enterprise Paygo.
>
> **Safe by default:** Both `enable_security_policy` and `enable_backend_service` default to `false` in `variables.tf`. Running `terraform apply` with default values creates **zero billable resources**.

## Files in This Lab

- `versions.tf` — Terraform and `hashicorp/google` provider requirements
- `variables.tf` — Input variables with safe-by-default guards (`enable_security_policy = false`, `enable_backend_service = false`)
- `main.tf` — `google_compute_security_policy` with CRS 4.22 `evaluatePreconfiguredWaf()` rules (`sqli-v422-canary`, `sqli-v422-stable`, `xss-v422-stable`, `lfi-v422-stable`, `rce-v422-stable`), verbose logging, optional signature opt-outs, optional `preconfigured_waf_config` header exclusion, and optional `google_compute_backend_service`
- `outputs.tf` — Policy name, self link, and generated `evaluatePreconfiguredWaf` expression
- `terraform.tfvars.example` — Starter variable file (copy to `terraform.tfvars`; never commit `terraform.tfvars` or state files)
- `gcloud-walkthrough.sh` — Safe-by-default `gcloud` script (prints commands unless `RUN_LIVE=true`)

## Prerequisites

1. A Google Cloud sandbox project with billing enabled and the Compute Engine API (`compute.googleapis.com`) enabled.
2. [Terraform](https://developer.hashicorp.com/terraform/install) >= 1.5.0 and [Google Cloud CLI (`gcloud`)](https://cloud.google.com/sdk/docs/install).
3. Authenticated credentials:
   ```bash
   gcloud auth login
   gcloud auth application-default login
   gcloud config set project YOUR_SANDBOX_PROJECT_ID
   ```

## Step 1: Safe Default Plan (Zero Billable Resources)

```bash
cp terraform.tfvars.example terraform.tfvars
# Edit terraform.tfvars to set your project_id
terraform init
terraform plan
```

With the default flags (`enable_security_policy = false` and `enable_backend_service = false`), Terraform plans **0 to add, 0 to change, 0 to destroy** and prints the generated `evaluatePreconfiguredWaf` expression in outputs.

## Step 2: Deploy in Sandbox (Preview Mode, Sensitivity 1)

Set `enable_security_policy = true` in `terraform.tfvars` (keep `enable_preview_mode = true` and `waf_sensitivity = 1` per official Cloud Armor best practices), then apply:

```bash
terraform plan
terraform apply
```

### Verify the Policy and Rules

```bash
gcloud compute security-policies describe demo-preconfigured-waf-policy
```

Verify that:
- Priority `900` runs `sqli-v422-canary` in preview mode (`preview: true`).
- Priorities `1000`, `1100`, `1200`, and `1300` run `sqli-v422-stable`, `xss-v422-stable`, `lfi-v422-stable`, and `rce-v422-stable` at sensitivity `1` in preview mode.
- `logLevel` is `VERBOSE` so matched signature IDs appear in Cloud Logging under `jsonPayload.enforcedSecurityPolicy` and `jsonPayload.previewSecurityPolicy`.

## Step 3: Tune Noisy Signatures

After reviewing Cloud Logging for false positives, add any noisy CRS 4.22 signature IDs to `opt_out_sqli_rule_ids` in `terraform.tfvars` (matching the CRS 4.22 signature ID prefix `owasp-crs-v042200-...`), increase `waf_sensitivity` as needed, and re-apply:

```hcl
waf_sensitivity = 4
opt_out_sqli_rule_ids = [
  "owasp-crs-v042200-id942350-sqli",
  "owasp-crs-v042200-id942360-sqli"
]
```

Once preview logs look clean, set `enable_preview_mode = false` to enforce `deny(403)`.

## Optional: `gcloud` CLI Walkthrough

Inspect the equivalent CLI commands without making changes:

```bash
bash gcloud-walkthrough.sh
```

To run them live against your sandbox project:

```bash
PROJECT_ID=your-sandbox-project-id RUN_LIVE=true bash gcloud-walkthrough.sh
```

## Step 4: Destroy Everything (Stop All Billing)

If you deployed with Terraform:

```bash
terraform destroy
```

If you deployed with `gcloud`:

```bash
# Detach from any backend service first (if attached):
# gcloud compute backend-services update BACKEND_NAME --global --security-policy=""

gcloud compute security-policies delete demo-preconfigured-waf-policy --quiet
```

Verify zero leftover policies in your sandbox project:

```bash
gcloud compute security-policies list
```

## Official Sources

- [Google Cloud Armor Preconfigured WAF Rules Overview](https://docs.cloud.google.com/armor/docs/waf-rules)
- [Tune Cloud Armor Preconfigured WAF Rules](https://docs.cloud.google.com/armor/docs/rule-tuning)
- [Configure Preconfigured WAF Rules](https://docs.cloud.google.com/armor/docs/configure-waf)
- [Create Security Policy Rules](https://docs.cloud.google.com/armor/docs/create-security-policy-rules)
- [Google Cloud Armor Pricing](https://cloud.google.com/armor/pricing)
- [Google Cloud Armor Quotas and Limits](https://docs.cloud.google.com/armor/quotas)
- [Terraform `google_compute_security_policy` Resource](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/compute_security_policy)
