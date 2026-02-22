# Terraform: One-Click GCP CI/CD Setup 🛠️

หน้านี้อธิบายรายละเอียดการใช้ Terraform เพื่อสร้างระบบ CI/CD สำหรับ GitLab และ Google Cloud Build แบบอัตโนมัติ

---

## 🏗️ โครงสร้าง Module
- `modules/gcp-cicd/`: จัดการ API, Artifact Registry, BigQuery, Storage และ Service Account
- `modules/gitlab-trigger/`: จัดการการเชื่อมต่อ GitLab v2, Secret Manager และสร้าง Build Trigger

---

## 📂 การจัดการ Environment
เราแบ่งการตั้งค่าออกเป็นโฟลเดอร์ตาม Environment เพื่อความปลอดภัย:
- `environments/dev/`: สำหรับการทดสอบทั่วไป
- `environments/prod/`: สำหรับระบบงานจริง (Production)

---

## 🚀 วิธีการรัน (Step-by-Step)

### 1. ไฟล์ที่ต้องเตรียม
ในโฟลเดอร์ environment (เช่น `prod/`) ให้แก้ไฟล์ `terraform.tfvars`:
```hcl
project_id                   = "your-project-id"   # ID ของ Project บน GCP
gitlab_repo_url              = "https://gitlab.com/..." # ลิงก์ Git Repo
gitlab_authorizer_token      = "glpat-..."         # PAT (Scope: api)
gitlab_read_authorizer_token = "glpat-..."         # PAT (Scope: read_api)
enable_connection_automation = true                # เปิดระบบอัตโนมัติ
```

### 2. คำสั่งที่ใช้
```bash
# 1. เริ่มต้นระบบ
terraform init

# 2. ตรวจสอบความถูกต้อง
terraform plan

# 3. สร้างทรัพยากรจริง
terraform apply
```

---

## 🔥 จุดเด่นของ Solution นี้
1. **No Manual Console**: ไม่ต้องเข้าไปกดสร้าง Connection ใน GCP Console เอง
2. **Modular**: แยก Code เป็นส่วนๆ ทำให้เพิ่ม Project ใหม่ได้ใน 5 นาที
3. **Safe**: เก็บค่า Token ต่างๆ ไว้ใน **Secret Manager** ไม่หลุดออกไปข้างนอก
4. **Verified**: รองรับการทำ Unit Test และ Security Scan ในตัวผ่าน `cloudbuild.yaml`

---

## 🧹 การลบทรัพยากร (Cleanup)
หากต้องการลบทุกอย่างที่สร้างขึ้นเพื่อป้องกันค่าใช้จ่าย:
```bash
cd environments/prod  # หรือ dev
terraform destroy -auto-approve
```
*หมายเหตุ: ระบบจะลบข้อมูลทั้งหมดใน BigQuery และ Bucket ทันที*

---
**Maintained by**: Antigravity 🤖
