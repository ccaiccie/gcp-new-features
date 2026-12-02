#!/usr/bin/env bash
# Safe-by-default gcloud CLI walkthrough for Dedicated Interconnect VLAN attachments.
#
# DRY-RUN BY DEFAULT: EXECUTE=0 prints every command without running it.
# To actually execute against a non-production lab project, explicitly run:
#   EXECUTE=1 PROJECT_ID="your-lab-project" INTERCONNECT_NAME="your-lab-ic" ./cli-walkthrough.sh
#
# WARNING: Never point this script at a production Dedicated Interconnect or
# modify production VLAN attachments. Billing starts on attachment creation
# and stops on attachment deletion.

set -euo pipefail

EXECUTE="${EXECUTE:-0}"
PROJECT_ID="${PROJECT_ID:-example-lab-project-id}"
REGION="${REGION:-us-central1}"
VPC_NAME="${VPC_NAME:-interconnect-lab-vpc}"
ROUTER_NAME="${ROUTER_NAME:-interconnect-lab-router}"
CLOUD_ROUTER_ASN="${CLOUD_ROUTER_ASN:-65001}"
INTERCONNECT_NAME="${INTERCONNECT_NAME:-lab-interconnect-1}"
ATTACHMENT_NAME="${ATTACHMENT_NAME:-lab-dedicated-vlan-att-1}"
BANDWIDTH="${BANDWIDTH:-10G}"
MTU="${MTU:-1460}"
CANDIDATE_SUBNET="${CANDIDATE_SUBNET:-169.254.100.0/29}"
IPV4_IF_NAME="${IPV4_IF_NAME:-lab-if-v4}"
IPV4_PEER_NAME="${IPV4_PEER_NAME:-lab-peer-v4}"
PEER_ASN="${PEER_ASN:-65002}"

run_cmd() {
  if [[ "$EXECUTE" == "1" ]]; then
    echo "+ $*"
    "$@"
  else
    echo "[DRY-RUN EXECUTE=0] $*"
  fi
}

echo "=== Dedicated Interconnect VLAN Attachment CLI Walkthrough ==="
echo "Mode: EXECUTE=${EXECUTE} (0 = dry-run, 1 = execute)"
echo "Project: ${PROJECT_ID} | Region: ${REGION}"
echo ""

echo "--- 1. Inspect project and regional quotas (read-only) ---"
run_cmd gcloud compute project-info describe --project="${PROJECT_ID}"
run_cmd gcloud compute regions describe "${REGION}" --project="${PROJECT_ID}"

echo ""
echo "--- 2. List existing Dedicated Interconnects and VLAN attachments (read-only) ---"
run_cmd gcloud compute interconnects list --project="${PROJECT_ID}"
run_cmd gcloud compute interconnects attachments list --project="${PROJECT_ID}"

echo ""
echo "--- 3. Create unencrypted IPv4-only Dedicated VLAN attachment (BILLABLE when EXECUTE=1) ---"
run_cmd gcloud compute interconnects attachments dedicated create "${ATTACHMENT_NAME}" \
  --project="${PROJECT_ID}" \
  --region="${REGION}" \
  --router="${ROUTER_NAME}" \
  --interconnect="${INTERCONNECT_NAME}" \
  --bandwidth="${BANDWIDTH}" \
  --mtu="${MTU}" \
  --candidate-subnets="${CANDIDATE_SUBNET}"

echo ""
echo "--- 4. Describe the attachment to check vlanTag8021q, BGP IPs, and dataplaneVersion ---"
run_cmd gcloud compute interconnects attachments describe "${ATTACHMENT_NAME}" \
  --project="${PROJECT_ID}" \
  --region="${REGION}"

echo ""
echo "--- 5. Add Cloud Router IPv4 interface and BGP peer ---"
run_cmd gcloud compute routers add-interface "${ROUTER_NAME}" \
  --project="${PROJECT_ID}" \
  --region="${REGION}" \
  --interface-name="${IPV4_IF_NAME}" \
  --interconnect-attachment="${ATTACHMENT_NAME}"

run_cmd gcloud compute routers add-bgp-peer "${ROUTER_NAME}" \
  --project="${PROJECT_ID}" \
  --region="${REGION}" \
  --interface="${IPV4_IF_NAME}" \
  --peer-name="${IPV4_PEER_NAME}" \
  --peer-asn="${PEER_ASN}"

echo ""
echo "--- 6. Cleanup (delete BGP peer, interface, and VLAN attachment to stop billing) ---"
run_cmd gcloud compute routers remove-bgp-peer "${ROUTER_NAME}" \
  --project="${PROJECT_ID}" \
  --region="${REGION}" \
  --peer-name="${IPV4_PEER_NAME}"

run_cmd gcloud compute routers remove-interface "${ROUTER_NAME}" \
  --project="${PROJECT_ID}" \
  --region="${REGION}" \
  --interface-name="${IPV4_IF_NAME}"

run_cmd gcloud compute interconnects attachments delete "${ATTACHMENT_NAME}" \
  --project="${PROJECT_ID}" \
  --region="${REGION}"
