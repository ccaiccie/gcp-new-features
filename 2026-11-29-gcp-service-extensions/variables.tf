variable "project_id" {
  description = "Google Cloud project ID. Replace with your own sandbox project only when opting in."
  type        = string
  default     = "your-gcp-project-id"
}

variable "region" {
  description = "Google Cloud region for the regional internal Application Load Balancer and extensions."
  type        = string
  default     = "us-west1"
}

variable "prefix" {
  description = "Name prefix for lab resources."
  type        = string
  default     = "svc-ext-lab"
}

variable "enable_load_balancer" {
  description = "Safe-by-default gate. Keep false so a default apply creates zero billable load-balancer resources."
  type        = bool
  default     = false
}

variable "enable_service_extension" {
  description = "Safe-by-default gate for the LbTrafficExtension resource. Requires enable_load_balancer = true."
  type        = bool
  default     = false
}

variable "enable_route_extension" {
  description = "Optional gate for the LbRouteExtension resource. Requires enable_load_balancer = true."
  type        = bool
  default     = false
}

variable "enable_authz_extension" {
  description = "Optional gate for the AuthzExtension resource. Requires enable_load_balancer = true."
  type        = bool
  default     = false
}

variable "fail_open" {
  description = "How the proxy behaves if the callout fails or times out. Official default is false (fail closed with HTTP 500)."
  type        = bool
  default     = false
}

variable "callout_timeout" {
  description = "Timeout for each message on the callout stream (for example, 0.1s)."
  type        = string
  default     = "0.1s"
}

variable "callout_authority" {
  description = "The :authority header sent from Envoy to the callout service."
  type        = string
  default     = "ext.example.com"
}

variable "authz_wire_format" {
  description = "Wire format for the regional AuthzExtension: EXT_PROC_GRPC (default) or EXT_AUTHZ_GRPC."
  type        = string
  default     = "EXT_PROC_GRPC"

  validation {
    condition     = contains(["EXT_PROC_GRPC", "EXT_AUTHZ_GRPC"], var.authz_wire_format)
    error_message = "authz_wire_format must be EXT_PROC_GRPC or EXT_AUTHZ_GRPC."
  }
}

variable "callout_backend_service_self_link" {
  description = "Optional self_link of an existing same-project HTTP2 callout backend service. Leave empty to use the lab HTTP2 backend service."
  type        = string
  default     = ""
}
