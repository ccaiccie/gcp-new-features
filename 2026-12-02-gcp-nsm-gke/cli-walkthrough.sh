#!/usr/bin/env bash
# Safe-by-default CLI walkthrough for Network Services Monitoring for GKE (Preview).
# Defaults to dry-run (EXECUTE=0). Nothing is created or modified unless you run:
#   EXECUTE=1 PROJECT_ID="your-project-id" REGION="us-central1" ./cli-walkthrough.sh
#
# Cost & Safety Warning:
# Creating a GKE cluster (e2-standard-4 or larger), enabling Cloud Monitoring / Telemetry,
# or enabling VPC Flow Logs can incur real Google Cloud charges.

set -euo pipefail

EXECUTE="${EXECUTE:-0}"
PROJECT_ID="${PROJECT_ID:-your-gcp-project-id}"
REGION="${REGION:-us-central1}"
CLUSTER_NAME="${CLUSTER_NAME:-nsm-ambient-lab}"
NAMESPACE="${NAMESPACE:-ambient-test}"

run_cmd() {
  if [[ "$EXECUTE" == "1" ]]; then
    echo "+ $*"
    eval "$@"
  else
    echo "[DRY-RUN EXECUTE=0] $*"
  fi
}

echo "=== Network Services Monitoring for GKE (Preview) CLI Walkthrough ==="
echo "Mode: EXECUTE=${EXECUTE} (0 = dry-run, 1 = execute)"
echo "Project: ${PROJECT_ID} | Region: ${REGION} | Cluster: ${CLUSTER_NAME} | Namespace: ${NAMESPACE}"
echo ""

echo "--- Step 1: Verify Google Cloud CLI version (592.0.0+ required for ambient networking) ---"
run_cmd "gcloud version"

echo ""
echo "--- Step 2: Enable required APIs (including Telemetry API and Cloud Monitoring API) ---"
run_cmd "gcloud services enable \
  privateca.googleapis.com \
  gkehub.googleapis.com \
  compute.googleapis.com \
  container.googleapis.com \
  trafficdirector.googleapis.com \
  networkservices.googleapis.com \
  networksecurity.googleapis.com \
  telemetry.googleapis.com \
  monitoring.googleapis.com \
  logging.googleapis.com \
  --project=${PROJECT_ID}"

echo ""
echo "--- Step 3: Create a GKE cluster with ambient networking enabled (billable) ---"
run_cmd "gcloud container clusters create ${CLUSTER_NAME} \
  --project=${PROJECT_ID} \
  --machine-type=e2-standard-4 \
  --enable-ambient-networking \
  --enable-dataplane-v2 \
  --enable-fleet \
  --gateway-api=standard \
  --location=${REGION} \
  --release-channel=rapid \
  --workload-pool=${PROJECT_ID}.svc.id.goog"

echo ""
echo "--- Step 4: Connect kubectl and verify gke-managed-ambient DaemonSets ---"
run_cmd "gcloud container clusters get-credentials ${CLUSTER_NAME} --location=${REGION} --project=${PROJECT_ID}"
run_cmd "kubectl get daemonset -n gke-managed-ambient"

echo ""
echo "--- Step 5: Create sample namespace and enroll it for ambient networking + Layer 4 metrics ---"
run_cmd "kubectl create namespace ${NAMESPACE}"
run_cmd "kubectl label namespace ${NAMESPACE} networking.gke.io/dataplane-mode=ambient"
run_cmd "kubectl label namespace ${NAMESPACE} networking.gke.io/ambient-network-metrics=enabled"
run_cmd "kubectl get namespace ${NAMESPACE} --show-labels"

echo ""
echo "--- Step 6: Verify Pod traffic redirection annotation ---"
run_cmd "kubectl get pods -n ${NAMESPACE} -o yaml | grep redirection"

echo ""
echo "--- Step 7: Triage a connection-drop or timeout scenario ---"
echo "# 7a. Send test traffic from an enrolled client Pod to the server Service:"
run_cmd "kubectl exec -it deploy/client -n ${NAMESPACE} -- /bin/curl -fsLS server.${NAMESPACE}.svc.cluster.local"
echo "# 7b. Inspect ambient node proxy access logs in Logs Explorer for resets/denials:"
echo "#     logName=\"projects/${PROJECT_ID}/logs/gke-ambient-node-proxy-accesslog\""
echo "#     jsonPayload.error_details=~\"rbac_access_denied\""
echo "# 7c. Open Google Cloud console -> Network Intelligence Center -> Network Services Monitoring"
echo "#     Check Active Discovered Resources, open the one-hop dependency map, toggle Traffic and Errors,"
echo "#     inspect Dashboard time-series charts, click View VPC Flow Logs (Flow Analyzer), and run Connectivity Tests."

echo ""
echo "--- Step 8: Cleanup (run when finished to stop GKE charges) ---"
run_cmd "kubectl delete namespace ${NAMESPACE} --ignore-not-found"
run_cmd "gcloud container clusters delete ${CLUSTER_NAME} --location=${REGION} --project=${PROJECT_ID} --quiet"
