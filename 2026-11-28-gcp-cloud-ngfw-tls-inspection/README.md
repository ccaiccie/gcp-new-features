# Google Cloud NGFW TLS Inspection — Safe-by-Default Terraform & gcloud Lab

This practice lab accompanies the Network Technician class on **Google Cloud Next Generation Firewall (Cloud NGFW) TLS inspection**. It demonstrates how to wire together a regional Certificate Authority Service (CA Service) CA pool, an optional Certificate Manager trust config, a regional TLS inspection policy, a zonal Cloud NGFW firewall endpoint and association, and a global network firewall policy rule using `tls_inspect = true`.

> **COST WARNING:** Cloud NGFW Enterprise features, zonal firewall endpoints ($1.75/hour per endpoint), Layer 7 data processing ($0.0193/GiB), Certificate Authority Service CA pools ($20/CA/month DevOps tier or $200/CA/month Enterprise tier plus per-certificate fees), and related resources bill until they are deleted, per the official Google Cloud pricing pages.
>
> **Safe by default:** `enable_ca_pool`, `enable_trust_config`, `enable_tls_inspection`, and `enable_firewall_endpoint` all default to `false`. Running `terraform plan` or `terraform apply` with defaults creates **zero billable inspection, endpoint, or CA Service resources**.

## Intended Repository Path

`ccaiccie/gcp-new-features/2026-11-28-gcp-cloud-ngfw-tls-inspection`

## Architecture Overview

1. **Regional CA Pool & Root/Subordinate CA (CA Service):** Cloud NGFW requests short-lived intermediate CA certificates every 24 hours (held only in memory) and uses them to sign dynamic server certificates for intercepted TLS flows.
   - **Important official requirement:** Do **not** attach issuance policies or certificate name constraints to the CA pool; Cloud NGFW does not enforce them and name constraints can cause invalid certificates.
   - Root and subordinate CAs in the pool must have a path length constraint (`pathLenConstraint` / `max_issuer_path_length`) of at least `1`.
2. **Optional Regional Trust Config (Certificate Manager):** Must be in the **same region** as the TLS inspection policy. Used when Cloud NGFW needs to validate privately signed backend server certificates.
3. **Regional TLS Inspection Policy:** Combines the CA pool, optional trust config, `exclude_public_ca_set`, `min_tls_version` (`TLS_1_0`, `TLS_1_1`, or `TLS_1_2`), and `tls_feature_profile` (`PROFILE_COMPATIBLE`, `PROFILE_MODERN`, `PROFILE_RESTRICTED`, or `PROFILE_CUSTOM`).
4. **Zonal Firewall Endpoint & Association:** Deploys the Cloud NGFW Enterprise inspection engine in a specific zone and attaches it to the VPC network along with the regional TLS inspection policy.
5. **Network Firewall Policy Rule (`tls_inspect = true`):** Uses `action = "apply_security_profile_group"` with a Threat Prevention / URL Filtering security profile group and opts matching traffic into TLS decryption.

## Prerequisites

- A sandbox Google Cloud project with billing enabled (only needed if you flip the opt-in flags to `true`).
- A Google Cloud Organization ID for organization-level firewall endpoints and security profile groups.
- Required APIs enabled: `privateca.googleapis.com`, `certificatemanager.googleapis.com`, `networksecurity.googleapis.com`, `compute.googleapis.com`.
- Terraform >= 1.5.0 and `gcloud` CLI.

## Quick Start (Zero-Cost Dry Run)

```bash
cp terraform.tfvars.example terraform.tfvars
# Edit terraform.tfvars with your sandbox project_id (keep all enable_* flags false)
terraform init
terraform plan
```

## Enabling Billable Inspection Resources (Sandbox Only)

Flip the flags in `terraform.tfvars` only when you are ready to test and plan to destroy immediately afterward:

```hcl
enable_ca_pool           = true
enable_tls_inspection    = true
enable_firewall_endpoint = true
```

Then run:

```bash
terraform apply
```

For the equivalent `gcloud` commands, inspect [`gcloud-commands.sh`](./gcloud-commands.sh).

## Client Trust Verification

1. Export the Root CA certificate from CA Service:
   ```bash
   gcloud privateca roots describe ngfw-tls-lab-root-ca \
     --pool=ngfw-tls-lab-ca-pool \
     --location=us-central1 \
     --format="value(pemCaCertificates)" > lab-root-ca.pem
   ```
2. Install `lab-root-ca.pem` into the trust store of a test VM in `us-central1-a` (same zone as the firewall endpoint).
3. Test an outbound HTTPS request from that VM (HTTP/1.1, since HTTP/2 and QUIC/HTTP/3 are not supported with TLS inspection):
   ```bash
   curl --http1.1 -v --cacert lab-root-ca.pem https://example.com
   ```
4. Confirm in `curl -v` output that the server certificate issuer chains to your Cloud NGFW intermediate CA / lab Root CA, and check Cloud Logging for firewall policy inspection logs.

## Teardown (Stop All Billing)

Always destroy all lab resources when finished:

```bash
terraform destroy
```

Verify in the Google Cloud Console or via `gcloud` that **zero** firewall endpoint associations, firewall endpoints, TLS inspection policies, and CA Service roots/pools remain in your sandbox project and organization.

## Official Google Cloud Sources

- TLS inspection overview: https://docs.cloud.google.com/firewall/docs/about-tls-inspection
- Set up TLS inspection: https://docs.cloud.google.com/firewall/docs/setup-tls-inspection
- Use network firewall policies: https://docs.cloud.google.com/firewall/docs/use-network-firewall-policies
- Configure intrusion detection and prevention: https://docs.cloud.google.com/firewall/docs/configure-intrusion-prevention
- Configure firewall endpoints & associations: https://docs.cloud.google.com/firewall/docs/configure-firewall-endpoints
- Cloud NGFW pricing: https://cloud.google.com/firewall/pricing
- Certificate Authority Service pricing: https://cloud.google.com/certificate-authority-service/pricing
- Certificate Manager pricing: https://cloud.google.com/certificate-manager/pricing
- Terraform Google Provider docs: https://registry.terraform.io/providers/hashicorp/google/latest/docs
