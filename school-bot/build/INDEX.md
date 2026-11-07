---
owner: arch
status: active
---
# สารบัญสถาปัตยกรรมและการสร้างระบบส่วนกลาง (Cross-Cutting Build Hub)

> แก้ล่าสุด: 2026-11-07 · สถานะ: **แกนกลางทางเทคนิคและการส่งมอบ (Core Technical & Delivery)**

หน้านี้เป็นศูนย์รวมการออกแบบทางวิศวกรรมซอฟต์แวร์ (Design for Code / Implementation Architecture), แบบจำลองฐานข้อมูล, แผนความปลอดภัย, และการทดสอบระดับระบบ

---

## 🗂️ แผนผังหมวดหมู่งานสร้าง (Build Subsystems)

| โฟลเดอร์ | สารบัญ | ขอบเขตเนื้อหา |
|---|---|---|
| **สถาปัตยกรรมระบบ** | [architecture/INDEX.md](./architecture/INDEX.md) | โครงสร้างโมดูลโค้ด ([modules.md](./architecture/modules.md)), การรันและ config ([service-runtime-001.md](./architecture/service-runtime-001.md)), คุณภาพระบบและวิเคราะห์ความเสี่ยง |
| **แบบจำลองฐานข้อมูล** | [db/INDEX.md](./db/INDEX.md) | สคริปต์สคีมา ([schoolbot_db.sql](./db/schoolbot_db.sql)), ดาต้าโมเดล ([data-model.md](./db/data-model.md)), สัญญาข้อมูล (Data Contracts) |
| **ความปลอดภัย** | [security/INDEX.md](./security/INDEX.md) | สถาปัตยกรรมความปลอดภัย ([security.md](./security/security.md)), นโยบาย Token และการเข้ารหัสข้อมูล |
| **แผนงานและการส่งมอบ** | [plan/HANDOVER.md](./plan/HANDOVER.md) | แผนงานหลัก ([tasks-001.json](./plan/tasks-001.json)), รายการตรวจรับ 110 งาน, บันทึกการส่งมอบระบบ (PM-001 / PM-002) |
| **แผนการทดสอบระบบ** | [test-plan/INDEX.md](./test-plan/INDEX.md) | แผนทดสอบรวมระดับระบบ (TP001..TP082), Traceability Matrix, ชุดทดสอบ 4,447 รายการ |
| **งานค้างและพัฒนาต่อ** | [backlog/INDEX.md](./backlog/INDEX.md) | รายการงานปรับปรุงในอนาคต (Tech Debt, Performance, Persistence) |

---

## 🧩 สัญญาและเอกสารของโมดูลย่อย (Module Build Artifacts)

สำหรับโค้ดและการสร้างของแต่ละโมดูล ดูได้โดยตรงที่โฟลเดอร์ `build/` ของโมดูลนั้นๆ:
- **App Shell:** [modules/app-shell/build/](../modules/app-shell/build/)
- **Arm Lab:** [modules/arm-lab/build/](../modules/arm-lab/build/)
- **Block Lab:** [modules/block-lab/build/](../modules/block-lab/build/)
- **Code Lab:** [modules/code-lab/build/](../modules/code-lab/build/)
- **My Work:** [modules/my-work/build/](../modules/my-work/build/)
- **Quiz:** [modules/quiz/build/](../modules/quiz/build/)
- **Web SchoolBot:** [schoolbright-web/modules/school-bot/build/](../../schoolbright-web/modules/school-bot/build/)
