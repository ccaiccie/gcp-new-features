# Cloud Interconnect MACsec: Safe-by-Default Terraform & `gcloud` Lab

This lab demonstrates the official Google Cloud **MACsec for Cloud Interconnect** (IEEE 802.1AE) building blocks using Terraform (`google_compute_interconnect`) and a dry-run `gcloud` CLI walkthrough.

## Cost & Safety Warning

- **Dedicated Interconnect ports are billable even before traffic flows.** Do not opt in to creating an Interconnect port unless you intend to pay for real Google Cloud Interconnect hardware and already have a colocation cross-connect plan.
- **All `enable_*` flags default to `false`:**
  - `enable_project_services = false`
  - `enable_interconnect = false`
  - `enable_macsec_keys = false`
  - `enable_macsec = false`
- With the default flags, `terraform apply` creates **zero resources** and incurs **zero cost**.
- **Pricing note:** Official Google Cloud documentation states there is **no additional cost** for using MACsec itself; however, Cloud Interconnect ports, VLAN attachments, and data transfer out have their own hourly and per-GiB charges that vary by location and link speed. Always verify current rates on the official pricing pages before ordering any connection.
- **Existing connection prerequisite:** To test MACsec on real hardware, you need an existing MACsec-capable Dedicated Interconnect connection (100 Gbps and 400 Gbps connections are MACsec-capable by default in all locations; 10 Gbps connections are not MACsec-capable by default except Cross-Site Interconnect, are not available at every facility, and require your Google Cloud account team—Google support cannot enable 10 Gbps MACsec for a project).
- **Temporary packet loss warning:** Enabling MACsec, disabling MACsec, or changing `fail_open` causes temporary packet loss. Make VLAN attachments idle before applying those changes.
- **Secret hygiene:** Never store real CAK or CKN key material in Git, Terraform files, or shared storage. Google generates the CAK and CKN server-side. `.gitignore` blocks `*macsec*config*`, `*get-config*`, `*cak*`, `*ckn*`, `*.tfvars`, and state files.

## What MACsec Encrypts (and Does Not)

- **Encrypted:** Hop-by-hop Layer 2 (IEEE 802.1AE) between your on-premises router and Google's peering edge router.
- **Not encrypted by MACsec:** Traffic in transit inside Google's network beyond the peering edge router.
- **Layered security contrast:** Layer 2 MACsec (adjacent routers) -> Layer 3 IPsec (such as HA VPN over Cloud Interconnect) -> Application TLS.
- **Partner Interconnect:** Work with your service provider to encrypt traffic through the provider network.
- **VLAN attachment support:** MACsec supports all VLAN attachment features, including IPv4, IPv6, and IPsec.

## IAM Requirements

- **Predefined role:** `Compute Network Admin` (`roles/compute.networkAdmin`).
- **Custom role:** Must include `compute.interconnects.getMacsecConfig` to read generated CAK/CKN keys.

## Pre-Shared Key Rules

- At least **1 key** must have a `start_time` of now or earlier before enabling MACsec.
- Keys have **infinite validity** (no automatic expiration).
- Maximum of **5 keys** per connection.
- **Hitless key rotation:** When multiple keys exist, `start_time` is mandatory on every key, start times must be in **increasing order**, and consecutive start times must be **at least 6 hours apart**.
- Creating keys does **not** turn MACsec on.

## Official On-Premises Router Compatibility Table

| Parameter | Official Value / Guidance |
| :--- | :--- |
| Cipher suite (recommended) | `GCM-AES-256-XPN` |
| Cipher suite caution | `GCM-AES-256` is supported but **not recommended**; it can drop packets on high-bandwidth links when the control plane is overloaded |
| CAK algorithm | `AES-256-CMAC` |
| Key server priority | `15` |
| SAK rekey interval | `28800` seconds |
| Confidentiality offset | `0` |
| Window size | `64` |
| Integrity check value (ICV) indicator | `Yes` (included) |
| Secure Channel Identifier (SCI) | `Enabled` |

