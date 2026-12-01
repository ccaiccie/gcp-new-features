variable "project_id" {
  description = "Google Cloud project ID used only when enable_* flags are set to true."
  type        = string
  default     = "your-gcp-project-id"
}

variable "region" {
  description = "Google Cloud region for the proxy-only subnet lab."
  type        = string
  default     = "us-central1"
}

variable "network_name" {
  description = "Name of the custom-mode VPC network."
  type        = string
  default     = "proxy-subnet-lab-vpc"
}

variable "enable_vpc" {
  description = "Opt-in flag to create the custom-mode VPC network. Defaults to false (zero resources created)."
  type        = bool
  default     = false
}

variable "enable_ula_internal_ipv6" {
  description = "Enable ULA internal IPv6 on the custom-mode VPC (required for IPV4_IPV6 dual-stack proxy-only subnets)."
  type        = bool
  default     = false
}

variable "enable_regional_proxy_subnet" {
  description = "Opt-in flag to create the ACTIVE REGIONAL_MANAGED_PROXY subnet. Defaults to false."
  type        = bool
  default     = false
}

variable "enable_backup_regional_proxy_subnet" {
  description = "Opt-in flag to create a BACKUP REGIONAL_MANAGED_PROXY subnet for zero-downtime replacement testing. Requires enable_regional_proxy_subnet = true."
  type        = bool
  default     = false
}

variable "enable_global_proxy_subnet" {
  description = "Opt-in flag to create an ACTIVE GLOBAL_MANAGED_PROXY subnet for cross-region internal Envoy load balancers. Defaults to false."
  type        = bool
  default     = false
}

variable "enable_backend_firewall_rule" {
  description = "Opt-in flag to create the ingress allow VPC firewall rule from the regional proxy-only subnet to tagged backend workloads. Defaults to false."
  type        = bool
  default     = false
}

variable "regional_proxy_subnet_name" {
  description = "Name of the ACTIVE regional proxy-only subnet."
  type        = string
  default     = "proxy-only-regional-active"
}

variable "regional_proxy_cidr" {
  description = "Primary IPv4 CIDR for the ACTIVE regional proxy-only subnet (/26 minimum, /23 recommended per official docs)."
  type        = string
  default     = "10.129.0.0/23"
}

variable "backup_regional_proxy_subnet_name" {
  description = "Name of the optional BACKUP regional proxy-only subnet."
  type        = string
  default     = "proxy-only-regional-backup"
}

variable "backup_regional_proxy_cidr" {
  description = "Primary IPv4 CIDR for the optional BACKUP regional proxy-only subnet."
  type        = string
  default     = "10.130.0.0/22"
}

variable "global_proxy_subnet_name" {
  description = "Name of the optional ACTIVE cross-region (GLOBAL_MANAGED_PROXY) proxy-only subnet."
  type        = string
  default     = "proxy-only-global-active"
}

variable "global_proxy_cidr" {
  description = "Primary IPv4 CIDR for the optional GLOBAL_MANAGED_PROXY subnet."
  type        = string
  default     = "10.131.0.0/23"
}

variable "proxy_subnet_stack_type" {
  description = "Stack type for proxy-only subnets: IPV4_ONLY or IPV4_IPV6 (IPV6_ONLY is not supported per official docs)."
  type        = string
  default     = "IPV4_ONLY"

  validation {
    condition     = contains(["IPV4_ONLY", "IPV4_IPV6"], var.proxy_subnet_stack_type)
    error_message = "proxy_subnet_stack_type must be IPV4_ONLY or IPV4_IPV6. Proxy-only subnets do not support IPV6_ONLY."
  }
}

variable "backend_target_tags" {
  description = "Network tags on backend VMs permitted to receive traffic from the proxy-only subnet."
  type        = list(string)
  default     = ["allow-envoy-proxies"]
}

variable "backend_ports" {
  description = "TCP ports on backend workloads permitted from the proxy-only subnet."
  type        = list(string)
  default     = ["80", "443", "8080"]
}
