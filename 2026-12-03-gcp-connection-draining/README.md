# GCP Connection Draining: Timeouts, Backends, and Safe Lab

Intended repository path: `ccaiccie/gcp-new-features/2026-12-03-gcp-connection-draining`

This safe-by-default Terraform and `gcloud` lab demonstrates how to configure the **connection draining timeout** on a Google Cloud Load Balancing backend service without creating billable cloud resources until you explicitly opt in.

## What Connection Draining Does

Connection draining gives existing, in-progress requests time to complete when:

- A VM instance is removed from an instance group, or
- An endpoint is removed from a **zonal NEG** or **hybrid connectivity NEG**.

### When Connection Draining Applies

- Removing a VM or endpoint from a backend group (instance group or zonal/hybrid NEG).
- Removing an instance from a managed instance group (MIG) via `resize()`, `deleteInstances()`, `recreateInstances()`, or `abandonInstances()`.
- Removing a Dynamic NIC from a VM in an instance group backend.
- Google Cloud deleting an instance as part of autoscaling.
- Performing a rolling update with the Managed Instance Group Updater.

### Official Exception

Connection draining **does not apply** when an entire backend group (instance group or zonal NEG) is removed from a load balancer's backend service.

### Key Rules & Timeout Behavior

- **Timeout range:** `0` to `3600` seconds, inclusive (`0` disables draining and ends existing connections as quickly as possible).
- **Extra termination time:** It can take **up to 60 seconds** after your configured timeout expires for the instance to be terminated.
- **No new connections:** During the timeout, no new connections are sent to the removed instance or endpoint.
- **Application Load Balancers:** Existing requests get the timeout duration to complete; after the timeout, all traffic to the removed VM or endpoint stops.
- **Proxy Network Load Balancers:** Existing TCP connections continue working during the timeout; after the timeout, connections remain active until the proxy closes them within **10 minutes** (the default idle timeout).
- **Passthrough Network Load Balancers:** Packets for existing connections keep routing to the removed VM or endpoint during the timeout; once the timeout expires, the connection tracking entry is removed so later packets may route to a different backend, which for TCP may send a `RST` packet. Passthrough Network Load Balancers by themselves cannot send `RST` or `FIN` packets.
- **Shared backends:** If multiple backend services share the same instance group or zonal NEG, Google Cloud uses the **largest** draining timeout, and MIG delete operations are delayed by at least that largest value.
- **Connection pooling caution:** New requests sent over a previously established pooled connection may still arrive on VMs that are draining, which can cause errors when those VMs are later deleted.

## Safe-by-Default Design (Zero Billable Resources)

Every creation switch in `variables.tf` defaults to `false`:

| Variable | Default | Purpose |
| --- | --- | --- |
| `enable_network` | `false` | Creates VPC network, subnet, and health-check firewall rule |
| `enable_instance_group` | `false` | Creates instance template and zonal MIG (requires `enable_network = true`) |
| `enable_backend_service` | `false` | Creates regional health check and regional backend service |
| `enable_connection_draining` | `false` | Applies `connection_draining_timeout_sec` (`0` when `false`, `0..3600` when `true`) |

Running `terraform plan` or `terraform apply` with default values creates **zero** resources and incurs **zero** charges.

## Quick Start (Zero-Cost Validation)

```bash
cd lab
terraform fmt -check
terraform init -backend=false
terraform validate
```

## Opt-In Deployment (Optional, Billable)

1. Copy `terraform.tfvars.example` to `terraform.tfvars`.
2. Set `project_id` to your own Google Cloud project.
3. Flip the desired `enable_*` flags to `true` and set `connection_draining_timeout_sec` between `0` and `3600`.
4. Run `terraform init`, `terraform plan`, and `terraform apply`.
5. Run `terraform destroy` immediately after testing to avoid ongoing compute and load-balancing charges.

## Dry-Run `gcloud` Walkthrough

`cli-walkthrough.sh` defaults to `EXECUTE=0` and prints all create, update (`--connection-draining-timeout`), describe, disable (`0`), and cleanup commands without executing them:

```bash
bash cli-walkthrough.sh
```

To run the commands against your own project:

```bash
PROJECT_ID="your-gcp-project-id" REGION="us-central1" DRAIN_TIMEOUT_SEC=300 EXECUTE=1 bash cli-walkthrough.sh
```

## Official Google Cloud Sources

- [Enable connection draining](https://docs.cloud.google.com/load-balancing/docs/enabling-connection-draining)
- [Backend services overview](https://docs.cloud.google.com/load-balancing/docs/backend-service)
- [Cloud Load Balancing overview](https://docs.cloud.google.com/load-balancing/docs/load-balancing-overview)
- [Choose a load balancer](https://docs.cloud.google.com/load-balancing/docs/choosing-load-balancer)
- [External Application Load Balancer overview](https://docs.cloud.google.com/load-balancing/docs/https)
- [Internal Application Load Balancer overview](https://docs.cloud.google.com/load-balancing/docs/l7-internal)
- [External proxy Network Load Balancer overview](https://docs.cloud.google.com/load-balancing/docs/tcp)
- [Internal proxy Network Load Balancer overview](https://docs.cloud.google.com/load-balancing/docs/tcp/internal-proxy)
- [Global external passthrough Network Load Balancer architecture](https://docs.cloud.google.com/load-balancing/docs/network/global-networklb-architecture)
- [Backend service-based external passthrough Network Load Balancer overview](https://docs.cloud.google.com/load-balancing/docs/network/networklb-backend-service)
- [Internal passthrough Network Load Balancer overview](https://docs.cloud.google.com/load-balancing/docs/internal)
- [Traffic distribution for external passthrough Network Load Balancers](https://docs.cloud.google.com/load-balancing/docs/network/ext-netlb-traffic-distribution)
- [Traffic distribution for internal passthrough Network Load Balancers](https://docs.cloud.google.com/load-balancing/docs/internal/int-netlb-traffic-distribution)
- [Network endpoint groups overview](https://docs.cloud.google.com/load-balancing/docs/negs)
- [Health checks overview](https://docs.cloud.google.com/load-balancing/docs/health-check-concepts)
- [Create health checks](https://docs.cloud.google.com/load-balancing/docs/health-checks)
- [Autoscaling groups of instances](https://docs.cloud.google.com/compute/docs/autoscaler)
- [Rolling out updates to managed instance groups](https://docs.cloud.google.com/compute/docs/instance-groups/rolling-out-updates-to-managed-instance-groups)
- [gcloud compute backend-services update](https://docs.cloud.google.com/sdk/gcloud/reference/compute/backend-services/update)
- [Cloud Service Mesh documentation](https://docs.cloud.google.com/service-mesh/docs)
- [Cloud Service Mesh overview](https://docs.cloud.google.com/service-mesh/docs/overview)
- [Load balancing quotas and limits](https://docs.cloud.google.com/load-balancing/docs/quotas)
- [Cloud Load Balancing pricing](https://cloud.google.com/load-balancing/pricing)
