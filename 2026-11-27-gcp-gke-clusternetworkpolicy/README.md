# GKE ClusterNetworkPolicy Practice Lab (Admin, NetworkPolicy, and Baseline Tiers)

> **COST WARNING:** The GKE cluster, worker nodes, any load balancers, Cloud NAT, any accelerators (TPU or GPU), and model downloads bill continuously in your Google Cloud project until they are deleted. Follow the [Teardown and Cleanup](#teardown-and-cleanup) section as soon as you finish testing.

> **PREVIEW NOTICE:** `ClusterNetworkPolicy` (`policy.networking.k8s.io/v1alpha2`) is in **Preview (Alpha)** on GKE. It requires **GKE 1.36.0-gke.4447000 or later** and **GKE Dataplane V2** (`ADVANCED_DATAPATH`).

## Overview

This lab implements the three-tier GKE `ClusterNetworkPolicy` evaluation model from the official Google Cloud documentation and codelab:

1. **Admin Tier (`tier: Admin`, `priority: 10`)**: Enforces cluster-wide egress guardrails that namespace owners cannot override—allowing DNS on port 53, blocking the Compute Engine metadata server (`169.254.169.254/32`), and passing all other traffic down with `action: Pass`.
2. **NetworkPolicy Tier (`networking.k8s.io/v1`)**: Lets the `gemma-llm` application team allow only `app: rag-agent` pods in `client-ns` to reach `gemma-service` on TCP port `8000`.
3. **Baseline Tier (`tier: Baseline`, `priority: 1000`)**: Sets a cluster-wide fallback default-deny on cross-namespace ingress while keeping DNS (TCP/UDP port 53) working.

### CPU-Only Default Path vs. Accelerator Path (TPU / GPU)

- **Default (`enable_tpu_pool = false`)**: Provisions a single `e2-standard-4` private CPU node and uses `manifests/02-gemma-cpu-mock.yaml` to run a lightweight OpenAI-compatible HTTP responder on port `8000` in `gemma-llm`. Every `ClusterNetworkPolicy` verdict, bypass test, Hubble flow, and Cloud Logging audit record works identically without TPU/GPU quota or accelerator charges.
- **Official Codelab TPU Path (`enable_tpu_pool = true`)**: Adds a dedicated Cloud TPU v5e node pool (`ct5lp-hightpu-4t`, 2x2 topology, taint `google.com/tpu=present:NoSchedule`) and runs `manifests/02-gemma4-tpu-vllm.yaml` (`vllm/vllm-tpu:latest` serving `google/gemma-4-E2B-it`). Requires TPU v5e quota and a Hugging Face token (`hf-secret`).
- **What changes if you use a GPU instead of TPU**: Replace the TPU node pool with a GPU node pool (for example, L4 or A100 machine type with `nvidia.com/gpu` taint/tolerations), use a GPU-compatible vLLM image instead of `vllm/vllm-tpu:latest`, and expect GPU hourly billing plus model weight download egress until destroyed.

## Prerequisites

- Google Cloud project with billing enabled
- `gcloud`, `kubectl`, `terraform` (>= 1.5.0), and `jq`
- Region/zone supporting GKE Rapid channel version `1.36.0-gke.4447000` or later

## Step 1: Provision Infrastructure

### Option A: Terraform (Recommended)

```bash
cp terraform.tfvars.example terraform.tfvars
# Edit terraform.tfvars and set your project_id (keep enable_tpu_pool = false for CPU-only)

terraform init
terraform plan -out cnpgke
terraform apply cnpgke
```

Configure `kubectl`:

```bash
gcloud container clusters get-credentials cnp-demo-cluster \
  --region us-west4 \
  --project YOUR_PROJECT_ID
```

### Option B: `gcloud` CLI (CPU-Only Path)

```bash
chmod +x scripts/gcloud-setup.sh
PROJECT_ID="YOUR_PROJECT_ID" REGION="us-west4" ZONE="us-west4-a" ./scripts/gcloud-setup.sh
```

Verify your cluster version is `1.36.0-gke.4447000` or later:

```bash
kubectl version --short || kubectl version
kubectl get nodes
```

## Step 2: Enable GKE Network Logging and Deploy Workloads

```bash
kubectl apply -f manifests/00-network-logging.yaml
kubectl get networklogging default

kubectl apply -f manifests/01-namespaces-clients.yaml
kubectl get namespaces gemma-llm client-ns untrusted-tenant --show-labels
```

Deploy the inference endpoint:

- **CPU-only path (default):**
  ```bash
  kubectl apply -f manifests/02-gemma-cpu-mock.yaml
  kubectl wait -n gemma-llm --for=condition=Ready pod -l app=gemma-service --timeout=180s
  ```
- **Optional TPU v5e path (only if `enable_tpu_pool = true`):**
  ```bash
  export HF_TOKEN="YOUR_HUGGING_FACE_TOKEN"
  kubectl create secret generic hf-secret -n gemma-llm --from-literal=hf_token="${HF_TOKEN}"
  kubectl apply -f manifests/02-gemma4-tpu-vllm.yaml
  kubectl wait -n gemma-llm --for=condition=Ready pod -l app=gemma-service --timeout=600s
  ```

## Step 3: Apply Policies Across All Three Tiers

1. **Baseline Tier (default-deny cross-namespace ingress, allow DNS port 53):**
   ```bash
   kubectl apply -f manifests/03-baseline-deny.yaml
   ```
2. **NetworkPolicy Tier (developer allows `rag-agent` in `client-ns` to port 8000):**
   ```bash
   kubectl apply -f manifests/04-app-networkpolicy.yaml
   ```
3. **Admin Tier (allow DNS, deny metadata server `169.254.169.254/32`, pass remaining traffic):**
   ```bash
   kubectl apply -f manifests/05-admin-guardrails.yaml
   ```
4. **Optional Developer Bypass Test (proves Admin tier overrides namespace `NetworkPolicy`):**
   ```bash
   kubectl apply -f manifests/06-bypass-attempt.yaml
   ```

## Step 4: Verify Traffic and Audit Logs

In a second terminal, stream live Dataplane V2 Hubble flows:

```bash
alias hubble="kubectl exec -it -n gke-managed-dpv2-observability deploy/hubble-relay -c hubble-cli -- hubble"
hubble observe --follow --namespace gemma-llm
```

In your primary terminal, run the verification suite:

```bash
chmod +x scripts/verify-suite.sh
./scripts/verify-suite.sh
```

Expected results:
- `client-ns` (`rag-agent-client`) -> `gemma-service:8000`: **FORWARDED (HTTP 200)** — Passed by Admin, allowed by `allow-rag-client`.
- `untrusted-tenant` (`rogue-client`) -> `gemma-service:8000`: **DROPPED (timeout / exit code 28)** — Blocked by `baseline-default-deny`.
- All three namespaces -> `169.254.169.254`: **DROPPED (timeout / exit code 28)** — Blocked by `admin-global-guardrails`, even after applying `dev-allow-all-egress`.

## Troubleshooting

```bash
# List all ClusterNetworkPolicy objects
kubectl get clusternetworkpolicies

# Inspect reconciliation status.conditions and tier placement
kubectl describe clusternetworkpolicy/admin-global-guardrails
kubectl describe clusternetworkpolicy/baseline-default-deny
```

## Teardown and Cleanup

To stop all billing, delete the Kubernetes manifests and destroy the Terraform infrastructure:

```bash
chmod +x scripts/cleanup.sh
./scripts/cleanup.sh

terraform destroy -auto-approve
```

If you used Option B (`gcloud` CLI), delete the cluster, NAT, router, firewall rule, subnet, and VPC:

```bash
gcloud container clusters delete cnp-demo-cluster --region us-west4 --quiet
gcloud compute routers nats delete cnp-demo-vpc-nat --router cnp-demo-vpc-router --region us-west4 --quiet
gcloud compute routers delete cnp-demo-vpc-router --region us-west4 --quiet
gcloud compute firewall-rules delete cnp-demo-vpc-allow-internal --quiet
gcloud compute networks subnets delete cnp-main-subnet --region us-west4 --quiet
gcloud compute networks delete cnp-demo-vpc --quiet
```

Verify nothing remains:

```bash
gcloud container clusters list --region=us-west4
gcloud compute networks list
```

## Official Sources

- [Configure cluster network policies (GKE Documentation)](https://cloud.google.com/kubernetes-engine/docs/how-to/configure-cluster-network-policy)
- [ClusterNetworkPolicy in GKE: Balancing control and autonomy for your microservices](https://cloud.google.com/blog/products/networking/new-clusternetworkpolicy-in-gke)
- [Experimenting with ClusterNetworkPolicy in GKE](https://cloud.google.com/blog/topics/developers-practitioners/experimenting-with-clusternetworkpolicy-in-gke/)
- [Codelab: Secure Workloads with GKE ClusterNetworkPolicy - AI Inference example (Gemma, TPU)](https://codelabs.developers.google.com/codelabs/inference-gke-clusternetworkpolicy)
