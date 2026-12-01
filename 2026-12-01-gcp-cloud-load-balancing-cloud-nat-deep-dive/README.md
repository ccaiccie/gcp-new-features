# GCP Cloud Load Balancing & Cloud NAT Safe-by-Default Terraform Lab

This lab accompanies the Network Technician deep dive on **Google Cloud Load Balancing and Cloud NAT**.

## Safe-by-Default Cost Guardrails

Both feature flags default to `false` in `variables.tf`:

- `enable_load_balancer = false`
- `enable_cloud_nat = false`

A default `terraform apply` creates **zero** billable forwarding rules, load balancers, Cloud Routers, Cloud NAT gateways, or external IP addresses. You do **not** need to provision paid resources to study the HCL structure or run a dry-run walkthrough.

### What Bills If You Opt In

Per official Google Cloud pricing pages:
- **Cloud Load Balancing** (`https://cloud.google.com/load-balancing/pricing`): Forwarding rules bill continuously (first 5 rules at `$0.025/hr`, each additional rule at `$0.01/hr`), plus per-GiB inbound/outbound data processing (e.g., `$0.008/GiB` in US regions).
- **Cloud NAT** (`https://cloud.google.com/nat/pricing`): Public NAT bills per gateway hour (up to 32 VMs at `$0.0014 * VM count/hr`, capped at `$0.044/hr` for more than 32 VMs), `$0.045/GiB` processed data, `$0.005/hr` per external IP address used by the NAT gateway, plus standard internet egress.

## Architecture Covered

1. **Internal Passthrough Network Load Balancer Skeleton** (`enable_load_balancer = true`)
   - `google_compute_firewall` allowing TCP/80 probes from the official IPv4 probe range `35.191.0.0/16`
   - `google_compute_region_health_check` (TCP port 80, 5s interval, 5s timeout, healthy/unhealthy thresholds = 2, health check logging enabled)
   - `google_compute_region_backend_service` (`load_balancing_scheme = "INTERNAL"`, `protocol = "TCP"`)
   - `google_compute_forwarding_rule` (`load_balancing_scheme = "INTERNAL"`, TCP port 80)

2. **Cloud Router + Cloud NAT Skeleton** (`enable_cloud_nat = true`)
   - `google_compute_router` (regional control plane for Cloud NAT; no BGP peers required for Public NAT)
   - `google_compute_address` (manual regional external static IPv4 address with `create_before_destroy = true`)
   - `google_compute_router_nat` (`nat_ip_allocate_option = "MANUAL_ONLY"`, `LIST_OF_SUBNETWORKS` with `ALL_IP_RANGES`, dynamic port allocation enabled, and Cloud Logging enabled with `filter = "ALL"`)

## Safe Walkthrough Commands

```bash
# 1. Inspect formatting and validate configuration
terraform fmt -check
terraform init -backend=false
terraform validate

# 2. Dry-run plan with safe defaults (creates 0 resources)
terraform plan
```

## Opt-In Deployment (Billable — Tear Down Same Day)

```bash
cp terraform.tfvars.example terraform.tfvars
# Edit terraform.tfvars: set your real project_id and flip enable_load_balancer or enable_cloud_nat to true
terraform init
terraform plan
terraform apply
```

## Destroy & Cleanup Guidance

If you enabled either flag and applied real resources, **destroy everything the same day** so forwarding rules, Cloud NAT gateways, and static external IP addresses do not keep billing:

```bash
terraform destroy
```

Verify in Google Cloud Console (or via `gcloud`) that no forwarding rules, backend services, Cloud NAT gateways, Cloud Routers, or reserved external IP addresses remain in your project.

## Official Documentation References

- Cloud Load Balancing Overview: https://cloud.google.com/load-balancing/docs/load-balancing-overview
- Cloud NAT Overview: https://cloud.google.com/nat/docs/overview
- Cloud Load Balancing Pricing: https://cloud.google.com/load-balancing/pricing
- Cloud NAT Pricing: https://cloud.google.com/nat/pricing
- Terraform Google Provider (`google_compute_forwarding_rule`, `google_compute_region_backend_service`, `google_compute_region_health_check`, `google_compute_router`, `google_compute_router_nat`): https://registry.terraform.io/providers/hashicorp/google/latest/docs
