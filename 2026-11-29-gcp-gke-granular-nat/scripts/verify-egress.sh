#!/usr/bin/env bash
set -euo pipefail

: "${REGION:=us-central1}"
: "${ROUTER_NAME:=gnat-lab-router}"

NAT_IP_1="$(gcloud compute addresses describe nat-ip-1 --region="${REGION}" --format='value(address)')"
NAT_IP_2="$(gcloud compute addresses describe nat-ip-2 --region="${REGION}" --format='value(address)')"

echo "Expected ns-red egress IP   (nat-ip-1): ${NAT_IP_1}"
echo "Expected ns-green egress IP (nat-ip-2): ${NAT_IP_2}"
echo

kubectl wait --for=condition=Ready pod/egress-check -n ns-red --timeout=120s
kubectl wait --for=condition=Ready pod/egress-check -n ns-green --timeout=120s

OBS_RED="$(kubectl exec -n ns-red egress-check -- curl -sS --max-time 15 https://ifconfig.me)"
OBS_GREEN="$(kubectl exec -n ns-green egress-check -- curl -sS --max-time 15 https://ifconfig.me)"

echo "Observed ns-red egress IP:   ${OBS_RED}"
echo "Observed ns-green egress IP: ${OBS_GREEN}"
echo

if [[ "${OBS_RED}" == "${NAT_IP_1}" && "${OBS_GREEN}" == "${NAT_IP_2}" ]]; then
  echo "PASS: Each namespace egressed with its dedicated static Cloud NAT IP."
else
  echo "CHECK: Observed IPs did not match expected static IPs yet. Inspecting custom resources..."
  kubectl describe cloudnatgateway cloud-nat-public-managed
  kubectl describe trafficselector ns-red-public-route
  kubectl describe trafficselector ns-green-public-route
fi

echo
echo "Listing Cloud NAT gateways on router ${ROUTER_NAME}:"
gcloud beta compute routers nats list \
  --router="${ROUTER_NAME}" \
  --region="${REGION}" \
  --format=yaml
