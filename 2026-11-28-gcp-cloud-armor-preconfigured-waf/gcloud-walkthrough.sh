#!/usr/bin/env bash
# Safe-by-default gcloud walkthrough for Cloud Armor Preconfigured WAF Rules (OWASP CRS 4.22).
# By default this script only prints commands. Set RUN_LIVE=true to execute against PROJECT_ID.

set -euo pipefail

PROJECT_ID="${PROJECT_ID:-your-sandbox-project-id}"
POLICY_NAME="${POLICY_NAME:-demo-preconfigured-waf-policy}"
RUN_LIVE="${RUN_LIVE:-false}"

run_cmd() {
  echo "+ $*"
  if [[ "${RUN_LIVE}" == "true" ]]; then
    "$@"
  fi
}

echo "=== Cloud Armor Preconfigured WAF gcloud Walkthrough (RUN_LIVE=${RUN_LIVE}) ==="

# 1. Create a global backend security policy
run_cmd gcloud compute security-policies create "${POLICY_NAME}" \
  --project="${PROJECT_ID}" \
  --description="Cloud Armor preconfigured WAF policy (OWASP CRS 4.22)"

# 2. Configure verbose logging and optional request body inspection limit (8kB..64kB)
run_cmd gcloud compute security-policies update "${POLICY_NAME}" \
  --project="${PROJECT_ID}" \
  --log-level=VERBOSE \
  --request-body-inspection-size=8kB

# 3. Add CRS 4.22 SQLi canary rule in preview mode at higher priority (900)
run_cmd gcloud compute security-policies rules create 900 \
  --project="${PROJECT_ID}" \
  --security-policy="${POLICY_NAME}" \
  --expression="evaluatePreconfiguredWaf('sqli-v422-canary', {'sensitivity': 1})" \
  --action=deny-403 \
  --preview \
  --description="CRS 4.22 SQLi canary in preview mode"

# 4. Add CRS 4.22 SQLi stable rule starting at sensitivity level 1 in preview mode
run_cmd gcloud compute security-policies rules create 1000 \
  --project="${PROJECT_ID}" \
  --security-policy="${POLICY_NAME}" \
  --expression="evaluatePreconfiguredWaf('sqli-v422-stable', {'sensitivity': 1})" \
  --action=deny-403 \
  --preview \
  --description="CRS 4.22 SQLi stable (sensitivity 1, preview)"

# 5. Add CRS 4.22 XSS stable rule starting at sensitivity level 1 in preview mode
run_cmd gcloud compute security-policies rules create 1100 \
  --project="${PROJECT_ID}" \
  --security-policy="${POLICY_NAME}" \
  --expression="evaluatePreconfiguredWaf('xss-v422-stable', {'sensitivity': 1})" \
  --action=deny-403 \
  --preview \
  --description="CRS 4.22 XSS stable (sensitivity 1, preview)"

# 6. Example tuning: opt out noisy CRS 4.22 SQLi signatures while raising sensitivity
run_cmd gcloud compute security-policies rules update 1000 \
  --project="${PROJECT_ID}" \
  --security-policy="${POLICY_NAME}" \
  --expression="evaluatePreconfiguredWaf('sqli-v422-stable', {'sensitivity': 4, 'opt_out_rule_ids': ['owasp-crs-v042200-id942350-sqli', 'owasp-crs-v042200-id942360-sqli']})" \
  --action=deny-403 \
  --preview

# 7. Example opt-in pattern: sensitivity 0 + explicit opt_in_rule_ids
run_cmd gcloud compute security-policies rules create 1500 \
  --project="${PROJECT_ID}" \
  --security-policy="${POLICY_NAME}" \
  --expression="evaluatePreconfiguredWaf('cve-canary', {'sensitivity': 0, 'opt_in_rule_ids': ['owasp-crs-v042200-id044228-cve', 'owasp-crs-v042200-id144228-cve']})" \
  --action=deny-403 \
  --preview \
  --description="Explicit opt-in CVE signatures"

# 8. Verify policy and rules
run_cmd gcloud compute security-policies describe "${POLICY_NAME}" \
  --project="${PROJECT_ID}"

echo ""
echo "=== Teardown commands (run when finished to stop billing) ==="
echo "gcloud compute security-policies delete ${POLICY_NAME} --project=${PROJECT_ID} --quiet"
