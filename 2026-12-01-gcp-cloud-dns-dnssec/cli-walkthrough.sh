#!/usr/bin/env bash
set -euo pipefail

# Safe-by-default Google Cloud DNS DNSSEC CLI walkthrough.
# Defaults to EXECUTE=0 (dry-run only): prints every gcloud command without modifying GCP.
# Never run against a production Cloud DNS zone or change production registrar DS records.

EXECUTE="${EXECUTE:-0}"
PROJECT_ID="${PROJECT_ID:-your-gcp-sandbox-project-id}"
ZONE_NAME="${ZONE_NAME:-dnssec-lab-zone}"
DNS_NAME="${DNS_NAME:-dnssec-lab.example.com.}"
SUBDOMAIN_ZONE="${SUBDOMAIN_ZONE:-dnssec-lab-sub-zone}"
SUBDOMAIN_DNS="${SUBDOMAIN_DNS:-sub.dnssec-lab.example.com.}"
TTL="${TTL:-3600}"

run_cmd() {
  echo "+ $*"
  if [[ "$EXECUTE" == "1" ]]; then
    "$@"
  fi
}

echo "=== Cloud DNS DNSSEC CLI Walkthrough (EXECUTE=${EXECUTE}) ==="
if [[ "$EXECUTE" != "1" ]]; then
  echo "DRY-RUN MODE: No commands will be executed. Set EXECUTE=1 only in a non-production sandbox."
fi

echo ""
echo "1. Create a managed public zone with DNSSEC enabled (default RSASHA256 2048/1024 + NSEC3):"
run_cmd gcloud dns managed-zones create "$ZONE_NAME" \
  --project="$PROJECT_ID" \
  --description="Safe Cloud DNS DNSSEC Lab Zone" \
  --dns-name="$DNS_NAME" \
  --dnssec-state=on

echo ""
echo "2. Inspect DNSSEC state on the zone:"
run_cmd gcloud dns managed-zones describe "$ZONE_NAME" \
  --project="$PROJECT_ID" \
  --format="yaml(name,dnsName,dnssecConfig,nameServers)"

echo ""
echo "3. List DNSSEC keys (KSK and ZSK) created automatically by Cloud DNS:"
run_cmd gcloud dns dns-keys list \
  --project="$PROJECT_ID" \
  --zone="$ZONE_NAME"

echo ""
echo "4. Extract the DS record for the KSK (usually ID 0) to verify before registrar setup:"
run_cmd gcloud dns dns-keys describe 0 \
  --project="$PROJECT_ID" \
  --zone="$ZONE_NAME" \
  --format="value(ds_record())"

echo ""
echo "5. Optional advanced signing example (ECDSAP256SHA256 + NSEC)."
echo "   Official rule: if DNSSEC is already on, deactivate at registrar first, disable DNSSEC, then re-enable with all four key flags:"
run_cmd gcloud dns managed-zones update "$ZONE_NAME" \
  --project="$PROJECT_ID" \
  --dnssec-state=off

run_cmd gcloud dns managed-zones update "$ZONE_NAME" \
  --project="$PROJECT_ID" \
  --dnssec-state=on \
  --ksk-algorithm=ECDSAP256SHA256 --ksk-key-length=256 \
  --zsk-algorithm=ECDSAP256SHA256 --zsk-key-length=256 \
  --denial-of-existence=NSEC

echo ""
echo "6. Safe teardown order (deactivate DS at registrar first and wait for cache expiry, then disable DNSSEC and delete lab zone):"
run_cmd gcloud dns managed-zones update "$ZONE_NAME" \
  --project="$PROJECT_ID" \
  --dnssec-state=off

run_cmd gcloud dns managed-zones delete "$ZONE_NAME" \
  --project="$PROJECT_ID" \
  --quiet

echo ""
echo "=== Done (EXECUTE=${EXECUTE}) ==="
