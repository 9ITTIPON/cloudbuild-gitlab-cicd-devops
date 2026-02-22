# ==============================================================================
# Module: gcp-cicd
# Provisions core GCP resources needed for Cloud Build CI/CD
# ==============================================================================

terraform {
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 5.0"
    }
  }
}

# ── Enable required GCP APIs ──────────────────────────────────────────────────
locals {
  required_apis = [
    "cloudbuild.googleapis.com",
    "artifactregistry.googleapis.com",
    "storage-component.googleapis.com",
    "bigquery.googleapis.com",
    "secretmanager.googleapis.com",
    "logging.googleapis.com",
  ]
}

resource "google_project_service" "apis" {
  for_each = toset(local.required_apis)

  project                    = var.project_id
  service                    = each.value
  disable_dependent_services = false
  disable_on_destroy         = false
}

# ── Artifact Registry (Docker) ────────────────────────────────────────────────
resource "google_artifact_registry_repository" "docker" {
  project       = var.project_id
  location      = var.region
  repository_id = var.artifact_registry_name
  format        = "DOCKER"
  description   = "Docker repository for ${var.project_id} CI/CD pipeline"

  depends_on = [google_project_service.apis]
}

# ── GCS Bucket – Build Artifacts ─────────────────────────────────────────────
resource "google_storage_bucket" "build_artifacts" {
  project                     = var.project_id
  name                        = "${var.project_id}-build-artifacts"
  location                    = var.region
  force_destroy               = false
  uniform_bucket_level_access = true

  lifecycle_rule {
    action { type = "Delete" }
    condition { age = var.artifact_retention_days }
  }

  depends_on = [google_project_service.apis]
}

# ── BigQuery Dataset ──────────────────────────────────────────────────────────
resource "google_bigquery_dataset" "etl" {
  project                    = var.project_id
  dataset_id                 = var.bq_dataset_id
  friendly_name              = "ETL Pipeline Results"
  description                = "Stores ETL pipeline output rows"
  location                   = var.bq_location
  delete_contents_on_destroy = false

  depends_on = [google_project_service.apis]
}

# ── BigQuery Table ────────────────────────────────────────────────────────────
resource "google_bigquery_table" "etl_results" {
  project    = var.project_id
  dataset_id = google_bigquery_dataset.etl.dataset_id
  table_id   = var.bq_table_id

  deletion_protection = false

  schema = jsonencode([
    { name = "id",           type = "INTEGER",   mode = "REQUIRED", description = "Transaction ID" },
    { name = "customer",     type = "STRING",    mode = "REQUIRED", description = "Customer name" },
    { name = "amount",       type = "INTEGER",   mode = "REQUIRED", description = "Original amount" },
    { name = "status",       type = "STRING",    mode = "REQUIRED", description = "Transaction status" },
    { name = "amount_usd",   type = "INTEGER",   mode = "NULLABLE", description = "Amount in USD" },
    { name = "amount_thb",   type = "INTEGER",   mode = "NULLABLE", description = "Amount in THB" },
    { name = "processed_at", type = "TIMESTAMP", mode = "NULLABLE", description = "Record processing time" },
    { name = "pipeline_run", type = "TIMESTAMP", mode = "NULLABLE", description = "ETL pipeline run time" },
    { name = "source",       type = "STRING",    mode = "NULLABLE", description = "Data source name" },
  ])
}

# ── IAM Bindings for Cloud Build Service Account ──────────────────────────────
locals {
  iam_roles = [
    "roles/artifactregistry.writer",
    "roles/storage.objectAdmin",
    "roles/logging.logWriter",
    "roles/bigquery.dataEditor",
    "roles/bigquery.jobUser",
  ]
}

resource "google_project_iam_member" "cloudbuild_roles" {
  for_each = toset(local.iam_roles)

  project = var.project_id
  role    = each.value
  member  = "serviceAccount:${var.cloudbuild_service_account}"

  depends_on = [google_project_service.apis]
}
