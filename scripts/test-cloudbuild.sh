#!/bin/bash
# Test Cloud Build locally before pushing to GitLab

set -e

echo "============================================"
echo "☁️  Cloud Build Testing Script"
echo "============================================"
echo ""

# Check if gcloud is installed
if ! command -v gcloud &> /dev/null; then
    echo "❌ gcloud CLI not found"
    echo "   Install from: https://cloud.google.com/sdk/docs/install"
    exit 1
fi

echo "✅ gcloud CLI found: $(gcloud --version | head -n 1)"
echo ""

# Check if user is authenticated
echo "Checking GCP authentication..."
if ! gcloud auth list --filter=status:ACTIVE --format="value(account)" | grep -q .; then
    echo "❌ Not authenticated to GCP"
    echo "   Run: gcloud auth login"
    exit 1
fi

ACCOUNT=$(gcloud auth list --filter=status:ACTIVE --format="value(account)")
echo "✅ Authenticated as: $ACCOUNT"
echo ""

# Get current project
PROJECT_ID=$(gcloud config get-value project 2>/dev/null)
if [ -z "$PROJECT_ID" ]; then
    echo "❌ No GCP project selected"
    echo "   Run: gcloud config set project YOUR_PROJECT_ID"
    exit 1
fi
echo "✅ Using project: $PROJECT_ID"
echo ""

# Confirm before submitting
echo "⚠️  This will submit a build to Cloud Build in project: $PROJECT_ID"
read -p "Continue? (y/n) " -n 1 -r
echo ""
if [[ ! $REPLY =~ ^[Yy]$ ]]; then
    echo "Cancelled."
    exit 0
fi

echo ""
echo "Submitting build to Cloud Build..."
echo "-------------------------------------------"

# Submit build
gcloud builds submit \
  --config=cloudbuild.yaml \
  --substitutions=_ENVIRONMENT=dev \
  --region=asia-southeast1

echo ""
echo "============================================"
echo "✅ Cloud Build test completed!"
echo "============================================"
echo ""
echo "View build logs:"
echo "  gcloud builds list --limit=5"
echo "  gcloud builds log BUILD_ID --region=asia-southeast1"
