#!/usr/bin/env bash
# Safe-by-default Google Cloud CLI walkthrough for Cloud Armor Network DDoS
# Protection and Network Edge Security Policies.
#
# DRY-RUN BY DEFAULT (EXECUTE=0).
# Set EXECUTE=1 only in your own lab project that is ALREADY enrolled in
# Cloud Armor Enterprise, after verifying current pricing at:
#   https://cloud.google.com/armor/pricing
#
# This script NEVER enrolls a project in Cloud Armor Enterprise and NEVER
# generates or simulates attack traffic.

set -euo pipefail

EXECUTE="${EXECUTE:-0}"
REGION="${REGION:-us-central1}"
ZONE="${ZONE:-us-central1-a}"
DDOS_POLICY="${DDOS_POLICY:-lab-network-ddos-policy}"
EDGE_SERVICE="${EDGE_SERVICE:-lab-network-edge-service}"
CUSTOM_POLICY="${CUSTOM_POLICY:-lab-network-edge-custom-policy}"
BACKEND_SERVICE="${BACKEND_SERVICE:-example-regional-nlb-backend}"
VM_NAME="${VM_NAME:-lab-armor-edge-vm}"
ALLOWED_RANGE="${ALLOWED_RANGE:-198.51.100.0/24}"

run_cmd() {
  if [[ "$EXECUTE" == "1" ]]; then
    echo "+ $*"
    "$@"
  else
    echo "[DRY-RUN] $*"
  fi
}

echo "=== Cloud Armor Network DDoS & Edge Policies CLI Walkthrough ==="
echo "Mode: EXECUTE=${EXECUTE} (0 = dry-run only, 1 = execute)"
echo "Region: ${REGION}"
echo ""

echo "--- Step 1: Create regional CLOUD_ARMOR_NETWORK policy for DDoS protection ---"
run_cmd gcloud compute security-policies create "${DDOS_POLICY}" \
  --type=CLOUD_ARMOR_NETWORK \
  --region="${REGION}"

echo ""
echo "--- Step 2a: Enable Advanced Network DDoS protection in PREVIEW mode first ---"
run_cmd gcloud beta compute security-policies update "${DDOS_POLICY}" \
  --network-ddos-protection=ADVANCED_PREVIEW \
  --region="${REGION}"

echo ""
echo "--- Step 2b: Create regional Network Edge Security Service referencing the policy ---"
run_cmd gcloud compute network-edge-security-services create "${EDGE_SERVICE}" \
  --security-policy="${DDOS_POLICY}" \
  --region="${REGION}"

echo ""
echo "--- Step 3: Switch from ADVANCED_PREVIEW to ADVANCED (enforces almost immediately) ---"
run_cmd gcloud compute security-policies update "${DDOS_POLICY}" \
  --network-ddos-protection=ADVANCED \
  --region="${REGION}"

echo ""
echo "--- Step 4: Create a SEPARATE CLOUD_ARMOR_NETWORK policy for custom rules ---"
echo "# Note: You cannot add custom rules to the policy used for Advanced DDoS protection."
run_cmd gcloud compute security-policies create "${CUSTOM_POLICY}" \
  --type=CLOUD_ARMOR_NETWORK \
  --region="${REGION}"

echo ""
echo "--- Step 5: Change default rule (priority 2147483647) from allow to deny ---"
run_cmd gcloud compute security-policies rules update 2147483647 \
  --security-policy="${CUSTOM_POLICY}" \
  --action=deny \
  --region="${REGION}"

echo ""
echo "--- Step 6: Add a source IP range allow rule (RFC 5737 documentation range) ---"
run_cmd gcloud compute security-policies rules create 1000 \
  --security-policy="${CUSTOM_POLICY}" \
  --network-src-ip-ranges="${ALLOWED_RANGE}" \
  --action=allow \
  --region="${REGION}"

echo ""
echo "--- Step 7: Add a UDP byte-offset user-defined field and matching rule ---"
run_cmd gcloud compute security-policies add-user-defined-field "${CUSTOM_POLICY}" \
  --user-defined-field-name=UDP_SIG_OFFSET_8 \
  --base=UDP \
  --offset=8 \
  --size=2 \
  --mask=0xFFFF \
  --region="${REGION}"

run_cmd gcloud compute security-policies rules create 1100 \
  --security-policy="${CUSTOM_POLICY}" \
  --network-user-defined-fields="UDP_SIG_OFFSET_8;0x1234" \
  --action=allow \
  --region="${REGION}"

echo ""
echo "--- Step 8a: Attach custom policy to a regional passthrough NLB backend service ---"
run_cmd gcloud compute backend-services update "${BACKEND_SERVICE}" \
  --security-policy="${CUSTOM_POLICY}" \
  --region="${REGION}"

echo ""
echo "--- Step 8b: Or attach custom policy to a single VM network interface (non-Dynamic NIC) ---"
run_cmd gcloud beta compute instances network-interfaces update "${VM_NAME}" \
  --security-policy="${CUSTOM_POLICY}" \
  --security-policy-region="${REGION}" \
  --network-interface=nic0 \
  --zone="${ZONE}"

echo ""
echo "--- Step 9: Official removal order (CLI/API only for network edge security service) ---"
echo "# Step 9a: Downgrade to STANDARD if you only want to disable Advanced protection:"
run_cmd gcloud compute security-policies update "${DDOS_POLICY}" \
  --network-ddos-protection=STANDARD \
  --region="${REGION}"

echo "# Step 9b: Detach policy from the network edge security service OR delete the service first:"
run_cmd gcloud compute network-edge-security-services update "${EDGE_SERVICE}" \
  --security-policy="" \
  --region="${REGION}"

run_cmd gcloud compute network-edge-security-services delete "${EDGE_SERVICE}" \
  --region="${REGION}"

echo "# Step 9c: Delete the security policies only AFTER detaching/deleting the service:"
run_cmd gcloud compute security-policies delete "${DDOS_POLICY}" \
  --region="${REGION}"

run_cmd gcloud compute security-policies delete "${CUSTOM_POLICY}" \
  --region="${REGION}"
