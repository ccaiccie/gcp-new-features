#!/usr/bin/env bash
# Safe-by-default gcloud walkthrough for Google Cloud proxy-only subnets.
# Dry-run by default: set EXECUTE=1 only when you intentionally want to run commands
# against your own configured gcloud project.

set -euo pipefail

EXECUTE="${EXECUTE:-0}"
PROJECT_ID="${PROJECT_ID:-your-gcp-project-id}"
REGION="${REGION:-us-central1}"
VPC_NAME="${VPC_NAME:-proxy-subnet-lab-vpc}"
ACTIVE_SUBNET="${ACTIVE_SUBNET:-proxy-only-regional-active}"
ACTIVE_RANGE="${ACTIVE_RANGE:-10.129.0.0/23}"
BACKUP_SUBNET="${BACKUP_SUBNET:-proxy-only-regional-backup}"
BACKUP_RANGE="${BACKUP_RANGE:-10.130.0.0/22}"
GLOBAL_SUBNET="${GLOBAL_SUBNET:-proxy-only-global-active}"
GLOBAL_RANGE="${GLOBAL_RANGE:-10.131.0.0/23}"
FW_RULE="${FW_RULE:-proxy-subnet-lab-vpc-allow-regional-proxies}"
DRAIN_TIMEOUT="${DRAIN_TIMEOUT:-300s}"

run_cmd() {
  echo "+ $*"
  if [[ "${EXECUTE}" == "1" ]]; then
    "$@"
  else
    echo "  [DRY-RUN] Skipped (set EXECUTE=1 to run)"
  fi
}

echo "=== Google Cloud Proxy-Only Subnets CLI Walkthrough ==="
echo "Mode: EXECUTE=${EXECUTE} (0 = dry-run, 1 = live execution)"
echo "Project: ${PROJECT_ID} | Region: ${REGION} | VPC: ${VPC_NAME}"
echo ""

echo "--- Step 1: Create custom-mode VPC (add --enable-ula-internal-ipv6 for dual-stack) ---"
run_cmd gcloud compute networks create "${VPC_NAME}" \
  --project="${PROJECT_ID}" \
  --subnet-mode=custom

echo ""
echo "--- Step 2: Create ACTIVE REGIONAL_MANAGED_PROXY subnet (/23 recommended, /26 min) ---"
run_cmd gcloud compute networks subnets create "${ACTIVE_SUBNET}" \
  --project="${PROJECT_ID}" \
  --purpose=REGIONAL_MANAGED_PROXY \
  --role=ACTIVE \
  --region="${REGION}" \
  --network="${VPC_NAME}" \
  --range="${ACTIVE_RANGE}"

echo ""
echo "--- Step 3: Optional ACTIVE GLOBAL_MANAGED_PROXY subnet (cross-region internal LBs) ---"
run_cmd gcloud compute networks subnets create "${GLOBAL_SUBNET}" \
  --project="${PROJECT_ID}" \
  --purpose=GLOBAL_MANAGED_PROXY \
  --role=ACTIVE \
  --region="${REGION}" \
  --network="${VPC_NAME}" \
  --range="${GLOBAL_RANGE}"

echo ""
echo "--- Step 4: Allow backend ingress from the proxy-only subnet ---"
run_cmd gcloud compute firewall-rules create "${FW_RULE}" \
  --project="${PROJECT_ID}" \
  --network="${VPC_NAME}" \
  --direction=INGRESS \
  --action=ALLOW \
  --rules=tcp:80,tcp:443,tcp:8080 \
  --source-ranges="${ACTIVE_RANGE}" \
  --target-tags=allow-envoy-proxies

echo ""
echo "--- Step 5: Verify proxy-only subnet purpose, role, and state ---"
run_cmd gcloud compute networks subnets describe "${ACTIVE_SUBNET}" \
  --project="${PROJECT_ID}" \
  --region="${REGION}"

echo ""
echo "--- Step 6: Zero-downtime replacement workflow (create BACKUP, widen FW, promote + drain) ---"
run_cmd gcloud compute networks subnets create "${BACKUP_SUBNET}" \
  --project="${PROJECT_ID}" \
  --purpose=REGIONAL_MANAGED_PROXY \
  --role=BACKUP \
  --region="${REGION}" \
  --network="${VPC_NAME}" \
  --range="${BACKUP_RANGE}"

run_cmd gcloud compute firewall-rules update "${FW_RULE}" \
  --project="${PROJECT_ID}" \
  --source-ranges="${ACTIVE_RANGE},${BACKUP_RANGE}"

run_cmd gcloud compute networks subnets update "${BACKUP_SUBNET}" \
  --project="${PROJECT_ID}" \
  --region="${REGION}" \
  --role=ACTIVE \
  --drain-timeout="${DRAIN_TIMEOUT}"

echo "# Monitor original subnet until state changes from DRAINING to READY (with role BACKUP):"
run_cmd gcloud compute networks subnets describe "${ACTIVE_SUBNET}" \
  --project="${PROJECT_ID}" \
  --region="${REGION}"

echo ""
echo "--- Step 7: Narrow firewall and clean teardown order (BACKUP before ACTIVE) ---"
run_cmd gcloud compute firewall-rules update "${FW_RULE}" \
  --project="${PROJECT_ID}" \
  --source-ranges="${BACKUP_RANGE}"

run_cmd gcloud compute networks subnets delete "${ACTIVE_SUBNET}" \
  --project="${PROJECT_ID}" \
  --region="${REGION}" --quiet

run_cmd gcloud compute networks subnets delete "${BACKUP_SUBNET}" \
  --project="${PROJECT_ID}" \
  --region="${REGION}" --quiet

run_cmd gcloud compute networks subnets delete "${GLOBAL_SUBNET}" \
  --project="${PROJECT_ID}" \
  --region="${REGION}" --quiet

run_cmd gcloud compute firewall-rules delete "${FW_RULE}" \
  --project="${PROJECT_ID}" --quiet

run_cmd gcloud compute networks delete "${VPC_NAME}" \
  --project="${PROJECT_ID}" --quiet
