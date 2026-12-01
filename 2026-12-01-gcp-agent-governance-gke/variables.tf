variable "project_id" {
  description = "Non-production Google Cloud sandbox project ID. Never use a production project."
  type        = string
  default     = "example-sandbox-project-id"
}

variable "region" {
  description = "Google Cloud region supported by GKE Agent Gateway preview (verify current preview regions in official docs)."
  type        = string
  default     = "us-central1"
}

variable "network_name" {
  description = "Name of the sandbox VPC network created when enable_vpc_network is true."
  type        = string
  default     = "gke-agent-gov-sandbox-vpc"
}

variable "gke_subnet_cidr" {
  description = "Primary CIDR range for the GKE nodes subnet."
  type        = string
  default     = "10.20.0.0/20"
}

variable "proxy_only_subnet_cidr" {
  description = "CIDR range for the REGIONAL_MANAGED_PROXY subnet required by regional ALB and Secure Web Proxy."
  type        = string
  default     = "10.10.0.0/24"
}

# ---------------------------------------------------------------------------
# Safe-by-default opt-in flags (ALL default to false -> zero billable resources)
# ---------------------------------------------------------------------------

variable "enable_required_apis" {
  description = "Opt-in: enable Google Cloud APIs needed for GKE Agent Governance (container, networkservices, networksecurity, serviceextensions, modelarmor, certificatemanager, privateca)."
  type        = bool
  default     = false
}

variable "enable_vpc_network" {
  description = "Opt-in: create a dedicated non-production VPC network and primary subnet for lab testing."
  type        = bool
  default     = false
}

variable "enable_proxy_only_subnet" {
  description = "Opt-in: create the REGIONAL_MANAGED_PROXY subnet required for GKE Gateway (regional ALB) and Secure Web Proxy. Requires enable_vpc_network = true."
  type        = bool
  default     = false
}

variable "enable_sandbox_gke_cluster" {
  description = "Opt-in (BILLABLE): create a minimal Autopilot/Standard sandbox GKE cluster placeholder reference. Keep false unless you explicitly accept GKE charges."
  type        = bool
  default     = false
}

variable "gke_cluster_name" {
  description = "Sandbox GKE cluster name used only if enable_sandbox_gke_cluster = true."
  type        = string
  default     = "gke-agent-gov-sandbox"
}
