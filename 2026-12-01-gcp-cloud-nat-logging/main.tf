provider "google" {
  project = var.project_id
  region  = var.region
}

locals {
  create_nat = var.enable_lab_network && var.enable_cloud_nat
}

resource "google_compute_network" "lab_vpc" {
  count                   = var.enable_lab_network ? 1 : 0
  name                    = "${var.name_prefix}-vpc"
  auto_create_subnetworks = false
}

resource "google_compute_subnetwork" "lab_subnet" {
  count                    = var.enable_lab_network ? 1 : 0
  name                     = "${var.name_prefix}-subnet"
  ip_cidr_range            = "10.240.0.0/24"
  region                   = var.region
  network                  = google_compute_network.lab_vpc[0].id
  private_ip_google_access = true
}

resource "google_compute_router" "lab_router" {
  count   = var.enable_lab_network ? 1 : 0
  name    = "${var.name_prefix}-router"
  region  = var.region
  network = google_compute_network.lab_vpc[0].id
}

resource "google_compute_router_nat" "lab_nat" {
  count                              = local.create_nat ? 1 : 0
  name                               = "${var.name_prefix}-nat"
  router                             = google_compute_router.lab_router[0].name
  region                             = var.region
  nat_ip_allocate_option             = "AUTO_ONLY"
  source_subnetwork_ip_ranges_to_nat = "LIST_OF_SUBNETWORKS"

  subnetwork {
    name                    = google_compute_subnetwork.lab_subnet[0].id
    source_ip_ranges_to_nat = ["ALL_IP_RANGES"]
  }

  log_config {
    enable = var.enable_nat_logging
    filter = var.nat_log_filter
  }
}

resource "google_logging_metric" "nat_dropped_packets" {
  count       = var.enable_dropped_log_metric ? 1 : 0
  name        = "${replace(var.name_prefix, "-", "_")}_nat_dropped_allocations"
  description = "Count of Cloud NAT log entries with allocation_status=DROPPED."
  filter      = "resource.type=\"nat_gateway\" AND jsonPayload.allocation_status=\"DROPPED\""

  metric_descriptor {
    metric_kind = "DELTA"
    value_type  = "INT64"
    unit        = "1"
  }
}

resource "google_monitoring_alert_policy" "nat_allocation_failed" {
  count        = var.enable_monitoring_alert ? 1 : 0
  display_name = "${var.name_prefix} Cloud NAT Allocation Failed"
  combiner     = "OR"
  enabled      = true

  conditions {
    display_name = "NAT IP allocation failure detected on gateway"

    condition_threshold {
      filter          = "resource.type=\"nat_gateway\" AND metric.type=\"router.googleapis.com/nat/nat_allocation_failed\""
      comparison      = "COMPARISON_GT"
      threshold_value = 0
      duration        = "60s"

      aggregations {
        alignment_period   = "60s"
        per_series_aligner = "ALIGN_COUNT_TRUE"
      }
    }
  }

  documentation {
    content   = "Cloud NAT reported nat_allocation_failed=true. Check Cloud NAT Monitoring charts for allocated_ports, port_usage, and dropped_sent_packets_count."
    mime_type = "text/markdown"
  }
}
