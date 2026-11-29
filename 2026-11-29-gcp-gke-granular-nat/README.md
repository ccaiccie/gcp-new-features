# GKE Granular NAT (Preview) — Safe-by-Default Practice Lab

This lab demonstrates **Google Kubernetes Engine (GKE) Granular NAT (Preview)** by assigning two different reserved static external IP addresses (`nat-ip-1` and `nat-ip-2`) to two Kubernetes namespaces (`ns-red` and `ns-green`) on the same VPC-native GKE cluster, then verifying each namespace's egress IP address and tearing everything down cleanly.

> **COST WARNING:** GKE clusters, Compute Engine nodes, Cloud NAT gateways, static external IP addresses, and Cloud Logging can incur Google Cloud charges until deleted. By default, **all opt-in flags are `false`**, so running `terraform apply` with default variables creates **zero billable resources**. Always run the cleanup steps and `terraform destroy` as soon as you finish testing.

> **PREVIEW DISRUPTION WARNING:** GKE Granular NAT is a **Preview** feature subject to Google Cloud Pre-GA Offerings Terms. During Preview, enabling Granular NAT on an existing cluster **recreates all node pools** in the cluster and can disrupt running workloads. Test only in a dedicated non-production lab project.

---

## Safe-by-Default Design

In `variables.tf` and `terraform.tfvars.example`:

- `enable_network = false` — skips VPC, subnet, Cloud Router, and static external IP creation.
- `enable_private_nat_subnets = false` — skips optional `PRIVATE_NAT` subnets.
- `enable_cluster = false` — skips GKE cluster creation.
- `enable_granular_nat = false` — keeps Granular NAT opt-in disabled.

A default `terraform plan` or `terraform apply` creates **0 resources**.

---

## Prerequisites

- Google Cloud project with billing enabled and `container.googleapis.com` + `compute.googleapis.com` APIs enabled.
- IAM role: **Kubernetes Engine Admin** (`roles/container.admin`) to apply `CloudNATGateway` and `TrafficSelector` custom resources. (For Shared VPC, the host project admin must also grant the service project's GKE service agent `roles/compute.networkAdmin` in the host project; this standalone-VPC lab does not require that manual grant.)
- Tools: `terraform >= 1.5`, `gcloud`, and `kubectl`.
- GKE version `1.37.1-gke.2611000` or later (required for Granular NAT Preview).

> **Why gcloud is used for `--enable-granular-nat`:** During Preview, native `google_container_cluster` arguments for `granularNatConfig` and `networkSuite` are still pending in `terraform-provider-google`. Terraform provisions the VPC, subnet, Cloud Router, static IPs, and base VPC-native Dataplane V2 cluster; `gcloud` enables `--network-suite=STANDARD` and `--enable-granular-nat`.

---

## Step-by-Step Walkthrough

### 1. Initialize and verify zero-resource default plan

```bash
terraform init
terraform plan
```

Confirm Terraform reports `No changes` / `0 to add` with default variables.

### 2. Opt in and create the lab infrastructure

Copy `terraform.tfvars.example` to `terraform.tfvars`, set your `project_id`, and flip the opt-in flags to `true`:

```hcl
project_id          = "your-gcp-project-id"
region              = "us-central1"
zone                = "us-central1-a"
enable_network      = true
enable_cluster      = true
enable_granular_nat = true
```

Apply:

```bash
terraform apply
```

*(Alternative: if you prefer creating the cluster directly with Granular NAT enabled from the start to avoid node-pool recreation, keep `enable_cluster = false` and run `gcloud container clusters create gnat-lab-cluster --zone=us-central1-a --network=gnat-lab-vpc --subnetwork=gnat-lab-subnet --enable-ip-alias --cluster-secondary-range-name=gnat-lab-pods --services-secondary-range-name=gnat-lab-services --enable-dataplane-v2 --enable-granular-nat --network-suite=STANDARD --cluster-version=1.37.1-gke.2611000 --num-nodes=1 --machine-type=e2-medium`.)*

### 3. Enable Granular NAT on the cluster

```bash
export CLUSTER_NAME=gnat-lab-cluster
export LOCATION=us-central1-a
export LOCATION_FLAG=--zone
bash scripts/enable-granular-nat.sh
```

### 4. Apply namespaces, `CloudNATGateway`, `TrafficSelector`, and test Pods

```bash
export PROJECT_ID="your-gcp-project-id"
export REGION="us-central1"
export ROUTER_NAME="gnat-lab-router"

kubectl apply -f manifests/namespaces.yaml

sed -e "s/PROJECT_ID/${PROJECT_ID}/g" \
    -e "s/REGION/${REGION}/g" \
    -e "s/ROUTER_NAME/${ROUTER_NAME}/g" \
    manifests/cloud-nat-public.yaml | kubectl apply -f -

kubectl apply -f manifests/traffic-selectors-public.yaml
kubectl apply -f manifests/test-pods.yaml
```

### 5. Verify per-namespace egress IP addresses

```bash
bash scripts/verify-egress.sh
```

Expected result:
- `ns-red` egresses with the IP address of `nat-ip-1`.
- `ns-green` egresses with the IP address of `nat-ip-2`.

You can also inspect Cloud NAT rules and logs:

```bash
kubectl describe cloudnatgateway cloud-nat-public-managed
kubectl describe trafficselector ns-red-public-route
kubectl describe trafficselector ns-green-public-route
```

And in Cloud Logging, filter Cloud NAT logs by the `gke_workload_identity` field to correlate egress connections to each Kubernetes namespace.

---

## Cleanup & Teardown (Strict Order Required)

**Do NOT disable Granular NAT on the cluster before deleting your `TrafficSelector` and `CloudNATGateway` custom resources.** Disabling the feature first stops the controllers and can leave custom resources stuck in `Terminating` with orphaned Cloud NAT rules.

**Do NOT run `kubectl delete trafficselector --all`.** Deleting system-created selectors (such as `gnat-intra-cluster` or `gnat-default-internet`) can break cluster traffic. Delete only your user-created selectors by name.

Run the cleanup script first, then `terraform destroy`:

```bash
bash scripts/cleanup.sh
terraform destroy
```

Verify in the Google Cloud console or with `gcloud compute addresses list` and `gcloud compute routers nats list` that no Cloud NAT gateways, static IPs, or GKE clusters remain.

---

## Official References

- [About GKE Granular NAT](https://docs.cloud.google.com/kubernetes-engine/docs/concepts/about-granular-nat)
- [Configure GKE Granular NAT](https://docs.cloud.google.com/kubernetes-engine/docs/how-to/configure-granular-nat)
- [Cloud NAT Pricing](https://cloud.google.com/nat/pricing)
