#!/usr/bin/env bash
# Reference gcloud CLI workflow for Google Cloud Hybrid Connectivity NEGs
# Review variables and confirm hybrid connectivity before running.
# WARNING: Load balancer forwarding rules, Cloud VPN tunnels, and Cloud Interconnect
# attachments bill until deleted.

set -euo pipefail

PROJECT_ID="${PROJECT_ID:-your-gcp-project-id}"
NETWORK="${NETWORK:-hybrid-demo-vpc}"
ZONE="${ZONE:-us-central1-a}"
NEG_NAME="${NEG_NAME:-onprem-app-hybrid-neg}"
HC_NAME="${HC_NAME:-onprem-app-hc}"
BACKEND_NAME="${BACKEND_NAME:-onprem-app-backend}"
URL_MAP_NAME="${URL_MAP_NAME:-onprem-app-url-map}"
PROXY_NAME="${PROXY_NAME:-onprem-app-http-proxy}"
FWD_RULE_NAME="${FWD_RULE_NAME:-onprem-app-http-rule}"
ONPREM_IP_1="${ONPREM_IP_1:-10.200.10.10}"
ONPREM_PORT_1="${ONPREM_PORT_1:-8080}"

echo "=== 1. Verify VPC uses GLOBAL dynamic routing ==="
echo "gcloud compute networks describe ${NETWORK} --project=${PROJECT_ID} --format='value(routingConfig.routingMode)'"

echo "=== 2. Create zonal Hybrid Connectivity NEG (NON_GCP_PRIVATE_IP_PORT) ==="
echo "gcloud compute network-endpoint-groups create ${NEG_NAME} \\"
echo "  --project=${PROJECT_ID} \\"
echo "  --network-endpoint-type=NON_GCP_PRIVATE_IP_PORT \\"
echo "  --zone=${ZONE} \\"
echo "  --network=${NETWORK}"

echo "=== 3. Add non-GCP IP:port endpoint ==="
echo "gcloud compute network-endpoint-groups update ${NEG_NAME} \\"
echo "  --project=${PROJECT_ID} \\"
echo "  --zone=${ZONE} \\"
echo "  --add-endpoint=\"ip=${ONPREM_IP_1},port=${ONPREM_PORT_1}\""

echo "=== 4. Create HTTP health check (centralized probes: 35.191.0.0/16 and 130.211.0.0/22) ==="
echo "gcloud compute health-checks create http ${HC_NAME} \\"
echo "  --project=${PROJECT_ID} \\"
echo "  --use-serving-port"

echo "=== 5. Create Global External Application Load Balancer backend service ==="
echo "gcloud compute backend-services create ${BACKEND_NAME} \\"
echo "  --project=${PROJECT_ID} \\"
echo "  --global \\"
echo "  --load-balancing-scheme=EXTERNAL_MANAGED \\"
echo "  --protocol=HTTP \\"
echo "  --health-checks=${HC_NAME}"

echo "=== 6. Attach Hybrid NEG with RATE balancing mode ==="
echo "gcloud compute backend-services add-backend ${BACKEND_NAME} \\"
echo "  --project=${PROJECT_ID} \\"
echo "  --global \\"
echo "  --network-endpoint-group=${NEG_NAME} \\"
echo "  --network-endpoint-group-zone=${ZONE} \\"
echo "  --balancing-mode=RATE \\"
echo "  --max-rate-per-endpoint=100"

echo "=== 7. Create URL map, target HTTP proxy, and global forwarding rule ==="
echo "gcloud compute url-maps create ${URL_MAP_NAME} --project=${PROJECT_ID} --default-service=${BACKEND_NAME}"
echo "gcloud compute target-http-proxies create ${PROXY_NAME} --project=${PROJECT_ID} --url-map=${URL_MAP_NAME}"
echo "gcloud compute forwarding-rules create ${FWD_RULE_NAME} \\"
echo "  --project=${PROJECT_ID} \\"
echo "  --global \\"
echo "  --load-balancing-scheme=EXTERNAL_MANAGED \\"
echo "  --target-http-proxy=${PROXY_NAME} \\"
echo "  --ports=80"

echo "=== 8. Verify backend health (Centralized health checks only; Envoy shows N/A) ==="
echo "gcloud compute backend-services get-health ${BACKEND_NAME} --project=${PROJECT_ID} --global"

echo "=== 9. Clean up / tear down in reverse order ==="
echo "gcloud compute forwarding-rules delete ${FWD_RULE_NAME} --project=${PROJECT_ID} --global --quiet"
echo "gcloud compute target-http-proxies delete ${PROXY_NAME} --project=${PROJECT_ID} --quiet"
echo "gcloud compute url-maps delete ${URL_MAP_NAME} --project=${PROJECT_ID} --quiet"
echo "gcloud compute backend-services delete ${BACKEND_NAME} --project=${PROJECT_ID} --global --quiet"
echo "gcloud compute health-checks delete ${HC_NAME} --project=${PROJECT_ID} --quiet"
echo "gcloud compute network-endpoint-groups delete ${NEG_NAME} --project=${PROJECT_ID} --zone=${ZONE} --quiet"
