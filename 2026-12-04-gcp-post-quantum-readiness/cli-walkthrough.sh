#!/usr/bin/env bash
# ==============================================================================
# GCP Post-Quantum Readiness CLI Walkthrough (SAFE DRY-RUN BY DEFAULT)
# ==============================================================================
# Default EXECUTE=0 prints commands without creating or changing any GCP
# resources. Set EXECUTE=1 ONLY in your own sandbox project after setting
# PROJECT_ID, REGION, and LB_HOST.
# ==============================================================================
set -euo pipefail

EXECUTE="${EXECUTE:-0}"
PROJECT_ID="${PROJECT_ID:-your-gcp-project-id}"
REGION="${REGION:-us-central1}"
KEYRING="${KEYRING:-pqc-lab-keyring}"
SSL_POLICY="${SSL_POLICY:-pqc-lab-tls13-restricted}"
LB_HOST="${LB_HOST:-pqc-demo.example.com}"

run() {
  if [[ "$EXECUTE" == "1" ]]; then
    echo "+ $*"
    "$@"
  else
    echo "[DRY-RUN] $*"
  fi
}

echo "=== Mode: EXECUTE=${EXECUTE} (0 = dry-run, 1 = live execution) ==="

echo ""
echo "=== 1. Inventory: List PQC vs Classical Asymmetric Cloud KMS Keys ==="
run gcloud asset list \
  --project="${PROJECT_ID}" \
  --asset-types="cloudkms.googleapis.com/CryptoKey" \
  --content-type="resource" \
  --filter='(resource.data.purpose = "ASYMMETRIC_SIGN" OR resource.data.purpose = "ASYMMETRIC_DECRYPT" OR resource.data.purpose = "KEY_ENCAPSULATION") AND (resource.data.versionTemplate.algorithm:PQ_SIGN* OR resource.data.versionTemplate.algorithm:ML_KEM* OR resource.data.versionTemplate.algorithm = "KEM_XWING")' \
  --format='table(name.segment(-3):label=KEY_RING, name.segment(-1):label=CRYPTO_KEY, resource.data.purpose:label=PURPOSE, resource.data.versionTemplate.algorithm:label=ALGORITHM)'

run gcloud asset list \
  --project="${PROJECT_ID}" \
  --asset-types="cloudkms.googleapis.com/CryptoKey" \
  --content-type="resource" \
  --filter='(resource.data.purpose = "ASYMMETRIC_SIGN" OR resource.data.purpose = "ASYMMETRIC_DECRYPT" OR resource.data.purpose = "KEY_ENCAPSULATION") AND NOT (resource.data.versionTemplate.algorithm:PQ_SIGN* OR resource.data.versionTemplate.algorithm:ML_KEM* OR resource.data.versionTemplate.algorithm = "KEM_XWING")' \
  --format='table(name.segment(-3):label=KEY_RING, name.segment(-1):label=CRYPTO_KEY, resource.data.purpose:label=PURPOSE, resource.data.versionTemplate.algorithm:label=ALGORITHM)'

echo ""
echo "=== 2. Cloud KMS: Create Key Ring, PQC Signing Key (GA), and KEM Key (GA) ==="
run gcloud kms keyrings create "${KEYRING}" \
  --project="${PROJECT_ID}" \
  --location="${REGION}"

run gcloud kms keys create pqc-sign-ml-dsa-65 \
  --project="${PROJECT_ID}" \
  --location="${REGION}" \
  --keyring="${KEYRING}" \
  --purpose="asymmetric-signing" \
  --default-algorithm="pq-sign-ml-dsa-65" \
  --protection-level="software"

run gcloud kms keys create pqc-kem-xwing \
  --project="${PROJECT_ID}" \
  --location="${REGION}" \
  --keyring="${KEYRING}" \
  --purpose="key-encapsulation" \
  --default-algorithm="kem-xwing" \
  --protection-level="software"

echo ""
echo "=== 3. Cloud KMS: Quantum-Safe Key Import with HPKE (Preview, SOFTWARE) ==="
run gcloud kms keys create pqc-import-target \
  --project="${PROJECT_ID}" \
  --location="${REGION}" \
  --keyring="${KEYRING}" \
  --purpose="encryption" \
  --protection-level="software" \
  --skip-initial-version-creation \
  --import-only

run gcloud kms import-jobs create pqc-hpke-import-job \
  --project="${PROJECT_ID}" \
  --location="${REGION}" \
  --keyring="${KEYRING}" \
  --import-method="hpke-kem-xwing-hkdf-sha256-aes-256-gcm" \
  --protection-level="software"

echo ""
echo "=== 4. Data in Transit: TLS 1.3 SSL Policy (RESTRICTED Profile) & Org Policy ==="
run gcloud compute ssl-policies create "${SSL_POLICY}" \
  --project="${PROJECT_ID}" \
  --profile="RESTRICTED" \
  --min-tls-version="1.3"

run gcloud compute ssl-policies describe "${SSL_POLICY}" \
  --project="${PROJECT_ID}"

run gcloud org-policies describe gcp.restrictTLSVersion \
  --project="${PROJECT_ID}" \
  --effective

echo ""
echo "=== 5. Validate Hybrid Key Exchange (X25519MLKEM768) End to End ==="
echo "# Requires OpenSSL 3.5+ (or BoringSSL/Chrome) supporting TLS 1.3 + X25519MLKEM768:"
run openssl s_client -connect "${LB_HOST}:443" -servername "${LB_HOST}" -tls1_3 -groups X25519MLKEM768 -brief

echo ""
echo "=== 6. Cleanup / Teardown Commands ==="
echo "# Note: Cloud KMS key rings cannot be deleted; destroy key versions to stop billing."
run gcloud compute ssl-policies delete "${SSL_POLICY}" --project="${PROJECT_ID}" --quiet
run gcloud kms keys versions destroy 1 \
  --project="${PROJECT_ID}" \
  --location="${REGION}" \
  --keyring="${KEYRING}" \
  --key="pqc-sign-ml-dsa-65"
run gcloud kms keys versions destroy 1 \
  --project="${PROJECT_ID}" \
  --location="${REGION}" \
  --keyring="${KEYRING}" \
  --key="pqc-kem-xwing"
