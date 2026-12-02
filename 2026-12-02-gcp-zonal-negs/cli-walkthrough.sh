#!/usr/bin/env bash
# Safe-by-default gcloud CLI walkthrough for Google Cloud Zonal NEGs.
# Defaults to dry-run mode (EXECUTE=0). Set EXECUTE=1 only in an isolated lab project.
# WARNING: Never run against a production project or attach to a production load balancer.

set -euo pipefail

EXECUTE="${EXECUTE:-0}"
PROJECT_ID="${PROJECT_ID:-your-nonprod-lab-project-id}"
ZONE="${ZONE:-us-central1-a}"
NETWORK="${NETWORK:-lab-zonal-neg-vpc}"
SUBNET="${SUBNET:-lab-zonal-neg-subnet}"
NEG_IP_PORT="${NEG_IP_PORT:-lab-zonal-neg-ip-port}"
NEG_IP_ONLY="${NEG_IP_ONLY:-lab-zonal-neg-ip-only}"
VM_NAME="${VM_NAME:-lab-zonal-neg-vm-1}"
VM_IP="${VM_IP:-10.200.10.10}"
PORT="${PORT:-8080}"
HC_NAME="${HC_NAME:-lab-zonal-neg-hc-serving-port}"
BACKEND_SERVICE="${BACKEND_SERVICE:-lab-zonal-neg-backend-svc}"

run_cmd() {
  echo ""
  echo "+ $*"
  if [[ "$EXECUTE" == "1" ]]; then
    "$@"
  else
    echo "  [DRY-RUN: set EXECUTE=1 to run]"
  fi
}

echo "=== Google Cloud Zonal NEGs CLI Walkthrough ==="
echo "Mode: $( [[ "$EXECUTE" == "1" ]] && echo "LIVE EXECUTION" || echo "DRY-RUN (EXECUTE=0)" )"
echo "Project: $PROJECT_ID | Zone: $ZONE | Network: $NETWORK | Subnet: $SUBNET"

# 1. Create a GCE_VM_IP_PORT zonal NEG (default network-endpoint-type is gce-vm-ip-port)
run_cmd gcloud compute network-endpoint-groups create "$NEG_IP_PORT" \
  --project="$PROJECT_ID" \
  --zone="$ZONE" \
  --network="$NETWORK" \
  --subnet="$SUBNET" \
  --default-port="$PORT"

# 2. Create a GCE_VM_IP zonal NEG (default-port is not supported for gce-vm-ip)
run_cmd gcloud compute network-endpoint-groups create "$NEG_IP_ONLY" \
  --project="$PROJECT_ID" \
  --network-endpoint-type=gce-vm-ip \
  --zone="$ZONE" \
  --network="$NETWORK" \
  --subnet="$SUBNET"

# 3. Add an IPv4 endpoint to the GCE_VM_IP_PORT zonal NEG
run_cmd gcloud compute network-endpoint-groups update "$NEG_IP_PORT" \
  --project="$PROJECT_ID" \
  --zone="$ZONE" \
  --add-endpoint="instance=$VM_NAME,ip=$VM_IP,port=$PORT"

# 4. Add an IPv4 endpoint to the GCE_VM_IP zonal NEG (no port)
run_cmd gcloud compute network-endpoint-groups update "$NEG_IP_ONLY" \
  --project="$PROJECT_ID" \
  --zone="$ZONE" \
  --add-endpoint="instance=$VM_NAME,ip=$VM_IP"

# 5. Inspect zonal NEGs and their endpoints
run_cmd gcloud compute network-endpoint-groups list \
  --project="$PROJECT_ID"

run_cmd gcloud compute network-endpoint-groups describe "$NEG_IP_PORT" \
  --project="$PROJECT_ID" \
  --zone="$ZONE"

run_cmd gcloud compute network-endpoint-groups list-network-endpoints "$NEG_IP_PORT" \
  --project="$PROJECT_ID" \
  --zone="$ZONE"

# 6. Create a centralized HTTP health check using the serving port
# Note: --use-serving-port is supported on create, not on update.
run_cmd gcloud compute health-checks create http "$HC_NAME" \
  --project="$PROJECT_ID" \
  --use-serving-port

# 7. Attach the GCE_VM_IP_PORT zonal NEG to a backend service (example with RATE balancing mode)
run_cmd gcloud compute backend-services add-backend "$BACKEND_SERVICE" \
  --project="$PROJECT_ID" \
  --global \
  --network-endpoint-group="$NEG_IP_PORT" \
  --network-endpoint-group-zone="$ZONE" \
  --balancing-mode=RATE \
  --max-rate-per-endpoint=5

# 8. Safe teardown sequence: detach NEG from backend service BEFORE deleting the NEG
run_cmd gcloud compute backend-services remove-backend "$BACKEND_SERVICE" \
  --project="$PROJECT_ID" \
  --global \
  --network-endpoint-group="$NEG_IP_PORT" \
  --network-endpoint-group-zone="$ZONE"

run_cmd gcloud compute network-endpoint-groups update "$NEG_IP_PORT" \
  --project="$PROJECT_ID" \
  --zone="$ZONE" \
  --remove-endpoint="instance=$VM_NAME,ip=$VM_IP,port=$PORT"

run_cmd gcloud compute network-endpoint-groups delete "$NEG_IP_PORT" \
  --project="$PROJECT_ID" \
  --zone="$ZONE" \
  --quiet

run_cmd gcloud compute network-endpoint-groups delete "$NEG_IP_ONLY" \
  --project="$PROJECT_ID" \
  --zone="$ZONE" \
  --quiet

echo ""
echo "=== Walkthrough complete ==="
