#!/usr/bin/env bash
# Safe-by-default gcloud walkthrough for GCP Connection Draining.
# Dry-run by default (EXECUTE=0): prints every command without running it.
# To execute against your own GCP project, set:
#   PROJECT_ID="your-project-id" EXECUTE=1 ./cli-walkthrough.sh

set -euo pipefail

EXECUTE="${EXECUTE:-0}"
PROJECT_ID="${PROJECT_ID:-your-gcp-project-id}"
REGION="${REGION:-us-central1}"
BACKEND_SERVICE_GLOBAL="${BACKEND_SERVICE_GLOBAL:-cd-lab-global-bs}"
BACKEND_SERVICE_REGIONAL="${BACKEND_SERVICE_REGIONAL:-cd-lab-regional-bs}"
HEALTH_CHECK_GLOBAL="${HEALTH_CHECK_GLOBAL:-cd-lab-global-hc}"
HEALTH_CHECK_REGIONAL="${HEALTH_CHECK_REGIONAL:-cd-lab-regional-hc}"
DRAIN_TIMEOUT_SEC="${DRAIN_TIMEOUT_SEC:-300}"

if [[ "${DRAIN_TIMEOUT_SEC}" -lt 0 || "${DRAIN_TIMEOUT_SEC}" -gt 3600 ]]; then
  echo "ERROR: DRAIN_TIMEOUT_SEC must be between 0 and 3600 seconds inclusive." >&2
  exit 1
fi

run_cmd() {
  if [[ "${EXECUTE}" == "1" ]]; then
    echo "+ $*"
    "$@"
  else
    echo "[DRY-RUN] $*"
  fi
}

echo "=== GCP Connection Draining CLI Walkthrough ==="
echo "Mode: EXECUTE=${EXECUTE} (0 = dry-run only, 1 = execute)"
echo "Project: ${PROJECT_ID} | Region: ${REGION} | Timeout: ${DRAIN_TIMEOUT_SEC}s"
echo

echo "--- 1. Create a global health check and global backend service ---"
run_cmd gcloud compute health-checks create http "${HEALTH_CHECK_GLOBAL}" \
  --project="${PROJECT_ID}" \
  --port=80

run_cmd gcloud compute backend-services create "${BACKEND_SERVICE_GLOBAL}" \
  --project="${PROJECT_ID}" \
  --global \
  --protocol=HTTP \
  --health-checks="${HEALTH_CHECK_GLOBAL}" \
  --connection-draining-timeout="${DRAIN_TIMEOUT_SEC}"

echo
echo "--- 2. Update connection draining timeout on an existing global or cross-region backend service ---"
run_cmd gcloud compute backend-services update "${BACKEND_SERVICE_GLOBAL}" \
  --project="${PROJECT_ID}" \
  --global \
  --connection-draining-timeout="${DRAIN_TIMEOUT_SEC}"

echo
echo "--- 3. Create a regional health check and regional backend service ---"
run_cmd gcloud compute health-checks create http "${HEALTH_CHECK_REGIONAL}" \
  --project="${PROJECT_ID}" \
  --region="${REGION}" \
  --port=80

run_cmd gcloud compute backend-services create "${BACKEND_SERVICE_REGIONAL}" \
  --project="${PROJECT_ID}" \
  --region="${REGION}" \
  --load-balancing-scheme=INTERNAL_MANAGED \
  --protocol=HTTP \
  --health-checks="${HEALTH_CHECK_REGIONAL}" \
  --health-checks-region="${REGION}" \
  --connection-draining-timeout="${DRAIN_TIMEOUT_SEC}"

echo
echo "--- 4. Update connection draining timeout on an existing regional backend service ---"
run_cmd gcloud compute backend-services update "${BACKEND_SERVICE_REGIONAL}" \
  --project="${PROJECT_ID}" \
  --region="${REGION}" \
  --connection-draining-timeout="${DRAIN_TIMEOUT_SEC}"

echo
echo "--- 5. Inspect the configured connectionDraining field ---"
run_cmd gcloud compute backend-services describe "${BACKEND_SERVICE_REGIONAL}" \
  --project="${PROJECT_ID}" \
  --region="${REGION}" \
  --format="yaml(name,loadBalancingScheme,protocol,connectionDraining)"

echo
echo "--- 6. Disable connection draining explicitly (set timeout to 0) ---"
run_cmd gcloud compute backend-services update "${BACKEND_SERVICE_REGIONAL}" \
  --project="${PROJECT_ID}" \
  --region="${REGION}" \
  --connection-draining-timeout=0

echo
echo "--- 7. Cleanup / teardown commands ---"
run_cmd gcloud compute backend-services delete "${BACKEND_SERVICE_REGIONAL}" \
  --project="${PROJECT_ID}" \
  --region="${REGION}" \
  --quiet

run_cmd gcloud compute health-checks delete "${HEALTH_CHECK_REGIONAL}" \
  --project="${PROJECT_ID}" \
  --region="${REGION}" \
  --quiet

run_cmd gcloud compute backend-services delete "${BACKEND_SERVICE_GLOBAL}" \
  --project="${PROJECT_ID}" \
  --global \
  --quiet

run_cmd gcloud compute health-checks delete "${HEALTH_CHECK_GLOBAL}" \
  --project="${PROJECT_ID}" \
  --global \
  --quiet

echo
echo "Done. Set EXECUTE=1 to run against your own project."
