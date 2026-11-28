#!/usr/bin/env bash
set -euo pipefail

# Configure ambient networking (global scope) and create an express link (Preview).
# Usage:
#   PROJECT_ID=my-project REGION=us-central1 ./scripts/01-configure-ambient-and-link.sh

PROJECT_ID="${PROJECT_ID:?Set PROJECT_ID}"
REGION="${REGION:-us-central1}"
SOURCE_SERVICE="${SOURCE_SERVICE:-ambient-caller}"
DEST_SERVICE="${DEST_SERVICE:-ambient-backend}"
LINK_NAME="${LINK_NAME:-caller-to-backend-link}"
CUSTOM_HOST="${CUSTOM_HOST:-my-backend}"

echo "[1/3] Enabling ambient networking (global scope) on ${SOURCE_SERVICE}..."
gcloud beta run services update "${SOURCE_SERVICE}" \
  --ambient-networking \
  --ambient-scope=global \
  --region="${REGION}" \
  --project="${PROJECT_ID}"

echo "[2/3] Creating express link ${LINK_NAME} (custom hostname: ${CUSTOM_HOST})..."
gcloud beta network-services express-links create "${LINK_NAME}" \
  --location=global \
  --project="${PROJECT_ID}" \
  --source-services="//run.googleapis.com/projects/${PROJECT_ID}/locations/${REGION}/services/${SOURCE_SERVICE}" \
  --destination-services="//run.googleapis.com/projects/${PROJECT_ID}/locations/${REGION}/services/${DEST_SERVICE}" \
  --matches-hostname="${CUSTOM_HOST}"

echo "[3/3] Describing express link (basic view and full view)..."
gcloud beta network-services express-links describe "${LINK_NAME}" \
  --location=global \
  --project="${PROJECT_ID}"

gcloud beta network-services express-links describe "${LINK_NAME}?view=EXPRESS_LINK_VIEW_FULL#" \
  --location=global \
  --project="${PROJECT_ID}"

echo "Note: Routing propagation to running instances can take up to 2 minutes."
