# Google Cloud DNS and Cloud Router — Terraform Lab

Companion lab for the Network Technician lesson: **Google Cloud DNS and Cloud Router: Private Zones, Peering, and BGP Deep Dive**.

## Safe by Default (Read First)

Every resource-creating step in this configuration is gated behind an input variable that defaults to `false`:

- `enable_network = false`
- `enable_dns = false`
- `enable_router = false`

Because all three flags default to `false`, running a bare `terraform plan` or `terraform apply` without explicitly overriding those flags creates **zero** Google Cloud resources and incurs **zero** charges.

> **Cost Warning:** When you explicitly set `enable_network`, `enable_dns`, or `enable_router` to `true` and run `terraform apply`, Google Cloud bills for Cloud DNS managed zones and queries (there is no free tier for Cloud DNS), Cloud Logging storage, and the attached HA VPN gateway/tunnel. Cloud Router itself is free of charge, while underlying connectivity and traffic are billable. Always tear down lab resources with `terraform destroy` when you finish testing.

## What This Lab Configures (When Enabled)

1. **VPC Network & Subnet (`enable_network = true`)**
   - Custom-mode VPC network (`hybrid-lab-vpc`) with configurable `dynamic_routing_mode` (`REGIONAL` or `GLOBAL`).
   - Regional subnet (`10.10.0.0/24` in `us-central1`).
2. **Cloud DNS (`enable_network = true` and `enable_dns = true`)**
   - Private managed zone (`lab.example.internal.`) visible only to the lab VPC, populated with sample `A`, `CNAME`, and `TXT` records.
   - DNS server policy (`hybrid-lab-inbound-policy`) with **inbound query forwarding** and **Cloud DNS query logging** enabled.
   - Outbound forwarding zone (`onprem.example.com.`) using `private` forwarding path toward target name servers.
3. **Cloud Router & BGP Session (`enable_network = true` and `enable_router = true`)**
   - Cloud Router (`hybrid-lab-vpc-router`) with Google-side private ASN `64512` and `CUSTOM` advertisement mode advertising `ALL_SUBNETS` plus `35.199.192.0/19` (the Cloud DNS outbound forwarding source range so on-premises routers can return DNS responses).
   - HA VPN gateway, single-interface external peer gateway (`203.0.113.1` RFC 5737 documentation placeholder), IKEv2 VPN tunnel, Cloud Router BGP interface (`169.254.1.1/30`), and BGP peer (`169.254.1.2`, peer ASN `65001`, base advertised priority `100`, passive BFD).

## Placeholders to Replace Before Applying

This repository contains **no real project IDs, no real domains, and no real credentials**:

- `project_id`: defaults to `example-project-id` — set to your own Google Cloud project ID.
- `onprem_dns_targets`: defaults to RFC 5737 TEST-NET-2 documentation addresses (`198.51.100.53`, `198.51.100.54`). Note that Cloud DNS prohibits RFC 5737 ranges as live forwarding targets at apply time, so replace them with reachable RFC 1918 on-premises DNS server IP addresses before setting `enable_dns = true`.
- `peer_gateway_ip`: defaults to RFC 5737 TEST-NET-3 (`203.0.113.1`) — replace with your on-premises VPN gateway's public IP address before setting `enable_router = true`.
- `vpn_shared_secret`: supply a strong pre-shared key via `TF_VAR_vpn_shared_secret` rather than committing it to version control.

## Usage

```bash
# 1. Initialize and verify safe defaults (0 to add, 0 to change, 0 to destroy)
terraform init
terraform validate
terraform plan

# 2. Optional: create resources by explicitly enabling flags and providing real values
export TF_VAR_vpn_shared_secret="your-strong-preshared-key"
terraform plan \
  -var="project_id=your-gcp-project-id" \
  -var="enable_network=true" \
  -var="enable_dns=true" \
  -var="enable_router=true" \
  -var='onprem_dns_targets=["10.200.0.53","10.200.0.54"]' \
  -var="peer_gateway_ip=203.0.113.1"  # replace with your on-premises VPN public IP

# 3. Clean up everything when done
terraform destroy
```

For production high availability (99.99% HA VPN SLA), configure two tunnels across HA VPN gateway interfaces `0` and `1` with matching BGP sessions so Cloud Router provisions two independent BGP tasks.
