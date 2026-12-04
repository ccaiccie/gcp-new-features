#!/usr/bin/env bash
# Cloud Armor Bot Management CLI Walkthrough (DRY-RUN BY DEFAULT)
#
# By default EXECUTE=0, so this script only prints the official gcloud commands
# without contacting Google Cloud or creating any billable resource.
# To execute against your own test project, review every command and run:
#   EXECUTE=1 PROJECT_ID=your-test-project bash cli-walkthrough.sh

set -euo pipefail

EXECUTE="${EXECUTE:-0}"
PROJECT_ID="${PROJECT_ID:-example-bot-lab-project}"
POLICY_NAME="${POLICY_NAME:-bot-mgmt-demo-policy}"
DOMAIN_NAME="${DOMAIN_NAME:-app.example.com}"
CHALLENGE_KEY="${CHALLENGE_KEY:-EXAMPLE_CHALLENGE_SITE_KEY}"
ACTION_KEY="${ACTION_KEY:-EXAMPLE_ACTION_SITE_KEY}"
SESSION_KEY="${SESSION_KEY:-EXAMPLE_SESSION_SITE_KEY}"
BACKEND_SERVICE="${BACKEND_SERVICE:-example-existing-backend-service}"

run_cmd() {
  echo ""
  echo "+ $*"
  if [[ "$EXECUTE" == "1" ]]; then
    "$@"
  else
    echo "  [DRY-RUN] EXECUTE=0; command not executed."
  fi
}

echo "=== Cloud Armor Bot Management Walkthrough (EXECUTE=${EXECUTE}) ==="

# Step 1: Create reCAPTCHA WAF site keys for Cloud Armor (CA)
run_cmd gcloud recaptcha keys create \
  --project="${PROJECT_ID}" \
  --display-name="${POLICY_NAME}-challenge-key" \
  --web \
  --domains="${DOMAIN_NAME}" \
  --integration-type=invisible \
  --waf-service=ca \
  --waf-feature=challenge-page

run_cmd gcloud recaptcha keys create \
  --project="${PROJECT_ID}" \
  --display-name="${POLICY_NAME}-action-key" \
  --web \
  --domains="${DOMAIN_NAME}" \
  --integration-type=score \
  --waf-service=ca \
  --waf-feature=action-token

run_cmd gcloud recaptcha keys create \
  --project="${PROJECT_ID}" \
  --display-name="${POLICY_NAME}-session-key" \
  --web \
  --domains="${DOMAIN_NAME}" \
  --integration-type=score \
  --waf-service=ca \
  --waf-feature=session-token

# Step 2: Create the Cloud Armor security policy and associate the challenge site key
run_cmd gcloud compute security-policies create "${POLICY_NAME}" \
  --project="${PROJECT_ID}" \
  --description="Cloud Armor bot management lab policy"

run_cmd gcloud compute security-policies update "${POLICY_NAME}" \
  --project="${PROJECT_ID}" \
  --recaptcha-redirect-site-key="${CHALLENGE_KEY}"

# Step 3: High-score action-token rule with rate limiting on X-Recaptcha-Token
run_cmd gcloud compute security-policies rules create 1000 \
  --project="${PROJECT_ID}" \
  --security-policy="${POLICY_NAME}" \
  --expression='request.path.matches("/login.html") && token.recaptcha_action.valid && token.recaptcha_action.score >= 0.8' \
  --recaptcha-action-site-keys="${ACTION_KEY}" \
  --action=throttle \
  --rate-limit-threshold-count=1 \
  --rate-limit-threshold-interval-sec=1800 \
  --conform-action=allow \
  --exceed-action=deny-429 \
  --enforce-on-key=http-header \
  --enforce-on-key-name=X-Recaptcha-Token

# Step 4: Exemption cookie rate limit rule on recaptcha-ca-e
run_cmd gcloud compute security-policies rules create 1100 \
  --project="${PROJECT_ID}" \
  --security-policy="${POLICY_NAME}" \
  --expression='request.path.matches("/login.html") && token.recaptcha_exemption.valid' \
  --action=throttle \
  --rate-limit-threshold-count=10 \
  --rate-limit-threshold-interval-sec=60 \
  --conform-action=allow \
  --exceed-action=deny-429 \
  --enforce-on-key=http-cookie \
  --enforce-on-key-name=recaptcha-ca-e

# Step 5: Manual challenge redirect (GOOGLE_RECAPTCHA)
run_cmd gcloud compute security-policies rules create 1200 \
  --project="${PROJECT_ID}" \
  --security-policy="${POLICY_NAME}" \
  --expression='request.path.matches("/login.html") && !token.recaptcha_exemption.valid' \
  --action=redirect \
  --redirect-type=google-recaptcha

# Step 6: Decorate request (static header on an allow rule)
run_cmd gcloud compute security-policies rules create 1300 \
  --project="${PROJECT_ID}" \
  --security-policy="${POLICY_NAME}" \
  --expression='request.path.matches("/preview") && token.recaptcha_session.valid && token.recaptcha_session.score < 0.3' \
  --recaptcha-session-site-keys="${SESSION_KEY}" \
  --action=allow \
  --request-headers-to-add=X-Bot-Risk-Tag=low-score-review

# Step 7: External 302 redirect example
run_cmd gcloud compute security-policies rules create 1400 \
  --project="${PROJECT_ID}" \
  --security-policy="${POLICY_NAME}" \
  --expression='request.path.matches("/legacy-login")' \
  --action=redirect \
  --redirect-type=external-302 \
  --redirect-target="https://www.example.com/maintenance"

# Step 8: Attach to an EXISTING backend service (placeholder; does not create an LB)
run_cmd gcloud compute backend-services update "${BACKEND_SERVICE}" \
  --project="${PROJECT_ID}" \
  --global \
  --security-policy="${POLICY_NAME}"

echo ""
echo "Done. Set EXECUTE=0 to keep this script in safe dry-run mode."
