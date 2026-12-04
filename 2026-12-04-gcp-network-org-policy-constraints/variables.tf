variable "project_id" {
  description = "Placeholder GCP project ID used by the Google provider (replace only in a dedicated sandbox project)."
  type        = string
  default     = "example-lab-project-001"
}

variable "policy_parent" {
  description = "Target parent resource for org policies: projects/PROJECT_ID or folders/FOLDER_ID. Never point this lab at a production organization."
  type        = string
  default     = "projects/example-lab-project-001"
}

variable "organization_id" {
  description = "Placeholder numeric organization ID used only when enable_custom_constraint is true."
  type        = string
  default     = "000000000000"
}

# ---------------------------------------------------------------------------
# Safety flags: ALL default to false so terraform apply creates ZERO resources
# unless a student explicitly opts in.
# ---------------------------------------------------------------------------

variable "enable_external_ip_constraint" {
  description = "Set true to create a policy for constraints/compute.vmExternalIpAccess."
  type        = bool
  default     = false
}

variable "enable_vpc_peering_constraint" {
  description = "Set true to create a policy for constraints/compute.restrictVpcPeering."
  type        = bool
  default     = false
}

variable "enable_cloud_nat_constraint" {
  description = "Set true to create a policy for constraints/compute.restrictCloudNATUsage."
  type        = bool
  default     = false
}

variable "enable_load_balancer_type_constraint" {
  description = "Set true to create a policy for constraints/compute.restrictLoadBalancerCreationForTypes."
  type        = bool
  default     = false
}

variable "enable_skip_default_network_constraint" {
  description = "Set true to create a policy for constraints/compute.skipDefaultNetworkCreation."
  type        = bool
  default     = false
}

variable "enable_custom_constraint" {
  description = "Set true to create a sample google_org_policy_custom_constraint at the placeholder organization."
  type        = bool
  default     = false
}

variable "enable_dry_run" {
  description = "Set true to create a dry-run-only policy (dry_run_spec) on a dry-run-supported managed constraint (compute.managed.restrictProtocolForwardingCreationForTypes)."
  type        = bool
  default     = false
}

# ---------------------------------------------------------------------------
# Placeholder allowlist values for list constraints
# ---------------------------------------------------------------------------

variable "allowed_external_ip_vms" {
  description = "Optional list of VM resource names allowed external IPv4 addresses (projects/PROJECT_ID/zones/ZONE/instances/INSTANCE). Empty denies all."
  type        = list(string)
  default     = []
}

variable "allowed_vpc_peering_targets" {
  description = "Allowed VPC peering targets using under: or full network paths."
  type        = list(string)
  default = [
    "under:projects/example-lab-project-001"
  ]
}

variable "allowed_cloud_nat_subnets" {
  description = "Allowed subnetworks for Cloud NAT using under: or full subnetwork paths."
  type        = list(string)
  default = [
    "under:projects/example-lab-project-001"
  ]
}

variable "allowed_load_balancer_types" {
  description = "Allowed load balancer types (for example in:INTERNAL or explicit type strings)."
  type        = list(string)
  default = [
    "in:INTERNAL"
  ]
}
