#!/usr/bin/env bash
set -euo pipefail

echo "Deleting Kubernetes policies, workloads, and namespaces..."
kubectl delete -f manifests/06-bypass-attempt.yaml --ignore-not-found
kubectl delete -f manifests/05-admin-guardrails.yaml --ignore-not-found
kubectl delete -f manifests/04-app-networkpolicy.yaml --ignore-not-found
kubectl delete -f manifests/03-baseline-deny.yaml --ignore-not-found
kubectl delete -f manifests/00-network-logging.yaml --ignore-not-found
kubectl delete -f manifests/02-gemma4-tpu-vllm.yaml --ignore-not-found
kubectl delete -f manifests/02-gemma-cpu-mock.yaml --ignore-not-found
kubectl delete secret hf-secret -n gemma-llm --ignore-not-found
kubectl delete -f manifests/01-namespaces-clients.yaml --ignore-not-found

echo "Kubernetes objects removed. Now run 'terraform destroy' (or delete the gcloud resources) to stop all billing."
