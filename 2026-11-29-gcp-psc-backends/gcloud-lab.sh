#!/usr/bin/env bash
# Safe-by-default gcloud walkthrough for a Global External Application Load Balancer
# with a Private Service Connect NEG backend.
#
# By default DRY_RUN=true prints every command without creating billable resources.
# Set DRY_RUN=false only when you are ready to deploy in a test project.

set -euo pipefail

DRY_RUN="${DRY_RUN:-true}"
REGION="${REGION:-us-central1}"
NETWORK="${NETWORK:-default}"
SUBNET="${SUBNET:-default}"
NEG_NAME="${NEG_NAME:-psc-backend-lab-neg}"
TARGET_SERVICE="${TARGET_SERVICE:-projects/PRODUCER_PROJECT/regions/us-central1/serviceAttachments/SERVICE_NAME}"
ADDRESS_NAME="${ADDRESS_NAME:-psc-backend-lab-ip}"
BACKEND_SERVICE_NAME="${BACKEND_SERVICE_NAME:-psc-backend-lab-bs}"
URL_MAP_NAME="${URL_MAP_NAME:-psc-backend-lab-url-map}"
PROXY_NAME="${PROXY_NAME:-psc-backend-lab-https-proxy}"
CERTIFICATE="${CERTIFICATE:-example-ssl-cert}"
FWD_RULE="${FWD_RULE:-psc-backend-lab-fr}"

run() {
  if [[ "$DRY_RUN" == "true" ]]; then
    echo "[DRY_RUN] $*"
  else
    "$@"
  fi
}

deploy() {
  echo "=== 1. Create Private Service Connect NEG ==="
  run gcloud compute network-endpoint-groups create "$NEG_NAME" \
    --network-endpoint-type=private-service-connect \
    --psc-target-service="$TARGET_SERVICE" \
    --region="$REGION" \
    --network="$NETWORK" \
    --subnet="$SUBNET"

  echo "=== 2. Reserve global external IPv4 address ==="
  run gcloud compute addresses create "$ADDRESS_NAME" \
    --ip-version=IPV4 \
    --global

  echo "=== 3. Create global backend service (EXTERNAL_MANAGED) ==="
  run gcloud compute backend-services create "$BACKEND_SERVICE_NAME" \
    --load-balancing-scheme=EXTERNAL_MANAGED \
    --protocol=HTTPS \
    --global

  echo "=== 4. Attach PSC NEG to backend service ==="
  run gcloud compute backend-services add-backend "$BACKEND_SERVICE_NAME" \
    --network-endpoint-group="$NEG_NAME" \
    --network-endpoint-group-region="$REGION" \
    --global

  echo "=== 5. Create URL map ==="
  run gcloud compute url-maps create "$URL_MAP_NAME" \
    --default-service="$BACKEND_SERVICE_NAME" \
    --global

  echo "=== 6. Create target HTTPS proxy ==="
  run gcloud compute target-https-proxies create "$PROXY_NAME" \
    --url-map="$URL_MAP_NAME" \
    --ssl-certificates="$CERTIFICATE"

  echo "=== 7. Create global forwarding rule ==="
  run gcloud compute forwarding-rules create "$FWD_RULE" \
    --load-balancing-scheme=EXTERNAL_MANAGED \
    --network-tier=PREMIUM \
    --address="$ADDRESS_NAME" \
    --target-https-proxy="$PROXY_NAME" \
    --ports=443 \
    --global
}

verify() {
  echo "=== Check PSC NEG details and connection status ==="
  run gcloud compute network-endpoint-groups describe "$NEG_NAME" --region="$REGION"

  echo "=== Check reserved global IP ==="
  run gcloud compute addresses describe "$ADDRESS_NAME" --format="get(address)" --global

  echo "=== Example curl verification (replace HOST and FWD_RULE_IP_ADDRESS) ==="
  echo "curl -s 'https://HOST:443/RESOURCE_URI' -H 'Host: HOST' --connect-to HOST:443:FWD_RULE_IP_ADDRESS:443"
}

cleanup() {
  echo "=== Tear down in reverse dependency order ==="
  run gcloud compute forwarding-rules delete "$FWD_RULE" --global --quiet
  run gcloud compute target-https-proxies delete "$PROXY_NAME" --quiet
  run gcloud compute url-maps delete "$URL_MAP_NAME" --global --quiet
  run gcloud compute backend-services delete "$BACKEND_SERVICE_NAME" --global --quiet
  run gcloud compute addresses delete "$ADDRESS_NAME" --global --quiet
  run gcloud compute network-endpoint-groups delete "$NEG_NAME" --region="$REGION" --quiet
}

case "${1:-deploy}" in
  deploy)  deploy ;;
  verify)  verify ;;
  cleanup) cleanup ;;
  *)
    echo "Usage: DRY_RUN=true|false $0 [deploy|verify|cleanup]"
    exit 1
    ;;
esac
