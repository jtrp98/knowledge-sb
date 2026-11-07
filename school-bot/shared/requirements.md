---
owner: spec
status: active
---
# สารบัญข้อกำหนดกลาง SchoolBot (Master Requirements Traceability)

> แก้ล่าสุด: 2026-11-07 · สถานะ: **สมบูรณ์ (44 REQs / 187 ACs)**  
> หมวดหมู่: [App Shell](#app-shell) · [Arm Lab](#arm-lab) · [Block Lab](#block-lab) · [Code Lab](#code-lab) · [My Work](#my-work) · [Quiz](#quiz) · [Web SchoolBot](#web-schoolbot)

SchoolBot มีข้อกำหนดระบบหลัก 44 รายการ (REQ-009 ถึง REQ-052) ครอบคลุมทั้งสิ้น 187 เกณฑ์ตรวจรับ (Acceptance Criteria) โดยจัดเก็บตามโมดูลเจ้าของงาน (Module Self-Contained) เพื่อให้อ่านเข้าใจง่ายและ AI ไม่ต้องโหลดบริบทเกินความจำเป็น

---

## 1. ข้อกำหนดแยกตามโมดูล (Module Requirements Breakdown)

### App Shell
| ID | ชื่อข้อกำหนด | ACs | ไฟล์ข้อกำหนดในโมดูล |
|---|---|:---:|---|
| REQ-009 | Desktop และการใช้งานออฟไลน์ | 3 | [req-009.md](../modules/app-shell/shared/requirements/req-009.md) |
| REQ-010 | ภาษาของแอปและข้อมูลผู้ใช้ | 3 | [req-010.md](../modules/app-shell/shared/requirements/req-010.md) |
| REQ-012 | ออกจากงานและปิดหน้าต่าง | 3 | [req-012.md](../modules/app-shell/shared/requirements/req-012.md) |
| REQ-013 | ขอบเขต sample/preview/mock | 3 | [req-013.md](../modules/app-shell/shared/requirements/req-013.md) |
| REQ-027 | จัดการ license ผ่าน admin API | 4 | [req-027.md](../modules/app-shell/shared/requirements/req-027.md) |
| REQ-028 | Activate, validate และจำกัดอุปกรณ์ | 4 | [req-028.md](../modules/app-shell/shared/requirements/req-028.md) |
| REQ-029 | จัดการ release metadata | 3 | [req-029.md](../modules/app-shell/shared/requirements/req-029.md) |
| REQ-030 | ตรวจข้อมูลอัปเดตจาก Desktop | 8 | [req-030.md](../modules/app-shell/shared/requirements/req-030.md) |
| REQ-031 | ติดตั้งและดูแลแอปบน Windows | 5 | [req-031.md](../modules/app-shell/shared/requirements/req-031.md) |
| REQ-032 | ติดตั้งแอปบน macOS | 3 | [req-032.md](../modules/app-shell/shared/requirements/req-032.md) |
| REQ-033 | ชื่อและฟิลด์ข้อมูล SchoolBot | 5 | [req-033.md](../modules/app-shell/shared/requirements/req-033.md) |
| REQ-034 | ตรวจ License ออนไลน์และสิทธิ์ออฟไลน์ 3 วัน | 6 | [req-034.md](../modules/app-shell/shared/requirements/req-034.md) |
| REQ-035 | ผู้ดูแลปลดเครื่องและย้าย Key เดิม | 5 | [req-035.md](../modules/app-shell/shared/requirements/req-035.md) |
| REQ-036 | Guest Local และ Login Cloud | 6 | [req-036.md](../modules/app-shell/shared/requirements/req-036.md) |

### Arm Lab
| ID | ชื่อข้อกำหนด | ACs | ไฟล์ข้อกำหนดในโมดูล |
|---|---|:---:|---|
| REQ-014 | ค้นหาและเชื่อมต่อหุ่น | 3 | [req-014.md](../modules/arm-lab/shared/requirements/req-014.md) |
| REQ-015 | โปรไฟล์หุ่นหกข้อต่อ | 3 | [req-015.md](../modules/arm-lab/shared/requirements/req-015.md) |
| REQ-016 | ส่งท่าและปรับข้อต่อ | 3 | [req-016.md](../modules/arm-lab/shared/requirements/req-016.md) |
| REQ-017 | ข้อมูลท่า ลำดับ และกลุ่ม | 3 | [req-017.md](../modules/arm-lab/shared/requirements/req-017.md) |
| REQ-018 | เล่นลำดับจากแอป | 3 | [req-018.md](../modules/arm-lab/shared/requirements/req-018.md) |
| REQ-019 | อัปโหลดท่าไปบอร์ด | 3 | [req-019.md](../modules/arm-lab/shared/requirements/req-019.md) |
| REQ-020 | เล่นชุดท่าบนบอร์ด | 3 | [req-020.md](../modules/arm-lab/shared/requirements/req-020.md) |
| REQ-021 | ขอหยุดหุ่นและยกเลิกงานค้าง | 4 | [req-021.md](../modules/arm-lab/shared/requirements/req-021.md) |
| REQ-022 | อ่านค่าตำแหน่ง servo | 3 | [req-022.md](../modules/arm-lab/shared/requirements/req-022.md) |
| REQ-023 | ปปลดและล็อกแรงบิด | 3 | [req-023.md](../modules/arm-lab/shared/requirements/req-023.md) |
| REQ-024 | การเชื่อมต่อขาดและคำสั่งล้มเหลว | 3 | [req-024.md](../modules/arm-lab/shared/requirements/req-024.md) |

### Block Lab
| ID | ชื่อข้อกำหนด | ACs | ไฟล์ข้อกำหนดในโมดูล |
|---|---|:---:|---|
| REQ-026 | สร้างและทดลองโปรแกรมบล็อก | 4 | [req-026.md](../modules/block-lab/shared/requirements/req-026.md) |

### Code Lab
| ID | ชื่อข้อกำหนด | ACs | ไฟล์ข้อกำหนดในโมดูล |
|---|---|:---:|---|
| REQ-025 | Code Lab — เขียนและรันโปรแกรม Python | 3 | [req-025.md](../modules/code-lab/shared/requirements/req-025.md) |

### My Work
| ID | ชื่อข้อกำหนด | ACs | ไฟล์ข้อกำหนดในโมดูล |
|---|---|:---:|---|
| REQ-011 | บันทึกและเปิดหลายโครงงาน | 4 | [req-011.md](../modules/my-work/shared/requirements/req-011.md) |
| REQ-040 | พื้นที่ร่วมและถังขยะ Guest | 6 | [req-040.md](../modules/my-work/shared/requirements/req-040.md) |
| REQ-041 | เลือกนำเข้าโครงงาน Guest | 5 | [req-041.md](../modules/my-work/shared/requirements/req-041.md) |
| REQ-042 | ประวัติเรียน Guest และตรวจผลใหม่ | 6 | [req-042.md](../modules/my-work/shared/requirements/req-042.md) |

### Quiz & Lesson
| ID | ชื่อข้อกำหนด | ACs | ไฟล์ข้อกำหนดในโมดูล |
|---|---|:---:|---|
| REQ-037 | หลักสูตรและภารกิจสามโหมด | 6 | [req-037.md](../modules/quiz/shared/requirements/req-037.md) |
| REQ-038 | ประเมิน Code/Block อัตโนมัติและ Arm โดยครู | 5 | [req-038.md](../modules/quiz/shared/requirements/req-038.md) |
| REQ-039 | ความคืบหน้าและการติดตามโดยครู | 5 | [req-039.md](../modules/quiz/shared/requirements/req-039.md) |
| REQ-043 | หลักสูตรกลางแบบ Level และ Activity | 4 | [req-043.md](../modules/quiz/shared/requirements/req-043.md) |
| REQ-044 | รหัสบทเรียนและ revision หลักสูตร | 5 | [req-044.md](../modules/quiz/shared/requirements/req-044.md) |
| REQ-045 | นำเข้า Course Plan Sheet | 4 | [req-045.md](../modules/quiz/shared/requirements/req-045.md) |
| REQ-046 | Quiz/Test และคลังข้อสอบแบบ revision | 7 | [req-046.md](../modules/quiz/shared/requirements/req-046.md) |
| REQ-047 | การนับคะแนน Quiz รายหลักสูตร | 5 | [req-047.md](../modules/quiz/shared/requirements/req-047.md) |
| REQ-048 | เสนอและยืนยันเลื่อน Level ทั้งห้อง | 4 | [req-048.md](../modules/quiz/shared/requirements/req-048.md) |

### Web SchoolBot
| ID | ชื่อข้อกำหนด | ACs | ไฟล์ข้อกำหนดในโมดูล |
|---|---|:---:|---|
| REQ-049 | Mapping หลักสูตรกับช่องคะแนน SchoolBright | 5 | [req-049.md](../../schoolbright-web/modules/school-bot/shared/requirements/req-049.md) |
| REQ-050 | Preview และยืนยันส่งคะแนนกิจกรรม | 4 | [req-050.md](../../schoolbright-web/modules/school-bot/shared/requirements/req-050.md) |
| REQ-051 | คะแนนชนและการคุ้มครองคะแนนครู | 5 | [req-051.md](../../schoolbright-web/modules/school-bot/shared/requirements/req-051.md) |
| REQ-052 | สิทธิ์ การส่งซ้ำ และ audit คะแนน | 5 | [req-052.md](../../schoolbright-web/modules/school-bot/shared/requirements/req-052.md) |

---

## 2. ชุดข้อกำหนดเฉพาะเรื่อง (Requirement Packs)

| เอกสาร Pack | สรุปเนื้อหา | อยู่ในโมดูล |
|---|---|---|
| [pack-guest-001.md](../modules/my-work/shared/requirements/pack-guest-001.md) | นโยบาย Guest, พื้นที่ร่วม, การเก็บงาน และการย้ายเข้าบัญชี | `modules/my-work` |
| [pack-content-inventory-001.md](../modules/quiz/shared/requirements/pack-content-inventory-001.md) | รายการเนื้อหาสามโหมด, เกณฑ์ผ่าน, การให้ดาว | `modules/quiz` |
| [pack-hardware-001.md](../modules/arm-lab/shared/requirements/pack-hardware-001.md) | เกณฑ์ตรวจรับหุ่นยนต์ฮาร์ดแวร์จริง และโปรโตคอลการสื่อสาร | `modules/arm-lab` |
| [pack-delivery-001.md](../modules/app-shell/shared/requirements/pack-delivery-001.md) | ขอบเขตการส่งมอบ และกระบวนการตรวจรับ | `modules/app-shell` |

---

## 3. เอกสารประกอบและบริบท (Context & Reference)

| เอกสาร | ใช้อ่านเรื่องใด |
|---|---|
| [scope.md](./scope.md) | ภาพรวม ผู้ใช้ ขอบเขต ข้อจำกัด และสิ่งที่ไม่รองรับ |
| [decisions/INDEX.md](./decisions/INDEX.md) | ข้อสรุปจากผู้ใช้ แยกตามหัวข้อ พร้อมมติที่ถูกแทนแล้ว |
| [open-questions/index.md](./open-questions/index.md) | เรื่องที่ต้องได้คำตอบหรือหลักฐานจากผู้รับผิดชอบ |
| [scope-baseline-001.md](./scope-baseline-001.md) | ความสามารถจริงและส่วนจำลอง ณ วันที่ตรวจฐานเดิม |
| [source-references.md](./source-references.md) | โค้ดและเอกสารที่ใช้กลั่นข้อกำหนด |
