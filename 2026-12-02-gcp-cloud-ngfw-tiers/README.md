# Cloud NGFW Tiers — Ready-to-Run Terraform Demo

This lab accompanies the Network Technician lecture **Cloud NGFW Tiers: Essentials, Standard, Enterprise & Safe Lab**. It deploys a small, isolated Google Cloud project environment so you can compare **Cloud Next Generation Firewall (Cloud NGFW)** tiers, walk firewall policy **evaluation order**, and inspect **Firewall Rules Logging**.

Intended public path (after the lecture is published, not by this lab itself): `https://github.com/ccaiccie/gcp-new-features/tree/main/2026-12-02-gcp-cloud-ngfw-tiers`

> **Run this yourself.** This kit is ready to apply when *you* are ready. Do not leave a VM, Cloud NAT, Standard-tier rules, or an Enterprise firewall endpoint running unattended. Always `terraform destroy` when you finish.

> **Cost warning (per official pages, verify current figures before you apply):**
> - **Cloud NGFW Essentials** rules (IP ranges, ports, protocols, Secure Tags, address groups) are offered at no Cloud NGFW data-processing charge.
> - **Cloud NGFW Standard** bills for **north-south** traffic (VM-to-internet and internet-to-VM) that is evaluated by a rule using FQDN objects, geolocation objects, or Google Threat Intelligence. The official pricing page lists this data-processing rate (published figure: `$0.0193` per GiB). East-west traffic and traffic intercepted by proxy-based load balancers are not billed at the Standard rate.
> - **Cloud NGFW Enterprise** (only if you set `enable_enterprise_ips = true`) bills an **hourly charge per deployed firewall endpoint** (published figure: `$1.75` per hour) plus a per-GiB charge for inspected **north-south and east-west** traffic (published figure: `$0.0193` per GiB).
> - The lab **e2-micro** VM and **Cloud NAT** have their own Compute Engine / networking charges until destroyed.
> - Firewall Rules Logging is billed under Network Telemetry, not as a Cloud NGFW tier.
> - Official pricing: https://cloud.google.com/firewall/pricing

You do **not** subscribe to a Cloud NGFW tier. You enable features in individual firewall rules, and Google Cloud charges the highest tier used by the rule that evaluates a given flow.

## Safe by default

All `enable_*` flags default to `false`:

- `enable_apis`
- `enable_cloud_nat`
- `enable_lab_vm`
- `enable_enterprise_ips`

A default `terraform apply` creates **no** billable lab VM, Cloud NAT, or Enterprise firewall endpoint. It still creates the isolated VPC, subnet, Secure Tags, address group, and global/regional firewall policies so you can inspect the rule structure without starting a VM or NAT gateway.

### What a default apply creates (flags left false)

1. A dedicated custom VPC with `network_firewall_policy_enforcement_order = BEFORE_CLASSIC_FIREWALL`, plus a private subnet (`10.20.0.0/24` by default) with Private Google Access.
2. A project-scoped IAM-governed **Secure Tag** key (`purpose = GCE_FIREWALL`, bound to this VPC) and a `web` tag value. This is different from legacy VPC network tags.
3. A project-scoped **global address group** (RFC 5737 documentation CIDRs by default).
4. A **global network firewall policy** associated with the VPC, with logging enabled on every rule:
   - Priority `100` (Essentials): allow ingress TCP `22` from Identity-Aware Proxy (`35.235.240.0/20`) to VMs with the `web` Secure Tag.
   - Priority `200` (Essentials): allow egress TCP `443` to the address group.
   - Priority `400` (Standard): deny ingress from Google Threat Intelligence list `iplist-known-malicious-ips`.
   - Priority `410` (Standard): deny egress to `iplist-known-malicious-ips`.
   - Priority `500` (Standard): deny egress to configured geolocation country codes (defaults: `CU`, `IR`).
   - Priority `600` (Standard): allow egress TCP `443` to FQDN objects `example.com` and `www.example.com`.
5. A **regional network firewall policy** in `var.region`, associated with the same VPC:
   - Priority `1000` (Essentials): allow egress TCP `80` to `0.0.0.0/0`. This only applies if no earlier global rule already matched, which demonstrates evaluation order.

### Live Essentials + Standard demo

When you are ready to run the live demo, set these flags in `terraform.tfvars` (and enable the required APIs if you have not already):

```hcl
enable_apis      = true
enable_cloud_nat = true
enable_lab_vm    = true
```

That adds:

- Required project APIs (left enabled on destroy) when `enable_apis = true`.
- A Cloud Router and Cloud NAT scoped to the lab subnet only (`enable_cloud_nat = true`).
- An **e2-micro** Debian 12 VM with **no external IP**, OS Login, a dedicated service account, and the `web` Secure Tag (`enable_lab_vm = true`). Reach it with IAP SSH.

No classic VPC firewall rules are created. Traffic that still has not matched then follows the implied actions: **deny ingress** to a VM network interface, **allow egress**.

## Optional Enterprise IPS (`enable_enterprise_ips = false`)

