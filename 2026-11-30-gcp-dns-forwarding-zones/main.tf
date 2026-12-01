# Safe-by-default Google Cloud DNS Forwarding Zone and Server Policy Lab
# All enable_* flags default to false so `terraform plan` / `terraform apply`
# creates ZERO resources and incurs ZERO cost unless you explicitly opt in.

resource "google_dns_managed_zone" "forwarding_zone" {
  count = var.enable_forwarding_zone ? 1 : 0

  name        = var.forwarding_zone_name
  dns_name    = var.forwarding_dns_name
  description = "Private forwarding zone managed by Terraform (safe-by-default lab)"
  visibility  = "private"

  private_visibility_config {
    networks {
      network_url = var.existing_vpc_self_link
    }
  }

  forwarding_config {
    dynamic "target_name_servers" {
      for_each = var.forwarding_target_servers
      content {
        ipv4_address    = target_name_servers.value.ipv4_address
        forwarding_path = target_name_servers.value.forwarding_path
      }
    }
  }
}

resource "google_dns_policy" "server_policy" {
  count = var.enable_dns_server_policy ? 1 : 0

  name                      = var.dns_policy_name
  description               = "Hybrid Cloud DNS server policy managed by Terraform (safe-by-default lab)"
  enable_inbound_forwarding = var.enable_inbound_forwarding
  enable_logging            = var.enable_dns_query_logging

  dynamic "alternative_name_server_config" {
    for_each = var.enable_outbound_alternative_name_servers ? [1] : []
    content {
      dynamic "target_name_servers" {
        for_each = var.alternative_name_servers
        content {
          ipv4_address    = target_name_servers.value.ipv4_address
          forwarding_path = target_name_servers.value.forwarding_path
        }
      }
    }
  }

  networks {
    network_url = var.existing_vpc_self_link
  }
}
