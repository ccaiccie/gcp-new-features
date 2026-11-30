# Google Cloud Alias IP Ranges — Safe-by-Default Lab

This lab demonstrates how to define a custom-mode Google Cloud VPC subnetwork with a secondary IPv4 range and assign **alias IP ranges** to a Compute Engine VM network interface (`nic0`) using both **Terraform** and **`gcloud`**.

> **Cost & Safety Warning:** All `enable_*` flags in Terraform default to `false`, and `cli-walkthrough.sh` defaults to `EXECUTE=0` (dry-run). Running `terraform apply` or `./cli-walkthrough.sh` with defaults creates **zero billable resources**. If you opt in by setting `enable_vm = true` or `EXECUTE=1`, standard Google Cloud Compute Engine VM and VPC network charges apply—always destroy the lab when finished (`terraform destroy` or the cleanup commands in `cli-walkthrough.sh`).

## Files Included

| File | Purpose |
| --- | --- |
| `versions.tf` | Terraform and `hashicorp/google` provider version constraints |
| `variables.tf` | Configurable inputs with `enable_network`, `enable_vm`, and `enable_external_ip` all defaulting to `false` |
| `main.tf` | `google_compute_network`, `google_compute_subnetwork` (`secondary_ip_range`), and `google_compute_instance` (`alias_ip_range`) |
| `outputs.tf` | Safety summary plus network, subnet, primary IP, and alias IP outputs |
| `terraform.tfvars.example` | Safe starter variable file |
| `cli-walkthrough.sh` | Dry-run-by-default (`EXECUTE=0`) `gcloud` walkthrough including verification and cleanup |
| `.gitignore` | Prevents committing Terraform state, secrets, keys, or VM images |

## Quick Start (Zero-Cost Validation)

```bash
terraform fmt -check
terraform init -backend=false
terraform validate
```

## Optional Deployment (Creates Billable Compute Engine Resources)

1. Copy `terraform.tfvars.example` to `terraform.tfvars` and set your `project_id`.
2. Set `enable_network = true` and `enable_vm = true` in `terraform.tfvars` (leave `enable_external_ip = false` to avoid external IP charges).
3. Run `terraform init`, `terraform plan`, and `terraform apply`.
4. Verify the assigned alias IP ranges with `terraform output vm_alias_ip_ranges` or `gcloud compute instances describe`.
5. Run `terraform destroy` when finished.

## Safe `gcloud` Walkthrough

```bash
# Dry-run (prints commands only, creates nothing):
bash ./cli-walkthrough.sh

# Opt-in live execution (creates billable VM, then cleans up):
EXECUTE=1 PROJECT_ID="your-gcp-project-id" bash ./cli-walkthrough.sh
```

## Official Documentation Sources

- Google Cloud VPC Alias IP Ranges Overview: https://cloud.google.com/vpc/docs/alias-ip
- Configure Alias IP Ranges: https://cloud.google.com/vpc/docs/configure-alias-ip-ranges
- Google Cloud VPC Quotas and Limits: https://cloud.google.com/vpc/docs/quota
- Terraform `google_compute_subnetwork`: https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/compute_subnetwork
- Terraform `google_compute_instance`: https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/compute_instance