Set `enable_enterprise_ips = true` and provide your numeric `org_id` (and optionally `billing_project_id`) only when you want a live Layer 7 IPS demo. That path creates:

- An organization-scoped **threat-prevention security profile** with severity overrides (INFORMATIONAL / LOW / MEDIUM = `ALERT`, HIGH / CRITICAL = `DENY`).
- A **security profile group** that references that profile.
- A **zonal firewall endpoint** in `var.zone` billed to `billing_project_id` (or `project_id`).
- A **firewall endpoint association** to the lab VPC.
- Global policy priority `700`: `apply_security_profile_group` on remaining egress TCP `443` to `0.0.0.0/0`. Traffic already allowed at priority `600` (for example `example.com`) is not inspected. `tls_inspect` stays `false` in this kit (TLS inspection is a separate lecture and needs a CA pool).

## Evaluation order (official)

This lab sets `BEFORE_CLASSIC_FIREWALL` so you can see network firewall policies before classic VPC rules. Per the official evaluation-order page, the complete order is:

**`BEFORE_CLASSIC_FIREWALL` (this lab):** hierarchical firewall policies (organization, then folders from the top down) → regional system firewall policies → global network firewall policies → regional network firewall policies → classic VPC firewall rules → implied actions.

**`AFTER_CLASSIC_FIREWALL` (VPC default if you do not change it):** hierarchical firewall policies → regional system firewall policies → classic VPC firewall rules → global network firewall policies → regional network firewall policies → implied actions.

Inside each policy, a lower priority number wins (0 is highest). `allow`, `deny`, and `apply_security_profile_group` stop evaluation. `goto_next` continues to the next policy in the order. If no rule matches in a policy, Cloud NGFW uses an implied `goto_next`.

Hierarchical org/folder policies are **not** created here (they need organization or folder IAM and have their own per-VM attribute charges). They are still evaluated first if your organization already has them.

## Prerequisites

1. A sandbox Google Cloud project with billing enabled.
2. Authenticated Google Cloud SDK and Application Default Credentials:
   ```bash
   gcloud auth login
   gcloud auth application-default login
   gcloud config set project YOUR_PROJECT_ID
   ```
3. IAM on the project (typical roles; use the minimum your organization requires):
   - `roles/compute.networkAdmin`
   - `roles/compute.instanceAdmin.v1`
   - `roles/compute.securityAdmin`
   - `roles/iam.serviceAccountAdmin`
   - `roles/resourcemanager.tagAdmin`
   - `roles/logging.viewer`
   - `roles/iap.tunnelResourceAccessor` (for IAP SSH)
4. For `enable_enterprise_ips = true` only: permission to create organization-scoped firewall endpoints and security profiles, plus a numeric `org_id`.
5. Terraform `>= 1.5.0` and the official `hashicorp/google` provider `>= 6.20.0`.
6. APIs (enabled automatically when `enable_apis = true`): `compute.googleapis.com`, `networksecurity.googleapis.com`, `iap.googleapis.com`, `iam.googleapis.com`, `logging.googleapis.com`, `cloudresourcemanager.googleapis.com`.

## Step 1: Plan and apply (you run these)

```bash
cp terraform.tfvars.example terraform.tfvars
# Edit terraform.tfvars and set project_id.
# Leave all enable_* flags false for a safe plan (no VM, NAT, or endpoint).
# When you are ready for the live Essentials + Standard demo, set:
#   enable_apis      = true
#   enable_cloud_nat = true
#   enable_lab_vm    = true
terraform init
terraform plan
terraform apply
```

Review the plan carefully before typing `yes`. With the defaults, apply creates no VM, Cloud NAT, or Enterprise endpoint. Flip the three flags above only when you intend to run the live demo, and destroy the lab when you finish.

## Step 2: Verify evaluation order, tags, and logging

```bash
# Enforcement order on the VPC
gcloud compute networks describe ngfw-tiers-lab-vpc \
  --format='value(networkFirewallPolicyEnforcementOrder)'

# Global and regional policies
gcloud compute network-firewall-policies describe ngfw-tiers-lab-global --global
gcloud compute network-firewall-policies describe ngfw-tiers-lab-regional --region=us-central1

# Effective rules for the network and for the VM
gcloud compute network-firewall-policies get-effective-firewalls --network=ngfw-tiers-lab-vpc
gcloud compute instances get-effective-firewalls ngfw-tiers-lab-vm --zone=us-central1-a

# Secure Tags and the address group
gcloud resource-manager tags keys list --parent=projects/YOUR_PROJECT_ID
gcloud network-security address-groups describe ngfw-tiers-lab-trusted-egress --location=global
```

In the Google Cloud console you can also open **VPC network > Firewall > Network firewall policies** (global and regional), **VPC network > Firewall > Firewall policies** effective rules, and the VM's **Network interfaces > Firewall** view.

SSH through IAP (you need `roles/iap.tunnelResourceAccessor` on the project or instance):

```bash
gcloud compute ssh ngfw-tiers-lab-vm \
  --zone=us-central1-a \
  --tunnel-through-iap \
  --project=YOUR_PROJECT_ID
```

