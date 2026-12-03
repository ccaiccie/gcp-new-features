# Google Cloud Serverless NEGs — Safe-by-Default Lab

This lab demonstrates how a network technician plans, validates, and structures a **Google Cloud Serverless Network Endpoint Group (Serverless NEG)** behind a **Global External Application Load Balancer** using Terraform and the `gcloud` CLI, strictly following the official Google Cloud documentation.

## Cost and Safety Warning

- **Zero billable resources by default:** Every `enable_*` variable in `variables.tf` defaults to `false`. Running `terraform init -backend=false`, `terraform validate`, or `terraform plan` creates **zero** Google Cloud resources.
- **Dry-run CLI by default:** `cli-walkthrough.sh` defaults to `EXECUTE=0` and only prints the documented `gcloud` commands.
- Do **not** set `enable_* = true` or `EXECUTE=1` unless you intentionally opt in to creating billable resources (global forwarding rules, static external IPv4 addresses, Cloud Run services, SSL certificates, or Cloud CDN egress) in your own sandbox project.

## What This Lab Covers

- **Serverless NEG (`network_endpoint_type = "SERVERLESS"`):** Regional object pointing to a Cloud Run service (or an optional URL mask such as `app.example.com/<service>`) in the same project and region.
- **Multi-Region Option:** Optional second regional serverless NEG attached to the same global backend service, with optional **outlier detection** (`consecutive_gateway_failure`) for automated regional failover because traditional health checks are not supported on serverless NEGs.
- **Backend Service Constraints:** Omits unsupported settings (`timeout_sec`, `balancing_mode`, and `health_checks`) as required by the official docs, and demonstrates optional custom request headers (`X-Client-Region`, `X-Client-City`) and Cloud CDN.
- **Frontend Chain:** Global static external IPv4 address, Google-managed SSL certificate, URL map, target HTTPS proxy, and global forwarding rule on port 443.

## Quick Validation (Zero Cloud Cost)

```bash
cd lab
terraform fmt -check
terraform init -backend=false
terraform validate
```

To review the documented `gcloud` CLI commands without executing them:

```bash
bash cli-walkthrough.sh
```

## Optional Opt-In Deployment

If you choose to deploy into your own sandbox Google Cloud project:

1. Copy `terraform.tfvars.example` to `terraform.tfvars` (ignored by `.gitignore`).
2. Set `project_id`, `cloud_run_service_name`, and `domain_name` for an existing Cloud Run service in `primary_region`.
3. Flip only the `enable_*` flags you want to test, run `terraform plan` to inspect every resource, and apply only if you accept the associated Google Cloud billing.
4. Tear down with `terraform destroy` immediately after testing.

## Official Google Cloud Documentation

- Serverless NEG concepts: https://docs.cloud.google.com/load-balancing/docs/negs/serverless-neg-concepts
- Network endpoint groups overview: https://docs.cloud.google.com/load-balancing/docs/negs
- Set up an external Application Load Balancer with a serverless backend: https://docs.cloud.google.com/load-balancing/docs/https/setting-up-https-serverless
- External Application Load Balancer overview: https://docs.cloud.google.com/load-balancing/docs/https
- Backend services: https://docs.cloud.google.com/load-balancing/docs/backend-service
- URL maps: https://docs.cloud.google.com/load-balancing/docs/url-map
- SSL certificates: https://docs.cloud.google.com/load-balancing/docs/ssl-certificates
- Custom request headers: https://docs.cloud.google.com/load-balancing/docs/https/custom-headers
- Load balancing quotas: https://docs.cloud.google.com/load-balancing/docs/quotas
- Cloud Run multi-region: https://docs.cloud.google.com/run/docs/multiple-regions
- Internet NEG concepts (contrast): https://docs.cloud.google.com/load-balancing/docs/negs/internet-neg-concepts
