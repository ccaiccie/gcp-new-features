#!/usr/bin/env bash
# Safe-by-default Google Cloud CLI walkthrough for Cloud Load Balancing SSL policies.
# Defaults to dry-run mode (EXECUTE=0) so nothing is created or modified unless you opt in.
# Does not create load balancers, target proxies, SSL certificates, or forwarding rules.

set -euo pipefail

EXECUTE="${EXECUTE:-0}"
PROJECT_ID="${PROJECT_ID:-example-gcp-project-id}"
REGION="${REGION:-us-central1}"
PREFIX="${PREFIX:-ssl-policy-lab}"

run_cmd() {
  echo "+ $*"
  if [[ "$EXECUTE" == "1" ]]; then
    "$@"
  fi
}

echo "=================================================================="
echo "Google Cloud SSL Policies CLI Walkthrough"
echo "Mode: $( [[ "$EXECUTE" == "1" ]] && echo "LIVE EXECUTION (EXECUTE=1)" || echo "DRY RUN (EXECUTE=0, no changes made)" )"
echo "Project: ${PROJECT_ID} | Region: ${REGION} | Prefix: ${PREFIX}"
echo "=================================================================="

if [[ "$EXECUTE" == "1" && "$PROJECT_ID" == "example-gcp-project-id" ]]; then
  echo "ERROR: Set PROJECT_ID to your real Google Cloud project before running with EXECUTE=1." >&2
  exit 1
fi

echo ""
echo "1) Inspect available cipher suites for CUSTOM profiles:"
run_cmd gcloud compute ssl-policies list-available-features \
  --project="${PROJECT_ID}"

echo ""
echo "2) Create a global SSL policy (RESTRICTED profile, minimum TLS 1.2, default post-quantum key exchange):"
run_cmd gcloud compute ssl-policies create "${PREFIX}-global-restricted-tls12" \
  --profile=RESTRICTED \
  --min-tls-version=1.2 \
  --post-quantum-key-exchange=DEFAULT \
  --global \
  --project="${PROJECT_ID}"

echo ""
echo "3) Create a global SSL policy (FIPS_202205 profile, minimum TLS 1.2 required):"
run_cmd gcloud compute ssl-policies create "${PREFIX}-global-fips-202205" \
  --profile=FIPS_202205 \
  --min-tls-version=1.2 \
  --global \
  --project="${PROJECT_ID}"

echo ""
echo "4) Create a regional SSL policy (MODERN profile, minimum TLS 1.2):"
run_cmd gcloud compute ssl-policies create "${PREFIX}-regional-modern-tls12" \
  --profile=MODERN \
  --min-tls-version=1.2 \
  --region="${REGION}" \
  --project="${PROJECT_ID}"

echo ""
echo "5) Create a global CUSTOM SSL policy with selected ECDHE AES-GCM cipher suites:"
run_cmd gcloud compute ssl-policies create "${PREFIX}-global-custom-tls12" \
  --profile=CUSTOM \
  --min-tls-version=1.2 \
  --custom-features=TLS_ECDHE_ECDSA_WITH_AES_128_GCM_SHA256,TLS_ECDHE_RSA_WITH_AES_128_GCM_SHA256,TLS_ECDHE_ECDSA_WITH_AES_256_GCM_SHA384,TLS_ECDHE_RSA_WITH_AES_256_GCM_SHA384 \
  --global \
  --project="${PROJECT_ID}"

echo ""
echo "6) List all global and regional SSL policies in the project:"
run_cmd gcloud compute ssl-policies list \
  --project="${PROJECT_ID}"

echo ""
echo "7) Describe the global RESTRICTED policy to inspect enabled features:"
run_cmd gcloud compute ssl-policies describe "${PREFIX}-global-restricted-tls12" \
  --global \
  --project="${PROJECT_ID}"

echo ""
echo "8) Cleanup: delete the lab SSL policies (only possible when not attached to any target proxy):"
run_cmd gcloud compute ssl-policies delete "${PREFIX}-global-restricted-tls12" \
  --global \
  --project="${PROJECT_ID}" \
  --quiet
run_cmd gcloud compute ssl-policies delete "${PREFIX}-global-fips-202205" \
  --global \
  --project="${PROJECT_ID}" \
  --quiet
run_cmd gcloud compute ssl-policies delete "${PREFIX}-global-custom-tls12" \
  --global \
  --project="${PROJECT_ID}" \
  --quiet
run_cmd gcloud compute ssl-policies delete "${PREFIX}-regional-modern-tls12" \
  --region="${REGION}" \
  --project="${PROJECT_ID}" \
  --quiet

echo ""
echo "Done. No load balancers, target proxies, certificates, or forwarding rules were created."
