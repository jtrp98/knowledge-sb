# Handoff: school-bot Standalone Login + Bridge + Organization

> อัปเดต 2026-11-19 · ผู้ใช้อนุมัติ ADR Rev 9 แล้ว ดู [สารบัญโมดูล auth](../../modules/auth/INDEX.md) และ [ใบงาน P0/P1](./standalone-login-p0-p1-work-packages.md) สำหรับเอกสารปัจจุบัน ข้อความด้านล่างเป็นภาพสถานะก่อนอนุมัติ

> วันที่: 2026-11-19 · project: `school-bot` · target: `target/sb-web-school-robot` (branch `dev/golf`)
> สถานะ: **ADR Rev 9 และ spec พร้อมเสนออนุมัติ ยังไม่อนุมัติ** · ยังไม่มีใครแตะโค้ด · SQL ยังไม่มีใครรัน

## 1. โจทย์ตั้งต้น (คำพูดผู้ใช้)
1. เพิ่มระบบ login แยกจาก SchoolBright (standalone)
2. ทุกอย่างที่ทำได้ใน school-bot x SchoolBright ต้องทำได้ใน school-bot standalone
3. User ผูกกับ Level (ชั้นปี) และ Lesson ผูกกับบทเรียน ครูเลือกได้อิสระว่าจะให้นักเรียนแต่ละคนเรียนอะไร

## 2. เอกสารหลัก (อ่านก่อนเริ่มทุกครั้ง)
| ไฟล์ | เนื้อหา |
|---|---|
| `knowledge/school-bot/build/architecture/adr-bridge-tenant-001.md` | ADR Rev 9 · มี **"Decisions — ตารางรวม"** (ข้อตกลงทั้งหมดที่ยังมีผล), phase plan, risk, §12 checklist ก่อน Accept |
| [สารบัญโมดูล auth](../../modules/auth/INDEX.md) | Requirement F1–F8 และ AC, มติ D1–D56, คำถามเปิด และงานเอกสารตามมติ |
| `knowledge/school-bot/build/db/reset-schoolbotdb-rev8-precheck.sql` | อ่านอย่างเดียว ใช้นับข้อมูลก่อนล้าง DB |
| `knowledge/school-bot/build/db/reset-schoolbotdb-rev8.sql` | ล้างแล้วสร้าง SchoolBotDB ใหม่ 45 ตาราง **PK-only** (ไม่มี FK/UNIQUE/index) ใน transaction เดียว + VERIFY |

ถ้าข้อมูลในไฟล์นี้ขัดกับ ADR หรือ spec ให้ยึด ADR/spec

