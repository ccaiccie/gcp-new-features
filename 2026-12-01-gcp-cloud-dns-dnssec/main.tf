# Safe-by-default Cloud DNS DNSSEC lab.
# All enable_* flags default to false so terraform apply creates zero billable resources
# unless you explicitly opt in. Never run this against a production domain or registrar.

resource "google_dns_managed_zone" "lab_public_zone" {
  count       = var.enable_public_zone ? 1 : 0
  name        = var.zone_name
  dns_name    = var.dns_name
  description = "Safe-by-default Cloud DNS DNSSEC lab public zone"
  visibility  = "public"

  dnssec_config {
    state         = var.enable_dnssec ? var.dnssec_state : "off"
    non_existence = var.non_existence

    dynamic "default_key_specs" {
      for_each = var.enable_dnssec && var.enable_custom_key_specs ? [
        {
          key_type   = "keySigning"
          algorithm  = var.ksk_algorithm
          key_length = var.ksk_key_length
        },
        {
          key_type   = "zoneSigning"
          algorithm  = var.zsk_algorithm
          key_length = var.zsk_key_length
        }
      ] : []

      content {
        key_type   = default_key_specs.value.key_type
        algorithm  = default_key_specs.value.algorithm
        key_length = default_key_specs.value.key_length
      }
    }
  }
}

resource "google_dns_record_set" "sample_a" {
  count        = var.enable_public_zone && var.enable_sample_records ? 1 : 0
  name         = "www.${google_dns_managed_zone.lab_public_zone[0].dns_name}"
  managed_zone = google_dns_managed_zone.lab_public_zone[0].name
  type         = "A"
  ttl          = var.sample_record_ttl
  rrdatas      = ["203.0.113.10"] # RFC 5737 TEST-NET-3 documentation IP
}

resource "google_dns_record_set" "sample_caa" {
  count        = var.enable_public_zone && var.enable_sample_records ? 1 : 0
  name         = google_dns_managed_zone.lab_public_zone[0].dns_name
  managed_zone = google_dns_managed_zone.lab_public_zone[0].name
  type         = "CAA"
  ttl          = var.sample_record_ttl
  rrdatas      = ["0 issue \"pki.goog\""]
}

resource "google_dns_managed_zone" "delegated_subdomain" {
  count       = var.enable_delegated_subdomain_zone ? 1 : 0
  name        = var.subdomain_zone_name
  dns_name    = var.subdomain_dns_name
  description = "Optional delegated subdomain zone for DNSSEC DS/NS lab practice"
  visibility  = "public"

  dnssec_config {
    state         = var.enable_dnssec ? var.dnssec_state : "off"
    non_existence = var.non_existence
  }
}
