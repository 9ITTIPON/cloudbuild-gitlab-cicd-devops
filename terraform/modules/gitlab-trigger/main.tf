# ==============================================================================
# Module: gitlab-trigger
# Creates a Cloud Build trigger that reacts to GitLab push events.
# Supports three GitLab deployment types via var.gitlab_type:
#   "saas" – gitlab.com (uses 2nd-gen Cloud Build repo connection)
#   "ce"   – Self-hosted GitLab Community Edition (Webhook-based)
#   "ee"   – Self-hosted GitLab Enterprise Edition  (Webhook-based)
# ==============================================================================

terraform {
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 5.0"
    }
  }
}

# ── GitLab Connection Automation (v2) ──────────────────────────────────────────
# Creates the connection and repository link automatically using PATs.

resource "google_secret_manager_secret" "gitlab_pat" {
  count = var.enable_connection_automation ? 1 : 0
  project   = var.project_id
  secret_id = "${var.connection_name}-pat"
  replication {
    auto {}
  }
}

resource "google_secret_manager_secret_version" "gitlab_pat_val" {
  count = var.enable_connection_automation ? 1 : 0
  secret      = google_secret_manager_secret.gitlab_pat[0].id
  secret_data = var.gitlab_authorizer_token
}

resource "google_secret_manager_secret" "gitlab_read_pat" {
  count = var.enable_connection_automation ? 1 : 0
  project   = var.project_id
  secret_id = "${var.connection_name}-read-pat"
  replication {
    auto {}
  }
}

resource "google_secret_manager_secret_version" "gitlab_read_pat_val" {
  count = var.enable_connection_automation ? 1 : 0
  secret      = google_secret_manager_secret.gitlab_read_pat[0].id
  secret_data = var.gitlab_read_authorizer_token
}

resource "google_secret_manager_secret" "webhook_token" {
  count = var.enable_connection_automation ? 1 : 0
  project   = var.project_id
  secret_id = "${var.connection_name}-webhook-token"
  replication {
    auto {}
  }
}

resource "google_secret_manager_secret_version" "webhook_token_val" {
  count = var.enable_connection_automation ? 1 : 0
  secret      = google_secret_manager_secret.webhook_token[0].id
  secret_data = "gitlab-webhook-token-stable" # Stable token to avoid constant replacement
}

# Grant Cloud Build SA access to these secrets
resource "google_secret_manager_secret_iam_member" "cb_sa_secret_access" {
  for_each = var.enable_connection_automation ? {
    pat      = google_secret_manager_secret.gitlab_pat[0].id,
    read_pat = google_secret_manager_secret.gitlab_read_pat[0].id,
    webhook  = google_secret_manager_secret.webhook_token[0].id
  } : {}

  project   = var.project_id
  secret_id = each.value
  role      = "roles/secretmanager.secretAccessor"
  member    = "serviceAccount:service-${data.google_project.project.number}@gcp-sa-cloudbuild.iam.gserviceaccount.com"
}

data "google_project" "project" {
  project_id = var.project_id
}

resource "google_cloudbuildv2_connection" "gitlab" {
  count = var.enable_connection_automation ? 1 : 0

  project  = var.project_id
  location = var.region
  name     = var.connection_name

  gitlab_config {
    authorizer_credential {
      user_token_secret_version = google_secret_manager_secret_version.gitlab_pat_val[0].id
    }
    read_authorizer_credential {
      user_token_secret_version = google_secret_manager_secret_version.gitlab_read_pat_val[0].id
    }
    webhook_secret_secret_version = google_secret_manager_secret_version.webhook_token_val[0].id
  }

  lifecycle {
    # GitLab config fields force replacement, which fails if repos are connected.
    # Ignore changes to allow stable operation after initial connection.
    ignore_changes = [gitlab_config]
  }

  depends_on = [google_secret_manager_secret_iam_member.cb_sa_secret_access]
}

resource "google_cloudbuildv2_repository" "repo" {
  count = var.enable_connection_automation ? 1 : 0

  project           = var.project_id
  location          = var.region
  name              = var.trigger_name
  parent_connection = google_cloudbuildv2_connection.gitlab[0].name
  remote_uri        = var.gitlab_repo_url
}

# ── GitLab.com (SaaS) — 2nd-gen repository connection ────────────────────────
resource "google_cloudbuild_trigger" "saas" {
  count = var.gitlab_type == "saas" ? 1 : 0

  project     = var.project_id
  name        = "${var.trigger_name}-saas"
  description = "Trigger on push to ${var.branch_pattern} (gitlab.com)"
  location    = var.region

  repository_event_config {
    # Use the automated repo resource if enabled, otherwise use the manual variable
    repository = var.enable_connection_automation ? google_cloudbuildv2_repository.repo[0].id : var.gitlab_saas_repository_resource
    push {
      branch = var.branch_pattern
    }
  }

  filename            = var.cloudbuild_config_file
  service_account     = "projects/${var.project_id}/serviceAccounts/${var.cloudbuild_service_account}"

  substitutions = merge(
    {
      _REGION      = var.artifact_registry_region
      _REPOSITORY  = var.artifact_registry_name
      _IMAGE_NAME  = var.image_name
      _ENVIRONMENT = var.environment
      _BQ_DATASET  = var.bq_dataset_id
      _BQ_TABLE    = var.bq_table_id
    },
    var.additional_substitutions
  )
}

# ── Self-hosted GitLab (CE / EE) — Webhook trigger ───────────────────────────
# A Secret Manager secret holds the webhook token.
# The webhook URL is printed as an output for you to configure in GitLab.

resource "google_secret_manager_secret" "webhook_secret" {
  count = contains(["ce", "ee"], var.gitlab_type) ? 1 : 0

  project   = var.project_id
  secret_id = "${var.trigger_name}-webhook-secret"

  replication {
    auto {}
  }
}

resource "google_secret_manager_secret_version" "webhook_secret_value" {
  count = contains(["ce", "ee"], var.gitlab_type) ? 1 : 0

  secret      = google_secret_manager_secret.webhook_secret[0].id
  secret_data = var.webhook_secret_value

  lifecycle {
    ignore_changes = [secret_data] # Allow rotation without Terraform plan diff
  }
}

resource "google_cloudbuild_trigger" "webhook" {
  count = contains(["ce", "ee"], var.gitlab_type) ? 1 : 0

  project     = var.project_id
  name        = "${var.trigger_name}-${var.gitlab_type}"
  description = "Webhook trigger for GitLab ${upper(var.gitlab_type)} → ${var.gitlab_host}"
  location    = var.region

  webhook_config {
    secret = google_secret_manager_secret_version.webhook_secret_value[0].id
  }

  # Filter on branch via CEL expression
  filter = "push.ref.matches('refs/heads/${var.branch_pattern}')"

  filename        = var.cloudbuild_config_file
  service_account = "projects/${var.project_id}/serviceAccounts/${var.cloudbuild_service_account}"

  substitutions = merge(
    {
      _REGION      = var.artifact_registry_region
      _REPOSITORY  = var.artifact_registry_name
      _IMAGE_NAME  = var.image_name
      _ENVIRONMENT = var.environment
      _BQ_DATASET  = var.bq_dataset_id
      _BQ_TABLE    = var.bq_table_id
    },
    var.additional_substitutions
  )

  depends_on = [google_secret_manager_secret_version.webhook_secret_value]
}
