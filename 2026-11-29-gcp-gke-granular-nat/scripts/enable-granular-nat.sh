#!/usr/bin/env bash
set -euo pipefail

# Enable GKE Granular NAT (Preview) on an existing cluster created by Terraform.
# WARNING (Preview): Enabling Granular NAT on an existing cluster recreates all
# node pools in the cluster and can disrupt running workloads.

: "${CLUSTER_NAME:=gnat-lab-cluster}"
: "${LOCATION:=us-central1-a}"
: "${LOCATION_FLAG:=--zone}"

echo "Step 1/3: Ensure networking suite is STANDARD..."
gcloud container clusters update "${CLUSTER_NAME}" \
  "${LOCATION_FLAG}=${LOCATION}" \
  --network-suite=STANDARD

echo "Step 2/3: Enable GKE Granular NAT (Preview)..."
gcloud container clusters update "${CLUSTER_NAME}" \
  "${LOCATION_FLAG}=${LOCATION}" \
  --enable-granular-nat

echo "Step 3/3: Fetch cluster credentials for kubectl..."
gcloud container clusters get-credentials "${CLUSTER_NAME}" \
  "${LOCATION_FLAG}=${LOCATION}"

echo "Done. You can now apply manifests/namespaces.yaml, cloud-nat-public.yaml, and traffic-selectors-public.yaml."
