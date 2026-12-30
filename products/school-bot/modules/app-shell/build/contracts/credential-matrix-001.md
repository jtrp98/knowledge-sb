---
title: credential-matrix-001 (app-shell contract)
summary: รวมเอกสารย่อยชุด credential-matrix-001
status: approved
updated: 2026-12-30
---

# credential-matrix-001

## SA-004 — Credential matrix

## ส่วนต่อของสัญญา

- [Matrix process และสิทธิ์](./credential-matrix-001.md)

## เอกสารอ้างอิง

[SEC001-002 (การแยก credential ของ PGGradeDB ออกจาก API)](./credential-matrix-001.md)

ร่างเพื่อ SEC001-002 และ export proof pack; สถานะที่ index. ไม่เก็บค่า secret/connection string และไม่สร้างบัญชี/GRANT. Topology ยังคง client→HTTP API Gateway→SchoolBot gRPC service; worker/adapter เป็น process ภายในของบริการ SchoolBot ไม่ใช่ public API อีกตัว

## เงื่อนไขตรวจรับ matrix

เจ้าของ DB/infra เติมต่อแถว: ชื่อ LOGIN จริง (ไม่ใช่ค่า secret), database/schema, secret-key name/mount, OS/service identity, deploy unit และเจ้าของอนุมัติ. **แยกแถวเมื่อ deploy unit หรือบัญชีต่างกัน** แม้ใช้ชื่อ process/หน้าที่เดียวกัน; แถวรวม Gateway/web-system/admin หรือ worker ข้างต้นเป็นโครงรอแจกแจง ไม่ใช่หลักฐานว่าใช้ identity เดียวกัน

คอลัมน์สิทธิ์ที่มีผลจริงต้องระบุ SELECT/INSERT/UPDATE/DELETE/DDL แยก schema/table พร้อมที่มาจาก direct grants, inherited roles ทุกทอด, PUBLIC และ role ที่สวมผ่าน SET ROLE ได้; ตรวจ ownership ของ database/schema/table/function, superuser/BYPASSRLS และผลต่อขอบเขตที่อ้างด้วย. รวม EXECUTE ของ functions ที่เกี่ยวข้อง (ระบุ schema/name/signature, ผู้เป็น owner, SECURITY INVOKER/DEFINER และสิทธิ์อ่าน/เขียนที่เรียกผ่านได้). แนบหลักฐาน effective privileges ผูกบัญชี/ฐาน/environment/เวลาตรวจและ evidence_ref; ช่องที่ยังไม่ตรวจให้ระบุว่าไม่ทราบ ห้ามสรุปจาก grants ตรงเพียงอย่างเดียว. ถ้าใช้บัญชีกว้างให้ระบุส่วนเกินจริง ไม่เขียนคำว่า read-only จากความตั้งใจของ query. `../db/schoolbot_db.sql` ไม่มีการสร้าง role หรือกำหนดสิทธิ์ฐานข้อมูลตามคำสั่งผู้ใช้ 2026-10-26; ต้องระบุสิทธิ์จริงจากบัญชีที่ deploy แทนการอนุมานจาก DDL

PG preview/confirm และ write ต้องผ่าน worker/adapter ภายในทั้งคู่เพื่อให้ SchoolBot gRPC service API ไม่มี PG credential จริง ตาม security-mitigation-001 MUST-1..5. ช่องภายในต้องมี peer authentication/private exposure, ไม่รับ arbitrary SQL/URL/ปลายทาง/SchoolId จาก client; tenant/actor มาจาก session ที่ SchoolBot gRPC service ตรวจและ adapter ตรวจ context ซ้ำ. วิธี peer auth/host/TLS รอเจ้าของตาม H5 (เงื่อนไข listener/TLS/peer/private ingress และ trust ระหว่างระบบ) ไม่เลือกแทน. แยก process อย่างเดียวแต่ใช้ secret mount ร่วมไม่ถือว่าผ่าน

หลักฐานต้องมี config **ชื่อ key เท่านั้น**, composition-root registration ของสอง process, negative DI test, cross-tenant tests, receipt/reconcile และตัวอย่าง log ที่ไม่มี password/hash/token. การพิสูจน์บัญชีจริง/ฐานทดสอบให้เจ้าของดำเนินการภายใต้ gate เดิม; เอกสารนี้ไม่อนุญาต connection หรือ SQL

## ทางเลือกและสิ่งที่ส่งคน

เลือกแยก process/config โดย reuse adapter/outbox เดิม; ปัดตกการซ่อน SchoolBot gRPC service หลัง HTTP API Gateway หรือ query filter เป็นเหตุอ้างว่า credential แคบลง. บัญชี read-only ที่มีอยู่แล้วเป็นทางเลือกถ้าเจ้าของยืนยันว่ามี; ไม่สร้าง role/GRANT ใน School/PGGradeDB สวน [มติ 029 (ไม่เพิ่ม GRANT ใน School DB/PGGradeDB)](../../../../adr/decisions-029.md). ถ้าแยก secret/process ไม่ได้หรือบัญชียังกว้าง ให้เจ้าของ DB/infra ระบุข้อจำกัดให้ jpo ประเมินก่อนส่งผู้มีอำนาจรับ residual เป็นลายลักษณ์อักษร; ไม่รับความเสี่ยงแทนคน

