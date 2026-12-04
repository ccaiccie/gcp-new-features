#!/usr/bin/env bash
set -euo pipefail

# Safe-by-default gcloud walkthrough for GCP Application Load Balancer Backend Buckets.
# By default EXECUTE=0 prints the exact official commands without making any API calls.
# To run commands against your own sandbox project, export EXECUTE=1 and PROJECT_ID=<your-project>.

EXECUTE="${EXECUTE:-0}"
PROJECT_ID="${PROJECT_ID:-your-gcp-project-id}"
BUCKET_1_NAME="${BUCKET_1_NAME:-your-unique-default-bucket}"
BUCKET_2_NAME="${BUCKET_2_NAME:-your-unique-fetch-bucket}"
LB_IP_NAME="${LB_IP_NAME:-example-ip}"
ENABLE_CDN="${ENABLE_CDN:-0}"

run_cmd() {
  if [[ "$EXECUTE" == "1" ]]; then
    echo "+ $*"
    "$@"
  else
    echo "[DRY-RUN] $*"
  fi
}

echo "=== GCP Backend Buckets CLI Walkthrough (EXECUTE=${EXECUTE}) ==="
echo "Project: ${PROJECT_ID}"
echo ""

echo "--- 1. Select project ---"
run_cmd gcloud config set project "${PROJECT_ID}"

echo ""
echo "--- 2. Create two Cloud Storage buckets (europe-north1 and us-east1) ---"
run_cmd gcloud storage buckets create "gs://${BUCKET_1_NAME}" \
  --project="${PROJECT_ID}" \
  --default-storage-class=standard \
  --location=europe-north1 \
  --uniform-bucket-level-access

run_cmd gcloud storage buckets create "gs://${BUCKET_2_NAME}" \
  --project="${PROJECT_ID}" \
  --default-storage-class=standard \
  --location=us-east1 \
  --uniform-bucket-level-access

echo ""
echo "--- 3. Create backend buckets (optionally with --enable-cdn) ---"
if [[ "${ENABLE_CDN}" == "1" ]]; then
  run_cmd gcloud compute backend-buckets create cats \
    --gcs-bucket-name="${BUCKET_1_NAME}" \
    --enable-cdn \
    --cache-mode=CACHE_ALL_STATIC

  run_cmd gcloud compute backend-buckets create dogs \
    --gcs-bucket-name="${BUCKET_2_NAME}" \
    --enable-cdn \
    --cache-mode=CACHE_ALL_STATIC
else
  run_cmd gcloud compute backend-buckets create cats \
    --gcs-bucket-name="${BUCKET_1_NAME}"

  run_cmd gcloud compute backend-buckets create dogs \
    --gcs-bucket-name="${BUCKET_2_NAME}"
fi

echo ""
echo "--- 4. Create URL map and path matcher (/love-to-fetch/* -> dogs, default -> cats) ---"
run_cmd gcloud compute url-maps create http-lb \
  --default-backend-bucket=cats

run_cmd gcloud compute url-maps add-path-matcher http-lb \
  --path-matcher-name=path-matcher-2 \
  --new-hosts="*" \
  --backend-bucket-path-rules="/love-to-fetch/*=dogs" \
  --default-backend-bucket=cats

echo ""
echo "--- 5. Reserve global static IPv4 address, target HTTP proxy, and forwarding rule ---"
run_cmd gcloud compute addresses create "${LB_IP_NAME}" \
  --network-tier=PREMIUM \
  --ip-version=IPV4 \
  --global

run_cmd gcloud compute target-http-proxies create http-lb-proxy \
  --url-map=http-lb

run_cmd gcloud compute forwarding-rules create http-lb-forwarding-rule \
  --load-balancing-scheme=EXTERNAL_MANAGED \
  --network-tier=PREMIUM \
  --address="${LB_IP_NAME}" \
  --global \
  --target-http-proxy=http-lb-proxy \
  --ports=80

echo ""
echo "--- 6. Optional: Update backend bucket to enable Cloud CDN later ---"
run_cmd gcloud compute backend-buckets update cats --enable-cdn
run_cmd gcloud compute backend-buckets update dogs --enable-cdn

echo ""
echo "--- 7. Cleanup / Destroy commands (reverse order) ---"
run_cmd gcloud compute forwarding-rules delete http-lb-forwarding-rule --global --quiet
run_cmd gcloud compute target-http-proxies delete http-lb-proxy --quiet
run_cmd gcloud compute addresses delete "${LB_IP_NAME}" --global --quiet
run_cmd gcloud compute url-maps delete http-lb --quiet
run_cmd gcloud compute backend-buckets delete dogs --quiet
run_cmd gcloud compute backend-buckets delete cats --quiet
run_cmd gcloud storage buckets delete "gs://${BUCKET_2_NAME}" --quiet
run_cmd gcloud storage buckets delete "gs://${BUCKET_1_NAME}" --quiet
