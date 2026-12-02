# Safe-by-default Google Cloud SSL Policies lab.
# Every enable_* flag defaults to false so `terraform apply` creates zero resources
# unless you explicitly opt in. No load balancers, target proxies, SSL certificates,
# or forwarding rules are defined in this configuration.

resource "google_compute_ssl_policy" "global_restricted" {
  count           = var.enable_global_restricted_policy ? 1 : 0
  name            = "${var.name_prefix}-global-restricted-tls12"
  description     = "Global SSL policy using RESTRICTED profile with minimum TLS 1.2"
  profile         = "RESTRICTED"
  min_tls_version = "TLS_1_2"
}

resource "google_compute_ssl_policy" "global_tls13" {
  count           = var.enable_global_tls13_policy ? 1 : 0
  name            = "${var.name_prefix}-global-restricted-tls13"
  description     = "Global SSL policy using RESTRICTED profile with minimum TLS 1.3 (RESTRICTED is required for TLS 1.3)"
  profile         = "RESTRICTED"
  min_tls_version = "TLS_1_3"
}

resource "google_compute_ssl_policy" "global_fips" {
  count           = var.enable_global_fips_policy ? 1 : 0
  name            = "${var.name_prefix}-global-fips-202205"
  description     = "Global SSL policy using FIPS_202205 profile (requires minimum TLS 1.2)"
  profile         = "FIPS_202205"
  min_tls_version = "TLS_1_2"
}

resource "google_compute_region_ssl_policy" "regional_modern" {
  count           = var.enable_regional_modern_policy ? 1 : 0
  name            = "${var.name_prefix}-regional-modern-tls12"
  region          = var.region
  description     = "Regional SSL policy using MODERN profile with minimum TLS 1.2"
  profile         = "MODERN"
  min_tls_version = "TLS_1_2"
}

resource "google_compute_ssl_policy" "global_custom" {
  count           = var.enable_global_custom_policy ? 1 : 0
  name            = "${var.name_prefix}-global-custom-tls12"
  description     = "Global SSL policy using CUSTOM profile with selected ECDHE AES-GCM cipher suites"
  profile         = "CUSTOM"
  min_tls_version = "TLS_1_2"
  custom_features = [
    "TLS_ECDHE_ECDSA_WITH_AES_128_GCM_SHA256",
    "TLS_ECDHE_RSA_WITH_AES_128_GCM_SHA256",
    "TLS_ECDHE_ECDSA_WITH_AES_256_GCM_SHA384",
    "TLS_ECDHE_RSA_WITH_AES_256_GCM_SHA384",
  ]
}
