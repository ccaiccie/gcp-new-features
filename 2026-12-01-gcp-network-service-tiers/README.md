# Google Cloud Network Service Tiers — Safe-by-Default Lab

This lab demonstrates how to inspect, plan, and selectively configure **Google Cloud Network Service Tiers** (`PREMIUM` vs. `STANDARD`) using Terraform and the `gcloud` CLI, strictly following the official Google Cloud documentation.

## Safety and Cost Warning

- **Never change the network tier of a production project, VM instance, or forwarding rule.** Changing an instance's tier with an ephemeral IP changes its external IP address, and external IP addresses cannot be moved between the Premium and Standard pools.
- **Zero billable resources by default:** Every `enable_*` variable in `variables.tf` defaults to `false`. Running `terraform plan` or `terraform apply` without overriding those flags creates **zero** cloud resources.
- **Dry-run CLI by default:** `cli-walkthrough.sh` defaults to `EXECUTE=0`, printing every `gcloud` command without executing it.

## Files

| File | Purpose |
| --- | --- |
| `versions.tf` | Terraform and `hashicorp/google` provider constraints. |
| `variables.tf` | Input variables and `enable_*` opt-in flags (all default to `false`). |
| `main.tf` | Opt-in resources for project default tier, Standard/Premium regional static IPs, Standard Tier instance template, and a Standard Tier regional forwarding rule. |
| `outputs.tf` | Outputs showing active opt-in flags and created resource addresses/links. |
| `terraform.tfvars.example` | Safe starter variable file using placeholder project IDs. |
| `cli-walkthrough.sh` | Dry-run-by-default `gcloud` CLI walkthrough (`EXECUTE=0`). |
| `.gitignore` | Excludes `.terraform/`, state files, secrets, keys, and local overrides. |

## Quickstart (Validation Only — Zero Cost)

```bash
terraform fmt -check
terraform init -backend=false
terraform validate
```

## Optional Sandbox Execution

Only run against a dedicated non-production sandbox project:

1. Copy `terraform.tfvars.example` to `terraform.tfvars` and set `project_id` to your sandbox project ID.
2. Enable only the specific resource flag you want to test (for example, `enable_standard_static_ip = true`).
3. Run `terraform init` and `terraform plan` to review exact changes before `terraform apply`.
4. Always run `terraform destroy` when finished so unused static external IPs or VMs do not incur charges.

## Running the CLI Walkthrough

Dry-run (default, prints commands only):

```bash
chmod +x cli-walkthrough.sh
./cli-walkthrough.sh
```

Execute against a sandbox project:

```bash
PROJECT_ID="your-sandbox-project-id" REGION="us-central1" ZONE="us-central1-a" EXECUTE=1 ./cli-walkthrough.sh
```

## Official Google Cloud Documentation

- [Network Service Tiers overview](https://docs.cloud.google.com/network-tiers/docs/overview)
- [Quickstart: Set the network tier](https://docs.cloud.google.com/network-tiers/docs/set-network-tier)
- [Network Service Tiers documentation](https://docs.cloud.google.com/network-tiers/docs)
- [Forwarding rules overview](https://docs.cloud.google.com/load-balancing/docs/forwarding-rule-concepts)
- [Routes](https://docs.cloud.google.com/vpc/docs/routes)
- [Use routes](https://docs.cloud.google.com/vpc/docs/using-routes)
- [VPC quotas and limits](https://docs.cloud.google.com/vpc/docs/quota)
