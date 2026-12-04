variable "project_id" {
  description = "Google Cloud project ID. Must already be enrolled in Cloud Armor Enterprise before enabling Advanced network DDoS protection or custom network edge rules."
  type        = string
  default     = "example-cloud-armor-lab"
}

variable "region" {
  description = "Google Cloud region for the regional CLOUD_ARMOR_NETWORK security policies and network edge security service."
  type        = string
  default     = "us-central1"
}

variable "zone" {
  description = "Google Cloud zone for the optional VM attachment example (must be inside var.region)."
  type        = string
  default     = "us-central1-a"
}

variable "enable_project_services" {
  description = "Opt in to enable required Google Cloud APIs (compute.googleapis.com and networksecurity.googleapis.com). Defaults to false so apply creates zero resources."
  type        = bool
  default     = false
}

variable "enable_network_edge_policy" {
  description = "Opt in to create the regional CLOUD_ARMOR_NETWORK security policy for Advanced network DDoS protection. Requires an active Cloud Armor Enterprise enrollment on the project."
  type        = bool
  default     = false
}

variable "enable_network_edge_service" {
  description = "Opt in to create the regional Network Edge Security Service referencing the Advanced DDoS policy. Requires enable_network_edge_policy = true and Cloud Armor Enterprise."
  type        = bool
  default     = false
}

variable "enable_custom_rules_policy" {
  description = "Opt in to create a separate regional CLOUD_ARMOR_NETWORK security policy with byte-offset user-defined fields, a preview allow rule, and a default deny rule. Requires Advanced network DDoS protection enabled in the region."
  type        = bool
  default     = false
}

variable "enable_vm_attachment" {
  description = "Opt in to create a minimal e2-micro demo VM with a public IP and attach the custom-rules policy via a separate gcloud command (not applied by default). Defaults to false."
  type        = bool
  default     = false
}

variable "ddos_protection_mode" {
  description = "Network DDoS protection mode for the regional policy: STANDARD, ADVANCED_PREVIEW, or ADVANCED. Defaults to ADVANCED_PREVIEW for safe observation before enforcement."
  type        = string
  default     = "ADVANCED_PREVIEW"

  validation {
    condition     = contains(["STANDARD", "ADVANCED_PREVIEW", "ADVANCED"], var.ddos_protection_mode)
    error_message = "ddos_protection_mode must be STANDARD, ADVANCED_PREVIEW, or ADVANCED."
  }
}

variable "ddos_policy_name" {
  description = "Name of the regional CLOUD_ARMOR_NETWORK policy used for Advanced network DDoS protection."
  type        = string
  default     = "lab-network-ddos-policy"
}

variable "edge_service_name" {
  description = "Name of the regional Network Edge Security Service."
  type        = string
  default     = "lab-network-edge-service"
}

variable "custom_rules_policy_name" {
  description = "Name of the separate regional CLOUD_ARMOR_NETWORK policy used for custom network edge rules and byte-offset filtering."
  type        = string
  default     = "lab-network-edge-custom-policy"
}

variable "allowed_source_cidrs" {
  description = "RFC 5737 documentation source IP ranges allowed by the sample custom rule. Replace with your own trusted public ranges before opting in."
  type        = list(string)
  default     = ["198.51.100.0/24", "203.0.113.0/24"]
}

variable "custom_rule_preview" {
  description = "When true, custom network edge rules run in preview mode (logged and metered without enforcing drops)."
  type        = bool
  default     = true
}
