# Google Cloud DNS Peering — Safe-by-Default Terraform & gcloud Practice Lab

Companion practice lab for the Network Technician lesson:
**Google Cloud DNS Peering: Consumer & Producer Zones, Limits, Pricing & Terraform Lab**

- Intended repo path: `ccaiccie/gcp-new-features/2026-11-29-gcp-cloud-dns-peering`
- Playlist: `gcp new features (PLMJ6gO8q8Y0k)`

## Cost Warning & Safe-by-Default Design

Google Cloud DNS has **no free tier**. Managed zones are billed monthly (prorated hourly: `$0.20`/zone/month for the first 25 zones), and regular queries are billed at `$0.40` per million queries for the first 1 billion queries per month.

To prevent accidental charges, every creation flag in this lab defaults to `false`:

- `enable_network = false`
- `enable_dns_peering = false`
- `enable_inbound_policy = false`

Running `terraform init` and `terraform apply` with defaults creates **zero** VPC networks, **zero** Cloud DNS managed zones, and **zero** DNS server policies.

## What This Lab Builds (When Opted In)

1. **Two custom-mode VPC networks** (`dnspeer-lab-producer-vpc` and `dnspeer-lab-consumer-vpc`) with regional subnets — intentionally **not** connected via VPC Network Peering to demonstrate that Cloud DNS peering operates independently.
2. **Authoritative private zone** (`corp.example.internal.`) authorized only for `producer-vpc`, with a sample `A` record `app.corp.example.internal.` -> `10.30.0.10`.
3. **One-way Cloud DNS peering zone** (`corp.example.internal.`) authorized for `consumer-vpc` with `peering_config.target_network` pointing to `producer-vpc`.
4. **Optional inbound DNS server policy** (`enable_inbound_policy = true`) on `producer-vpc` to allocate regional internal IPv4 inbound forwarder entry points.

## Quick Start (Terraform)

```bash
cp terraform.tfvars.example terraform.tfvars
# Edit terraform.tfvars and set project_id

terraform init
terraform plan
# Default plan shows: No changes / 0 to add.
```

To opt in and deploy the peering lab:

```bash
terraform apply \
  -var="enable_network=true" \
  -var="enable_dns_peering=true"
```

To also attach the optional inbound DNS server policy on the producer VPC:

```bash
terraform apply \
  -var="enable_network=true" \
  -var="enable_dns_peering=true" \
  -var="enable_inbound_policy=true"
```

## Equivalent `gcloud` CLI Commands

### 1. Cross-Project IAM (only needed when producer and consumer are in different projects)

```bash
gcloud projects add-iam-policy-binding PRODUCER_PROJECT_ID \
  --member="serviceAccount:CONSUMER_SA@CONSUMER_PROJECT_ID.iam.gserviceaccount.com" \
  --role="roles/dns.peer"
```

### 2. Create the Peering Zone

```bash
gcloud dns managed-zones create dnspeer-lab-peering-zone \
  --description="One-way DNS peering zone from consumer VPC to producer VPC" \
  --dns-name="corp.example.internal." \
  --visibility=private \
  --networks="dnspeer-lab-consumer-vpc" \
  --target-network="dnspeer-lab-producer-vpc" \
  --target-project="PRODUCER_PROJECT_ID"
```

### 3. Optional: Create an Inbound DNS Server Policy

```bash
gcloud dns policies create dnspeer-lab-inbound-policy \
  --description="Enable regional inbound DNS forwarder entry points" \
  --networks="dnspeer-lab-producer-vpc" \
  --enable-inbound-forwarding
```

## Verification

```bash
# Inspect peering zone target and visibility
gcloud dns managed-zones describe dnspeer-lab-peering-zone

# List regional inbound forwarder IPv4 entry points (when inbound policy is enabled)
gcloud compute addresses list --filter="purpose=DNS_RESOLVER"

# From a Compute Engine VM inside consumer-vpc:
dig @169.254.169.254 app.corp.example.internal
```

## Tear-Down & Cleanup

### Terraform Tear-Down

```bash
terraform destroy \
  -var="enable_network=true" \
  -var="enable_dns_peering=true" \
  -var="enable_inbound_policy=true"
```

### Ordered `gcloud` Cleanup (if created via CLI)

```bash
# 1. Delete peering zone and optional server policy first
gcloud dns managed-zones delete dnspeer-lab-peering-zone --quiet
gcloud dns policies delete dnspeer-lab-inbound-policy --quiet

# 2. Remove non-default records, then delete producer private zone
gcloud dns record-sets delete app.corp.example.internal. \
  --zone=dnspeer-lab-producer-zone --type=A
gcloud dns managed-zones delete dnspeer-lab-producer-zone --quiet

# 3. Delete subnets and VPC networks
gcloud compute networks subnets delete dnspeer-lab-consumer-subnet --region=us-central1 --quiet
gcloud compute networks subnets delete dnspeer-lab-producer-subnet --region=us-central1 --quiet
gcloud compute networks delete dnspeer-lab-consumer-vpc --quiet
gcloud compute networks delete dnspeer-lab-producer-vpc --quiet
```

## Official Google Cloud Documentation

- Zones overview: https://cloud.google.com/dns/docs/zones/zones-overview
- Create a peering zone: https://cloud.google.com/dns/docs/zones/peering-zones
- Special configurations (outbound forwarding for multiple VPCs): https://cloud.google.com/dns/docs/special-configurations
- Configure DNS server policies: https://cloud.google.com/dns/docs/policies
- Cloud DNS best practices: https://cloud.google.com/dns/docs/best-practices
- Cloud DNS overview: https://cloud.google.com/dns/docs/overview
- Cloud DNS key terms: https://cloud.google.com/dns/docs/key-terms
- Cloud DNS pricing: https://cloud.google.com/dns/pricing
