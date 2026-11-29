#!/usr/bin/env bash
set -euo pipefail

# Strict cleanup order required by official GKE Granular NAT documentation.
# WARNING: Do NOT disable --enable-granular-nat before deleting TrafficSelector
# and CloudNATGateway resources, or custom resources can get stuck in
# Terminating and leave orphaned Cloud NAT rules.

: "${CLUSTER_NAME:=gnat-lab-cluster}"
: "${LOCATION:=us-central1-a}"

echo "Step 1/5: Delete test Pods and namespaces..."
kubectl delete -f manifests/test-pods.yaml --ignore-not-found
kubectl delete -f manifests/namespaces.yaml --ignore-not-found

echo "Step 2/5: Delete user-created TrafficSelector resources by name (NEVER --all)..."
kubectl delete trafficselector ns-red-public-route --ignore-not-found
kubectl delete trafficselector ns-green-public-route --ignore-not-found

echo "Waiting for user-created TrafficSelectors to finish terminating..."
kubectl wait --for=delete trafficselector/ns-red-public-route --timeout=180s || true
kubectl wait --for=delete trafficselector/ns-green-public-route --timeout=180s || true

echo "Step 3/5: Delete CloudNATGateway resources..."
kubectl delete cloudnatgateway --all

echo "Waiting for CloudNATGateway to finish terminating..."
kubectl wait --for=delete cloudnatgateway/cloud-nat-public-managed --timeout=180s || true

echo "Step 4/5: Disable Granular NAT on the cluster..."
gcloud container clusters update "${CLUSTER_NAME}" \
  --location="${LOCATION}" \
  --no-enable-granular-nat

echo "Step 5/5: Now run 'terraform destroy' to remove the GKE cluster, static IPs, Cloud Router, and VPC."
