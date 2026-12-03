# GCP Network Connectivity Center — Safe-by-Default Terraform Lab

Companion practice lab for **GCP Network Connectivity Center Deep Dive: Hubs, Spokes, and Dynamic Routing**.

Intended repository path:
`ccaiccie/gcp-new-features/2026-12-01-gcp-network-connectivity-center-deep-dive`

## Cost & Safety Guardrail (Read First)

This lab is **safe by default**:

- `enable_hub = false`
- `enable_vpc_spoke = false`

Running `terraform init`, `terraform plan`, and even `terraform apply` with default values creates **zero** Google Cloud hubs, spokes, VPCs, Cloud Routers, VPN gateways, or VLAN attachments, and incurs **$0.00**.

You do **not** need to provision paid resources to follow the walkthrough. If you choose to flip `enable_hub = true` and `enable_vpc_spoke = true` in a sandbox project:

- **NCC Hub:** $0 (no charge) per official pricing (`https://cloud.google.com/network-connectivity/pricing`).
- **Active VPC Spoke:** **$0.10 per hour** while in the `ACTIVE` state.
- **Advanced Data Networking (ADN):** **$0.02 per GiB** for traffic originating from a VPC spoke through the hub.
- **Same-day cleanup rule:** Run `terraform destroy` the same day so no billable spokes or gateways are left running.

## Files Included

- `versions.tf` — Terraform and `hashicorp/google` provider constraints.
- `variables.tf` — Safe-by-default boolean switches (`enable_hub`, `enable_vpc_spoke`), immutable hub topology validation (`MESH`, `STAR`, `HYBRID_INSPECTION`), and optional export filter lists.
- `main.tf` — Skeleton for `google_network_connectivity_hub`, a custom-mode `google_compute_network` (`auto_create_subnetworks = false`), and `google_network_connectivity_spoke` (`linked_vpc_network`).
- `outputs.tf` — Confirms active vs. safe-default mode and prints resource IDs when enabled.
- `terraform.tfvars.example` — Starter variable file (never commit real credentials or state files).

## Zero-Cost Walkthrough Commands

```bash
cp terraform.tfvars.example terraform.tfvars
# Edit terraform.tfvars to set project_id, keeping enable_hub = false and enable_vpc_spoke = false

terraform init
terraform validate
terraform plan
```

Expected plan output with defaults:
`No changes. Your infrastructure matches the configuration.` (0 to add, 0 to change, 0 to destroy.)

## Optional Sandbox Provisioning & Verification

Only if you have a sandbox project with the Network Connectivity API (`networkconnectivity.googleapis.com`) and Compute Engine API (`compute.googleapis.com`) enabled:

```bash
# Preview what will be created before applying
terraform plan -var="enable_hub=true" -var="enable_vpc_spoke=true"

# Apply in your sandbox project
terraform apply -var="enable_hub=true" -var="enable_vpc_spoke=true"

# Inspect spoke status and hub route table with gcloud
gcloud network-connectivity spokes describe ncc-lab-vpc-spoke --global
gcloud network-connectivity hubs route-tables list --hub=ncc-lab-hub
```

## Destroy & Cleanup Guidance (Run the Same Day)

```bash
terraform destroy -var="enable_hub=true" -var="enable_vpc_spoke=true"
```

After destroy completes:
1. Verify no spokes remain active:
   ```bash
   gcloud network-connectivity spokes list --global
   gcloud network-connectivity hubs list
   ```
2. **Cool-down reminder:** Per official Google Cloud documentation, if you delete a VPC spoke and plan to attach that **same VPC network** to a **different** NCC hub, wait at least **10 minutes** before creating the new spoke.
3. Verify no `.terraform`, `*.tfstate`, or credential files are left in version control.

## Official References

- Network Connectivity Center overview: https://cloud.google.com/network-connectivity/docs/network-connectivity-center/concepts/overview
- VPC spokes overview: https://cloud.google.com/network-connectivity/docs/network-connectivity-center/concepts/vpc-spokes-overview
- Quotas and limits: https://cloud.google.com/network-connectivity/docs/network-connectivity-center/quotas
- Network Connectivity pricing: https://cloud.google.com/network-connectivity/pricing
- Terraform `google_network_connectivity_hub`: https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/network_connectivity_hub
- Terraform `google_network_connectivity_spoke`: https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/network_connectivity_spoke
