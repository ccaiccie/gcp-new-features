#!/usr/bin/env bash
# Reference gcloud workflow for Cloud NGFW TLS inspection.
# COST WARNING: CA Service pools, Cloud NGFW firewall endpoints ($1.75/hr each),
# and Layer 7 data processing ($0.0193/GiB) bill until deleted.
# Read every command before running it in your own sandbox project.

set -euo pipefail

PROJECT_ID="your-sandbox-project-id"
ORG_ID="123456789012"
REGION="us-central1"
ZONE="us-central1-a"
PREFIX="ngfw-tls-lab"

echo "1) Enable required APIs"
cat <<EOF
gcloud services enable privateca.googleapis.com \
  certificatemanager.googleapis.com \
  networksecurity.googleapis.com \
  compute.googleapis.com \
  --project="${PROJECT_ID}"
EOF

echo "2) Create Network Security service identity and grant CA pool requester role"
cat <<EOF
gcloud beta services identity create \
  --service=networksecurity.googleapis.com \
  --project="${PROJECT_ID}"

PROJECT_NUMBER=\$(gcloud projects describe "${PROJECT_ID}" --format="value(projectNumber)")

gcloud privateca pools create "${PREFIX}-ca-pool" \
  --location="${REGION}" \
  --tier=devops \
  --project="${PROJECT_ID}"

gcloud privateca roots create "${PREFIX}-root-ca" \
  --pool="${PREFIX}-ca-pool" \
  --location="${REGION}" \
  --subject="CN=Example Lab NGFW Root CA, O=Example Lab Network" \
  --max-chain-length=1 \
  --auto-enable \
  --project="${PROJECT_ID}"

gcloud privateca pools add-iam-policy-binding "${PREFIX}-ca-pool" \
  --location="${REGION}" \
  --member="serviceAccount:service-\${PROJECT_NUMBER}@gcp-sa-networksecurity.iam.gserviceaccount.com" \
  --role="roles/privateca.certificateRequester" \
  --project="${PROJECT_ID}"
EOF

echo "3) Import TLS inspection policy (YAML)"
cat <<EOF
cat > tls-inspection-policy.yaml <<YAML
name: projects/${PROJECT_ID}/locations/${REGION}/tlsInspectionPolicies/${PREFIX}-tls-policy
caPool: projects/${PROJECT_ID}/locations/${REGION}/caPools/${PREFIX}-ca-pool
minTlsVersion: TLS_1_2
tlsFeatureProfile: PROFILE_MODERN
excludePublicCaSet: false
YAML

gcloud network-security tls-inspection-policies import "${PREFIX}-tls-policy" \
  --source=tls-inspection-policy.yaml \
  --location="${REGION}" \
  --project="${PROJECT_ID}"
EOF

echo "4) Create firewall endpoint, association, and rule with --tls-inspect"
cat <<EOF
gcloud network-security firewall-endpoints create "${PREFIX}-endpoint" \
  --organization="${ORG_ID}" \
  --zone="${ZONE}" \
  --billing-project="${PROJECT_ID}"

gcloud network-security firewall-endpoint-associations create "${PREFIX}-assoc" \
  --endpoint="organizations/${ORG_ID}/locations/${ZONE}/firewallEndpoints/${PREFIX}-endpoint" \
  --network="projects/${PROJECT_ID}/global/networks/${PREFIX}-vpc" \
  --zone="${ZONE}" \
  --tls-inspection-policy="projects/${PROJECT_ID}/locations/${REGION}/tlsInspectionPolicies/${PREFIX}-tls-policy" \
  --project="${PROJECT_ID}"

gcloud compute network-firewall-policies rules create 1000 \
  --firewall-policy="${PREFIX}-nfp" \
  --global-firewall-policy \
  --direction=EGRESS \
  --action=apply_security_profile_group \
  --security-profile-group="//networksecurity.googleapis.com/organizations/${ORG_ID}/locations/global/securityProfileGroups/${PREFIX}-spg" \
  --dest-ip-ranges=0.0.0.0/0 \
  --layer4-configs=tcp:443 \
  --tls-inspect \
  --enable-logging \
  --project="${PROJECT_ID}"
EOF

echo "5) Teardown order (delete dependent resources first to stop all billing)"
cat <<EOF
gcloud compute network-firewall-policies rules delete 1000 --firewall-policy="${PREFIX}-nfp" --global-firewall-policy --project="${PROJECT_ID}"
gcloud network-security firewall-endpoint-associations delete "${PREFIX}-assoc" --zone="${ZONE}" --project="${PROJECT_ID}"
gcloud network-security firewall-endpoints delete "${PREFIX}-endpoint" --organization="${ORG_ID}" --zone="${ZONE}"
gcloud network-security tls-inspection-policies delete "${PREFIX}-tls-policy" --location="${REGION}" --project="${PROJECT_ID}"
gcloud privateca roots disable "${PREFIX}-root-ca" --pool="${PREFIX}-ca-pool" --location="${REGION}" --project="${PROJECT_ID}"
gcloud privateca roots delete "${PREFIX}-root-ca" --pool="${PREFIX}-ca-pool" --location="${REGION}" --skip-grace-period --ignore-active-certificates --project="${PROJECT_ID}"
gcloud privateca pools delete "${PREFIX}-ca-pool" --location="${REGION}" --project="${PROJECT_ID}"
EOF
