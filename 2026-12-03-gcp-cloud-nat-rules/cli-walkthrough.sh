#!/usr/bin/env bash
# Official Cloud NAT Rules CLI Walkthrough (Dry-Run by Default)
# Source: https://docs.cloud.google.com/nat/docs/using-nat-rules
#
# Safety: EXECUTE defaults to 0 so running this script prints commands only
# and creates ZERO Google Cloud resources. Set EXECUTE=1 only in a sandbox
# project where you accept Cloud NAT and static IP charges.

set -euo pipefail

EXECUTE="${EXECUTE:-0}"
REGION="${REGION:-us-central1}"
NAT_ROUTER="${NAT_ROUTER:-nat-rules-lab-router}"
NAT_CONFIG="${NAT_CONFIG:-nat-rules-lab-gateway}"
IP_ADDRESS_1="${IP_ADDRESS_1:-nat-rules-lab-ip-dest-100}"
IP_ADDRESS_2="${IP_ADDRESS_2:-nat-rules-lab-ip-dest-200}"
IP_ADDRESS_3="${IP_ADDRESS_3:-nat-rules-lab-ip-src-300}"

run_cmd() {
  echo "+ $*"
  if [[ "$EXECUTE" == "1" ]]; then
    eval "$@"
  fi
}

echo "=== Cloud NAT Rules CLI Walkthrough (EXECUTE=${EXECUTE}) ==="
if [[ "$EXECUTE" != "1" ]]; then
  echo "[DRY-RUN] No commands will be executed. Export EXECUTE=1 to run against GCP."
fi
echo

echo "# 1. Create a destination-based rule (priority 100) for 198.51.100.10"
run_cmd "gcloud compute routers nats rules create 100 \
  --router=${NAT_ROUTER} \
  --region=${REGION} \
  --nat=${NAT_CONFIG} \
  --match='destination.ip == \"198.51.100.10\"' \
  --source-nat-active-ips=${IP_ADDRESS_1}"
echo

echo "# 2. Create a destination-based rule (priority 200) for 198.51.100.20/30"
run_cmd "gcloud compute routers nats rules create 200 \
  --router=${NAT_ROUTER} \
  --region=${REGION} \
  --nat=${NAT_CONFIG} \
  --match='inIpRange(destination.ip, \"198.51.100.20/30\")' \
  --source-nat-active-ips=${IP_ADDRESS_2}"
echo

echo "# 3. Create a source-based rule (priority 300) for 10.10.1.0/24"
run_cmd "gcloud compute routers nats rules create 300 \
  --router=${NAT_ROUTER} \
  --region=${REGION} \
  --nat=${NAT_CONFIG} \
  --match='inIpRange(source.ip, \"10.10.1.0/24\")' \
  --source-nat-active-ips=${IP_ADDRESS_3}"
echo

echo "# 4. List all NAT rules (includes custom rules and default rule 65001)"
run_cmd "gcloud compute routers nats rules list \
  --router=${NAT_ROUTER} \
  --region=${REGION} \
  --nat=${NAT_CONFIG}"
echo

echo "# 5. Describe a specific NAT rule by priority"
run_cmd "gcloud compute routers nats rules describe 100 \
  --router=${NAT_ROUTER} \
  --region=${REGION} \
  --nat=${NAT_CONFIG}"
echo

echo "# 6. Update rule 100 to drain an external IP while keeping existing connections"
run_cmd "gcloud compute routers nats rules update 100 \
  --router=${NAT_ROUTER} \
  --region=${REGION} \
  --nat=${NAT_CONFIG} \
  --match='destination.ip == \"198.51.100.10\"' \
  --source-nat-active-ips=${IP_ADDRESS_2} \
  --source-nat-drain-ips=${IP_ADDRESS_1}"
echo

echo "# 7. Delete a NAT rule by priority"
run_cmd "gcloud compute routers nats rules delete 300 \
  --router=${NAT_ROUTER} \
  --region=${REGION} \
  --nat=${NAT_CONFIG}"
