variable "project_id" {
  description = "GCP Project ID"
  type        = string
}

variable "region" {
  description = "GCP region for Artifact Registry and GCS bucket"
  type        = string
  default     = "asia-southeast3"
}

variable "artifact_registry_name" {
  description = "Name of the Artifact Registry Docker repository"
  type        = string
  default     = "etl-pipeline-images"
}

variable "bq_dataset_id" {
  description = "BigQuery dataset ID for ETL results"
  type        = string
  default     = "etl_demo"
}

variable "bq_table_id" {
  description = "BigQuery table ID for ETL results"
  type        = string
  default     = "etl_results"
}

variable "bq_location" {
  description = "BigQuery dataset location (multi-region or region)"
  type        = string
  default     = "asia-southeast1"
}

variable "artifact_retention_days" {
  description = "Number of days to retain build artifacts in GCS before deletion"
  type        = number
  default     = 30
}

variable "cloudbuild_service_account" {
  description = "Email of the Cloud Build service account to grant IAM roles to"
  type        = string
}
