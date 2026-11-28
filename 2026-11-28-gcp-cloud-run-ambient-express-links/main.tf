# Enable required APIs for Cloud Run ambient networking and express links (Preview)
resource "google_project_service" "required_apis" {
  for_each = toset([
    "run.googleapis.com",
    "networkservices.googleapis.com",
    "trafficdirector.googleapis.com",
  ])

  project            = var.project_id
  service            = each.value
  disable_on_destroy = false
}

# Dedicated service accounts (least-privilege service identities)
resource "google_service_account" "source_sa" {
  account_id   = "ambient-caller-sa"
  display_name = "Cloud Run Ambient Caller Service Identity"
  project      = var.project_id
}

resource "google_service_account" "destination_sa" {
  account_id   = "ambient-backend-sa"
  display_name = "Cloud Run Ambient Backend Service Identity"
  project      = var.project_id
}

# Ambient networking requires Traffic Director Client and Cloud Trace Agent
# on the source Cloud Run service identity. Without these roles, the service
# deploys but ambient networking features do not work.
resource "google_project_iam_member" "source_td_client" {
  project = var.project_id
  role    = "roles/trafficdirector.client"
  member  = "serviceAccount:${google_service_account.source_sa.email}"
}

resource "google_project_iam_member" "source_trace_agent" {
  project = var.project_id
  role    = "roles/cloudtrace.agent"
  member  = "serviceAccount:${google_service_account.source_sa.email}"
}

# Destination Cloud Run service: IAM-protected (no allUsers invoker binding),
# second-generation execution environment, scales to zero when idle.
resource "google_cloud_run_v2_service" "destination" {
  name                = var.destination_service_name
  location            = var.region
  project             = var.project_id
  ingress             = "INGRESS_TRAFFIC_ALL"
  deletion_protection = false

  template {
    execution_environment = "EXECUTION_ENVIRONMENT_GEN2"
    service_account       = google_service_account.destination_sa.email

    scaling {
      min_instance_count = 0
      max_instance_count = 2
    }

    containers {
      image = var.destination_image
      resources {
        limits = {
          cpu    = "1"
          memory = "512Mi"
        }
      }
    }
  }

  depends_on = [google_project_service.required_apis]
}

# Grant the source service identity Cloud Run Invoker on the destination service.
resource "google_cloud_run_v2_service_iam_member" "source_invokes_destination" {
  project  = var.project_id
  location = var.region
  name     = google_cloud_run_v2_service.destination.name
  role     = "roles/run.invoker"
  member   = "serviceAccount:${google_service_account.source_sa.email}"
}

# Source Cloud Run service: second-generation execution environment, scales to zero.
# Note: The hashicorp/google Terraform provider does not yet expose native arguments
# for ambient networking or express links (Preview). After `terraform apply`, run
# scripts/01-configure-ambient-and-link.sh to enable `--ambient-networking` with
# `--ambient-scope=global` and create the express link via `gcloud beta`.
resource "google_cloud_run_v2_service" "source" {
  name                = var.source_service_name
  location            = var.region
  project             = var.project_id
  ingress             = "INGRESS_TRAFFIC_ALL"
  deletion_protection = false

  template {
    execution_environment = "EXECUTION_ENVIRONMENT_GEN2"
    service_account       = google_service_account.source_sa.email

    scaling {
      min_instance_count = 0
      max_instance_count = 2
    }

    containers {
      image = var.source_image

      env {
        name  = "TARGET_HOST"
        value = "http://my-backend"
      }

      env {
        name  = "DESTINATION_URL"
        value = replace(google_cloud_run_v2_service.destination.uri, "https://", "http://")
      }

      resources {
        limits = {
          cpu    = "1"
          memory = "512Mi"
        }
      }
    }
  }

  depends_on = [
    google_project_service.required_apis,
    google_project_iam_member.source_td_client,
    google_project_iam_member.source_trace_agent,
  ]
}
