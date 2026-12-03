# GCP Packet Mirroring Safe-by-Default Lab

This lab accompanies the official-docs lesson on **Google Cloud VPC Packet Mirroring**.

## Cost and Safety First

- **Zero billable resources by default:** Every `enable_*` variable in `variables.tf` defaults to `false`. Running `terraform init`, `terraform validate`, `terraform plan`, or `terraform apply` with default settings creates **zero** cloud resources.
- **Dry-run CLI script:** `cli-walkthrough.sh` defaults to `EXECUTE=0` and only prints the official `gcloud compute packet-mirrorings` commands without executing them.
- **Documentation addressing:** All example CIDRs use RFC 5737 documentation ranges (`192.0.2.0/24`, `198.51.100.0/24`).

If you later opt in by setting `enable_* = true` in a sandbox GCP project, remember that Packet Mirroring incurs charges for mirrored data volume, collector VMs, internal passthrough Network Load Balancer resources, and any inter-zone mirrored egress traffic. Always tear down resources immediately after testing.

## Files in This Lab

- `versions.tf` — Terraform and Google provider version constraints.
- `variables.tf` — Input variables with all `enable_*` flags defaulting to `false`.
- `main.tf` — Opt-in VPC network, subnets, collector firewall rules (including GCP health check probe ranges `130.211.0.0/22` and `35.191.0.0/16`), internal passthrough NLB (`session_affinity = "NONE"`, `is_mirroring_collector = true`), and `google_compute_packet_mirroring` policy (priority `1000`).
- `outputs.tf` — Safe outputs that return `null` when resources are disabled.
- `terraform.tfvars.example` — Sample RFC 5737 variable values.
- `cli-walkthrough.sh` — Verified `gcloud compute packet-mirrorings` lifecycle script (`EXECUTE=0` by default).
- `.gitignore` — Excludes Terraform state, `.tfvars`, credentials, and local VM artifacts.

## Offline Validation (Zero Cost)

```bash
terraform fmt -check
terraform init -backend=false
terraform validate
bash cli-walkthrough.sh
```

## Official Documentation References

- Packet Mirroring: https://docs.cloud.google.com/vpc/docs/packet-mirroring
- Use Packet Mirroring: https://docs.cloud.google.com/vpc/docs/using-packet-mirroring
- VPC networks overview: https://docs.cloud.google.com/vpc/docs/vpc
- VPC quotas (Packet Mirroring section): https://docs.cloud.google.com/vpc/docs/quota
