---
module: auth
updated: 2026-11-19
status: draft
depends_on: [app-shell, quiz, schoolbright-web/school-bot]
target: school-bot
---

# Standalone Login และองค์กร (สารบัญ module)

[ADR Rev 9](../../build/architecture/adr-bridge-tenant-001.md) กำหนดให้ School Bot รองรับองค์กรที่ผูก SchoolBright และองค์กรที่ใช้บัญชีของ School Bot เอกสารด้านล่างรวบรวมข้อกำหนดและแผนส่งมอบ

| เอกสาร | เนื้อหา |
|---|---|
| [ข้อกำหนดและเกณฑ์ตรวจรับ](./shared/requirements.md) | เป้าหมาย ขอบเขต F1–F8 และกรณีขอบ |
| [มติและประวัติการเปลี่ยนแปลง](./shared/decisions.md) | โจทย์ต้นฉบับ มติ D1–D56 และ changelog |
| [คำถามเปิด](./shared/oq.md) | ประเด็นต้องตกลงก่อนงานส่วนผูกองค์กร และเงื่อนไขก่อน production |
| [หลักฐาน as-built](./build/current-state.md) | ผลสำรวจเดิม โค้ดที่อ้างอิง และ knowledge gaps |
| [งานเอกสารตามมติ](./shared/follow-ups.md) | รายการ P-1–P-5 จากสเปกเดิม |
| [ใบงาน P0/P1](../../build/plan/standalone-login-p0-p1-work-packages.md) | ขอบเขต ลำดับงาน และเกณฑ์ตรวจรับรายใบงาน |
