# Google Cloud NAT Logging & Monitoring — Safe-by-Default Lab

Companion Terraform and `gcloud` CLI lab for the Network Technician lecture on **Cloud NAT Logging and Monitoring**.

> **COST AND SAFETY WARNING**
> - **Do not enable verbose (`ALL`) logging on a production NAT gateway from this lab.**
> - **Do not attach this lab to a production VPC.**
> - Every `enable_*` flag in `variables.tf` defaults to `false`, so `terraform plan` / `terraform apply` creates **zero billable resources** unless you explicitly opt in inside a dedicated non-production lab project.
> - `cli-walkthrough.sh` defaults to `EXECUTE=0` (dry-run only).

## What This Lab Covers

- Isolated lab VPC, subnet, Cloud Router, and Cloud NAT gateway (`google_compute_router_nat`) with `log_config` (`ERRORS_ONLY` default, `TRANSLATIONS_ONLY`, or `ALL`).
- Optional Cloud Logging log-based counter metric (`google_logging_metric`) tracking `jsonPayload.allocation_status="DROPPED"`.
- Optional Cloud Monitoring alert policy (`google_monitoring_alert_policy`) on `router.googleapis.com/nat/nat_allocation_failed`.
- Safe dry-run `gcloud` walkthrough (`cli-walkthrough.sh`) covering `nats describe`, `nats update`, `logging read`, `get-nat-ip-info`, and `--no-enable-logging`.

## Files

- `versions.tf` — Terraform and Google provider version constraints.
- `variables.tf` — All `enable_*` opt-in switches (default `false`) and validated `nat_log_filter`.
- `main.tf` — Isolated lab VPC, subnet, Cloud Router, Cloud NAT gateway, log-based metric, and Monitoring alert policy.
- `outputs.tf` — Dry-run status, Logs Explorer query, and `gcloud` read commands.
- `terraform.tfvars.example` — Template showing all opt-in flags set to `false`.
- `cli-walkthrough.sh` — Dry-run (`EXECUTE=0`) CLI walkthrough script.

## Quick Validation (Zero Cost, No Cloud Credentials Required)

```bash
terraform fmt -check
terraform init -backend=false
terraform validate
```

## Optional Non-Production Lab Run

1. Copy `terraform.tfvars.example` to `terraform.tfvars` and set a dedicated non-production `project_id`.
2. Flip only the `enable_*` flags you want to test (start with `nat_log_filter = "ERRORS_ONLY"`).
3. Run `terraform plan` to review exact changes before `terraform apply`.
4. Run `terraform destroy` as soon as you finish testing.

## Dry-Run CLI Walkthrough

```bash
bash cli-walkthrough.sh
```

To execute against your dedicated lab gateway only:

```bash
EXECUTE=1 PROJECT_ID="your-nonprod-lab-project-id" REGION="us-central1" bash cli-walkthrough.sh
```

## Official Google Cloud Documentation

- Cloud NAT Logs and Metrics: https://cloud.google.com/nat/docs/monitoring
- Cloud NAT Overview: https://cloud.google.com/nat/docs/overview
- Cloud NAT Troubleshoot Configuration: https://cloud.google.com/nat/docs/troubleshooting
- Cloud Logging Query Language: https://cloud.google.com/logging/docs/view/logging-query-language
