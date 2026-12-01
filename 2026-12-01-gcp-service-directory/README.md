# Google Cloud Service Directory Safe-by-Default Lab

This lab accompanies the **Network Technician** YouTube lecture on **Google Cloud Service Directory** (`namespaces`, `services`, `endpoints`, registration, and Cloud DNS Service Directory private zone lookup).

Intended public repository path: `ccaiccie/gcp-new-features/2026-12-01-gcp-service-directory`

## Cost and Safety Warning

- **Do not attach this lab to a production Google Cloud project or expose a production namespace.**
- **All `enable_*` flags default to `false`**, so running `terraform plan` or `terraform apply` with default variables creates **zero billable resources**.
- **`cli-walkthrough.sh` defaults to `EXECUTE=0`** (dry-run mode), printing the official `gcloud` commands without modifying any cloud resources.
- Per the official Google Cloud docs, attaching a Cloud DNS Service Directory private zone to a namespace makes every service in that namespace visible over DNS to all authorized VPC networks; DNS does not enforce IAM access control.

## Files

- `versions.tf` — Terraform and Google / Google-Beta provider constraints.
- `variables.tf` — Project, region, naming, endpoint, DNS zone, and safe-by-default `enable_*` flags.
- `main.tf` — Opt-in API enablement, Service Directory namespace, service, endpoints, and optional Cloud DNS Service Directory private zone.
- `outputs.tf` — Safe conditional outputs for created resource IDs and expected DNS query names.
- `terraform.tfvars.example` — Safe example variable file (all flags `false`).
- `cli-walkthrough.sh` — Safe-by-default (`EXECUTE=0`) `gcloud` walkthrough matching the official Google Cloud docs.
- `.gitignore` — Excludes Terraform state, local `.terraform` cache, variable files with project values, keys, and VM images.

## Quick Verification (Zero Cloud Changes)

```bash
terraform fmt -check
terraform init -backend=false
terraform validate
bash cli-walkthrough.sh
```

## Opt-In Deployment (Sandbox Project Only)

1. Copy `terraform.tfvars.example` to `terraform.tfvars` and set a **non-production sandbox** `project_id`, `location`, and (if enabling DNS) `vpc_network_self_link`.
2. Flip only the `enable_*` flags you want to test (for example, `enable_apis = true`, `enable_namespace = true`, `enable_service = true`, `enable_endpoints = true`, and optionally `enable_dns_zone = true`).
3. Run `terraform init`, `terraform plan`, and `terraform apply`.
4. When finished, run `terraform destroy` to clean up all lab resources.

## Official Google Cloud Documentation

- Service Directory overview: https://docs.cloud.google.com/service-directory/docs/overview
- Resources: https://docs.cloud.google.com/service-directory/docs/resources
- APIs and reference: https://docs.cloud.google.com/service-directory/docs/apis
- REST Resource `projects.locations.namespaces`: https://docs.cloud.google.com/service-directory/docs/reference/rest/v1/projects.locations.namespaces
- Configure Service Directory: https://docs.cloud.google.com/service-directory/docs/configuring-service-directory
- Configure a DNS zone: https://docs.cloud.google.com/service-directory/docs/configuring-service-directory-zone
- Query using DNS: https://docs.cloud.google.com/service-directory/docs/query-dns
- Quotas and limits: https://docs.cloud.google.com/service-directory/quotas
