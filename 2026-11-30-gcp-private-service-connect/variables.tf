variable "project_id" {
  description = "Google Cloud project ID used when lab flags are enabled."
  type        = string
  default     = "your-gcp-project-id"
}

variable "region" {
  description = "Google Cloud region for the consumer endpoint and producer service attachment."
  type        = string
  default     = "us-central1"
}

variable "enable_network" {
  description = "Safety guardrail: keep false by default so terraform apply creates zero VPC resources."
  type        = bool
  default     = false
}

variable "enable_psc" {
  description = "Safety guardrail: keep false by default so terraform apply creates zero billable PSC endpoints, forwarding rules, or load balancers."
  type        = bool
  default     = false
}

variable "allow_psc_global_access" {
  description = "Allow clients in other regions of the consumer VPC to reach the regional PSC endpoint."
  type        = bool
  default     = false
}

variable "consumer_vpc_name" {
  description = "Name of the consumer VPC network."
  type        = string
  default     = "psc-lab-consumer-vpc"
}

variable "consumer_subnet_cidr" {
  description = "Primary IPv4 CIDR for the consumer subnet."
  type        = string
  default     = "10.10.1.0/24"
}

variable "producer_vpc_name" {
  description = "Name of the producer VPC network (must differ from the consumer VPC)."
  type        = string
  default     = "psc-lab-producer-vpc"
}

variable "producer_subnet_cidr" {
  description = "Primary IPv4 CIDR for the producer internal load balancer subnet."
  type        = string
  default     = "10.20.1.0/24"
}

variable "producer_nat_subnet_cidr" {
  description = "Dedicated PRIVATE_SERVICE_CONNECT NAT subnet CIDR in the producer VPC (/24 gives 252 usable NAT IPs)."
  type        = string
  default     = "10.20.250.0/24"
}

variable "connection_limit" {
  description = "Maximum number of PSC connections accepted from the consumer project on the service attachment."
  type        = number
  default     = 5
}

variable "enable_dns" {
  description = "Optionally create a Cloud DNS private zone and A record resolving the service FQDN to the consumer endpoint IP."
  type        = bool
  default     = false
}

variable "service_dns_zone" {
  description = "Private Cloud DNS zone suffix (trailing dot required)."
  type        = string
  default     = "psc-lab.internal."
}

variable "service_fqdn" {
  description = "FQDN inside service_dns_zone that resolves to the consumer PSC endpoint internal IP."
  type        = string
  default     = "app.psc-lab.internal."
}
