# GCP Policy-Based Routes Lab (Safe by Default)

This companion lab demonstrates Google Cloud VPC **policy-based routes** using Terraform and the `gcloud` CLI, strictly grounded in current official Google Cloud documentation.

## Safety & Cost Notice

- **Zero billable resources by default:** Every `enable_*` boolean flag in `variables.tf` defaults to `false`. Running `terraform apply` without changing variables creates **0** resources.
- **Dry-run CLI script:** `cli-walkthrough.sh` defaults to `EXECUTE=0`, printing every `gcloud` command without calling Google Cloud.
- **Opt-in only:** Only set `enable_* = true` or `EXECUTE=1` in your own lab project if you intentionally want to provision resources and accept any associated Google Cloud charges.

## What This Lab Covers

1. **Custom-mode VPC and subnets (`enable_vpc`)**: Workload subnet (`10.20.1.0/24`) with Private Google Access enabled and an appliance subnet (`10.20.2.0/24`).
2. **Dedicated internal IP reservation (`enable_ilb_placeholder_ip`)**: Reserves `10.20.2.10` as a dedicated internal IP (per official docs, policy-based routes do not support `SHARED_LOADBALANCER_VIP` and can reference an unused internal IP before the internal passthrough Network Load Balancer forwarding rule is created).
3. **Redirect policy-based route (`enable_pbr_ilb_redirect`)**: Priority `1000`, scoped to VMs with network tag `app-tier`, matching `IPv4`, `TCP`, source `10.20.1.0/24`, destination `198.51.100.0/24`, with `next_hop_ilb_ip = "10.20.2.10"`.
4. **Skip-other-policy-based-routes bypass (`enable_pbr_skip_bypass`)**: Priority `500` (higher priority), matching `private.googleapis.com` (`199.36.153.8/30`), with `next_hop_other_routes = "DEFAULT_ROUTING"`, following official best practices for Google APIs and services.

## Quick Start (Offline Validation)

```bash
terraform fmt -check
terraform init -backend=false
terraform validate
```

## Dry-Run CLI Walkthrough

```bash
bash cli-walkthrough.sh
```

To run against your own project (opt-in):

```bash
PROJECT_ID="your-lab-project" EXECUTE=1 bash cli-walkthrough.sh
```

## Key Operational Notes (Per Official Docs)

- **Prerequisites:** Enable the Network Connectivity API (`networkconnectivity.googleapis.com`) and grant `roles/compute.networkAdmin` (or equivalent custom permissions).
- **Immutability:** Policy-based routes cannot be updated in place; delete and recreate the route to modify it.
- **No port matching:** Classification criteria support source IP range, destination IP range, IP protocol (`ALL`, `TCP`, `UDP`), and IP version (`IPv4` or `IPv6`), not L4 ports.
- **Unique priorities:** Policy-based routes do not use longest-prefix matching. Assign unique priorities within a VPC network to avoid ambiguous selection.
- **No peering or NCC exchange:** Policy-based routes are not exchanged over VPC Network Peering or between Network Connectivity Center spokes and hubs.

## Official Sources

- Policy-based routes: https://docs.cloud.google.com/vpc/docs/policy-based-routes
- Use policy-based routes: https://docs.cloud.google.com/vpc/docs/use-policy-based-routes
- VPC routes overview: https://docs.cloud.google.com/vpc/docs/routes
- Static routes: https://docs.cloud.google.com/vpc/docs/static-routes
- Using routes: https://docs.cloud.google.com/vpc/docs/using-routes
- VPC networks overview: https://docs.cloud.google.com/vpc/docs/vpc
- VPC quotas and limits: https://docs.cloud.google.com/vpc/docs/quota
