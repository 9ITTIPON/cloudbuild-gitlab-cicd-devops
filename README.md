# GitLab CE + Google Cloud Build Demo Project

Demo project สำหรับทดสอบการเชื่อมต่อ GitLab Community Edition กับ Google Cloud Build

## โครงสร้าง Project

```
gitlab-cicd/
├── src/                    # ETL application code
│   ├── main.py            # Main ETL script
│   └── requirements.txt   # Python dependencies
├── tests/                  # Unit tests
│   └── test_etl.py
├── cloudbuild.yaml        # Cloud Build configuration
├── Dockerfile             # Container image definition
├── scripts/               # Helper scripts
│   ├── setup-gcp.sh      # GCP setup automation
│   ├── test-local.sh     # Local testing
│   └── simulate-webhook.sh # Simulate GitLab webhook
└── docs/                  # Documentation
    └── step-by-step.md   # Execution guide
```

## Quick Start

### 1. Local Testing (No GCP required)
```bash
# Build Docker image locally
docker build -t etl-demo .

# Run container
docker run etl-demo
```

### 2. Test with Cloud Build
```bash
# Submit to Cloud Build (requires GCP setup)
gcloud builds submit --config=cloudbuild.yaml
```

### 3. Full GitLab Integration
See [docs/step-by-step.md](docs/step-by-step.md)

## Prerequisites

- Docker installed
- gcloud CLI (for Cloud Build testing)
- GCP Project with Cloud Build API enabled
