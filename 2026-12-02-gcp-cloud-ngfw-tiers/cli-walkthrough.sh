#!/usr/bin/env bash
# Print (and optionally run) gcloud verification commands for the Cloud NGFW
# tiers lab. Default is dry-run: EXECUTE=0. This script never runs terraform apply.
set -euo pipefail

EXECUTE="${EXECUTE:-0}"
PROJECT_ID="${PROJECT_ID:-your-gcp-project-id}"
REGION="${REGION:-us-central1}"
ZONE="${ZONE:-us-central1-a}"
PREFIX="${PREFIX:-ngfw-tiers-lab}"
ORG_ID="${ORG_ID:-}"

run() {
  printf '+ %s\n' "$*"
  if [[ "${EXECUTE}" == "1" ]]; then
    # shellcheck disable=SC2294
    eval "$@"
  fi
}

echo "Cloud NGFW tiers lab walkthrough (EXECUTE=${EXECUTE})"
echo "Set EXECUTE=1 to run the gcloud commands after you have applied the lab yourself."
echo

run "gcloud compute networks describe ${PREFIX}-vpc --project=${PROJECT_ID} --format='value(networkFirewallPolicyEnforcementOrder)'"
run "gcloud compute network-firewall-policies describe ${PREFIX}-global --global --project=${PROJECT_ID}"
run "gcloud compute network-firewall-policies describe ${PREFIX}-regional --region=${REGION} --project=${PROJECT_ID}"
run "gcloud compute network-firewall-policies get-effective-firewalls --network=${PREFIX}-vpc --project=${PROJECT_ID}"
run "gcloud compute instances get-effective-firewalls ${PREFIX}-vm --zone=${ZONE} --project=${PROJECT_ID}"
run "gcloud network-security address-groups describe ${PREFIX}-trusted-egress --location=global --project=${PROJECT_ID}"
run "gcloud resource-manager tags keys list --parent=projects/${PROJECT_ID}"
run "gcloud logging read 'resource.type=\"gce_subnetwork\" AND logName=\"projects/${PROJECT_ID}/logs/compute.googleapis.com%2Ffirewall\"' --project=${PROJECT_ID} --limit=20 --format='table(timestamp,jsonPayload.disposition,jsonPayload.rule_details.priority,jsonPayload.rule_details.action)'"

if [[ -n "${ORG_ID}" ]]; then
  run "gcloud network-security firewall-endpoints list --organization=${ORG_ID} --location=${ZONE}"
  run "gcloud network-security firewall-endpoint-associations list --project=${PROJECT_ID} --location=${ZONE}"
  run "gcloud network-security security-profile-groups list --location=global --organization=${ORG_ID}"
fi

echo
echo "To SSH (after apply, with IAP access):"
echo "  gcloud compute ssh ${PREFIX}-vm --zone=${ZONE} --tunnel-through-iap --project=${PROJECT_ID}"
echo "This script does not run terraform apply or terraform destroy."
