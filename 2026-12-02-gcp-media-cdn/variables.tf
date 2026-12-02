variable "project_id" {
  description = "Google Cloud project ID. Only used when one or more enable_* flags are set to true."
  type        = string
  default     = "example-media-cdn-project"
}

variable "enable_required_apis" {
  description = "Opt-in flag to enable Network Services and Certificate Manager APIs. Defaults to false."
  type        = bool
  default     = false
}

variable "enable_origin" {
  description = "Opt-in flag to create the primary Media CDN EdgeCacheOrigin resource. Defaults to false."
  type        = bool
  default     = false
}

variable "enable_failover_origin" {
  description = "Opt-in flag to create an optional secondary failover EdgeCacheOrigin. Requires enable_origin = true. Defaults to false."
  type        = bool
  default     = false
}

variable "enable_keyset" {
  description = "Opt-in flag to create an optional EdgeCacheKeyset for signed requests. Defaults to false."
  type        = bool
  default     = false
}

variable "enable_service" {
  description = "Opt-in flag to create the billable Media CDN EdgeCacheService resource. Requires enable_origin = true. Defaults to false."
  type        = bool
  default     = false
}

variable "origin_name" {
  description = "Name of the primary EdgeCacheOrigin resource."
  type        = string
  default     = "lab-media-origin"
}

variable "origin_address" {
  description = "Origin address (for example, a Cloud Storage bucket URI gs://bucket-name/ or an external FQDN)."
  type        = string
  default     = "gs://example-media-cdn-bucket/"
}

variable "failover_origin_name" {
  description = "Name of the optional secondary failover EdgeCacheOrigin resource."
  type        = string
  default     = "lab-media-failover-origin"
}

variable "failover_origin_address" {
  description = "Address of the optional failover origin."
  type        = string
  default     = "origin-backup.example.com"
}

variable "service_name" {
  description = "Name of the EdgeCacheService resource."
  type        = string
  default     = "lab-media-service"
}

variable "service_hostnames" {
  description = "Bring-your-own (BYO) hostnames served by the EdgeCacheService."
  type        = list(string)
  default     = ["media.example.com"]
}

variable "keyset_name" {
  description = "Name of the optional EdgeCacheKeyset resource."
  type        = string
  default     = "lab-media-keyset"
}

variable "public_key_id" {
  description = "Identifier for the Ed25519 public key entry inside EdgeCacheKeyset."
  type        = string
  default     = "key-rotation-slot-1"
}

variable "public_key_value" {
  description = "URL-safe base64-encoded Ed25519 public key (43 or 44 chars). Replace with your own generated public key before setting enable_keyset = true."
  type        = string
  default     = "REPLACE_WITH_URL_SAFE_BASE64_ED25519_PUBKEY="
}

variable "edge_ssl_certificates" {
  description = "Optional list of Certificate Manager certificate resource IDs with scope EDGE_CACHE (up to 5 per service)."
  type        = list(string)
  default     = []
}

variable "edge_security_policy" {
  description = "Optional Google Cloud Armor edge security policy self-link attached to the EdgeCacheService."
  type        = string
  default     = null
}

variable "log_sample_rate" {
  description = "Request logging sample rate between 0.0 and 1.0."
  type        = number
  default     = 1.0
}
