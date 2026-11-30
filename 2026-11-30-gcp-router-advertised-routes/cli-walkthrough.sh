#!/usr/bin/env bash
# Safe-by-default gcloud CLI walkthrough for Google Cloud Router
# Custom Advertised Routes and Advertised Route Priorities (MED).
#
# DRY-RUN BY DEFAULT: EXECUTE=0 prints each command without running it.
# To run live against an existing Cloud Router in your own lab project:
#   EXECUTE=1 PROJECT_ID="your-project" REGION="us-central1" ROUTER_NAME="your-router" ./cli-walkthrough.sh

set -euo pipefail

EXECUTE="${EXECUTE:-0}"
PROJECT_ID="${PROJECT_ID:-example-lab-project-id}"
REGION="${REGION:-us-central1}"
ROUTER_NAME="${ROUTER_NAME:-cr-adv-routes-lab-router}"
PEER_NAME="${PEER_NAME:-primary-bgp-peer}"

run_cmd() {
  echo ""
  echo "+ $*"
  if [[ "$EXECUTE" == "1" ]]; then
    "$@"
  else
    echo "  [DRY-RUN: EXECUTE=0, command not executed]"
  fi
}

echo "=== Cloud Router Custom Advertised Routes CLI Walkthrough ==="
echo "Mode: $( [[ "$EXECUTE" == "1" ]] && echo "LIVE EXECUTION" || echo "DRY-RUN (safe default, EXECUTE=0)" )"

# 1. Inspect current Cloud Router BGP configuration (advertiseMode, groups, ranges)
run_cmd gcloud compute routers describe "$ROUTER_NAME" \
  --project="$PROJECT_ID" \
  --region="$REGION" \
  --format="yaml(name,region,bgp)"

# 2. Check live BGP session status and advertised routes (requires active BGP sessions)
run_cmd gcloud compute routers get-status "$ROUTER_NAME" \
  --project="$PROJECT_ID" \
  --region="$REGION" \
  --format="yaml(result.bgpPeerStatus)"

# 3. Switch the Cloud Router to CUSTOM advertisement mode:
#    Advertise all VPC subnets PLUS Private Google Access restricted VIPs and a summary range
run_cmd gcloud compute routers update "$ROUTER_NAME" \
  --project="$PROJECT_ID" \
  --region="$REGION" \
  --advertisement-mode=custom \
  --set-advertisement-groups=all_subnets \
  --set-advertisement-ranges="199.36.153.4/30=pga-restricted-vips,10.240.0.0/16=lab-summary-prefix"

# 4. Override custom advertisements AND base advertised route priority (MED) on one BGP peer
#    Lower MED wins (0-65535; default 100; official docs recommend 0-200 for regional preference)
run_cmd gcloud compute routers update-bgp-peer "$ROUTER_NAME" \
  --project="$PROJECT_ID" \
  --region="$REGION" \
  --peer-name="$PEER_NAME" \
  --advertisement-mode=CUSTOM \
  --set-advertisement-groups=ALL_SUBNETS \
  --set-advertisement-ranges="199.36.153.4/30=pga-restricted-vips" \
  --advertised-route-priority=100

# 5. Revert the Cloud Router back to DEFAULT advertisement mode
run_cmd gcloud compute routers update "$ROUTER_NAME" \
  --project="$PROJECT_ID" \
  --region="$REGION" \
  --advertisement-mode=default

echo ""
echo "Walkthrough complete."
