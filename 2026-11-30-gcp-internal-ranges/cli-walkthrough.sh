#!/usr/bin/env bash
# Safe-by-default gcloud CLI walkthrough for Google Cloud VPC Internal Ranges.
# By default, EXECUTE=0 prints the exact official commands without modifying your project.
# To actually run the commands against your own sandbox project:
#   PROJECT_ID="your-project-id" VPC_NAME="nt-ipam-vpc" EXECUTE=1 ./cli-walkthrough.sh

set -euo pipefail

PROJECT_ID="${PROJECT_ID:-your-gcp-project-id}"
VPC_NAME="${VPC_NAME:-nt-ipam-vpc}"
EXECUTE="${EXECUTE:-0}"

run_cmd() {
  echo ""
  echo "+ $*"
  if [ "$EXECUTE" = "1" ]; then
    "$@"
  else
    echo "  [DRY-RUN] Set EXECUTE=1 to run this command."
  fi
}

echo "=== Google Cloud Internal Ranges CLI Walkthrough ==="
echo "Project: ${PROJECT_ID} | VPC: ${VPC_NAME} | EXECUTE=${EXECUTE}"

# 1. Prerequisite: enable the Network Connectivity API
run_cmd gcloud services enable networkconnectivity.googleapis.com \
  --project="${PROJECT_ID}"

# 2. List existing internal ranges (read-only)
run_cmd gcloud network-connectivity internal-ranges list \
  --project="${PROJECT_ID}"

# 3. Create a specific-CIDR IPv4 internal range (FOR_VPC, FOR_SELF, immutable)
run_cmd gcloud network-connectivity internal-ranges create nt-ipam-specific-ipv4 \
  --project="${PROJECT_ID}" \
  --network="${VPC_NAME}" \
  --ip-cidr-range="10.20.0.0/20" \
  --usage="FOR_VPC" \
  --peering="FOR_SELF" \
  --immutable \
  --description="Specific IPv4 reservation for VPC subnets"

# 4. Create an automatically allocated IPv4 internal range with target and exclude CIDRs
#    If --target-cidr-range is omitted, official defaults are:
#      10.0.0.0/8 (custom-mode VPC) or 10.128.0.0/9 (auto-mode VPC).
run_cmd gcloud network-connectivity internal-ranges create nt-ipam-auto-ipv4 \
  --project="${PROJECT_ID}" \
  --network="${VPC_NAME}" \
  --prefix-length=24 \
  --target-cidr-range="10.30.0.0/16" \
  --exclude-cidr-ranges="10.30.0.0/24,10.30.1.0/24" \
  --usage="FOR_VPC" \
  --peering="FOR_SELF" \
  --description="Auto-allocated IPv4 range with excluded blocks"

# 5. Create an IPv6 internal range (official limits: EXTERNAL_TO_VPC, FOR_SELF, specific CIDR, no overlaps)
run_cmd gcloud network-connectivity internal-ranges create nt-ipam-external-ipv6 \
  --project="${PROJECT_ID}" \
  --network="${VPC_NAME}" \
  --ip-cidr-range="fd20:10:20::/48" \
  --usage="EXTERNAL_TO_VPC" \
  --peering="FOR_SELF" \
  --description="External IPv6 reservation"

# 6. Create an IPv4 internal range allowing route overlap
run_cmd gcloud network-connectivity internal-ranges create nt-ipam-overlap-ipv4 \
  --project="${PROJECT_ID}" \
  --network="${VPC_NAME}" \
  --ip-cidr-range="10.40.0.0/22" \
  --usage="FOR_VPC" \
  --peering="FOR_SELF" \
  --overlaps="OVERLAP_ROUTE_RANGE" \
  --description="IPv4 range allowing route overlap"

# 7. Describe an internal range and update its description (allowed even on immutable ranges)
run_cmd gcloud network-connectivity internal-ranges describe nt-ipam-specific-ipv4 \
  --project="${PROJECT_ID}"

run_cmd gcloud network-connectivity internal-ranges update nt-ipam-specific-ipv4 \
  --project="${PROJECT_ID}" \
  --description="Updated description (allowed on immutable ranges)"

# 8. Cleanup (tear down opt-in ranges when finished)
run_cmd gcloud network-connectivity internal-ranges delete nt-ipam-specific-ipv4 --project="${PROJECT_ID}" --quiet
run_cmd gcloud network-connectivity internal-ranges delete nt-ipam-auto-ipv4 --project="${PROJECT_ID}" --quiet
run_cmd gcloud network-connectivity internal-ranges delete nt-ipam-external-ipv6 --project="${PROJECT_ID}" --quiet
run_cmd gcloud network-connectivity internal-ranges delete nt-ipam-overlap-ipv4 --project="${PROJECT_ID}" --quiet
