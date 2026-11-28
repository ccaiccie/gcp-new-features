#!/usr/bin/env bash
set -euo pipefail

# Verify plain HTTP call with the express link, then delete the link and verify it fails.
# Usage:
#   PROJECT_ID=my-project REGION=us-central1 ./scripts/02-verify-and-cleanup.sh

PROJECT_ID="${PROJECT_ID:?Set PROJECT_ID}"
REGION="${REGION:-us-central1}"
SOURCE_SERVICE="${SOURCE_SERVICE:-ambient-caller}"
LINK_NAME="${LINK_NAME:-caller-to-backend-link}"

SOURCE_URL="$(gcloud run services describe "${SOURCE_SERVICE}" \
  --region="${REGION}" \
  --project="${PROJECT_ID}" \
  --format='value(status.url)')"

echo "[1/3] Calling source service (${SOURCE_URL}) WITH express link active..."
curl -i -H "Authorization: Bearer $(gcloud auth print-identity-token)" "${SOURCE_URL}"

echo ""
echo "[2/3] Deleting express link ${LINK_NAME}..."
gcloud beta network-services express-links delete "${LINK_NAME}" \
  --location=global \
  --project="${PROJECT_ID}" \
  --quiet

echo "Waiting 120s for routing removal to propagate..."
sleep 120

echo "[3/3] Calling source service (${SOURCE_URL}) WITHOUT express link (expected failure)..."
curl -i -H "Authorization: Bearer $(gcloud auth print-identity-token)" "${SOURCE_URL}" || true

echo ""
echo "Next step: run 'terraform destroy' from the lab/ directory to remove all Cloud Run services and IAM bindings."
