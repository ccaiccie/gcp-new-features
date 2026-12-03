#!/usr/bin/env bash
# Safe-by-default gcloud CLI walkthrough for Compute Engine HA Controllers (Feature Preview).
# Dry-run by default: EXECUTE=0 prints commands without running them.
# To execute against a sandbox project you own, run:
#   EXECUTE=1 PROJECT_ID="your-project" REGION="us-central1" \
#   PRIMARY_ZONE="us-central1-a" SECONDARY_ZONE="us-central1-b" \
#   INSTANCE_NAME="hac-lab-vm" HA_CONTROLLER_NAME="hac-lab-controller" \
#   ./cli-walkthrough.sh

set -euo pipefail

EXECUTE="${EXECUTE:-0}"
TRIGGER_FAILOVER="${TRIGGER_FAILOVER:-0}"
RUN_CLEANUP="${RUN_CLEANUP:-0}"

PROJECT_ID="${PROJECT_ID:-YOUR_PROJECT_ID}"
REGION="${REGION:-us-central1}"
PRIMARY_ZONE="${PRIMARY_ZONE:-us-central1-a}"
SECONDARY_ZONE="${SECONDARY_ZONE:-us-central1-b}"
INSTANCE_NAME="${INSTANCE_NAME:-hac-lab-vm}"
HA_CONTROLLER_NAME="${HA_CONTROLLER_NAME:-hac-lab-controller}"

run_cmd() {
  echo "+ $*"
  if [[ "$EXECUTE" == "1" ]]; then
    "$@"
  fi
}

echo "=== Compute Engine HA Controllers CLI Walkthrough (Feature Preview) ==="
echo "Mode: EXECUTE=${EXECUTE} (0 = dry-run, 1 = live execution)"
echo "Cost Warning: Regional disks cost 2x zonal storage. Detached zonal disks after"
echo "              conversion bill until deleted. Automatic capacity guarantee fee is"
echo "              waived only during Preview."
echo ""

echo "--- Step 1: Verify project uses zonal DNS (required before controller creation) ---"
run_cmd gcloud compute project-info describe \
  --project="${PROJECT_ID}" \
  --format="value(commonInstanceMetadata.items.filter(key:VmDnsSetting))"
echo ""

echo "--- Step 2: Create HA controller (on-demand capacity, manual-only, auto network config) ---"
run_cmd gcloud preview compute ha-controllers create "${HA_CONTROLLER_NAME}" \
  --project="${PROJECT_ID}" \
  --region="${REGION}" \
  --instance-name="${INSTANCE_NAME}" \
  --failover-initiation=manual-only \
  --zone-configuration="zone=${PRIMARY_ZONE}" \
  --zone-configuration="zone=${SECONDARY_ZONE}" \
  --network-auto-configuration=stack-type=ipv4-only
echo ""

echo "--- Step 3: List and describe HA controller (check shared internal IP & readiness) ---"
run_cmd gcloud preview compute ha-controllers list \
  --project="${PROJECT_ID}" \
  --regions="${REGION}"

run_cmd gcloud preview compute ha-controllers describe "${HA_CONTROLLER_NAME}" \
  --project="${PROJECT_ID}" \
  --region="${REGION}"
echo ""
echo "Check these fields in describe output before any failover:"
echo "  - networkingAutoConfiguration.internal.ipAddress (shared internal IP for clients/DNS)"
echo "  - status.readyForFailover (must be true)"
echo "  - status.zoneStatus for ${SECONDARY_ZONE} (secondary zone ready)"
echo ""

echo "--- Step 4: Optional update (only description or failover-initiation can be updated) ---"
run_cmd gcloud preview compute ha-controllers update "${HA_CONTROLLER_NAME}" \
  --project="${PROJECT_ID}" \
  --region="${REGION}" \
  --description="HA controller lab - manual-only failover"
echo ""

echo "--- Step 5: Optional manual failover (explicit opt-in: TRIGGER_FAILOVER=1) ---"
echo "PRE-FAILOVER CHECKLIST (per official docs):"
echo "  1. Confirm status.readyForFailover is true and status.zoneStatus for ${SECONDARY_ZONE} is ready."
echo "  2. Pause or quiesce your application/database so uncommitted memory and OS buffers"
echo "     are flushed to the regional disks (memory is NOT replicated across zones)."
echo "  3. Expect active network connections to drop during failover; clients must retry."
if [[ "$TRIGGER_FAILOVER" == "1" ]]; then
  run_cmd gcloud preview compute ha-controllers failover "${HA_CONTROLLER_NAME}" \
    --project="${PROJECT_ID}" \
    --region="${REGION}" \
    --failover-to-zone="${SECONDARY_ZONE}"
else
  echo "# Skipped (set TRIGGER_FAILOVER=1 to run):"
  echo "gcloud preview compute ha-controllers failover ${HA_CONTROLLER_NAME} \\"
  echo "  --project=${PROJECT_ID} \\"
  echo "  --region=${REGION} \\"
  echo "  --failover-to-zone=${SECONDARY_ZONE}"
fi
echo ""

echo "--- Step 6: Cleanup (MUST delete HA controller BEFORE deleting the managed VM) ---"
if [[ "$RUN_CLEANUP" == "1" ]]; then
  run_cmd gcloud preview compute ha-controllers delete "${HA_CONTROLLER_NAME}" \
    --project="${PROJECT_ID}" \
    --region="${REGION}"
  echo "# After the HA controller is deleted, you may delete the VM and regional disk."
else
  echo "# Skipped (set RUN_CLEANUP=1 to run):"
  echo "gcloud preview compute ha-controllers delete ${HA_CONTROLLER_NAME} \\"
  echo "  --project=${PROJECT_ID} \\"
  echo "  --region=${REGION}"
  echo "# Only after controller deletion can Compute Engine delete the managed VM."
fi
