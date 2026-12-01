# Google Cloud DNS Forwarding Zones & Server Policies — Safe-by-Default Lab

This lab accompanies the Network Technician lecture on **Google Cloud DNS forwarding zones** and **DNS server policies**.

## Safety & Cost Warning

- **Safe by default:** Every `enable_*` flag in `variables.tf` defaults to `false`. Running `terraform init`, `terraform validate`, `terraform plan`, or even `terraform apply` with default variables creates **zero Google Cloud resources** and incurs **zero cost**.
- **CLI dry-run by default:** `cli-walkthrough.sh` defaults to `EXECUTE=0` and only prints commands until you explicitly pass `EXECUTE=1`.
- **No billable hybrid infra:** This lab does not create Cloud VPN, Cloud Interconnect, VMs, external IPs, Cloud NAT, or extra VPC networks.
- **Documentation addresses only:** Example targets use RFC 1918 (`10.250.0.53`, `172.16.10.53`) and RFC 5737 (`192.0.2.53`) documentation ranges—never real on-premises servers.
- **Pricing pointer:** If you opt in and create managed zones or configure FQDN forwarding targets (whose internal resolution counts as billed Cloud DNS queries), review current rates on the [official Cloud DNS pricing page](https://cloud.google.com/dns/pricing) and tear down resources when finished.

## Files

| File | Purpose |
| --- | --- |
| `versions.tf` | Terraform `>= 1.5.0` and `hashicorp/google` provider configuration |
| `variables.tf` | Opt-in `enable_*` flags (all `false`), target lists, and routing-path validation |
| `main.tf` | `google_dns_managed_zone` (`forwarding_config`) and `google_dns_policy` resources |
| `outputs.tf` | Safe outputs and `35.199.192.0/19` source-range reminder |
| `terraform.tfvars.example` | Example variable file using documentation IP addresses |
| `cli-walkthrough.sh` | Safe `gcloud` walkthrough (`EXECUTE=0` dry-run by default) |
| `.gitignore` | Prevents committing `.terraform/`, state files, `terraform.tfvars`, keys, or VM images |

## Quick Validation (Offline / Zero Cost)

```bash
cd lab
terraform fmt -check
terraform init -backend=false
terraform validate
```

## Opt-In Usage (Your Own GCP Project)

1. Copy `terraform.tfvars.example` to `terraform.tfvars`.
2. Set `project_id` and `existing_vpc_self_link` to your own project and VPC.
3. Flip `enable_forwarding_zone = true` and/or `enable_dns_server_policy = true`.
4. Run `terraform plan` first, then `terraform apply`.
5. Remember to allow TCP/UDP port 53 ingress from `35.199.192.0/19` and return routes to `35.199.192.0/19` for Type 1 / Type 2 private targets.
6. Tear down with `terraform destroy` when done.

## Official Documentation Sources

- [Google Cloud DNS Forwarding Zones](https://cloud.google.com/dns/docs/zones/forwarding-zones)
- [Google Cloud DNS Server Policies Overview](https://cloud.google.com/dns/docs/server-policies-overview)
- [Google Cloud DNS Quotas and Limits](https://cloud.google.com/dns/docs/quotas)
- [Google Cloud DNS Pricing](https://cloud.google.com/dns/pricing)
- [Terraform `google_dns_managed_zone`](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/dns_managed_zone)
- [Terraform `google_dns_policy`](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/dns_policy)
