# Google Cloud Serverless VPC Access — Safe-by-Default Lab

This lab accompanies the **Network Technician** lesson on **Google Cloud Serverless VPC Access connectors**. It demonstrates how to plan, validate, and structure a dedicated `/28` subnet and Serverless VPC Access connector using Terraform and the `gcloud` CLI strictly according to the official Google Cloud documentation.

> **Cost and Safety Warning:** Do **not** create a Serverless VPC Access connector or attach one to a production serverless service from this lab. Connectors run Compute Engine VM instances that bill continuously (even when idle) and do **not** scale in automatically after scaling out. Every `enable_*` flag in Terraform defaults to `false`, and `cli-walkthrough.sh` defaults to `EXECUTE=0` (dry-run only).

## Repository Contents

| File | Purpose |
| --- | --- |
| `versions.tf` | Terraform and `hashicorp/google` provider version constraints |
| `variables.tf` | Input variables with official validation rules (`/28` CIDR, region exclusion, connector naming, machine types, instance bounds) and `enable_*` safety flags defaulting to `false` |
| `main.tf` | Gated Terraform resources for APIs, custom VPC, dedicated `/28` `PRIVATE` subnet, `google_vpc_access_connector`, and a priority-`200` example firewall rule |
| `outputs.tf` | Safety-mode confirmation, resource IDs, connector state, and automatic network tags |
| `terraform.tfvars.example` | Safe starter variable file with all opt-in flags set to `false` |
| `cli-walkthrough.sh` | Dry-run-by-default (`EXECUTE=0`) `gcloud` CLI command walkthrough |
| `.gitignore` | Prevents committing Terraform state, `.terraform/`, secrets, keys, or VM images |

## Quick Validation (Zero Cloud Resources Created)

Run these commands locally without authenticating to Google Cloud or creating any billable resources:

```bash
terraform fmt -check
terraform init -backend=false
terraform validate
```

Preview the CLI commands safely in dry-run mode:

```bash
bash cli-walkthrough.sh
```

## Optional Sandbox Testing (Opt-In Only)

If you choose to test in an isolated, non-production Google Cloud sandbox project:

1. Copy `terraform.tfvars.example` to `terraform.tfvars` and set your sandbox `project_id`.
2. Explicitly toggle the desired `enable_*` flags to `true` and inspect `terraform plan` carefully.
3. Remember to check organization policies (`constraints/compute.trustedImageProjects` must allow `serverless-vpc-access-images`, and Cloud Deployment Manager must not be blocked).
4. **Teardown order matters:** Per official docs, detach the connector from all Cloud Run, Cloud Run functions, and App Engine services **before** deleting the connector. Deleting a connector while still referenced by serverless resources can prevent you from deleting the VPC network later.
5. Run `terraform destroy` promptly to stop ongoing Compute Engine VM charges.

## Official Documentation Sources

- [Send serverless traffic to a VPC network](https://docs.cloud.google.com/vpc/docs/serverless-vpc-access)
- [Connect to a VPC network](https://docs.cloud.google.com/vpc/docs/configure-serverless-vpc-access)
- [Compare Direct VPC egress and VPC connectors](https://docs.cloud.google.com/run/docs/configuring/connecting-vpc)
