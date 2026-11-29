# Google Cloud Protocol Forwarding — Safe-by-Default Lab

This lab accompanies the Network Technician class on **Google Cloud Protocol Forwarding** (regional forwarding rule + zonal target instance + single Compute Engine VM).

Intended public repository path:
`https://github.com/ccaiccie/gcp-new-features/tree/main/2026-11-29-gcp-protocol-forwarding`

## Safe-by-Default Design

Both `enable_network` and `enable_protocol_forwarding` default to **`false`**.
Running `terraform plan` or `terraform apply` with default variables creates **zero** VPCs, subnets, VMs, static IP addresses, target instances, or forwarding rules, and does **not** require a production Google Cloud project.

> **Cost warning:** When you explicitly opt in (`enable_network = true` and `enable_protocol_forwarding = true`), Google Cloud bills for Compute Engine VMs, regional forwarding rules, inbound data processed by the target instance, and reserved static external IP addresses until you destroy them. See the official [VPC Network Pricing](https://cloud.google.com/vpc/network-pricing#lb) page for current regional rates.

## Architecture Built When Opted In

- Custom-mode VPC (`pf-lab-vpc`) and regional subnet (`10.240.10.0/24`)
- Ingress firewall rule allowing TCP/80 from `allowed_source_cidrs` to tag `pf-lab-target`
- Single Debian 12 VM (`pf-lab-vm-1`) in `var.zone` running Apache
- Zonal `google_compute_target_instance` (`pf-lab-target-instance`) in `var.zone` referencing `pf-lab-vm-1`
- Depending on `forwarding_mode` (`EXTERNAL`, `INTERNAL`, or `BOTH`):
  - **External:** Regional static external IPv4 + `google_compute_forwarding_rule` with `load_balancing_scheme = "EXTERNAL"`, `ip_protocol = "TCP"`, `port_range = "80"`
  - **Internal:** Regional static internal IPv4 + `google_compute_forwarding_rule` with `load_balancing_scheme = "INTERNAL"`, `ip_protocol = "TCP"`, `ports = ["80"]`

Note: Target instances **cannot** be created in the Google Cloud console; they must be created via `gcloud`, the REST API, or Terraform (`google_compute_target_instance`).

## Terraform Usage

### 1. Safe Dry-Run (Zero Billable Resources)

```bash
terraform init
terraform plan
```

Expected result with defaults: `No changes. Your infrastructure matches the configuration.`

### 2. Opt-In Deployment (Real GCP Project)

Copy `terraform.tfvars.example` to `terraform.tfvars`, set your own `project_id` and your public `/32` in `allowed_source_cidrs`, and set both flags to `true`:

```hcl
project_id                 = "your-sandbox-project-id"
region                     = "us-central1"
zone                       = "us-central1-a"
enable_network             = true
enable_protocol_forwarding = true
forwarding_mode            = "EXTERNAL"
allowed_source_cidrs       = ["198.51.100.10/32"]
```

Then run:

```bash
terraform plan -out=lab.tfplan
terraform apply lab.tfplan
```

### 3. Verify Protocol and Port Matching

```bash
# Inspect the forwarding rule and verify its IP, protocol, and target instance
gcloud compute forwarding-rules describe pf-lab-ext-fr-tcp80 --region=us-central1

# Test HTTP against the forwarding rule IP (destination IP is preserved to the VM)
curl -m 2 http://$(terraform output -raw external_forwarding_rule_ip)
```

Expected response: `Page served from: pf-lab-vm-1`

### 4. Destroy and Clean Up (Required to Stop Billing)

```bash
terraform destroy
```

Verify that no forwarding rules, target instances, static addresses, or VMs remain:

```bash
gcloud compute forwarding-rules list --regions=us-central1
gcloud compute target-instances list --zones=us-central1-a
gcloud compute addresses list --regions=us-central1
gcloud compute instances list --zones=us-central1-a
```

## Equivalent `gcloud` CLI Flow

See [gcloud-commands.sh](gcloud-commands.sh) for the official step-by-step `gcloud` commands covering:
1. External IPv4 protocol forwarding setup
2. Internal IPv4 protocol forwarding setup
3. Switching an internal forwarding rule between a target instance and a pass-through load balancer backend service using `gcloud compute forwarding-rules set-target`
4. Full teardown in reverse dependency order

## Official Sources

- [Protocol forwarding overview](https://docs.cloud.google.com/load-balancing/docs/protocol-forwarding)
- [Set up protocol forwarding](https://docs.cloud.google.com/load-balancing/docs/set-up-protocol-forwarding)
- [Switch between a target instance and a backend service](https://docs.cloud.google.com/load-balancing/docs/switch-between-target-instance-and-backend-service)
- [VPC Network Pricing (Cloud Load Balancing & Protocol Forwarding)](https://cloud.google.com/vpc/network-pricing#lb)
- [Terraform `google_compute_target_instance`](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/compute_target_instance)
- [Terraform `google_compute_forwarding_rule`](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/compute_forwarding_rule)
