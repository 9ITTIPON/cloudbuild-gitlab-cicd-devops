output "trigger_id" {
  description = "Cloud Build trigger ID"
  value = (
    var.gitlab_type == "saas"
    ? (length(google_cloudbuild_trigger.saas) > 0 ? google_cloudbuild_trigger.saas[0].trigger_id : "")
    : (length(google_cloudbuild_trigger.webhook) > 0 ? google_cloudbuild_trigger.webhook[0].trigger_id : "")
  )
}

output "trigger_name" {
  description = "Cloud Build trigger name"
  value = (
    var.gitlab_type == "saas"
    ? (length(google_cloudbuild_trigger.saas) > 0 ? google_cloudbuild_trigger.saas[0].name : "")
    : (length(google_cloudbuild_trigger.webhook) > 0 ? google_cloudbuild_trigger.webhook[0].name : "")
  )
}

output "webhook_url" {
  description = <<-EOT
    Webhook URL to configure in your self-hosted GitLab (CE/EE) project settings.
    Navigate to: Settings > Webhooks > Add webhook.
    Only populated when gitlab_type is 'ce' or 'ee'.
  EOT
  value = (
    contains(["ce", "ee"], var.gitlab_type) && length(google_cloudbuild_trigger.webhook) > 0
    ? "https://cloudbuild.googleapis.com/v1/projects/${var.project_id}/locations/${var.region}/triggers/${google_cloudbuild_trigger.webhook[0].trigger_id}:webhook?key=AIzaSy..."
    : ""
  )
  sensitive = false
}

output "webhook_secret_name" {
  description = "Secret Manager secret name holding the webhook token (CE/EE only)"
  value = (
    contains(["ce", "ee"], var.gitlab_type) && length(google_secret_manager_secret.webhook_secret) > 0
    ? google_secret_manager_secret.webhook_secret[0].name
    : ""
  )
}

output "repository_resource_name" {
  description = "The full resource name of the automated GitLab repository link"
  value       = var.enable_connection_automation ? google_cloudbuildv2_repository.repo[0].id : ""
}
