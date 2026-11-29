# Google Cloud IDS Practice Lab (Terraform + gcloud)

Hands-on practice lab for **Google Cloud IDS (Cloud Intrusion Detection System)** — deploying Private Services Access, a zonal Cloud IDS endpoint, and a tightly scoped Packet Mirroring policy, plus Cloud Logging verification and full teardown.

> **COST WARNING — READ BEFORE RUNNING `apply` OR `gcloud ids endpoints create`**
>
> Google Cloud IDS bills **concurrently** for two items (verified against the official Cloud IDS pricing page on November 28, 2026):
> - **$1.50 USD per hour** for each Cloud IDS endpoint created and running, until the endpoint is deleted.
> - **$0.07 USD per gigabyte** of traffic inspected by an IDS endpoint (Packet Mirroring is included in this per-gigabyte price; there is no separate Packet Mirroring charge).
>
> **Safe by default:** This Terraform lab sets `enable_cloud_ids = false` and `enable_packet_mirroring = false` by default. Running `terraform plan` or `terraform apply` with defaults will **not** create a Cloud IDS endpoint or a Packet Mirroring policy. Only opt in when you are ready to test, and run `terraform destroy` immediately afterward.

## Architecture Overview

1. **Lab VPC & Subnet** (`google_compute_network`, `google_compute_subnetwork`): Isolated test VPC (`10.20.0.0/24`) in `us-central1`.
2. **Private Services Access** (`google_compute_global_address`, `google_service_networking_connection`): Allocates an RFC 1918 `/16` range (`purpose = "VPC_PEERING"`) and peers the VPC with `servicenetworking.googleapis.com`. Cloud IDS reuses one private connection per VPC and assigns a new subnet per endpoint.
3. **Cloud IDS Endpoint** (`google_cloud_ids_endpoint`, gated by `enable_cloud_ids = true`): Zonal resource (`us-central1-a`) that inspects mirrored traffic from any zone in `us-central1`. Supports minimum alert severity (`INFORMATIONAL`, `LOW`, `MEDIUM`, `HIGH`, `CRITICAL`) and up to 99 `threat_exceptions`. Creation typically takes 10–20 minutes.
4. **Packet Mirroring Policy** (`google_compute_packet_mirroring`, gated by `enable_cloud_ids = true` and `enable_packet_mirroring = true`): Sends mirrored traffic from the lab subnet/tag (`ids-inspected`) to `google_cloud_ids_endpoint.lab_endpoint[0].endpoint_forwarding_rule`, scoped by protocol (`tcp`), CIDR range, and direction (`BOTH`).

## Prerequisites

- A Google Cloud project with billing enabled and the following APIs enabled:
  - `ids.googleapis.com`
  - `servicenetworking.googleapis.com`
  - `compute.googleapis.com`
  - `logging.googleapis.com`
- IAM permissions per official Cloud IDS documentation:
  - `roles/ids.admin` (create/delete/get/list IDS endpoints)
  - `roles/ids.viewer` (read-only access to IDS endpoints)
  - `roles/compute.packetMirroringUser` (attach Packet Mirroring policies)
  - `roles/logging.viewer` (view Cloud IDS threat logs)
  - Plus `compute.regions.list` and `compute.zones.list`
- Terraform `>= 1.5.0` and/or Google Cloud CLI (`gcloud`).

## Files in This Lab

| File | Purpose |
| --- | --- |
| `versions.tf` | Terraform and `hashicorp/google` provider configuration |
| `variables.tf` | Input variables with validation and `enable_cloud_ids = false` safety gate |
| `main.tf` | VPC, subnet, optional PSA, optional `google_cloud_ids_endpoint`, optional `google_compute_packet_mirroring` |
| `outputs.tf` | VPC/subnet IDs and conditional endpoint ID, forwarding rule URL, and IP |
| `terraform.tfvars.example` | Sample variables file (safe defaults) |
| `gcloud-commands.sh` | Equivalent official `gcloud` CLI workflow including verification and teardown |

