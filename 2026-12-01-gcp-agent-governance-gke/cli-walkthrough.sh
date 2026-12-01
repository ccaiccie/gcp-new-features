#!/usr/bin/env bash
# Safe-by-default CLI walkthrough for GKE Agent Governance.
# Defaults to EXECUTE=0 (dry-run): prints commands without executing them.
# Do NOT run against a production GKE cluster or live agent traffic.
#
# Usage:
#   bash ./cli-walkthrough.sh              # Dry-run (default, EXECUTE=0)
#   EXECUTE=1 bash ./cli-walkthrough.sh    # Executes commands (sandbox only!)

set -euo pipefail

EXECUTE="${EXECUTE:-0}"

PROJECT_ID="${PROJECT_ID:-your-sandbox-project-id}"
ORG_ID="${ORG_ID:-000000000000}"
REGION="${REGION:-us-central1}"
CLUSTER_NAME="${CLUSTER_NAME:-gke-agent-gov-sandbox}"
AGENT_NS="${AGENT_NS:-agent-lab}"
TOOL_NS="${TOOL_NS:-tools-lab}"
SWP_NAME="${SWP_NAME:-agent-egress-swp}"
AGENT_GW_NAME="${AGENT_GW_NAME:-my-ingress-agentgateway}"
MODEL_ARMOR_TEMPLATE="${MODEL_ARMOR_TEMPLATE:-agent-gov-prompt-shield}"

run_cmd() {
  if [[ "${EXECUTE}" == "1" ]]; then
    echo "[EXEC] $*"
    eval "$@"
  else
    echo "[DRY-RUN] $*"
  fi
}

echo "======================================================================"
echo " GKE Agent Governance CLI Walkthrough (EXECUTE=${EXECUTE})"
echo " Safe-by-default: set EXECUTE=1 only in a non-production sandbox."
echo "======================================================================"
echo ""

echo "=== 1. Verify GKE Version (requires 1.37.1-gke.1697000+ per official docs) ==="
run_cmd "gcloud container clusters describe ${CLUSTER_NAME} --location=${REGION} --project=${PROJECT_ID} --format='value(currentMasterVersion,ipAllocationPolicy.servicesIpv4Cidr)'"
echo ""

echo "=== 2. Create Namespace & Enable GKE Ambient Networking (GA) ==="
run_cmd "kubectl create namespace ${AGENT_NS}"
run_cmd "kubectl label namespace ${AGENT_NS} networking.gke.io/dataplane-mode=ambient --overwrite"
echo ""

echo "=== 3. Agent Identity (SPIFFE) & Auto-Registration in Agent Registry ==="
echo "# Apply Deployment with:"
echo "#   metadata.labels['registry.gke.io/functional-type'] = 'AGENT'"
echo "#   spec.template.metadata.annotations['iam.gke.io/spiffe-identity-type'] = 'agent-identity'"
echo "#   spec.template.metadata.annotations['iam.gke.io/identity'] = 'spiffe://agents.global.org-${ORG_ID}.system.id.goog/*'"
echo "#   spec.template.metadata.annotations['iam.gke.io/inject-podcertificates'] = 'true'"
run_cmd "kubectl get deployments -n ${AGENT_NS} -l registry.gke.io/functional-type=AGENT"
echo ""

echo "=== 4. Ingress Governance (Preview): GCPAgentGateway + GCPAuthzPolicy ==="
echo "# Make a regional GKE Gateway MCP-aware via GCPAgentGateway (networking.gke.io/v1)"
echo "# Attach GCPAuthzPolicy (enforcementLevel: L7) allowing tools/list and exact tools/call (e.g. get_order_status)"
run_cmd "kubectl describe gcpagentgateway ${AGENT_GW_NAME} -n ${AGENT_NS}"
run_cmd "kubectl get gcpauthzpolicy -n ${AGENT_NS}"
echo ""

echo "=== 5. Outbound Egress Governance (Preview): GCPEgressPolicy -> Secure Web Proxy + IAP ==="
echo "# Create GCPBackend referencing //networkservices.googleapis.com/projects/${PROJECT_ID}/locations/${REGION}/gateways/${SWP_NAME}"
echo "# Create GCPEgressPolicy (networking.gke.io/v1) excluding SERVICE_CIDR and VPC_CIDR, pointing proxyRef to swp-backend"
run_cmd "gcloud beta network-services agent-gateways describe ${SWP_NAME} --location=${REGION} --project=${PROJECT_ID}"
run_cmd "kubectl get gcpegresspolicy,gcpbackend -n ${AGENT_NS}"
echo ""

echo "=== 6. Model Armor Screening via GCPExtensionBinding & Service Extensions ==="
run_cmd "CLOUDSDK_API_ENDPOINT_OVERRIDES_MODELARMOR=https://modelarmor.${REGION}.rep.googleapis.com/ gcloud model-armor templates create ${MODEL_ARMOR_TEMPLATE} --location=${REGION} --project=${PROJECT_ID} --malicious-uri-filter-settings-enforcement=enabled --pi-and-jailbreak-filter-settings-enforcement=enabled --pi-and-jailbreak-filter-settings-confidence-level=MEDIUM_AND_ABOVE"
echo "# Bind to GCPAgentGateway via GCPExtensionBinding (producerExtension: modelarmor.${REGION}.rep.googleapis.com)"
run_cmd "kubectl get gcpextensionbinding -n ${AGENT_NS}"
echo ""

echo "=== 7. East-West Per-Namespace L7 Policies (Gated Preview - Sign-Up Required) ==="
echo "# Deploy per-namespace L7 proxy Gateway (gatewayClassName: gke-ambient-cluster-proxy)"
run_cmd "kubectl label namespace ${TOOL_NS} ambient.networking.gke.io/l7-proxy=tools-l7-gateway --overwrite"
run_cmd "kubectl annotate gateway tools-l7-gateway -n ${TOOL_NS} networking.gke.io/agent-gateway='ambient-system/admin-agentgateway' --overwrite"
echo ""

echo "=== 8. Safe Dry-Run Rollout Tip (Per Official Docs) ==="
echo "# Start access policies in dry-run mode, inspect agent-context logs in Cloud Logging"
echo "# and metrics in Network Services Monitoring, then enable enforcement."
echo "Done (EXECUTE=${EXECUTE})."
