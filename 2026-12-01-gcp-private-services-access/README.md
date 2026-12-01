# Google Cloud Private Services Access: Safe-by-Default Lab

This lab demonstrates how to plan, configure, inspect, and safely unwind **Google Cloud private services access** using Terraform and the `gcloud` CLI, strictly following the official Google Cloud documentation.

## Cost and Safety Warning

- **Do not enable private services access on a production VPC or a production Google-managed service from this lab.**
- Allocated IP ranges and peered Google-managed services can be difficult to unwind. Per the official documentation, you must delete all managed service instances before deleting the private connection, and some services (such as Cloud SQL) wait up to **four days** before deleting service producer resources.
- Never delete the underlying VPC Network Peering directly; always delete the private connection via `gcloud services vpc-peerings delete` (or Terraform destroy of `google_service_networking_connection`).
- **Safe by default:** Every `enable_*` variable in Terraform defaults to `false`, and `cli-walkthrough.sh` defaults to `EXECUTE=0` (dry-run). Running `terraform apply` or `./cli-walkthrough.sh` with defaults creates **zero billable resources**.

## Pricing Note (Per Official Docs)

Per the official Google Cloud VPC pricing page, creating a private services access connection has no hourly or data charges for the connection itself. However, you are billed for:
1. Resources that you provision in the service producer's network (such as Cloud SQL, AlloyDB, Filestore, or Memorystore instances).
2. Data transfer traffic from your VMs to the service producer's network.

## Prerequisites & Required Permissions

- Terraform `>= 1.5.0`
- Google Cloud CLI (`gcloud`)
- A dedicated **non-production** Google Cloud project (only if you opt in to deploy)
- Project Owner or **Compute Network Admin** (`roles/compute.networkAdmin`) to allocate IP ranges and manage private connections
- Service Networking Service Agent (`roles/servicenetworking.serviceAgent`) automatically granted after enabling `servicenetworking.googleapis.com`

## 1. Validate the Terraform Lab (Zero Cloud Calls)

```bash
terraform fmt -check
terraform init -backend=false
terraform validate
```

## 2. Optional Deployment in a Non-Production Project

1. Copy `terraform.tfvars.example` to `terraform.tfvars`.
2. Set `project_id` to your dedicated non-production project.
3. Opt in selectively by setting the `enable_*` flags you want to test:
   - `enable_service_networking_api = true`
   - `enable_vpc = true`
   - `enable_allocated_range = true`
   - `enable_private_connection = true`
   - `enable_export_custom_routes = true` (optional, for hybrid connectivity)
   - `enable_peered_dns_domain = true` (optional; not supported by Cloud SQL)
4. Run `terraform plan` and review carefully before applying.

## 3. `gcloud` CLI Walkthrough (Dry-Run by Default)

Preview every official `gcloud` command without modifying any cloud resource:

```bash
bash ./cli-walkthrough.sh
```

To execute against a dedicated non-production project (only after verifying your variables):

```bash
EXECUTE=1 PROJECT_ID="your-nonprod-project-id" bash ./cli-walkthrough.sh
```

## Official Google Cloud Documentation

- Private services access: https://docs.cloud.google.com/vpc/docs/private-services-access
- Configure private services access: https://docs.cloud.google.com/vpc/docs/configure-private-services-access
- Private access options for services: https://docs.cloud.google.com/vpc/docs/private-access-options
- Virtual Private Cloud pricing: https://docs.cloud.google.com/vpc/pricing
- Cloud SQL Private IP configuration options: https://docs.cloud.google.com/sql/docs/mysql/private-ip
