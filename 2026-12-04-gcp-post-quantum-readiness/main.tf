locals {
  create_kms_keyring = var.enable_kms_pqc_sign || var.enable_kem_key || var.enable_quantum_safe_import
  create_ssl_policy  = var.enable_ssl_policy || var.enable_load_balancer
}

# ===========================================================================
# 1. Cloud KMS Key Ring (created only when at least one KMS opt-in flag is true)
# ===========================================================================
resource "google_kms_key_ring" "pqc" {
  count    = local.create_kms_keyring ? 1 : 0
  name     = "${var.name_prefix}-keyring"
  location = var.region
}

# ===========================================================================
# 2. Cloud KMS PQC Digital Signature Key (GA)
#    Official docs: https://docs.cloud.google.com/kms/docs/digital-signatures
# ===========================================================================
resource "google_kms_crypto_key" "pqc_sign" {
  count    = var.enable_kms_pqc_sign ? 1 : 0
  name     = "${var.name_prefix}-pqc-sign"
  key_ring = google_kms_key_ring.pqc[0].id
  purpose  = "ASYMMETRIC_SIGN"

  version_template {
    algorithm        = var.pqc_sign_algorithm
    protection_level = "SOFTWARE"
  }

  lifecycle {
    prevent_destroy = false
  }
}

# ===========================================================================
# 3. Cloud KMS Post-Quantum Key Encapsulation Key (GA)
#    Official docs: https://docs.cloud.google.com/kms/docs/key-encapsulation-mechanisms
# ===========================================================================
resource "google_kms_crypto_key" "pqc_kem" {
  count    = var.enable_kem_key ? 1 : 0
  name     = "${var.name_prefix}-pqc-kem"
  key_ring = google_kms_key_ring.pqc[0].id
  purpose  = "KEY_ENCAPSULATION"

  version_template {
    algorithm        = var.kem_algorithm
    protection_level = "SOFTWARE"
  }

  lifecycle {
    prevent_destroy = false
  }
}

# ===========================================================================
# 4. Cloud KMS Quantum-Safe Key Import with HPKE (Preview, SOFTWARE level)
#    Official docs: https://docs.cloud.google.com/kms/docs/quantum-safe-key-import
# ===========================================================================
resource "google_kms_crypto_key" "pqc_import_target" {
  count                         = var.enable_quantum_safe_import ? 1 : 0
  name                          = "${var.name_prefix}-import-target"
  key_ring                      = google_kms_key_ring.pqc[0].id
  purpose                       = "ENCRYPT_DECRYPT"
  import_only                   = true
  skip_initial_version_creation = true

  version_template {
    algorithm        = "GOOGLE_SYMMETRIC_ENCRYPTION"
    protection_level = "SOFTWARE"
  }

  lifecycle {
    prevent_destroy = false
  }
}

resource "google_kms_key_ring_import_job" "pqc_hpke_import" {
  count            = var.enable_quantum_safe_import ? 1 : 0
  key_ring         = google_kms_key_ring.pqc[0].id
  import_job_id    = "${var.name_prefix}-hpke-import-job"
  import_method    = var.quantum_safe_import_method
  protection_level = "SOFTWARE"
}

# ===========================================================================
# 5. Cloud Load Balancing SSL Policy (TLS 1.3 requires RESTRICTED profile)
#    Official docs: https://docs.cloud.google.com/load-balancing/docs/ssl-policies-concepts
#    Post-quantum X25519MLKEM768 is enabled by default since October 2026.
# ===========================================================================
resource "google_compute_ssl_policy" "tls13_restricted" {
  count           = local.create_ssl_policy ? 1 : 0
  name            = "${var.name_prefix}-tls13-restricted"
  description     = "Enforce TLS 1.3 with RESTRICTED profile (post-quantum X25519MLKEM768 enabled by default)."
  profile         = "RESTRICTED"
  min_tls_version = "TLS_1_3"
}

# ===========================================================================
# 6. Organization Policy: gcp.restrictTLSVersion (Google Cloud FQDNs)
#    Official docs: https://docs.cloud.google.com/docs/security/compliance/restrict-tls-versions
#    Uses a deny list for TLS_VERSION_1 and TLS_VERSION_1_1 (also blocks 3DES).
# ===========================================================================
resource "google_org_policy_policy" "restrict_tls_version" {
  count  = var.enable_org_policy ? 1 : 0
  name   = "${var.org_policy_parent}/policies/gcp.restrictTLSVersion"
  parent = var.org_policy_parent

  spec {
    rules {
      values {
        denied_values = [
          "TLS_VERSION_1",
          "TLS_VERSION_1_1",
        ]
      }
    }
  }
}

# ===========================================================================
# 7. Optional Global External Application Load Balancer Frontend
#    For validating hybrid X25519MLKEM768 end to end with TLS 1.3.
#    Official docs: https://docs.cloud.google.com/load-balancing/docs/post-quantum-tls
# ===========================================================================
resource "google_compute_global_address" "pqc_lb_ip" {
  count = var.enable_load_balancer ? 1 : 0
  name  = "${var.name_prefix}-lb-ip"
}

resource "google_compute_managed_ssl_certificate" "pqc_lb_cert" {
  count = var.enable_load_balancer ? 1 : 0
  name  = "${var.name_prefix}-lb-cert"

  managed {
    domains = [var.lb_domain]
  }
}

resource "google_compute_url_map" "pqc_lb_url_map" {
  count = var.enable_load_balancer ? 1 : 0
  name  = "${var.name_prefix}-lb-url-map"

  default_url_redirect {
    https_redirect         = true
    strip_query            = false
    redirect_response_code = "MOVED_PERMANENTLY_DEFAULT"
  }
}

resource "google_compute_target_https_proxy" "pqc_lb_proxy" {
  count            = var.enable_load_balancer ? 1 : 0
  name             = "${var.name_prefix}-lb-https-proxy"
  url_map          = google_compute_url_map.pqc_lb_url_map[0].id
  ssl_certificates = [google_compute_managed_ssl_certificate.pqc_lb_cert[0].id]
  ssl_policy       = google_compute_ssl_policy.tls13_restricted[0].id
}

resource "google_compute_global_forwarding_rule" "pqc_lb_forwarding" {
  count                 = var.enable_load_balancer ? 1 : 0
  name                  = "${var.name_prefix}-lb-https-fwd"
  load_balancing_scheme = "EXTERNAL_MANAGED"
  port_range            = "443"
  ip_protocol           = "TCP"
  ip_address            = google_compute_global_address.pqc_lb_ip[0].id
  target                = google_compute_target_https_proxy.pqc_lb_proxy[0].id
}
