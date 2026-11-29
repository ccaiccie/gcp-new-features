locals {
  required_apis = toset([
    "compute.googleapis.com",
    "networkconnectivity.googleapis.com",
    "serviceconsumermanagement.googleapis.com",
  ])
  create_policy = var.enable_network_foundation && var.enable_service_connection_policy
}

resource "google_project_service" "required" {
  for_each           = var.enable_required_apis ? local.required_apis : toset([])
  project            = var.project_id
  service            = each.value
  disable_on_destroy = false
}

# Consumer VPC network (custom mode, no default subnets)
resource "google_compute_network" "consumer_vpc" {
  count                   = var.enable_network_foundation ? 1 : 0
  name                    = var.network_name
  auto_create_subnetworks = false

  depends_on = [google_project_service.required]
}

# Regular subnet dedicated to automated PSC endpoint IP allocation.
# Note: Service connection policies require REGULAR subnets (not PRIVATE_SERVICE_CONNECT purpose subnets).
resource "google_compute_subnetwork" "endpoint_subnet" {
  count         = var.enable_network_foundation ? 1 : 0
  name          = var.subnet_name
  ip_cidr_range = var.subnet_cidr
  region        = var.region
  network       = google_compute_network.consumer_vpc[0].id
}

# Service Connection Policy (maximum one per VPC network + region + service_class)
resource "google_network_connectivity_service_connection_policy" "policy" {
  count         = local.create_policy ? 1 : 0
  name          = var.policy_name
  location      = var.region
  service_class = var.service_class
  description   = "Authorizes ${var.service_class} to automate PSC endpoints in ${var.network_name} (${var.region})."
  network       = google_compute_network.consumer_vpc[0].id

  psc_config {
    subnetworks = [google_compute_subnetwork.endpoint_subnet[0].id]
    limit       = var.psc_connection_limit

    producer_instance_location = (
      var.use_custom_service_instance_scope
      ? "CUSTOM_RESOURCE_HIERARCHY_LEVELS"
      : "PRODUCER_INSTANCE_LOCATION_UNSPECIFIED"
    )

    allowed_google_producers_resource_hierarchy_level = (
      var.use_custom_service_instance_scope
      ? var.allowed_resource_hierarchy_levels
      : null
    )
  }

  depends_on = [google_project_service.required]
}
