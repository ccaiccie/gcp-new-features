# Google Cloud Zonal Network Endpoint Groups (NEGs) — Safe-by-Default Lab

This lab demonstrates how to plan, create, inspect, and clean up Google Cloud **zonal network endpoint groups (NEGs)** (`GCE_VM_IP_PORT` and `GCE_VM_IP`) using Terraform and the `gcloud` CLI, strictly following the official Google Cloud documentation.

## Cost and Safety Warning

- **Do not attach this lab to a production load balancer or modify production zonal NEGs.**
- Use a dedicated, non-production sandbox project.
- **Safe by default:** Every `enable_*` variable in Terraform defaults to `false`, so `terraform plan` and `terraform apply` create **zero billable resources** unless you explicitly opt in.
- **Dry-run by default:** `cli-walkthrough.sh` defaults to `EXECUTE=0` and only prints commands until you explicitly run `EXECUTE=1 ./cli-walkthrough.sh`.
- Always run `terraform destroy` when finished if you enabled any Compute Engine VM or load-balancing resources.

## What This Lab Covers

- Creating an isolated custom-mode VPC network and subnet (zonal NEGs cannot use legacy networks).
- Creating a `GCE_VM_IP_PORT` zonal NEG with a `default_port` for proxy-based load balancers (Application Load Balancers and proxy Network Load Balancers).
- Creating a centralized HTTP health check with `USE_SERVING_PORT` (`--use-serving-port`).
- Creating a `GCE_VM_IP` zonal NEG (without `default_port`) for passthrough Network Load Balancers.
- Optionally creating a small `e2-micro` Compute Engine VM in the same zone and subnet and registering its primary internal IPv4 endpoint in the enabled zonal NEG(s).
- Walking through the official `gcloud compute network-endpoint-groups` create, update, list, describe, list-network-endpoints, attach, detach, and delete lifecycle.

## Prerequisites

- [Terraform](https://developer.hashicorp.com/terraform/install) `>= 1.5.0`
- [Google Cloud CLI (`gcloud`)](https://docs.cloud.google.com/sdk/docs/install) (for running `cli-walkthrough.sh` live)
- A non-production Google Cloud project with the Compute Engine API enabled (only needed if you opt in to creating resources)

## Safe-by-Default Terraform Usage

1. Copy the example variables file:
   ```bash
   cp terraform.tfvars.example terraform.tfvars
   ```
2. Validate locally without creating any cloud resources:
   ```bash
   terraform fmt -check
   terraform init -backend=false
   terraform validate
   ```
3. To opt in inside a non-production sandbox project, edit `terraform.tfvars` to set `project_id` and flip only the `enable_*` flags you want to test, then run:
   ```bash
   terraform init
   terraform plan
   terraform apply
   ```
4. Tear down all lab resources when done:
   ```bash
   terraform destroy
   ```

## Safe-by-Default `gcloud` CLI Walkthrough

Inspect the full command sequence safely in dry-run mode (`EXECUTE=0` is the default):

```bash
bash ./cli-walkthrough.sh
```

To run against an isolated non-production project (ensure the VPC network, subnet, VM, and backend service exist first):

```bash
EXECUTE=1 PROJECT_ID="your-nonprod-lab-project-id" bash ./cli-walkthrough.sh
```

## Official Google Cloud Documentation

- [Network endpoint groups overview](https://docs.cloud.google.com/load-balancing/docs/negs)
- [Zonal network endpoint groups overview](https://docs.cloud.google.com/load-balancing/docs/negs/zonal-neg-concepts)
- [Set up zonal NEGs](https://docs.cloud.google.com/load-balancing/docs/negs/setting-up-zonal-negs)
- [gcloud compute network-endpoint-groups](https://docs.cloud.google.com/sdk/gcloud/reference/compute/network-endpoint-groups)
- [gcloud compute network-endpoint-groups create](https://docs.cloud.google.com/sdk/gcloud/reference/compute/network-endpoint-groups/create)
- [Backend services overview](https://docs.cloud.google.com/load-balancing/docs/backend-service)
