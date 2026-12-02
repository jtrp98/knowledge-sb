---
project: school-bot
platform: desktop
os: [windows, mac]
target: school-bot
status: released
---
# SchoolBot — ระบบเรียนเขียนโปรแกรมและควบคุมหุ่น (SchoolBot Studio)

> วิธีใช้เอกสารกับ BAAN ปัจจุบัน: ดู [คู่มือ knowledge](../README.md#baan-0290) ชื่อผู้ทำงาน สถานะ และผลตรวจเดิมคงตาม source; การปรับคู่มือไม่ใช่ผลตรวจรับหรือ approval ใหม่
>
> แก้ล่าสุด: 2026-11-08 · สถานะ: **ปิดโครงการส่งมอบเสร็จสมบูรณ์ (Phase 7 Complete + Lesson Missions F3 Released)**  
> รับผิดชอบโดย: Lead Technical Engineer

SchoolBot เป็นระบบสำหรับการเรียนรู้การเขียนโปรแกรมและควบคุมแขนกลหุ่นยนต์สำหรับนักเรียนและครูในโรงเรียน ครอบคลุมพื้นที่สร้างสรรค์ 2 รูปแบบ: **Block Lab** (โปรแกรมบล็อก) และ **Arm Lab** (ควบคุมและจำลองแขนกล 6 แกน) — Code Lab ถูกถอดออกจาก Desktop UI แล้ว (`92c309c`, 2026-11-26) พร้อมระบบบทเรียน การสอบวัดผล การตรวจอัตโนมัติ และการส่งคะแนนเข้าสู่ระบบทะเบียน SchoolBright

**Source ปัจจุบัน** อยู่ที่ [target/sb-web-school-robot](../../target/sb-web-school-robot) ดู [ตำแหน่งโค้ดของแต่ละโมดูล](./build/architecture/modules.md) และ [runtime/configuration](./build/architecture/service-runtime-001.md)

---

## 🗺️ แผนผังโครงสร้างเอกสาร (Documentation Hub)

โครงสร้างเอกสารจัดระเบียบตามมาตรฐาน **Folder-First Modular Architecture**:

| หมวดหมู่ | โฟลเดอร์ / สารบัญ | คำอธิบายสิ่งที่อยู่ข้างใน |
|---|---|---|
| **1. 📋 ข้อกำหนด (Requirements)** | [shared/requirements.md](./shared/requirements.md) | สารบัญข้อกำหนดส่วนกลาง, ความเชื่อมโยง REQ-009..052 สู่โมดูล, R1..R21 UX Specs และ Acceptance Criteria |
| **2. 🎨 การออกแบบ UX/UI (Design)** | [design/INDEX.md](./design/INDEX.md) | ระบบ Design System, Tokens, โลโก้/ฟอนต์, และ [legacy-ux](./design/legacy-ux/INDEX.md) (หลักฐานจอเดิม) |
| **3. 🏛️ โค้ดและการสร้าง (Build)** | [build/INDEX.md](./build/INDEX.md) | สถาปัตยกรรมโค้ด ([architecture](./build/architecture/INDEX.md)), ฐานข้อมูล ([db](./build/db/INDEX.md)), ความปลอดภัย ([security](./build/security/INDEX.md)) |
| **4. 🧩 โมดูลย่อย (Modules)** | [modules/](#modules) | แต่ละโมดูลเก็บเอกสารครบในตัว 3 สล็อต: `shared/` (req/oq/gaps), `design/` (screens), `build/` (contracts/tests) |
| **5. ⚖️ การตัดสินใจ (Decisions)** | [shared/decisions](./shared/decisions/INDEX.md) / [shared/open-questions](./shared/open-questions/index.md) | บันทึกการตัดสินใจทางสถาปัตยกรรม (ADR) และข้อสงสัย/คำถามเปิด (Open Questions) |
| **6. 🚀 แผนงาน & ส่งมอบ (Plan)** | [build/plan/HANDOVER.md](./build/plan/HANDOVER.md) | แผนงานหลัก ([tasks-001.json](./build/plan/tasks-001.json)), ผลตรวจรับ 110/110 งาน, รายงานชุดทดสอบ 4,447+ tests |

---

## Modules

<!-- baan:modules:start -->
<!-- ตารางนี้สร้างจากหัวไฟล์ INDEX.md ของแต่ละ module ด้วย `baan --index` — แก้ที่หัวไฟล์ของ module ไม่ใช่ที่นี่ -->

| Module | สรุป | สถานะ | อัปเดต | พึ่งพา | ไฟล์ |
|---|---|---|---|---|---|
| app-shell | App Shell (สารบัญ module) | draft | 2026-11-06 | - | [modules/app-shell](modules/app-shell/INDEX.md) |
| arm-lab | Arm Lab (สารบัญ module) | draft | 2026-11-06 | app-shell, my-work | [modules/arm-lab](modules/arm-lab/INDEX.md) |
| auth | Standalone Login และองค์กร (สารบัญ module) | draft | 2026-11-19 | app-shell, quiz, schoolbright-web/school-bot | [modules/auth](modules/auth/INDEX.md) |
| block-lab | Block Lab (สารบัญ module) | draft | 2026-11-04 | app-shell, my-work | [modules/block-lab](modules/block-lab/INDEX.md) |
| code-lab | Code Lab | draft | 2026-11-02 | app-shell, my-work | [modules/code-lab](modules/code-lab/INDEX.md) |
| game-library | game-library (สารบัญ module) | draft | 2026-11-06 | app-shell, my-work, quiz | [modules/game-library](modules/game-library/INDEX.md) |
| my-work | my-work (สารบัญ module) | draft | 2026-11-04 | app-shell | [modules/my-work](modules/my-work/INDEX.md) |
| quiz | บทเรียนและ Quiz (สารบัญ module) | released | 2026-11-08 | app-shell, schoolbright-web/school-bot | [modules/quiz](modules/quiz/INDEX.md) |

**module ที่อยู่ project อื่นแต่เกี่ยวกับ project นี้**

| Module | สรุป | สถานะ | อัปเดต | เกี่ยวข้อง | อยู่ที่ |
|---|---|---|---|---|---|
| school-bot | เว็บครู School Bot (สารบัญ module) | draft | 2026-11-02 | ขอโดย school-bot · พึ่ง school-bot/quiz | [schoolbright-web/modules/school-bot](../schoolbright-web/modules/school-bot/INDEX.md) |
<!-- baan:modules:end -->
