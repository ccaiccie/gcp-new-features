# Google Cloud Service Connection Policies — Safe-by-Default Practice Lab

This lab demonstrates how a network administrator configures a **Google Cloud Service Connection Policy** using Terraform (`google_network_connectivity_service_connection_policy`) or the `gcloud` CLI so a supported managed service can automatically deploy Private Service Connect (PSC) endpoints in a consumer VPC network.

Intended repository path: `ccaiccie/gcp-new-features/2026-11-29-gcp-service-connection-policy`

---

## Cost Warning

> **Important:** Private Service Connect endpoints, service connection policies, and related managed-service resources bill until they are deleted, per the official Google Cloud pricing pages.
>
> Specifically, according to the [VPC Network Pricing](https://cloud.google.com/vpc/network-pricing) page:
> - A Private Service Connect endpoint (forwarding rule) to access a published service is billed at **$0.01 per hour** per endpoint.
> - **Consumer data processing** is billed inbound and outbound (**$0.01/GiB** for 0 GiB to 1 PiB/month, **$0.006/GiB** for 1 PiB to 5 PiB/month, **$0.004/GiB** for 5 PiB and above).
> - Inter-zone data transfer to or from PSC endpoints is not charged, while inter-regional data transfer applies if global access is used across regions.
> - Managed service instances (such as Cloud SQL, AlloyDB, or Memorystore) incur their own service charges.
>
> **Safe by default:** In this lab, `enable_required_apis`, `enable_network_foundation`, and `enable_service_connection_policy` all default to `false`. Running `terraform plan` or `terraform apply` with default values creates **zero** billable service connection policies, PSC endpoints, or managed service instances.

---

## Key Rules Verified from Official Documentation

1. **One-policy rule:** You can create a maximum of **one** service connection policy per combination of **VPC network + region + service class**.
2. **Regular subnets only:** Select one or more **regular** consumer subnets in the same region as the policy (not `PRIVATE_SERVICE_CONNECT` purpose subnets). Best practice is to dedicate those subnets to endpoint allocation so other resources do not exhaust IP addresses. You may reuse the same subnet across multiple policies in the same region.
3. **Update limits:** After creating a policy, you can only update its **subnets**, **connection limit**, and **service instance scope**. Changing the network, region, or service class requires deleting and recreating the policy.
4. **Authorization:** The service producer does not receive direct IAM privileges in the consumer project. When all official authorization checks pass, the **Network Connectivity Service Account** (service agent) creates the PSC endpoints.
5. **Lifecycle & deletion:** You cannot directly delete PSC endpoints created by service connectivity automation. Decommission connectivity on the managed service instances first; policy deletion is blocked while active PSC connections remain.

---

## Prerequisites

- A Google Cloud project where you have `roles/compute.networkAdmin` (or the individual `networkconnectivity.serviceConnectionPolicies.*` and `compute.networks.*` / `compute.subnetworks.*` permissions).
- Required APIs in the consumer project:
  - `compute.googleapis.com` (Compute Engine API)
  - `networkconnectivity.googleapis.com` (Network Connectivity API)
  - `serviceconsumermanagement.googleapis.com` (Service Consumer Management API)
- Terraform `>= 1.5.0` and/or the `gcloud` CLI authenticated with `gcloud auth application-default login` and `gcloud auth login`.

---

## Option A: Terraform Walkthrough (Safe by Default)

1. Copy the example variables file and set your project ID:
   ```bash
   cp terraform.tfvars.example terraform.tfvars
   ```
2. Initialize and run a safe default plan (creates **zero** cloud resources):
   ```bash
   terraform init
   terraform plan
   ```
3. Only when you are ready to deploy and accept Google Cloud charges, edit `terraform.tfvars` and set:
   ```hcl
   enable_required_apis             = true
   enable_network_foundation        = true
   enable_service_connection_policy = true
   ```
4. Review the plan carefully and apply:
   ```bash
   terraform plan
   terraform apply
   ```
5. Verify the policy in Google Cloud:
   ```bash
   gcloud network-connectivity service-connection-policies describe cloud-sql-scp-us-central1 \
     --project=YOUR_PROJECT_ID \
     --region=us-central1
   ```
   Check the `pscConnections` field after a service administrator deploys a supported managed service instance with service connectivity automation enabled.

---

## Option B: gcloud CLI Reference

See [`gcloud-commands.sh`](./gcloud-commands.sh) for commented, step-by-step `gcloud` commands covering API enablement, VPC and regular subnet creation, `service-connection-policies create`, `list`, `describe`, `update`, and `delete`.

---

## Tear-Down & Cleanup (Prevent Ongoing Charges)

> **Order matters:** Deleting a service connection policy fails if active Private Service Connect connections are still associated with it.

1. **First**, decommission connectivity on (or delete) any managed service instances (Cloud SQL, Memorystore, AlloyDB, Vertex AI Vector Search) that created automated endpoints through this policy.
2. Confirm `pscConnections` is empty via `gcloud network-connectivity service-connection-policies describe`.
3. **Second**, destroy all lab resources:
   - **Terraform:**
     ```bash
     terraform destroy
     ```
   - **gcloud:**
     ```bash
     gcloud network-connectivity service-connection-policies delete cloud-sql-scp-us-central1 \
       --project=YOUR_PROJECT_ID \
       --region=us-central1

     gcloud compute networks subnets delete psc-endpoint-alloc-subnet \
       --project=YOUR_PROJECT_ID \
       --region=us-central1

     gcloud compute networks delete consumer-scp-vpc \
       --project=YOUR_PROJECT_ID
     ```

---

## Official Sources

- About service connection policies: https://docs.cloud.google.com/vpc/docs/about-service-connection-policies
- Configure service connection policies: https://docs.cloud.google.com/vpc/docs/configure-service-connection-policies
- About service connectivity automation: https://docs.cloud.google.com/vpc/docs/about-service-connectivity-automation
- Private Service Connect overview: https://docs.cloud.google.com/vpc/docs/private-service-connect
- VPC Network pricing (Private Service Connect): https://cloud.google.com/vpc/network-pricing
- Terraform `google_network_connectivity_service_connection_policy`: https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/network_connectivity_service_connection_policy
