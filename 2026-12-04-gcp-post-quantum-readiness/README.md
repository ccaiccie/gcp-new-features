# GCP Post-Quantum Readiness: CBOM, Cloud KMS, and Safe Lab

Safe-by-default Terraform and `gcloud` lab companion for the **Google Cloud Post-Quantum Cryptography (PQC) Readiness Playbook** from the Office of the CISO.

## Cost and Safety Warning

- **Zero billable resources by default:** Every `enable_*` variable in `variables.tf` defaults to `false`. Running `terraform apply` without overrides creates **0 resources** and incurs **$0** cost.
- **Dry-run CLI by default:** `cli-walkthrough.sh` defaults to `EXECUTE=0` and prints commands without modifying any project.
- **Preview feature notice:** Cloud KMS **Quantum-Safe Key Import (HPKE)** is currently in **Preview** (for `SOFTWARE` protection-level keys) per official Google Cloud documentation.
- **Cloud KMS note:** Key rings in Cloud KMS cannot be deleted once created; destroy key versions when cleaning up so active key version billing stops.

## What This Lab Covers

1. **Inventory (CBOM):** Query classical versus post-quantum asymmetric Cloud KMS keys using Cloud Asset Inventory (`gcloud asset list`), complementing the Cloud KMS **Asymmetric PQC Insights** dashboard (GA).
2. **Cloud KMS PQC Keys (GA):**
   - Digital signatures (`ASYMMETRIC_SIGN`): `PQ_SIGN_ML_DSA_44`, `PQ_SIGN_ML_DSA_65`, `PQ_SIGN_ML_DSA_87`, `PQ_SIGN_SLH_DSA_SHA2_128S` (and documented external-μ / pre-hash variants).
   - Key encapsulation (`KEY_ENCAPSULATION`): `KEM_XWING` (recommended hybrid ML-KEM-768 + X25519), `ML_KEM_768`, and `ML_KEM_1024`.
3. **Quantum-Safe Key Import with HPKE (Preview):** Creates an empty `import_only` software key and an HPKE import job (`HPKE_KEM_XWING_HKDF_SHA256_AES_256_GCM`, `HPKE_KEM_ML_KEM_768_HKDF_SHA256_AES_256_GCM`, or `HPKE_KEM_ML_KEM_1024_HKDF_SHA256_AES_256_GCM`).
4. **Data-in-Transit Controls:**
   - Organization Policy `constraints/gcp.restrictTLSVersion` denying `TLS_VERSION_1` and `TLS_VERSION_1_1` on Google Cloud FQDNs (which also blocks 3DES cipher suites).
   - Cloud Load Balancing SSL Policy with `min_tls_version = "TLS_1_3"` and `profile = "RESTRICTED"` (required by official docs for TLS 1.3 minimum).
   - Optional Global External Application Load Balancer frontend to validate hybrid `X25519MLKEM768` end to end (enabled by default since October 2026 on supported Google Cloud load balancers).

## Quick Start (Zero-Cost Validation)

```bash
terraform fmt -check
terraform init -backend=false
terraform validate
```

To inspect the dry-run CLI walkthrough without executing anything:

```bash
bash ./cli-walkthrough.sh
```

## Opt-In Deployment (Your Own Sandbox Project)

1. Copy `terraform.tfvars.example` to `terraform.tfvars` (git-ignored).
2. Set your `project_id`, `org_policy_parent`, and flip only the specific `enable_*` flags you want to test to `true`.
3. Run `terraform init`, `terraform plan`, and `terraform apply`.
4. Run `terraform destroy` when finished (and verify KMS key versions are scheduled for destruction).

## Official Sources

All guidance, algorithms, constraints, and launch stages in this lab come directly from these verified official Google Cloud and Google for Developers pages:

- [Moving to post-quantum cryptography: How enterprises can prepare now (Office of the CISO)](https://cloud.google.com/blog/products/identity-security/moving-to-post-quantum-cryptography-how-enterprises-can-prepare-now)
- [Google Cloud Post-Quantum Cryptography Hub](https://cloud.google.com/security/resources/post-quantum-cryptography)
- [PQC in Plaintext: Google Cloud's post-quantum cryptography roadmap](https://cloud.google.com/blog/products/identity-security/pqc-in-plaintext-google-clouds-post-quantum-cryptography-roadmap)
- [Announcing our 2029 PQC migration timeline](https://cloud.google.com/blog/products/identity-security/announcing-our-2029-pqc-migration-timeline)
- [Announcing quantum-safe key import in Cloud KMS](https://cloud.google.com/blog/products/identity-security/announcing-quantum-safe-key-import-in-cloud-kms)
- [Cloud Asset Inventory overview](https://docs.cloud.google.com/asset-inventory/docs/asset-inventory-overview)
- [View asymmetric post-quantum cryptography (PQC) insights](https://docs.cloud.google.com/kms/docs/view-pqc-insights)
- [Cloud KMS Key encapsulation mechanisms](https://docs.cloud.google.com/kms/docs/key-encapsulation-mechanisms)
- [Cloud KMS Quantum-safe key import (Preview)](https://docs.cloud.google.com/kms/docs/quantum-safe-key-import)
- [Cloud KMS Digital signatures](https://docs.cloud.google.com/kms/docs/digital-signatures)
- [Cloud KMS Key purposes and algorithms](https://docs.cloud.google.com/kms/docs/algorithms)
- [Cloud KMS Create a key](https://docs.cloud.google.com/kms/docs/create-key)
- [Cloud Load Balancing Post-quantum TLS](https://docs.cloud.google.com/load-balancing/docs/post-quantum-tls)
- [Cloud Load Balancing SSL policies overview](https://docs.cloud.google.com/load-balancing/docs/ssl-policies-concepts)
- [Cloud Load Balancing Use SSL policies](https://docs.cloud.google.com/load-balancing/docs/use-ssl-policies)
- [Restrict TLS versions (gcp.restrictTLSVersion)](https://docs.cloud.google.com/docs/security/compliance/restrict-tls-versions)
- [Manage Cloud Load Balancing resources using custom constraints](https://docs.cloud.google.com/load-balancing/docs/custom-constraints)
- [Organization policy constraints for Cloud Load Balancing](https://docs.cloud.google.com/load-balancing/docs/org-policy-constraints)
- [Tink Roadmap](https://developers.google.com/tink/roadmap)
- [Tink: I want to digitally sign data](https://developers.google.com/tink/digitally-sign-data)
- [Tink: Keysets](https://developers.google.com/tink/design/keysets)
