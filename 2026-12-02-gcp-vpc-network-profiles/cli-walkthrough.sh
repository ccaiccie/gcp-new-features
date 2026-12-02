#!/usr/bin/env bash
set -euo pipefail

# Safe-by-default gcloud CLI walkthrough for Google Cloud VPC network profiles.
# EXECUTE=0 (default) prints every command without running it.
# Set EXECUTE=1 only in a non-production sandbox project after reviewing each step.

EXECUTE="${EXECUTE:-0}"
PROJECT_ID="${PROJECT_ID:-your-gcp-project-id}"
REGION="${REGION:-us-central1}"
ZONE="${ZONE:-us-central1-b}"
PROFILE_NAME="${PROFILE_NAME:-${ZONE}-vpc-falcon}"
VPC_NAME="${VPC_NAME:-lab-rdma-profiled-vpc}"
SUBNET_NAME="${SUBNET_NAME:-lab-rdma-subnet}"
SUBNET_RANGE="${SUBNET_RANGE:-10.240.20.0/24}"
ROCE_POLICY_NAME="${ROCE_POLICY_NAME:-lab-roce-fw-policy}"

run_cmd() {
  echo "+ $*"
  if [[ "${EXECUTE}" == "1" ]]; then
    "$@"
  fi
}

echo "=== Google Cloud VPC Network Profiles CLI Walkthrough ==="
echo "Mode: EXECUTE=${EXECUTE} (0 = dry-run print only, 1 = execute)"
echo "Project: ${PROJECT_ID} | Region: ${REGION} | Zone: ${ZONE}"
echo "Profile: ${PROFILE_NAME}"
echo ""

echo "--- Step 1: Read-only discovery (list all network profiles) ---"
run_cmd gcloud compute network-profiles list \
  --project="${PROJECT_ID}"

echo ""
echo "--- Step 2: Filter network profiles by zone ---"
run_cmd gcloud compute network-profiles list \
  --project="${PROJECT_ID}" \
  --filter="location.name=${ZONE}"

echo ""
echo "--- Step 3: Filter network profiles by type (falcon, roce, or roce-metal) ---"
run_cmd gcloud compute network-profiles list \
  --project="${PROJECT_ID}" \
  --filter="falcon"

echo ""
echo "--- Step 4: Inspect full properties and features of one profile ---"
run_cmd gcloud compute network-profiles describe "${PROFILE_NAME}" \
  --project="${PROJECT_ID}"

echo ""
echo "--- Step 5: Create a custom-mode VPC bound to a network profile at create time ---"
echo "# Note: MTU defaults to 8896 bytes for RDMA network profiles."
echo "# Note: Auto subnet mode is blocked; custom mode is required."
run_cmd gcloud compute networks create "${VPC_NAME}" \
  --project="${PROJECT_ID}" \
  --subnet-mode=custom \
  --network-profile="${PROFILE_NAME}"

echo ""
echo "--- Step 6: Add an IPv4 subnet in the region matching the profile zone ---"
echo "# Skip this step for *-vpc-roce-metal, which auto-provides one /48 IPv6-only subnet."
run_cmd gcloud compute networks subnets create "${SUBNET_NAME}" \
  --project="${PROJECT_ID}" \
  --network="${VPC_NAME}" \
  --region="${REGION}" \
  --range="${SUBNET_RANGE}"

echo ""
echo "--- Step 7 (RoCE VM networks only): Create a regional RDMA_ROCE_POLICY ---"
echo "# Not supported on Falcon VPCs or RoCE bare-metal VPCs."
run_cmd gcloud compute network-firewall-policies create "${ROCE_POLICY_NAME}" \
  --project="${PROJECT_ID}" \
  --region="${REGION}" \
  --policy-type=RDMA_ROCE_POLICY

echo ""
echo "--- Step 8: Cleanup commands (run in reverse order if you created lab resources) ---"
echo "# gcloud compute network-firewall-policies delete ${ROCE_POLICY_NAME} --region=${REGION} --project=${PROJECT_ID}"
echo "# gcloud compute networks subnets delete ${SUBNET_NAME} --region=${REGION} --project=${PROJECT_ID}"
echo "# gcloud compute networks delete ${VPC_NAME} --project=${PROJECT_ID}"
echo ""
echo "Done. No production VPCs, RDMA NICs, or GPU/bare-metal instances are created by this walkthrough."
