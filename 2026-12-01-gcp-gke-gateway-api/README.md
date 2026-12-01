# GKE Gateway API Safe-by-Default Lab

> **COST AND SAFETY WARNING**
> Do **not** attach this lab to a production GKE cluster, and do **not** create a public Gateway on a live cluster.
> By default, every Terraform `enable_*` variable is `false` (zero billable resources created on `terraform apply`), and `cli-walkthrough.sh` runs in dry-run mode (`EXECUTE=0`).

This lab accompanies the Network Technician lecture **GKE Gateway API: GatewayClasses, HTTPRoutes and Safe Lab**. It demonstrates how a network technician plans, enables, and validates the GKE Gateway API using documented Google Cloud resources:

- VPC-native network and a `REGIONAL_MANAGED_PROXY` proxy-only subnet (required for regional and cross-region GatewayClasses such as `gke-l7-rilb` and `gke-l7-regional-external-managed`).
- A GKE cluster configured with Gateway API Standard release channel (`CHANNEL_STANDARD`), VPC-native networking, and `HttpLoadBalancing` enabled.
- Sample Kubernetes manifests for an internal regional `Gateway` (`gke-l7-rilb`), an `HTTPRoute`, a `HealthCheckPolicy`, and a `GCPGatewayPolicy`.
- A dry-run-by-default `cli-walkthrough.sh` script covering the documented `gcloud` and `kubectl` verification commands.

## Repository Contents

- `versions.tf` - Terraform and Google provider version constraints.
- `variables.tf` - Input variables with all `enable_*` flags defaulting to `false`.
- `main.tf` - Opt-in VPC, proxy-only subnet, and VPC-native GKE cluster with Gateway API Standard channel.
- `outputs.tf` - Safe outputs reporting active flags and planned resource names.
- `terraform.tfvars.example` - Example variable file (copy to `terraform.tfvars` locally; never commit real project IDs or secrets).
- `cli-walkthrough.sh` - Documented `gcloud` and `kubectl` commands (`EXECUTE=0` dry-run default).
- `manifests/` - Example YAML manifests for `Gateway`, `HTTPRoute`, `HealthCheckPolicy`, and `GCPGatewayPolicy`.

## Quick Validation (Zero Cost, No Cloud Credentials Required)

```bash
terraform fmt -check
terraform init -backend=false
terraform validate
bash cli-walkthrough.sh
```

## Opt-In Deployment (Incurs Google Cloud Charges)

Per the official Google Cloud docs, the single-cluster Gateway controller is included at no additional charge with GKE Standard and Autopilot, while the GKE cluster and any Compute Engine load balancer resources provisioned through the Gateway controller are billed to your Google Cloud project.

Only if you have a dedicated, non-production sandbox project:

1. Copy `terraform.tfvars.example` to `terraform.tfvars` and set your sandbox `project_id`, `region`, and `zone`.
2. Explicitly set `enable_network = true`, `enable_proxy_only_subnet = true`, and `enable_gke_cluster = true` in `terraform.tfvars`.
3. Run `terraform init`, `terraform plan`, and `terraform apply`.
4. Review `cli-walkthrough.sh` and run with `EXECUTE=1` only after confirming your `kubectl` context points to your sandbox cluster.
5. Delete the Kubernetes `Gateway` resource first so the GKE Gateway controller cleans up the Google Cloud load balancer, then run `terraform destroy` to avoid orphaned resources and ongoing charges.

## Official Sources

- About Gateway API | GKE networking: https://docs.cloud.google.com/kubernetes-engine/docs/concepts/gateway-api
- Deploying Gateways | GKE networking: https://docs.cloud.google.com/kubernetes-engine/docs/how-to/deploying-gateways
- Configure Gateway resources using Policies | GKE networking: https://docs.cloud.google.com/kubernetes-engine/docs/how-to/configure-gateway-resources
- GatewayClass capabilities | GKE networking: https://docs.cloud.google.com/kubernetes-engine/docs/how-to/gatewayclass-capabilities
