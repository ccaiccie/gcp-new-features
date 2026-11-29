variable "project_id" {
  description = "Google Cloud project ID for the practice lab."
  type        = string
}

variable "region" {
  description = "Google Cloud region for lab subnets and regional inbound forwarder entry points."
  type        = string
  default     = "us-central1"
}

variable "name_prefix" {
  description = "Short lowercase prefix for lab resource names."
  type        = string
  default     = "dnspeer-lab"
}

variable "enable_network" {
  description = "Opt-in flag to create producer and consumer VPC networks and subnets. Default false creates zero resources."
  type        = bool
  default     = false
}

variable "enable_dns_peering" {
  description = "Opt-in flag to create the producer private zone, sample A record, and consumer-to-producer peering zone (requires enable_network = true). Default false."
  type        = bool
  default     = false
}

variable "enable_inbound_policy" {
  description = "Opt-in flag to attach an inbound DNS server policy to the producer VPC (requires enable_network = true). Default false."
  type        = bool
  default     = false
}

variable "enable_dns_logging" {
  description = "Optional Cloud DNS query logging on the inbound server policy when enable_inbound_policy = true."
  type        = bool
  default     = false
}

variable "producer_subnet_cidr" {
  description = "Primary IPv4 CIDR range for the producer VPC subnet."
  type        = string
  default     = "10.30.0.0/24"
}

variable "consumer_subnet_cidr" {
  description = "Primary IPv4 CIDR range for the consumer VPC subnet."
  type        = string
  default     = "10.20.0.0/24"
}

variable "private_dns_name" {
  description = "Private DNS suffix (must end with a trailing dot)."
  type        = string
  default     = "corp.example.internal."
}

variable "sample_app_ip" {
  description = "Private IPv4 address for the sample app A record inside the producer private zone."
  type        = string
  default     = "10.30.0.10"
}
