#!/usr/bin/env bash
# Optional gcloud CLI equivalent to provision the CPU-only private GKE Standard cluster
# with Dataplane V2 and Rapid release channel (for GKE 1.36+ ClusterNetworkPolicy Preview).
set -euo pipefail

export PROJECT_ID="${PROJECT_ID:-$(gcloud config get-value project)}"
export REGION="${REGION:-us-west4}"
export ZONE="${ZONE:-us-west4-a}"
export NETWORK="${NETWORK:-cnp-demo-vpc}"
export SUBNET="${SUBNET:-cnp-main-subnet}"
export CLUSTER_NAME="${CLUSTER_NAME:-cnp-demo-cluster}"

gcloud compute networks create "${NETWORK}" \
  --project="${PROJECT_ID}" \
  --subnet-mode=custom \
  --mtu=8896

gcloud compute networks subnets create "${SUBNET}" \
  --project="${PROJECT_ID}" \
  --network="${NETWORK}" \
  --region="${REGION}" \
  --range="10.10.0.0/20" \
  --secondary-range="gke-pods=10.20.0.0/16,gke-services=10.30.0.0/20" \
  --enable-private-ip-google-access

gcloud compute routers create "${NETWORK}-router" \
  --project="${PROJECT_ID}" \
  --network="${NETWORK}" \
  --region="${REGION}"

gcloud compute routers nats create "${NETWORK}-nat" \
  --project="${PROJECT_ID}" \
  --router="${NETWORK}-router" \
  --region="${REGION}" \
  --auto-allocate-nat-external-ips \
  --nat-all-subnet-ip-ranges

gcloud compute firewall-rules create "${NETWORK}-allow-internal" \
  --project="${PROJECT_ID}" \
  --network="${NETWORK}" \
  --direction=INGRESS \
  --priority=1000 \
  --action=ALLOW \
  --rules=all \
  --source-ranges="10.10.0.0/20,10.20.0.0/16,10.30.0.0/20"

gcloud container clusters create "${CLUSTER_NAME}" \
  --project="${PROJECT_ID}" \
  --region="${REGION}" \
  --node-locations="${ZONE}" \
  --network="${NETWORK}" \
  --subnetwork="${SUBNET}" \
  --cluster-secondary-range-name="gke-pods" \
  --services-secondary-range-name="gke-services" \
  --enable-ip-alias \
  --enable-private-nodes \
  --master-ipv4-cidr="172.16.0.0/28" \
  --enable-dataplane-v2 \
  --enable-dataplane-v2-metrics \
  --enable-dataplane-v2-flow-observability \
  --release-channel="rapid" \
  --machine-type="e2-standard-4" \
  --num-nodes=1

gcloud container clusters get-credentials "${CLUSTER_NAME}" \
  --region="${REGION}" \
  --project="${PROJECT_ID}"
