#!/usr/bin/env bash
set -euo pipefail

# ==============================================================================
# Google Cloud Serverless VPC Access - Safe-by-Default CLI Walkthrough
# ==============================================================================
# DRY-RUN BY DEFAULT: EXECUTE=0 prints every command without modifying GCP.
# COST & SAFETY WARNING: Do NOT run EXECUTE=1 against a production project.
# Connectors bill continuously as Compute Engine VMs and do not scale in.
# ==============================================================================

EXECUTE="${EXECUTE:-0}"
PROJECT_ID="${PROJECT_ID:-your-nonprod-sandbox-project}"
REGION="${REGION:-us-central1}"
VPC_NETWORK="${VPC_NETWORK:-svpc-lab-vpc}"
SUBNET_NAME="${SUBNET_NAME:-svpc-lab-conn-sub}"
SUBNET_CIDR="${SUBNET_CIDR:-10.8.0.0/28}"
CONNECTOR_NAME="${CONNECTOR_NAME:-svpc-lab-conn}"
MACHINE_TYPE="${MACHINE_TYPE:-e2-micro}"
MIN_INSTANCES="${MIN_INSTANCES:-2}"
MAX_INSTANCES="${MAX_INSTANCES:-3}"

run_cmd() {
  if [[ "$EXECUTE" == "1" ]]; then
    echo "+ $*"
    "$@"
  else
    echo "[DRY-RUN] $*"
  fi
}

echo "=== Mode: $([[ "$EXECUTE" == "1" ]] && echo "LIVE EXECUTION" || echo "DRY-RUN (EXECUTE=0)") ==="
echo "Project: $PROJECT_ID | Region: $REGION | Connector: $CONNECTOR_NAME"
echo

echo "1. Check supported regions for Serverless VPC Access (note: asia-southeast3 is unsupported):"
run_cmd gcloud compute networks vpc-access locations list --project="$PROJECT_ID"
echo

echo "2. Enable the Serverless VPC Access API:"
run_cmd gcloud services enable vpcaccess.googleapis.com --project="$PROJECT_ID"
echo

echo "3. Create a dedicated /28 PRIVATE-purpose subnet (or verify an existing one):"
run_cmd gcloud compute networks subnets create "$SUBNET_NAME" \
  --project="$PROJECT_ID" \
  --region="$REGION" \
  --network="$VPC_NETWORK" \
  --range="$SUBNET_CIDR" \
  --purpose=PRIVATE

run_cmd gcloud compute networks subnets describe "$SUBNET_NAME" \
  --project="$PROJECT_ID" \
  --region="$REGION"
echo

echo "4. Create the Serverless VPC Access connector using the dedicated /28 subnet:"
run_cmd gcloud compute networks vpc-access connectors create "$CONNECTOR_NAME" \
  --project="$PROJECT_ID" \
  --region="$REGION" \
  --subnet="$SUBNET_NAME" \
  --min-instances="$MIN_INSTANCES" \
  --max-instances="$MAX_INSTANCES" \
  --machine-type="$MACHINE_TYPE"
echo

echo "5. Verify the connector reaches state: READY:"
run_cmd gcloud compute networks vpc-access connectors describe "$CONNECTOR_NAME" \
  --project="$PROJECT_ID" \
  --region="$REGION"
echo

echo "6. Example: Attach or clear a connector on an existing Cloud Run service (review before running):"
echo "[EXAMPLE ONLY] gcloud run services update YOUR_SERVICE --region=$REGION --vpc-connector=$CONNECTOR_NAME"
echo "[EXAMPLE ONLY] gcloud run services update YOUR_SERVICE --region=$REGION --clear-vpc-connector"
echo

echo "7. Teardown (CRITICAL: detach all serverless services BEFORE deleting the connector):"
run_cmd gcloud compute networks vpc-access connectors delete "$CONNECTOR_NAME" \
  --project="$PROJECT_ID" \
  --region="$REGION" \
  --quiet
echo

echo "Walkthrough complete. To run in a non-production sandbox, set EXECUTE=1 explicitly."
