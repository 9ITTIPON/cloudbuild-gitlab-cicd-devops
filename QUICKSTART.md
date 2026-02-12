# Quick Start Guide

## 🚀 ทดลองรันทันที (3 นาที)

### ขั้นตอนที่ 1: ทดสอบ Python App
```bash
cd /Applications/bluesky101/GitHub/gitlab-cicd
python3 src/main.py demo
```

### ขั้นตอนที่ 2: Build Docker
```bash
docker build -t etl-demo:local .
```

### ขั้นตอนที่ 3: Run Container
```bash
docker run --rm etl-demo:local
```

### ขั้นตอนที่ 4: ทดสอบครบทุกอย่าง
```bash
./scripts/test-local.sh
```

---

## 📁 ไฟล์ที่สร้างให้

### Application Files
- `src/main.py` - ETL application (Extract-Transform-Load)
- `src/requirements.txt` - Python dependencies
- `tests/test_etl.py` - Unit tests

### Docker & Build
- `Dockerfile` - Multi-stage container build
- `cloudbuild.yaml` - Cloud Build pipeline configuration
- `.dockerignore` - Docker build exclusions
- `.gitignore` - Git exclusions

### GitLab Integration
- `.gitlab-ci.yml` - GitLab CI/CD pipeline

### Scripts
- `scripts/setup-gcp.sh` - Automated GCP setup
- `scripts/test-local.sh` - Local testing automation
- `scripts/test-cloudbuild.sh` - Cloud Build testing

### Documentation
- `README.md` - Project overview
- **Artifacts** (in .gemini/antigravity/brain/):
  - `gitlab-cloudbuild-architecture.md` - Complete architecture guide
  - `demo-walkthrough.md` - Step-by-step testing guide

---

## ⚙️ สำหรับ Production Setup

### 1. Setup GCP (Cloud Team)
```bash
export GCP_PROJECT_ID="your-project-id"
./scripts/setup-gcp.sh $GCP_PROJECT_ID asia-southeast1
```

### 2. Test Cloud Build (Data Engineer)
```bash
./scripts/test-cloudbuild.sh
```

### 3. Configure GitLab CI/CD Variables
In GitLab: **Settings → CI/CD → Variables**

Add:
- `GCP_PROJECT_ID` = your-project-id
- `GCP_SA_KEY` = (base64 encoded service account key)

### 4. Push and Watch
```bash
git add .
git commit -m "Initial setup"
git push origin main
```

GitLab will automatically:
1. Run lint & tests
2. Security scan
3. Trigger Cloud Build
4. Notify status

---

## 🎯 Next Reading

1. **Architecture深入理解:** [gitlab-cloudbuild-architecture.md](/.gemini/antigravity/brain/31abe93f-eb28-4a4b-a1cf-1c11a7ca6c62/gitlab-cloudbuild-architecture.md)
2. **詳細なテスト手順:** [demo-walkthrough.md](/.gemini/antigravity/brain/31abe93f-eb28-4a4b-a1cf-1c11a7ca6c62/demo-walkthrough.md)

---

## ✅ Verified Working

- ✅ Python ETL app execution
- ✅ Unit tests (pytest)
- ✅ Docker multi-stage build (203MB)
- ✅ Container runs as non-root user
- ✅ Output data generation
- ✅ Ready for Cloud Build integration
