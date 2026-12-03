#!/usr/bin/env bash
# Official GCP Packet Mirroring CLI walkthrough.
# Safe dry-run by default: EXECUTE=0 prints commands without running them.
# Set EXECUTE=1 only in a sandbox project where you intend to create billable resources.

set -euo pipefail

EXECUTE="${EXECUTE:-0}"
PROJECT_ID="${PROJECT_ID:-example-packet-mirroring-lab}"
REGION="${REGION:-us-central1}"
NETWORK_NAME="${NETWORK_NAME:-pm-lab-vpc}"
MIRRORED_SUBNET="${MIRRORED_SUBNET:-pm-lab-mirrored-subnet}"
COLLECTOR_FR="${COLLECTOR_FR:-pm-lab-collector-fr}"
POLICY_NAME="${POLICY_NAME:-pm-lab-policy}"

run_cmd() {
  echo "+ $*"
  if [[ "${EXECUTE}" == "1" ]]; then
    "$@"
  fi
}

echo "=== GCP Packet Mirroring CLI Walkthrough (EXECUTE=${EXECUTE}) ==="
if [[ "${EXECUTE}" != "1" ]]; then
  echo "Dry-run mode active. No cloud commands will be executed."
fi

echo ""
echo "# 1. Create a Packet Mirroring policy (official gcloud syntax)"
run_cmd gcloud compute packet-mirrorings create "${POLICY_NAME}" \
  --project="${PROJECT_ID}" \
  --region="${REGION}" \
  --network="${NETWORK_NAME}" \
  --collector-ilb="${COLLECTOR_FR}" \
  --mirrored-subnets="${MIRRORED_SUBNET}" \
  --mirrored-tags="mirrored-workload" \
  --filter-cidr-ranges="192.0.2.0/24" \
  --filter-protocols="tcp,icmp" \
  --filter-direction="both"

echo ""
echo "# 2. List Packet Mirroring policies in the region"
run_cmd gcloud compute packet-mirrorings list \
  --project="${PROJECT_ID}" \
  --filter="region:(${REGION})"

echo ""
echo "# 3. Describe the Packet Mirroring policy"
run_cmd gcloud compute packet-mirrorings describe "${POLICY_NAME}" \
  --project="${PROJECT_ID}" \
  --region="${REGION}"

echo ""
echo "# 4. Update policy filters (example: narrow to ingress TCP/ICMP)"
run_cmd gcloud compute packet-mirrorings update "${POLICY_NAME}" \
  --project="${PROJECT_ID}" \
  --region="${REGION}" \
  --set-filter-protocols="tcp,icmp" \
  --filter-direction="ingress"

echo ""
echo "# 5. Disable policy (Caution: disrupts active connections on mirrored VMs)"
run_cmd gcloud compute packet-mirrorings update "${POLICY_NAME}" \
  --project="${PROJECT_ID}" \
  --region="${REGION}" \
  --no-enable

echo ""
echo "# 6. Re-enable policy (Caution: disrupts active connections on mirrored VMs)"
run_cmd gcloud compute packet-mirrorings update "${POLICY_NAME}" \
  --project="${PROJECT_ID}" \
  --region="${REGION}" \
  --enable

echo ""
echo "# 7. Delete policy (cleanup)"
run_cmd gcloud compute packet-mirrorings delete "${POLICY_NAME}" \
  --project="${PROJECT_ID}" \
  --region="${REGION}" \
  --quiet
