# Google Cloud Private Service Connect Interfaces — Practice Lab

This folder provides a **safe-by-default** Terraform and `gcloud` practice lab for **Google Cloud Private Service Connect (PSC) interfaces** and **network attachments**.

## Safe-by-Default Guarantee

Both opt-in feature flags default to `false` in `variables.tf` and `terraform.tfvars.example`:

- `enable_network_attachment = false`
- `enable_psc_interface = false`

Running `terraform plan` or `terraform apply` with defaults creates **zero** VPCs, subnets, network attachments, Compute Engine VMs, or PSC interfaces.

## Cost Warning

Before setting either flag to `true`, review Google Cloud VPC Network Pricing:
- **PSC interface hourly charge:** No hourly charge for the PSC interface itself.
- **PSC interface data processing:** Consumer data processing charges apply to both consumer-to-producer and producer-to-consumer traffic (billed to the consumer), plus inter-region data transfer for consumer-to-producer inter-region traffic.
- **Related resources:** Compute Engine VMs, disks, Cloud NAT, Cloud VPN, Cloud Interconnect, and other resources incur their own standard Google Cloud charges.
- Always check current rates at: https://cloud.google.com/vpc/network-pricing

## Quick Start (Terraform)

1. Copy the example variables file:
   ```bash
   cp terraform.tfvars.example terraform.tfvars
   ```
2. Edit `terraform.tfvars` with your `consumer_project_id` and `producer_project_id`.
3. Verify zero resources are planned by default:
   ```bash
   terraform init
   terraform plan
   ```
4. When ready to deploy the lab, set both `enable_network_attachment = true` and `enable_psc_interface = true` in `terraform.tfvars`, then apply:
   ```bash
   terraform apply
   ```
5. After creating the VM, **configure routing inside the producer guest OS** before expecting traffic to flow to consumer subnets (see `gcloud-rollout.sh` step 5 and the official routing guide).

## Guest OS Routing & Security Verification

Inside the producer VM (`psc-lab-producer-vm`):

```bash
# Identify the guest OS interface name (e.g., ens5 for virtual, gcp.ens5.10 for dynamic)
ip address

# Query the metadata server for the nic1 gateway IP
curl http://metadata.google.internal/computeMetadata/v1/instance/network-interfaces/1/gateway \
  -H "Metadata-Flavor: Google" && echo

# Add a route for the consumer subnet via the PSC interface gateway
sudo ip route add 10.20.0.0/24 via <GATEWAY_IP> dev <OS_INTERFACE_NAME>
sudo ip route flush cache

# Optional: Block consumer-initiated ingress while allowing replies to producer egress
sudo iptables -A INPUT -m state --state RELATED,ESTABLISHED -j ACCEPT -i <OS_INTERFACE_NAME>
sudo iptables -A INPUT -j DROP -i <OS_INTERFACE_NAME>
```

## gcloud CLI Alternative

See `gcloud-rollout.sh` for the complete `gcloud` workflow covering:
- `gcloud compute network-attachments create` (`ACCEPT_MANUAL` + `--producer-accept-list`)
- `gcloud compute instances create` with `--network-interface` for virtual or dynamic (`vlan=`) PSC interfaces
- `gcloud compute instances network-interfaces add` and `delete` for dynamic PSC interfaces
- `gcloud compute instances describe` to inspect interface names and allocated consumer IPs

## Teardown & Cleanup

Always destroy the lab when finished to avoid ongoing Compute Engine and data processing charges:

```bash
terraform destroy
```

Or with `gcloud`:

```bash
gcloud compute instances delete psc-lab-producer-vm --project=PRODUCER_PROJECT --zone=us-central1-a
gcloud compute network-attachments delete psc-lab-network-attachment --project=CONSUMER_PROJECT --region=us-central1
```

Confirm no `terraform.tfstate`, `.terraform/`, or credential files are committed to version control.

## Official Sources

- About Private Service Connect interfaces: https://docs.cloud.google.com/vpc/docs/about-private-service-connect-interfaces
- Create and manage Private Service Connect interfaces: https://docs.cloud.google.com/vpc/docs/create-manage-private-service-connect-interfaces
- Configure routing for Private Service Connect interfaces: https://docs.cloud.google.com/vpc/docs/configure-routing-private-service-connect-interfaces
- Configure security for Private Service Connect interfaces: https://docs.cloud.google.com/vpc/docs/configure-security-private-service-connect-interfaces
- VPC Network Pricing: https://cloud.google.com/vpc/network-pricing
