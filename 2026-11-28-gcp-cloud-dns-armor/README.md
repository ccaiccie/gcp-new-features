# Google Cloud DNS Armor Practice Lab (Terraform & gcloud)

> **COST WARNING:** Google Cloud DNS Armor bills by official usage units every hour until the DNS threat detector is removed, and detected threat findings are written to Cloud Logging (which incurs separate Cloud Logging storage charges). **There is no free tier for Cloud DNS.**
>
> By default, this Terraform lab sets `enable_dns_armor_detector = false` so running `terraform plan` or `terraform apply` creates **zero billable resources**. Only opt in when you are ready to test, and run the destroy steps immediately afterward.

Intended repository location: `https://github.com/ccaiccie/gcp-new-features/tree/main/2026-11-28-gcp-cloud-dns-armor`

## Prerequisites

- A Google Cloud project with billing enabled (only **one** DNS threat detector is allowed per project).
- Supported region for your Compute Engine VMs or GKE nodes (see [DNS Armor locations](https://cloud.google.com/dns/docs/threat-detector-locations)).
- Required IAM roles:
  - To create, update, and delete the detector: `roles/networksecurity.dnsThreatDetectorAdmin`
  - To view the detector and threat logs: `roles/networksecurity.dnsThreatDetectorViewer` and `roles/logging.viewer`
- Required API: `networksecurity.googleapis.com` (Network Security API).
- Tools: [Terraform](https://developer.hashicorp.com/terraform/downloads) (`>= 1.5.0`) and/or the latest [Google Cloud CLI (`gcloud`)](https://cloud.google.com/sdk/docs/install).

## Option A: Terraform Walkthrough (Default-Off Opt-In)

1. Copy the example variables file and fill in your project ID:

   ```bash
   cp terraform.tfvars.example terraform.tfvars
   ```

2. Initialize and run a zero-cost dry-run plan (with `enable_dns_armor_detector = false`):

   ```bash
   terraform init
   terraform plan
   ```

   You should see `No changes` because the detector is guarded by `enable_dns_armor_detector = false`.

3. When you are ready to create the detector, set `enable_dns_armor_detector = true` in `terraform.tfvars` (or pass `-var="enable_dns_armor_detector=true"`), inspect the plan, and apply:

   ```bash
   terraform plan
   terraform apply
   ```

   Optional: set `excluded_networks` (up to 100 VPC networks in `projects/{project}/global/networks/{name}` format) or set `create_sample_excluded_vpc = true` to verify VPC exclusion behavior.

## Option B: Equivalent `gcloud` Commands

1. Enable the Network Security API:

   ```bash
   gcloud services enable networksecurity.googleapis.com --project=PROJECT_ID
   ```

2. Create the project-level DNS threat detector (global location, Infoblox provider):

   ```bash
   gcloud network-security dns-threat-detectors create lab-dns-armor-detector \
     --location=global \
     --project=PROJECT_ID \
     --provider="INFOBLOX"
   ```

3. Optionally exclude one or more VPC networks (up to 100 per detector):

   ```bash
   gcloud network-security dns-threat-detectors update lab-dns-armor-detector \
     --add-excluded-networks=projects/PROJECT_ID/global/networks/EXCLUDED_VPC_NAME \
     --provider="INFOBLOX" \
     --location=global \
     --project=PROJECT_ID
   ```

## Verification (Official Test Domains & Cloud Logging)

1. Sign in to a Compute Engine VM in a monitored VPC network located in a supported DNS Armor region.
2. Run `dig` against one of the official Google Cloud / Infoblox test domains:

   ```bash
   dig dnst-gcp-blox.com -t A
   dig ftags-gcp-blox.com -t A
   dig dga-gcp-blox.com -t A
   ```

3. Open **Logs Explorer** in the Google Cloud console and filter by:

   ```text
   resource.type="networksecurity.googleapis.com/DnsThreatDetector"
   ```

4. Confirm the threat log entry contains `detectionTime`, `dnsQuery.queryName`, `threatInfo.type`, `threatInfo.severity`, `threatInfo.confidence`, and `threatInfo.threatIndicator`.

5. You can also inspect the two Cloud Monitoring metrics:
   - `networksecurity.googleapis.com/dnsthreatdetector/sent_dns_log_count`
   - `networksecurity.googleapis.com/dnsthreatdetector/received_dns_threat_count`

## Destroy & Cleanup (Stop Billing Immediately)

Always remove the detector as soon as you finish testing so hourly usage billing stops.

### If created with Terraform

```bash
terraform destroy
```

Confirm all resources are removed (the `google_network_security_dns_threat_detector.default` resource has `deletion_policy = "DELETE"`).

### If created with `gcloud`

```bash
gcloud network-security dns-threat-detectors delete lab-dns-armor-detector \
  --project=PROJECT_ID \
  --location=global
```

Verify no detectors remain:

```bash
gcloud network-security dns-threat-detectors list \
  --location=global \
  --project=PROJECT_ID
```

## Official Documentation Sources

- Advanced detection with DNS Armor: https://cloud.google.com/dns/docs/threat-detection
- Create and manage a DNS threat detector: https://cloud.google.com/dns/docs/create-threat-detector
- DNS Armor locations: https://cloud.google.com/dns/docs/threat-detector-locations
- View DNS Armor threat logs: https://cloud.google.com/dns/docs/view-threat-logs
- DNS Armor cost estimation and optimization: https://cloud.google.com/dns/docs/armor-optimization
- Cloud DNS pricing (DNS Armor unit charges): https://cloud.google.com/dns/pricing
- Cloud DNS troubleshooting (Advanced threat detection): https://cloud.google.com/dns/docs/troubleshooting#threat-detection
- Terraform `google_network_security_dns_threat_detector` resource: https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/network_security_dns_threat_detector
