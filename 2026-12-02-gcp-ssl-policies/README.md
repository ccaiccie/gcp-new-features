# Google Cloud SSL Policies for Cloud Load Balancing — Safe-by-Default Lab

This lab demonstrates how to plan, validate, and inspect Google Cloud SSL policies for Cloud Load Balancing using Terraform and the `gcloud` CLI, strictly following the official Google Cloud documentation.

## Cost and Safety Warning

- **Zero billable resources by default:** Every `enable_*` variable in `variables.tf` defaults to `false`, so `terraform plan` and `terraform apply` create **zero** resources unless you explicitly opt in.
- **Dry-run CLI by default:** `cli-walkthrough.sh` defaults to `EXECUTE=0`, printing each `gcloud compute ssl-policies` command without running it.
- **No load balancers created:** This lab intentionally does **not** create load balancers, target HTTPS proxies, target SSL proxies, SSL certificates, or forwarding rules.
- **GA features only:** Preview cross-project SSL policy referencing is excluded from this lab.

## What This Lab Covers

- Global SSL policies (`google_compute_ssl_policy`):
  - `RESTRICTED` profile with minimum TLS `1.2`
  - `RESTRICTED` profile with minimum TLS `1.3` (per the official docs, setting minimum TLS to `1.3` requires `RESTRICTED`)
  - `FIPS_202205` profile with minimum TLS `1.2` (per the official docs, `FIPS_202205` requires minimum TLS `1.2`)
  - `CUSTOM` profile selecting specific ECDHE AES-GCM cipher suites for TLS 1.2 and earlier
- Regional SSL policy (`google_compute_region_ssl_policy`):
  - `MODERN` profile with minimum TLS `1.2`
- `gcloud compute ssl-policies` lifecycle commands (`list-available-features`, `create`, `list`, `describe`, `delete`)

## Files

- `versions.tf` — Terraform and `hashicorp/google` provider requirements
- `variables.tf` — Project, region, prefix, and `enable_*` opt-in flags (all `false` by default)
- `main.tf` — Optional global and regional SSL policy resources
- `outputs.tf` — Safety summary and optional policy self-links
- `terraform.tfvars.example` — Example variable file with all flags set to `false`
- `cli-walkthrough.sh` — Dry-run `gcloud` CLI walkthrough (`EXECUTE=0` by default)
- `.gitignore` — Excludes Terraform state, credentials, and VM images

## Quick Start (Zero-Resource Validation)

```bash
terraform fmt -check
terraform init -backend=false
terraform validate
```

To review the CLI commands without executing them:

```bash
bash cli-walkthrough.sh
```

## Optional Opt-In Usage

If you want to create one or more SSL policies in your own Google Cloud project:

1. Copy `terraform.tfvars.example` to `terraform.tfvars` (gitignored).
2. Set `project_id` to your Google Cloud project ID and flip only the `enable_*` flags you want to test to `true`.
3. Run `terraform init` and `terraform plan`, verify the planned changes, then run `terraform apply`.
4. When finished, run `terraform destroy` to clean up.

For the CLI walkthrough, run:

```bash
EXECUTE=1 PROJECT_ID="your-project-id" REGION="us-central1" bash cli-walkthrough.sh
```

Note: Per the official documentation, an SSL policy can only be deleted when no target HTTPS proxy or target SSL proxy references it.

## Official Google Cloud Documentation

- SSL policies overview: https://docs.cloud.google.com/load-balancing/docs/ssl-policies-concepts
- Use SSL policies: https://docs.cloud.google.com/load-balancing/docs/use-ssl-policies
- SSL certificates: https://docs.cloud.google.com/load-balancing/docs/ssl-certificates
- External Application Load Balancers (SSL policies): https://docs.cloud.google.com/load-balancing/docs/https#ssl_policies
- Application Load Balancers: https://docs.cloud.google.com/load-balancing/docs/https
- `gcloud compute ssl-policies`: https://docs.cloud.google.com/sdk/gcloud/reference/compute/ssl-policies
- `gcloud compute ssl-policies create`: https://docs.cloud.google.com/sdk/gcloud/reference/compute/ssl-policies/create
- `gcloud compute ssl-policies list`: https://docs.cloud.google.com/sdk/gcloud/reference/compute/ssl-policies/list
- `gcloud compute ssl-policies describe`: https://docs.cloud.google.com/sdk/gcloud/reference/compute/ssl-policies/describe
- `gcloud compute ssl-policies delete`: https://docs.cloud.google.com/sdk/gcloud/reference/compute/ssl-policies/delete
