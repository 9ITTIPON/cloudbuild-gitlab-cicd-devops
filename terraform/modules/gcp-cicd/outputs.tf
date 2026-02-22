output "artifact_registry_url" {
  description = "Full URL of the Artifact Registry Docker repository"
  value       = "${var.region}-docker.pkg.dev/${var.project_id}/${google_artifact_registry_repository.docker.repository_id}"
}

output "artifact_registry_id" {
  description = "Repository ID"
  value       = google_artifact_registry_repository.docker.repository_id
}

output "build_artifacts_bucket" {
  description = "GCS bucket name for build artifacts"
  value       = google_storage_bucket.build_artifacts.name
}

output "bq_dataset_id" {
  description = "BigQuery dataset ID"
  value       = google_bigquery_dataset.etl.dataset_id
}

output "bq_table_id" {
  description = "BigQuery table ID"
  value       = google_bigquery_table.etl_results.table_id
}

output "bq_table_ref" {
  description = "Full BigQuery table reference (project.dataset.table)"
  value       = "${var.project_id}.${google_bigquery_dataset.etl.dataset_id}.${google_bigquery_table.etl_results.table_id}"
}
