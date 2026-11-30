# Google Cloud VPC Internal Ranges — Safe-by-Default Terraform & CLI Lab

Companion lab for the Network Technician lesson on **Google Cloud Internal Ranges** (`ccaiccie/gcp-new-features/2026-11-30-gcp-internal-ranges`).

## Safety & Cost Notice

- **Safe by default:** Every `enable_*` flag in `variables.tf` defaults to `false`. Running `terraform plan` or `terraform apply` with defaults creates **zero VPC networks and zero internal ranges**.
- **CLI dry-run by default:** `cli-walkthrough.sh` defaults to `EXECUTE=0` and prints the exact official `gcloud network-connectivity internal-ranges` commands without modifying your project.
- **Pricing & Quotas:** Review official [Google Cloud VPC Pricing](https://cloud.google.com/vpc/pricing) and [VPC Quotas and Limits](https://cloud.google.com/vpc/docs/quota) before opting in to create resources.

## Prerequisites

1. A Google Cloud sandbox project where you have the official **Compute Network Admin** (`roles/compute.networkAdmin`) permissions (plus permissions to enable APIs if needed).
2. The **Network Connectivity API** (`networkconnectivity.googleapis.com`) enabled in your project.
3. Terraform `>= 1.5.0` and Google Cloud CLI (`gcloud`) installed locally.

## Files in This Lab

| File | Purpose |
| --- | --- |
| `versions.tf` | Terraform and `hashicorp/google` provider constraints |
| `variables.tf` | Safe-by-default `enable_*` flags and CIDR/overlap parameters |
| `main.tf` | Opt-in custom-mode VPC and five `google_network_connectivity_internal_range` examples |
| `outputs.tf` | Safety status output plus allocated CIDRs when opted in |
| `terraform.tfvars.example` | Example variable file (copy to `terraform.tfvars` to opt in) |
| `cli-walkthrough.sh` | Dry-run-by-default `gcloud network-connectivity internal-ranges` script |
| `.gitignore` | Ignores local Terraform state, cache, and custom `.tfvars` files |

## Quick Start (Zero-Resource Verification)

```bash
terraform init
terraform validate
terraform plan
```

With default variables, `terraform plan` reports **0 to add, 0 to change, 0 to destroy**, and `safety_status` confirms that all `enable_*` flags are `false`.

## Opt-In Lab Run

1. Copy the example variables file:
   ```bash
   cp terraform.tfvars.example terraform.tfvars
   ```
2. Edit `terraform.tfvars`, set your `project_id`, and toggle `enable_vpc_network = true` along with any specific `enable_*_range = true` flags you want to test.
3. Review the plan and apply:
   ```bash
   terraform plan
   terraform apply
   ```
4. Tear down when finished:
   ```bash
   terraform destroy
   ```

## CLI Walkthrough (Dry-Run by Default)

```bash
bash ./cli-walkthrough.sh
```

To execute against your own sandbox project:

```bash
PROJECT_ID="your-gcp-project-id" VPC_NAME="nt-ipam-vpc" EXECUTE=1 bash ./cli-walkthrough.sh
```

## Official Documentation

- [Create and use internal ranges](https://cloud.google.com/vpc/docs/create-use-internal-ranges)
- [gcloud network-connectivity internal-ranges reference](https://cloud.google.com/sdk/gcloud/reference/network-connectivity/internal-ranges)
- [Terraform `google_network_connectivity_internal_range`](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/network_connectivity_internal_range)
- [VPC Pricing](https://cloud.google.com/vpc/pricing)
- [VPC Quotas and Limits](https://cloud.google.com/vpc/docs/quota)
