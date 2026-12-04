#!/usr/bin/env bash
# Safe-by-default gcloud Organization Policy walkthrough.
# DRY-RUN ONLY when EXECUTE=0 (the default). Does not run gcloud auth login
# and does not modify any live organization, folder, or project.

set -euo pipefail

EXECUTE="${EXECUTE:-0}"
PROJECT_ID="${PROJECT_ID:-example-lab-project-001}"
FOLDER_ID="${FOLDER_ID:-000000000000}"

run_cmd() {
  echo "+ $*"
  if [[ "${EXECUTE}" == "1" ]]; then
    "$@"
  else
    echo "  [DRY-RUN] Skipped because EXECUTE=0"
  fi
}

echo "=== 1. List organization policies set on a sandbox project ==="
run_cmd gcloud org-policies list --project="${PROJECT_ID}"

echo ""
echo "=== 2. Describe a specific constraint (local vs effective) ==="
run_cmd gcloud org-policies describe compute.vmExternalIpAccess --project="${PROJECT_ID}"
run_cmd gcloud org-policies describe compute.vmExternalIpAccess --project="${PROJECT_ID}" --effective

echo ""
echo "=== 3. Describe a folder-level policy (optional) ==="
run_cmd gcloud org-policies describe compute.restrictVpcPeering --folder="${FOLDER_ID}" --effective

echo ""
echo "=== 4. Sample dry-run YAML payload (printed only) ==="
cat <<EOF
name: projects/${PROJECT_ID}/policies/compute.managed.restrictProtocolForwardingCreationForTypes
dryRunSpec:
  rules:
    - enforce: true
      parameters:
        allowedTypes:
          - INTERNAL
EOF

echo ""
echo "=== 5. Apply only the dry_run_spec using --update-mask ==="
run_cmd gcloud org-policies set-policy ./dry-run-policy.yaml --update-mask=policy.dry_run_spec

echo ""
echo "=== 6. Query Cloud Audit Logs for Organization Policy changes ==="
echo 'Logs Explorer filter: protoPayload.serviceName="orgpolicy.googleapis.com"'
