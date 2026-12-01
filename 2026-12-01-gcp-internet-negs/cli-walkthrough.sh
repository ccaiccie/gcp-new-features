#!/usr/bin/env bash
# Safe-by-default Google Cloud Internet NEG CLI walkthrough.
# Defaults to EXECUTE=0 (dry-run): prints commands without modifying anything.
# Set EXECUTE=1 only in a non-production sandbox project after reviewing each step.

set -euo pipefail

EXECUTE="${EXECUTE:-0}"
PROJECT_ID="${PROJECT_ID:-example-sandbox-project-id}"
LB_IP_ADDRESS_NAME="${LB_IP_ADDRESS_NAME:-lab-inet-neg-ip}"
INTERNET_NEG_NAME="${INTERNET_NEG_NAME:-lab-inet-neg}"
BACKEND_FQDN="${BACKEND_FQDN:-example.com}"
BACKEND_PORT="${BACKEND_PORT:-443}"
BACKEND_SERVICE="${BACKEND_SERVICE:-lab-inet-neg-backend-svc}"
URL_MAP_NAME="${URL_MAP_NAME:-lab-inet-neg-url-map}"
TARGET_HTTP_PROXY_NAME="${TARGET_HTTP_PROXY_NAME:-lab-inet-neg-http-proxy}"
HTTP_FORWARDING_RULE_NAME="${HTTP_FORWARDING_RULE_NAME:-lab-inet-neg-http-fwd}"

run_cmd() {
  if [[ "$EXECUTE" == "1" ]]; then
    echo "+ $*"
    "$@"
  else
    echo "[DRY-RUN EXECUTE=0] $*"
  fi
}

echo "=== Cost & Safety Warning ==="
echo "Do NOT point this walkthrough at a production load balancer or production backend."
echo "Mode: EXECUTE=${EXECUTE} (0 = dry-run, 1 = execute)"
echo

echo "=== Step 1: Look up Google egress IP ranges for Global Internet NEG allowlisting ==="
run_cmd nslookup -q=TXT _cloud-eoips.googleusercontent.com 8.8.8.8

echo "=== Step 2: Reserve a global static external IPv4 address (Premium tier) ==="
run_cmd gcloud compute addresses create "${LB_IP_ADDRESS_NAME}" \
  --project="${PROJECT_ID}" \
  --network-tier=PREMIUM \
  --ip-version=IPV4 \
  --global

echo "=== Step 3: Create Global Internet NEG (INTERNET_FQDN_PORT) and add endpoint ==="
run_cmd gcloud compute network-endpoint-groups create "${INTERNET_NEG_NAME}" \
  --project="${PROJECT_ID}" \
  --network-endpoint-type="internet-fqdn-port" \
  --global

run_cmd gcloud compute network-endpoint-groups update "${INTERNET_NEG_NAME}" \
  --project="${PROJECT_ID}" \
  --add-endpoint="fqdn=${BACKEND_FQDN},port=${BACKEND_PORT}" \
  --global

echo "=== Step 4: Create Backend Service (HTTPS) and attach the Global Internet NEG ==="
run_cmd gcloud compute backend-services create "${BACKEND_SERVICE}" \
  --project="${PROJECT_ID}" \
  --protocol=HTTPS \
  --global

run_cmd gcloud compute backend-services add-backend "${BACKEND_SERVICE}" \
  --project="${PROJECT_ID}" \
  --network-endpoint-group="${INTERNET_NEG_NAME}" \
  --global-network-endpoint-group \
  --global

echo "=== Step 5: Optional custom Host header and Cloud CDN examples ==="
run_cmd gcloud compute backend-services update "${BACKEND_SERVICE}" \
  --project="${PROJECT_ID}" \
  --custom-request-header="Host: ${BACKEND_FQDN}" \
  --global

run_cmd gcloud compute backend-services update "${BACKEND_SERVICE}" \
  --project="${PROJECT_ID}" \
  --enable-cdn \
  --cache-mode=USE_ORIGIN_HEADERS \
  --global

echo "=== Step 6: Create URL Map, Target HTTP Proxy, and Global Forwarding Rule ==="
run_cmd gcloud compute url-maps create "${URL_MAP_NAME}" \
  --project="${PROJECT_ID}" \
  --default-service="${BACKEND_SERVICE}" \
  --global

run_cmd gcloud compute target-http-proxies create "${TARGET_HTTP_PROXY_NAME}" \
  --project="${PROJECT_ID}" \
  --url-map="${URL_MAP_NAME}" \
  --global

run_cmd gcloud compute forwarding-rules create "${HTTP_FORWARDING_RULE_NAME}" \
  --project="${PROJECT_ID}" \
  --address="${LB_IP_ADDRESS_NAME}" \
  --target-http-proxy="${TARGET_HTTP_PROXY_NAME}" \
  --global \
  --ports=80

echo "=== Step 7: Cleanup commands (run in reverse order when done) ==="
run_cmd gcloud compute forwarding-rules delete "${HTTP_FORWARDING_RULE_NAME}" --project="${PROJECT_ID}" --global --quiet
run_cmd gcloud compute target-http-proxies delete "${TARGET_HTTP_PROXY_NAME}" --project="${PROJECT_ID}" --global --quiet
run_cmd gcloud compute url-maps delete "${URL_MAP_NAME}" --project="${PROJECT_ID}" --global --quiet
run_cmd gcloud compute backend-services delete "${BACKEND_SERVICE}" --project="${PROJECT_ID}" --global --quiet
run_cmd gcloud compute network-endpoint-groups delete "${INTERNET_NEG_NAME}" --project="${PROJECT_ID}" --global --quiet
run_cmd gcloud compute addresses delete "${LB_IP_ADDRESS_NAME}" --project="${PROJECT_ID}" --global --quiet
