#!/usr/bin/env bash
# ==============================================================================
# Google Cloud Router BFD — Official gcloud CLI Reference Walkthrough
#
# SAFE BY DEFAULT: This script prints the official read-only check, enable,
# update, verify, and disable commands without executing them unless you pass
# --execute (and even then you must set real PROJECT_ID, REGION, ATTACHMENT,
# ROUTER, and PEER values).
# ==============================================================================

set -euo pipefail

PROJECT_ID="${PROJECT_ID:-your-gcp-project-id}"
REGION="${REGION:-us-central1}"
ATTACHMENT="${ATTACHMENT:-your-vlan-attachment}"
ROUTER="${ROUTER:-cr-bfd-lab}"
PEER="${PEER:-peer-onprem-bfd}"

cat <<EOF
=== 1. Check Interconnect VLAN Attachment Dataplane Version ===
# Required: dataplaneVersion: 2
# If dataplaneVersion is absent, the attachment is version 1 and cannot use BFD.
gcloud compute interconnects attachments describe "${ATTACHMENT}" \\
  --project="${PROJECT_ID}" \\
  --region="${REGION}" \\
  --format="value(name,dataplaneVersion)"

=== 2. Enable BFD on an Existing Cloud Router BGP Peer (ACTIVE mode, official defaults) ===
gcloud compute routers update-bgp-peer "${ROUTER}" \\
  --project="${PROJECT_ID}" \\
  --region="${REGION}" \\
  --peer-name="${PEER}" \\
  --bfd-session-initialization-mode=ACTIVE \\
  --bfd-min-transmit-interval=1000 \\
  --bfd-min-receive-interval=1000 \\
  --bfd-multiplier=5

=== 3. Verify Live BFD Session Status via Cloud Router Status ===
# Inspect result.bgpPeerStatus[].bfdStatus (localState: UP, operationalStatus, timers)
gcloud compute routers get-status "${ROUTER}" \\
  --project="${PROJECT_ID}" \\
  --region="${REGION}" \\
  --format="json(result.bgpPeerStatus[].name,result.bgpPeerStatus[].bfdStatus)"

=== 4. Inspect BFD Session-State Changes in Cloud Logging ===
gcloud logging read 'resource.type="gce_router" AND jsonPayload.eventType:"BFD"' \\
  --project="${PROJECT_ID}" \\
  --limit=20

=== 5. Disable BFD on the BGP Peer (Safe Rollback) ===
gcloud compute routers update-bgp-peer "${ROUTER}" \\
  --project="${PROJECT_ID}" \\
  --region="${REGION}" \\
  --peer-name="${PEER}" \\
  --bfd-session-initialization-mode=DISABLED
EOF
