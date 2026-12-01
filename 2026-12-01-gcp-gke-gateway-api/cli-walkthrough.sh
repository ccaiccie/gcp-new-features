#!/usr/bin/env bash
# Safe-by-default CLI walkthrough for GKE Gateway API.
# WARNING: Do NOT attach this lab to a production GKE cluster and do NOT create
# a public Gateway on a live cluster.
# Dry-run by default (EXECUTE=0). Set EXECUTE=1 only against a sandbox cluster.

set -euo pipefail

EXECUTE="${EXECUTE:-0}"
PROJECT_ID="${PROJECT_ID:-your-sandbox-project-id}"
CLUSTER_NAME="${CLUSTER_NAME:-gke-gateway-lab-cluster}"
CLUSTER_LOCATION="${CLUSTER_LOCATION:-us-central1}"
VPC_NETWORK_NAME="${VPC_NETWORK_NAME:-gke-gateway-lab-vpc}"
PROXY_SUBNET_NAME="${PROXY_SUBNET_NAME:-gke-gateway-lab-vpc-proxy-only}"
PROXY_SUBNET_CIDR="${PROXY_SUBNET_CIDR:-10.30.0.0/23}"

run_cmd() {
  echo "+ $*"
  if [[ "$EXECUTE" == "1" ]]; then
    "$@"
  fi
}

echo "=== GKE Gateway API CLI Walkthrough (EXECUTE=${EXECUTE}) ==="
if [[ "$EXECUTE" != "1" ]]; then
  echo "DRY-RUN MODE: commands are printed only and nothing is modified."
  echo "To run against a dedicated sandbox cluster, set EXECUTE=1."
fi
echo ""

echo "--- Step 1: Enable Gateway API Standard channel on an existing VPC-native cluster ---"
run_cmd gcloud container clusters update "${CLUSTER_NAME}" \
  --project="${PROJECT_ID}" \
  --location="${CLUSTER_LOCATION}" \
  --gateway-api=standard

echo ""
echo "--- Step 2: Confirm Gateway API channel in cluster networkConfig ---"
run_cmd gcloud container clusters describe "${CLUSTER_NAME}" \
  --project="${PROJECT_ID}" \
  --location="${CLUSTER_LOCATION}" \
  --format="json(networkConfig.gatewayApiConfig)"

echo ""
echo "--- Step 3: Verify proxy-only subnet for regional GatewayClasses ---"
run_cmd gcloud compute networks subnets describe "${PROXY_SUBNET_NAME}" \
  --project="${PROJECT_ID}" \
  --region="${CLUSTER_LOCATION}"

echo ""
echo "--- Step 4: Verify auto-installed single-cluster GatewayClasses ---"
run_cmd kubectl get gatewayclass

echo ""
echo "--- Step 5: Deploy an internal regional Gateway (gke-l7-rilb) and HTTPRoute ---"
run_cmd kubectl apply -f manifests/gateway-internal.yaml
run_cmd kubectl apply -f manifests/httproute-demo.yaml

echo ""
echo "--- Step 6: Attach HealthCheckPolicy and GCPGatewayPolicy ---"
run_cmd kubectl apply -f manifests/healthcheck-policy.yaml
run_cmd kubectl apply -f manifests/gateway-policy.yaml

echo ""
echo "--- Step 7: Inspect Gateway, Route, and Policy status ---"
run_cmd kubectl describe gateway internal-http
run_cmd kubectl describe httproute demo-route
run_cmd kubectl describe healthcheckpolicy demo-healthcheck
run_cmd kubectl describe gcpgatewaypolicy internal-gateway-policy

echo ""
echo "--- Step 8: Clean up Gateway resources BEFORE destroying the cluster ---"
echo "# Always delete Gateway manifests first so the controller removes Cloud Load Balancing resources."
run_cmd kubectl delete -f manifests/gateway-policy.yaml --ignore-not-found
run_cmd kubectl delete -f manifests/healthcheck-policy.yaml --ignore-not-found
run_cmd kubectl delete -f manifests/httproute-demo.yaml --ignore-not-found
run_cmd kubectl delete -f manifests/gateway-internal.yaml --ignore-not-found
