variable "project_id" {
  description = "Google Cloud project ID for the consumer VPC network (or Shared VPC host project)."
  type        = string
}

variable "region" {
  description = "Google Cloud region where the subnet and service connection policy live."
  type        = string
  default     = "us-central1"
}

variable "enable_network_foundation" {
  description = "Safety switch: set to true to create the custom-mode VPC network and regular subnet. Defaults to false so a default apply creates zero cloud resources."
  type        = bool
  default     = false
}

variable "enable_service_connection_policy" {
  description = "Safety switch: set to true to create the Service Connection Policy (requires enable_network_foundation = true). Defaults to false so a default apply creates zero billable policy or endpoint resources."
  type        = bool
  default     = false
}

variable "enable_required_apis" {
  description = "Safety switch: set to true to enable compute.googleapis.com, networkconnectivity.googleapis.com, and serviceconsumermanagement.googleapis.com."
  type        = bool
  default     = false
}

variable "network_name" {
  description = "Name of the consumer VPC network."
  type        = string
  default     = "consumer-scp-vpc"
}

variable "subnet_name" {
  description = "Name of the regular consumer subnet reserved for Private Service Connect endpoint IP allocation."
  type        = string
  default     = "psc-endpoint-alloc-subnet"
}

variable "subnet_cidr" {
  description = "IPv4 CIDR range for the regular consumer subnet dedicated to automated PSC endpoints."
  type        = string
  default     = "10.42.10.0/24"
}

variable "policy_name" {
  description = "Name of the service connection policy."
  type        = string
  default     = "cloud-sql-scp-us-central1"
}

variable "service_class" {
  description = "Producer-supplied service class identifier (for example, google-cloud-sql or gcp-memorystore-redis)."
  type        = string
  default     = "google-cloud-sql"
}

variable "psc_connection_limit" {
  description = "Optional maximum number of PSC endpoints this policy can create. Set to null for no limit."
  type        = number
  default     = 5
}

variable "use_custom_service_instance_scope" {
  description = "Set to true to allow supported Google services in other projects, folders, or organizations listed in allowed_resource_hierarchy_levels."
  type        = bool
  default     = false
}

variable "allowed_resource_hierarchy_levels" {
  description = "List of Resource Manager nodes (projects/ID, folders/NUM, organizations/NUM) allowed when use_custom_service_instance_scope is true."
  type        = list(string)
  default     = []
}
