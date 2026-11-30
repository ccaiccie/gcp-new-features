#!/usr/bin/env bash
# Safe-by-default gcloud walkthrough for Google Cloud Hybrid Subnets.
# By default, EXECUTE=0 prints every command without modifying any cloud resource.
# To actually execute against a configured gcloud project, run:
#   EXECUTE=1 PROJECT_ID="your-project" REGION="us-central1" ./cli-walkthrough.sh

set -euo pipefail

EXECUTE="${EXECUTE:-0}"
PROJECT_ID="${PROJECT_ID:-your-gcp-project-id}"
REGION="${REGION:-us-central1}"
VPC_NAME="${VPC_NAME:-hybrid-migration-vpc}"
SUBNET_NAME="${SUBNET_NAME:-hybrid-migration-subnet}"
SHARED_CIDR="${SHARED_CIDR:-192.0.2.0/24}"
ROUTER_NAME="${ROUTER_NAME:-hybrid-migration-router}"
MIGRATED_VM_HOST_ROUTE="${MIGRATED_VM_HOST_ROUTE:-192.0.2.10/32}"

run_cmd() {
  echo "+ $*"
  if [[ "$EXECUTE" == "1" ]]; then
    "$@"
  else
    echo "  [DRY-RUN] EXECUTE=0; command not executed."
  fi
}

echo "=== Google Cloud Hybrid Subnets CLI Walkthrough ==="
echo "Mode: $( [[ "$EXECUTE" == "1" ]] && echo "LIVE EXECUTION" || echo "DRY-RUN (EXECUTE=0)" )"
echo "Region: ${REGION} | VPC: ${VPC_NAME} | Subnet: ${SUBNET_NAME} | Shared CIDR: ${SHARED_CIDR}"
echo

echo "--- Step 1: Create a new subnet with Hybrid Subnet routing enabled ---"
run_cmd gcloud compute networks subnets create "${SUBNET_NAME}" \
  --project="${PROJECT_ID}" \
  --network="${VPC_NAME}" \
  --region="${REGION}" \
  --range="${SHARED_CIDR}" \
  --allow-cidr-routes-overlap

echo
echo "--- Step 2: Or enable Hybrid Subnet routing on an existing subnet ---"
run_cmd gcloud compute networks subnets update "${SUBNET_NAME}" \
  --project="${PROJECT_ID}" \
  --region="${REGION}" \
  --allow-cidr-routes-overlap

echo
echo "--- Step 3: Verify allowSubnetCidrRoutesOverlap is true ---"
run_cmd gcloud compute networks subnets describe "${SUBNET_NAME}" \
  --project="${PROJECT_ID}" \
  --region="${REGION}" \
  --format="value(name,ipCidrRange,allowSubnetCidrRoutesOverlap)"

echo
echo "--- Step 4: Advertise a /32 custom route for a migrated VM on Cloud Router ---"
run_cmd gcloud compute routers update "${ROUTER_NAME}" \
  --project="${PROJECT_ID}" \
  --region="${REGION}" \
  --advertisement-mode=custom \
  --set-advertisement-ranges="${MIGRATED_VM_HOST_ROUTE}=migrated-vm-1"

echo
echo "--- Step 5: After migration completes, disable Hybrid Subnet routing ---"
run_cmd gcloud compute networks subnets update "${SUBNET_NAME}" \
  --project="${PROJECT_ID}" \
  --region="${REGION}" \
  --no-allow-cidr-routes-overlap

echo
echo "--- Step 6: Verify allowSubnetCidrRoutesOverlap is false ---"
run_cmd gcloud compute networks subnets describe "${SUBNET_NAME}" \
  --project="${PROJECT_ID}" \
  --region="${REGION}" \
  --format="value(name,ipCidrRange,allowSubnetCidrRoutesOverlap)"

echo
echo "=== Walkthrough complete ==="
