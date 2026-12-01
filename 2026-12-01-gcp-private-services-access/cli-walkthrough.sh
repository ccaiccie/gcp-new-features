#!/usr/bin/env bash
# Safe-by-default gcloud CLI walkthrough for Google Cloud Private Services Access.
# Defaults to EXECUTE=0 (dry-run only: prints exact official commands without running them).
#
# WARNING: Never run with EXECUTE=1 against a production VPC or production project.
# Allocated ranges and peered managed services can be difficult to unwind.

set -euo pipefail

EXECUTE="${EXECUTE:-0}"
PROJECT_ID="${PROJECT_ID:-your-nonprod-project-id}"
VPC_NETWORK="${VPC_NETWORK:-psa-lab-vpc}"
RANGE_NAME="${RANGE_NAME:-google-managed-services-${VPC_NETWORK}}"
RANGE_ADDRESS="${RANGE_ADDRESS:-10.240.0.0}"
PREFIX_LENGTH="${PREFIX_LENGTH:-16}"
DNS_PEERING_NAME="${DNS_PEERING_NAME:-psa-lab-dns}"
DNS_SUFFIX="${DNS_SUFFIX:-lab.internal.}"

run_cmd() {
  if [[ "$EXECUTE" == "1" ]]; then
    echo "[EXEC] $*"
    "$@"
  else
    echo "[DRY-RUN] $*"
  fi
}

echo "=== Google Cloud Private Services Access CLI Walkthrough ==="
echo "Mode: EXECUTE=${EXECUTE} (0 = dry-run, 1 = execute)"
echo "Project: ${PROJECT_ID} | VPC: ${VPC_NETWORK} | Range: ${RANGE_ADDRESS}/${PREFIX_LENGTH}"
echo ""

echo "--- Step 1: Enable the Service Networking API ---"
run_cmd gcloud services enable servicenetworking.googleapis.com \
  --project="${PROJECT_ID}"

echo ""
echo "--- Step 2: Allocate a global internal IPv4 range for VPC_PEERING ---"
run_cmd gcloud compute addresses create "${RANGE_NAME}" \
  --project="${PROJECT_ID}" \
  --global \
  --purpose=VPC_PEERING \
  --addresses="${RANGE_ADDRESS}" \
  --prefix-length="${PREFIX_LENGTH}" \
  --description="Allocated range for Google-managed services (lab)" \
  --network="${VPC_NETWORK}"

echo ""
echo "--- Step 3: Verify allocated IPv4 ranges ---"
run_cmd gcloud compute addresses list \
  --project="${PROJECT_ID}" \
  --global \
  --filter="purpose=VPC_PEERING"

echo ""
echo "--- Step 4: Create the private connection via Service Networking ---"
run_cmd gcloud services vpc-peerings connect \
  --project="${PROJECT_ID}" \
  --service=servicenetworking.googleapis.com \
  --ranges="${RANGE_NAME}" \
  --network="${VPC_NETWORK}"

echo ""
echo "--- Step 5: List private connections and imported peering routes ---"
run_cmd gcloud services vpc-peerings list \
  --project="${PROJECT_ID}" \
  --network="${VPC_NETWORK}"

run_cmd gcloud compute routes list \
  --project="${PROJECT_ID}" \
  --filter="network:${VPC_NETWORK}"

echo ""
echo "--- Step 6 (Optional): Share a private DNS zone (not supported by Cloud SQL) ---"
run_cmd gcloud services peered-dns-domains create "${DNS_PEERING_NAME}" \
  --project="${PROJECT_ID}" \
  --network="${VPC_NETWORK}" \
  --dns-suffix="${DNS_SUFFIX}"

run_cmd gcloud services peered-dns-domains list \
  --project="${PROJECT_ID}" \
  --network="${VPC_NETWORK}"

echo ""
echo "--- Safe Teardown Reference (run only after ALL managed service instances are deleted) ---"
echo "# Note: Some services (such as Cloud SQL) wait up to 4 days after instance deletion"
echo "# before releasing producer resources. Never delete the VPC peering directly."
echo "gcloud services peered-dns-domains delete ${DNS_PEERING_NAME} --project=${PROJECT_ID} --network=${VPC_NETWORK}"
echo "gcloud services vpc-peerings delete --project=${PROJECT_ID} --service=servicenetworking.googleapis.com --network=${VPC_NETWORK}"
echo "gcloud compute addresses delete ${RANGE_NAME} --project=${PROJECT_ID} --global"