## หลักฐาน

เอกสารนี้เรียบเรียงหลักฐานที่บันทึกไว้เดิม ไม่ได้ตรวจ source/runtime ซ้ำ.

---

## SA-004 — Credential matrix — Matrix process และสิทธิ์

## เอกสารอ้างอิง

DES-009 (Preview ยืนยัน และส่งคะแนนกลับ SchoolBright) · SA-004 (งานเตรียมหลักฐานความปลอดภัยและ export)

## Matrix process และสิทธิ์

| Process / deploy unit | บัญชี/identity | อ่านที่จำเป็น | เขียนที่จำเป็น | สิทธิ์ที่มีผลจริง (effective privileges) / สิ่งที่ยังไม่พิสูจน์ |
|---|---|---|---|---|
| HTTP API Gateway public edge / web-system/admin Backend for Frontend (BFF) | identity เดิมของแต่ละระบบ; ชื่อ deploy ยังไม่ทราบ | route/auth ตามขอบเขต HTTP API Gateway เดิม; ไม่อ่าน PGGradeDB เพื่อ SchoolBot | ไม่มี grade write ของ SchoolBot | ไม่ได้สำรวจ secret mounts/DB grants ของระบบเดิม; ไม่กล่าวว่า HTTP API Gateway ถือ PG credential จากคำว่า public API |
| SchoolBot service API | login DB account ยังไม่ทราบ; ร่าง DDL ไม่สร้าง role หรือกำหนดสิทธิ์ฐานข้อมูล | SchoolBot session/license/roles/projects/content/results/preview/export | domain+idempotency+audit ตาม DES; confirm สร้าง outbox | API อ่าน key ชื่อ SCHOOL_BOT_DB_CONNECTION_STRING สำหรับ logout; ไม่อ่านค่า. ร่าง DDL ไม่กำหนดสิทธิ์ SELECT/INSERT/UPDATE; ยังไม่มีหลักฐานสิทธิ์จริงของบัญชีที่ deploy |
| SchoolBot gRPC service directory/authorization | บัญชี Master/School เดิม ชื่อยังไม่ทราบ | directory/profile, ครู/roster/term แบบ select เฉพาะคอลัมน์; ไม่ทำ password verifier ซ้ำ | ไม่มี legacy write ตามแบบ | ไม่ทราบ actual grants/ขอบเขตข้าม tenant; School DB residual ยังคง Important ตาม mitigation แม้ใช้ query filter |
| SchoolBot gRPC service API สำหรับ preview/confirm | **ไม่มี PGGradeDB credential ในข้อเสนอ process boundary** | เรียก adapter ภายในให้อ่าน grade context/snapshot | enqueue เท่านั้น ไม่เรียก PG write connection | ต้องพิสูจน์ API start ได้เมื่อไม่มี PG secret และ DI resolve connection/writer ไม่ได้; ยังไม่มีหลักฐาน deploy |
| grade worker/adapter process ภายใน | บัญชี PGGradeDB เดิม ชื่อยังไม่ทราบ; runtime identity แยกจาก SchoolBot gRPC service | PGTGrade/PGTAssessment/PGTGradeDetail/PGTGradeEdits/PGTGradeSetting/PGTGradeAuditLog ตาม DES-009 | เปลี่ยนช่อง owned ใน PGTGradeDetail และ derived fields ที่ parity ยืนยัน; INSERT receipt ใน PGTGradeAuditLog | ต้องให้เจ้าของยืนยันชื่อบัญชีและสิทธิ์จริง; ไม่อ้างว่า DB จำกัดรายช่อง. ไม่มีสิทธิ์สร้าง schema/แถวปลายทางที่ขาดโดยการอนุมาน |
| grade worker/adapter process ภายใน | SchoolBot LOGIN ยังไม่ทราบ; ร่าง DDL ไม่สร้าง role | confirmed snapshot/outbox/ownership และข้อมูลตรวจสิทธิ์ก่อน apply | lease/outbox/receipt linkage/audit ใน SchoolBot DB | DDL เป็นร่าง ไม่ได้พิสูจน์ runtime membership/transaction. ถ้าต้องอ่าน School DB ใช้บัญชีเดิมเฉพาะ process ที่จำเป็นและบันทึก grants จริง |
| grader process | SchoolBot LOGIN ยังไม่ทราบ | job/submission/revision/approved criteria | lease/assessment/current pointer/audit | evaluator ไม่ควรถือ PGGradeDB/legacy passwords; ไม่รับรอง isolation จากเอกสารเพียงอย่างเดียว |
| Desktop/renderer/engines | ไม่มี DB account | ผ่าน host/API ตามสิทธิ์ | ไม่มี direct DB write | ห้ามฝัง credential ใน payload; device/private key ตาม custody ไม่ใช่ DB identity |

รหัสอ้างอิงที่ปรากฏในบันทึกเดิม: SA-004.

## หลักฐาน

SchoolBot API `Program.cs:45–46` อ่านชื่อ key SCHOOL_BOT_DB_CONNECTION_STRING สำหรับ logout ตามผลตรวจเดิม ไม่ได้อ่านค่า secret หรือตรวจ grants ใหม่.

