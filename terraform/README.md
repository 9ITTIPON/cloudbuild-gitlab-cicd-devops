# Terraform Provisioning for GitLab CI/CD on GCP

This folder contains Terraform configurations to provision all necessary GCP resources for the ETL pipeline's CI/CD.
(Last updated: 2026-02-22)

## Structure

- `modules/`: Reusable modules for GCP resources and GitLab triggers.
  - `gcp-cicd/`: Core resources (APIs, AR, GCS, BigQuery, IAM).
  - `gitlab-trigger/`: Cloud Build triggers supporting SaaS, CE, and EE.
- `environments/`: Environment-specific configurations (dev, staging, prod).

## Prerequisites

1.  **Terraform CLI**: Installed on your local machine.
2.  **gcloud CLI**: Authenticated with `gcloud auth application-default login`.
3.  **GCP Project**: An existing project ID.

## Usage (Dev Environment)

1.  Navigate to the dev environment:
    ```bash
    cd terraform/environments/dev
    ```

2.  Initialize Terraform:
    ```bash
    terraform init
    ```

3.  Review and update `terraform.tfvars`:
    - Set `project_id`, `region`, and `cloudbuild_service_account`.
    - Set `gitlab_type` (`saas`, `ce`, or `ee`).
    - If using `saas`, provide `gitlab_saas_repository_resource`.
    - If using `ce`/`ee`, provide `gitlab_host` and `webhook_secret_value`.

4.  Plan and Apply:
    ```bash
    terraform plan -var-file=terraform.tfvars
    terraform apply -var-file=terraform.tfvars
    ```

## Multi-GitLab Support

The `gitlab-trigger` module handles different GitLab variants:

- **SaaS (gitlab.com)**: Uses the 2nd-gen Cloud Build repository connection.
- **CE/EE (Self-hosted)**: Uses Webhook-based triggers. The module outputs a `webhook_url` that you must configure in GitLab (Settings > Webhooks).

## Security Note

The `terraform.tfvars` file is excluded from Git via `.gitignore` to prevent secret leakage. Always use a remote backend (like GCS) for production state storage.