Inside the VM (Cloud NAT must be enabled):

```bash
# Allowed by global priority 600 (Standard FQDN objects, TCP 443)
curl -I --max-time 8 https://example.com

# Not HTTPS 443 to a listed FQDN; falls through to the regional HTTP allow (priority 1000) if you use HTTP
curl -I --max-time 8 http://example.com
```

### Cloud Logging (Logs Explorer)

```text
resource.type="gce_subnetwork"
logName="projects/YOUR_PROJECT_ID/logs/compute.googleapis.com%2Ffirewall"
```

In `jsonPayload` look for `disposition` (`ALLOWED` or `DENIED`), `rule_details.priority` (`100`, `200`, `400`, `410`, `500`, `600`, `700`, or `1000`), and optional metadata such as `destination_fqdn`, `destination_region_code`, or `destination_address_groups`. Initial entries can take a short time to appear after rule creation.

## Step 3: Optional Enterprise IPS

Only when you intend to watch the hourly endpoint charge and then destroy promptly:

```hcl
enable_enterprise_ips = true
org_id                = "123456789012"
billing_project_id    = "your-gcp-project-id"
```

```bash
terraform plan
terraform apply
```

Then confirm the zonal endpoint, association, security profile group, and priority `700` rule exist:

```bash
gcloud network-security firewall-endpoints list --organization=ORG_ID --location=us-central1-a
gcloud network-security firewall-endpoint-associations list --project=YOUR_PROJECT_ID --location=us-central1-a
gcloud network-security security-profile-groups list --location=global --organization=ORG_ID
```

## Step 4: Destroy (stop all lab charges)

```bash
terraform destroy
```

If you applied with `enable_enterprise_ips = true`, keep that value in `terraform.tfvars` so destroy also removes the endpoint. Then confirm:

```bash
gcloud compute instances list --filter="name~ngfw-tiers-lab"
gcloud compute network-firewall-policies list --global --filter="name~ngfw-tiers-lab"
gcloud compute network-firewall-policies list --regions=us-central1 --filter="name~ngfw-tiers-lab"
gcloud network-security address-groups list --location=global --filter="name~ngfw-tiers-lab"
gcloud network-security firewall-endpoints list --organization=ORG_ID --location=us-central1-a
```

## Official Google Cloud documentation

Cite and verify these pages (HTTP 200, no redirect, checked 2 December 2026):

- Cloud NGFW tiers: https://docs.cloud.google.com/firewall/docs/ngfw_tiers
- About Cloud NGFW: https://docs.cloud.google.com/firewall/docs/about-firewalls
- Firewall policies overview: https://docs.cloud.google.com/firewall/docs/firewall-policies-overview
- Evaluation order: https://docs.cloud.google.com/firewall/docs/firewall-policies-rule-eval-order
- Firewall policy rule details: https://docs.cloud.google.com/firewall/docs/firewall-policies-rule-details
- Use network firewall policies: https://docs.cloud.google.com/firewall/docs/use-network-firewall-policies
- Manage hierarchical firewall policies: https://docs.cloud.google.com/firewall/docs/manage-hierarchical-firewall-policies
- Predefined rules: https://docs.cloud.google.com/firewall/docs/pre-defined-rules
- Secure Tags overview: https://docs.cloud.google.com/firewall/docs/tags-firewalls-overview
- Secure Tag best practices: https://docs.cloud.google.com/firewall/docs/secure-tag-best-practices
- Address groups: https://docs.cloud.google.com/firewall/docs/address-groups-firewall-policies
- FQDN objects: https://docs.cloud.google.com/firewall/docs/fqdn-objects-overview
- Geolocation objects: https://docs.cloud.google.com/firewall/docs/geolocation-objects-overview
- Google Threat Intelligence: https://docs.cloud.google.com/firewall/docs/threat-intelligence-overview
- Firewall policy rules logging: https://docs.cloud.google.com/firewall/docs/firewall-policy-rules-logging-overview
- Log format: https://docs.cloud.google.com/firewall/docs/firewall-policy-log-format
- Quotas and limits: https://docs.cloud.google.com/firewall/docs/quotas
- About intrusion prevention: https://docs.cloud.google.com/firewall/docs/about-intrusion-prevention
- Configure intrusion prevention: https://docs.cloud.google.com/firewall/docs/configure-intrusion-prevention
- About firewall endpoints: https://docs.cloud.google.com/firewall/docs/about-firewall-endpoints
- Configure firewall endpoints: https://docs.cloud.google.com/firewall/docs/configure-firewall-endpoints
- About security profiles: https://docs.cloud.google.com/firewall/docs/about-security-profiles
- About TLS inspection: https://docs.cloud.google.com/firewall/docs/about-tls-inspection
- About URL filtering: https://docs.cloud.google.com/firewall/docs/about-url-filtering
- Key terms: https://docs.cloud.google.com/firewall/docs/key-terms
- Cloud NGFW pricing: https://cloud.google.com/firewall/pricing
