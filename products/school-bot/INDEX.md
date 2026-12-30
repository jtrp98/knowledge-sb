---
title: SchoolBot Studio
summary: ระบบเรียนเขียนโปรแกรมและควบคุมแขนกลหุ่นยนต์สำหรับนักเรียนและครูในโรงเรียน (Desktop + Web)
status: approved
updated: 2026-12-30
---

# SchoolBot Studio

[บริบทและขอบเขต](context.md) · [Brand & Design System](brand.md) · [ประวัติการเปลี่ยนแปลง](CHANGELOG.md)

SchoolBot Studio เป็นระบบเรียนเขียนโปรแกรมและควบคุมแขนกลหุ่นยนต์สำหรับนักเรียน ป.1–6 และครูในโรงเรียน ครอบคลุม **Block Lab** (ต่อบล็อกสั่ง Arduino Uno), **Arm Lab** (ควบคุมและจำลองแขนกล 6 แกน), **Quiz & Game Library** และ **School Bot Web** (เว็บครู/นักเรียน + Admin CRM) *(หมายเหตุ: Code Lab ถูกถอดออกจาก Desktop UI แล้วที่ `92c309c`)*

**Target Code Repo:** `sb-web-school-robot` — ดู [Entrypoints & Commands](../../repos/sb-web-school-robot/INDEX.md) และ [Coding Pattern](../../repos/sb-web-school-robot/coding-pattern.md) · **Live Tickets:** `https://jabjai.backlog.com/projects/BT` (เรียกดูสดผ่าน `backlog` MCP)

## สารบัญ

| หมวด | รายละเอียด | ทางเข้า |
|---|---|---|
| **Context** | ภาพรวม, ผู้ใช้, ขอบเขต, ข้อจำกัดความปลอดภัย | [context.md](context.md) |
| **Brand & DS** | Design System, Tokens (v22), Design Taste และ UI States | [brand.md](brand.md) · [design/INDEX.md](design/INDEX.md) |
| **Architecture & DB** | สถาปัตยกรรม, Multi-tenant Bridge, Data Contracts, DBML, Security Controls | [architecture/INDEX.md](architecture/INDEX.md) · [architecture/db/index.md](architecture/db/index.md) · [architecture/security/INDEX.md](architecture/security/INDEX.md) |
| **ADRs & Defects** | มติการออกแบบ (`decisions-001..056`) และ Post-mortem (`BUG-001..011`) | [adr/INDEX.md](adr/INDEX.md) · [defects/INDEX.md](defects/INDEX.md) |
| **Shared Specs** | สารบัญ Requirements & Open Questions ระดับ product | [shared/requirements.md](shared/requirements.md) · [shared/open-questions/index.md](shared/open-questions/index.md) |
| **UX Cases** | เคสออกแบบ (`CS##`) จัดการผ่าน `sarn case` | [cases/INDEX.md](cases/INDEX.md) |

## Modules

| Module | สรุป | สถานะ | ไฟล์ |
|---|---|---|---|
| `app-shell` | Installer, Window Bar, Login, Home, Settings, Mascot | `approved` | [modules/app-shell](modules/app-shell/INDEX.md) |
| `arm-lab` | ควบคุมและสอนท่าแขนกล 6 ข้อต่อ + โหมดครู | `approved` | [modules/arm-lab](modules/arm-lab/INDEX.md) |
| `auth` | Standalone Login และองค์กร | `approved` | [modules/auth](modules/auth/INDEX.md) |
| `block-lab` | ต่อบล็อกสั่ง Arduino Uno + ตัวจำลองบอร์ด | `approved` | [modules/block-lab](modules/block-lab/INDEX.md) |
| `game-library` | คลังเกมเล่นอิสระที่ใช้ engine ร่วมกับ Quiz | `approved` | [modules/game-library](modules/game-library/INDEX.md) |
| `my-work` | บันทึกงาน Cloud, Offline Sync, Export `.ini`, กู้คืน | `approved` | [modules/my-work](modules/my-work/INDEX.md) |
| `quiz` | บทเรียนและแผนที่ด่าน Quiz Level 1–6 (ป.1–6) | `approved` | [modules/quiz](modules/quiz/INDEX.md) |
| `school-bot-web` | เว็บครู/นักเรียน: Dashboard, คะแนน, Guideline | `approved` | [modules/school-bot-web](modules/school-bot-web/INDEX.md) |
| `admin-crm` | หลังบ้านจัดการหลักสูตร Level/Lesson/Session และข้อสอบ | `draft` | [modules/admin-crm](modules/admin-crm/INDEX.md) |

<!-- cases:start -->
## เคส

สร้างโดย `sarn case sync` จาก `state.json` ห้ามแก้ในบล็อกนี้

ทั้งหมด 1 เคส · เปิดอยู่ 1 · ส่งมอบแล้ว 0 · ยกเลิก 0 · ตารางเต็ม: [cases/INDEX.md](cases/INDEX.md)

| เคส | หัวข้อ | module | เป้าหมาย | ด่าน | สถานะ | อัปเดต |
|---|---|---|---|---|---|---|
| [CS01](cases/CS01/) | Block Lab: ไอคอนและการ์ดข้อมูลเซนเซอร์ (BT-100) | block-lab | both | intake | building | 2026-12-29 |
<!-- cases:end -->
