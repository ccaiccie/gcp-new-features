# Google Cloud Service Extensions — Safe-by-Default Terraform & gcloud Practice Lab

This lab demonstrates how to attach **Google Cloud Service Extensions** (`LbTrafficExtension`, `LbRouteExtension`, `AuthzExtension`, and `LbEdgeExtension`) to supported Application Load Balancers using Terraform and `gcloud`.

## Safe-by-Default Design (Zero Cost Until Opt-In)

All resource creation flags default to **`false`**:

- `enable_load_balancer = false`
- `enable_service_extension = false`
- `enable_route_extension = false`
- `enable_authz_extension = false`

Running `terraform init` and `terraform plan` (or even `terraform apply`) with default values creates **zero billable Google Cloud resources**. You do not need a production project or a live callout service unless you explicitly opt in.

> **Cost Warning:** Once you opt in by setting `enable_load_balancer = true` and any extension flag to `true`, Cloud Load Balancing forwarding rules, Service Extensions invocations, and any callout backend compute can incur charges until deleted. Always run `terraform destroy` (or the `gcloud` delete commands below) when finished.

## Prerequisites

- Terraform `>= 1.5.0`
- Google Cloud SDK (`gcloud`) if using the CLI templates in `gcloud/`
- A sandbox Google Cloud project (only required if you explicitly opt in)
- Required APIs enabled when opting in:
  ```bash
  gcloud services enable compute.googleapis.com networkservices.googleapis.com
  ```

## Step 1: Safe-by-Default Verification (Zero Resources)

```bash
cp terraform.tfvars.example terraform.tfvars
terraform init
terraform plan
```

Expected result: `No changes. Your infrastructure matches the configuration.` (0 to add, 0 to change, 0 to destroy).

## Step 2: Optional Opt-In Deployment (Sandbox Project Only)

Edit `terraform.tfvars` (never commit it — it is listed in `.gitignore`):

```hcl
project_id               = "your-sandbox-project-id"
region                   = "us-west1"
enable_load_balancer     = true
enable_service_extension = true
fail_open                = false
```

Then review the plan before applying:

```bash
terraform plan
terraform apply
```

### Key Official Constraints Reflected in This Lab

- **Supported load balancers only:** Service Extensions are not supported on classic Application Load Balancers. This lab uses a **Regional Internal Application Load Balancer** (`INTERNAL_MANAGED`).
- **One of each extension per forwarding rule:** A forwarding rule can have at most one `LbEdgeExtension`, one `LbRouteExtension`, one `LbTrafficExtension`, and one authorization extension.
- **Same-project callout backend:** Callout backend services must be in the **same project** as the forwarding rule; cross-project referencing is not supported.
- **`fail_open` default is `false`:** If the callout fails or times out, the proxy stops processing and returns HTTP 500 (or resets the stream if response headers were already sent).

## Step 3: Equivalent `gcloud` Import & Verification Commands

Sample YAML files matching the official Google Cloud documentation are provided under `gcloud/`:

- `gcloud/edge-extension.yaml` (Global external Application Load Balancer, plugin)
- `gcloud/route-extension.yaml` (Regional ALB, callout)
- `gcloud/authz-extension.yaml` (Regional ALB, `EXT_AUTHZ_GRPC` or `EXT_PROC_GRPC`)
- `gcloud/traffic-extension.yaml` (Regional ALB, callout)

Replace `PROJECT_ID`, `REGION`, and resource names in the YAML files before importing:

```bash
# Import a route extension
gcloud service-extensions lb-route-extensions import svc-ext-lab-route \
  --source=gcloud/route-extension.yaml \
  --location=us-west1

# Import an authorization extension
gcloud service-extensions authz-extensions import svc-ext-lab-authz \
  --source=gcloud/authz-extension.yaml \
  --location=us-west1

# Import a traffic extension
gcloud service-extensions lb-traffic-extensions import svc-ext-lab-traffic \
  --source=gcloud/traffic-extension.yaml \
  --location=us-west1

# Verify configured extensions
gcloud service-extensions lb-route-extensions list --location=us-west1
gcloud service-extensions authz-extensions list --location=us-west1
gcloud service-extensions lb-traffic-extensions list --location=us-west1
```

## Step 4: Destroy & Cleanup (Stop All Billing)

### Terraform Cleanup

```bash
terraform destroy
```

Verify zero remaining resources in Terraform state:

```bash
terraform state list
```

### `gcloud` Cleanup (if you imported YAML files manually)

```bash
gcloud service-extensions lb-traffic-extensions delete svc-ext-lab-traffic --location=us-west1
gcloud service-extensions authz-extensions delete svc-ext-lab-authz --location=us-west1
gcloud service-extensions lb-route-extensions delete svc-ext-lab-route --location=us-west1
```

## Official Documentation References

- [Cloud Load Balancing and Cloud CDN extensions overview](https://docs.cloud.google.com/service-extensions/docs/lb-extensions-overview)
- [Configure a route extension](https://docs.cloud.google.com/service-extensions/docs/configure-route-extensions)
- [Configure an authorization extension](https://docs.cloud.google.com/service-extensions/docs/configure-authorization-extensions)
- [Configure a traffic extension](https://docs.cloud.google.com/service-extensions/docs/configure-traffic-extensions)
- [Service Extensions quotas and limits](https://docs.cloud.google.com/service-extensions/docs/quotas)
- [Service Extensions pricing](https://docs.cloud.google.com/service-extensions/pricing)
- [Terraform `google_network_services_lb_traffic_extension`](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/network_services_lb_traffic_extension)
