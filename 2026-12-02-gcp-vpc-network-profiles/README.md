# Google Cloud VPC Network Profiles — Safe-by-Default Lab

This lab demonstrates how a network engineer inspects Google Cloud VPC network profiles, plans a profiled VPC network (Falcon, RoCE for VMs, or RoCE for bare metal), and validates the configuration safely using Terraform and the `gcloud` CLI.

## Cost and Safety Warning

- **Do not** create production VPCs, RDMA NICs, or expensive GPU/bare-metal machine types (such as A3 Ultra, A4, A4X, A4X Max, A5X, H4D, or Z4M) from this lab.
- Every Terraform `enable_*` variable defaults to `false`, so `terraform plan` and `terraform apply` create **zero billable resources** unless you explicitly opt in.
- `cli-walkthrough.sh` defaults to `EXECUTE=0` (dry-run print mode only).

## What This Lab Covers (Per Official Google Cloud Docs)

1. **Read-only profile discovery** (`gcloud compute network-profiles list` and `describe`, requiring `roles/compute.networkViewer` / `compute.networkProfiles.list` and `compute.networkProfiles.get`).
2. **Create-time-only profile binding**: A network profile is predefined by Google Cloud and can only be associated when creating a VPC network (`--network-profile` in `gcloud` or `network_profile` in Terraform). It cannot be added or changed afterward.
3. **RDMA profile types**:
   - `<ZONE>-vpc-falcon` (`IRDMA` vNICs, custom IPv4-only subnets, supports PSC interfaces, no Cloud NGFW)
   - `<ZONE>-vpc-roce` (`MRDMA` vNICs for VMs, custom IPv4-only subnets, supports Alias IP ranges and regional `RDMA_ROCE_POLICY` firewall policies)
   - `<ZONE>-vpc-roce-metal` (`MRDMA` vNICs for bare metal, auto-provided single `/48` ULA IPv6-only subnet, user subnet creation blocked, no Cloud NGFW)
4. **Companion regular VPC**: Non-RDMA interfaces (`gVNIC` or `IDPF`, including `nic0`) must attach to a regular VPC network created without a network profile.
5. **Default 8896-byte MTU**: Recommended and automatically set by default on RDMA-profiled VPCs.

## Files

| File | Purpose |
| --- | --- |
| `versions.tf` | Terraform and Google provider version constraints |
| `variables.tf` | Input variables with `enable_* = false` defaults and validations |
| `main.tf` | Optional regular VPC, RDMA-profiled VPC, subnet, and RoCE firewall policy |
| `outputs.tf` | Planned profile name/URI and safety summary |
| `terraform.tfvars.example` | Example variable file with all opt-in flags disabled |
| `cli-walkthrough.sh` | Dry-run-by-default `gcloud` CLI walkthrough (`EXECUTE=0`) |
| `.gitignore` | Ignores Terraform state, `.terraform/`, credentials, and VM artifacts |

## Quick Start (Zero-Cost Dry Run)

### 1. Validate Terraform locally (no cloud credentials required)

```bash
cd lab
terraform fmt -check
terraform init -backend=false
terraform validate
```

### 2. Inspect the `gcloud` CLI commands without running them

```bash
bash cli-walkthrough.sh
```

### 3. Optional: Read-only profile discovery against your own GCP project

```bash
gcloud compute network-profiles list --project=YOUR_PROJECT_ID
gcloud compute network-profiles list --filter='location.name=us-central1-b' --project=YOUR_PROJECT_ID
gcloud compute network-profiles describe us-central1-b-vpc-falcon --project=YOUR_PROJECT_ID
```

## Official Google Cloud Documentation

- [Network profiles for specific use cases](https://docs.cloud.google.com/vpc/docs/network-profiles)
- [RDMA network profiles](https://docs.cloud.google.com/vpc/docs/rdma-network-profiles)
- [View network profiles](https://docs.cloud.google.com/vpc/docs/view-network-profiles)
- [Create a VPC network for RDMA NICs](https://docs.cloud.google.com/vpc/docs/create-vpc-network-rdma)
- [Create and modify VPC networks](https://docs.cloud.google.com/vpc/docs/create-modify-vpc-networks)
- [VPC networks overview](https://docs.cloud.google.com/vpc/docs/vpc)
- [gcloud compute network-profiles](https://docs.cloud.google.com/sdk/gcloud/reference/compute/network-profiles)
- [gcloud compute network-profiles list](https://docs.cloud.google.com/sdk/gcloud/reference/compute/network-profiles/list)
- [gcloud compute network-profiles describe](https://docs.cloud.google.com/sdk/gcloud/reference/compute/network-profiles/describe)
- [gcloud compute networks create](https://docs.cloud.google.com/sdk/gcloud/reference/compute/networks/create)
- [Create an instance that uses Cloud RDMA](https://docs.cloud.google.com/compute/docs/instances/create-vm-with-rdma)
- [Create and manage firewall rules for RoCE VPC networks](https://docs.cloud.google.com/firewall/docs/create-manage-roce-vpcs)
