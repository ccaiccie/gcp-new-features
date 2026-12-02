#!/usr/bin/env bash
set -euo pipefail

# Safe-by-default Media CDN gcloud CLI walkthrough.
# EXECUTE defaults to 0 (dry-run). Commands are printed only unless EXECUTE=1 is set explicitly.
EXECUTE="${EXECUTE:-0}"
PROJECT_ID="${PROJECT_ID:-example-media-cdn-project}"
ORIGIN_NAME="${ORIGIN_NAME:-lab-media-origin}"
SERVICE_NAME="${SERVICE_NAME:-lab-media-service}"
KEYSET_NAME="${KEYSET_NAME:-lab-media-keyset}"

run_cmd() {
  echo ""
  echo "# $1"
  shift
  if [[ "$EXECUTE" == "1" ]]; then
    echo "+ $*"
    "$@"
  else
    echo "[DRY-RUN EXECUTE=0] $*"
  fi
}

echo "=================================================================="
echo "Google Cloud Media CDN - Documented gcloud CLI Walkthrough"
echo "Mode: EXECUTE=${EXECUTE} (0 = dry-run, 1 = live execution)"
echo "Project: ${PROJECT_ID}"
echo "=================================================================="

run_cmd "1. Check gcloud CLI version (official docs require 345.0.0 or later)" \
  gcloud version

run_cmd "2. Enable required APIs (Network Services API and Certificate Manager API)" \
  gcloud services enable networkservices.googleapis.com certificatemanager.googleapis.com --project="${PROJECT_ID}"

run_cmd "3. List existing Media CDN origins" \
  gcloud edge-cache origins list --project="${PROJECT_ID}"

run_cmd "4. Describe an EdgeCacheOrigin resource" \
  gcloud edge-cache origins describe "${ORIGIN_NAME}" --project="${PROJECT_ID}"

run_cmd "5. List existing Media CDN services" \
  gcloud edge-cache services list --project="${PROJECT_ID}"

run_cmd "6. Describe an EdgeCacheService (shows dedicated Anycast IPv4 and IPv6 addresses)" \
  gcloud edge-cache services describe "${SERVICE_NAME}" --project="${PROJECT_ID}"

run_cmd "7. Export service configuration to YAML for review or dynamic compression updates" \
  gcloud edge-cache services export "${SERVICE_NAME}" --destination="${SERVICE_NAME}.yaml" --project="${PROJECT_ID}"

run_cmd "8. List EdgeCacheKeyset resources used for signed requests" \
  gcloud edge-cache keysets list --project="${PROJECT_ID}"

run_cmd "9. Describe an EdgeCacheKeyset" \
  gcloud edge-cache keysets describe "${KEYSET_NAME}" --project="${PROJECT_ID}"

run_cmd "10. Invalidate cached content by path prefix" \
  gcloud edge-cache services invalidate-cache "${SERVICE_NAME}" --path="/content/demo/hls/*" --project="${PROJECT_ID}"

run_cmd "11. Invalidate cached content by built-in cache tags (boolean OR across tags)" \
  gcloud edge-cache services invalidate-cache "${SERVICE_NAME}" --tags="status=404,origin=${ORIGIN_NAME}" --project="${PROJECT_ID}"

echo ""
echo "Walkthrough complete. Set EXECUTE=1 only when you explicitly intend to run commands against a real project."
