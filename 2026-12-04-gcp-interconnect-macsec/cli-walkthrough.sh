#!/usr/bin/env bash
# Safe-by-default gcloud CLI walkthrough for Cloud Interconnect MACsec.
# Dry-run by default (EXECUTE=0): prints official commands without running them
# and never writes real CAK or CKN material to disk.

set -euo pipefail

EXECUTE="${EXECUTE:-0}"
PROJECT_ID="${PROJECT_ID:-example-macsec-lab-project}"
INTERCONNECT_NAME="${INTERCONNECT_NAME:-sample-macsec-interconnect}"
LOCATION="${LOCATION:-iad-zone1-1}"
CUSTOMER_NAME="${CUSTOMER_NAME:-Example Network Lab}"
NOC_EMAIL="${NOC_EMAIL:-noc@example.invalid}"
KEY_PRIMARY="${KEY_PRIMARY:-sample-key-name}"
KEY_NEXT="${KEY_NEXT:-sample-key-next}"
KEY_PRIMARY_START="${KEY_PRIMARY_START:-2026-12-04T00:00:00Z}"
KEY_NEXT_START="${KEY_NEXT_START:-2026-12-05T00:00:00Z}"

run_cmd() {
  local label="$1"
  shift
  printf '\n# %s\n' "$label"
  printf '  %q' "$@"
  printf '\n'
  if [[ "$EXECUTE" == "1" ]]; then
    "$@"
  fi
}

echo "========================================================================"
echo "Cloud Interconnect MACsec CLI Walkthrough (EXECUTE=${EXECUTE})"
if [[ "$EXECUTE" != "1" ]]; then
  echo "DRY-RUN MODE: No commands will be executed and no resources will be created."
fi
echo "WARNING: Dedicated Interconnect ports are billable even before traffic flows."
echo "WARNING: Enabling MACsec or changing fail-open causes temporary packet loss;"
echo "         ensure VLAN attachments are idle before running update commands."
echo "WARNING: Never save get-config output (CAK/CKN) to git or shared disks."
echo "========================================================================"

# Step 1: Check MACsec-capable colocation locations (read-only)
run_cmd "1. List MACsec-capable interconnect locations (availableFeatures: IF_MACSEC)" \
  gcloud compute interconnects locations list \
    --project="$PROJECT_ID" \
    --filter='availableFeatures:(IF_MACSEC)'

# Step 2: Order a MACsec-capable Dedicated Interconnect (billable! 100G/400G default MACsec-capable)
run_cmd "2. Create a MACsec-capable Dedicated Interconnect (billable if executed)" \
  gcloud compute interconnects create "$INTERCONNECT_NAME" \
    --project="$PROJECT_ID" \
    --interconnect-type=DEDICATED \
    --link-type=ETHERNET_100G_LR \
    --requested-link-count=1 \
    --location="$LOCATION" \
    --customer-name="$CUSTOMER_NAME" \
    --noc-contact-email="$NOC_EMAIL" \
    --requested-features=MACSEC

# Step 3: Add the initial pre-shared key (creating a key does NOT enable MACsec)
run_cmd "3. Add initial pre-shared key (start-time now or earlier; infinite validity)" \
  gcloud compute interconnects macsec add-key "$INTERCONNECT_NAME" \
    --project="$PROJECT_ID" \
    --key-name="$KEY_PRIMARY" \
    --start-time="$KEY_PRIMARY_START"

# Step 4: Retrieve server-generated CKN and CAK (requires compute.interconnects.getMacsecConfig)
# Never redirect this output into a git repository or world-readable file.
run_cmd "4. Read generated CKN/CAK to configure your on-premises router (do not commit output)" \
  gcloud compute interconnects macsec get-config "$INTERCONNECT_NAME" \
    --project="$PROJECT_ID"

# Step 5: Enable MACsec (default policy is must-secure / fail-closed)
# WARNING: Causes temporary packet loss; make VLAN attachments idle first.
run_cmd "5. Enable MACsec (default fail-closed / must-secure; causes temporary packet loss)" \
  gcloud compute interconnects macsec update "$INTERCONNECT_NAME" \
    --project="$PROJECT_ID" \
    --enabled

# Step 6: Hitless key rotation - add a second key at least 6 hours after the previous key (max 5 keys)
run_cmd "6. Hitless key rotation: add next key (>= 6 hours after previous start-time)" \
  gcloud compute interconnects macsec add-key "$INTERCONNECT_NAME" \
    --project="$PROJECT_ID" \
    --key-name="$KEY_NEXT" \
    --start-time="$KEY_NEXT_START"

# Step 7: Optional fail-open (should-secure) for testing/troubleshooting ONLY (NOT production)
# WARNING: Causes temporary packet loss; restores cleartext fallback if MKA fails.
run_cmd "7a. Enable fail-open (should-secure) for testing/troubleshooting ONLY" \
  gcloud compute interconnects macsec update "$INTERCONNECT_NAME" \
    --project="$PROJECT_ID" \
    --fail-open

run_cmd "7b. Return to default fail-closed (must-secure) for production" \
  gcloud compute interconnects macsec update "$INTERCONNECT_NAME" \
    --project="$PROJECT_ID" \
    --no-fail-open

# Step 8: Disable MACsec (cleartext; causes temporary packet loss while transitioning)
run_cmd "8. Disable MACsec" \
  gcloud compute interconnects macsec update "$INTERCONNECT_NAME" \
    --project="$PROJECT_ID" \
    --no-enabled

# Step 9: Remove an old pre-shared key after confirming the new key is active on both routers
run_cmd "9. Remove retired pre-shared key" \
  gcloud compute interconnects macsec remove-key "$INTERCONNECT_NAME" \
    --project="$PROJECT_ID" \
    --key-name="$KEY_PRIMARY"
