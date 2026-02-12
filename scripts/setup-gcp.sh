#!/bin/bash
# Automated GCP setup for GitLab + Cloud Build integration
# Run this script AFTER Cloud Team has created the project

set -e

echo "============================================"
echo "🔧 GCP Setup for GitLab Integration"
echo "============================================"
echo ""

# Configuration
PROJECT_ID=${1:-""}
REGION=${2:-"asia-southeast1"}
REPOSITORY_NAME="etl-pipeline-images"

if [ -z "$PROJECT_ID" ]; then
    echo "Usage: ./setup-gcp.sh PROJECT_ID [REGION]"
    echo "Example: ./setup-gcp.sh my-project-id asia-southeast1"
    exit 1
fi

echo "Project ID: $PROJECT_ID"
echo "Region: $REGION"
echo ""

# Set project
echo "Setting GCP project..."
gcloud config set project $PROJECT_ID

# Enable APIs
echo ""
echo "Step 1️⃣: Enabling required APIs..."
echo "-------------------------------------------"
gcloud services enable \
  cloudbuild.googleapis.com \
  artifactregistry.googleapis.com \
  secretmanager.googleapis.com \
  logging.googleapis.com \
  --project=$PROJECT_ID

echo "✅ APIs enabled"

# Create Artifact Registry repository
echo ""
echo "Step 2️⃣: Creating Artifact Registry repository..."
echo "-------------------------------------------"
if gcloud artifacts repositories describe $REPOSITORY_NAME \
    --location=$REGION \
    --project=$PROJECT_ID &>/dev/null; then
    echo "⚠️  Repository already exists, skipping"
else
    gcloud artifacts repositories create $REPOSITORY_NAME \
      --repository-format=docker \
      --location=$REGION \
      --description="ETL pipeline container images" \
      --project=$PROJECT_ID
    echo "✅ Artifact Registry repository created"
fi

# Create GCS bucket for build artifacts
echo ""
echo "Step 3️⃣: Creating GCS bucket for build artifacts..."
echo "-------------------------------------------"
BUCKET_NAME="${PROJECT_ID}-build-artifacts"
if gsutil ls -b gs://$BUCKET_NAME &>/dev/null; then
    echo "⚠️  Bucket already exists, skipping"
else
    gsutil mb -p $PROJECT_ID -l $REGION gs://$BUCKET_NAME
    gsutil versioning set on gs://$BUCKET_NAME
    echo "✅ GCS bucket created with versioning enabled"
fi

# Grant Cloud Build SA permissions
echo ""
echo "Step 4️⃣: Granting Cloud Build service account permissions..."
echo "-------------------------------------------"
PROJECT_NUMBER=$(gcloud projects describe $PROJECT_ID --format="value(projectNumber)")
CLOUDBUILD_SA="${PROJECT_NUMBER}@cloudbuild.gserviceaccount.com"

gcloud projects add-iam-policy-binding $PROJECT_ID \
  --member="serviceAccount:$CLOUDBUILD_SA" \
  --role="roles/artifactregistry.writer" \
  --condition=None

gcloud projects add-iam-policy-binding $PROJECT_ID \
  --member="serviceAccount:$CLOUDBUILD_SA" \
  --role="roles/logging.logWriter" \
  --condition=None

echo "✅ IAM permissions granted to Cloud Build SA"

# Create GitLab integration service account
echo ""
echo "Step 5️⃣: Creating GitLab integration service account..."
echo "-------------------------------------------"
SA_NAME="gitlab-integration"
SA_EMAIL="${SA_NAME}@${PROJECT_ID}.iam.gserviceaccount.com"

if gcloud iam service-accounts describe $SA_EMAIL --project=$PROJECT_ID &>/dev/null; then
    echo "⚠️  Service account already exists, skipping creation"
else
    gcloud iam service-accounts create $SA_NAME \
      --display-name="GitLab CI/CD Integration" \
      --project=$PROJECT_ID
    
    gcloud projects add-iam-policy-binding $PROJECT_ID \
      --member="serviceAccount:$SA_EMAIL" \
      --role="roles/cloudbuild.builds.editor"
    
    echo "✅ GitLab integration service account created"
fi

# Summary
echo ""
echo "============================================"
echo "✅ GCP Setup Complete!"
echo "============================================"
echo ""
echo "Configuration Summary:"
echo "  Project ID: $PROJECT_ID"
echo "  Region: $REGION"
echo "  Artifact Registry: $REGION-docker.pkg.dev/$PROJECT_ID/$REPOSITORY_NAME"
echo "  Build Artifacts Bucket: gs://$BUCKET_NAME"
echo "  Cloud Build SA: $CLOUDBUILD_SA"
echo "  GitLab Integration SA: $SA_EMAIL"
echo ""
echo "Next steps:"
echo "  1. Create SA key for GitLab (if needed):"
echo "     gcloud iam service-accounts keys create gitlab-sa-key.json \\"
echo "       --iam-account=$SA_EMAIL"
echo ""
echo "  2. Store key in Secret Manager:"
echo "     gcloud secrets create gitlab-gcp-sa-key \\"
echo "       --data-file=gitlab-sa-key.json"
echo ""
echo "  3. Test Cloud Build:"
echo "     ./scripts/test-cloudbuild.sh"
