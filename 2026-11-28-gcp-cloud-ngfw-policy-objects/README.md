# Google Cloud NGFW Firewall Policy Rule Objects Practice Lab

This lab deploys a small, isolated Google Cloud environment to practice **Cloud Next Generation Firewall (Cloud NGFW)** firewall policy rule objects: **address groups**, **FQDN objects**, **geolocation objects**, and **firewall policy rules logging**.

> **Cost Warning:** The lab VM (`e2-micro`), Cloud NAT gateway, and Cloud NGFW Standard usage bill until deleted. Cloud NGFW Standard rules (FQDN objects and geolocation objects) are billed at `$0.0193` per GiB of north-south traffic evaluated by those rules (whether allowed or denied). To prevent unexpected charges, all Cloud NGFW Standard rules default to **off** (`enable_ngfw_standard_rules = false`) behind an explicit opt-in variable. Always run `terraform destroy` immediately after finishing your tests.

---

## What This Lab Creates

### Created by Default (`enable_ngfw_standard_rules = false`)
- **Custom VPC network** (`ngfw-obj-lab-vpc`) with `network_firewall_policy_enforcement_order = "BEFORE_CLASSIC_FIREWALL"`
- **Private subnet** (`10.10.0.0/24`) in `us-central1` with Private Google Access enabled
- **Cloud Router and Cloud NAT** (`AUTO_ONLY`) so the private VM can reach external destinations without an external IP
- **One small private VM** (`e2-micro`, Debian 12, **no external IP address**)
- **Project-scoped Global Address Group** (`IPV4`, capacity `100`, RFC 5737 sample ranges `192.0.2.10/32` and `198.51.100.0/24`) — **Cloud NGFW Essentials (free tier)**
- **Global Network Firewall Policy** attached to the lab VPC with two Essentials-tier rules (logging enabled):
  - Priority `100` (Ingress): Allow TCP `22` from Identity-Aware Proxy (`35.235.240.0/20`)
  - Priority `200` (Egress): Allow TCP `443` to the reusable address group

### Created Only When You Opt In (`enable_ngfw_standard_rules = true`)
- Priority `600` (Egress, **Cloud NGFW Standard**): Allow TCP `443` to destination FQDN objects (`example.com` by default), logging enabled
- Priority `650` (Egress, **Cloud NGFW Standard**): Deny all traffic to destination geolocation country codes (`SG`, `PL` by default), logging enabled
- Priority `700` (Egress): Explicit deny-all (`0.0.0.0/0`) catch-all with logging enabled so only explicitly allowed egress destinations succeed

---

## Prerequisites

1. A Google Cloud project with billing enabled and the following APIs enabled:
   - `compute.googleapis.com`
   - `networksecurity.googleapis.com`
   - `iap.googleapis.com`
2. IAM roles on your project (per Google Cloud documentation):
   - `roles/compute.networkAdmin`
   - `roles/compute.instanceAdmin.v1`
   - `roles/compute.securityAdmin`
   - `roles/logging.viewer`
   - `roles/iap.tunnelResourceAccessor` (for IAP SSH)