## Terraform Usage (Safe Validation)

```bash
terraform fmt -check
terraform init -backend=false
terraform validate
```

### Important Terraform Schema Note (`IF_MACSEC` vs `MACSEC`)

- Use the official `google_compute_interconnect` resource with its nested `macsec` block and `macsec_enabled` argument (there is no separate `google_compute_interconnect_macsec` resource).
- In Terraform, set `requested_features = ["IF_MACSEC"]`. The legacy `MACSEC` value is deprecated in the Terraform provider and does not work with the Compute API. (In `gcloud compute interconnects create`, the CLI flag is `--requested-features=MACSEC`, while `availableFeatures` reports `IF_MACSEC`.)

## Dry-Run `gcloud` CLI Walkthrough

```bash
# Dry-run mode (default EXECUTE=0): prints commands without executing
bash cli-walkthrough.sh
```

Never run `EXECUTE=1` unless you explicitly intend to modify a real Interconnect in your own project during a maintenance window.

## Official Sources

- [MACsec for Cloud Interconnect overview](https://docs.cloud.google.com/network-connectivity/docs/interconnect/concepts/macsec-overview)
- [Set up MACsec for Cloud Interconnect](https://docs.cloud.google.com/network-connectivity/docs/interconnect/how-to/macsec/set-up-macsec)
- [Enable MACsec](https://docs.cloud.google.com/network-connectivity/docs/interconnect/how-to/macsec/enable-macsec)
- [Rotate MACsec keys](https://docs.cloud.google.com/network-connectivity/docs/interconnect/how-to/macsec/rotate-macsec-keys)
- [Modify fail-open behavior](https://docs.cloud.google.com/network-connectivity/docs/interconnect/how-to/macsec/modify-fail-open-behavior)
- [Disable MACsec](https://docs.cloud.google.com/network-connectivity/docs/interconnect/how-to/macsec/disable-macsec)
- [Cloud Interconnect overview](https://docs.cloud.google.com/network-connectivity/docs/interconnect/concepts/overview)
- [Cloud Interconnect terminology](https://docs.cloud.google.com/network-connectivity/docs/interconnect/concepts/terminology)
- [Dedicated Interconnect overview](https://docs.cloud.google.com/network-connectivity/docs/interconnect/concepts/dedicated-overview)
- [Partner Interconnect overview](https://docs.cloud.google.com/network-connectivity/docs/interconnect/concepts/partner-overview)
- [Cross-Site Interconnect overview](https://docs.cloud.google.com/network-connectivity/docs/interconnect/concepts/cross-site-overview)
- [Create VLAN attachments](https://docs.cloud.google.com/network-connectivity/docs/interconnect/how-to/dedicated/creating-vlan-attachments)
- [`gcloud compute interconnects macsec`](https://docs.cloud.google.com/sdk/gcloud/reference/compute/interconnects/macsec)
- [`gcloud compute interconnects macsec add-key`](https://docs.cloud.google.com/sdk/gcloud/reference/compute/interconnects/macsec/add-key)
- [`gcloud compute interconnects macsec update`](https://docs.cloud.google.com/sdk/gcloud/reference/compute/interconnects/macsec/update)
- [`gcloud compute interconnects macsec get-config`](https://docs.cloud.google.com/sdk/gcloud/reference/compute/interconnects/macsec/get-config)
- [`gcloud compute interconnects macsec remove-key`](https://docs.cloud.google.com/sdk/gcloud/reference/compute/interconnects/macsec/remove-key)
- [`gcloud compute interconnects create`](https://docs.cloud.google.com/sdk/gcloud/reference/compute/interconnects/create)
- [Network Connectivity pricing](https://cloud.google.com/network-connectivity/pricing)
- [Cloud Interconnect pricing](https://cloud.google.com/network-connectivity/interconnect/pricing)
- [Terraform `google_compute_interconnect` resource](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/compute_interconnect)
