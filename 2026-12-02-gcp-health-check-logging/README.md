# Cloud Load Balancing Health Check Logging — Safe-by-Default Lab

> **Cost and Safety Warning:** Do **not** point this lab at a production load balancer or modify production health checks. Every `enable_*` variable in Terraform defaults to `false`, and `cli-walkthrough.sh` defaults to `EXECUTE=0` (dry-run only). Running `terraform apply` with default values creates **zero** resources and incurs **zero** billable charges.

## What This Lab Covers

This companion lab demonstrates the officially documented Terraform and `gcloud` CLI workflows for Google Cloud Load Balancing health check logging:

- Creating a global HTTP health check (`google_compute_health_check`) or regional TCP health check (`google_compute_region_health_check`) with `log_config { enable = ... }`.
- Enabling logging on a new health check (`--enable-logging`), enabling logging on an existing health check (`update ... --enable-logging`), and disabling logging (`update ... --no-enable-logging`).
- Querying health check transition logs in Cloud Logging using the documented `logName` and `jsonPayload.healthCheckProbeResult` filters.

> Note: Per the official Google Cloud documentation, health check logs are generated for **endpoint health transitions only**, and legacy health checks and target pools are not supported.

## Files

| File | Purpose |
| --- | --- |
| `versions.tf` | Terraform >= 1.5 and `hashicorp/google` provider configuration |
| `variables.tf` | All `enable_*` opt-in flags (all default to `false`) and probe parameters |
| `main.tf` | Optional global HTTP and regional TCP health check resources |
| `outputs.tf` | Self-links (null when disabled) and the base Logs Explorer filter |
| `terraform.tfvars.example` | Safe template for a non-production sandbox project |
| `cli-walkthrough.sh` | Dry-run-by-default (`EXECUTE=0`) `gcloud` create, update, read, and cleanup script |
| `.gitignore` | Excludes Terraform state, local `.tfvars`, keys, and VM files |

## Validate Safely (Zero Cloud Changes)

```bash
terraform fmt -check
terraform init -backend=false
terraform validate
```

Run the CLI walkthrough in dry-run mode (prints commands without executing them):

```bash
bash cli-walkthrough.sh
```

## Optional Sandbox Opt-In

Only in a dedicated non-production sandbox project where you have permission to create and delete Compute Engine health checks:

1. Copy `terraform.tfvars.example` to `terraform.tfvars` and set your sandbox `project_id`.
2. Flip `enable_global_health_check = true` and/or `enable_regional_health_check = true`, and set `enable_health_check_logging = true`.
3. Run `terraform plan` to review changes before `terraform apply`.
4. Run `terraform destroy` when done to remove the lab health checks.

To run the `gcloud` walkthrough against a sandbox project:

```bash
PROJECT_ID="your-nonprod-sandbox-project" EXECUTE=1 bash cli-walkthrough.sh
```

## Official Google Cloud Documentation

- Health check logging information: https://docs.cloud.google.com/load-balancing/docs/health-check-logging
- Health checks overview: https://docs.cloud.google.com/load-balancing/docs/health-check-concepts
- Use health checks: https://docs.cloud.google.com/load-balancing/docs/health-checks
- `gcloud compute health-checks`: https://docs.cloud.google.com/sdk/gcloud/reference/compute/health-checks
- `gcloud compute health-checks create`: https://docs.cloud.google.com/sdk/gcloud/reference/compute/health-checks/create
- `gcloud compute health-checks update`: https://docs.cloud.google.com/sdk/gcloud/reference/compute/health-checks/update
