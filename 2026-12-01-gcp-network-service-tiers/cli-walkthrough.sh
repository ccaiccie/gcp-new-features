#!/usr/bin/env bash
# Safe-by-default gcloud CLI walkthrough for Google Cloud Network Service Tiers.
# Defaults to EXECUTE=0 (dry-run mode): prints every command without running it.
# To execute against a non-production sandbox project, run:
#   PROJECT_ID="your-sandbox-project" REGION="us-central1" EXECUTE=1 ./cli-walkthrough.sh

set -euo pipefail

EXECUTE="${EXECUTE:-0}"
PROJECT_ID="${PROJECT_ID:-your-sandbox-project-id}"
REGION="${REGION:-us-central1}"
ZONE="${ZONE:-us-central1-a}"
PREFIX="${PREFIX:-nst-lab}"

run_cmd() {
  if [[ "${EXECUTE}" == "1" ]]; then
    echo "[EXEC] $*"
    "$@"
  else
    echo "[DRY-RUN] $*"
  fi
}

echo "=== Google Cloud Network Service Tiers CLI Walkthrough ==="
echo "Mode: EXECUTE=${EXECUTE} (0 = dry-run, 1 = execute)"
echo "Project: ${PROJECT_ID} | Region: ${REGION} | Zone: ${ZONE}"
echo "WARNING: Never change the network tier of a production project, VM, or forwarding rule."
echo

echo "--- 1. Inspect current project default network tier (read-only) ---"
run_cmd gcloud compute project-info describe \
  --project="${PROJECT_ID}" \
  --format="value(defaultNetworkTier)"

echo
echo "--- 2. (Optional, non-prod only) Set project default network tier ---"
echo "# Reminder: changing the project default affects only newly created eligible resources."
run_cmd gcloud compute project-info update \
  --project="${PROJECT_ID}" \
  --default-network-tier=STANDARD

echo
echo "--- 3. Reserve a Standard Tier regional external IP address ---"
run_cmd gcloud compute addresses create "${PREFIX}-standard-ip" \
  --project="${PROJECT_ID}" \
  --region="${REGION}" \
  --network-tier=STANDARD

echo
echo "--- 4. Verify the reserved address and its network tier ---"
run_cmd gcloud compute addresses describe "${PREFIX}-standard-ip" \
  --project="${PROJECT_ID}" \
  --region="${REGION}" \
  --format="table(name,address,region.basename(),networkTier,status)"

echo
echo "--- 5. Create an instance template using Standard Tier ---"
run_cmd gcloud compute instance-templates create "${PREFIX}-std-template" \
  --project="${PROJECT_ID}" \
  --machine-type=e2-micro \
  --network-tier=STANDARD

echo
echo "--- 6. Create a VM directly in Standard Tier ---"
run_cmd gcloud compute instances create "${PREFIX}-std-vm" \
  --project="${PROJECT_ID}" \
  --zone="${ZONE}" \
  --machine-type=e2-micro \
  --network-tier=STANDARD

echo
echo "--- 7. Inspect active external IPs and forwarding rules by network tier ---"
run_cmd gcloud compute addresses list \
  --project="${PROJECT_ID}" \
  --format="table(name,address,region.basename(),addressType,networkTier,status)"

run_cmd gcloud compute forwarding-rules list \
  --project="${PROJECT_ID}" \
  --format="table(name,region.basename(),IPAddress,loadBalancingScheme,networkTier)"

echo
echo "--- 8. Cleanup commands (always remove lab resources when finished) ---"
run_cmd gcloud compute instances delete "${PREFIX}-std-vm" \
  --project="${PROJECT_ID}" \
  --zone="${ZONE}" \
  --quiet

run_cmd gcloud compute instance-templates delete "${PREFIX}-std-template" \
  --project="${PROJECT_ID}" \
  --quiet

run_cmd gcloud compute addresses delete "${PREFIX}-standard-ip" \
  --project="${PROJECT_ID}" \
  --region="${REGION}" \
  --quiet

echo
echo "--- 9. Restore project default network tier to PREMIUM if changed ---"
run_cmd gcloud compute project-info update \
  --project="${PROJECT_ID}" \
  --default-network-tier=PREMIUM