## 3. ข้อตกลงสำคัญ (ย่อ รายละเอียดอยู่ใน ADR ตารางรวม)
- **องค์กร:** `SchoolBotOrganization` มี `SchoolBrightId` nullable ทุกตารางผูก `OrgId` แทน `SchoolId` รวม license
- **Bridge:** canonical model (เช่น `StudentName`) + port + adapter ต่อแหล่งข้อมูล (SchoolBright DB / SchoolBot DB) อยู่ใน backend **ไม่ใช่ JSON/MCP** ใช้กับทุกระบบรวมการเก็บคะแนน ยกเว้นการส่งเกรดเข้า SchoolBright ที่ทำได้เฉพาะองค์กรที่ผูก SB
- **Login:** หน้ากลางหน้าเดียว เลือกองค์กรก่อน ถ้าผูก SB ใช้ flow SchoolBright เดิม ไม่ผูกใช้บัญชี SchoolBot · backend ออก token ส่วน gateway ตรวจ · username ไม่ซ้ำต่อองค์กร · รหัสผ่านขั้นต่ำ 6 ตัว · ผิด 5 ครั้งล็อก 15 นาที · admin องค์กรรีเซ็ตรหัสและปลดล็อกได้ ไม่บังคับเปลี่ยนรหัสหลังรีเซ็ต
- **gateway ↔ backend:** shared key จาก env `ServiceSchoolBotKey` (ไม่มี key กลางเดิม)
- **TAdmin:** ทุกคนทำได้ทุกอย่าง ไม่แยก role · สร้างองค์กร (เริ่มแบบปิด เปิดได้เมื่อมี license, ไม่ลบ ใช้ปิดแทน) · ผูก/เลิกผูก SB · กรอกโควตาบัญชีตอนสร้าง (บังคับ ไม่ผูก license) · สร้าง admin คนแรกขององค์กร
- **บัญชีในองค์กร:** ตารางเดียว + enum Kind · role = org_admin / teacher / student (บุคลากรหลาย role ได้ นักเรียนแค่ student) · ห้ามเปลี่ยน Kind · ห้ามถอน admin คนสุดท้าย · ข้อมูลนักเรียน: รหัส ชื่อ นามสกุล เลขที่ · รหัสนักเรียนไม่ซ้ำในองค์กรและเป็น username เริ่มต้น
- **บัญชี SB กับ standalone:** แยก 2 บัญชี ไม่เชื่อมกัน
- **DB:** ยังไม่มีผู้ใช้จริง ล้าง SchoolBotDB ได้ **ผู้ใช้ล้างเอง** · PK-only ทั้งหมด · หลักสูตรกลางล้างทิ้งได้ ไม่ seed
- **Level = ชั้นปี:** map จาก `TSubLevel.MasterCode` ของ SB (เฟสแรก ป.1–6 = 211–216 **ยังต้องยืนยันจาก DB จริง**) · ครูแก้ได้ทั้ง 2 โหมด โหมด SB ค่าที่แก้ใช้แค่เทอมนั้น · Level ใช้ช่วยครูเลือกและใช้ในรายงาน ไม่มอบหมายอัตโนมัติ
- **เทอม:** บังคับมี · ปีการศึกษาไทย 2 เทอม (16 พ.ค.–31 ต.ค., 1 พ.ย.–31 มี.ค.) · ระบบสร้างปีถัดไปเอง · ช่วง 1 เม.ย.–15 พ.ค. ใช้เทอมล่าสุด
- **การมอบหมาย:** มอบทั้งหลักสูตรหรือรายบทเรียน (ไม่มอบรายด่าน) · รายกลุ่ม + รายคนเห็นรวมกัน · นักเรียนเห็นเฉพาะที่มอบหมาย · การเปิด/ปิดรายด่านยังอยู่เป็นชั้นที่สอง · ยกเลิกแล้วซ่อนแต่เก็บผล · หลักสูตร retire ทำต่อจนจบเทอม
- **standalone:** ทำได้ทุกอย่างรวม export คะแนน (.xlsx) ขาดแค่ผูกวิชาและส่งเกรดเข้า SB
- **ผูก SB:** องค์กรที่ "เคยใช้งาน" (มีข้อมูลการเรียนใดๆ รวมที่ลบ/ยกเลิกแล้ว) เปลี่ยนโรงเรียน SB ไม่ได้ และองค์กร standalone ที่เคยใช้งานแล้วห้ามผูก SB ในเฟสแรก · license หมดอายุ: องค์กรเปิดค้างแต่ได้ `LICENSE_REQUIRED`
- **โดเมน/แบรนด์/Desktop build:** เดียวกัน

## 4. Phase plan
ลำดับ: P0/P1 → P2 คู่ขนาน P3 → P4 คู่ขนาน P5 → P6

