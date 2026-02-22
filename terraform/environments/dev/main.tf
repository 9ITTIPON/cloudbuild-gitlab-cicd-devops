# ==============================================================================
# Environment: dev
# Root Terraform configuration that composes the gcp-cicd and gitlab-trigger
# modules. Duplicate this directory for staging/prod and update terraform.tfvars.
# ==============================================================================

terraform {
  required_version = ">= 1.5.0"

  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 5.0"
    }
  }

  # Remote state – uncomment after creating the bucket
  # backend "gcs" {
  #   bucket = "<YOUR_PROJECT_ID>-tf-state"
  #   prefix = "terraform/dev"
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

  # Connection Automation
  enable_connection_automation    = var.enable_connection_automation
  connection_name                 = var.connection_name
  gitlab_repo_url                 = var.gitlab_repo_url
  gitlab_authorizer_token         = var.gitlab_authorizer_token
  gitlab_read_authorizer_token    = var.gitlab_read_authorizer_token

  # Manual resource (if automation is off)
  gitlab_saas_repository_resource = var.gitlab_saas_repository_resource

  # CE / EE only
  gitlab_host          = var.gitlab_host
  webhook_secret_value = var.webhook_secret_value

  # Substitutions passed to cloudbuild.yaml
  artifact_registry_region = var.region
  artifact_registry_name   = module.gcp_cicd.artifact_registry_id
  image_name               = var.image_name
  environment              = var.environment
  bq_dataset_id            = var.bq_dataset_id
  bq_table_id              = var.bq_table_id
  cloudbuild_service_account = var.cloudbuild_service_account

  depends_on = [module.gcp_cicd]
}
