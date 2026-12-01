#!/usr/bin/env bash
# Google Cloud Service Directory safe-by-default CLI walkthrough.
# Defaults to EXECUTE=0 (dry-run): prints exact official gcloud commands without running them.
# WARNING: Never run with EXECUTE=1 against a production project or production namespace.

set -euo pipefail

EXECUTE="${EXECUTE:-0}"
PROJECT_ID="${PROJECT_ID:-sandbox-sd-lab-project}"
REGION="${REGION:-us-east1}"
NAMESPACE="${NAMESPACE:-lab-backend-ns}"
SERVICE="${SERVICE:-payments}"
ENDPOINT_1="${ENDPOINT_1:-payments-ep-1}"
ENDPOINT_2="${ENDPOINT_2:-payments-ep-2}"
DNS_ZONE="${DNS_ZONE:-sd-lab-zone}"
DNS_DOMAIN="${DNS_DOMAIN:-sd.lab.internal.}"
VPC_NETWORK="${VPC_NETWORK:-lab-vpc}"

run_cmd() {
  echo "+ $*"
  if [[ "$EXECUTE" == "1" ]]; then
    "$@"
  fi
}

echo "=== Google Cloud Service Directory CLI Walkthrough ==="
echo "Mode: EXECUTE=${EXECUTE} (0 = dry-run, 1 = execute against sandbox project)"
echo "Project: ${PROJECT_ID} | Region: ${REGION} | Namespace: ${NAMESPACE}"
echo ""

echo "# 1. Enable required APIs"
run_cmd gcloud services enable servicedirectory.googleapis.com dns.googleapis.com \
  --project="${PROJECT_ID}"

echo ""
echo "# 2. Create a regional Service Directory namespace"
run_cmd gcloud service-directory namespaces create "${NAMESPACE}" \
  --location="${REGION}" \
  --project="${PROJECT_ID}"

echo ""
echo "# 3. Create a service with annotations inside the namespace"
run_cmd gcloud service-directory services create "${SERVICE}" \
  --annotations="env=lab,use_https=true" \
  --namespace="${NAMESPACE}" \
  --location="${REGION}" \
  --project="${PROJECT_ID}"

echo ""
echo "# 4. Register two endpoints (valid IPv4 address + port)"
run_cmd gcloud service-directory endpoints create "${ENDPOINT_1}" \
  --address="10.10.20.11" \
  --port="8443" \
  --annotations="role=primary" \
  --service="${SERVICE}" \
  --namespace="${NAMESPACE}" \
  --location="${REGION}" \
  --project="${PROJECT_ID}"

run_cmd gcloud service-directory endpoints create "${ENDPOINT_2}" \
  --address="10.10.20.12" \
  --port="8443" \
  --annotations="role=secondary" \
  --service="${SERVICE}" \
  --namespace="${NAMESPACE}" \
  --location="${REGION}" \
  --project="${PROJECT_ID}"

echo ""
echo "# 5. Resolve the service over the Lookup API (returns service + endpoints + annotations)"
run_cmd gcloud service-directory services resolve "${SERVICE}" \
  --namespace="${NAMESPACE}" \
  --location="${REGION}" \
  --project="${PROJECT_ID}"

echo ""
echo "# 6. Link a Cloud DNS private Service Directory zone (same project; must be linked at zone creation)"
run_cmd gcloud dns managed-zones create "${DNS_ZONE}" \
  --dns-name="${DNS_DOMAIN}" \
  --description="Private zone backed by Service Directory lab namespace" \
  --visibility="private" \
  --networks="https://www.googleapis.com/compute/v1/projects/${PROJECT_ID}/global/networks/${VPC_NETWORK}" \
  --service-directory-namespace="https://servicedirectory.googleapis.com/v1/projects/${PROJECT_ID}/locations/${REGION}/namespaces/${NAMESPACE}" \
  --project="${PROJECT_ID}"

echo ""
echo "# 7. Example DNS lookups from a VM inside ${VPC_NETWORK}"
echo "  A record:   dig +short A ${SERVICE}.${DNS_DOMAIN}"
echo "  SRV record: dig +short SRV _${SERVICE}._tcp.${SERVICE}.${DNS_DOMAIN}"

echo ""
echo "# 8. Cleanup commands (tear down in reverse order)"
echo "  gcloud dns managed-zones delete ${DNS_ZONE} --project=${PROJECT_ID}"
echo "  gcloud service-directory endpoints delete ${ENDPOINT_1} --service=${SERVICE} --namespace=${NAMESPACE} --location=${REGION} --project=${PROJECT_ID}"
echo "  gcloud service-directory endpoints delete ${ENDPOINT_2} --service=${SERVICE} --namespace=${NAMESPACE} --location=${REGION} --project=${PROJECT_ID}"
echo "  gcloud service-directory services delete ${SERVICE} --namespace=${NAMESPACE} --location=${REGION} --project=${PROJECT_ID}"
echo "  gcloud service-directory namespaces delete ${NAMESPACE} --location=${REGION} --project=${PROJECT_ID}"
