#!/usr/bin/env bash
# Safe-by-default gcloud CLI walkthrough for Cloud Load Balancing health check logging.
# Dry-run by default: EXECUTE=0 prints every command without running it.
# WARNING: Do not point this script at a production load balancer or modify production health checks.

set -euo pipefail

EXECUTE="${EXECUTE:-0}"
PROJECT_ID="${PROJECT_ID:-your-nonprod-sandbox-project}"
REGION="${REGION:-us-central1}"
GLOBAL_HC_NAME="${GLOBAL_HC_NAME:-lab-hc-log-global-http}"
REGIONAL_HC_NAME="${REGIONAL_HC_NAME:-lab-hc-log-regional-tcp}"
BACKEND_IP="${BACKEND_IP:-198.51.100.10}"
INSTANCE_GROUP_NAME="${INSTANCE_GROUP_NAME:-lab-example-ig}"
NEG_ID="${NEG_ID:-0000000000000000000}"

run_cmd() {
  echo "+ $*"
  if [[ "$EXECUTE" == "1" ]]; then
    "$@"
  fi
}

echo "=== Cloud Load Balancing Health Check Logging CLI Walkthrough ==="
echo "Mode: EXECUTE=${EXECUTE} (0 = dry-run only, 1 = execute against PROJECT_ID=${PROJECT_ID})"
echo "WARNING: Never run against a production project or production health check."
echo ""

echo "--- 1. Create a new global HTTP health check with logging enabled ---"
run_cmd gcloud compute health-checks create http "${GLOBAL_HC_NAME}" \
  --project="${PROJECT_ID}" \
  --global \
  --port=80 \
  --request-path="/healthz" \
  --check-interval=5s \
  --timeout=5s \
  --healthy-threshold=2 \
  --unhealthy-threshold=2 \
  --enable-logging

echo ""
echo "--- 2. Create a new regional TCP health check with logging enabled ---"
run_cmd gcloud compute health-checks create tcp "${REGIONAL_HC_NAME}" \
  --project="${PROJECT_ID}" \
  --region="${REGION}" \
  --port=8080 \
  --enable-logging

echo ""
echo "--- 3. Inspect the health check configuration (verify logConfig.enable) ---"
run_cmd gcloud compute health-checks describe "${GLOBAL_HC_NAME}" \
  --project="${PROJECT_ID}" \
  --global

echo ""
echo "--- 4. Disable logging on an existing health check ---"
run_cmd gcloud compute health-checks update http "${GLOBAL_HC_NAME}" \
  --project="${PROJECT_ID}" \
  --global \
  --no-enable-logging

echo ""
echo "--- 5. Re-enable logging on an existing health check ---"
run_cmd gcloud compute health-checks update http "${GLOBAL_HC_NAME}" \
  --project="${PROJECT_ID}" \
  --global \
  --enable-logging

echo ""
echo "--- 6. Read health check transition logs with documented filters ---"
echo "# Base filter (all health check logs in project):"
run_cmd gcloud logging read \
  "logName=\"projects/${PROJECT_ID}/logs/compute.googleapis.com%2Fhealthchecks\"" \
  --project="${PROJECT_ID}" \
  --limit=10

echo ""
echo "# Filter by backend instance IP address:"
run_cmd gcloud logging read \
  "logName=\"projects/${PROJECT_ID}/logs/compute.googleapis.com%2Fhealthchecks\" AND jsonPayload.healthCheckProbeResult.ipAddress=\"${BACKEND_IP}\"" \
  --project="${PROJECT_ID}" \
  --limit=10

echo ""
echo "# Filter for endpoints that transitioned from HEALTHY to TIMEOUT:"
run_cmd gcloud logging read \
  "logName=\"projects/${PROJECT_ID}/logs/compute.googleapis.com%2Fhealthchecks\" AND jsonPayload.healthCheckProbeResult.previousDetailedHealthState=\"HEALTHY\" AND jsonPayload.healthCheckProbeResult.detailedHealthState=\"TIMEOUT\"" \
  --project="${PROJECT_ID}" \
  --limit=10

echo ""
echo "# Filter by GCE Instance Group:"
run_cmd gcloud logging read \
  "logName=\"projects/${PROJECT_ID}/logs/compute.googleapis.com%2Fhealthchecks\" AND resource.type=\"gce_instance_group\" AND resource.labels.instance_group_name=\"${INSTANCE_GROUP_NAME}\"" \
  --project="${PROJECT_ID}" \
  --limit=10

echo ""
echo "# Filter by Network Endpoint Group (NEG):"
run_cmd gcloud logging read \
  "logName=\"projects/${PROJECT_ID}/logs/compute.googleapis.com%2Fhealthchecks\" AND resource.type=\"gce_network_endpoint_group\" AND resource.labels.network_endpoint_group_id=\"${NEG_ID}\"" \
  --project="${PROJECT_ID}" \
  --limit=10

echo ""
echo "--- 7. Cleanup lab health checks when finished ---"
run_cmd gcloud compute health-checks delete "${GLOBAL_HC_NAME}" \
  --project="${PROJECT_ID}" \
  --global \
  --quiet

run_cmd gcloud compute health-checks delete "${REGIONAL_HC_NAME}" \
  --project="${PROJECT_ID}" \
  --region="${REGION}" \
  --quiet
