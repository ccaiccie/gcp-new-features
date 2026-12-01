variable "project_id" {
  description = "Non-production Google Cloud project ID for sandbox testing only."
  type        = string
  default     = "example-sandbox-project-id"
}

variable "region" {
  description = "Google Cloud region used for optional regional Internet NEG resources."
  type        = string
  default     = "us-central1"
}

variable "name_prefix" {
  description = "Prefix for all lab resources."
  type        = string
  default     = "lab-inet-neg"
}

variable "external_backend_fqdn" {
  description = "Publicly resolvable test FQDN for the external backend (never point at a production origin)."
  type        = string
  default     = "example.com"
}

variable "external_backend_port" {
  description = "Port on the external backend (443 recommended for HTTPS/HTTP2)."
  type        = number
  default     = 443
}

variable "backend_protocol" {
  description = "Protocol from the load balancer to the Internet NEG backend (HTTP, HTTPS, or HTTP2)."
  type        = string
  default     = "HTTPS"

  validation {
    condition     = contains(["HTTP", "HTTPS", "HTTP2"], var.backend_protocol)
    error_message = "backend_protocol must be one of HTTP, HTTPS, or HTTP2 per official Google Cloud docs."
  }
}

variable "load_balancing_scheme" {
  description = "Load balancing scheme for the global backend service (EXTERNAL for classic ALB or EXTERNAL_MANAGED for global external ALB)."
  type        = string
  default     = "EXTERNAL"

  validation {
    condition     = contains(["EXTERNAL", "EXTERNAL_MANAGED"], var.load_balancing_scheme)
    error_message = "load_balancing_scheme must be EXTERNAL or EXTERNAL_MANAGED."
  }
}

variable "custom_host_header" {
  description = "Optional Host header value sent to the external backend when enable_custom_request_header is true."
  type        = string
  default     = "example.com"
}

variable "enable_global_internet_neg" {
  description = "Opt-in flag to create the Global Internet NEG and its single INTERNET_FQDN_PORT endpoint. Defaults to false."
  type        = bool
  default     = false
}

variable "enable_global_lb_frontend" {
  description = "Opt-in flag to create the global backend service, URL map, HTTP target proxy, reserved Premium external IP, and forwarding rule. Requires enable_global_internet_neg = true. Defaults to false."
  type        = bool
  default     = false
}

variable "enable_cdn" {
  description = "Opt-in flag to enable Cloud CDN on the global backend service. Defaults to false."
  type        = bool
  default     = false
}

variable "enable_custom_request_header" {
  description = "Opt-in flag to add a custom Host request header on the global backend service. Defaults to false."
  type        = bool
  default     = false
}

variable "enable_regional_internet_neg" {
  description = "Opt-in flag to create a Regional Internet NEG (INTERNET_FQDN_PORT) for Envoy-based regional load balancers. Defaults to false."
  type        = bool
  default     = false
}
