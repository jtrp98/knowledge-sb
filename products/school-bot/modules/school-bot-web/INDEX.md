---
title: school-bot-web — Module Index
summary: เว็บ School Bot สำหรับครูและนักเรียน (Dashboard, คะแนน, กลุ่มเรียน, Guideline, จัดการ Pattern)
status: approved
updated: 2026-12-30
depends_on: [quiz, block-lab, app-shell]
---

# เว็บ School Bot (`school-bot-web`)

เป้าหมาย: เว็บสำหรับครูและนักเรียนในโรงเรียนลูกค้า SchoolBright แยกจาก Desktop App — ครูใช้ดูความคืบหน้าและคะแนน Quiz รายเทอม/รายปี จัดการกลุ่มเรียน/ห้องเรียน แก้ปัญหาหุ่น และจัดการคลัง Pattern · นักเรียนใช้ดู Dashboard และคู่มือ Guideline (Block / Sensor 33 บท / Innovation) · ไม่ใช้มาสคอตในส่วนของครู

อ้างอิงร่วม: [Context](../../context.md) · [Brand & DS](../../brand.md)

## สารบัญเอกสาร

| ไฟล์ | เนื้อหา |
|---|---|
| [requirements.md](requirements.md) | ข้อกำหนด `R1–R23`, กฎธุรกิจ และ edge cases |
| [oq.md](oq.md) | คำถามเปิดและการตัดสินใจสำคัญ |
| [feasibility.md](feasibility.md) | สรุปการตรวจความเป็นไปได้และเงื่อนไขฝั่ง backend (`feasibility/R1..R15.md`) |
| [handoff.md](handoff.md) | สเปกส่งมอบ UI ฝั่งครู (`D4`, DS School Bot Web) |
| [review.md](review.md) | ผลตรวจ design review ล่าสุด |
| [poc-compare.md](poc-compare.md) | ผลเทียบเว็บ POC (`block-lab-tutorial`) กับ `R9–R15` |
| `design/` | สเปกหน้าจอ `D1` (Block), `D2` (Sensor), `D3` (Innovation), `D4–D6` (Dashboard/Teacher/Student) |

## Design Artifacts (Canvas / Reference)

| ID | ชื่อ | ลิงก์ | ขอบเขต |
|---|---|---|---|
| `C1` | School Bot Web — Guideline | https://claude.ai/artifact/4u7qCRptZPN1rdAacEEfUL | Guideline `R9–R15` (`D1–D3`) |
| `C2` | School Bot Web — Dashboard & Management | https://claude.ai/artifact/CHSZF5fmfWpDPqH8ruN5aZ | `D4` (Teacher UI), `D5` (Student Dashboard), `D6` (Teaching & Grouping) |
| `C3` | School Bot Web — Pattern Management | https://claude.ai/artifact/JwRfu8bAjxLVUMDy8wetY9 | Mock หน้าจัดการ Pattern ฝั่งครู + `GP01Play` |

## สรุปความเชื่อมโยง Requirements (`R1–R15` หลัก)

| Req | สรุป | Design |
|---|---|---|
| `R1–R4` | Login 2 บทบาท (ครู/นักเรียน), ตัวกรอง ปี→เทอม→ห้อง, ภาพรวมห้อง และผลรายด่าน | `D4`, `D5` |
| `R5–R6` | ตั้งค่าเปิด/ปิดหน่วย/เวลา และคู่มือแก้ปัญหาหุ่น | `D4` |
| `R7–R8` | สิทธิ์ข้อมูลนักเรียนตามกลุ่ม/ห้องที่สอน, 1280/1024, 3 ภาษา | `D4`, `D6` |
| `R9–R15` | เมนู Guideline (Block 14 หมวด + Sensor 33 บท + Innovation 4 ตัวอย่าง) | `D1`, `D2`, `D3` |
