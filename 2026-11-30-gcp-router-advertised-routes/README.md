# Google Cloud Router Custom Advertised Routes Lab

Safe-by-default Terraform and `gcloud` CLI lab accompanying the **Network Technician** lesson on **Google Cloud Router Custom Advertised Routes: IP Ranges, Priorities & Safe Terraform Lab**.

## Safety & Cost Notice

- Both `enable_network` and `enable_router` default to **`false`**.
- Running `terraform plan` or `terraform apply` with defaults creates **zero** billable Google Cloud resources (no VPCs, no Cloud Routers, no Interconnect VLAN attachments, and no HA VPN tunnels).
- `cli-walkthrough.sh` defaults to **`EXECUTE=0`** (dry-run mode) and only prints commands unless you explicitly opt in with `EXECUTE=1`.
- If you opt in (`enable_network = true`, `enable_router = true`), run `terraform destroy` when finished to keep your lab project clean.

## What You Will Practice

1. **Default vs. Custom Advertisement Modes**: Comparing `DEFAULT` (automatic VPC primary/secondary subnet advertisement scoped by regional or global dynamic routing mode) against `CUSTOM` (`ALL_SUBNETS` + custom CIDRs, or custom CIDRs only).
2. **Advertised Route Priorities (MED)**: Using `advertised_route_priority` (0–65535, lower wins, default 100, recommended 0–200 for regional preference) on BGP peers for active/active or active/passive traffic steering.
3. **Safe Verification**: Validating Terraform configuration locally (`terraform fmt`, `terraform init -backend=false`, `terraform validate`) and reviewing `gcloud compute routers` commands in dry-run mode.

## Files in This Lab

- `versions.tf` — Terraform and `hashicorp/google` provider constraints.
- `variables.tf` — Safe-by-default feature flags (`enable_network`, `enable_router`) and custom range inputs.
- `main.tf` — Gated `google_compute_network` and `google_compute_router` resources plus a commented `google_compute_router_peer` priority override reference.
- `outputs.tf` — Safety status and configured advertisement outputs.
- `terraform.tfvars.example` — Sample variable file.
- `cli-walkthrough.sh` — Dry-run-by-default (`EXECUTE=0`) `gcloud compute routers` walkthrough.

## Quick Local Validation (Zero Cloud Cost)

```bash
terraform fmt -check
terraform init -backend=false
terraform validate
```

To inspect the CLI commands safely without executing anything:

```bash
bash ./cli-walkthrough.sh
```

## Official Sources

- Advertise custom IP ranges: https://cloud.google.com/network-connectivity/docs/router/how-to/advertising-custom-ip
- Cloud Router overview: https://cloud.google.com/network-connectivity/docs/router/concepts/overview
- Cloud Router quotas and limits: https://cloud.google.com/network-connectivity/docs/router/quotas
- Cloud VPN (HA VPN) overview: https://cloud.google.com/network-connectivity/docs/vpn/concepts/overview
- Cloud Interconnect overview: https://cloud.google.com/network-connectivity/docs/interconnect/concepts/overview
- Terraform `google_compute_router`: https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/compute_router
- Terraform `google_compute_router_peer`: https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/compute_router_peer
