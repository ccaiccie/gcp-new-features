# Google Cloud Router BFD — Safe-by-Default Terraform & CLI Lab

This lab accompanies the **Network Technician** lesson on **Bidirectional Forwarding Detection (BFD) for Google Cloud Router**.

> **Safe-by-default guarantee:** All creation and BFD flags (`create_cloud_router`, `create_bgp_peer`, `enable_bfd`) default to `false`. Running `terraform plan` or `terraform apply` with default settings creates **zero** Google Cloud Interconnect, Cloud Router, or BFD resources and incurs **zero** charges.

## What You Need Before Opting In

A working Cloud Router BFD session cannot be simulated with a standalone VPC. Per official Google Cloud documentation, you must already have:

1. A **Dedicated Interconnect** or **Partner Interconnect** VLAN attachment running **Cloud Interconnect Dataplane version 2** (`dataplaneVersion: 2`). If `dataplaneVersion` is absent in `gcloud compute interconnects attachments describe`, the attachment is version 1 and does **not** support BFD.
   - Note: **Cloud Interconnect Dataplane v2** is unrelated to **GKE Dataplane V2**.
2. A matching on-premises peer router configured for **BFD single-hop mode** (no multi-hop, no BFD authentication, asynchronous control-only mode) with compatible timers.

BFD is **not supported** on:
- HA VPN tunnels
- Network Connectivity Center (NCC) Router appliance

## Official Timer Defaults & Minima

| Parameter | Official Default & Minimum | Notes |
| --- | --- | --- |
| `min_transmit_interval` | `1000 ms` | Cloud Router does not support intervals shorter than `1000 ms`. |
| `min_receive_interval` | `1000 ms` | Cloud Router does not support intervals shorter than `1000 ms`. |
| `multiplier` | `5` | Detection time = negotiated transmit interval x multiplier (`1000 ms x 5 = 5 seconds`). |

- The **slower peer** determines the transmission rate.
- If the peer transmit interval is `< 1000 ms`, set the multiplier to at least `5`.
- If the peer transmit interval is `> 1000 ms`, set the multiplier high enough that `transmit_interval x multiplier >= 5 seconds`.

## Pricing & Cost Note

Official Google Cloud Router documentation does not list a separate BFD feature surcharge. However, Dedicated Interconnect, Partner Interconnect, and VLAN attachments carry standard Google Cloud Interconnect charges. Always confirm current rates on the official Google Cloud Router and Cloud Interconnect pricing pages before provisioning any opt-in infrastructure.

## Files in This Lab

- `versions.tf` — Terraform and `hashicorp/google` provider constraints
- `variables.tf` — Safe-by-default opt-in flags and validated BFD timer variables
- `main.tf` — Conditional `google_compute_router`, `google_compute_router_interface`, and `google_compute_router_peer` with the official `bfd` block
- `outputs.tf` — Safety status, effective BFD mode, and calculated detection time
- `terraform.tfvars.example` — Example opt-in values (all flags still `false`)
- `cli-walkthrough.sh` — Read-only printable reference of official `gcloud` commands for Dataplane v2 check, BFD enable/update, `get-status`, Cloud Logging, and rollback
- `.gitignore` — Ignores local Terraform state and `.tfvars` files

## Quick Validation (Zero Cloud Credentials Required)

```bash
terraform fmt -check
terraform init -backend=false
terraform validate
```

## Official Sources

- BFD overview (RFC 5880 & RFC 5881, timers, support boundary): https://docs.cloud.google.com/network-connectivity/docs/router/concepts/bfd
- Configuring BFD (Console, gcloud, API, vendor examples): https://docs.cloud.google.com/network-connectivity/docs/router/how-to/configuring-bfd
- Updating BFD: https://docs.cloud.google.com/network-connectivity/docs/router/how-to/updating-bfd
- BFD session states: https://docs.cloud.google.com/network-connectivity/docs/router/concepts/bfd-states
- Terraform `google_compute_router_peer` resource: https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/compute_router_peer
- Cloud Router pricing: https://cloud.google.com/network-connectivity/docs/router/pricing
