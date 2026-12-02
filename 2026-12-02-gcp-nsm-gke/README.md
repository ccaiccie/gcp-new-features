# Network Services Monitoring for GKE (Preview) — Safe-by-Default Lab

This lab accompanies the Network Technician lecture on **Network Services Monitoring for GKE (Preview)**, a Network Intelligence Center module that visualizes Layer 4 data-plane telemetry with App Hub service context, a one-hop service dependency map, and drill-down links to VPC Flow Logs, Flow Analyzer, and Connectivity Tests.

> **Cost and Safety Warning:** Do **not** create GKE clusters, node pools, or enable VPC Flow Logs unless you explicitly opt in and accept the Google Cloud charges. GKE clusters (`e2-standard-4` or larger), Cloud Monitoring/Telemetry ingestion, and VPC Flow Logs can incur real charges. Every `enable_*` flag in this Terraform configuration defaults to `false`, and `cli-walkthrough.sh` defaults to `EXECUTE=0` (dry-run).

## Preview / Pre-GA Notice

Per the official Google Cloud documentation, Network Services Monitoring is in **Preview** and is subject to the **Pre-GA Offerings Terms** in the General Service Terms section of the Service Specific Terms. Pre-GA products are available "as is" and might have limited support.

## What Is Included

- `versions.tf` — Terraform (`>= 1.5.0`) and `hashicorp/google` (`~> 6.0`) version constraints.
- `variables.tf` — Safe-by-default variables (`enable_apis`, `enable_network`, `enable_flow_logs`, `enable_gke_cluster`, `enable_connectivity_test` all default to `false`).
- `main.tf` — Opt-in Terraform resources for required APIs, a dedicated VPC/subnet with optional Flow Logs, a GKE cluster scaffold meeting documented ambient-networking prerequisites, and an example Connectivity Test.
- `outputs.tf` — Prints safety flag states, required Kubernetes namespace labels, documented IAM viewer roles, and next `gcloud`/`kubectl` commands.
- `terraform.tfvars.example` — Template variable file with all flags set to `false`.
- `cli-walkthrough.sh` — Safe dry-run (`EXECUTE=0`) script covering API enablement, ambient cluster creation, DaemonSet verification, namespace enrollment labels, and connection-drop triage.
- `.gitignore` — Excludes Terraform state, `.tfvars`, credentials, keys, and VM artifacts.

## Documented Prerequisites (Per Official Docs)

Before opting in to deploy GKE ambient networking and Network Services Monitoring:

- **GKE version:** `1.36.4-gke.1391000` or later
- **Google Cloud CLI version:** `592.0.0` or later
- **Cluster features:** GKE Dataplane V2, machine type `e2-standard-4` or larger, Fleet membership, Gateway API (`standard`), and Workload Identity (`PROJECT_ID.svc.id.goog`)
- **Regional support:** Cluster created in a region supported by Regional Cloud Service Mesh
- **Required APIs for Layer 4 metrics:** Telemetry API (`telemetry.googleapis.com`) and Cloud Monitoring API (`monitoring.googleapis.com`), along with the ambient-networking prerequisite APIs
- **Namespace labels:**
  - `networking.gke.io/dataplane-mode=ambient`
  - `networking.gke.io/ambient-network-metrics=enabled`
- **IAM roles to view resources and details:**
  - `roles/monitoring.viewer` (Monitoring Viewer)
  - `roles/apphub.viewer` (App Hub Viewer)
  - `roles/container.viewer` (Kubernetes Engine Viewer)

## Quick Safe Validation (Zero Billable Resources)

```bash
terraform fmt -check
terraform init -backend=false
terraform validate
```

To inspect the dry-run CLI commands without touching Google Cloud:

```bash
bash ./cli-walkthrough.sh
```

## Optional Deployment (Opt-In Only)

1. Copy `terraform.tfvars.example` to `terraform.tfvars` and set `project_id` and `region`.
2. Flip only the `enable_*` flags you intentionally want to deploy to `true`.
3. Run `terraform plan` and review every resource before running `terraform apply`.
4. Run `terraform destroy` (and delete any CLI-created clusters or namespaces) as soon as you finish testing.

## Official Google Cloud Sources

- [Announcement: Network Services Monitoring: GKE network diagnostics](https://cloud.google.com/blog/products/networking/network-services-monitoring-gke-network-diagnostics)
- [Network Services Monitoring overview](https://docs.cloud.google.com/network-intelligence-center/docs/network-services-monitoring/overview)
- [View resources and metrics](https://docs.cloud.google.com/network-intelligence-center/docs/network-services-monitoring/view-resources)
- [Prepare GKE ambient networking](https://docs.cloud.google.com/kubernetes-engine/docs/how-to/prepare-ambient-networking)
- [VPC Flow Logs](https://docs.cloud.google.com/vpc/docs/flow-logs)
- [Using VPC Flow Logs](https://docs.cloud.google.com/vpc/docs/using-flow-logs)
- [App Hub overview](https://docs.cloud.google.com/app-hub/docs/overview)
- [Connectivity Tests overview](https://docs.cloud.google.com/network-intelligence-center/docs/connectivity-tests/concepts/overview)
- [Network Intelligence Center overview](https://docs.cloud.google.com/network-intelligence-center/docs/overview)
