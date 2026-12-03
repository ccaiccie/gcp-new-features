# Cloud NAT Rules — Safe-by-Default Lab

This lab accompanies the Network Technician official-docs lecture on **Google Cloud NAT Rules** (source-based and destination-based rules for Public NAT, plus contrast with Private NAT source-based Preview support).

## Cost & Safety Guardrails

- **Zero billable resources by default:** Every `enable_*` variable in `variables.tf` defaults to `false`. Running `terraform apply` without overriding those flags creates **zero** Google Cloud resources and incurs **$0** cost.
- **Dry-run CLI script by default:** `cli-walkthrough.sh` defaults to `EXECUTE=0` and only prints the documented `gcloud` commands without executing them.
- **Opt-in warning:** If you later set `enable_vpc = true` and `enable_nat_gateway = true` (or run `EXECUTE=1 ./cli-walkthrough.sh`), Google Cloud bills for reserved external IP addresses, Cloud NAT gateway hourly charges, and data processing. Destroy the lab promptly when finished (`terraform destroy`).

## Lab Files

- `versions.tf` — Terraform and `hashicorp/google` provider constraints.
- `variables.tf` — Project, region, CIDRs, and `enable_*` safety flags (all `false` by default).
- `main.tf` — Optional VPC, subnet, Cloud Router, manual external IP addresses, and `google_compute_router_nat` configured with `MANUAL_ONLY`, EIM disabled (`enable_endpoint_independent_mapping = false`), and CEL-based `rules` blocks.
- `outputs.tf` — Non-sensitive outputs showing planned/created resource names and safety status.
- `terraform.tfvars.example` — Sample variable overrides (still safe-by-default).
- `cli-walkthrough.sh` — Official `gcloud compute routers nats rules` create, update (drain IP), list, describe, and delete commands (`EXECUTE=0` by default).
- `.gitignore` — Excludes Terraform state, `.terraform/`, local tfvars, keys, and logs.

## Quick Verification (No GCP Credentials or Billing Required)

```bash
terraform fmt -check
terraform init -backend=false
terraform validate
bash cli-walkthrough.sh
```

## Official Documentation References

- Cloud NAT overview: https://docs.cloud.google.com/nat/docs/overview
- Cloud NAT rules overview: https://docs.cloud.google.com/nat/docs/nat-rules-overview
- Set up and manage Cloud NAT rules: https://docs.cloud.google.com/nat/docs/using-nat-rules
- IP addresses and ports: https://docs.cloud.google.com/nat/docs/ports-and-addresses
- Private NAT (contrast only): https://docs.cloud.google.com/nat/docs/private-nat
- Logs and metrics: https://docs.cloud.google.com/nat/docs/monitoring
- Troubleshoot configuration: https://docs.cloud.google.com/nat/docs/troubleshooting
