# GCP Backend Buckets: Cloud Storage Frontends and Safe Lab

This lab demonstrates official Google Cloud Application Load Balancer **backend buckets** using Terraform and `gcloud`. All opt-in flags default to `false` so running `terraform plan` or `terraform apply` out of the box creates **zero billable resources**.

## What This Lab Covers

- Using Cloud Storage buckets as backends for an Application Load Balancer to serve static content (images, video, and static web assets) rather than dynamic HTTP(S) workloads (which belong on backend services).
- Official load balancer support list for backend buckets:
  - Global external Application Load Balancer
  - Classic Application Load Balancer
  - Regional external Application Load Balancer
  - Cross-region internal Application Load Balancer
  - Regional internal Application Load Balancer
- URL map path-prefix routing: sending `/love-to-fetch/*` to one Cloud Storage bucket (`us-east1`) and all other paths to a default Cloud Storage bucket (`europe-north1`).
- Optional Cloud CDN enablement on backend buckets (`enable_cdn` and `cdn_policy`) for cache modes, signed URLs, cache invalidation, and caching objects larger than 10 MiB.
- Safe-by-default Terraform flags and a dry-run (`EXECUTE=0`) `gcloud` CLI walkthrough.

## Cost and Safety Warning

- Every `enable_*` variable defaults to `false`. With defaults, Terraform creates **0 resources** and incurs **\$0**.
- If you opt in (`enable_bucket`, `enable_backend_bucket`, `enable_url_map`, `enable_load_balancer`, `enable_cloud_cdn`), Google Cloud bills for Cloud Storage, forwarding rules, load balancer data processing, reserved static IP addresses (if unused), and Cloud CDN egress/fill charges.
- `enable_public_bucket_read` defaults to `false` and `public_access_prevention` defaults to `enforced`. Never store sensitive data in a publicly readable bucket.
- Always run `terraform destroy` when finished testing.

## Quick Start (Zero-Cost Validation)

```bash
cd lab
terraform init -backend=false
terraform validate
terraform fmt -check
```

## Opt-In Deployment (Your Own Sandbox Project)

1. Copy the example variables file:

   ```bash
   cp terraform.tfvars.example terraform.tfvars
   ```

2. Edit `terraform.tfvars`, set `project_id`, and enable only the stages you want to test:
   - `enable_project_services = true`
   - `enable_bucket = true`
   - `enable_backend_bucket = true`
   - `enable_url_map = true`
   - `enable_load_balancer = true`
   - `enable_cloud_cdn = true` (optional)
   - `enable_public_bucket_read = true` (optional, non-sensitive test files only)

3. Plan and apply:

   ```bash
   terraform init
   terraform plan
   terraform apply
   ```

4. Clean up when done:

   ```bash
   terraform destroy
   ```

## Dry-Run `gcloud` Walkthrough

By default, `cli-walkthrough.sh` runs with `EXECUTE=0` and prints commands without calling Google Cloud APIs:

```bash
bash cli-walkthrough.sh
```

To execute against your own sandbox project:

```bash
EXECUTE=1 PROJECT_ID="your-gcp-project-id" \
  BUCKET_1_NAME="your-unique-default-bucket" \
  BUCKET_2_NAME="your-unique-fetch-bucket" \
  bash cli-walkthrough.sh
```

## Official Google Cloud Sources

- Backend buckets overview: https://docs.cloud.google.com/load-balancing/docs/backend-bucket
- Set up an external Application Load Balancer with Cloud Storage buckets: https://docs.cloud.google.com/load-balancing/docs/https/ext-load-balancer-backend-buckets
- Load balancer resource model: https://docs.cloud.google.com/load-balancing/docs/load-balancer-resource-model
- URL map concepts: https://docs.cloud.google.com/load-balancing/docs/url-map-concepts
- Host a static website in Cloud Storage: https://docs.cloud.google.com/storage/docs/hosting-static-website
- Cloud Storage caching: https://docs.cloud.google.com/storage/docs/caching
- Set up Cloud CDN with a backend bucket: https://docs.cloud.google.com/cdn/docs/setting-up-cdn-with-bucket
- Load balancing quotas and limits: https://docs.cloud.google.com/load-balancing/docs/quotas
- `gcloud compute backend-buckets` reference: https://docs.cloud.google.com/sdk/gcloud/reference/compute/backend-buckets
- `gcloud compute backend-buckets create` reference: https://docs.cloud.google.com/sdk/gcloud/reference/compute/backend-buckets/create
- Cloud Load Balancing pricing: https://cloud.google.com/load-balancing/pricing
- Cloud Storage pricing: https://cloud.google.com/storage/pricing