3. [Terraform](https://developer.hashicorp.com/terraform/install) `>= 1.5.0` and the `gcloud` CLI authenticated (`gcloud auth application-default login`).

---

## Step 1: Deploy with Terraform (Essentials-Only Default)

```bash
cp terraform.tfvars.example terraform.tfvars
# Edit terraform.tfvars and set your project_id
terraform init
terraform plan
terraform apply
```

This creates the VPC, private VM, Cloud NAT, address group, and Essentials-tier firewall policy rules with zero Cloud NGFW Standard charges.

---

## Step 2: Opt In to Cloud NGFW Standard Rules (Optional)

When you are ready to test FQDN objects and geolocation objects, set `enable_ngfw_standard_rules = true` in `terraform.tfvars` (or pass `-var="enable_ngfw_standard_rules=true"`):

```bash
terraform apply -var="enable_ngfw_standard_rules=true"
```

---

## Equivalent `gcloud` CLI Commands

If you prefer to inspect or practice individual commands with `gcloud`:

```bash
# List and describe the project-scoped global address group
gcloud network-security address-groups list --location=global
gcloud network-security address-groups describe ngfw-obj-lab-trusted-egress --location=global
gcloud network-security address-groups list-references ngfw-obj-lab-trusted-egress --location=global

# Add an RFC 5737 CIDR item to the address group
gcloud network-security address-groups add-items ngfw-obj-lab-trusted-egress \
  --items="203.0.113.0/24" \
  --location=global

# Example: create an egress geolocation deny rule in a global network firewall policy
gcloud compute network-firewall-policies rules create 650 \
  --firewall-policy=ngfw-obj-lab-policy \
  --direction=EGRESS \
  --action=DENY \
  --dest-region-codes=SG,PL \
  --layer4-configs=all \
  --global-firewall-policy \
  --enable-logging

# Example: toggle logging on an existing network firewall policy rule
gcloud compute network-firewall-policies rules update 600 \
  --firewall-policy=ngfw-obj-lab-policy \
  --enable-logging
```

---

## Step 3: Test from the Private VM and Verify in Cloud Logging

Connect to the private VM using Identity-Aware Proxy (no external IP needed):

```bash
gcloud compute ssh ngfw-obj-lab-vm \
  --zone=us-central1-a \
  --tunnel-through-iap \
  --project=YOUR_PROJECT_ID
```

Inside the VM (when `enable_ngfw_standard_rules = true`):

```bash
# Allowed by priority 600 (dest_fqdns = ["example.com"], TCP 443)
curl -I --max-time 5 https://example.com

# Denied by priority 700 (not in allowed FQDN list or address group)
curl -I --max-time 5 https://www.iana.org
```

### Cloud Logging Queries (Logs Explorer)

In the Google Cloud console, open **Logs Explorer** and run:

```text
resource.type="gce_subnetwork"
logName="projects/YOUR_PROJECT_ID/logs/compute.googleapis.com%2Ffirewall"
jsonPayload.instance.vm_name="ngfw-obj-lab-vm"
```

What to check in the `jsonPayload`:
- `connection`: `src_ip` (the VM's internal IP before Cloud NAT), `dest_ip`, `dest_port`, `protocol` (`6` for TCP)
- `disposition`: `ALLOWED` or `DENIED`
- `rule_details.reference`: `network:ngfw-obj-lab-vpc/firewallPolicy:<id>`
- `rule_details.priority`: `600` (FQDN allow), `650` (geolocation deny), or `700` (deny-all)
- Optional metadata fields (when metadata is included): `destination_fqdn`, `destination_region_code`, `destination_address_groups`, `remote_location`

> **Note:** Initial log entries can take a short time to synchronize after rule creation. Allowed TCP/UDP connections are logged once per connection (reset after 10 minutes idle); denied attempts repeat every 5 seconds while packets continue.

---

## Step 4: Destroy Everything (Cleanup)

> **Important:** Run `terraform destroy` as soon as you finish testing so the VM, Cloud NAT, and Cloud NGFW Standard rules stop accruing charges.

```bash
terraform destroy
```

If you tested with `-var="enable_ngfw_standard_rules=true"`, pass the same flag or ensure `terraform.tfvars` matches, then confirm all resources are removed:

```bash
gcloud compute instances list --filter="name~ngfw-obj-lab"
gcloud compute routers nats list --router=ngfw-obj-lab-router --region=us-central1 2>/dev/null || true
gcloud compute network-firewall-policies list --global --filter="name~ngfw-obj-lab"
gcloud network-security address-groups list --location=global --filter="name~ngfw-obj-lab"
```

---

## Official Google Cloud Documentation

- Cloud NGFW overview and tiers: https://cloud.google.com/firewall/docs/about-firewalls
- Cloud NGFW tiers: https://cloud.google.com/firewall/docs/ngfw_tiers
- Firewall policy rule components: https://cloud.google.com/firewall/docs/firewall-policies-rule-details
- FQDN objects overview: https://cloud.google.com/firewall/docs/fqdn-objects-overview
- Geolocation objects overview: https://cloud.google.com/firewall/docs/geolocation-objects-overview
- Google Threat Intelligence for firewall policy rules: https://cloud.google.com/firewall/docs/threat-intelligence-overview
- Address groups overview: https://cloud.google.com/firewall/docs/address-groups-firewall-policies
- Manage address groups: https://cloud.google.com/firewall/docs/use-address-groups-firewall-policies
- Evaluation order for firewall policies and rules: https://cloud.google.com/firewall/docs/firewall-policies-rule-eval-order
- Cloud NGFW pricing: https://cloud.google.com/firewall/pricing
- Firewall policy rules logging overview: https://cloud.google.com/firewall/docs/firewall-policy-rules-logging-overview
- Firewall policy rules logging format: https://cloud.google.com/firewall/docs/firewall-policy-log-format
