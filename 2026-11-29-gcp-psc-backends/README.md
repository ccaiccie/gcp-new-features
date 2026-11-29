# Google Cloud Private Service Connect Backends Lab (Terraform + gcloud)

Safe-by-default consumer practice lab for accessing a published service or supported Google API through a Global External Application Load Balancer (`EXTERNAL_MANAGED`) with a Private Service Connect Network Endpoint Group (PSC NEG) backend.

Intended repository path: `ccaiccie/gcp-new-features/2026-11-29-gcp-psc-backends`

## Cost Warning & Safe-by-Default Design

- In Terraform, both `enable_psc_backend` and `enable_load_balancer` default to `false`.
- Running `terraform init`, `terraform plan`, and `terraform apply` with default values creates **zero billable load balancer or PSC backend resources**.
- In `gcloud-lab.sh`, `DRY_RUN=true` is the default so commands are printed without executing.
- If you enable creation in a real Google Cloud project, standard Cloud Load Balancing charges apply (forwarding rule hourly + data processed). Accessing a **published service** also incurs Private Service Connect consumer data processing charges (published on Google Cloud VPC Network Pricing). Accessing **Google APIs** through a PSC backend incurs load balancer charges with no separate PSC data transfer charge between the NEG and Google APIs.

## Prerequisites

1. A Google Cloud consumer project with Compute Engine API enabled and `roles/compute.loadBalancerAdmin` permission.
2. Either:
   - A producer **service attachment URI** in a different VPC network (`projects/SERVICE_PROJECT/regions/REGION/serviceAttachments/SERVICE_NAME`), or
   - A supported Google API endpoint (for example, `storage.googleapis.com` for a Global External Application Load Balancer).
3. An existing SSL certificate resource (Google-managed or self-managed) before enabling the HTTPS load balancer.

## Terraform Usage

1. Copy the example variables file:
   ```bash
   cp terraform.tfvars.example terraform.tfvars
   ```
2. Edit `terraform.tfvars` with your `project_id`, `region`, `psc_target_service`, and `ssl_certificate_self_link`.
3. Validate a zero-cost dry run first (flags remain `false`):
   ```bash
   terraform init
   terraform plan
   ```
4. When ready to deploy billable resources in a test project, set `enable_psc_backend = true` and `enable_load_balancer = true` in `terraform.tfvars`, then run:
   ```bash
   terraform plan
   terraform apply
   ```
5. Verify the PSC NEG connection status (`ACCEPTED`) and test traffic to the reserved global IP:
   ```bash
   gcloud compute network-endpoint-groups describe psc-backend-lab-neg --region=us-central1
   curl -s 'https://HOST:443/RESOURCE_URI' \
     -H 'Host: HOST' \
     --connect-to HOST:443:FWD_RULE_IP_ADDRESS:443
   ```

## gcloud CLI Walkthrough

Preview all commands safely (`DRY_RUN=true` default):
```bash
bash gcloud-lab.sh deploy
bash gcloud-lab.sh verify
bash gcloud-lab.sh cleanup
```

To execute against a live test project, export your variables and set `DRY_RUN=false`.

## Destroy / Cleanup Guidance

Always tear down test resources promptly to stop hourly load balancer and static IP billing:

- **Terraform**:
  ```bash
  terraform destroy
  ```
  Verify zero remaining resources in `terraform state list` and confirm in Cloud Console that the forwarding rule, target HTTPS proxy, URL map, backend service, global address, and PSC NEG are removed.

- **gcloud CLI**:
  ```bash
  DRY_RUN=false bash gcloud-lab.sh cleanup
  ```
  Resources must be deleted in reverse dependency order: forwarding rule -> target HTTPS proxy -> URL map -> backend service -> global address -> PSC NEG.

## Official Documentation References

- About Private Service Connect backends: https://docs.cloud.google.com/vpc/docs/private-service-connect-backends
- Access published services through backends: https://docs.cloud.google.com/vpc/docs/configure-private-service-connect-services-controls
- Private Service Connect compatibility: https://docs.cloud.google.com/vpc/docs/private-service-connect-compatibility
- VPC Network Pricing: https://cloud.google.com/vpc/network-pricing
- Terraform `google_compute_region_network_endpoint_group`: https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/compute_region_network_endpoint_group
