locals {
  create_network = var.enable_network
  create_psc     = var.enable_network && var.enable_psc
  create_dns     = local.create_psc && var.enable_dns
}

# =============================================================================
# 1. NETWORKS & SUBNETS (gated by enable_network = false)
# =============================================================================

resource "google_compute_network" "consumer_vpc" {
  count                   = local.create_network ? 1 : 0
  name                    = var.consumer_vpc_name
  auto_create_subnetworks = false
}

resource "google_compute_subnetwork" "consumer_subnet" {
  count         = local.create_network ? 1 : 0
  name          = "${var.consumer_vpc_name}-subnet"
  region        = var.region
  network       = google_compute_network.consumer_vpc[0].id
  ip_cidr_range = var.consumer_subnet_cidr
}

resource "google_compute_network" "producer_vpc" {
  count                   = local.create_network ? 1 : 0
  name                    = var.producer_vpc_name
  auto_create_subnetworks = false
}

resource "google_compute_subnetwork" "producer_subnet" {
  count         = local.create_network ? 1 : 0
  name          = "${var.producer_vpc_name}-subnet"
  region        = var.region
  network       = google_compute_network.producer_vpc[0].id
  ip_cidr_range = var.producer_subnet_cidr
}

# Dedicated NAT subnet required by the producer service attachment.
# Cannot host VMs or standard forwarding rules.
resource "google_compute_subnetwork" "producer_psc_nat" {
  count         = local.create_network ? 1 : 0
  name          = "${var.producer_vpc_name}-psc-nat"
  region        = var.region
  network       = google_compute_network.producer_vpc[0].id
  ip_cidr_range = var.producer_nat_subnet_cidr
  purpose       = "PRIVATE_SERVICE_CONNECT"
}

# =============================================================================
# 2. PRODUCER SKELETON: INTERNAL PASSTHROUGH NLB + SERVICE ATTACHMENT
#    (gated by enable_network && enable_psc)
# =============================================================================

resource "google_compute_region_health_check" "producer_hc" {
  count  = local.create_psc ? 1 : 0
  name   = "psc-lab-producer-hc"
  region = var.region

  tcp_health_check {
    port = 80
  }
}

resource "google_compute_region_backend_service" "producer_ilb_backend" {
  count                 = local.create_psc ? 1 : 0
  name                  = "psc-lab-producer-backend"
  region                = var.region
  protocol              = "TCP"
  load_balancing_scheme = "INTERNAL"
  health_checks         = [google_compute_region_health_check.producer_hc[0].id]
}

resource "google_compute_forwarding_rule" "producer_ilb_fwd" {
  count                 = local.create_psc ? 1 : 0
  name                  = "psc-lab-producer-ilb"
  region                = var.region
  load_balancing_scheme = "INTERNAL"
  ip_protocol           = "TCP"
  ports                 = ["80"]
  network               = google_compute_network.producer_vpc[0].id
  subnetwork            = google_compute_subnetwork.producer_subnet[0].id
  backend_service       = google_compute_region_backend_service.producer_ilb_backend[0].id
  allow_global_access   = var.allow_psc_global_access
}

resource "google_compute_service_attachment" "producer_attachment" {
  count                 = local.create_psc ? 1 : 0
  name                  = "psc-lab-service-attachment"
  region                = var.region
  description           = "Safe-by-default PSC producer service attachment skeleton"
  enable_proxy_protocol = false
  connection_preference = "ACCEPT_MANUAL"
  nat_subnets           = [google_compute_subnetwork.producer_psc_nat[0].id]
  target_service        = google_compute_forwarding_rule.producer_ilb_fwd[0].id

  consumer_accept_lists {
    project_id_or_num = var.project_id
    connection_limit  = var.connection_limit
  }
}

# =============================================================================
# 3. CONSUMER ENDPOINT: INTERNAL IP + PSC FORWARDING RULE
#    (gated by enable_network && enable_psc)
# =============================================================================

resource "google_compute_address" "consumer_endpoint_ip" {
  count        = local.create_psc ? 1 : 0
  name         = "psc-lab-consumer-ip"
  region       = var.region
  subnetwork   = google_compute_subnetwork.consumer_subnet[0].id
  address_type = "INTERNAL"
  purpose      = "GCE_ENDPOINT"
}

resource "google_compute_forwarding_rule" "consumer_psc_endpoint" {
  count                   = local.create_psc ? 1 : 0
  name                    = "psc-lab-consumer-endpoint"
  region                  = var.region
  network                 = google_compute_network.consumer_vpc[0].id
  ip_address              = google_compute_address.consumer_endpoint_ip[0].id
  load_balancing_scheme   = "" # Required for PSC endpoints targeting a service attachment
  target                  = google_compute_service_attachment.producer_attachment[0].id
  allow_psc_global_access = var.allow_psc_global_access
}

# =============================================================================
# 4. OPTIONAL CONSUMER CLOUD DNS PRIVATE ZONE (gated by enable_dns = false)
# =============================================================================

resource "google_dns_managed_zone" "consumer_private_zone" {
  count      = local.create_dns ? 1 : 0
  name       = "psc-lab-private-zone"
  dns_name   = var.service_dns_zone
  visibility = "private"

  private_visibility_config {
    networks {
      network_url = google_compute_network.consumer_vpc[0].id
    }
  }
}

resource "google_dns_record_set" "consumer_endpoint_a" {
  count        = local.create_dns ? 1 : 0
  name         = var.service_fqdn
  type         = "A"
  ttl          = 300
  managed_zone = google_dns_managed_zone.consumer_private_zone[0].name
  rrdatas      = [google_compute_address.consumer_endpoint_ip[0].address]
}
