variable "project_id" {
  description = "Google Cloud project ID for lab validation (never point at a production project)."
  type        = string
  default     = "example-lab-project-id"
}

variable "region" {
  description = "Google Cloud region used when creating the optional regional health check."
  type        = string
  default     = "us-central1"
}

variable "name_prefix" {
  description = "Prefix applied to lab health check names."
  type        = string
  default     = "lab-hc-log"
}

variable "enable_global_health_check" {
  description = "Opt-in flag to create a global HTTP health check. Defaults to false (zero resources created)."
  type        = bool
  default     = false
}

variable "enable_regional_health_check" {
  description = "Opt-in flag to create a regional TCP health check. Defaults to false (zero resources created)."
  type        = bool
  default     = false
}

variable "enable_health_check_logging" {
  description = "Opt-in flag to enable Cloud Logging (log_config.enable) on created lab health checks. Defaults to false."
  type        = bool
  default     = false
}

variable "check_interval_sec" {
  description = "Seconds from the start of one probe to the start of the next probe (official default: 5)."
  type        = number
  default     = 5
}

variable "timeout_sec" {
  description = "Seconds Google Cloud waits for a probe response; must be <= check_interval_sec (official default: 5)."
  type        = number
  default     = 5
}

variable "healthy_threshold" {
  description = "Sequential successful probes required to mark a backend HEALTHY (official default: 2)."
  type        = number
  default     = 2
}

variable "unhealthy_threshold" {
  description = "Sequential failed probes required to mark a backend UNHEALTHY (official default: 2)."
  type        = number
  default     = 2
}

variable "http_port" {
  description = "TCP port for the optional global HTTP health check."
  type        = number
  default     = 80
}

variable "http_request_path" {
  description = "Request path for the optional global HTTP health check."
  type        = string
  default     = "/healthz"
}

variable "tcp_port" {
  description = "TCP port for the optional regional TCP health check."
  type        = number
  default     = 8080
}
