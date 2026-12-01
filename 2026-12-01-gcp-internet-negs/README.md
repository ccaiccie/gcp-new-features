# Google Cloud Internet Network Endpoint Groups (Internet NEGs) — Safe-by-Default Lab

> **Cost & Safety Warning:** Do **not** point this lab at a production load balancer or a production external internet backend, and do **not** send production client traffic through a test Internet NEG. Every `enable_*` variable in Terraform defaults to `false`, and `cli-walkthrough.sh` defaults to `EXECUTE=0` (dry-run), so nothing is created or billed unless you explicitly opt in.

## Overview

This lab demonstrates how to plan, validate, and optionally deploy Google Cloud **Internet Network Endpoint Groups (Internet NEGs)** using Terraform and the `gcloud` CLI, strictly following the official Google Cloud documentation:

- [Internet network endpoint groups overview](https://docs.cloud.google.com/load-balancing/docs/negs/internet-neg-concepts)
- [Set up a classic Application Load Balancer with an external backend](https://docs.cloud.google.com/load-balancing/docs/https/setting-up-https-external-backend-internet-neg)
- [Network endpoint groups overview](https://docs.cloud.google.com/load-balancing/docs/negs)

## Architecture Summary (Per Official Docs)

- **Global Internet NEG (`INTERNET_FQDN_PORT` or `INTERNET_IP_PORT`)**:
  - Powered by Google Front End (GFE) infrastructure on the **Premium** Network Service Tier.
  - Supports **1 endpoint per NEG** and **1 internet NEG per backend service**.
  - **No health checks** on GFE-based global internet NEGs; unreachable backends or unresolvable FQDNs return `HTTP 502 (Bad Gateway)`.
  - For `INTERNET_FQDN_PORT`, GFE validates the backend's public CA SSL certificate and sends SNI; for `INTERNET_IP_PORT`, certificate validation and SNI are not performed.
  - External backends must allowlist Google's egress IP ranges from the `_cloud-eoips.googleusercontent.com` DNS TXT record.
- **Regional Internet NEG (`INTERNET_FQDN_PORT` or `INTERNET_IP_PORT`)**:
  - Powered by managed Envoy proxies requiring a proxy-only subnet.
  - Supports up to **256 endpoints per NEG** and up to **50 internet NEGs per backend service**.
  - Supports optional **distributed Envoy health checks** (no gRPC or PROXY protocol v1) and Cloud NAT (`ENDPOINT_TYPE_MANAGED_PROXY_LB`) for egress IP control.
  - Does not validate backend TLS certificates by default (use Backend Authenticated TLS if required).

## Files in This Lab

| File | Purpose |
| --- | --- |
| `versions.tf` | Terraform and `hashicorp/google` provider version constraints |
| `variables.tf` | Input variables — all `enable_*` flags default to `false` |
| `main.tf` | Global Internet NEG, optional Classic/Global External ALB backend service & frontend, and optional Regional Internet NEG |
| `outputs.tf` | Safe outputs showing planned/created resource names and egress allowlist reminder |
| `terraform.tfvars.example` | Example variable values (all `enable_*` flags set to `false`) |
| `cli-walkthrough.sh` | Safe-by-default `gcloud` CLI walkthrough (`EXECUTE=0` prints commands without executing) |
| `.gitignore` | Ignores `.terraform/`, state files, variable overrides, keys, and VM artifacts |

## Quickstart (Zero-Cost Validation)

```bash
cd lab
terraform fmt -check
terraform init -backend=false
terraform validate
```

To inspect the CLI commands without making any API calls:

```bash
bash cli-walkthrough.sh
```

## Optional Opt-In Deployment (Sandbox Project Only)

1. Copy `terraform.tfvars.example` to `terraform.tfvars` and set your **non-production** `project_id` and test `external_backend_fqdn`.
2. Flip only the `enable_*` flags you want to test (e.g., `enable_global_internet_neg = true`).
3. Run `terraform plan` and review every billable resource before `terraform apply`.
4. Always run `terraform destroy` when finished testing.

## Required IAM Roles (Per Official Docs)

- `roles/compute.networkAdmin` (Create and modify load balancer components)
- `roles/compute.instanceAdmin` (Create and modify NEGs)
