#!/usr/bin/env bash
# Reference gcloud commands for Google Cloud Protocol Forwarding.
# Do NOT run blindly in production; review variables and delete all resources when done.

set -euo pipefail

REGION="us-central1"
ZONE="us-central1-a"
VM_NAME="pf-lab-vm-1"
TARGET_INSTANCE="pf-lab-target-instance"
EXT_IP_NAME="pf-lab-ext-ip"
EXT_FR_NAME="pf-lab-ext-fr-tcp80"
INT_FR_NAME="pf-lab-int-fr-tcp80"

echo "This file is a reference command sheet. Copy and run the commands you need."
exit 0

# --- 1. Create firewall rule & VM ---
gcloud compute firewall-rules create pf-lab-allow-http \
  --target-tags=allow-ipv4-ext \
  --allow=tcp:80 \
  --source-ranges=198.51.100.10/32

gcloud compute instances create "${VM_NAME}" \
  --zone="${ZONE}" \
  --machine-type=e2-micro \
  --image-family=debian-12 \
  --image-project=debian-cloud \
  --tags=allow-ipv4-ext

# --- 2. Create zonal target instance (gcloud or API only; not available in Console) ---
gcloud compute target-instances create "${TARGET_INSTANCE}" \
  --instance="${VM_NAME}" \
  --zone="${ZONE}"

# --- 3. Reserve regional static external IPv4 address ---
gcloud compute addresses create "${EXT_IP_NAME}" \
  --region="${REGION}"

# --- 4. Create regional EXTERNAL forwarding rule ---
gcloud compute forwarding-rules create "${EXT_FR_NAME}" \
  --load-balancing-scheme=EXTERNAL \
  --region="${REGION}" \
  --ip-protocol=TCP \
  --address="${EXT_IP_NAME}" \
  --ports=80 \
  --target-instance="${TARGET_INSTANCE}" \
  --target-instance-zone="${ZONE}"

# --- 5. Optional: Create regional INTERNAL forwarding rule ---
gcloud compute forwarding-rules create "${INT_FR_NAME}" \
  --load-balancing-scheme=INTERNAL \
  --network-tier=PREMIUM \
  --region="${REGION}" \
  --ip-protocol=TCP \
  --ports=80 \
  --target-instance="${TARGET_INSTANCE}" \
  --target-instance-zone="${ZONE}"

# --- 6. Optional: Switch INTERNAL forwarding rule to/from a pass-through NLB backend service ---
# To backend service (no delete/recreate required for internal):
gcloud compute forwarding-rules set-target "${INT_FR_NAME}" \
  --backend-service=MY_INTERNAL_NLB_BACKEND_SERVICE \
  --region="${REGION}"

# Back to target instance:
gcloud compute forwarding-rules set-target "${INT_FR_NAME}" \
  --target-instance="${TARGET_INSTANCE}" \
  --target-instance-zone="${ZONE}"

# --- 7. Verify ---
gcloud compute forwarding-rules describe "${EXT_FR_NAME}" --region="${REGION}"

# --- 8. Teardown (reverse dependency order to stop billing) ---
gcloud compute forwarding-rules delete "${EXT_FR_NAME}" --region="${REGION}" --quiet
gcloud compute forwarding-rules delete "${INT_FR_NAME}" --region="${REGION}" --quiet
gcloud compute addresses delete "${EXT_IP_NAME}" --region="${REGION}" --quiet
gcloud compute target-instances delete "${TARGET_INSTANCE}" --zone="${ZONE}" --quiet
gcloud compute instances delete "${VM_NAME}" --zone="${ZONE}" --quiet
gcloud compute firewall-rules delete pf-lab-allow-http --quiet
