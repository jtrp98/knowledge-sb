---
title: School Bright
summary: ระบบบริหารจัดการโรงเรียน School Bright (Web & App) — Modules, ADRs และ UX Cases
status: approved
updated: 2026-12-30
---

# School Bright

[บริบทและขอบเขต](context.md) · [Brand & Design System](brand.md) · [ประวัติการเปลี่ยนแปลง](CHANGELOG.md)

## สารบัญ

| หมวด | รายละเอียด | ทางเข้า |
|---|---|---|
| **Context** | ภาพรวม, target repos (`sb-tech-upgrade-web-system`, `sb-web-academic`, `sb-web-system`, `sb-app-mobile`) | [context.md](context.md) |
| **Brand & DS** | Design System และกฎ UI ของ School Bright | [brand.md](brand.md) |
| **ADRs** | บันทึกการตัดสินใจทางสถาปัตยกรรม | [ADR-001](adr/ADR-001-subject-check-ins-migration.md) |
| **UX Cases** | เคสออกแบบ (`CS01–CS07`) จัดการผ่าน `sarn case` | [cases/INDEX.md](cases/INDEX.md) |

## Modules

| Module | สรุป | สถานะ | ไฟล์ |
|---|---|---|---|
| `admission` | ระบบรับสมัครนักเรียนออนไลน์, สถานะใบสมัคร และมอบตัว | `draft` | [modules/admission](modules/admission/INDEX.md) |
| `grade-approval` | ระบบอนุมัติผลการเรียน, รายงาน 0/ร/มส./มผ. และ GPAX | `draft` | [modules/grade-approval](modules/grade-approval/INDEX.md) |
| `name-history` | ประวัติการเปลี่ยนชื่อ-สกุล และชื่อกลางนักเรียน | `draft` | [modules/name-history](modules/name-history/INDEX.md) |
| `students` | ทะเบียนนักเรียน และเลขประจำตัวนักเรียนเดิม | `draft` | [modules/students](modules/students/INDEX.md) |
| `subject-check-ins` | ย้ายระบบเช็กชื่อรายวิชาสู่ `sb-service-student-affiar` + Gateway SSE | `approved` | [modules/subject-check-ins](modules/subject-check-ins/INDEX.md) |
| `timetableai` | ระบบจัดตารางสอนอัตโนมัติด้วย AI และการส่งเข้า `/academic` | `approved` | [modules/timetableai](modules/timetableai/INDEX.md) |

<!-- cases:start -->
## เคส

สร้างโดย `sarn case sync` จาก `state.json` ห้ามแก้ในบล็อกนี้

ทั้งหมด 7 เคส · เปิดอยู่ 7 · ส่งมอบแล้ว 0 · ยกเลิก 0 · ตารางเต็ม: [cases/INDEX.md](cases/INDEX.md)

| เคส | หัวข้อ | module | เป้าหมาย | ด่าน | สถานะ | อัปเดต |
|---|---|---|---|---|---|---|
| [CS01](cases/CS01/) | รับสมัคร: บัญชี เข้าระบบ และหน้าแรกผู้สมัคร | admission | both | full_frame | building | 2026-12-29 |
| [CS02](cases/CS02/) | รับสมัคร: ฟอร์มสมัคร สถานะ และส่งเอกสารเพิ่ม | admission | both | wireframe | review | 2026-12-29 |
| [CS03](cases/CS03/) | รับสมัคร: เจ้าหน้าที่เปลี่ยนสถานะและมอบตัว | admission | both | wireframe | building | 2026-12-29 |
| [CS04](cases/CS04/) | รับสมัคร: ตั้งค่าฟอร์ม ผู้รับแจ้งเตือน และรายงาน | admission | both | wireframe | building | 2026-12-29 |
| [CS05](cases/CS05/) | ทะเบียนนักเรียน: ชื่อกลาง และเลขประจำตัวนักเรียนเดิม | students | both | full_frame | building | 2026-12-29 |
| [CS06](cases/CS06/) | รายงานนักเรียนไม่ผ่านเกณฑ์: แยก 0 ร มส. มผ. | grade-approval | both | full_frame | building | 2026-12-29 |
| [CS07](cases/CS07/) | รายงาน GPAX: ผ่านเกณฑ์ และต่ำกว่าเกณฑ์ | grade-approval | both | full_frame | building | 2026-12-29 |
<!-- cases:end -->
