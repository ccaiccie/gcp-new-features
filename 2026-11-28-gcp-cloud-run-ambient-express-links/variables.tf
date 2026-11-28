variable "project_id" {
  description = "Google Cloud project ID where the lab resources will be created."
  type        = string
}

variable "region" {
  description = "Google Cloud region for both the source and destination Cloud Run services (must be in the same project and region)."
  type        = string
  default     = "us-central1"
}

variable "source_service_name" {
  description = "Name of the source Cloud Run service that calls the destination via an express link."
  type        = string
  default     = "ambient-caller"
}

variable "destination_service_name" {
  description = "Name of the IAM-protected destination Cloud Run service."
  type        = string
  default     = "ambient-backend"
}

variable "source_image" {
  description = "Container image for the source service (build lab/src-caller into Artifact Registry for live HTTP verification, or use the default hello image)."
  type        = string
  default     = "us-docker.pkg.dev/cloudrun/container/hello:latest"
}

variable "destination_image" {
  description = "Container image for the destination service."
  type        = string
  default     = "us-docker.pkg.dev/cloudrun/container/hello:latest"
}

variable "express_link_name" {
  description = "Name of the Network Services express link (created via gcloud beta)."
  type        = string
  default     = "caller-to-backend-link"
}
