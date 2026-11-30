#!/usr/bin/env bash
# Safe reference script for Google Cloud NAT Dynamic Port Allocation (DPA) vs
# Static Port Allocation + Endpoint-Independent Mapping (EIM).
# Review every variable before running commands in your own GCP project.
# Cloud NAT gateways incur hourly and per-GB data processing charges when active.

set -euo pipefail

PROJECT_ID="your-gcp-project-id"
REGION="us-central1"
ROUTER_NAME="cnat-dpa-lab-router"
NAT_NAME="cnat-dpa-lab-nat"
VPC_NAME="cnat-dpa-lab-vpc"
SUBNET_NAME="cnat-dpa-lab-subnet"

echo "This file is a reference walkthrough. Run individual blocks intentionally."
exit 0

# 1. Create a Public Cloud NAT gateway with Dynamic Port Allocation (DPA)
gcloud compute routers nats create "${NAT_NAME}" \
  --project="${PROJECT_ID}" \
  --router="${ROUTER_NAME}" \
  --region="${REGION}" \
  --auto-allocate-nat-external-ips \
  --nat-custom-subnet-ip-ranges="${SUBNET_NAME}" \
  --enable-dynamic-port-allocation \
  --min-ports-per-vm=32 \
  --max-ports-per-vm=4096 \
  --no-enable-endpoint-independent-mapping

# 2. Switch an existing Public Cloud NAT gateway from DPA to Static + EIM
#    Note: Disable DPA first (or in the same update) before enabling EIM.
#    Official docs warn that switching port allocation methods can be disruptive.
gcloud compute routers nats update "${NAT_NAME}" \
  --project="${PROJECT_ID}" \
  --router="${ROUTER_NAME}" \
  --region="${REGION}" \
  --no-enable-dynamic-port-allocation \
  --min-ports-per-vm=256 \
  --enable-endpoint-independent-mapping

# 3. Toggle EIM off (does not disrupt existing connections per official docs)
gcloud compute routers nats update "${NAT_NAME}" \
  --project="${PROJECT_ID}" \
  --router="${ROUTER_NAME}" \
  --region="${REGION}" \
  --no-enable-endpoint-independent-mapping

# 4. Inspect Cloud NAT configuration and current VM port mappings
gcloud compute routers nats describe "${NAT_NAME}" \
  --project="${PROJECT_ID}" \
  --router="${ROUTER_NAME}" \
  --region="${REGION}"

gcloud compute routers get-nat-mapping-info "${ROUTER_NAME}" \
  --project="${PROJECT_ID}" \
  --region="${REGION}" \
  --nat-name="${NAT_NAME}"

# 5. Cleanup / Destroy (run when finished to avoid ongoing charges)
gcloud compute routers nats delete "${NAT_NAME}" \
  --project="${PROJECT_ID}" \
  --router="${ROUTER_NAME}" \
  --region="${REGION}" \
  --quiet

gcloud compute routers delete "${ROUTER_NAME}" \
  --project="${PROJECT_ID}" \
  --region="${REGION}" \
  --quiet

gcloud compute networks subnets delete "${SUBNET_NAME}" \
  --project="${PROJECT_ID}" \
  --region="${REGION}" \
  --quiet

gcloud compute networks delete "${VPC_NAME}" \
  --project="${PROJECT_ID}" \
  --quiet
