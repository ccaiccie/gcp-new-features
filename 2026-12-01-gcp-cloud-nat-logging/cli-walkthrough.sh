#!/usr/bin/env bash
# Safe-by-default CLI walkthrough for Google Cloud NAT logging and monitoring.
# DRY-RUN BY DEFAULT: EXECUTE=0 prints commands without modifying any GCP resources.
# Set EXECUTE=1 ONLY in an isolated non-production lab project.
#
# COST AND SAFETY WARNING:
# - Do not enable verbose (ALL) logging on a production NAT gateway from this lab.
# - Do not attach this lab to a production VPC.

set -euo pipefail

EXECUTE="${EXECUTE:-0}"
PROJECT_ID="${PROJECT_ID:-your-nonprod-lab-project-id}"
REGION="${REGION:-us-central1}"
ROUTER_NAME="${ROUTER_NAME:-natlog-lab-router}"
NAT_GATEWAY="${NAT_GATEWAY:-natlog-lab-nat}"

run_cmd() {
  echo "+ $*"
  if [[ "$EXECUTE" == "1" ]]; then
    "$@"
  fi
}

echo "=== Cloud NAT Logging & Monitoring CLI Walkthrough (EXECUTE=${EXECUTE}) ==="
if [[ "$EXECUTE" != "1" ]]; then
  echo "[DRY-RUN] No commands will be executed. Export EXECUTE=1 only in a dedicated lab project."
fi

echo ""
echo "1) Inspect current NAT gateway configuration and logging status:"
run_cmd gcloud compute routers nats describe "${NAT_GATEWAY}" \
  --project="${PROJECT_ID}" \
  --router="${ROUTER_NAME}" \
  --region="${REGION}"

echo ""
echo "2) Enable Cloud NAT logging with ERRORS_ONLY (recommended low-volume starting filter):"
run_cmd gcloud compute routers nats update "${NAT_GATEWAY}" \
  --project="${PROJECT_ID}" \
  --router="${ROUTER_NAME}" \
  --region="${REGION}" \
  --enable-logging \
  --log-filter=ERRORS_ONLY

echo ""
echo "3) Optional: Switch to TRANSLATIONS_ONLY or clear filter to ALL (avoid ALL on busy production gateways):"
run_cmd gcloud compute routers nats update "${NAT_GATEWAY}" \
  --project="${PROJECT_ID}" \
  --router="${ROUTER_NAME}" \
  --region="${REGION}" \
  --enable-logging \
  --log-filter=TRANSLATIONS_ONLY

run_cmd gcloud compute routers nats update "${NAT_GATEWAY}" \
  --project="${PROJECT_ID}" \
  --router="${ROUTER_NAME}" \
  --region="${REGION}" \
  --log-filter=ALL

echo ""
echo "4) Read recent Cloud NAT log entries in JSON format:"
run_cmd gcloud logging read 'resource.type=nat_gateway' \
  --project="${PROJECT_ID}" \
  --limit=10 \
  --format=json

echo ""
echo "5) Read only dropped egress packet entries (allocation_status=DROPPED):"
run_cmd gcloud logging read \
  'resource.type="nat_gateway" AND jsonPayload.allocation_status="DROPPED"' \
  --project="${PROJECT_ID}" \
  --limit=10 \
  --format=json

echo ""
echo "6) Inspect external IP addresses currently assigned to the NAT gateway:"
run_cmd gcloud compute routers get-nat-ip-info "${ROUTER_NAME}" \
  --project="${PROJECT_ID}" \
  --region="${REGION}" \
  --nat-name="${NAT_GATEWAY}"

echo ""
echo "7) Disable Cloud NAT logging when finished testing:"
run_cmd gcloud compute routers nats update "${NAT_GATEWAY}" \
  --project="${PROJECT_ID}" \
  --router="${ROUTER_NAME}" \
  --region="${REGION}" \
  --no-enable-logging

echo ""
echo "=== Done (EXECUTE=${EXECUTE}) ==="
