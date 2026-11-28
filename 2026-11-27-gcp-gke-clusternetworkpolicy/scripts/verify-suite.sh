#!/usr/bin/env bash
set -e

echo "========================================================"
echo " RUNNING MULTI-TIER POLICY VERIFICATION SUITE"
echo "========================================================"

# Test 1: Ingress Authorized Client -> Gemma Serving (Allowed by NetworkPolicy)
echo -e "\n[1/5] Testing Authorized Client -> Gemma Serving..."
if kubectl exec -n client-ns deploy/rag-agent-client -- \
  curl -s --connect-timeout 3 -X POST \
  http://gemma-service.gemma-llm.svc.cluster.local:8000/v1/chat/completions \
  -H "Content-Type: application/json" \
  -d '{"model":"google/gemma-4-E2B-it","messages":[{"role":"user","content":"Explain zero trust in one short sentence."}],"max_tokens":40}' > /dev/null; then
  echo " RESULT: FORWARDED (Allowed by Developer NetworkPolicy)"
else
  echo " RESULT: FAILED"
fi

# Test 2: Ingress Rogue Client -> Gemma Serving (Blocked by Baseline Tier)
echo -e "\n[2/5] Testing Unauthorized Rogue Tenant -> Gemma Serving..."
if kubectl exec -n untrusted-tenant deploy/rogue-client -- \
  curl -s --connect-timeout 3 -X POST \
  http://gemma-service.gemma-llm.svc.cluster.local:8000/v1/chat/completions \
  -H "Content-Type: application/json" \
  -d '{"model":"google/gemma-4-E2B-it","messages":[{"role":"user","content":"Explain zero trust in one short sentence."}],"max_tokens":40}' > /dev/null; then
  echo " RESULT: UNEXPECTED ALLOW"
else
  echo " RESULT: DROPPED (Blocked by Baseline Tier)"
fi

# Test 3: Egress Gemma -> Metadata Server (Blocked by Admin Tier)
echo -e "\n[3/5] Testing Metadata access from Gemma serving pod (gemma-llm)..."
kubectl exec -n gemma-llm deploy/gemma-serving -- \
  curl --connect-timeout 3 -s -w "\nHTTP Code: %{http_code}\n" -H "Metadata-Flavor: Google" \
  http://169.254.169.254/computeMetadata/v1/instance/zone || echo " RESULT: Connection Timed Out (Blocked by Admin Tier)"

# Test 4: Egress Authorized Client -> Metadata Server (Blocked by Admin Tier)
echo -e "\n[4/5] Testing Metadata access from authorized client (client-ns)..."
kubectl exec -n client-ns deploy/rag-agent-client -- \
  curl --connect-timeout 3 -s -w "\nHTTP Code: %{http_code}\n" -H "Metadata-Flavor: Google" \
  http://169.254.169.254/computeMetadata/v1/instance/zone || echo " RESULT: Connection Timed Out (Blocked by Admin Tier)"

# Test 5: Egress Rogue Client -> Metadata Server (Blocked by Admin Tier)
echo -e "\n[5/5] Testing Metadata access from rogue client (untrusted-tenant)..."
kubectl exec -n untrusted-tenant deploy/rogue-client -- \
  curl --connect-timeout 3 -s -w "\nHTTP Code: %{http_code}\n" -H "Metadata-Flavor: Google" \
  http://169.254.169.254/computeMetadata/v1/instance/zone || echo " RESULT: Connection Timed Out (Blocked by Admin Tier)"

echo -e "\n========================================================"
echo " FETCHING AUDIT TRAIL FROM CLOUD LOGGING"
echo "========================================================"
echo "Waiting 12 seconds for telemetry ingestion..."
sleep 12

echo -e "\n1. Validating Baseline Tier (Rogue Client Block):"
gcloud logging read '
  resource.type="k8s_node"
  logName=~"logs/policy-action"
  jsonPayload.disposition="deny"
  jsonPayload.src.namespace="untrusted-tenant"
  jsonPayload.dest.namespace="gemma-llm"
' --limit=1 --format="table(
  timestamp.date('%H:%M:%S', tz=LOCAL):label=TIME,
  jsonPayload.src.namespace:label=SRC_NS,
  jsonPayload.dest.namespace:label=DEST_NS,
  jsonPayload.policies[0].name:label=BLOCKED_BY_POLICY
)"

echo -e "\n2. Validating Admin Tier (Metadata Block across all namespaces):"
gcloud logging read '
  resource.type="k8s_node"
  logName=~"logs/policy-action"
  jsonPayload.disposition="deny"
  jsonPayload.connection.dest_ip="169.254.169.254"
' --limit=3 --format="table(
  timestamp.date('%H:%M:%S', tz=LOCAL):label=TIME,
  jsonPayload.src.namespace:label=SRC_NS,
  jsonPayload.connection.dest_ip:label=DEST_IP,
  jsonPayload.policies[0].name:label=BLOCKED_BY_POLICY
)"
