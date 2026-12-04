# Safe-by-default Cloud Interconnect MACsec lab.
# Every enable_* flag defaults to false so `terraform apply` creates zero resources
# and zero billable Interconnect ports unless you explicitly opt in.

resource "google_project_service" "compute" {
  count   = var.enable_project_services ? 1 : 0
  project = var.project_id
  service = "compute.googleapis.com"

  disable_on_destroy = false
}

resource "google_compute_interconnect" "macsec_demo" {
  count = var.enable_interconnect ? 1 : 0

  project              = var.project_id
  name                 = var.interconnect_name
  interconnect_type    = "DEDICATED"
  link_type            = var.link_type
  requested_link_count = var.requested_link_count
  location             = var.location
  customer_name        = var.customer_name
  noc_contact_email    = var.noc_contact_email
  admin_enabled        = true

  # Use IF_MACSEC in Terraform (the legacy MACSEC value is deprecated and does not work with the API).
  requested_features = ["IF_MACSEC"]

  # Creating pre-shared keys alone does not turn MACsec on.
  # Only set enable_macsec = true after the on-premises router is configured and VLAN attachments are idle.
  macsec_enabled = var.enable_macsec && var.enable_macsec_keys

  dynamic "macsec" {
    for_each = var.enable_macsec_keys ? [1] : []
    content {
      # Default false = must-secure (fail-closed). Set true only for testing/troubleshooting.
      fail_open = var.fail_open

      dynamic "pre_shared_keys" {
        for_each = var.pre_shared_keys
        content {
          name       = pre_shared_keys.value.name
          start_time = try(pre_shared_keys.value.start_time, null)
        }
      }
    }
  }

  depends_on = [google_project_service.compute]
}
