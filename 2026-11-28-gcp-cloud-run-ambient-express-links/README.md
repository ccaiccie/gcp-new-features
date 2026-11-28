# Cloud Run Ambient Networking & Express Links (Preview) Lab

Practice lab for deploying two Google Cloud Run services in the same project and region, enabling **ambient networking (Preview)** with the `global` scope on the source service, and creating an **express link (Preview)** so the source service can call an IAM-protected destination over plain `http://` with zero authentication code.

> **Cost Warning:** Cloud Run charges for configured CPU and memory while instances run, preview billing for ambient features may change, and any VPC egress or Serverless VPC Access connector resources you add bill until deleted. Both services in this lab scale to zero when idle (`min_instance_count = 0`). Run the cleanup steps at the end to destroy everything.

## Terraform Provider Note

As of November 2026, the `hashicorp/google` and `hashicorp/google-beta` Terraform providers do not yet expose native resources or schema blocks for Cloud Run ambient networking or Network Services express links (both are in Preview).

This lab uses a clean hybrid workflow:
- **Terraform (`main.tf`)** enables the required APIs (`run.googleapis.com`, `networkservices.googleapis.com`, `trafficdirector.googleapis.com`), creates dedicated service accounts, grants `roles/trafficdirector.client`, `roles/cloudtrace.agent`, and `roles/run.invoker`, and deploys both Gen 2 Cloud Run services.
- **`gcloud beta` (`scripts/01-configure-ambient-and-link.sh`)** enables `--ambient-networking --ambient-scope=global` on the source service and creates the express link.

## Prerequisites

- A Google Cloud project with billing enabled.
- `terraform` (>= 1.5) and `gcloud` CLI (with `beta` components installed).
- Operator IAM roles on the project:
  - `roles/run.developer` (Cloud Run Developer)
  - `roles/iam.serviceAccountUser` (Service Account User)
  - `roles/networkservices.admin` (Network Services Admin)
  - `roles/serviceusage.serviceUsageAdmin` (or `roles/owner`) to enable APIs

## Step 1: (Optional) Build the Zero-Auth Caller Image

`src-caller/app.py` makes a plain `http://my-backend` request with zero OIDC or IAM code. Build and push it to Artifact Registry if you want to verify live HTTP responses end to end:

```bash
export PROJECT_ID="YOUR_GCP_PROJECT_ID"
export REGION="us-central1"

gcloud artifacts repositories create demo-repo \
  --repository-format=docker \
  --location="${REGION}" \
  --project="${PROJECT_ID}"

gcloud builds submit ./src-caller \
  --tag="${REGION}-docker.pkg.dev/${PROJECT_ID}/demo-repo/ambient-caller:v1" \
  --project="${PROJECT_ID}"
```

## Step 2: Deploy Base Infrastructure with Terraform

```bash
cp terraform.tfvars.example terraform.tfvars
# Edit terraform.tfvars with your project_id (and source_image if you built src-caller)

terraform init
terraform plan
terraform apply
```

## Step 3: Enable Ambient Networking and Create the Express Link

```bash
chmod +x scripts/01-configure-ambient-and-link.sh scripts/02-verify-and-cleanup.sh
PROJECT_ID="YOUR_GCP_PROJECT_ID" REGION="us-central1" ./scripts/01-configure-ambient-and-link.sh
```

Wait up to **2 minutes** for routing configuration to propagate to running source instances.

## Step 4: Verify With and Without the Express Link

```bash
PROJECT_ID="YOUR_GCP_PROJECT_ID" REGION="us-central1" ./scripts/02-verify-and-cleanup.sh
```

- **With the express link:** `ambient-caller` sends a plain `http://my-backend` request; the managed Envoy sidecar injects an OIDC ID token for `ambient-caller-sa` and forwards over HTTPS (one-way TLS) to `ambient-backend`, returning `HTTP 200`.
- **After deleting the express link:** the same plain `http://` call fails because no sidecar route or token injection exists.

> **Network Path Note:** This lab uses `INGRESS_TRAFFIC_ALL` on the destination so no VPC egress or connector is needed. If you change the destination to `internal` or `internal-and-cloud-load-balancing`, you must also route the source service through an authorized VPC using Direct VPC egress or a Serverless VPC Access connector with Private Google Access enabled.

## Step 5: Teardown / Destroy Everything

1. Delete the express link (if not already deleted in Step 4):
   ```bash
   gcloud beta network-services express-links delete caller-to-backend-link \
     --location=global \
     --project="YOUR_GCP_PROJECT_ID"
   ```
2. Destroy all Terraform-managed resources:
   ```bash
   terraform destroy
   ```
3. If you created an Artifact Registry repository in Step 1, delete it too:
   ```bash
   gcloud artifacts repositories delete demo-repo \
     --location="us-central1" \
     --project="YOUR_GCP_PROJECT_ID"
   ```

## Official Sources

- Configure ambient networking: https://docs.cloud.google.com/run/docs/configuring/ambient-networking
- Configure express links: https://docs.cloud.google.com/run/docs/configuring/express-links
- Cloud Run release notes: https://docs.cloud.google.com/run/docs/release-notes
- Cloud Run known issues: https://docs.cloud.google.com/run/docs/known-issues
- Authenticating service-to-service: https://docs.cloud.google.com/run/docs/authenticating/service-to-service
- Restrict network endpoint ingress: https://docs.cloud.google.com/run/docs/securing/ingress
- Govern agents with Agent Gateway on Cloud Run: https://docs.cloud.google.com/run/docs/securing/agent-gateway-cloud-run
