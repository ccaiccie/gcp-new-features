#!/usr/bin/env bash
# Safe-by-default gcloud walkthrough for Google Cloud Alias IP Ranges.
# EXECUTE=0 (default) prints commands without modifying any cloud resources.
# Set EXECUTE=1 and PROJECT_ID=<your-project> only when you intentionally want to run commands.

set -euo pipefail

EXECUTE="${EXECUTE:-0}"
PROJECT_ID="${PROJECT_ID:-your-gcp-project-id}"
REGION="${REGION:-us-central1}"
ZONE="${ZONE:-us-central1-a}"
VPC_NAME="${VPC_NAME:-alias-ip-lab-vpc}"
SUBNET_NAME="${SUBNET_NAME:-alias-ip-lab-subnet}"
VM_NAME="${VM_NAME:-alias-ip-lab-vm}"
PRIMARY_CIDR="${PRIMARY_CIDR:-10.20.0.0/24}"
SECONDARY_NAME="${SECONDARY_NAME:-services-secondary}"
SECONDARY_CIDR="${SECONDARY_CIDR:-10.30.0.0/20}"
ALIAS_PRIMARY="${ALIAS_PRIMARY:-10.20.0.100/32}"
ALIAS_SECONDARY="${ALIAS_SECONDARY:-services-secondary:10.30.1.0/28}"
ALIAS_UPDATED="${ALIAS_UPDATED:-10.20.0.100/32;services-secondary:10.30.2.0/28}"

run_cmd() {
  echo "+ $*"
  if [[ "$EXECUTE" == "1" ]]; then
    "$@"
  else
    echo "  [DRY-RUN] Skipped (set EXECUTE=1 to run)"
  fi
}

echo "=== Google Cloud Alias IP Ranges CLI Walkthrough (EXECUTE=${EXECUTE}) ==="
echo "Project: ${PROJECT_ID} | Region: ${REGION} | Zone: ${ZONE}"
echo

echo "--- Step 1: Create custom-mode VPC network ---"
run_cmd gcloud compute networks create "${VPC_NAME}" \
  --project="${PROJECT_ID}" \
  --subnet-mode=custom

echo "--- Step 2: Create subnet with primary IPv4 range ---"
run_cmd gcloud compute networks subnets create "${SUBNET_NAME}" \
  --project="${PROJECT_ID}" \
  --network="${VPC_NAME}" \
  --region="${REGION}" \
  --range="${PRIMARY_CIDR}"

echo "--- Step 3: Add a named secondary IPv4 range to the subnet ---"
run_cmd gcloud compute networks subnets update "${SUBNET_NAME}" \
  --project="${PROJECT_ID}" \
  --region="${REGION}" \
  --add-secondary-ranges="${SECONDARY_NAME}=${SECONDARY_CIDR}"

echo "--- Step 4: Create a VM with alias IP ranges (no external IP) ---"
run_cmd gcloud compute instances create "${VM_NAME}" \
  --project="${PROJECT_ID}" \
  --zone="${ZONE}" \
  --machine-type=e2-micro \
  --image-family=debian-12 \
  --image-project=debian-cloud \
  --network-interface="subnet=${SUBNET_NAME},no-address,aliases=${ALIAS_PRIMARY};${ALIAS_SECONDARY}"

echo "--- Step 5: Verify configured alias IP ranges on nic0 ---"
run_cmd gcloud compute instances describe "${VM_NAME}" \
  --project="${PROJECT_ID}" \
  --zone="${ZONE}" \
  --format="table(name,networkInterfaces[0].networkIP,networkInterfaces[0].aliasIpRanges)"

echo "--- Step 6: Replace alias IP ranges on nic0 (remember: --aliases replaces the full list) ---"
run_cmd gcloud compute instances network-interfaces update "${VM_NAME}" \
  --project="${PROJECT_ID}" \
  --zone="${ZONE}" \
  --network-interface=nic0 \
  --aliases="${ALIAS_UPDATED}"

echo "--- Step 7: Cleanup (delete VM, subnet, and VPC to avoid ongoing VM charges) ---"
run_cmd gcloud compute instances delete "${VM_NAME}" \
  --project="${PROJECT_ID}" \
  --zone="${ZONE}" \
  --quiet

run_cmd gcloud compute networks subnets delete "${SUBNET_NAME}" \
  --project="${PROJECT_ID}" \
  --region="${REGION}" \
  --quiet

run_cmd gcloud compute networks delete "${VPC_NAME}" \
  --project="${PROJECT_ID}" \
  --quiet

echo
echo "Done. Set EXECUTE=1 only when you want to execute against your own Google Cloud project."
