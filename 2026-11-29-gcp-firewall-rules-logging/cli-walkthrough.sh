#!/usr/bin/env bash
# Official gcloud CLI walkthrough for Google Cloud Firewall Rules Logging
# and Firewall Policy Rules Logging.
#
# SAFE BY DEFAULT: This script only prints commands unless you explicitly
# pass --execute and set PROJECT_ID.

set -euo pipefail

PROJECT_ID="${PROJECT_ID:-YOUR_PROJECT_ID}"
NETWORK_NAME="${NETWORK_NAME:-fw-log-lab-vpc}"
ALLOW_RULE="${ALLOW_RULE:-fw-log-lab-allow-https-ingress}"
DENY_RULE="${DENY_RULE:-fw-log-lab-deny-telnet-ingress}"
POLICY_NAME="${POLICY_NAME:-fw-log-lab-global-policy}"
EXECUTE="${1:-}"

run_or_echo() {
  if [[ "$EXECUTE" == "--execute" ]]; then
    echo "+ $*"
    "$@"
  else
    echo "[DRY-RUN] $*"
  fi
}

echo "=== Google Cloud Firewall Rules Logging CLI Walkthrough ==="
echo "Cost notice: Cloud Logging ingestion and storage can incur charges."
echo "Using --logging-metadata=exclude-all omits optional metadata to reduce storage."
echo "Pricing docs: https://cloud.google.com/stackdriver/pricing"
echo ""

# 1. Create a VPC allow rule with logging enabled and all metadata included (default)
run_or_echo gcloud compute firewall-rules create "$ALLOW_RULE" \
  --project="$PROJECT_ID" \
  --network="$NETWORK_NAME" \
  --direction=INGRESS \
  --priority=1000 \
  --action=ALLOW \
  --rules=tcp:443 \
  --source-ranges=35.235.240.0/20 \
  --target-tags=fw-log-demo \
  --enable-logging \
  --logging-metadata=include-all

# 2. Create a VPC deny rule with logging enabled and optional metadata excluded
run_or_echo gcloud compute firewall-rules create "$DENY_RULE" \
  --project="$PROJECT_ID" \
  --network="$NETWORK_NAME" \
  --direction=INGRESS \
  --priority=900 \
  --action=DENY \
  --rules=tcp:23 \
  --source-ranges=0.0.0.0/0 \
  --target-tags=fw-log-demo \
  --enable-logging \
  --logging-metadata=exclude-all

# 3. Update an existing VPC rule to switch metadata from include-all to exclude-all
run_or_echo gcloud compute firewall-rules update "$ALLOW_RULE" \
  --project="$PROJECT_ID" \
  --enable-logging \
  --logging-metadata=exclude-all

# 4. Disable logging on a VPC firewall rule
run_or_echo gcloud compute firewall-rules update "$ALLOW_RULE" \
  --project="$PROJECT_ID" \
  --no-enable-logging

# 5. Create a global network firewall policy and rule with logging enabled
run_or_echo gcloud compute network-firewall-policies create "$POLICY_NAME" \
  --project="$PROJECT_ID" \
  --global

run_or_echo gcloud compute network-firewall-policies rules create 1000 \
  --project="$PROJECT_ID" \
  --firewall-policy="$POLICY_NAME" \
  --global-firewall-policy \
  --action=allow \
  --direction=INGRESS \
  --src-ip-ranges=35.235.240.0/20 \
  --layer4-configs=tcp:443 \
  --enable-logging

# 6. Query Firewall Rules Logging entries in Cloud Logging
run_or_echo gcloud logging read \
  'logName="projects/'"$PROJECT_ID"'/logs/compute.googleapis.com%2Ffirewall"' \
  --project="$PROJECT_ID" \
  --limit=10 \
  --format=json

echo ""
echo "=== Cleanup Commands (run when finished) ==="
echo "gcloud compute network-firewall-policies rules delete 1000 --project=$PROJECT_ID --firewall-policy=$POLICY_NAME --global-firewall-policy"
echo "gcloud compute network-firewall-policies delete $POLICY_NAME --project=$PROJECT_ID --global"
echo "gcloud compute firewall-rules delete $ALLOW_RULE $DENY_RULE --project=$PROJECT_ID"
