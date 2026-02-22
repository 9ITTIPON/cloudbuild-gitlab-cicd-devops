# ==============================================================================
# Environment: prod
# Root Terraform configuration.
# ==============================================================================

terraform {
  required_version = ">= 1.5.0"

  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 5.0"
    }
  }

  # HIGHLY RECOMMENDED for Prod: Use a remote GCS backend
  # backend "gcs" {
  #   bucket = "cloud-run-mini-devop-prod-tf-state"
  #   prefix = "terraform/prod"
  # }
}

provider "google" {
  project = var.project_id
  region  = var.region
}

# ── Module 1: Core GCP Resources ─────────────────────────────────────────────
module "gcp_cicd" {
  source = "../../modules/gcp-cicd"

  project_id                 = var.project_id
  region                     = var.region
  artifact_registry_name     = var.artifact_registry_name
  bq_dataset_id              = var.bq_dataset_id
  bq_table_id                = var.bq_table_id
  bq_location                = var.bq_location
  artifact_retention_days    = var.artifact_retention_days
  cloudbuild_service_account = var.cloudbuild_service_account
}

# ── Module 2: Cloud Build Trigger (GitLab) ────────────────────────────────────
module "gitlab_trigger" {
  source = "../../modules/gitlab-trigger"

  project_id   = var.project_id
  region       = var.region
  gitlab_type  = var.gitlab_type
  trigger_name = var.trigger_name
  branch_pattern = var.branch_pattern

  # Example if prod uses gitlab.com
  gitlab_saas_repository_resource = var.gitlab_saas_repository_resource

  # Substitutions
  artifact_registry_region = var.region
  artifact_registry_name   = module.gcp_cicd.artifact_registry_id
  image_name               = var.image_name
  environment              = "prod"
  bq_dataset_id            = var.bq_dataset_id
  bq_table_id              = var.bq_table_id
  cloudbuild_service_account = var.cloudbuild_service_account

  depends_on = [module.gcp_cicd]
}
