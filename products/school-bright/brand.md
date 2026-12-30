---
title: Brand & Design System — School Bright
summary: แหล่งอ้างอิง Design System และแนวทาง UI สำหรับ School Bright Web & App
status: draft
updated: 2026-12-30
---

# Brand & Design System: School Bright

> ใช้ร่วมกับมาตรฐาน UX/UI กลางที่ [standards/ux/](../../standards/ux/README.md) — เมื่อออกแบบหน้าใหม่บนเว็บใหม่ ให้ยึด Design System และ component ที่มีอยู่จริงใน `sb-tech-upgrade-web-system` เป็นหลัก

## แนวทางหลัก
- **Web ใหม่ (`sb-tech-upgrade-web-system`):** ใช้ Design Tokens และ shared UI components ของระบบเว็บใหม่ (ห้าม hardcode raw hex หรือสร้างสไตล์แยก)
- **Web เดิม (`sb-web-academic`, `sb-web-system`):** คงโครงสร้างและ pattern เดิมของหน้างานวิชาการ/ทะเบียน ยกเว้นเคสที่ได้รับอนุมัติให้ migrate ไปเว็บใหม่
- **Accessibility & Copy:** ปฏิบัติตาม WCAG 2.2 AA (`standards/ux/wcag-aa.md`) และใช้คำศัพท์ภาษาไทยตรงตามบริบทโรงเรียน/ศธ. (ดู [initiatives/tor/shared/vocab-general.md](../../initiatives/tor/shared/vocab-general.md) เมื่อเป็นงาน TOR)
