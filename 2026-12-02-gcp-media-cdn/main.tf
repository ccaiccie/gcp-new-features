locals {
  active_opt_in_count = (
    (var.enable_required_apis ? 1 : 0) +
    (var.enable_origin ? 1 : 0) +
    (var.enable_failover_origin ? 1 : 0) +
    (var.enable_keyset ? 1 : 0) +
    (var.enable_service ? 1 : 0)
  )
}

resource "google_project_service" "networkservices" {
  count              = var.enable_required_apis ? 1 : 0
  project            = var.project_id
  service            = "networkservices.googleapis.com"
  disable_on_destroy = false
}

resource "google_project_service" "certificatemanager" {
  count              = var.enable_required_apis ? 1 : 0
  project            = var.project_id
  service            = "certificatemanager.googleapis.com"
  disable_on_destroy = false
}

resource "google_network_services_edge_cache_origin" "failover" {
  count          = var.enable_origin && var.enable_failover_origin ? 1 : 0
  project        = var.project_id
  name           = var.failover_origin_name
  description    = "Optional failover origin for Media CDN lab"
  origin_address = var.failover_origin_address
  protocol       = "HTTP2"
  port           = 443
  max_attempts   = 2

  retry_conditions = [
    "CONNECT_FAILURE",
    "HTTP_5XX",
    "NOT_FOUND",
  ]

  timeout {
    connect_timeout      = "5s"
    max_attempts_timeout = "10s"
    response_timeout     = "6s"
  }
}

resource "google_network_services_edge_cache_origin" "primary" {
  count           = var.enable_origin ? 1 : 0
  project         = var.project_id
  name            = var.origin_name
  description     = "Primary origin for Media CDN lab"
  origin_address  = var.origin_address
  protocol        = "HTTP2"
  port            = 443
  max_attempts    = 2
  failover_origin = var.enable_failover_origin ? google_network_services_edge_cache_origin.failover[0].id : null

  retry_conditions = [
    "CONNECT_FAILURE",
    "HTTP_5XX",
    "NOT_FOUND",
  ]

  timeout {
    connect_timeout      = "5s"
    max_attempts_timeout = "10s"
    response_timeout     = "6s"
  }
}

resource "google_network_services_edge_cache_keyset" "media" {
  count       = var.enable_keyset ? 1 : 0
  project     = var.project_id
  name        = var.keyset_name
  description = "Optional Ed25519 keyset for signed requests (up to 3 public + 3 shared validation keys)"

  public_key {
    id    = var.public_key_id
    value = var.public_key_value
  }
}

resource "google_network_services_edge_cache_service" "media" {
  count                 = var.enable_service && var.enable_origin ? 1 : 0
  project               = var.project_id
  name                  = var.service_name
  description           = "Safe-by-default Media CDN service blueprint"
  edge_ssl_certificates = length(var.edge_ssl_certificates) > 0 ? var.edge_ssl_certificates : null
  require_tls           = length(var.edge_ssl_certificates) > 0 ? true : false
  edge_security_policy  = var.edge_security_policy

  log_config {
    enable      = true
    sample_rate = var.log_sample_rate
  }

  routing {
    host_rule {
      description  = "Primary media delivery hostnames"
      hosts        = var.service_hostnames
      path_matcher = "media-routes"
    }

    path_matcher {
      name = "media-routes"

      # Priority 1: Manifests (short TTL + dynamic compression)
      route_rule {
        priority    = 1
        description = "HLS and DASH manifests with short TTL and dynamic compression"
        origin      = google_network_services_edge_cache_origin.primary[0].name

        match_rule {
          path_template_match = "/**.m3u8"
        }
        match_rule {
          path_template_match = "/**.mpd"
        }

        route_action {
          compression_mode = "AUTOMATIC"
          cdn_policy {
            cache_mode  = "CACHE_ALL_STATIC"
            default_ttl = "5s"
            max_ttl     = "30s"
            client_ttl  = "5s"
          }
        }
      }

      # Priority 2: Media segments (long TTL + optional signed requests)
      route_rule {
        priority    = 2
        description = "HLS and DASH video segments"
        origin      = google_network_services_edge_cache_origin.primary[0].name

        match_rule {
          path_template_match = "/**.ts"
        }
        match_rule {
          path_template_match = "/**.m4s"
        }

        route_action {
          cdn_policy {
            cache_mode            = "FORCE_CACHE_ALL"
            default_ttl           = "86400s"
            client_ttl            = "3600s"
            signed_request_mode   = var.enable_keyset ? "REQUIRE_SIGNATURES" : "DISABLED"
            signed_request_keyset = var.enable_keyset ? google_network_services_edge_cache_keyset.media[0].id : null
          }
        }
      }

      # Priority 999: Catch-all default route
      route_rule {
        priority    = 999
        description = "Default catch-all route"
        origin      = google_network_services_edge_cache_origin.primary[0].name

        match_rule {
          prefix_match = "/"
        }

        route_action {
          cdn_policy {
            cache_mode  = "CACHE_ALL_STATIC"
            default_ttl = "3600s"
          }
        }
      }
    }
  }
}
