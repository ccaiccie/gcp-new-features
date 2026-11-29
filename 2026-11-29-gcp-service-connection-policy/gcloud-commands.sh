#!/usr/bin/env bash
# Reference gcloud CLI commands for Google Cloud Service Connection Policies.
# Review every variable before running. Do NOT run blindly against production.

set -euo pipefail

PROJECT_ID="your-gcp-project-id"
REGION="us-central1"
NETWORK="consumer-scp-vpc"
SUBNET="psc-endpoint-alloc-subnet"
SUBNET_CIDR="10.42.10.0/24"
POLICY_NAME="cloud-sql-scp-us-central1"
SERVICE_CLASS="google-cloud-sql"
CONNECTION_LIMIT="5"

echo "=== Step 1: Enable required APIs ==="
# gcloud services enable \
#   compute.googleapis.com \
#   networkconnectivity.googleapis.com \
#   serviceconsumermanagement.googleapis.com \
#   --project="${PROJECT_ID}"

echo "=== Step 2: Create consumer VPC and dedicated regular subnet ==="
# gcloud compute networks create "${NETWORK}" \
#   --project="${PROJECT_ID}" \
#   --subnet-mode=custom
#
# gcloud compute networks subnets create "${SUBNET}" \
#   --project="${PROJECT_ID}" \
#   --network="${NETWORK}" \
#   --region="${REGION}" \
#   --range="${SUBNET_CIDR}"

echo "=== Step 3: Create Service Connection Policy ==="
# gcloud network-connectivity service-connection-policies create "${POLICY_NAME}" \
#   --project="${PROJECT_ID}" \
#   --network="${NETWORK}" \
#   --region="${REGION}" \
#   --service-class="${SERVICE_CLASS}" \
#   --subnets="https://www.googleapis.com/compute/v1/projects/${PROJECT_ID}/regions/${REGION}/subnetworks/${SUBNET}" \
#   --psc-connection-limit="${CONNECTION_LIMIT}" \
#   --description="Authorizes ${SERVICE_CLASS} to automate PSC endpoints in ${NETWORK}"

echo "=== Step 4: Verify (list and describe policy) ==="
# gcloud network-connectivity service-connection-policies list \
#   --project="${PROJECT_ID}" \
#   --region="${REGION}"
#
# gcloud network-connectivity service-connection-policies describe "${POLICY_NAME}" \
#   --project="${PROJECT_ID}" \
#   --region="${REGION}"

echo "=== Step 5: Optional update (subnets, limit, or service instance scope only) ==="
# gcloud network-connectivity service-connection-policies update "${POLICY_NAME}" \
#   --project="${PROJECT_ID}" \
#   --region="${REGION}" \
#   --subnets="https://www.googleapis.com/compute/v1/projects/${PROJECT_ID}/regions/${REGION}/subnetworks/${SUBNET}" \
#   --psc-connection-limit="10"

echo "=== Step 6: Tear-down (decommission managed service instances FIRST!) ==="
# Note: Policy deletion is blocked while active PSC connections exist.
# 1. Decommission connectivity on all associated managed service instances first.
# 2. Delete the policy:
# gcloud network-connectivity service-connection-policies delete "${POLICY_NAME}" \
#   --project="${PROJECT_ID}" \
#   --region="${REGION}"
#
# 3. Delete subnet and VPC:
# gcloud compute networks subnets delete "${SUBNET}" \
#   --project="${PROJECT_ID}" \
#   --region="${REGION}"
#
# gcloud compute networks delete "${NETWORK}" \
#   --project="${PROJECT_ID}"
