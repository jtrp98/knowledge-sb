# งานเอกสารตามมติ Standalone Login

## สถานะ P1

- ผู้ใช้ส่งผล VERIFY ของ baseline Rev 10 ผ่าน 17/17 ข้อ
- DBML อ้างอิง baseline 46 ตาราง ดู [สารบัญฐานข้อมูล](../../../build/db/index.md) และ [พจนานุกรม LoginEvent](../../../build/db/data-dictionary/schoolbot-login-event.md)
- School Bot มี gRPC สำหรับ TAdmin และหน้าองค์กร Gateway มี route ที่ตรวจสิทธิ์ TAdmin และซิงก์ proto แล้ว ผู้ใช้เลือกข้ามการวัด PostgreSQL ด้วยข้อมูลจำลองขนาดใหญ่ใน P1-05

## 8. รายการที่ต้องแก้หลังอนุมัติ

ADR Rev 9 ได้รับอนุมัติเมื่อ 2026-11-19 ตารางด้านล่างเก็บรายการเดิมและที่มาของงาน

| งาน | สถานะ Knowledge ณ 2026-11-19 |
|---|---|
| P-1 Quiz R12 | ปรับ [ข้อกำหนด F3](../../quiz/shared/requirements/f3-lessons-missions.md), [feasibility](../../quiz/design/feasibility/R12.md) และ [UX handoff](../../quiz/design/lessons-missions-handoff.md) ให้ใช้อ้างอิง P6 ได้ ส่วนการออกแบบและตรวจรับ UX อยู่ใน P6 |
| P-2 Level | ปรับ [SchoolBotLevel](../../../build/db/data-dictionary/table-010.md) ให้หมายถึงชั้นปีตามมติ ค่า master code ยังรอหลักฐาน TODO-11 |
| P-3 Tenant | อัปเดต [สัญญา idempotency](../../../build/architecture/idempotency-001.md) และ [สัญญาตัวตน](../../../build/db/data-contract-rules-identity.md) สำหรับ Rev8 พร้อมสัญญา Rev7 สำหรับเทียบระบบเดิม การตรึง SQL baseline และ rollback อยู่ใน SL-P1-01 |
| P-4 หลักฐาน as-built | ติดป้ายขอบเขตหลักฐาน [CourseRun](../../quiz/build/contracts/course-run-selection-001.md) และ [เว็บครู](../../../../schoolbright-web/modules/school-bot/INDEX.md) ตามการสำรวจ 2026-11-18 การตรวจพาธ สิทธิ์ และข้อกำหนด R1–R8 รายข้อยังใช้หลักฐานจาก build/check |
| P-5 โครง auth | ย้ายสเปกเข้า [สารบัญโมดูล](../INDEX.md) พร้อมข้อกำหนด มติ คำถามเปิด และหลักฐานเดิม |
| มติเดิมและงานผูกองค์กร | เพิ่มขอบเขตใหม่ใน [มติ 010](../../../shared/decisions/decisions-010.md) และ [มติ 011](../../../shared/decisions/decisions-011.md) งานผูกองค์กรยังมี [สองคำถามสำหรับ SL-P1-03](./oq.md) |

| # | สิ่งที่ต้องแก้ | ที่อยู่ | เหตุ | ผู้รับผิดชอบที่เสนอ |
|---|---|---|---|---|
| P-1 | R12 ของ module quiz ("หน้าเลือก Level 6 การ์ด เข้าได้ทุกอัน") ขัดกับ D39 (นักเรียนเห็นเฉพาะบทเรียนที่ถูกมอบหมาย) และ D45 (เปิด/ปิดด่านเป็นชั้นที่สอง) · ต้องเปลี่ยน requirement, UX handoff และ feasibility ของ R12 ให้เป็นการแสดงตามการมอบหมาย | `knowledge/school-bot/modules/quiz/INDEX.md` (แถว R12), `modules/quiz/design/feasibility/R12.md`, `modules/quiz/shared/requirements/f3-lessons-missions.md` | D39, D45 | spec (requirement) + survey/ui (หน้าจอ) |
| P-2 | เอกสาร DB ที่นิยาม `SchoolBotLevel` ว่า "ไม่ใช่ชั้นปี" ขัดกับ D5 (Level = ชั้นปี) | `knowledge/school-bot/build/db/data-dictionary/table-010.md` | D5 | arch |
| P-3 | เอกสารที่ยังอ้าง `SchoolId` ของ SchoolBright เป็นแกน tenant ต้องเปลี่ยนเป็น `SchoolBotOrganization` | `knowledge/school-bot/build/db/data-contract-rules-identity.md` และเอกสาร data model ที่เกี่ยวข้อง | D1, D10 | arch |
| P-4 | knowledge gaps ใน §5 (course-run-selection-001 ล้าสมัย, กฎ 1 run ต่อห้องไม่ตรงโค้ด, เอกสารเว็บครู R1–R8 ไม่ตรงโค้ด) | ตาม §5 | ข้อค้นพบจากการสำรวจ | spec + arch |
| P-5 | สร้าง `modules/auth/INDEX.md` และย้ายร่างนี้เข้าโครง `shared/requirements.md` + `shared/oq.md` ตามแบบ module อื่น เพื่อให้ `baan --index` เห็น module | `knowledge/school-bot/modules/auth/` | ยังไม่มีโครง module | spec |
