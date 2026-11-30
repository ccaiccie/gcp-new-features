# Google Cloud Hybrid Subnets — Safe-by-Default Terraform & gcloud Lab

Companion lab for the **Network Technician** YouTube channel lecture on **Google Cloud Hybrid Subnets**.

- **Intended repository path:** `ccaiccie/gcp-new-features/2026-11-30-gcp-hybrid-subnets`
- **Safety guarantee:** Every `enable_*` flag in Terraform defaults to `false`, and `cli-walkthrough.sh` defaults to `EXECUTE=0` (dry-run). Running `terraform apply` or `./cli-walkthrough.sh` without opting in creates **zero** cloud resources and incurs **zero** charges.

---

## Cost & Safety Warning

> **IMPORTANT:** Per the official Google Cloud VPC pricing page, Hybrid Subnets are billed per subnet by region, and underlying hybrid connectivity (HA VPN tunnels or Cloud Interconnect VLAN attachments) plus data transfer incur standard Google Cloud charges. Do not flip `enable_*` flags to `true` or set `EXECUTE=1` unless you have an authorized project, budget alerts, and a cleanup plan (`terraform destroy`). Disable hybrid subnet routing (`--no-allow-cidr-routes-overlap` or `allow_subnet_cidr_routes_overlap = false`) as soon as migration finishes to avoid unnecessary charges.

---

## Lab Files

| File | Purpose |
| --- | --- |
| `versions.tf` | Terraform `>= 1.5.0` and `hashicorp/google >= 5.30.0` provider block |
| `variables.tf` | All `enable_*` opt-in toggles (default `false`), region, CIDR, and router variables |
| `main.tf` | Conditional `google_compute_network`, `google_compute_subnetwork` (`allow_subnet_cidr_routes_overlap`), `google_compute_firewall`, and `google_compute_router` |
| `outputs.tf` | Safe status summary and conditional resource IDs |
| `terraform.tfvars.example` | Sample variables file with all opt-in flags set to `false` |
| `cli-walkthrough.sh` | Safe-by-default (`EXECUTE=0`) `gcloud` command sequence for create, update, verify, custom route advertise, and disable |
| `.gitignore` | Excludes `.terraform/`, state files, `terraform.tfvars`, keys, and VM images |

---

## Offline Validation (Zero Cost, No GCP Credentials Required)

```bash
cd lab
terraform fmt -check -recursive
terraform init -backend=false
terraform validate
```

## Dry-Run CLI Walkthrough (Zero Cost)

```bash
bash ./cli-walkthrough.sh
```

To run against a live project (only when intentionally testing):

```bash
EXECUTE=1 PROJECT_ID="your-project-id" REGION="us-central1" bash ./cli-walkthrough.sh
```

---

## Official Sources

- About migrating to Google Cloud with Hybrid Subnets: https://cloud.google.com/vpc/docs/hybrid-subnets
- Prepare for Hybrid Subnets connectivity: https://cloud.google.com/vpc/docs/prepare-for-hybrid-subnet-connectivity
- Migrate workloads to Google Cloud with Hybrid Subnets: https://cloud.google.com/vpc/docs/migrate-with-hybrid-subnets
- Disable hybrid subnet routing: https://cloud.google.com/vpc/docs/disable-hybrid-subnet-routing
- Virtual Private Cloud pricing (Hybrid Subnets): https://cloud.google.com/vpc/pricing#hybrid-subnets
- VPC quotas: https://cloud.google.com/vpc/docs/quota#per_network
- Terraform `google_compute_subnetwork` resource documentation: https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/compute_subnetwork
