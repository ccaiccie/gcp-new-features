# Google Cloud Media CDN — Safe-by-Default Lab

This lab accompanies the Network Technician lecture on **Google Cloud Media CDN**. It provides a safe-by-default Terraform blueprint and a dry-run `gcloud` CLI walkthrough (`EXECUTE=0` by default) so you can inspect, plan, and validate Media CDN resource definitions without creating any billable Google Cloud resources unless you explicitly opt in.

## Cost and Safety Warning

**Do not deploy Media CDN services, origins, keysets, certificates, Cloud Storage buckets, or Cloud Armor policies unless you explicitly opt in and understand Google Cloud billing.**

- Every `enable_*` variable in `variables.tf` defaults to `false`.
- Running `terraform plan` or `terraform apply` with defaults creates **zero billable resources**.
- Running `./cli-walkthrough.sh` with default `EXECUTE=0` prints the documented `gcloud` commands without executing them.
- Deleting an `EdgeCacheService` permanently releases its assigned Anycast IPv4 and IPv6 addresses.
- Never place confidential, sensitive, or personally identifiable information (PII) in URL paths or query parameters.

## What This Lab Covers

- Enabling required APIs (`networkservices.googleapis.com` and `certificatemanager.googleapis.com`) when opted in.
- Defining an `EdgeCacheOrigin` (`google_network_services_edge_cache_origin`) pointing to a Cloud Storage bucket or external HTTP/2 origin, with optional failover and retry conditions.
- Defining an optional `EdgeCacheKeyset` (`google_network_services_edge_cache_keyset`) with Ed25519 public key placeholders for signed requests.
- Defining an `EdgeCacheService` (`google_network_services_edge_cache_service`) with host rules, priority-ordered path matchers (`/**.m3u8` / `/**.mpd` manifests vs. `/**.ts` / `/**.m4s` segments), cache modes, dynamic compression, and request logging.
- Inspecting and invalidating cache via documented `gcloud edge-cache` CLI commands in `cli-walkthrough.sh`.

## Files

- `versions.tf` — Terraform and `hashicorp/google` provider version constraints.
- `variables.tf` — Safe-by-default feature flags (`enable_* = false`) and configurable parameters.
- `main.tf` — Conditional Media CDN resources gated by `enable_*` flags.
- `outputs.tf` — Planned configuration summary and conditional resource outputs.
- `terraform.tfvars.example` — Example variable values (all `enable_*` flags remain `false`).
- `cli-walkthrough.sh` — Dry-run (`EXECUTE=0`) `gcloud` CLI command reference.
- `.gitignore` — Excludes local Terraform state, variables, keys, and temporary files.

## Quick Verification (Zero Cost)

```bash
terraform fmt -check
terraform init -backend=false
terraform validate
```

To review the dry-run CLI commands without modifying any project:

```bash
bash cli-walkthrough.sh
```

## Official Documentation References

- Media CDN overview: https://docs.cloud.google.com/media-cdn/docs/overview
- Choose a CDN product: https://docs.cloud.google.com/media-cdn/docs/choose-cdn-product
- Origins overview: https://docs.cloud.google.com/media-cdn/docs/origins
- Configure service routes: https://docs.cloud.google.com/media-cdn/docs/routing
- Configure caching behavior: https://docs.cloud.google.com/media-cdn/docs/caching
- Invalidate cached content: https://docs.cloud.google.com/media-cdn/docs/cache-invalidation
- SSL (TLS) Certificates: https://docs.cloud.google.com/media-cdn/docs/ssl-certificates
- Configure security policies: https://docs.cloud.google.com/media-cdn/docs/security-policies
- Use signed requests: https://docs.cloud.google.com/media-cdn/docs/signed-requests
- Keys overview: https://docs.cloud.google.com/media-cdn/docs/keys-overview
- Request logging overview: https://docs.cloud.google.com/media-cdn/docs/logging
- Monitor the Media CDN service: https://docs.cloud.google.com/media-cdn/docs/monitor
- Set up a Media CDN service (Quickstart): https://docs.cloud.google.com/media-cdn/docs/quickstart
