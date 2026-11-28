variable "project_id" {
  description = "Google Cloud project ID where the VPC Flow Logs lab will be deployed."
  type        = string
}

variable "region" {
  description = "Google Cloud region for the subnet, Cloud NAT, and VM instances."
  type        = string
  default     = "us-central1"
}

variable "zone" {
  description = "Google Cloud zone for the two test VM instances."
  type        = string
  default     = "us-central1-a"
}

variable "prefix" {
  description = "Short name prefix for all lab resources."
  type        = string
  default     = "flow-lab"
}

variable "subnet_cidr" {
  description = "Primary IPv4 CIDR range for the lab subnet."
  type        = string
  default     = "10.20.0.0/24"
}

variable "machine_type" {
  description = "Compute Engine machine type for client and target VMs."
  type        = string
  default     = "e2-micro"
}

variable "nat_min_ports_per_vm" {
  description = "Deliberately small minimum ports per VM on Cloud NAT to trigger NAT_OUT_OF_PORTS drops during testing (minimum allowed is 64)."
  type        = number
  default     = 64
}

variable "aggregation_interval" {
  description = "Aggregation interval for VPC Flow Logs (INTERVAL_5_SEC, INTERVAL_30_SEC, INTERVAL_1_MIN, INTERVAL_5_MIN, INTERVAL_10_MIN, INTERVAL_15_MIN)."
  type        = string
  default     = "INTERVAL_5_SEC"
}

variable "flow_sampling" {
  description = "Secondary flow sampling rate for Network Management API configs (greater than 0.0 up to 1.0)."
  type        = number
  default     = 1.0
}

variable "metadata" {
  description = "Metadata mode (INCLUDE_ALL_METADATA, EXCLUDE_ALL_METADATA, CUSTOM_METADATA)."
  type        = string
  default     = "INCLUDE_ALL_METADATA"
}

variable "subnet_filter_expr" {
  description = "CEL filter expression for the subnet-scoped VPC Flow Logs configuration."
  type        = string
  default     = "true"
}

variable "network_filter_expr" {
  description = "CEL filter expression for the network-scoped VPC Flow Logs configuration."
  type        = string
  default     = "connection.protocol == 6"
}

variable "network_flow_logs_state" {
  description = "State for the network-scoped flow logs config (DISABLED by default to avoid duplicate logs alongside the subnet-scoped config; set to ENABLED to test network scope)."
  type        = string
  default     = "DISABLED"
}
