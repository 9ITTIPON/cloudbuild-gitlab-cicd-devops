# ==============================================================================
# Environment: dev
# Configuration for remote state storage in GCS.
# ==============================================================================

# NOTE: The bucket must exist before this can be enabled.
# You can use the local backend initially, then migrate to GCS.

# terraform {
#   backend "gcs" {
#     bucket = "cloud-run-mini-devop-tf-state"
#     prefix = "terraform/dev"
#   }
# }
