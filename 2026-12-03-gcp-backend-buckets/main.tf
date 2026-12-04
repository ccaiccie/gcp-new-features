locals {
  create_buckets         = var.enable_bucket
  create_public_iam      = local.create_buckets && var.enable_public_bucket_read
  create_backend_buckets = local.create_buckets && var.enable_backend_bucket
  create_url_map         = local.create_backend_buckets && var.enable_url_map
  create_load_balancer   = local.create_url_map && var.enable_load_balancer
  use_cdn_ttls           = var.enable_cloud_cdn && var.cdn_cache_mode != "USE_ORIGIN_HEADERS"
}

resource "google_project_service" "required" {
  for_each = var.enable_project_services ? toset([
    "compute.googleapis.com",
    "storage.googleapis.com",
  ]) : toset([])

  project            = var.project_id
  service            = each.value
  disable_on_destroy = false
}

resource "random_id" "bucket_suffix" {
  count       = local.create_buckets ? 1 : 0
  byte_length = 4
}

# Default bucket (official example: europe-north1)
resource "google_storage_bucket" "default_assets" {
  count                       = local.create_buckets ? 1 : 0
  name                        = "${var.name_prefix}-default-${random_id.bucket_suffix[0].hex}"
  location                    = var.primary_region
  storage_class               = "STANDARD"
  uniform_bucket_level_access = true
  public_access_prevention    = var.enable_public_bucket_read ? "inherited" : "enforced"
  force_destroy               = true

  depends_on = [google_project_service.required]
}

# Path-prefix bucket for /love-to-fetch/* (official example: us-east1)
resource "google_storage_bucket" "fetch_assets" {
  count                       = local.create_buckets ? 1 : 0
  name                        = "${var.name_prefix}-fetch-${random_id.bucket_suffix[0].hex}"
  location                    = var.prefix_bucket_region
  storage_class               = "STANDARD"
  uniform_bucket_level_access = true
  public_access_prevention    = var.enable_public_bucket_read ? "inherited" : "enforced"
  force_destroy               = true

  depends_on = [google_project_service.required]
}

# Optional public object read (disabled by default)
resource "google_storage_bucket_iam_member" "default_public_read" {
  count  = local.create_public_iam ? 1 : 0
  bucket = google_storage_bucket.default_assets[0].name
  role   = "roles/storage.objectViewer"
  member = "allUsers"
}

resource "google_storage_bucket_iam_member" "fetch_public_read" {
  count  = local.create_public_iam ? 1 : 0
  bucket = google_storage_bucket.fetch_assets[0].name
  role   = "roles/storage.objectViewer"
  member = "allUsers"
}

# Backend buckets
resource "google_compute_backend_bucket" "default_backend" {
  count       = local.create_backend_buckets ? 1 : 0
  name        = "${var.name_prefix}-cats-backend"
  description = "Default static content backend bucket"
  bucket_name = google_storage_bucket.default_assets[0].name
  enable_cdn  = var.enable_cloud_cdn

  dynamic "cdn_policy" {
    for_each = var.enable_cloud_cdn ? [1] : []
    content {
      cache_mode  = var.cdn_cache_mode
      default_ttl = local.use_cdn_ttls ? var.cdn_default_ttl_seconds : null
      client_ttl  = local.use_cdn_ttls ? var.cdn_client_ttl_seconds : null
      max_ttl     = local.use_cdn_ttls ? var.cdn_max_ttl_seconds : null
    }
  }
}

resource "google_compute_backend_bucket" "fetch_backend" {
  count       = local.create_backend_buckets ? 1 : 0
  name        = "${var.name_prefix}-dogs-backend"
  description = "Path-prefix /love-to-fetch/* static content backend bucket"
  bucket_name = google_storage_bucket.fetch_assets[0].name
  enable_cdn  = var.enable_cloud_cdn

  dynamic "cdn_policy" {
    for_each = var.enable_cloud_cdn ? [1] : []
    content {
      cache_mode  = var.cdn_cache_mode
      default_ttl = local.use_cdn_ttls ? var.cdn_default_ttl_seconds : null
      client_ttl  = local.use_cdn_ttls ? var.cdn_client_ttl_seconds : null
      max_ttl     = local.use_cdn_ttls ? var.cdn_max_ttl_seconds : null
    }
  }
}

# URL map: /love-to-fetch/* -> fetch_backend, all other paths -> default_backend
resource "google_compute_url_map" "static_frontend" {
  count           = local.create_url_map ? 1 : 0
  name            = "${var.name_prefix}-url-map"
  default_service = google_compute_backend_bucket.default_backend[0].id

  host_rule {
    hosts        = ["*"]
    path_matcher = "static-paths"
  }

  path_matcher {
    name            = "static-paths"
    default_service = google_compute_backend_bucket.default_backend[0].id

    path_rule {
      paths   = ["/love-to-fetch/*"]
      service = google_compute_backend_bucket.fetch_backend[0].id
    }
  }
}

# Optional external Application Load Balancer frontend (disabled by default)
resource "google_compute_global_address" "lb_ip" {
  count = local.create_load_balancer ? 1 : 0
  name  = "${var.name_prefix}-lb-ip"
}

resource "google_compute_target_http_proxy" "http_proxy" {
  count   = local.create_load_balancer ? 1 : 0
  name    = "${var.name_prefix}-http-proxy"
  url_map = google_compute_url_map.static_frontend[0].id
}

resource "google_compute_global_forwarding_rule" "http_forwarding_rule" {
  count                 = local.create_load_balancer ? 1 : 0
  name                  = "${var.name_prefix}-http-rule"
  ip_protocol           = "TCP"
  load_balancing_scheme = var.load_balancing_scheme
  port_range            = "80"
  target                = google_compute_target_http_proxy.http_proxy[0].id
  ip_address            = google_compute_global_address.lb_ip[0].id
}
