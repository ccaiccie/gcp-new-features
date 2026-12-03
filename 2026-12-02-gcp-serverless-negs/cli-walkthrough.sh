#!/usr/bin/env bash
# Safe-by-default gcloud CLI walkthrough for Google Cloud Serverless NEGs.
# DRY-RUN BY DEFAULT: EXECUTE=0 prints every command without creating billable resources.
# To actually execute against your own sandbox project, run:
#   EXECUTE=1 PROJECT_ID="your-project-id" DOMAIN="app.example.com" ./cli-walkthrough.sh

set -euo pipefail

EXECUTE="${EXECUTE:-0}"
PROJECT_ID="${PROJECT_ID:-example-gcp-project-id}"
PRIMARY_REGION="${PRIMARY_REGION:-us-central1}"
SECONDARY_REGION="${SECONDARY_REGION:-europe-west1}"
PREFIX="${PREFIX:-sneg-lab}"
CLOUD_RUN_SERVICE="${CLOUD_RUN_SERVICE:-demo-web-service}"
DOMAIN="${DOMAIN:-app.example.com}"

IP_NAME="${PREFIX}-ip"
NEG_PRIMARY="${PREFIX}-neg-${PRIMARY_REGION}"
NEG_SECONDARY="${PREFIX}-neg-${SECONDARY_REGION}"
BACKEND_NAME="${PREFIX}-backend"
URL_MAP_NAME="${PREFIX}-url-map"
CERT_NAME="${PREFIX}-cert"
PROXY_NAME="${PREFIX}-https-proxy"
FWD_RULE_NAME="${PREFIX}-https-rule"

run_cmd() {
  echo ""
  echo "+ $*"
  if [[ "${EXECUTE}" == "1" ]]; then
    "$@"
  else
    echo "  [DRY-RUN EXECUTE=0] Command not executed."
  fi
}

echo "=================================================================="
echo "Google Cloud Serverless NEG CLI Walkthrough (EXECUTE=${EXECUTE})"
echo "Project: ${PROJECT_ID} | Primary: ${PRIMARY_REGION} | Secondary: ${SECONDARY_REGION}"
echo "=================================================================="

if [[ "${EXECUTE}" != "1" ]]; then
  echo "SAFE MODE: No billable Google Cloud resources will be created."
  echo "Set EXECUTE=1 only after reviewing costs in your sandbox project."
fi

echo ""
echo "--- Step 1: Reserve a global static external IPv4 address (Premium tier) ---"
run_cmd gcloud compute addresses create "${IP_NAME}" \
  --project="${PROJECT_ID}" \
  --network-tier=PREMIUM \
  --ip-version=IPV4 \
  --global

run_cmd gcloud compute addresses describe "${IP_NAME}" \
  --project="${PROJECT_ID}" \
  --format="get(address)" \
  --global

echo ""
echo "--- Step 2: Create a regional Serverless NEG for an existing Cloud Run service ---"
run_cmd gcloud compute network-endpoint-groups create "${NEG_PRIMARY}" \
  --project="${PROJECT_ID}" \
  --region="${PRIMARY_REGION}" \
  --network-endpoint-type=serverless \
  --cloud-run-service="${CLOUD_RUN_SERVICE}"

echo ""
echo "--- Step 2b (Optional multi-region): Create a second Serverless NEG in ${SECONDARY_REGION} ---"
run_cmd gcloud compute network-endpoint-groups create "${NEG_SECONDARY}" \
  --project="${PROJECT_ID}" \
  --region="${SECONDARY_REGION}" \
  --network-endpoint-type=serverless \
  --cloud-run-service="${CLOUD_RUN_SERVICE}"

echo ""
echo "--- Step 3: Create a global backend service and attach the Serverless NEG ---"
echo "Note: Do NOT attach health checks, balancing modes, or timeoutSec to a serverless NEG backend."
run_cmd gcloud compute backend-services create "${BACKEND_NAME}" \
  --project="${PROJECT_ID}" \
  --load-balancing-scheme=EXTERNAL_MANAGED \
  --global

run_cmd gcloud compute backend-services add-backend "${BACKEND_NAME}" \
  --project="${PROJECT_ID}" \
  --global \
  --network-endpoint-group="${NEG_PRIMARY}" \
  --network-endpoint-group-region="${PRIMARY_REGION}"

echo ""
echo "--- Step 4: Create a URL map routing requests to the backend service ---"
run_cmd gcloud compute url-maps create "${URL_MAP_NAME}" \
  --project="${PROJECT_ID}" \
  --default-service="${BACKEND_NAME}"

echo ""
echo "--- Step 5: Create a Google-managed SSL certificate resource ---"
run_cmd gcloud compute ssl-certificates create "${CERT_NAME}" \
  --project="${PROJECT_ID}" \
  --domains="${DOMAIN}"

echo ""
echo "--- Step 6: Create a target HTTPS proxy holding the SSL certificate ---"
run_cmd gcloud compute target-https-proxies create "${PROXY_NAME}" \
  --project="${PROJECT_ID}" \
  --ssl-certificates="${CERT_NAME}" \
  --url-map="${URL_MAP_NAME}"

echo ""
echo "--- Step 7: Create a global forwarding rule on port 443 ---"
run_cmd gcloud compute forwarding-rules create "${FWD_RULE_NAME}" \
  --project="${PROJECT_ID}" \
  --load-balancing-scheme=EXTERNAL_MANAGED \
  --network-tier=PREMIUM \
  --address="${IP_NAME}" \
  --target-https-proxy="${PROXY_NAME}" \
  --global \
  --ports=443

echo ""
echo "--- Step 8: Read-only verification commands ---"
run_cmd gcloud compute network-endpoint-groups list \
  --project="${PROJECT_ID}" \
  --filter="networkEndpointType=SERVERLESS"

run_cmd gcloud compute backend-services describe "${BACKEND_NAME}" \
  --project="${PROJECT_ID}" \
  --global

run_cmd gcloud compute ssl-certificates describe "${CERT_NAME}" \
  --project="${PROJECT_ID}" \
  --global

echo ""
echo "--- Cleanup reminder (reverse order) ---"
echo "Delete forwarding-rule -> target-https-proxy -> ssl-certificate -> url-map -> backend-service -> serverless NEGs -> static IP."
