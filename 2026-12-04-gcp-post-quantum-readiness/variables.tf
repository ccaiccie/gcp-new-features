variable "project_id" {
  description = "Google Cloud project ID for optional lab resources."
  type        = string
  default     = "example-pqc-readiness-lab"
}

variable "region" {
  description = "Google Cloud region for regional resources and Cloud KMS key ring."
  type        = string
  default     = "us-central1"
}

variable "name_prefix" {
  description = "Prefix for lab resource names."
  type        = string
  default     = "pqc-lab"
}

# ---------------------------------------------------------------------------
# Safe-by-default opt-in flags: ALL default to false so terraform apply
# creates ZERO billable resources unless you explicitly opt in.
# ---------------------------------------------------------------------------

variable "enable_kms_pqc_sign" {
  description = "Opt in to create a Cloud KMS PQC asymmetric signing key (ASYMMETRIC_SIGN)."
  type        = bool
  default     = false
}

variable "enable_kem_key" {
  description = "Opt in to create a Cloud KMS post-quantum key encapsulation key (KEY_ENCAPSULATION)."
  type        = bool
  default     = false
}

variable "enable_quantum_safe_import" {
  description = "Opt in to create an import-only software key and a Preview HPKE quantum-safe import job in Cloud KMS."
  type        = bool
  default     = false
}

variable "enable_ssl_policy" {
  description = "Opt in to create a Cloud Load Balancing SSL policy with RESTRICTED profile and TLS_1_3 minimum version."
  type        = bool
  default     = false
}

variable "enable_org_policy" {
  description = "Opt in to enforce constraints/gcp.restrictTLSVersion denying TLS_VERSION_1 and TLS_VERSION_1_1."
  type        = bool
  default     = false
}

variable "enable_load_balancer" {
  description = "Opt in to create a global external Application Load Balancer frontend attached to the TLS 1.3 SSL policy for X25519MLKEM768 validation."
  type        = bool
  default     = false
}

# ---------------------------------------------------------------------------
# Official Cloud KMS PQC algorithm selections
# ---------------------------------------------------------------------------

variable "pqc_sign_algorithm" {
  description = "Official Cloud KMS PQC signing algorithm (FIPS 204 ML-DSA or FIPS 205 SLH-DSA)."
  type        = string
  default     = "PQ_SIGN_ML_DSA_65"

  validation {
    condition = contains([
      "PQ_SIGN_ML_DSA_44",
      "PQ_SIGN_ML_DSA_44_EXTERNAL_MU",
      "PQ_SIGN_ML_DSA_65",
      "PQ_SIGN_ML_DSA_65_EXTERNAL_MU",
      "PQ_SIGN_ML_DSA_87",
      "PQ_SIGN_ML_DSA_87_EXTERNAL_MU",
      "PQ_SIGN_SLH_DSA_SHA2_128S",
      "PQ_SIGN_HASH_SLH_DSA_SHA2_128S_SHA256"
    ], var.pqc_sign_algorithm)
    error_message = "Must be an official Cloud KMS PQC signing algorithm from https://docs.cloud.google.com/kms/docs/algorithms."
  }
}

variable "kem_algorithm" {
  description = "Official Cloud KMS post-quantum KEM algorithm (FIPS 203 ML-KEM or X-Wing hybrid)."
  type        = string
  default     = "KEM_XWING"

  validation {
    condition = contains([
      "KEM_XWING",
      "ML_KEM_768",
      "ML_KEM_1024"
    ], var.kem_algorithm)
    error_message = "Must be one of KEM_XWING, ML_KEM_768, or ML_KEM_1024."
  }
}

variable "quantum_safe_import_method" {
  description = "Official Cloud KMS Preview HPKE quantum-safe import method (SOFTWARE protection level)."
  type        = string
  default     = "HPKE_KEM_XWING_HKDF_SHA256_AES_256_GCM"

  validation {
    condition = contains([
      "HPKE_KEM_XWING_HKDF_SHA256_AES_256_GCM",
      "HPKE_KEM_ML_KEM_768_HKDF_SHA256_AES_256_GCM",
      "HPKE_KEM_ML_KEM_1024_HKDF_SHA256_AES_256_GCM"
    ], var.quantum_safe_import_method)
    error_message = "Must be an official HPKE quantum-safe import method from https://docs.cloud.google.com/kms/docs/quantum-safe-key-import."
  }
}

# ---------------------------------------------------------------------------
# Organization Policy and Load Balancer parameters
# ---------------------------------------------------------------------------

variable "org_policy_parent" {
  description = "Parent resource for gcp.restrictTLSVersion (e.g., projects/YOUR_PROJECT_ID, folders/FOLDER_ID, or organizations/ORG_ID)."
  type        = string
  default     = "projects/example-pqc-readiness-lab"
}

variable "lb_domain" {
  description = "Domain name for the optional Google-managed SSL certificate when enable_load_balancer = true."
  type        = string
  default     = "pqc-demo.example.com"
}
