variable "project_id" {
  description = "Google Cloud project ID where the Cloud DNS response policy will be created."
  type        = string
}

variable "vpc_network_name" {
  description = "Name of an existing VPC network in project_id to bind to the response policy (limit: 1 response policy per VPC network)."
  type        = string
  default     = "default"
}

variable "create_response_policy" {
  description = "COST WARNING: Cloud DNS has no free tier and bills for lookups and other items on https://cloud.google.com/dns/pricing. Defaults to false so terraform apply creates zero billable resources until you explicitly opt in."
  type        = bool
  default     = false
}

variable "response_policy_name" {
  description = "Name of the Cloud DNS response policy."
  type        = string
  default     = "nt-demo-response-policy"
}

variable "response_policy_description" {
  description = "Description for the Cloud DNS response policy."
  type        = string
  default     = "Practice lab response policy with wildcard local-data and exact bypass rules"
}

variable "wildcard_dns_name" {
  description = "Wildcard DNS name (with trailing dot) matched by the local-data rule."
  type        = string
  default     = "*.internal-demo.example."
}

variable "local_data_ipv4_addresses" {
  description = "IPv4 addresses returned by the local-data rule (RFC 5737 documentation range by default)."
  type        = list(string)
  default     = ["192.0.2.10"]
}

variable "bypass_dns_name" {
  description = "Exact DNS name (with trailing dot) exempted from the wildcard rule using bypassResponsePolicy."
  type        = string
  default     = "bypass.internal-demo.example."
}
