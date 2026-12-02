# Google Cloud Interconnect VLAN Attachments — Safe-by-Default Lab

This lab demonstrates how to plan, validate, and optionally provision a **Dedicated Interconnect VLAN attachment** (`interconnectAttachment`) and its associated Cloud Router BGP session using Terraform and the `gcloud` CLI, strictly following the official Google Cloud documentation.

## Cost and Safety Warning

- **Do not point this lab at a production Dedicated Interconnect** or modify production VLAN attachments.
- **Billing for VLAN attachments starts when you create them and stops when you delete them.**
- **Safe by default:**
  - Every `enable_*` variable in Terraform defaults to `false`, so `terraform plan` and `terraform apply` create **zero billable resources** unless you explicitly opt in.
  - `cli-walkthrough.sh` defaults to `EXECUTE=0` (dry-run mode), printing commands without running them.

## Repository Location

Intended public repository path:
`https://github.com/ccaiccie/gcp-new-features/tree/main/2026-12-01-gcp-interconnect-vlan-attachments`

## Files

| File | Purpose |
| --- | --- |
| `versions.tf` | Terraform and Google provider version constraints |
| `variables.tf` | Input variables with validation matching official GCP limits (`1440/1460/1500/8896` MTU, VLAN `2-4093`, valid ASN) |
| `main.tf` | Safe-by-default VPC, Cloud Router, Dedicated VLAN attachment, router interface, and BGP peer resources |
| `outputs.tf` | Safety status, planned attachment summary, and allocated VLAN/BGP outputs |
| `terraform.tfvars.example` | Example non-production variable values |
| `cli-walkthrough.sh` | Dry-run-by-default (`EXECUTE=0`) `gcloud` CLI inspection, creation, and teardown script |
| `.gitignore` | Prevents committing Terraform state, secrets, keys, or local overrides |

## Quick Start (Zero-Cost Validation)

```bash
cd lab
terraform init -backend=false
terraform fmt -check
terraform validate
```

Run the CLI walkthrough in dry-run mode (prints commands only, makes no API calls):

```bash
bash cli-walkthrough.sh
```

## Optional Opt-In Deployment (Non-Production Only)

1. Copy `terraform.tfvars.example` to `terraform.tfvars`.
2. Set `project_id`, `region`, and a non-production `interconnect_self_link` that has already passed Google Cloud provisioning tests.
3. Flip `enable_vpc_and_router = true`, `enable_vlan_attachment = true`, and `enable_bgp_session = true` only when you are ready to incur VLAN attachment charges.
4. Run `terraform plan` and inspect the changes before `terraform apply`.
5. Run `terraform destroy` immediately after testing to stop billing.

## Official Google Cloud Documentation

- [Cloud Interconnect overview](https://docs.cloud.google.com/network-connectivity/docs/interconnect/concepts/overview)
- [Dedicated Interconnect overview](https://docs.cloud.google.com/network-connectivity/docs/interconnect/concepts/dedicated-overview)
- [Partner Interconnect overview](https://docs.cloud.google.com/network-connectivity/docs/interconnect/concepts/partner-overview)
- [Cloud Interconnect key terms](https://docs.cloud.google.com/network-connectivity/docs/interconnect/concepts/terminology)
- [Create VLAN attachments (Dedicated)](https://docs.cloud.google.com/network-connectivity/docs/interconnect/how-to/dedicated/creating-vlan-attachments)
- [Cloud Interconnect quotas and limits](https://docs.cloud.google.com/network-connectivity/docs/interconnect/quotas)
