# Google Cloud DNS DNSSEC — Safe-by-Default Lab

Intended repository path: `ccaiccie/gcp-new-features/2026-12-01-gcp-cloud-dns-dnssec`

## Safety and Cost Warning

- **Do not enable DNSSEC on a production Cloud DNS zone from this lab.**
- **Do not change production registrar DS records from this lab.**
- Every `enable_*` Terraform variable defaults to `false`, so `terraform plan` and `terraform apply` create **zero billable resources** unless you explicitly opt in.
- `cli-walkthrough.sh` defaults to `EXECUTE=0` (dry-run only), printing every `gcloud` command without modifying your Google Cloud project.
- If you opt in inside a non-production sandbox, Cloud DNS managed zones and queries are billed by Google Cloud; tear down the lab zone when finished.

## Files

- `versions.tf` — Terraform and `hashicorp/google` provider constraints.
- `variables.tf` — Safe-by-default feature flags (`enable_* = false`) and validated DNSSEC parameters (`on`/`off`/`transfer`, `nsec3`/`nsec`, supported KSK/ZSK algorithms, TTL capped at `259200` seconds).
- `main.tf` — Optional managed public zone, optional custom key specs, optional RFC 5737 sample `A` and `CAA` records, and optional delegated subdomain zone.
- `outputs.tf` — Lab safety status, assigned name servers, and DNSSEC state.
- `terraform.tfvars.example` — Example non-production variable file.
- `cli-walkthrough.sh` — Dry-run `gcloud dns` command walkthrough (`EXECUTE=0` by default).
- `.gitignore` — Excludes state files, local `.tfvars`, keys, `transaction.yaml`, and VM artifacts.

## Offline Validation (Zero Cloud Resources)

```bash
terraform fmt -check
terraform init -backend=false
terraform validate
bash cli-walkthrough.sh
```

## Official Google Cloud Documentation

- DNS Security Extensions (DNSSEC) overview: https://docs.cloud.google.com/dns/docs/dnssec
- Manage DNSSEC configuration: https://docs.cloud.google.com/dns/docs/dnssec-config
- Use advanced DNSSEC: https://docs.cloud.google.com/dns/docs/dnssec-advanced
- Migrate or transfer DNSSEC-enabled zones: https://docs.cloud.google.com/dns/docs/dnssec-migrate
- Cloud DNS overview: https://docs.cloud.google.com/dns/docs/overview
