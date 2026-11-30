# Google Cloud NAT: Dynamic Port Allocation vs Static vs Endpoint-Independent Mapping Lab

Safe-by-default Terraform and `gcloud` lab companion for the lesson:
**Cloud NAT Dynamic Port Allocation vs Endpoint-Independent Mapping: Defaults, Tradeoffs & Safe Lab**.

> **Cost & Safety Notice:** By default, all `enable_*` flags in `variables.tf` and `terraform.tfvars.example` are set to `false`. Running `terraform apply` without editing those flags creates **zero** VPCs, Cloud Routers, or Cloud NAT gateways. When you opt in, Public Cloud NAT incurs hourly gateway charges and per-GB data processing charges. Always run `terraform destroy` (or the `gcloud` cleanup commands) when finished.

## Key Official Rules Covered

- **64,512 ports per NAT IP:** Each NAT IP provides 64,512 TCP source ports and 64,512 UDP source ports (ports 0–1,023 are privileged and not used by Cloud NAT).
- **Official defaults:** Public NAT defaults to **static port allocation**; Private NAT defaults to **dynamic port allocation**.
- **Dynamic Port Allocation (DPA):** Starts each VM at `min_ports_per_vm` (default 32, power of 2 in 32–32,768), doubles when approaching exhaustion up to `max_ports_per_vm` (power of 2 up to 65,536), and deallocates unused ports when demand drops.
- **Endpoint-Independent Mapping (EIM, RFC 5128):** Disabled by default, **Public NAT only**, not available on Private NAT, requires **static port allocation**, and cannot be combined with DPA or NAT rules.

## Quick Start (Safe Validation First)

```bash
cp terraform.tfvars.example terraform.tfvars
terraform init
terraform fmt -check
terraform validate
terraform plan
```

With the default `terraform.tfvars.example`, `terraform plan` reports **0 to add, 0 to change, 0 to destroy**.

## Deploying a Scenario

1. Edit `terraform.tfvars` and set `project_id` to your own Google Cloud project ID.
2. Uncomment **either** Scenario A (Dynamic Port Allocation) **or** Scenario B (Static + Endpoint-Independent Mapping).
3. Never set both `enable_dynamic_port_allocation = true` and `enable_endpoint_independent_mapping = true`—Terraform's `lifecycle` precondition blocks that invalid combination before calling the GCP API.
4. Run `terraform plan` and `terraform apply`.
5. Inspect port mappings with `gcloud compute routers get-nat-mapping-info`.

## Cleanup / Destroy

```bash
terraform destroy
```

Or follow step 5 in `gcloud-commands.sh` if you deployed via the CLI.

## Official Documentation

- [Cloud NAT Ports and Addresses](https://cloud.google.com/nat/docs/ports-and-addresses)
- [Tune Cloud NAT Configuration](https://cloud.google.com/nat/docs/tune-nat-configuration)
- [Set Up and Manage Cloud NAT](https://cloud.google.com/nat/docs/set-up-manage-network-address-translation)
- [Terraform `google_compute_router_nat`](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/compute_router_nat)
