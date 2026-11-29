# Google Cloud Hybrid Connectivity NEG Practice Lab (Terraform + gcloud)

This safe-by-default lab demonstrates how to configure a **Google Cloud Hybrid Connectivity Network Endpoint Group (`NON_GCP_PRIVATE_IP_PORT`)** and attach it to a **Global External Application Load Balancer** using Terraform and the `gcloud` CLI.

> **Cost & Safety Notice:** By default, `create_vpc`, `enable_hybrid_neg`, and `enable_load_balancer` are all `false`. Running `terraform apply` with default values creates **zero** billable resources and does **not** require a live on-premises Cloud VPN or Cloud Interconnect circuit. When enabled, Cloud Load Balancing forwarding rules, processed data, Cloud VPN tunnels, and Cloud Interconnect connections/VLAN attachments incur charges until deleted. Always run `terraform destroy` when finished.

## Architecture Prerequisites (For Live Hybrid Connectivity)

Before sending real traffic to on-premises or other-cloud endpoints:

1. **Hybrid Connectivity with BGP:** Establish Cloud Interconnect VLAN attachments, Cloud VPN tunnels with Cloud Router, or Router appliance VMs.
2. **Global Dynamic Routing:** Set the VPC network routing mode to `GLOBAL`. Regional dynamic routing and static routes are **not supported** for hybrid NEGs.
3. **No Overlapping Subnets:** On-premises, other-cloud, and Google Cloud VPC subnet CIDR ranges must not overlap.
4. **BGP Advertisements & On-Premises Firewalls:**
   - **Global External / Classic Load Balancers (Centralized Health Checks):** Configure Cloud Router to advertise `35.191.0.0/16` and `130.211.0.0/22` to on-premises, and permit those ranges on on-premises firewalls.
   - **Envoy-Based Regional / Internal Load Balancers (Distributed Envoy Health Checks):** Configure Cloud Router to advertise the region's **proxy-only subnet** CIDR range to on-premises, and permit that subnet on on-premises firewalls.

## Quick Start (Zero-Cost Dry Run)

```bash
cd lab
cp terraform.tfvars.example terraform.tfvars
# Edit terraform.tfvars to set your project_id
terraform init
terraform plan
terraform apply
```

With the default flags (`enable_hybrid_neg = false`, `enable_load_balancer = false`, `create_vpc = false`), Terraform outputs `safety_mode_active = true` and provisions zero billable resources.

## Enabling Resources (Opt-In)

1. To create only the hybrid NEG and endpoints (requires an existing VPC or `create_vpc = true`):
   ```hcl
   create_vpc        = true
   enable_hybrid_neg = true
   ```
2. To also deploy the Global External Application Load Balancer (billable forwarding rule):
   ```hcl
   create_vpc           = true
   enable_hybrid_neg    = true
   enable_load_balancer = true
   ```

## `gcloud` CLI Reference

See [gcloud-commands.sh](gcloud-commands.sh) for the complete `gcloud` rollout, verification, and reverse-order teardown commands.

## Cleanup / Teardown

Always destroy lab resources when finished so forwarding rules and any attached hybrid connectivity resources stop billing:

```bash
terraform destroy
```

If you deployed resources manually with `gcloud`, run the reverse-order delete commands at the bottom of `gcloud-commands.sh` and verify no forwarding rules, backend services, health checks, or NEGs remain.

## Official Documentation References

- [Hybrid connectivity network endpoint groups overview](https://cloud.google.com/load-balancing/docs/negs/hybrid-neg-concepts)
- [Set up a global external Application Load Balancer with hybrid connectivity](https://cloud.google.com/load-balancing/docs/https/setting-up-ext-global-https-hybrid)
- [Set up a regional internal Application Load Balancer with hybrid connectivity](https://cloud.google.com/load-balancing/docs/l7-internal/setting-up-int-https-hybrid)
- [Cloud Load Balancing quotas and limits](https://cloud.google.com/load-balancing/docs/quotas)
- [Cloud Load Balancing & VPC Network Pricing](https://cloud.google.com/vpc/network-pricing)
- [Cloud VPN Pricing](https://cloud.google.com/network-connectivity/docs/vpn/pricing)
- [Cloud Interconnect Pricing](https://cloud.google.com/network-connectivity/docs/interconnect/pricing)
- [Cloud Router Pricing](https://cloud.google.com/network-connectivity/docs/router/pricing)
- [Terraform `google_compute_network_endpoint_group`](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/compute_network_endpoint_group)
- [Terraform `google_compute_network_endpoint`](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/compute_network_endpoint)
