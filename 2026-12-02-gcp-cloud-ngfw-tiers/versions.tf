terraform {
  required_version = ">= 1.5.0"

  required_providers {
    google = {
      source  = "hashicorp/google"
      version = ">= 6.20.0"
    }
  }
}

# user_project_override lets organization-scoped Cloud NGFW Enterprise
# resources (firewall endpoints and security profiles) use this project for
# API quota and billing when enable_enterprise_ips is true.
provider "google" {
  project               = var.project_id
  region                = var.region
  zone                  = var.zone
  billing_project       = var.billing_project_id != "" ? var.billing_project_id : var.project_id
  user_project_override = true
}
