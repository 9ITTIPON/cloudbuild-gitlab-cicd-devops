#!/bin/bash
# Script to configure GCP resources for Cloud Build

set -e

PROJECT_ID="cloud-run-mini-devop"
REGION="asia-southeast3"
REPO_NAME="devops-gcp-etl-pipeline-test"
SERVICE_ACCOUNT="cloudbuild-gitlab-cdcd-99@cloud-run-mini-devop.iam.gserviceaccount.com"
BQ_DATASET="etl_demo"
BQ_LOCATION="asia-southeast1"

echo "============================================"
echo "🔧 Setting up GCP Resources for Cloud Build"
echo "============================================"
echo "Project: $PROJECT_ID"
echo "Region: $REGION"
echo "Service Account: $SERVICE_ACCOUNT"
echo "BigQuery Dataset: $BQ_DATASET"
echo "============================================"

# 1. Enable Required APIs
echo "[1/4] Enabling required APIs..."
gcloud services enable \
    cloudbuild.googleapis.com \
    artifactregistry.googleapis.com \
    storage-component.googleapis.com \
    bigquery.googleapis.com \
    --project=$PROJECT_ID

# 2. Create Artifact Registry Repository
echo "[2/4] Creating Artifact Registry repository ($REPO_NAME)..."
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

# 3. Create BigQuery Dataset
echo "[3/4] Creating BigQuery dataset ($BQ_DATASET)..."
if ! bq --project_id=$PROJECT_ID show $BQ_DATASET &>/dev/null; then
    bq --project_id=$PROJECT_ID mk \
        --dataset \
        --location=$BQ_LOCATION \
        --description="ETL pipeline results dataset" \
        $PROJECT_ID:$BQ_DATASET
    echo "✅ BigQuery dataset created successfully."
else
    echo "✅ BigQuery dataset already exists."
fi

# 4. Grant IAM Roles to Cloud Build Service Account
echo "[4/4] Granting IAM roles to Service Account..."

ROLES=(
    "roles/artifactregistry.writer"
    "roles/storage.objectAdmin"
    "roles/logging.logWriter"
    "roles/bigquery.dataEditor"
    "roles/bigquery.jobUser"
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
