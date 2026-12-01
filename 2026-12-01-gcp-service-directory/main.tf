locals {
  create_namespace = var.enable_namespace
  create_service   = var.enable_namespace && var.enable_service
  create_endpoints = var.enable_namespace && var.enable_service && var.enable_endpoints
  create_dns_zone  = var.enable_namespace && var.enable_dns_zone && var.vpc_network_self_link != ""
}

resource "google_project_service" "service_directory" {
  count              = var.enable_apis ? 1 : 0
  project            = var.project_id
  service            = "servicedirectory.googleapis.com"
  disable_on_destroy = false
}

resource "google_project_service" "cloud_dns" {
  count              = var.enable_apis && var.enable_dns_zone ? 1 : 0
  project            = var.project_id
  service            = "dns.googleapis.com"
  disable_on_destroy = false
}

resource "google_service_directory_namespace" "lab" {
  provider     = google-beta
  count        = local.create_namespace ? 1 : 0
  project      = var.project_id
  location     = var.location
  namespace_id = var.namespace_id

  labels = {
    environment = "lab"
    managed_by  = "terraform"
  }

  depends_on = [google_project_service.service_directory]
}

resource "google_service_directory_service" "lab" {
  provider   = google-beta
  count      = local.create_service ? 1 : 0
  service_id = var.service_id
  namespace  = google_service_directory_namespace.lab[0].id

  # In the v1beta1 API used by google-beta, metadata maps directly to v1 annotations.
  metadata = var.service_annotations
}

resource "google_service_directory_endpoint" "lab" {
  provider    = google-beta
  for_each    = local.create_endpoints ? var.endpoints : {}
  endpoint_id = each.key
  service     = google_service_directory_service.lab[0].id
  address     = each.value.address
  port        = each.value.port
  metadata    = each.value.annotations
}

resource "google_dns_managed_zone" "service_directory_zone" {
  provider    = google-beta
  count       = local.create_dns_zone ? 1 : 0
  project     = var.project_id
  name        = var.dns_zone_name
  dns_name    = var.dns_domain_name
  description = "Private Cloud DNS zone backed by Service Directory namespace (lab)."
  visibility  = "private"

  private_visibility_config {
    networks {
      network_url = var.vpc_network_self_link
    }
  }

  service_directory_config {
    namespace {
      namespace_url = "https://servicedirectory.googleapis.com/v1/${google_service_directory_namespace.lab[0].id}"
    }
  }

  depends_on = [google_project_service.cloud_dns]
}
