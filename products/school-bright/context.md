---
title: Context — School Bright
summary: ภาพรวมผลิตภัณฑ์ School Bright (Web & App), target repositories และขอบเขตระบบ
status: approved
updated: 2026-12-30
---

# Context: School Bright

## 1. ภาพรวม
School Bright เป็นระบบบริหารจัดการโรงเรียนครบวงจร ครอบคลุมงานทะเบียนนักเรียน, รับสมัคร, วิชาการ/เกรด, ตารางสอน, กิจการนักเรียน/เช็กชื่อ และแอปมือถือสำหรับครู ผู้ปกครอง และนักเรียน

## 2. Target Repositories

| ส่วน | Repo | Domain Maps |
|---|---|---|
| เว็บใหม่ (Next.js) | `sb-tech-upgrade-web-system` | [repos/sb-tech-upgrade-web-system](../../repos/schoolbright-microservice_sb-tech-upgrade-web-system/domains/timetable.md) |
| เว็บวิชาการเดิม (.NET WebForms) | `sb-web-academic` | `repos/sb-web-academic/domains/` |
| Microservice วิชาการ | `sb-service-academic-general` | `repos/schoolbright-microservice_sb-service-academic-general/domains/` |
| Timetable AI API | `sb-api-academic-timetable-ai` | [repos/sb-api-academic-timetable-ai](../../repos/sb-api-academic-timetable-ai/domains/timetable-activity-log.md) |
| เว็บระบบหลักเดิม / แอปมือถือ | `sb-web-system`, `sb-app-mobile` | ค้นด้วย `sarn map search` |

## 3. ขอบเขตที่แยกไปอยู่ Product อื่น
- **เว็บครู/นักเรียน School Bot:** อยู่ที่ [products/school-bot/modules/school-bot-web/](../school-bot/modules/school-bot-web/INDEX.md)
- **เว็บนักเรียน / SB Compass:** อยู่ที่ [products/student-web/](../student-web/INDEX.md)
- **งานสัญญาและ compliance TOR (กทม./พัทยา/สมุย):** อยู่ที่ [initiatives/tor/](../../initiatives/tor/alerts.md)
