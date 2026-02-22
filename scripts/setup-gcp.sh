#!/bin/bash
# Script to configure GCP resources for Cloud Build

set -e

PROJECT_ID="cloud-run-mini-devop"
REGION="asia-southeast3"
REPO_NAME="devops-gcp-etl-pipeline-test"
SERVICE_ACCOUNT="cloudbuild-gitlab-cdcd-99@cloud-run-mini-devop.iam.gserviceaccount.com"

echo "============================================"
echo "🔧 Setting up GCP Resources for Cloud Build"
echo "============================================"
echo "Project: $PROJECT_ID"
echo "Region: $REGION"
echo "Service Account: $SERVICE_ACCOUNT"
echo "============================================"

# 1. Enable Required APIs
echo "[1/3] Enabling required APIs..."
gcloud services enable \
    cloudbuild.googleapis.com \
    artifactregistry.googleapis.com \
    storage-component.googleapis.com \
    --project=$PROJECT_ID

# 2. Create Artifact Registry Repository
echo "[2/3] Creating Artifact Registry repository ($REPO_NAME)..."
if ! gcloud artifacts repositories describe $REPO_NAME --location=$REGION --project=$PROJECT_ID &>/dev/null; then
    gcloud artifacts repositories create $REPO_NAME \
        --repository-format=docker \
        --location=$REGION \
        --description="Docker repository for ETL pipeline images" \
        --project=$PROJECT_ID
    echo "✅ Repository created successfully."
else
    echo "✅ Repository already exists."
fi

# 3. Grant IAM Roles to Cloud Build Service Account
echo "[3/3] Granting IAM roles to Service Account..."

ROLES=(
    "roles/artifactregistry.writer"
    "roles/storage.objectAdmin"
    "roles/logging.logWriter"
)

for ROLE in "${ROLES[@]}"; do
    echo "Granting $ROLE..."
    gcloud projects add-iam-policy-binding $PROJECT_ID \
        --member="serviceAccount:$SERVICE_ACCOUNT" \
        --role="$ROLE" \
        --condition=None
done

echo "============================================"
echo "🎉 Setup completed successfully!"
echo "============================================"