| Phase | ส่งมอบ |
|---|---|
| P0 | ปิดช่องโหว่ FE (middleware ไม่ตรวจลายเซ็น JWT, รหัสกลาง `Teacher`/`SB2026`, fallback ตอน gateway ล่ม, secret ค่าเริ่ม hard-code) + `ServiceSchoolBotKey` |
| P1 | ผู้ใช้ reset DB · แก้ entity/DbContext/`DatabaseSelfCheck` ให้ตรง 45 ตาราง · `SchoolBotOrganization` + หน้า TAdmin · `OrgResolver` · principal `org:{OrgId}:` · entitlement `org_id` · วัด performance (R-18) |
| P2 | Bridge: ports + SchoolBright adapters + export .xlsx |
| P3 | ตัวตน standalone + login กลาง + token + ล็อก/ปลดล็อก/รีเซ็ต |
| P4 | standalone adapters + เทอมอัตโนมัติ + จัดการผู้ใช้/กลุ่ม + import CSV + โควตา/role |
| P5 | Desktop standalone + release |
| P6 | Level + การมอบหมาย + แผนที่ Lesson Missions ใหม่ |

## 5. ขั้นถัดไป
1. **ผู้ใช้ตัดสินว่าจะ Accept ADR หรือไม่** (ยังไม่อนุมัติ) — ถ้า Accept: เปลี่ยน status ใน ADR, ส่ง `pm` แตกใบงาน P0/P1, แก้เอกสารที่ขัดตาม spec §8 (module quiz R12 "6 การ์ดเข้าได้ทุกอัน", นิยาม Level ในเอกสาร DB, เอกสารที่ใช้ SchoolId เป็นแกน, สร้าง `modules/auth/INDEX.md`, มติ 010/011 ใน `shared/decisions/`)
2. ข้อเสนอที่ผู้ใช้ต้องยืนยันตอนอนุมัติ: Bridge เฟสแรกรองรับแค่ SchoolBright + SchoolBot (custom mode เลื่อนไป)
3. งานตรวจระหว่าง P1:
   - ยืนยัน master code: `SELECT DISTINCT "MasterCode","SubLevel" FROM "TSubLevel"` บน DB SchoolBright
   - รัน precheck ทุก env และทดสอบ reset SQL บน PostgreSQL ว่างก่อน (ยังไม่เคยทดสอบ — Docker Desktop ไม่ได้เปิดในรอบก่อน)
   - ตรวจว่า prod ใช้ dev signing key (`schoolbot-dev-1`) หรือไม่
   - file:line หลายจุดใน ADR/spec มาจาก subagent ยังไม่ได้ตรวจซ้ำ ให้ `check` ยืนยันตอนเขียนใบงาน
   - TODO ใน SQL ของ build/DBA: TODO-1 (`License.SchoolName`), TODO-2 (คอลัมน์ refresh token), TODO-8 (ความยาว AdminId), TODO-9 (`CreateBy` เป็น integer)

## 6. OQ ที่ยังเปิด (ไม่บล็อก P0–P6)
- **ต้องตอบก่อนเปิด standalone บน production:** OQ-10 PDPA ข้อมูลเด็ก · OQ-27 การคิดเงิน/trial · OQ-45 offline grant บน Desktop หลัง license หมด · OQ-40 คอลัมน์/สิทธิ์ export · OQ-53 บทเรียนที่มอบหมายถูกลบใน revision ใหม่
- **ทีหลังได้:** OQ-14 หลักสูตรขององค์กรเอง · OQ-15 ข้อจำกัด 1 map ต่อ Level · OQ-18 role ผู้ปกครอง · OQ-20 มอบหมายข้าม Level · OQ-26 custom mode · OQ-34 ย้ายงานข้ามบัญชี · เทอม 3/ซัมเมอร์ · ระดับชั้นนอก ป.1–6 · กฎ username/password รายองค์กร

## 7. เรื่องอื่นที่พบระหว่างทาง
- `baan status` error เพราะ lessons gateway ยังอ้าง path เก่า `target/sb-api-gateway` (ย้ายไป `target/schoolbright-microservice/sb-api-gateway` แล้ว) แก้ด้วย `baan target check`
- gateway ปิด route School Bot ใน Production (`SchoolBotRegistration.cs:34-37` — ยังไม่ได้ตรวจซ้ำ)
