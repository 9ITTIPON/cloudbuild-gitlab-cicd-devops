variable "project_id" {
  description = "GCP Project ID"
  type        = string
}

variable "region" {
  description = "GCP region"
  type        = string
  default     = "asia-southeast3"
}

variable "cloudbuild_service_account" {
  description = "Email of the Cloud Build service account"
  type        = string
}

# ── Artifact Registry ─────────────────────────────────────────────────────────
variable "artifact_registry_name" {
  description = "Artifact Registry Docker repository name"
  type        = string
  default     = "devops-gcp-etl-pipeline-test"
}

variable "artifact_retention_days" {
  description = "Days to keep build artifacts in GCS"
  type        = number
  default     = 30
}

# ── BigQuery ──────────────────────────────────────────────────────────────────
variable "bq_dataset_id" {
  description = "BigQuery dataset ID"
  type        = string
  default     = "etl_demo"
}

variable "bq_table_id" {
  description = "BigQuery table ID"
  type        = string
  default     = "etl_results"
}

variable "bq_location" {
  description = "BigQuery dataset location"
  type        = string
  default     = "asia-southeast1"
}

# ── Docker Image ──────────────────────────────────────────────────────────────
variable "image_name" {
  description = "Docker image name"
  type        = string
  default     = "etl-app"
}

variable "environment" {
  description = "Environment label (dev / staging / prod)"
  type        = string
  default     = "dev"
}

# ── GitLab Trigger ────────────────────────────────────────────────────────────
variable "gitlab_type" {
  description = "GitLab variant: 'saas' (gitlab.com), 'ce' (Community Edition), or 'ee' (Enterprise Edition)"
  type        = string
  default     = "saas"

  validation {
    condition     = contains(["saas", "ce", "ee"], var.gitlab_type)
    error_message = "gitlab_type must be 'saas', 'ce', or 'ee'."
  }
}

variable "trigger_name" {
  description = "Base name for the Cloud Build trigger"
  type        = string
  default     = "gitlab-push-trigger"
}

variable "branch_pattern" {
  description = "Branch name or regex to trigger builds on"
  type        = string
  default     = "main"
}

# SaaS only
variable "gitlab_saas_repository_resource" {
  description = "2nd-gen Cloud Build repository resource name (SaaS only, manual)"
  type        = string
  default     = ""
}

# Connection Automation
variable "enable_connection_automation" {
  description = "Whether to automate the GitLab connection"
  type        = bool
  default     = false
}

variable "connection_name" {
  description = "Name for the v2 connection"
  type        = string
  default     = "gitlab-connection"
}

variable "gitlab_repo_url" {
  description = "HTTPS URL of the GitLab repo"
  type        = string
  default     = ""
}

variable "gitlab_authorizer_token" {
  description = "GitLab PAT (api scope)"
  type        = string
  default     = ""
  sensitive   = true
}

variable "gitlab_read_authorizer_token" {
  description = "GitLab PAT (read_api scope)"
  type        = string
  default     = ""
  sensitive   = true
}

# CE / EE only
variable "gitlab_host" {
  description = "Hostname of the self-hosted GitLab instance"
  type        = string
  default     = ""
}

variable "webhook_secret_value" {
  description = "Webhook secret token (CE/EE only). Sensitive – do not commit."
  type        = string
  default     = ""
  sensitive   = true
}
