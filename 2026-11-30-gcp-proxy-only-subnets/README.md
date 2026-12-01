# Google Cloud Proxy-Only Subnets — Safe-by-Default Terraform + `gcloud` Lab

Companion lab for the Network Technician animated lecture on **Google Cloud proxy-only subnets for Envoy-based load balancers**.

## Safety & Cost Notice

- **Safe by default:** Every Terraform resource is gated behind an `enable_*` boolean that defaults to `false`. Running `terraform apply` without opting in creates **zero** resources.
- **Dry-run CLI by default:** `cli-walkthrough.sh` defaults to `EXECUTE=0` and only prints commands until you explicitly run `EXECUTE=1 bash cli-walkthrough.sh`.
- **No billable load balancers or VMs included:** Per the official Google Cloud docs, you are **not charged** for reserving IP addresses in a proxy-only subnet and Google Cloud does not bill directly for active or pre-allocated proxy IP addresses in the subnet. However, if you later attach Envoy-based load balancers (forwarding rules, processed data volume, or hourly proxy instances on internal Application Load Balancers with a 3-proxy minimum per forwarding rule), standard load balancer charges apply. Always destroy lab resources when finished.

## Files

| File | Purpose |
| --- | --- |
| `versions.tf` | Terraform `>= 1.5.0` and `hashicorp/google` provider constraint |
| `variables.tf` | Safe-by-default `enable_*` flags, CIDRs, stack type validation (`IPV4_ONLY` / `IPV4_IPV6`) |
| `main.tf` | Custom-mode VPC, `REGIONAL_MANAGED_PROXY` (`ACTIVE` + optional `BACKUP`), optional `GLOBAL_MANAGED_PROXY`, and optional backend ingress firewall rule |
| `outputs.tf` | Self links and resource identifiers |
| `terraform.tfvars.example` | Copy to `terraform.tfvars` only when opting in |
| `cli-walkthrough.sh` | Dry-run (`EXECUTE=0`) `gcloud` walkthrough covering create, verify, backup/active swap with `--drain-timeout`, and safe teardown order |
| `.gitignore` | Blocks state files, `.terraform/`, credentials, and VM artifacts |

## Offline Validation (Zero Cloud Credentials Required)

```bash
terraform fmt -check
terraform init -backend=false
terraform validate
```

## Opt-In Deployment Example

1. Copy `terraform.tfvars.example` to `terraform.tfvars` and set your `project_id`.
2. Flip only the `enable_*` flags you want to test (for example `enable_vpc = true` and `enable_regional_proxy_subnet = true`).
3. Run `terraform init`, `terraform plan`, and `terraform apply`.
4. Remember the official deletion rule: delete any `BACKUP` proxy-only subnet (and any dependent load balancers) before deleting the `ACTIVE` proxy-only subnet.
5. Run `terraform destroy` when finished.

## Official Sources

- Google Cloud Load Balancing — Proxy-only subnets for Envoy-based load balancers:  
  https://cloud.google.com/load-balancing/docs/proxy-only-subnets
- Terraform Registry — `google_compute_subnetwork`:  
  https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/compute_subnetwork
