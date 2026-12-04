# ---------------------------------------------------------------------------
# Safe-by-default GCP Network Organization Policy Lab
# Every resource is gated by an enable_* variable that defaults to false.
# ---------------------------------------------------------------------------

# 1. List constraint: compute.vmExternalIpAccess
# Restricts which Compute Engine VMs can use external IPv4 addresses.
resource "google_org_policy_policy" "vm_external_ip_access" {
  count  = var.enable_external_ip_constraint ? 1 : 0
  name   = "${var.policy_parent}/policies/compute.vmExternalIpAccess"
  parent = var.policy_parent

  spec {
    inherit_from_parent = false

    dynamic "rules" {
      for_each = length(var.allowed_external_ip_vms) == 0 ? [1] : []
      content {
        deny_all = "TRUE"
      }
    }

    dynamic "rules" {
      for_each = length(var.allowed_external_ip_vms) > 0 ? [1] : []
      content {
        values {
          allowed_values = var.allowed_external_ip_vms
        }
      }
    }
  }
}

# 2. List constraint: compute.restrictVpcPeering
# Restricts which VPC networks can peer with networks under policy_parent.
resource "google_org_policy_policy" "restrict_vpc_peering" {
  count  = var.enable_vpc_peering_constraint ? 1 : 0
  name   = "${var.policy_parent}/policies/compute.restrictVpcPeering"
  parent = var.policy_parent

  spec {
    inherit_from_parent = false

    rules {
      values {
        allowed_values = var.allowed_vpc_peering_targets
      }
    }
  }
}

# 3. List constraint: compute.restrictCloudNATUsage
# Restricts which subnetworks are permitted to use Cloud NAT.
resource "google_org_policy_policy" "restrict_cloud_nat_usage" {
  count  = var.enable_cloud_nat_constraint ? 1 : 0
  name   = "${var.policy_parent}/policies/compute.restrictCloudNATUsage"
  parent = var.policy_parent

  spec {
    inherit_from_parent = false

    rules {
      values {
        allowed_values = var.allowed_cloud_nat_subnets
      }
    }
  }
}

# 4. List constraint: compute.restrictLoadBalancerCreationForTypes
# Restricts which load balancer types can be created (defaults to internal-only).
resource "google_org_policy_policy" "restrict_lb_types" {
  count  = var.enable_load_balancer_type_constraint ? 1 : 0
  name   = "${var.policy_parent}/policies/compute.restrictLoadBalancerCreationForTypes"
  parent = var.policy_parent

  spec {
    inherit_from_parent = false

    rules {
      values {
        allowed_values = var.allowed_load_balancer_types
      }
    }
  }
}

# 5. Boolean constraint: compute.skipDefaultNetworkCreation
# Prevents automatic creation of the default VPC network in new projects.
resource "google_org_policy_policy" "skip_default_network" {
  count  = var.enable_skip_default_network_constraint ? 1 : 0
  name   = "${var.policy_parent}/policies/compute.skipDefaultNetworkCreation"
  parent = var.policy_parent

  spec {
    rules {
      enforce = "TRUE"
    }
  }
}

# 6. Dry-run policy example (audit-only via dry_run_spec)
# Per official docs (test-policies), dry-run policies apply to managed constraints,
# custom constraints, and specific legacy constraints. Here we use the official
# managed constraint example: compute.managed.restrictProtocolForwardingCreationForTypes.
resource "google_org_policy_policy" "protocol_forwarding_dry_run" {
  count  = var.enable_dry_run ? 1 : 0
  name   = "${var.policy_parent}/policies/compute.managed.restrictProtocolForwardingCreationForTypes"
  parent = var.policy_parent

  dry_run_spec {
    rules {
      enforce = "TRUE"
      parameters = jsonencode({
        allowedTypes = ["INTERNAL"]
      })
    }
  }
}

# 7. Custom constraint example (high-level placeholder)
# Custom constraints are defined at the organization level and use CEL expressions.
resource "google_org_policy_custom_constraint" "deny_auto_create_subnetworks" {
  count          = var.enable_custom_constraint ? 1 : 0
  name           = "custom.denyAutoModeVpcNetworks"
  parent         = "organizations/${var.organization_id}"
  display_name   = "Deny auto-mode VPC network creation"
  description    = "Block creation of VPC networks with autoCreateSubnetworks enabled."
  action_type    = "DENY"
  condition      = "resource.autoCreateSubnetworks == true"
  method_types   = ["CREATE"]
  resource_types = ["compute.googleapis.com/Network"]
}
