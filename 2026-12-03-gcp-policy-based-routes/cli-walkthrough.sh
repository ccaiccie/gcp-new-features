#!/usr/bin/env bash
set -euo pipefail

# Safe-by-default CLI walkthrough for GCP Policy-Based Routes.
# EXECUTE=0 (default) prints commands without calling Google Cloud.
# Set EXECUTE=1 only when targeting your own lab project and you accept any cloud charges.

EXECUTE="${EXECUTE:-0}"
PROJECT_ID="${PROJECT_ID:-example-gcp-project-id}"
NETWORK="${NETWORK:-pbr-demo-vpc}"
REDIRECT_ROUTE="${REDIRECT_ROUTE:-pbr-demo-ilb-redirect}"
BYPASS_ROUTE="${BYPASS_ROUTE:-pbr-demo-skip-google-apis}"
SOURCE_RANGE="${SOURCE_RANGE:-10.20.1.0/24}"
DEST_RANGE="${DEST_RANGE:-198.51.100.0/24}"
BYPASS_DEST_RANGE="${BYPASS_DEST_RANGE:-199.36.153.8/30}"
NEXT_HOP_ILB_IP="${NEXT_HOP_ILB_IP:-10.20.2.10}"
TARGET_TAGS="${TARGET_TAGS:-app-tier}"

run_cmd() {
  echo "+ $*"
  if [[ "$EXECUTE" == "1" ]]; then
    "$@"
  fi
}

echo "Mode: EXECUTE=$EXECUTE (0 = dry-run, 1 = execute)"
echo "Project: $PROJECT_ID | Network: $NETWORK"
echo

echo "# 1. Enable the Network Connectivity API (prerequisite per official docs)"
run_cmd gcloud services enable networkconnectivity.googleapis.com --project="$PROJECT_ID"
echo

echo "# 2. Create a policy-based route targeting tagged VMs with an internal passthrough NLB next hop"
run_cmd gcloud network-connectivity policy-based-routes create "$REDIRECT_ROUTE" \
  --project="$PROJECT_ID" \
  --source-range="$SOURCE_RANGE" \
  --destination-range="$DEST_RANGE" \
  --ip-protocol=TCP \
  --protocol-version=IPv4 \
  --network="projects/${PROJECT_ID}/global/networks/${NETWORK}" \
  --next-hop-ilb-ip="$NEXT_HOP_ILB_IP" \
  --description="Redirect tagged workload TCP traffic to internal passthrough NLB" \
  --priority=1000 \
  --tags="$TARGET_TAGS"
echo

echo "# 3. Create a higher-priority route that skips other policy-based routes (DEFAULT_ROUTING)"
run_cmd gcloud network-connectivity policy-based-routes create "$BYPASS_ROUTE" \
  --project="$PROJECT_ID" \
  --source-range="$SOURCE_RANGE" \
  --destination-range="$BYPASS_DEST_RANGE" \
  --ip-protocol=ALL \
  --protocol-version=IPv4 \
  --network="projects/${PROJECT_ID}/global/networks/${NETWORK}" \
  --next-hop-other-routes=DEFAULT_ROUTING \
  --description="Skip other policy-based routes for Private Google Access VIPs" \
  --priority=500 \
  --tags="$TARGET_TAGS"
echo

echo "# 4. List policy-based routes in the project"
run_cmd gcloud network-connectivity policy-based-routes list --project="$PROJECT_ID"
echo

echo "# 5. Describe each policy-based route"
run_cmd gcloud network-connectivity policy-based-routes describe "$REDIRECT_ROUTE" --project="$PROJECT_ID"
run_cmd gcloud network-connectivity policy-based-routes describe "$BYPASS_ROUTE" --project="$PROJECT_ID"
echo

echo "# 6. Cleanup: delete policy-based routes (required before recreating to update)"
run_cmd gcloud network-connectivity policy-based-routes delete "$BYPASS_ROUTE" --project="$PROJECT_ID" --quiet
run_cmd gcloud network-connectivity policy-based-routes delete "$REDIRECT_ROUTE" --project="$PROJECT_ID" --quiet
