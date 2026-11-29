#!/usr/bin/env bash
# Google Cloud IDS (Cloud Intrusion Detection System) — Official gcloud Reference Commands
#
# COST WARNING:
# Cloud IDS bills $1.50 USD per hour for each running endpoint until it is deleted,
# plus $0.07 USD per gigabyte inspected (Packet Mirroring is included in that per-GB price).
# Run the TEARDOWN section immediately after testing so charges stop.

set -euo pipefail

# Replace with your own Google Cloud project ID and desired names
PROJECT_ID="YOUR_GCP_PROJECT_ID"
REGION="us-central1"
ZONE="us-central1-a"
VPC_NETWORK="cloud-ids-lab-vpc"
SUBNET_NAME="cloud-ids-lab-subnet"
RESERVED_RANGE_NAME="cloud-ids-psa-range"
ENDPOINT_NAME="cloud-ids-lab-endpoint"
POLICY_NAME="cloud-ids-lab-mirror-policy"

echo "Review each section and run commands manually in your own project."
exit 0

# --- 1. Enable required APIs ---
gcloud services enable \
  servicenetworking.googleapis.com \
  ids.googleapis.com \
  compute.googleapis.com \
  logging.googleapis.com \
  --project="${PROJECT_ID}"

# --- 2. Private Services Access (allocate RFC 1918 range + connect peering) ---
gcloud compute addresses create "${RESERVED_RANGE_NAME}" \
  --global \
  --purpose=VPC_PEERING \
  --addresses=192.168.0.0 \
  --prefix-length=16 \
  --description="Allocated RFC 1918 range for Cloud IDS private services access" \
  --network="${VPC_NETWORK}" \
  --project="${PROJECT_ID}"

# If no private connection exists yet on this VPC:
gcloud services vpc-peerings connect \
  --service=servicenetworking.googleapis.com \
  --ranges="${RESERVED_RANGE_NAME}" \
  --network="${VPC_NETWORK}" \
  --project="${PROJECT_ID}"

# If a private connection already exists on this VPC, update it instead:
# gcloud services vpc-peerings update \
#   --service=servicenetworking.googleapis.com \
#   --ranges="${RESERVED_RANGE_NAME}" \
#   --network="${VPC_NETWORK}" \
#   --project="${PROJECT_ID}"

# --- 3. Create Cloud IDS Endpoint (BILLABLE: $1.50/hr until deleted; takes ~10-20 min) ---
gcloud ids endpoints create "${ENDPOINT_NAME}" \
  --network="${VPC_NETWORK}" \
  --zone="${ZONE}" \
  --severity=INFORMATIONAL \
  --project="${PROJECT_ID}"

# --- 4. Describe Endpoint & Retrieve Forwarding Rule URL ---
gcloud ids endpoints describe "${ENDPOINT_NAME}" \
  --zone="${ZONE}" \
  --project="${PROJECT_ID}"

ENDPOINT_FORWARDING_RULE=$(gcloud ids endpoints describe "${ENDPOINT_NAME}" \
  --zone="${ZONE}" \
  --project="${PROJECT_ID}" \
  --format="value(endpointForwardingRule)")

# --- 5. Attach a Tightly Scoped Packet Mirroring Policy (BILLABLE: $0.07/GB inspected) ---
gcloud compute packet-mirrorings create "${POLICY_NAME}" \
  --region="${REGION}" \
  --collector-ilb="${ENDPOINT_FORWARDING_RULE}" \
  --network="${VPC_NETWORK}" \
  --mirrored-subnets="${SUBNET_NAME}" \
  --mirrored-tags="ids-inspected" \
  --filter-protocols="tcp" \
  --filter-direction="BOTH" \
  --project="${PROJECT_ID}"

# --- 6. Optional: Add Threat Exceptions (max 99 IDs per endpoint) ---
# gcloud ids endpoints update "${ENDPOINT_NAME}" \
#   --zone="${ZONE}" \
#   --threat-exceptions="THREAT_ID1,THREAT_ID2" \
#   --project="${PROJECT_ID}"

# --- 7. Query Threat Logs in Cloud Logging ---
gcloud logging read \
  "logName=\"projects/${PROJECT_ID}/logs/ids.googleapis.com%2Fthreat\" AND resource.type=\"ids.googleapis.com/Endpoint\" AND resource.labels.id=\"${ENDPOINT_NAME}\"" \
  --project="${PROJECT_ID}" \
  --limit=20

# --- 8. TEARDOWN (Run immediately after testing to stop all Cloud IDS charges) ---
gcloud compute packet-mirrorings delete "${POLICY_NAME}" \
  --region="${REGION}" \
  --project="${PROJECT_ID}" \
  --quiet

gcloud ids endpoints delete "${ENDPOINT_NAME}" \
  --zone="${ZONE}" \
  --project="${PROJECT_ID}" \
  --quiet

# Confirm no Cloud IDS endpoints or packet mirroring policies remain:
gcloud ids endpoints list --project="${PROJECT_ID}"
gcloud compute packet-mirrorings list --project="${PROJECT_ID}"
