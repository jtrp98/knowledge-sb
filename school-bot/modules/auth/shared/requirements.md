---
module: auth
updated: 2026-11-19
status: draft
depends_on: [app-shell, quiz, schoolbright-web/school-bot]
target: school-bot
---

# Standalone Login และ School Bot แบบเอกเทศ (requirement draft)

> แก้ล่าสุด 2026-11-19 · เขียนโดย spec (BA) · ขอโดย นายช่าง ตามโจทย์ผู้ใช้
> สถานะ **draft** · มติ D1–D55 บันทึกจากการคุย 8 รอบ (D20 ถูกยกเลิกโดย D29) ผู้ใช้ยืนยัน D56 เมื่ออนุมัติ [ADR Rev 9](../../../build/architecture/adr-bridge-tenant-001.md) เมื่อ 2026-11-19 · [คำถามเปิด](./oq.md) ระบุเงื่อนไขงานส่วนผูกองค์กรและ production

| ข้อกำหนด | เอกสาร |
|---|---|
| F1 Login · F2 องค์กร · F8 TAdmin | [การเข้าสู่ระบบและองค์กร](./requirements-auth.md) |
| F3 ผู้ใช้และกลุ่ม · F4 Level · F5 การมอบหมาย · F6 ความเทียบเท่า · F7 Bridge | [ผู้ใช้ การเรียน และ Bridge](./requirements-learning.md) |
| โจทย์ต้นฉบับและมติ D1–D56 | [มติและประวัติการเปลี่ยนแปลง](./decisions.md) |
| ประเด็นก่อนส่งงานส่วนผูกองค์กรและก่อน production | [คำถามเปิด](./oq.md) |
| หลักฐานโค้ดและผลสำรวจเดิม | [หลักฐาน as-built](../build/current-state.md) |
| รายการ P-1–P-5 | [งานเอกสารตามมติ](./follow-ups.md) |