## Step 1: Dry-Run Plan (No Billable Cloud IDS Resources)

```bash
cp terraform.tfvars.example terraform.tfvars
# Edit terraform.tfvars and set your project_id
# Keep enable_cloud_ids = false and enable_packet_mirroring = false

terraform init
terraform plan
```

With the default flags, Terraform plans only the lab VPC and subnetwork—no Cloud IDS endpoint and no Packet Mirroring policy.

## Step 2: Optional Opt-In Test (Billable)

Only run this when you are ready to pay the hourly endpoint charge ($1.50/hr) and per-GB inspection charge ($0.07/GB), and destroy immediately after verifying:

```bash
terraform apply \
  -var="enable_cloud_ids=true" \
  -var="enable_packet_mirroring=true"
```

Allow 10–20 minutes for `google_cloud_ids_endpoint` to provision.

## Step 3: Verify Endpoint, Policy & Threat Logs

```bash
# Inspect endpoint status and forwarding rule
gcloud ids endpoints list --project="YOUR_GCP_PROJECT_ID"
gcloud ids endpoints describe cloud-ids-lab-endpoint \
  --zone="us-central1-a" \
  --project="YOUR_GCP_PROJECT_ID"

# Verify Packet Mirroring policy
gcloud compute packet-mirrorings list --project="YOUR_GCP_PROJECT_ID"

# Query Cloud IDS threat logs in Cloud Logging
gcloud logging read \
  'logName="projects/YOUR_GCP_PROJECT_ID/logs/ids.googleapis.com%2Fthreat" AND resource.type="ids.googleapis.com/Endpoint"' \
  --project="YOUR_GCP_PROJECT_ID" \
  --limit=20
```

In the Google Cloud console, you can also review endpoints on **IDS Endpoints** and findings on **IDS Threats**.

## Step 4: Full Teardown (Stop All Charges)

An endpoint must be deleted to stop Cloud IDS hourly charges. Destroy everything immediately after testing:

```bash
terraform destroy \
  -var="enable_cloud_ids=true" \
  -var="enable_packet_mirroring=true"
```

Then double-check with `gcloud` that zero endpoints and zero Packet Mirroring policies remain:

```bash
gcloud ids endpoints list --project="YOUR_GCP_PROJECT_ID"
gcloud compute packet-mirrorings list --project="YOUR_GCP_PROJECT_ID"
```

If you used the `gcloud` CLI path in `gcloud-commands.sh`, delete the Packet Mirroring policy first, then delete the Cloud IDS endpoint:

```bash
gcloud compute packet-mirrorings delete cloud-ids-lab-mirror-policy \
  --region="us-central1" --project="YOUR_GCP_PROJECT_ID" --quiet

gcloud ids endpoints delete cloud-ids-lab-endpoint \
  --zone="us-central1-a" --project="YOUR_GCP_PROJECT_ID" --quiet
```

## Official Documentation Sources

- Cloud IDS Overview: https://docs.cloud.google.com/intrusion-detection-system/docs/overview
- Configure Cloud IDS: https://docs.cloud.google.com/intrusion-detection-system/docs/configuring-ids
- Best Practices for Cloud IDS: https://docs.cloud.google.com/intrusion-detection-system/docs/best-practice
- Cloud IDS Logging Information: https://docs.cloud.google.com/intrusion-detection-system/docs/logging
- Investigate Threat Alerts: https://docs.cloud.google.com/intrusion-detection-system/docs/investigate
- Cloud IDS Pricing: https://cloud.google.com/intrusion-detection-system/pricing
- VPC Packet Mirroring Overview: https://docs.cloud.google.com/vpc/docs/packet-mirroring
- Terraform `google_cloud_ids_endpoint`: https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/cloud_ids_endpoint
- Terraform `google_compute_packet_mirroring`: https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/compute_packet_mirroring
- Terraform `google_service_networking_connection`: https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/service_networking_connection
