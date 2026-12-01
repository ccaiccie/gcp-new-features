# Google Cloud Private Service Connect — Safe-by-Default Terraform Lab

This Terraform lab accompanies the **Network Technician** class on **Google Cloud Private Service Connect (PSC)**.

## Safety Guardrail (Zero-Cost Default)

Both `enable_network` and `enable_psc` default to `false` in `variables.tf` and `terraform.tfvars.example`.

- A default `terraform plan` or `terraform apply` creates **0 resources**, **0 billable endpoints**, **0 forwarding rules**, and **0 public IP addresses**.
- You do **not** need to provision paid cloud resources to study the architecture or walk through the code.

> **Cost Warning:** Private Service Connect consumer endpoints (forwarding rules) and producer internal load balancers bill continuously by the hour until deleted — even when idle — and published-service endpoints also incur consumer data processing charges per GiB inbound and outbound. Always check the official [Google Cloud VPC Pricing](https://cloud.google.com/vpc/pricing) page before enabling resources, and run `terraform destroy` immediately after testing.

## What This Lab Defines

1. **Consumer and Producer VPCs (`enable_network = true`)**
   - `google_compute_network.consumer_vpc` + `google_compute_subnetwork.consumer_subnet` (`10.10.1.0/24`)
   - `google_compute_network.producer_vpc` + `google_compute_subnetwork.producer_subnet` (`10.20.1.0/24`)
   - Dedicated PSC NAT subnet `google_compute_subnetwork.producer_psc_nat` (`10.20.250.0/24`, `purpose = "PRIVATE_SERVICE_CONNECT"`, 252 usable NAT IPs)
2. **Producer Service Attachment Skeleton (`enable_network = true` and `enable_psc = true`)**
   - Regional TCP health check + internal passthrough Network Load Balancer backend service and forwarding rule (`load_balancing_scheme = "INTERNAL"`)
   - `google_compute_service_attachment.producer_attachment` configured with `connection_preference = "ACCEPT_MANUAL"` and a `consumer_accept_lists` block with `connection_limit`
3. **Consumer PSC Endpoint (`enable_network = true` and `enable_psc = true`)**
   - `google_compute_address.consumer_endpoint_ip` (`address_type = "INTERNAL"`, `purpose = "GCE_ENDPOINT"`)
   - `google_compute_forwarding_rule.consumer_psc_endpoint` (`load_balancing_scheme = ""` — required when targeting a service attachment)
4. **Optional Consumer Private DNS (`enable_dns = true`)**
   - `google_dns_managed_zone.consumer_private_zone` and an `A` record resolving `app.psc-lab.internal.` to the consumer endpoint internal IP

## Usage

### 1. Zero-Cost Dry Run (Recommended First)

```bash
cd lab
cp terraform.tfvars.example terraform.tfvars
# Edit terraform.tfvars to set your project_id (leave enable_network = false and enable_psc = false)
terraform init
terraform validate
terraform plan
```

Expected result with defaults: `No changes. Your infrastructure matches the configuration.` (0 resources to add).

### 2. Optional Provisioning (Incurs GCP Charges)

Only if you intentionally want to test live resources in a sandbox GCP project:

```bash
terraform plan -var="enable_network=true" -var="enable_psc=true" -var="enable_dns=true"
terraform apply -var="enable_network=true" -var="enable_psc=true" -var="enable_dns=true"
```

Verify the connection status and consumer endpoint details:

```bash
gcloud compute forwarding-rules describe psc-lab-consumer-endpoint --region=us-central1
gcloud compute service-attachments describe psc-lab-service-attachment --region=us-central1
```

## Destroy / Cleanup Guidance

Remove all lab resources immediately when finished so hourly forwarding rule and load balancer charges stop:

```bash
terraform destroy -var="enable_network=true" -var="enable_psc=true" -var="enable_dns=true"
```

Confirm zero leftover forwarding rules or service attachments in your sandbox project:

```bash
gcloud compute forwarding-rules list --regions=us-central1
gcloud compute service-attachments list --regions=us-central1
```

## Official Documentation References

- [Private Service Connect overview](https://cloud.google.com/vpc/docs/private-service-connect)
- [About published services](https://cloud.google.com/vpc/docs/about-vpc-hosted-services)
- [About accessing published services through endpoints](https://cloud.google.com/vpc/docs/about-accessing-vpc-hosted-services-endpoints)
- [Google Cloud VPC pricing](https://cloud.google.com/vpc/pricing)
- [Terraform `google_compute_forwarding_rule`](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/compute_forwarding_rule)
- [Terraform `google_compute_service_attachment`](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/compute_service_attachment)
- [Terraform `google_compute_address`](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/compute_address)
