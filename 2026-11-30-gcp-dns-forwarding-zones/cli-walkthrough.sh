#!/usr/bin/env bash
set -euo pipefail

# Safe-by-default gcloud walkthrough for Google Cloud DNS Forwarding Zones
# and DNS Server Policies.
#
# DRY-RUN BY DEFAULT: EXECUTE=0 prints commands without running them.
# To actually execute against your own GCP project, run:
#   EXECUTE=1 PROJECT_ID="your-project" VPC_NAME="your-vpc" ./cli-walkthrough.sh

EXECUTE="${EXECUTE:-0}"
PROJECT_ID="${PROJECT_ID:-example-gcp-project-id}"
VPC_NAME="${VPC_NAME:-example-vpc}"
ZONE_NAME="${ZONE_NAME:-corp-onprem-forwarding}"
DNS_SUFFIX="${DNS_SUFFIX:-corp.example.internal.}"
POLICY_NAME="${POLICY_NAME:-hybrid-dns-server-policy}"

# Documentation-only RFC 1918 / RFC 5737 addresses
PRIVATE_TARGETS="${PRIVATE_TARGETS:-10.250.0.53,10.250.0.54}"
STANDARD_TARGETS="${STANDARD_TARGETS:-192.0.2.53}"
ALT_SERVERS="${ALT_SERVERS:-172.16.10.53,172.16.10.54}"

run_cmd() {
  if [[ "$EXECUTE" == "1" ]]; then
    echo "+ $*"
    "$@"
  else
    echo "[DRY-RUN] $*"
  fi
}

echo "=== Google Cloud DNS Forwarding & Server Policies CLI Walkthrough ==="
echo "Mode: $( [[ "$EXECUTE" == "1" ]] && echo "LIVE EXECUTION" || echo "DRY-RUN (EXECUTE=0)" )"
echo "Reminder: Private forwarding targets receive queries from 35.199.192.0/19 (TCP/UDP 53)."
echo ""

echo "--- 1. Create a Private Forwarding Zone (Private Routing) ---"
run_cmd gcloud dns managed-zones create "$ZONE_NAME" \
  --project="$PROJECT_ID" \
  --dns-name="$DNS_SUFFIX" \
  --description="Private forwarding zone to on-prem name servers" \
  --visibility="private" \
  --networks="$VPC_NAME" \
  --private-forwarding-targets="$PRIVATE_TARGETS"

echo ""
echo "--- 1b. Optional Alternative: Standard Routing Forwarding Zone ---"
echo "[EXAMPLE ONLY] Use --forwarding-targets instead of --private-forwarding-targets (cannot combine both):"
echo "  gcloud dns managed-zones create ${ZONE_NAME}-std --project=${PROJECT_ID} --dns-name=${DNS_SUFFIX} --visibility=private --networks=${VPC_NAME} --forwarding-targets=${STANDARD_TARGETS}"

echo ""
echo "--- 2. Inspect the Forwarding Zone ---"
run_cmd gcloud dns managed-zones describe "$ZONE_NAME" \
  --project="$PROJECT_ID"

echo ""
echo "--- 3. Create an Inbound + Outbound DNS Server Policy ---"
echo "Note: Adding --private-alternative-name-servers overrides default VPC DNS resolution order."
run_cmd gcloud dns policies create "$POLICY_NAME" \
  --project="$PROJECT_ID" \
  --description="Hybrid inbound and private outbound DNS server policy" \
  --networks="$VPC_NAME" \
  --enable-inbound-forwarding \
  --private-alternative-name-servers="$ALT_SERVERS"

echo ""
echo "--- 4. Verify Policy & Inbound Forwarder Entry-Point IPs ---"
run_cmd gcloud dns policies describe "$POLICY_NAME" \
  --project="$PROJECT_ID"

run_cmd gcloud compute addresses list \
  --project="$PROJECT_ID" \
  --filter="purpose=DNS_RESOLVER"

echo ""
echo "--- 5. Cleanup Commands (Tear Down When Finished) ---"
echo "[CLEANUP] gcloud dns policies delete ${POLICY_NAME} --project=${PROJECT_ID}"
echo "[CLEANUP] gcloud dns managed-zones delete ${ZONE_NAME} --project=${PROJECT_ID}"
