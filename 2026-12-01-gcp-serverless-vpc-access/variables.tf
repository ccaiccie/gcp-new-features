variable "project_id" {
  description = "Google Cloud project ID where the lab resources would be deployed if enabled."
  type        = string
  default     = "your-gcp-project-id"
}

variable "region" {
  description = "Google Cloud region for the subnet and Serverless VPC Access connector. Per official docs, asia-southeast3 is not supported."
  type        = string
  default     = "us-central1"

  validation {
    condition     = var.region != "asia-southeast3"
    error_message = "Serverless VPC Access connectors are not supported in asia-southeast3 per official Google Cloud documentation."
  }
}

variable "network_name" {
  description = "Name of the custom-mode lab VPC network."
  type        = string
  default     = "svpc-lab-vpc"
}

variable "subnet_name" {
  description = "Name of the dedicated /28 PRIVATE-purpose subnet for the connector."
  type        = string
  default     = "svpc-lab-conn-sub"
}

variable "subnet_cidr" {
  description = "Unused /28 primary IPv4 CIDR range dedicated exclusively to the Serverless VPC Access connector."
  type        = string
  default     = "10.8.0.0/28"

  validation {
    condition     = endswith(var.subnet_cidr, "/28")
    error_message = "Per official docs, a Serverless VPC Access connector requires an exact /28 IPv4 CIDR range."
  }
}

variable "connector_name" {
  description = "Connector name (must be < 21 chars where hyphens count as 2 chars per official docs)."
  type        = string
  default     = "svpc-lab-conn"

  validation {
    condition     = length(var.connector_name) + length(regexall("-", var.connector_name)) < 21
    error_message = "Connector name must be less than 21 characters with each hyphen counting as two characters."
  }
}

variable "machine_type" {
  description = "Connector VM machine type: f1-micro, e2-micro, or e2-standard-4."
  type        = string
  default     = "e2-micro"

  validation {
    condition     = contains(["f1-micro", "e2-micro", "e2-standard-4"], var.machine_type)
    error_message = "machine_type must be one of f1-micro, e2-micro, or e2-standard-4."
  }
}

variable "min_instances" {
  description = "Minimum number of connector instances (2 to 9; default 2)."
  type        = number
  default     = 2

  validation {
    condition     = var.min_instances >= 2 && var.min_instances <= 9
    error_message = "min_instances must be between 2 and 9."
  }
}

variable "max_instances" {
  description = "Maximum number of connector instances (3 to 10; kept low at 3 by default to limit scale-out cost)."
  type        = number
  default     = 3

  validation {
    condition     = var.max_instances >= 3 && var.max_instances <= 10
    error_message = "max_instances must be between 3 and 10."
  }
}

# -----------------------------------------------------------------------------
# SAFE-BY-DEFAULT OPT-IN FLAGS (all default to false = ZERO billable resources)
# -----------------------------------------------------------------------------

variable "enable_apis" {
  description = "Opt-in flag to enable compute.googleapis.com and vpcaccess.googleapis.com. Defaults to false."
  type        = bool
  default     = false
}

variable "enable_network" {
  description = "Opt-in flag to create the lab VPC network and dedicated /28 PRIVATE subnet. Defaults to false."
  type        = bool
  default     = false
}

variable "enable_connector" {
  description = "Opt-in flag to create the billable Serverless VPC Access connector (requires enable_network = true). Defaults to false."
  type        = bool
  default     = false
}

variable "enable_restrictive_firewall" {
  description = "Opt-in flag to create an example restrictive firewall rule at priority 200 (> 100) using the vpc-connector tag. Defaults to false."
  type        = bool
  default     = false
}
