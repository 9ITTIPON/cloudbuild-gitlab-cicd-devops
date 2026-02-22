variable "project_id" {
  description = "GCP Project ID"
  type        = string
}

variable "region" {
  description = "GCP region for Cloud Build trigger"
  type        = string
  default     = "asia-southeast3"
}

# ── GitLab Type ───────────────────────────────────────────────────────────────
variable "gitlab_type" {
  description = <<-EOT
    Type of GitLab deployment. Must be one of:
      "saas" – gitlab.com (managed, uses 2nd-gen Cloud Build repository connection)
      "ce"   – Self-hosted GitLab Community Edition (webhook-based)
      "ee"   – Self-hosted GitLab Enterprise Edition (webhook-based)
  EOT
  type        = string
  default     = "saas"

  validation {
    condition     = contains(["saas", "ce", "ee"], var.gitlab_type)
    error_message = "gitlab_type must be one of: 'saas', 'ce', 'ee'."
  }
}

# ── GitLab SaaS (gitlab.com) settings ────────────────────────────────────────
variable "gitlab_saas_repository_resource" {
  description = <<-EOT
    Full resource name of the Cloud Build connected GitLab repository (2nd-gen).
    Required only if gitlab_type = "saas" and automations ARE NOT used.
  EOT
  type        = string
  default     = ""
}

# ── GitLab Connection Automation ──────────────────────────────────────────────
variable "enable_connection_automation" {
  description = "Set to true to create the v2 connection and repository resources automatically"
  type        = bool
  default     = false
}

variable "connection_name" {
  description = "Name of the Cloud Build v2 connection"
  type        = string
  default     = "gitlab-connection"
}

variable "gitlab_repo_url" {
  description = "HTTPS URL of the GitLab repository (e.g. https://gitlab.com/user/repo.git)"
  type        = string
  default     = ""
}

variable "gitlab_authorizer_token" {
  description = "GitLab PAT with 'api' scope for connection authorization"
  type        = string
  default     = ""
  sensitive   = true
}

variable "gitlab_read_authorizer_token" {
  description = "GitLab PAT with 'read_api' scope for connection read authorization"
  type        = string
  default     = ""
  sensitive   = true
}

# ── Self-hosted GitLab (CE / EE) settings ────────────────────────────────────
variable "gitlab_host" {
  description = "Hostname of the self-hosted GitLab instance (e.g. gitlab.example.com). Used for documentation/labels only."
  type        = string
  default     = ""
}

variable "webhook_secret_value" {
  description = "The webhook secret token to store in Secret Manager. Required for ce/ee types. Keep this value out of Git."
  type        = string
  default     = ""
  sensitive   = true
}

# ── Shared trigger settings ───────────────────────────────────────────────────
variable "trigger_name" {
  description = "Base name for the Cloud Build trigger"
  type        = string
  default     = "gitlab-push-trigger"
}

variable "branch_pattern" {
  description = "Branch name or regex pattern to trigger on (e.g. 'main' or '^main$')"
  type        = string
  default     = "main"
}

variable "cloudbuild_config_file" {
  description = "Path to the Cloud Build YAML config file in the repository"
  type        = string
  default     = "cloudbuild.yaml"
}

variable "cloudbuild_service_account" {
  description = "Email of the Cloud Build service account"
  type        = string
}

# ── Substitution variables ────────────────────────────────────────────────────
variable "artifact_registry_region" {
  description = "Region of the Artifact Registry repository"
  type        = string
  default     = "asia-southeast3"
}

variable "artifact_registry_name" {
  description = "Name of the Artifact Registry repository"
  type        = string
}

variable "image_name" {
  description = "Docker image name to build"
  type        = string
  default     = "etl-app"
}

variable "environment" {
  description = "Deployment environment label (e.g. dev, staging, prod)"
  type        = string
  default     = "dev"
}

variable "bq_dataset_id" {
  description = "BigQuery dataset ID passed as substitution"
  type        = string
  default     = "etl_demo"
}

variable "bq_table_id" {
  description = "BigQuery table ID passed as substitution"
  type        = string
  default     = "etl_results"
}

variable "additional_substitutions" {
  description = "Additional Cloud Build substitution variables to merge"
  type        = map(string)
  default     = {}
}
