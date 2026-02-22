# GitLab CI/CD + GCP ETL Pipeline 🚀

Project ต้นแบบสำหรับการทำ **ETL Pipeline** ที่เชื่อมต่อระหว่าง **GitLab Community Edition** และ **Google Cloud Build** พร้อมระบบ **Infrastructure as Code (Terraform)** ที่รองรับการย้ายไปยังโปรเจกต์อื่นๆ ได้ง่ายแบบ 100%

---

## 🏗️ โครงสร้างระบบ (Architecture)
1. **Source**: GitLab (Push Code)
2. **Build & Verify**: Google Cloud Build (Unit Test, Lint, Scan)
3. **Artifact Repository**: Artifact Registry (Docker Image)
4. **Data Sink**: BigQuery (ETL Results)
5. **Infrastructure**: Terraform (Modular setup)

---

## 🛠️ โครงสร้างโฟลเดอร์
- `src/`: โค้ด ETL (Python) และ Dependencies
- `tests/`: Unit Tests สำหรับทดสอบ Business Logic
- `terraform/`: ระบบ Infra as Code สำหรับสร้างทรัพยากรบน GCP
  - `modules/`: โค้ดต้นแบบ GCP Resources & GitLab Trigger
  - `environments/`: การตั้งค่าแยกตามสภาพแวดล้อม (dev, prod)
- `scripts/`: สคริปต์ช่วยรันทดสอบบนเครื่อง Local

---

## 🚀 วิธีการนำไปใช้ใน Project อื่น (Walkthrough)

หากคุณต้องการนำโครงสร้างนี้ไปใช้กับโปรเจกต์ใหม่ ให้ทำตามขั้นตอนดังนี้ครับ:

### 1. เตรียม GitLab Automation (PAT)
ใน GitLab (User Settings > Access Tokens) ให้สร้าง 2 Tokens:
- **Token 1 (Auth)**: Scope `api`
- **Token 2 (Read)**: Scopes `read_api`, `read_repository`

### 2. ตั้งค่า Terraform
Copy โฟลเดอร์ `terraform/environments/dev` ไปยังโปรเจกต์ใหม่ และแก้ไฟล์ `terraform.tfvars`:
```hcl
project_id                   = "your-project-id"
gitlab_repo_url              = "https://gitlab.com/user/repo.git"
gitlab_authorizer_token      = "ค่า-token-1"
gitlab_read_authorizer_token = "ค่า-token-2"
enable_connection_automation = true
```

### 3. Deploy Infrastructure
รันคำสั่งเพียงครั้งเดียว ระบบจะสร้างทั้ง BigQuery, Artifact Registry และ Cloud Build Trigger ให้ทันที:
```bash
cd terraform/environments/your-env
terraform init
terraform apply
```

### 4. Push Code!
เมื่อรัน Terraform เสร็จแล้ว ทุกครั้งที่มีการ `git push` ไปยังสาขา `main`:
- Cloud Build จะเริ่มต้นรัน Unit Test
- Build Docker Image และเก็บไว้ที่ Artifact Registry
- รัน ETL Script และบันทึกผลลง BigQuery ให้โดยอัตโนมัติ

---

## ✅ การตรวจสอบผลลัพธ์
- **BigQuery**: ดูข้อมูลในตาราง `etl_results`
- **Cloud Build**: ตรวจสอบ Log และสถานะการ Build ใน GCP Console
- **Local Test**: รัน `./scripts/test-local.sh` เพื่อทดสอบแอปบนเครื่องตนเองก่อน Push

---

## 🧹 วิธีการลบข้อมูลที่สร้างทั้งหมด (Cleanup)

หากคุณต้องการลบทรัพยากรทุกอย่างที่ Terraform สร้างขึ้น (เพื่อไม่ให้เสียค่าใช้จ่ายหรือต้องการ Clear Project) ให้รันคำสั่งดังนี้ครับ:

```bash
# 1. เข้าไปยังโฟลเดอร์ environment ที่ต้องการลบ
cd terraform/environments/prod  # หรือ dev

# 2. สั่งลบทันที
terraform destroy -auto-approve
```

**สิ่งที่ระบบจะลบให้:**
- 🗑️ Cloud Build Triggers & Connections
- 🗑️ BigQuery Dataset & Tables (รวมถึงข้อมูลข้างใน)
- 🗑️ Artifact Registry (Images ทั้งหมด)
- 🗑️ GCS Bucket & Build Artifacts
- 🗑️ Secrets ใน Secret Manager

---
**Maintained by**: Antigravity 🤖
