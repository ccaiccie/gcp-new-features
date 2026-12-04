# Cloud Armor Network DDoS Protection and Edge Policies: Safe Lab

This safe-by-default lab demonstrates Google Cloud Armor network DDoS protection (`STANDARD`, `ADVANCED_PREVIEW`, and `ADVANCED`), regional `CLOUD_ARMOR_NETWORK` security policies, the regional Network Edge Security Service, and custom network edge rules including byte-offset filtering for regional external passthrough Network Load Balancers, protocol forwarding, and VMs with public IP addresses.

## Cost and Safety Warning

- **Zero billable resources by default:** Every `enable_*` variable in `variables.tf` defaults to `false`. Running `terraform plan` or `terraform apply` with defaults creates **zero** Google Cloud resources.
- **Cloud Armor Enterprise is a paid subscription:** Advanced network DDoS protection and custom rules for network edge security policies require an active **Cloud Armor Enterprise** subscription (Paygo or Annual) and an enrolled project. **This lab never enrolls a project in Cloud Armor Enterprise.**
- **Verify pricing before opting in:** Prices vary by tier, protected resource count, and outbound data processing volume. Always verify current pricing at [Google Cloud Armor pricing](https://cloud.google.com/armor/pricing) before enabling any flag.
- **No attack traffic:** Do not generate or simulate DDoS attack traffic against Google Cloud endpoints. Use `ADVANCED_PREVIEW` and rule `preview = true` to inspect telemetry safely.

## Prerequisites

1. A Google Cloud project **already enrolled in Cloud Armor Enterprise** (only required if you opt in to `enable_network_edge_policy`, `enable_network_edge_service`, or `enable_custom_rules_policy`).
2. Required IAM permissions for Network Edge Security Services:
   - `compute.networkEdgeSecurityServices.create`
   - `compute.networkEdgeSecurityServices.update`
   - `compute.networkEdgeSecurityServices.get`
   - `compute.networkEdgeSecurityServices.delete`
   - `compute.networkEdgeSecurityServices.list`
   (Plus `roles/compute.securityAdmin` for security policies and Cloud Monitoring metrics via `networksecurity.googleapis.com`.)
3. Terraform `>= 1.5.0` and Google Cloud CLI (`gcloud`) for the dry-run walkthrough.

## Key Official Limits

- Configured **per region** via a regional `CLOUD_ARMOR_NETWORK` policy attached to a regional `network-edge-security-service`.
- **Not supported** for VM instances using **Dynamic NICs**.
- **24-hour training period:** After enabling Advanced network DDoS protection, Cloud Armor builds a baseline over 24 hours to enhance mitigations with historical traffic.
- **Separate policy for custom rules:** You cannot add custom rules to the `CLOUD_ARMOR_NETWORK` policy used for Advanced network DDoS protection; create a separate `CLOUD_ARMOR_NETWORK` policy for custom rules and byte-offset user-defined fields (up to 8 user-defined fields per policy, 1–4 bytes each).
- **CLI/API-only removal for Network Edge Security Service:** You cannot remove a network edge security service in the Google Cloud console—you must detach or delete it via `gcloud` or the API before deleting the referenced security policy.

## Lab Files

| File | Purpose |
| --- | --- |
| `versions.tf` | Terraform and `hashicorp/google` provider constraints |
| `variables.tf` | All `enable_*` opt-in flags (default `false`) and RFC 5737 sample CIDRs |
| `main.tf` | Official `google_compute_region_security_policy`, `google_compute_network_edge_security_service`, and `google_compute_region_security_policy_rule` blocks |
| `outputs.tf` | Safety status and resource links (null when disabled) |
| `terraform.tfvars.example` | Safe starter variable file |
| `cli-walkthrough.sh` | Dry-run (`EXECUTE=0`) Google Cloud CLI walkthrough including create, preview, enforce, custom rules, byte-offset filtering, and safe removal order |
| `.gitignore` | Ignores Terraform state, `.terraform/`, keys, and VM images |

## Safe Validation (Creates Zero Resources)

```bash
terraform fmt -check
terraform init -backend=false
terraform validate
```

## Dry-Run CLI Walkthrough

```bash
bash cli-walkthrough.sh
```

By default `EXECUTE=0` prints every command without running it. Only set `EXECUTE=1` in your own Cloud Armor Enterprise–enrolled lab project after reviewing every command and current pricing.

## Mitigation Telemetry Log Filters (Cloud Logging)

Use these official Logs Explorer filters on `resource.type="network_security_policy"`:

```text
resource.type="network_security_policy"
jsonPayload.mitigationType="MITIGATION_STARTED"
```

```text
resource.type="network_security_policy"
jsonPayload.mitigationType="MITIGATION_ONGOING"
```

```text
resource.type="network_security_policy"
jsonPayload.mitigationType="MITIGATION_ENDED"
```

In `ADVANCED_PREVIEW` mode, `mitigation_type` values are prefixed with `PREVIEWED_` (for example, `PREVIEWED_MITIGATION_STARTED`), and `MITIGATION_ONGOING` events emit every 5 minutes.

## Official Sources

- [Configure advanced network DDoS protection](https://docs.cloud.google.com/armor/docs/advanced-network-ddos)
- [Configure network edge security policies](https://docs.cloud.google.com/armor/docs/network-edge-policies)
- [Cloud Armor Enterprise overview](https://docs.cloud.google.com/armor/docs/armor-enterprise-overview)
- [Google Cloud Armor overview](https://docs.cloud.google.com/armor/docs/cloud-armor-overview)
- [Security policy overview](https://docs.cloud.google.com/armor/docs/security-policy-overview)
- [Monitoring Google Cloud Armor](https://docs.cloud.google.com/armor/docs/monitoring)
- [Regional external passthrough Network Load Balancers](https://docs.cloud.google.com/load-balancing/docs/network/networklb-backend-service)
- [Protocol forwarding overview](https://docs.cloud.google.com/load-balancing/docs/protocol-forwarding)
- [gcloud compute security-policies create](https://docs.cloud.google.com/sdk/gcloud/reference/compute/security-policies/create)
- [gcloud compute security-policies update](https://docs.cloud.google.com/sdk/gcloud/reference/compute/security-policies/update)
- [gcloud compute network-edge-security-services](https://docs.cloud.google.com/sdk/gcloud/reference/compute/network-edge-security-services)
- [gcloud compute network-edge-security-services create](https://docs.cloud.google.com/sdk/gcloud/reference/compute/network-edge-security-services/create)
- [Google Cloud Armor pricing](https://cloud.google.com/armor/pricing)
- [Google Cloud Armor product page](https://cloud.google.com/security/products/armor)
- [Terraform: google_compute_region_security_policy](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/compute_region_security_policy)
- [Terraform: google_compute_network_edge_security_service](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/compute_network_edge_security_service)
