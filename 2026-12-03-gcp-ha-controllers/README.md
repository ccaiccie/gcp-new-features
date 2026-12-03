# Compute Engine High Availability Controllers (Feature Preview) — Safe-by-Default Lab

This lab accompanies the Network Technician lesson on **Google Compute Engine High Availability (HA) Controllers** (Feature Preview, announced December 2, 2026).

It provides:
- A safe-by-default **Terraform** configuration (`versions.tf`, `variables.tf`, `main.tf`, `outputs.tf`, `terraform.tfvars.example`) where every `enable_*` flag defaults to `false`, so `terraform plan` and `terraform apply` create **zero billable resources** unless you explicitly opt in.
- A dry-run-by-default **`gcloud` CLI walkthrough** (`cli-walkthrough.sh`, `EXECUTE=0`) using the documented `gcloud preview compute ha-controllers` commands.

## Cost and Safety Warning

- **Zero billable resources by default**: Do not flip `enable_network`, `enable_instance`, or `EXECUTE=1` unless you intentionally want to deploy resources in your own sandbox project and pay Google Cloud charges.
- **Regional disk pricing**: Regional Persistent Disk and Hyperdisk Balanced High Availability volumes cost **twice as much** as zonal storage of the same disk type because data is synchronously replicated across two zones.
- **Zonal disk conversion cleanup**: If you convert supported zonal disks during HA controller creation, Compute Engine creates regional disks named `r-DISK_NAME` and detaches the original zonal disks without deleting them. Delete detached zonal disks after verification to avoid ongoing charges.
- **Preview capacity guarantee pricing**: During Feature Preview, Compute Engine does not charge the automatic secondary-zone capacity guarantee fee. Per the official documentation, outside Preview an automatic capacity guarantee incurs charges for memory, vCPUs, and any attached GPUs at the same rate as the running VM.
- **Pre-GA terms**: High availability controllers are in Feature Preview, subject to Google Cloud Pre-GA terms, provided as-is, and may have limited support.

## Prerequisites (Per Official Docs)

Before creating an HA controller in a real project:
1. **Zonal DNS is required**: Your project must already use zonal internal DNS (migrate off global DNS first, or controller creation fails). See [Migrate your projects to zonal DNS](https://docs.cloud.google.com/compute/docs/networking/migrate-to-zonal-dns).
2. **Compute Engine service agent**: The default Compute Engine service agent must exist with its default permissions, or failover fails.
3. **Supported VM configuration**:
   - Running VM in the primary zone with regional Standard/Balanced Persistent Disk or Hyperdisk Balanced High Availability whose replica zones match the two controller zones.
   - Automatic restart enabled (`automatic_restart = true`), deletion protection disabled (`deletion_protection = false`), no Local SSD, no run-time limit, and a supported machine type (not `f1-micro`, `g1-small`, bare metal `-metal`, spot, flex-start, or reservation-bound provisioning).
4. **Static internal IP addresses**: Google recommends reserving static internal IP addresses in both zones because the controller does not reserve or convert ephemeral addresses.

## Quick Validation (Zero Cost)

```bash
terraform fmt -check
terraform init -backend=false
terraform validate
bash ./cli-walkthrough.sh
```

With default variables (`enable_network = false`, `enable_instance = false`, `enable_ha_controller = false`), Terraform validates cleanly and plans zero billable resources.

## Terraform Provider Note (`google-nightly`)

Per the official [Create a high availability controller](https://docs.cloud.google.com/compute/docs/instances/create-ha-controller) documentation, the `google_compute_ha_controller` resource currently uses `provider = google-nightly` during Preview. Because `google-nightly` is not published on the standard public Terraform Registry, `main.tf` keeps `enable_ha_controller = false` by default, includes the exact official resource block as a reference comment, and pairs with `cli-walkthrough.sh` for the official `gcloud preview compute ha-controllers` lifecycle commands (`create`, `list`, `describe`, `update`, `failover`, `delete`).

## Pre-Failover & Cleanup Checklist

Before triggering an optional manual failover:
1. Run `gcloud preview compute ha-controllers describe` and verify `status.readyForFailover` is `true` and `status.zoneStatus` for the secondary zone is ready.
2. Pause or quiesce your application so uncommitted data in memory and OS buffers is flushed to the regional disks. Zero RPO applies only to flushed disk data; memory is not replicated across zones.
3. Expect active network connections to drop during failover, and configure clients and DNS records to target the shared internal forwarding-rule IP (`networkingAutoConfiguration.internal.ipAddress`), never the VM's `nic0` IP.
4. **Cleanup order**: Delete the HA controller **first** (`gcloud preview compute ha-controllers delete`). Compute Engine locks deletion of the managed VM while an HA controller is attached.

## Official Documentation Links

- [About high availability controllers](https://docs.cloud.google.com/compute/docs/instances/about-ha-controllers)
- [Create a high availability controller](https://docs.cloud.google.com/compute/docs/instances/create-ha-controller)
- [View high availability controllers](https://docs.cloud.google.com/compute/docs/instances/view-ha-controllers)
- [Trigger a failover for a high availability controller](https://docs.cloud.google.com/compute/docs/instances/trigger-ha-controller-failover)
- [Modify a high availability controller](https://docs.cloud.google.com/compute/docs/instances/modify-ha-controller)
- [Delete a high availability controller](https://docs.cloud.google.com/compute/docs/instances/delete-ha-controller)
- [Troubleshoot high availability controllers](https://docs.cloud.google.com/compute/docs/troubleshooting/ha-controllers)
- [Regional Persistent Disk and Hyperdisk Balanced High Availability](https://docs.cloud.google.com/compute/docs/disks/high-availability-regional-persistent-disk)
- [Migrate your projects to zonal DNS](https://docs.cloud.google.com/compute/docs/networking/migrate-to-zonal-dns)
