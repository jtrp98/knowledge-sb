---
title: timetableai — Design (Part 1)
summary: สถาปัตยกรรม, Data Model และ Design Contracts หลักของ timetableai
status: approved
updated: 2026-12-30
---

# timetableai — Design (Part 1)

## timetableai — Modules

## Modules

> DES-001 — traceability: การจัดกลุ่มต่อไปนี้สรุปจาก §4 Feature Catalog และตารางความครอบคลุมใน §33 เท่านั้น (การแบ่ง phase/task เป็นของ Plan — ยังไม่มี plan.md)

| Module | ครอบคลุม | อ้างอิงในเอกสาร |
|---|---|---|
| Module A — ตั้งค่ากติกาของปีการศึกษา | F1–F6: settings, subject-settings, create-class-period, manage-timetable (กลุ่มครู + ครูที่ปรึกษา) | §3 Flow A, §5.2–5.5, DES-007 |
| Module B — สร้าง/จัดการตารางสอน | F7–F11: รายการตารางของปี, Generate (CP solver), ปรับมือ, บันทึก, export | §3 Flow B–D, §5.6–5.7, DES-003, DES-006 |
| Module C — ฐานรากที่ใช้ร่วมทั้งโมดูล | F12 (ปีการศึกษาเป็นศูนย์กลางการเข้าถึง) + ชั้น proxy/backend/data ที่ทุกหน้าเรียกผ่าน | §13, §25, DES-004, DES-005, DES-008 |
| **Module D — มิติภาคเรียน + การคัดลอกข้ามเทอม-ปี** *(Rev 4 — ยังไม่ implement)* | REQ-012 (เปลี่ยนหน่วยการทำงานเป็น (โรงเรียน, ปี, เทอม) ทั้งโมดูล → กระทบทุก feature ของ Module A/B/C), REQ-013 (copy กติกา/ตาราง) | §27.5, §34 (DES-009), §35 (DES-010), §13 หมายเหตุ Rev 4, D36–D37, R13–R18 · Rev 5: §35.7 (5 จุดเข้า), D45, R25 · Rev 6: §35.8 (แทนที่ทั้งหมด/บล็อก/คัดลอกบางส่วน/เลือกบางตาราง), R29 |
| **Module E — กติกาการจัดตารางชุด UI redesign Phase 2** *(Rev 5/6 — ยังไม่ implement)* | REQ-014 (บล็อก Generate), REQ-015 (continuity บังคับจริง + กลุ่มวิชา), REQ-016 (ห้องประจำวิชา + ความจุ + ครูผู้ดูแลห้องเป็นข้อบังคับ + ค่าห้องต่อปี/เทอม + นับการใช้ห้องของ `/academic`), REQ-017 (เพดานชั่วโมงเต็ม), REQ-018 (ครูประจำชั้นจำกัดห้อง) — กระทบหน้า settings/subject-settings ของ Module A (+ หน้าตั้งค่าห้องที่ตำแหน่งยังไม่กำหนด — OQ-31 ค) และ solver + validateDrop ของ Module B · ส่วน REQ-016 มี read ข้ามระบบไป Service Academic และผูก Module D (ค่าห้องต่อเทอม) | §36–§40 (DES-011–DES-015), §42 (DES-017), §27.6 (ก–ค), D38–D44, D46–D48, R20–R24, R26, R30, R31 |
| **Module F — ส่งตารางเข้า `/academic`** *(Rev 5/6 — ยังไม่ implement · cross-backend)* | REQ-019 (ปุ่ม "ใช้งานตารางสอน" → Service Academic: แทนที่ทั้งหมดต่อ (ห้องเรียน, เทอม), หลายชุดต่อครั้ง, `isActive` เป็น gate, บันทึกผลการส่ง) — บันทึกผลการส่งถูกใช้ย้อนโดย Module E (BR-56) | §41 (DES-016), §27.6 (ง), §22 หมายเหตุ Rev 5/6, D47, R19, R27, R28 |
| **Module G — ความปลอดภัยของ API** *(Rev 8/9 — ยังไม่ implement · cross-cutting)* | OQ-1/req OQ-29: Bearer JWT ของระบบ SB, tenant binding, สิทธิ์เมนูต่อหน้า (401/402/403/404/422 — §43.2a) ครอบทุก endpoint ของ backend (รวม endpoint ใหม่ของ Module D/E/F โดยอัตโนมัติ) · D17 ยอมรับชั่วคราว · (Rev 11) การแสดงเมนู Sidebar ตามสิทธิ์เดียวกัน — ไม่มีสิทธิ์ = แสดงแบบปิด (OQ-35) | §43 (DES-018), §47 (DES-022), DES-005/DES-008 หมายเหตุ Rev 8, D49, D50, D53, R32, R33 |
| **Module B (เพิ่ม Rev 8)** — ผลการ Generate | REQ-008 แจ้ง shortfall หลัง Generate (OQ-6) + REQ-002 ความเข้มข้นแบบ soft ต่อตาราง + สรุปผล (req OQ-30) | §45 (DES-020), §44 (DES-019), §27.7 (ก), D51, R34 |
| **Module H — เก็บกวาด legacy** *(Rev 8/9)* | OQ-5 / REQ-020: ลบโค้ดที่อ้าง `Tbl_TeachingSchedule` + endpoint/proxy `Schedule*` (page-old หายแล้ว) — **ไม่ DROP ตาราง/ข้อมูล** (Rev 9) | §46 (DES-021), §27.7 (ข), D52, R35 |

---

---

## timetableai — Data Model

## Data Model

**27. Data Architecture**

> DES-004 — traceability: หัวข้อนี้คือมุมมอง schema/ER เชิงลึกของ entity ที่สัญญา DES-004 สรุปไว้

**27.1 ความสัมพันธ์ข้อมูล (ฐาน A — AITimeTable, เขียนได้; ทุกเส้นคือ app-level reference — ไม่มี FK ใน schema จริง):**

```mermaid
erDiagram
    Tbl_Setting ||..o| Tbl_LinkSubjectSetting : "nSettingID - สร้างให้เองถ้ายังไม่มี"
    Tbl_LinkSubjectSetting ||..o{ Tbl_LinkSubjectSettingDetail : "full replace ทุกครั้งที่ save"
    Tbl_ClassPeriod ||..o{ Tbl_TeacherGroup : "nClassPeriodID - เปลี่ยน = ล้างเวลา 7 วัน"
    Tbl_ClassPeriod ||..o{ Tbl_Timetable : "nClassPeriodID"
    Tbl_Timetable ||..o{ Tbl_TimetableClass : "upsert รายห้องตาม nClassID"
    Tbl_TeacherClassAssignment }o..|| TSubLevel : "nSubLevelID - อ้าง school DB"
    TYear ||..o{ TTerm : "school DB อ่านอย่างเดียว"
    TCurriculum ||..o{ TPlan : "school DB"
    TPlan ||..o{ TPlanCourse : "school DB"
    TPlanCourse }o..|| TPlane : "วิชาแม่"
    TPlanCourse ||..o{ TPlanCourseTeacher : "ครูผู้รับผิดชอบ"
    TTermSubLevel2 }o..|| TSubLevel : "ห้องเรียน"
```

**27.2 Entity ฐาน A — responsibility / read / write / lifecycle:**

| Entity | Responsibility | ใครอ่าน | ใครเขียน | Lifecycle / ข้อจำกัด |
|---|---|---|---|---|
| `Tbl_Setting` | กติกากลางรายปี — แหล่งเดียวของเพดานครู/homeroom/continuity/intensity | generator + วางมือ (ผ่าน Setting/Get — default object ถ้ายังไม่มีแถว) | Setting/Set (lookup แล้วสร้างเอง — D11), ClassContinuity/Set, LinkSubjectSetting/Set (สร้างแทนถ้าไม่มี) | upsert แถวเดียวต่อ (school, year); **ไม่มี isDeleted**; ไม่มี unique index |
| `Tbl_ClassPeriod` | template คาบ = โครงกริดของทุกอย่าง | ทุกหน้า + generator | ClassPeriod/Set\|Delete | soft delete; **ไม่มีกันลบ template ที่ตารางกำลังใช้**; ไม่มีกันชื่อซ้ำ |
| `Tbl_TeacherGroup` (CLR class ชื่อ `Tbl_TeacherSchedule`) | กลุ่มครู + เวลาไม่ว่าง 7 วัน (jsonb รายวัน) | generator (isOn=false = ครูไม่ว่าง) + หน้ารายครู | TeacherGroup/* (SetTeachers = full replace CSV) | soft delete; เปลี่ยน template = backend ล้างเวลาทั้ง 7 วัน (WebAPIController.cs:1578-1592) |
| `Tbl_TeacherClassAssignment` | ครูที่ปรึกษารายระดับ/ห้อง → แหล่ง "คุณสมบัติครู" | หน้า generate (GetTeachersByClass) | Set\|Delete | soft delete; อนุญาตระดับซ้ำ (D7) |
| `Tbl_Timetable` | หัวตาราง 1 ชุด (ชื่อ/ปี/template/หลักสูตร/แผน CSV/isActive) | [year] page, generator (conflict) | Timetable/Set (upsert), SetStatus, Delete | สร้างใหม่ isActive=true; soft delete cascade ลูก |
| `Tbl_TimetableClass` | กริดรายห้อง = **snapshot jsonb 7 วัน** | Timetable/Get, GetAllByYear | Timetable/Set → UpsertTermSubLevel2Rows | จับคู่ in-memory ตาม nClassID (ไม่มี unique — D31); ห้องที่หายจาก payload ถูก soft delete |
| `Tbl_LinkSubjectSetting` + `_Detail` | กติกาตรึงวิชา (พ่อ: กลุ่มห้อง+template; ลูก: วิชา+คาบ+วัน) | generator (ผ่าน SubjectSettings/Get) | LinkSubjectSetting/Set (full replace รายลิงก์), Delete | soft delete; save = ลบของเดิมทั้งชุดแล้วใส่ใหม่ — non-atomic (D29) |

**27.3 Snapshot semantics (หัวใจของ data model):** เซลล์ jsonb (`ItemTimetableSubject` — Request.cs:298-320) เก็บทั้งโครงเวลา **และ** ข้อมูลวิชา/ครู/ห้อง/เครดิต/สี/รหัส SB ณ วินาทีบันทึก → ตารางที่บันทึกแล้ว**ไม่ผูกกับข้อมูลหลักด้วย key ใด ๆ** แก้ชื่อวิชา/ย้ายครูทีหลังไม่กระทบตารางเก่า (BR-20) และการ restore จับคู่เซลล์ด้วย `sStartTime` รายวัน ไม่ใช่ id

**27.4 ข้อเท็จจริง schema:** PK-only ทุกตาราง (ไม่มี FK/unique/check); **ไม่มี EF Migrations และไม่มี EnsureCreated/Migrate** — schema ดูแลด้วย SQL มือ (dump ใน repo เก่ากว่าจริง — D24); jsonb mapping ผ่าน fluent config เฉพาะ 7 คอลัมน์รายวันของ `Tbl_TimetableClass`; UTC converter กับทุก DateTime; school DB อ่านผ่าน `StudentDataContext` (TYear/TTerm/TSubLevel/TTermSubLevel2/TCurriculum/TPlan/TPlanCourse/TPlane/TPlanCourseTeacher/TEmployees/TClassMember)

**27.5 Target data model ของมิติภาคเรียน (REQ-012) — `Data/schema: changed` · ยังไม่มี human schema confirmation ที่ตรวจได้จากบันทึก 2026-10-04**

> **Approval provenance (ตรวจ 2026-10-09):** ประวัติที่เคยอ้าง "เซ็นแล้ว 2026-10-04" อยู่ใน `archive.md:2717` verbatim และระบุว่า AskUserQuestion ไม่ได้รับคำตอบแล้วใช้ข้อเสนอของ design เอง จึงไม่ใช่คำยืนยัน/sign-off ของมนุษย์ตาม standards/engineering/README.md · รูป schema/ชนิด/กติกาทางเทคนิคในหัวข้อนี้คงเดิมในฐานะข้อเสนอ; การทำ dev ตามขอบเขตที่ผู้ใช้อนุญาตและ verdict BE-010 เดิมไม่เปลี่ยน · ห้ามใช้ประวัตินี้เป็นสิทธิ์เริ่ม schema ใหม่/DDL/migration/shared-environment deploy; งานที่รอเจ้าของยืนยันพักตาม `plan/index.md ## Waiting on Human` #4/#5

> **สถานะ: ข้อเสนอทางเทคนิคที่ผูกกับ requirement ที่ยืนยันแล้ว — ยังไม่มีแถว/คอลัมน์ใดถูกแก้** สัญญาเชิงกติกาอยู่ที่ §34 (DES-009) หัวข้อนี้คือรูป schema เป้าหมายเท่านั้น · **ห้าม engineer แตะ schema ก่อนคนเซ็น** (ประตูมนุษย์: schema change + migration/backfill)

**(ก) ชนิดและชื่อของคีย์เทอม — จุดที่ต้องแก้ความเข้าใจจาก requirement.md**

`requirement.md` (REQ-012 หมายเหตุ) พูดถึง `nTermID`; **schema จริงไม่รองรับชื่อ/ชนิดนั้น**: PK ของ `TTerm` ใน school DB คือ **`nTerm` ชนิด `string`** ไม่ใช่ int (Models/TTerm.cs:16 — EVD-025) และ endpoint ที่มีอยู่แล้วก็คืนค่าเป็น `sTermID = x.nTerm` (WebAPIController.cs:143 — EVD-026) · ตารางอื่นของ school DB ที่อ้างเทอมก็ใช้ string ทั้งหมด (`TTermSubLevel2.nTerm`, `TClassMember.nTerm`)

→ **ข้อเสนอ: คอลัมน์ `sTermID varchar NULL` เก็บ `TTerm.nTerm` ตรง ๆ** — รูปแบบเดียวกับที่ `nYear` เก็บ `TYear.nYear` วันนี้ (อ่านอย่างเดียว ไม่มี FK ตามข้อเท็จจริง §27.4)
ห้ามใช้ `numberTerm`/`sTerm` เป็นคีย์: ทั้งสองไม่ unique ข้ามปี/ข้ามโรงเรียน ใช้ได้เฉพาะการแสดงผลและการเรียงลำดับ · ชื่อคอลัมน์/ชนิดสุดท้ายเป็น **SA-Q1 (รอยืนยัน)**

**(ข) ตารางที่ได้คอลัมน์ใหม่จริง — 4 ตาราง ("ราก" ที่วันนี้ถือ `nYear` เอง)**

| ตาราง | วันนี้ | หลังเปลี่ยน | จุดที่ต้องแก้ตาม |
|---|---|---|---|
| `Tbl_Setting` | `nYear int?` (Models/Tbl_Setting.cs:12) — 1 แถวต่อ (school, year) | + `sTermID` → 1 แถวต่อ **(school, year, term)** | lookup ที่ `Setting/Set` (:2046 — EVD-033) และ `Setting/Get` (:1967) ต้องเติมเงื่อนไขเทอม ไม่ใช่แค่ส่งค่าไปเก็บ |
| `Tbl_ClassPeriod` | `nYear int?` (:12) | + `sTermID` → template เป็นของเทอม | `ClassPeriod/Get` (:816), `Set` (:856) · **ตัวนี้เป็นตัวส่งต่อขอบเขตให้ `Tbl_TeacherGroup` และ `Tbl_LinkSubjectSetting`** |
| `Tbl_TeacherClassAssignment` | `nYear int?` (:11) | + `sTermID` | `TeacherClassAssignment/GetAll` (:2107), `GetAllByYear` (:2167), `Set` (:2289) |
| `Tbl_Timetable` | `nYear int` (:12) | + `sTermID` | `Timetable/GetAllByYear` (:2809 — EVD-035), `Get` (:2579), `Set` (:2626) · เป็นตัวกำหนด conflict set ของ BR-17 (§34.3) |

**(ค) ตารางที่ *ไม่* ได้คอลัมน์ใหม่ — เพราะวันนี้ก็ไม่ได้ถือ `nYear` เอง (derive ตามแม่)**

| ตาราง | ขอบเขตวันนี้ derive จากอะไร | หลักฐาน | ผลเมื่อแม่มี `sTermID` |
|---|---|---|---|
| `Tbl_TeacherGroup` (CLR `Tbl_TeacherSchedule`) | **ไม่มีคอลัมน์ปีเลย** — `TeacherGroup/GetAll|GetAllByYear` กรองปีด้วยการหาชุด `nPeriodID` ของปีนั้นก่อน แล้วค่อยกรองกลุ่มด้วย `nClassPeriodID` | Models/Tbl_TeacherSchedule.cs:12-20 (EVD-029) · WebAPIController.cs:1868-1875, 1921-1927 (EVD-028) | กลุ่มครูกลายเป็นของ (ปี, เทอม) ของ template ที่ผูกไว้ **โดยอัตโนมัติ** — แก้เฉพาะ query ที่หา `periodIDsInYear` ให้เป็น `periodIDsInYearTerm` |
| `Tbl_LinkSubjectSetting` + `_Detail` | ไม่มีทั้ง `nSchoolID`/`nYear` — ผูกผ่าน `nSettingID` (→`Tbl_Setting`) + `nPeriodID` (→`Tbl_ClassPeriod`) | Models/Tbl_LinkSubjectSetting.cs:9-14 (EVD-039) | ได้เทอมตาม setting/template ที่อ้าง |
| `Tbl_TimetableClass` | ลูกของ `nTimetableID` เท่านั้น | Models/Tbl_TimetableClass.cs:11-13 | ได้เทอมตามตารางแม่ · **และ `nClassID` เป็นห้องของเทอมอยู่แล้วโดยธรรมชาติ** (EVD-030) |

**ทางเลือกที่พิจารณาแล้วและไม่เลือก:** เติม `sTermID` ซ้ำลง 3 ตารางนี้ด้วย (denormalize ให้ query ตรง) — **ไม่เลือก** เพราะจะเกิดแหล่งความจริง 2 ที่ (คอลัมน์ของตัวเอง vs เทอมของแม่) ในระบบที่ **ไม่มี FK/constraint ใดคอยบังคับให้ตรงกัน** (§27.4, DES-001 Fallback) — ค่าที่ค้างไม่ตรงกันจะกลายเป็นข้อมูลข้ามเทอมเงียบ ๆ ซึ่งแย่กว่าการ join เพิ่มหนึ่งชั้น · หากผู้ตัดสิน schema เลือกทาง denormalize ต้องมาพร้อมกฎการเขียนที่อัปเดตทั้งสองที่พร้อมกันทุกครั้ง และ §34 ต้องถูก amend ก่อน implement

**(ง) index ที่ควรมาพร้อมกัน (ไม่ใช่ข้อบังคับของ REQ-012 แต่เป็นจุดที่ถูกที่สุดที่จะทำ)**

`Tbl_Setting` วันนี้ไม่มี unique index (D11) และการเพิ่มมิติเทอมทำให้จำนวนแถวต่อโรงเรียนคูณจำนวนเทอม → โอกาสได้แถวซ้ำเพิ่มขึ้นตามตัวคูณ (R15) · ข้อเสนอเดิม §32.1 ข้อ 3 (unique index) จึงมีน้ำหนักขึ้น: `unique (nSchoolID, nYear, sTermID)` บน `Tbl_Setting` และ `unique (nTimetableID, nClassID)` บน `Tbl_TimetableClass` (D31) — **เป็นการตัดสินใจ schema แยกเรื่อง ต้องยืนยันพร้อมกันในรอบเดียวกัน ไม่ใช่ของแถมที่ engineer เพิ่มเอง**

**(จ) Migration / backfill (AC-028) — ลำดับบังคับ**

ข้อจำกัดจริงที่กำหนดวิธีทำ: **ไม่มี EF Migrations และไม่มี EnsureCreated/Migrate** (§27.4) → DDL เป็น SQL มือ · และ **module DB กับ school DB อยู่คนละ host** (`ConnectionStrings` — `DefaultConnectionForPostgreSQL` ≠ `SchoolConnectionForPostgre` — EVD-032) → **backfill ไม่สามารถเป็น SQL join เดียวได้** ต้องอ่าน `TTerm` ผ่าน application/สคริปต์ที่ต่อได้ทั้งสองฝั่ง

1. เพิ่มคอลัมน์ `sTermID` แบบ **nullable ไม่มี default** ทั้ง 4 ตาราง (แถวเดิมทั้งหมด = NULL, ระบบเดิมยังทำงานได้เหมือนเดิม)
2. deploy code ที่ **อ่านแบบเข้ากันได้ย้อนหลัง**: `sTermID` ที่ส่งมาเป็น null/ละเว้น = พฤติกรรมเดิมทั้งปี และแถวที่ `sTermID IS NULL` ยังถูกอ่านเห็น (นี่คือ Fallback ของ DES-009)
3. backfill: ต่อ (nSchoolID, nYear) หา `TTerm` ที่ `SchoolID` ตรง, `nYear` ตรง, `cDel != "1"` แล้วเลือก **เทอมแรกตาม `dStart`** (tie-break: `numberTerm` น้อยสุด) → เขียน `sTermID` ของทุกแถวของ (school, year) นั้น — นี่คือคำแปลทางเทคนิคของ "default เป็นเทอม 1" ตาม AC-028 (ยึด `dStart` เพราะ `numberTerm` เป็น nullable ใน model จริง)
4. (Rev 11) รายงาน backfill บันทึกจำนวนแถวที่ยังเป็น NULL ต่อ (school, year) **เป็นข้อมูลประกอบ** — ไม่ใช่เงื่อนไขให้คนแก้ก่อนขั้นถัดไปอีกต่อไป (OQ-36)
5. เปิดโหมดที่ทุกการเขียนใหม่ต้องมี `sTermID` (บังคับที่ app layer เท่านั้น ตาม DES-001 Fallback)

**จังหวะ cutover (Rev 12 — SA-Q3 ปิด per user chat 2026-09-30: "เริ่มเลย"):** โหมดบังคับเทอม (ขั้น 5 + VR-9) **มีผลตั้งแต่ release ของ DES-009 — ไม่มีช่วงผ่อนผัน (grace period)** ให้ frontend เดิมที่ไม่ส่งเทอม → ขั้น 1–5 ทำใน release window เดียว: DDL → backfill → deploy backend + frontend ที่ส่ง `sTermID` **พร้อมกัน** · ความสามารถอ่านแถว NULL ของขั้น 2 ยังต้องมี (BR-17a, แถวของปีที่ไม่มี `TTerm`) แต่ไม่มีช่วงที่ backend รับ request ไม่มีเทอมหลัง release · **ไม่มีวันที่ตามปฏิทิน** — ผู้ใช้ไม่ได้ให้วัน; วัน release เป็นของคนที่สั่ง deploy (SA ไม่กำหนด ไม่เดา)

**ข้อมูลในฐานข้อมูลโมดูล (Rev 12 — แทนเงื่อนไขก่อนขั้น 3 ของ Rev 11 ที่อยู่ใน ประวัติ Git (`archive/pre-v3-unify`)):** ผู้ใช้ยืนยัน 2026-09-30 ว่าฐานข้อมูลโมดูล (backend dev ที่ production ชี้อยู่ — R32) **มีเฉพาะข้อมูลทดสอบ ไม่มีข้อมูลโรงเรียนจริง** → เงื่อนไขนี้ผ่านแล้ว ไม่ใช่จุดหยุดของ migration อีก · **ต้องยืนยันซ้ำถ้ามีข้อมูลโรงเรียนจริงเกิดขึ้นก่อน backfill ถูกรัน** (R36) — ถ้ามี → OQ-36/OQ-37 เปิดใหม่ (ข้อความ SA-Q2 เดิมใน ประวัติ Git (`archive/pre-v3-unify`))

**กรณีที่ backfill แปลไม่ได้ (Rev 11 — OQ-36 / SA-Q2 ปิด per user chat 2026-09-30: ข้อมูล legacy เป็นข้อมูลช่วงทดสอบ ไม่ต้องดูแล · ข้อความเดิมอยู่ใน ประวัติ Git (`archive/pre-v3-unify`) · Rev 12 — OQ-37: "ไม่ต้องสนใจข้อมูลเก่า" ใช้ **เฉพาะปีที่ไม่มี `TTerm`** — ปีที่มี `TTerm` ต้องย้ายเข้าเทอมแรกตามขั้น 3 / AC-028 เสมอ):** (school, year) ที่ **ไม่มีแถว `TTerm` เลย** → `sTermID` ค้าง NULL และ **ไม่มีการจัดการพิเศษ**: ไม่แสดงเป็น "ไม่ระบุเทอม", ไม่ต้องรายงานให้คนแก้, ไม่สร้างเทอมใน school DB (ห้ามตาม DES-004 Fallback) · ผลเชิงพฤติกรรม: หน่วยนั้นเลือกเทอมไม่ได้ จึงตกอยู่ใต้ Fallback เดิมของ DES-009 ("`TTerm` ว่าง → หน้าแจ้งผู้ใช้ ห้ามเดาเทอม") และแถว NULL ไม่ถูกแสดงในมุมมองรายเทอมใด · **ห้ามลบ/ย้ายแถวอัตโนมัติ** (การลบข้อมูลเป็นการกระทำแยกที่ต้องมีคนอนุมัติ — ไม่อยู่ในสัญญานี้)

**ผลของการย่อนี้ต่อประตู schema confirmation §27.5 (บันทึกเท่านั้น — ไม่ได้แก้ schema):** DDL ไม่เปลี่ยน (ยังเป็น `sTermID varchar NULL` บน 4 ตาราง + index (ง) — ต้องเป็น nullable ต่อไปเพราะแถวของปีที่ไม่มี `TTerm` ค้าง NULL) · SA-Q2 หลุดจากรายการที่ต้องปิดก่อนเซ็น (เหลือ SA-Q1) · ขั้น 4 ไม่เป็นจุดหยุดรอคนอีก · (Rev 12) **ขั้น 3 (backfill เข้าเทอมแรก) บังคับ — ข้ามไม่ได้** (OQ-37: AC-028 คงอยู่; ทางเลือก "ข้ามขั้น 3" ของ Rev 11 ตกไป — อยู่ใน ประวัติ Git (`archive/pre-v3-unify`)) · migration ทั้งหมดอยู่ใน release window เดียวกับ cutover (SA-Q3)

**27.6 Target data model ของ REQ-016 / REQ-017 / REQ-018 / REQ-019 — `Data/schema: changed` · (ข)(ค)(จ) ยืนยันสำหรับ dev เท่านั้น 2026-10-11; (ก)(ง) ยืนยัน jtrp98 2026-10-11; (ก2) C1′ read/K1 + `TClassSetting` (ไม่มี sEmp) ยืนยัน 2026-10-11; ตารางลูก `TClassSettingCaretaker` + DTO `lstCaretakers` ยืนยัน 2026-10-11 (gate #2 รูปปิด; DDL execution ไม่อนุมัติ)**

> **Approval provenance:** archive.md:2717 ที่ AskUserQuestion ไม่มีคำตอบ 2026-10-04 ไม่ใช่ approval และไม่ย้อนอนุมัติทุก schema; ใช้คำตอบจริง 2026-10-11 ตามขอบเขต (ก2) storage/read-only และ (ข)(ค)(จ) dev only ด้านล่าง · (ก)(ง) ยืนยันโดย jtrp98 2026-10-11 (schema/contract confirmed; DDL ให้ผู้ใช้รันเอง); §27.5/DDL/shared deploy ยังรอเจ้าของตาม gate ของตน

> ประวัติ Rev 6/7 (C2/ทั้งสี่ส่วนรอเซ็น) อยู่ archive.md verbatim; สถานะ active ใช้คำตอบจริง 2026-10-11 ใน (ก)(ก2)(ง) และคำยืนยัน BE-013 (ข)(ค)(จ) ด้านล่าง

> **สถานะ: (ข)(ค)(จ) พร้อม dev ตามคำยืนยันจริงด้านล่าง; (ก)(ง) ยืนยัน schema โดย jtrp98 2026-10-11; (ก2) read states + `TClassSetting` confirmed + `TClassSettingCaretaker`/DTO `lstCaretakers` confirmed (รูปเท่านั้น) — amend นี้ไม่ execute DDL** กติกาอยู่ที่ §38–§41 · engineer ทำเฉพาะส่วน/schema ที่มนุษย์ยืนยันและ PM กำหนด exact Write paths · ตาราง/แถวราก ใหม่ทุกตัวต้องมี `sTermID` ตาม DES-009 **ถ้า** DES-009 ผ่านก่อนหรือพร้อมกัน (รูปแบบเดียวกับ §27.5 ข) · ฐานข้อมูลไม่มี FK/unique (§27.4) — uniqueness บังคับที่ app layer ตาม DES-001 Fallback เว้นแต่ผู้อนุมัติ schema เลือก unique index ในรอบเดียวกัน · REQ-014 และ REQ-015 **ไม่มี DDL** (REQ-015 เปลี่ยนรูปแบบภายใน jsonb เท่านั้น — §37.2)

**(ก) REQ-016 — ตารางใหม่ `Tbl_SubjectRoom` (ตารางราก ถือขอบเขตเอง) + key ห้องใน snapshot — ยืนยัน schema jtrp98 2026-10-11**

| คอลัมน์ | ชนิด | ความหมาย |
|---|---|---|
| `nSubjectRoomID` | int PK | |
| `nSchoolID` | int | |
| `nYear` | int | |
| `sTermID` | varchar NULL | ตาม DES-009 (ถ้ามี) |
| `sCourseCode` | varchar | key เดียวกับแถว continuity และ snapshot `sSBCourseCode` |
| `sRoomID` | varchar(10) | = `TClass.sClassID` (2026-10-11 แทน TRoom; ชื่อคอลัมน์คงเดิม; ความยาวสูงสุด 10 ตาม [StringLength(10)] ใน EF model PostgreSQL.SchoolDB.TClass ที่ jtrp98 ส่ง 2026-10-11 — SA-Q5 ส่วน model fields ตอบแล้ว; ไม่ได้ตรวจ live DDL) |
| `isDeleted`, `CreatedBy/At`, `UpdatedBy/At` | | ตามแบบแผนตารางอื่นของโมดูล |

- uniqueness (app layer): `(nSchoolID, nYear, sTermID, sCourseCode)` ที่ `isDeleted=false` (BR-34)
- snapshot: `ItemTimetableSubject` + `sRoomID string?`, `sRoomName string?` — อยู่ใน jsonb รายวันของ `Tbl_TimetableClass` จึง **ไม่มี DDL** (เพิ่ม property ใน `Request.cs` เท่านั้น) · `nClassroomID/sClassroomName/sClassroomColor` เดิมคงไว้ไม่ใช้ (D42)
- school DB: map `TClass` (+ `TClassSetting`/`TClassSettingCaretaker` ก2) แบบอ่านอย่างเดียวใน `StudentDataContext` (ไม่เขียน — DES-004 Fallback); active = `cDel IS NULL OR cDel = '0'` (ยืนยัน jtrp98 2026-10-11 SA-Q25 — `requirement\req-016.md:22`; DES-013 BR-33)
- ทางเลือกที่ไม่เลือก: เก็บ mapping เป็น jsonb ใน `Tbl_Setting` — ไม่เลือกเพราะเป็น collection ที่ต้องตรวจ VR-10/VR-11 รายแถว และ `Tbl_Setting` ถือ 2 เมนูอยู่แล้ว (R25)
- Rev 6: 1 วิชา : 1 ห้อง ยืนยันแล้ว (OQ-15 ข) → uniqueness `(nSchoolID, nYear, sTermID, sCourseCode)` คงเดิม · ตั้งที่ `/timetable/subject-settings` (OQ-15 จ) → อยู่ในเมนู "กติกาวิชา" ของ REQ-013

**(ก2) REQ-016 — C1′ ที่ School DB อ่านอย่างเดียว (jtrp98 2026-10-11) · storage/permission/read states/K1 ยืนยันแล้ว; `TClassSetting` ยืนยันรูป 2026-10-11 (เอา sEmp ออกตาม OQ-44); `TClassSettingCaretaker` + DTO `lstCaretakers` ยืนยัน jtrp98 2026-10-11**

ผู้ใช้ตอบ **"เก็บใน School DB แต่ไม่ต้องสร้างเองนะ ทำแค่ ไฟล์ sql ก็พอ เดี๋ยวฉันไปรันเอง"** และ **"ให้อ่านอย่างเดียว ฉันจัดค่าผ่านระบบอื่นหรือ SQL เอง"** → SA-Q9 เลือก C1′; ไม่มี `Tbl_RoomSetting` ฝั่งโมดูล, ไม่มี `RoomSetting/Set`/proxy/editor/การคัดลอก capacity หรือผู้ดูแลทั้ง `subjectConditions`/`all` · mapping `Tbl_SubjectRoom` ยังเขียน/คัดลอกในโมดูลตาม (ก) และ DES-010 BR-66 · C2 เป็นประวัติใน `archive.md` ไม่มีผลเป็นทางเลือก active

**รูป SQL artifact (2026-10-11):** PostgreSQL relations ใหม่สองตัวใน School DB · ไม่ ALTER `TClass`, ไม่มี FK, ไม่มี EF migration/EnsureCreated/Migrate/startup DDL, ไม่มีสิทธิ์ execute · `CREATE TABLE` ไม่ใส่ IF NOT EXISTS เพื่อหยุดเมื่อชื่อชน (dump ไม่มีทั้งสองชื่อ — live ไม่ทราบ)

**`public."TClassSetting"` — ยืนยัน jtrp98 2026-10-11:** **"ยืนยันรูปนี้ + เพิ่ม audit 4 คอลัมน์"** + OQ-43 **"มี nYear (Recommended)"** (`requirement\req-016.md:22`) · `sEmp` **ถูกเอาออก** เพราะ OQ-44 ผู้ดูแลมีได้หลายคน (`open-questions\oq-44.md:13`) — การเอาออกเป็นผลบังคับของคำตอบนั้น; รูปที่เหลือไม่เปลี่ยน

| คอลัมน์ quoted exact | PostgreSQL type | NULL / default / ขอบเขต |
|---|---|---|
| `SchoolID` | integer | NOT NULL, ไม่มี default; = `TClass.SchoolID` |
| `nYear` | integer | NOT NULL, ไม่มี default; ปี `TTerm.nYear` (OQ-43 ปิด) |
| `nTerm` | text | NOT NULL, ไม่มี default; key `TTerm.nTerm` (string) ตรงตัว; ไม่มี legacy NULL ทั้งปี |
| `sClassID` | varchar | NOT NULL, ไม่มี default; key `TClass.sClassID` ตรงตัว; ไม่ระบุความยาวเพราะ varchar(10) ของ dump ไม่ใช่ live |
| `nCapacity` | integer | NULL, DEFAULT NULL; CHECK `nCapacity IS NULL OR nCapacity >= 1`; NULL = ยังไม่ตั้งความจุ |
| `CreatedBy`, `UpdatedBy` | integer | NULL, DEFAULT NULL — แบบ `TClass` (dump `school_db.sql:1112–1113`, inferred) |
| `CreatedDate`, `UpdatedDate` | timestamp | NULL, DEFAULT NULL — แบบ `TClass` (dump `:1114–1115`, inferred); external writer เติม, โมดูลไม่อ่าน/ไม่เขียน audit |

- **PRIMARY KEY `(SchoolID,nYear,nTerm,sClassID)`** (ยืนยัน) · external writer จัด/ลบ row เอง · ห้าม UNIQUE/FK บน `TClass`/`TTerm`/`TEmployees`

**`public."TClassSettingCaretaker"` — ยืนยัน jtrp98 2026-10-11:** **"ยืนยันทั้งตารางลูกและ DTO (Recommended)"** (ไม่แก้ `TClass`/`TClassSetting`; `TClassSetting` เหลือ `nCapacity`+audit ไม่มี `sEmp`) · 1 แถว = ผู้ดูแล 1 คนของ (โรงเรียน, ปี, เทอม, ห้อง)

| คอลัมน์ quoted exact | PostgreSQL type | NULL / default / ขอบเขต |
|---|---|---|
| `SchoolID`, `nYear`, `nTerm`, `sClassID` | integer, integer, text, varchar | NOT NULL ทุกตัว ไม่มี default; ความหมายเดียวกับ `TClassSetting` |
| `sEmp` | integer | NOT NULL; = `TEmployees.sEmp` (PK int — `Models/TEmployees.cs:13–14`) ของ SchoolID เดียวกัน; ไม่มีแถว = ไม่ตั้งผู้ดูแล (OQ-31 ข) |
| `CreatedBy`, `UpdatedBy` / `CreatedDate`, `UpdatedDate` | integer / timestamp | NULL, DEFAULT NULL — แบบ `TClass` |

- **PRIMARY KEY `(SchoolID,nYear,nTerm,sClassID,sEmp)`** กันผู้ดูแลซ้ำ · ไม่มี FK ไป `TClassSetting`/`TClass`/`TEmployees` · อ่านอิสระจาก `TClassSetting` ด้วยคีย์หน่วยเดียวกัน: มีผู้ดูแลแต่ไม่มีแถว `TClassSetting` = capacity absence (K=1+RoomSettingMissing) และใช้ผู้ดูแลตามปกติ — ไม่ใช่ invalid
- เหตุผลที่เลือกตารางลูก: PK กันซ้ำที่ DB, external writer ใช้ INSERT/DELETE ตรง, join `TEmployees`/แผนได้ตรง, คง `TClassSetting` ตามรูปที่ยืนยัน · ไม่เลือก `integer[]`/jsonb บน `TClassSetting` (ต้อง validate element null/ซ้ำ/ชนิดที่ app, fail-closed ยากกว่า) · ไม่เลือกหลายแถวต่อห้องใน `TClassSetting` (`sEmp` เข้า PK ทำให้ `nCapacity` ซ้ำ/ขัดกันได้ต่อแถว)
- ชื่อคอลัมน์ DB (`sClassID`/`sEmp`) ต่างจาก DTO (`sRoomID`/`lstCaretakers[].nTeacherID`) โดยตั้งใจ: โมดูลใช้ `sClassIDs`/`nClassID` = ห้องเรียนนักเรียน int — ห้ามผสม
- หน่วยค่าคือ (school, year, term, room); ไม่อ่านปี/เทอมอื่น ไม่สืบทอด ไม่ backfill/copy ให้อัตโนมัติ; ไม่มีแถวและแถวที่ capacity NULL เป็น "ไม่ได้ตั้ง" ต่างจาก read error · **successful absence/NULL capacity ใช้ K=1+RoomSettingMissing ยืนยันแล้ว**; read failure/invalid data BLOCK ไม่มี business fallback ใหม่สำหรับค่า invalid
- **Read contract confirmed**: `StudentDataContext` อ่าน relation นี้แบบ read-only/no-tracking โดย filter SchoolID จาก authenticated context และ `nYear`/`nTerm` ของตาราง; validate เทอมของโรงเรียน/ปี, room ของโรงเรียน, caretaker ของโรงเรียนก่อนใช้ · ไม่มี INSERT/UPDATE/DELETE/SaveChanges ต่อ School DB จากโมดูล
- DTO Rooms (ยืนยัน jtrp98 2026-10-11): `nCapacity:int|null` คงเดิม; `nCaretakerTeacherID`/`sCaretakerTeacherName` เดี่ยว → `lstCaretakers:[{nTeacherID:int,sTeacherName:string|null,isInPlan:bool}]` (ไม่มีผู้ดูแล = `[]`) · `sTeacherName` = ชื่อเมื่อ `TEmployees.cDel IS NULL` ไม่ขึ้นกับ `isInPlan`; ครูที่ถูกลบ/ชื่อว่าง = `null` (DES-013 §38.5a ข้อ 2 — SA ตัดสินตามที่ผู้ใช้มอบอำนาจ 2026-10-11; shape ไม่เปลี่ยน) · `isInPlan` = ผู้สอนในแผน/หลักสูตรของโรงเรียน ปี/เทอมเดียวกัน (OQ-45 ข) ตามนิยาม DES-013 BR-71 · `nTerm` บน School DB map กับ query `sTermID:string` ตรงตัว · successful absence/read failure/invalid external data ตาม DES-013 §38.3/§38.5 (ใช้กับทั้งสอง relation) ไม่ตีความ read failure ว่า absence
- Evidence อ่านจริง: `sb-api-academic-timetable-ai/AITimeTableBackend/Helpers/StudentDataContext.cs:20` ใช้ `UseNpgsql`; `Models/TTerm.cs:16,25,32` ให้ nTerm string/SchoolID int/nYear int?; `Models/TEmployees.cs:13–14,24` ให้ sEmp int [Key]/SchoolID int?; แผน: `Models/TPlanCourseTeacher.cs:12–16,21` (PlanCourseId, sEmp int, IsActive bool?, SchoolID, cDel bool), `Models/TPlanCourse.cs:12–13,21–25` (PlanId, CourseStatus, IsActive, cDel bool), `Models/TPlan.cs:12–22` (ไม่มีปี/เทอม), `Models/TPlanTermSubLevel2.cs:11–15` (PlanId→nTermSubLevel2), `Models/TTermSubLevel2.cs:16` (nTerm string) · dump (D24) `school_db.sql:1106–1117` TClass, `:1626` TEmployees.sEmp INTEGER **inferred เท่านั้น ไม่ใช่ live-schema/length/FK confirmation** · Academic source `Tclass.cs:8–14`, `TimetableRepository.cs:621–630` (confirmed เฉพาะ source)
- **Quality/operations (proposal):** PK สนับสนุน exact school/year/term query และอ่าน room rows แบบ batch ไม่ N+1; ปริมาณ/peak ไม่มีตัวเลขยืนยัน ต้องวัดก่อนเปิดใช้ · ไม่มี cache ข้ามหน่วย/no stale fallback; logs เก็บ school/year/term กับ read-state ไม่เผย PII ชื่อครู/JWT · external writer owner ดูแล retention/delete/SQL rollout; module ไม่เพิ่ม job/vendor/operational writer · School DB unavailable/invalid data เป็น visible fail-closed state ตาม DES-013 ไม่ clamp เป็น default
- **read states/K1/`TClassSetting`/`TClassSettingCaretaker`/DTO `lstCaretakers`/SA-Q25 ปิดตามคำตอบจริง (gate #2 ส่วนรูปตารางปิด 2026-10-11)**; SA-Q5 runtime TClass, SA-Q10 Academic read path, module mapping schema (ก), DDL execution, security และ release ยังเปิด · backend-engineer เขียน SQL artifact ใหม่ (`class-setting-school-db.sql` ทั้งสอง relation) ตาม PM exact Write paths (ตารางลูกยืนยันแล้ว 2026-10-11); artifact review ไม่ใช่ permission execute/live-create; ไม่มีตาราง/คอลัมน์ใดถูกรันจาก amend นี้

> **คำยืนยันจริงเพิ่มเติม jtrp98 2026-10-11 (รูป TRoomTermSetting ถูกแทนโดยคำสั่ง TClass/TClassSetting วันเดียวกัน; สัญญาอ่าน/K1 ยังมีผล):** ผู้ใช้ตรวจ concrete SQL `room-term-setting-school-db.sql:14–22` (six columns+PK/check ตรงรูปนี้; review14/QA17 เป็น static partial ไม่ใช่ runtime) แล้วตอบ **"ยืนยันตารางและสัญญาอ่านนี้ (แนะนำ)"** — ยืนยัน exact C1′ schema/DTO/read scopes/ownership และ read failure/invalid external data BLOCK ตาม DES-013 §38.3/38.5 · ตอบ **"ใช้ความจุ 1 พร้อมคำเตือน (แนะนำ)"** — successful absence ไม่มี row หรือ capacity NULL เท่านั้นใช้ K=1+RoomSettingMissing; ไม่ใช้เมื่ออ่านล้ม/ข้อมูล invalid · ไม่ยืนยัน live TRoom/Academic/module mapping schema (ก)/DDL execution/shared DB/migration/deploy/release/security

> **คำยืนยันจริงเฉพาะ BE-013 / dev (jtrp98 2026-10-11):** ผู้ใช้ตอบ **"อนุมัติรูปนี้สำหรับ dev; ตั้งเพดานใหม่เมื่อเปิดใช้"** หลังเห็น (ข) `nMaxTeachingHoursPerDay/Week int NOT NULL DEFAULT 0`, keys รายคน; (ค) `jHomeroomRestrictedTeachers jsonb NULL = [{nTeacherID}]` (H1); คงคอลัมน์เดิมและหยุดอ่านหลัง paired cutover; (จ) M1 ไม่แปลง/ไม่มี backfill และผลเพดาน default 0 จนตั้งใหม่ · เป็น human schema/breaking approval ของ (ข)(ค)(จ) **เฉพาะ dev** จึงปิด SA-Q4/H1 สำหรับ dev; ไม่อนุมัติ (ก)(ง), §27.5; (ก2) มีคำยืนยันแยกด้านบนเฉพาะ schema/read, DDL execution/shared-environment migration/deploy หรือวัน cutover · SA-Q8 (BE-013 คู่ FE-025/DES-011) ยัง hold release แต่ไม่ขวาง dev หลัง PM ระบุ exact Write paths · ประวัติ archive.md:2717 คงเป็นประวัติที่ไม่ใช่ human approval

**(ข) REQ-017 — `Tbl_Setting` + คอลัมน์เพดานหน่วยชั่วโมงเต็ม (Rev 6 — AC-041: จำนวนเต็มเท่านั้น)**

- `nMaxTeachingHoursPerDay int NOT NULL DEFAULT 0`, `nMaxTeachingHoursPerWeek int NOT NULL DEFAULT 0` (0 = ไม่กำหนด) — Rev 5 เสนอหน่วยนาทีเพื่อรองรับเศษ; ไม่จำเป็นแล้ว เก็บตรงตามค่าที่ผู้ใช้กรอก ไม่ต้องแปลง/ปัด
- jsonb `jSetMaxPeriodIndividually` แต่ละแถว + key `nMaxTeachingHoursPerDay`, `nMaxTeachingHoursPerWeek` (ไม่มี DDL)
- คอลัมน์เดิม `nMaxTeachingPeriodPerDay`, `isApplyMaxPeriodToAllTeachers`, `isExceptMaxPeriodTeachers`, `sMaxPeriodExceptTeacherIDs` **คงไว้ ไม่ลบ แต่ไม่ถูกอ่านหลัง cutover** · SA-Q4 ชื่อ/ชนิดนี้ยืนยันเฉพาะ dev โดย jtrp98 2026-10-11

**(ค) REQ-018 — `Tbl_Setting` + `jHomeroomRestrictedTeachers jsonb NULL`**

- รูปแบบ **H1** `[{nTeacherID}]` เท่านั้น (Rev 6 — OQ-17 ก ปิด: ห้องที่รับผิดชอบมาจาก `TClassMember` อัตโนมัติ; H2 ตกไป)
- ธง homeroom 7 คอลัมน์เดิม (`isUseAllHomeroomTeachers` … `sHomeroomExceptTeacherIDs`) คงไว้ ไม่อ่านหลัง cutover
- `Tbl_TeacherClassAssignment` **ไม่แก้ ไม่ลบ** (AC-046a — dead data; การลบเป็นการตัดสินใจแยกที่ต้องมีคนอนุมัติ)

**(ง) REQ-019 — ตารางใหม่ `Tbl_TimetableAcademicSync` (บังคับ; ยืนยัน schema jtrp98 2026-10-11)**

> A+atomic T1 direction และ schema ยืนยันจริงโดย jtrp98 2026-10-11: "ยืนยันสัญญา T1 Atomic Replace (POST api/gateway/timetables/atomic-replace, Single DB Transaction พร้อม Revision check) และ schema Tbl_TimetableAcademicSync (บันทึก nStatus 1=Sent, 2=Rejected, 3=Failed)" ตาม DES-016 §41.4a; ไม่มีสถานะ Partial ใน atomic replace (T2 ตกไป); DDL execution ใน School DB ให้ผู้ใช้รันเอง

| คอลัมน์ | ชนิด | ความหมาย |
|---|---|---|
| `nSyncID` | int PK | |
| `nSchoolID` | int | |
| `nTimetableID` | int | ตารางต้นทาง (`Tbl_Timetable`) |
| `nClassID` | int | ห้องเรียน = `nTermSubLevel2` ที่ส่ง |
| `sTermID` | varchar | = `nTerm` ที่ส่ง (BR-46) |
| `nStatus` | int | 1 Sent / 2 Rejected / 3 Failed (BR-48, §41.4) |
| `jScheduleIDs` | jsonb | `scheduleId` ที่ Service Academic คืนมาของชุดล่าสุดที่เขียนสำเร็จ (ใช้โดย BR-56) |
| `jDetail` | jsonb | ผลรายแถว/ข้อความจาก Service Academic |
| `dSentAt`, `nSentBy` | timestamp, int | ผู้ส่ง/เวลา (ค่าจาก client — §9) |
| `CreatedBy/At`, `UpdatedBy/At` | | |

- 1 แถวต่อ `(nTimetableID, nClassID, sTermID)` — upsert (uniqueness ที่ app layer) · เหตุผลที่เป็นตาราง ไม่ใช่คอลัมน์บน `Tbl_Timetable` ตามข้อเสนอ Rev 5: ผลเป็น **รายห้องเรียน** (BR-48) และ BR-56 ต้อง lookup ตาม `scheduleId` ทั้งปี
- ไม่มี state lock (OQ-13 ปิด — ไม่มี publish/lock) → DES-003 ไม่เปลี่ยน

**(จ) Migration / backfill (Rev 6)**

- (ก)(ค)(ง): ตาราง/คอลัมน์ใหม่แบบ nullable/default → ไม่มี backfill · (ก2) C1′ School DB เป็น SQL artifact เท่านั้น ผู้ใช้รันเอง ไม่มี module migration/backfill · DDL execution ของทุกส่วนยังไม่อนุมัติจาก amend นี้
- (ก) กับ DES-009: legacy Tbl_SubjectRoom.sTermID NULL เท่านั้นที่ใช้ §27.5 (จ); ถ้าออกพร้อม/หลัง DES-009 แถวใหม่ต้องมี sTermID · (ก2) TClassSetting/TClassSettingCaretaker ใหม่ไม่มี legacy NULL/year-wide row และไม่ถูก backfill/copy โดยโมดูล
- (ข): **M1 — ไม่แปลง ไม่ backfill** (ยืนยันธุรกิจ — OQ-16 ข ปิด 2026-09-28): คอลัมน์ใหม่ default 0 = ไม่จำกัด จนกว่าผู้ใช้กรอกค่าใหม่เป็นชั่วโมง · ค่าเดิม `nMaxTeachingPeriodPerDay` ไม่ถูกแปลงและไม่ถูกอ่านหลัง cutover · M2/M3 ตกไป · ผลที่ต้องแจ้งคน: เพดานที่ทุกโรงเรียนตั้งไว้หมดผลทันทีที่ cutover — SA เสนอรายงานรายชื่อ (โรงเรียน, ปี) ที่เคยตั้งเพดานไว้เพื่อใช้สื่อสารผู้ใช้ก่อน deploy (เอกสารประกอบการสื่อสาร ไม่ใช่ขั้น migration)

**27.7 Target data model ของ Rev 8 — `Data/schema: changed` · รอ schema confirmation จากคน**

> **สถานะ (Rev 9): (ก) schema ยืนยันโดยผู้ใช้แล้ว — ยังไม่มีคอลัมน์ใดถูกแก้จริง (DDL เป็นงาน `devops`)** · (ข) ไม่มี DDL · DES-018 และ DES-020 **ไม่มี DDL**

**(ก) DES-019 — ความเข้มข้นต่อตาราง: `Tbl_Timetable` + 1 คอลัมน์ (Rev 9 — schema ยืนยันโดยผู้ใช้ 2026-09-29)**

| คอลัมน์ | ชนิด | ความหมาย |
|---|---|---|
| `nCourseIntensity` | smallint NULL | ระดับ L ของตารางนี้: 0 = ไม่กระจาย, 1 = พยายามกระจายวิชาหนัก, 2 = พยายามสลับหนัก-เบา (BR-78) · **NULL = 0** |

- DDL (SQL มือ — §27.4; `devops` รัน): `ALTER TABLE "Tbl_Timetable" ADD COLUMN "nCourseIntensity" smallint NULL;` · model `Tbl_Timetable.cs` + `int? nCourseIntensity`
- **ไม่ backfill** (ยืนยัน) — ตารางเดิม NULL · `Tbl_Setting.nCourseIntensity` **คงไว้ ไม่ลบ** (ยืนยัน) — ใช้เป็นค่า prefill ของตารางใหม่เท่านั้น
- ข้อขัดที่แก้: as-built เก็บต่อ (โรงเรียน, ปี) (EVD-096) แต่คำตอบธุรกิจ = ต่อตาราง · ไม่มีคอลัมน์ความหนักรายวิชา (ระบบคำนวณเท่านั้น — BR-77) · ถ้า DES-009 ออกพร้อมกัน ไม่มีผลเพิ่ม (คอลัมน์อยู่บนตารางราก `Tbl_Timetable`)

**(ข) DES-021 — ลบ legacy (Rev 9: ไม่มี DDL)**

- ผู้ใช้ตัดสินใจ 2026-09-29: **ไม่ DROP `Tbl_TeachingSchedule`** — ตารางและข้อมูลคงอยู่ (REQ-020 AC-059) · ลบเฉพาะโค้ด (§46) · คอลัมน์เก่า `Tbl_Timetable.nTeachingScheduleID` (ถ้ามีใน production — EVD-112) ก็ไม่ถูกแตะ · schema confirmation ของส่วนนี้ **หมดความจำเป็น (moot)** · ข้อความฉบับ Rev 8 อยู่ใน ประวัติ Git (`archive/pre-v3-unify`)

---

## Change Log

- 2026-10-11 — schema Tbl_SubjectRoom §27.6 (ก) (1 วิชา : 1 ห้อง, sRoomID varchar(10) แมป TClass.sClassID) และ schema Tbl_TimetableAcademicSync §27.6 (ง) (nStatus: 1=Sent, 2=Rejected, 3=Failed) ได้รับการยืนยันจาก jtrp98; DDL execution ยังคงให้ผู้ใช้รันเองตามข้อตกลงเดิม

- 2026-10-11 — SA-Q5 ส่วน TClass model fields ยืนยันจาก model ที่ jtrp98 ส่ง: public.TClass, sClassID max10/key order0 + SchoolID int/key order1, sClass max250, sClassIP max15, cDel max1, nullable audit 4; ไม่ select sClassIP. SA-Q10 เลือก X2 + นับคาบไม่ถูกลบทั้งหมดรวม inactive (DES-013 §38.4). Module mapping schema (ก)/concrete X2 contract/runtime/security/DDL/deploy/release ยังไม่อนุมัติ; ไม่มี live DB check.

- 2026-10-11 — (ก2) DTO `lstCaretakers[].sTeacherName` ค่าตาม DES-013 §38.5a ข้อ 2 (active โรงเรียนเดียวกัน→ชื่อ, ลบ/ว่าง→null) — SA ตัดสินตามที่ผู้ใช้มอบอำนาจ 2026-10-11 ไม่ใช่การอนุมัติของมนุษย์; shape/ตาราง/DDL ไม่เปลี่ยน; additive ไม่มีข้อความถูกแทน

- 2026-10-11 — jtrp98 "ยืนยันทั้งตารางลูกและ DTO (Recommended)": (ก2) `TClassSettingCaretaker` + DTO `lstCaretakers` confirmed (gate #2 รูปปิด); ไม่รัน/ไม่อนุมัติ DDL execution; SA-Q5/SA-Q10/(ก)/security/release ยังเปิด; ส่วนที่แทน archive.md verbatim

- 2026-10-11 — คำตอบ jtrp98 (req-016.md:22; OQ-43/44/45; SA-Q25): (ก2) `TClassSetting` ยืนยันรูป + audit 4 + nYear, เอา `sEmp` ออก; เสนอ `TClassSettingCaretaker` (PK 5 คอลัมน์, audit, ไม่มี FK) + DTO `lstCaretakers[{nTeacherID,sTeacherName,isInPlan}]` **รอ gate #2**; cDel active ยืนยัน; ไม่รัน DDL; ส่วนที่แทน archive.md verbatim

- 2026-10-11 — jtrp98 ยืนยัน exact concrete C1′ SQL/read/ownership + read failure/invalid BLOCK และ successful absence/NULL K1+warning จริง; (ก2) gate ปิด ไม่ execute SQL/ปิด live TRoom/Academic/modulemapping/release/security; superseded proposal archive.md verbatim

- 2026-10-11 — บันทึก jtrp98 คำตอบจริง C1′/read-only/SQL self-execute และ BE-013 schema+breaking (ข)(ค)(จ) dev only; C1′ exact table/read contract เป็น proposal; K=1/SA-Q5/SA-Q10 ยังเปิด; ส่วนที่ถูกแทนอยู่ archive.md verbatim ไม่มี code/DDL/deploy/Status writes

- 2026-10-09 — แก้ approval provenance ของ §27.5/§27.6: archive.md:2717 ระบุไม่ได้รับคำตอบ AskUserQuestion แล้วใช้ข้อเสนอเอง จึงไม่ใช่ human schema/breaking confirmation; เก็บประวัติเดิม verbatim ไม่เปลี่ยน schema/API/migration/business rules, verdict BE-010 หรือสิทธิ์ทำ dev ที่ผู้ใช้ให้; งานที่ต้องยืนยันเจ้าของพักตาม Waiting on Human #4/#5

- 2026-10-07 — Migrated to split layout

---

## timetableai — Risks & Dependencies

## Risks & Dependencies

**32. Architecture Risks (จากหลักฐาน Current Architecture เท่านั้น)**

> Dependencies ของโมดูลอยู่ที่ §14 และ DES-008 — หัวข้อนี้ครอบคลุมฝั่งความเสี่ยง (R1–R12) และข้อเสนอแนะ 32.1 ที่ยังรอการตัดสินใจ

| # | Risk | หลักฐาน | ผลกระทบ |
|---|---|---|---|
| R1 | **Security boundary ไม่มีจริงใน app layer** — endpoint เชื่อ id จาก client, CORS เปิดหมด, secrets commit ใน repo | D1, D28 | ถ้าไม่มี gateway คุมจริง = อ่าน/เขียนข้ามโรงเรียนได้ (`Needs Confirmation` §21.1) |
| R2 | **Write ไม่ atomic + ไม่มี unique index** | D29, D11, D31 | ข้อมูลครึ่งก้อน/แถวซ้ำ — โดยเฉพาะ full-replace กติกาวิชา และบันทึกตาราง (พ่อ save แล้วลูกพัง) |
| R3 | **Save ตารางแจ้งผลเท็จ** | D26 | งานหายทั้งชุดทั้งที่ผู้ใช้เห็น "สำเร็จ" — ความเสี่ยงธุรกิจสูงสุดฝั่ง UX |
| R4 | **Compute ทั้งหมดบน client main thread** (yield แต่ไม่มี Worker) | §28.2 | ตารางใหญ่/เครื่องอ่อน = ช้า/กระตุก — เพดานขนาดโรงเรียนผูกกับเครื่องผู้ใช้ |
| R5 | **กติกา duplicate หลายชั้น** (solver / validateDrop / grid) + logic เล็กซ้ำกระจาย | §25.3 | แก้กติกาเดียวต้องแก้หลายไฟล์พร้อมกัน — เสี่ยงกติกาเหลื่อมกัน |
| R6 | **ค่าที่ผู้ใช้ตั้งแต่ไม่มีผล** (continuity, intensity) | D12 | ผู้ใช้เชื่อว่าระบบบังคับ — ตารางออกมาไม่ตรงความคาดหวัง |
| R7 | **ไม่มีตรวจความครบก่อนบันทึก + ตารางเก่าไม่ re-validate** เมื่อกติกา/ข้อมูลหลังเปลี่ยน | §28.4, §29 | ตารางเสียเงียบ ๆ — ไม่มีกลไกใดรู้ |
| R8 | **Response contract ไม่สม่ำเสมอ** (เมิน status / เช็คไม่ครบ / รูปแบบพิเศษ) ทั้งสองฝั่ง | D5, D14, D15, D26 | จุดผิดพลาดเงียบกระจายทั้งระบบ |
| R9 | **ชั้น proxy เปราะ** — ไม่มี timeout, TLS verify ปิด, URL dev hardcoded | D27, D19, D17 | call ค้าง / ต่อ production ผิด environment |
| R10 | **Performance ข้อมูล** — เปิดหน้า generate = อ่านตารางทั้งปีเป็น jsonb ทั้งก้อน + ไม่มี index บนเนื้อใน jsonb | §13, §18.8 | ยิ่งห้อง/ตารางเยอะ ยิ่งช้าทั้งโหลดและ solve |
| R11 | Backend instance sync-EF ไม่มี cache — throughput จำกัด | D35 | โดเมนนี้ผู้ใช้น้อย — ผลกระทบต่ำ-กลาง |
| R12 | **Maintainability: dead stack สืบทอด** (OBS, MasterDB, Messages, Schedule/Schedules legacy, greedy solver, page-old) | D21-D23, D32, D33, §26.2 | เข้าใจผิด/ต่อยอดผิด endpoint ได้ง่าย (พิสูจน์แล้วจาก D21, D23) |

**32.2 ความเสี่ยงของงาน REQ-012 / REQ-013 (เพิ่ม Rev 4 — ความเสี่ยงของ *แผน* ไม่ใช่ของ code ที่มีอยู่):**

| # | Risk | หลักฐาน / ที่มา | ผลกระทบ · การลด |
|---|---|---|---|
| R13 | **ชนิดคีย์เทอมผิด** — ถ้า implement เป็น `nTermID int` ตามที่หมายเหตุ requirement.md สมมติ จะ join `TTerm` (PK เป็น string) ไม่ติด | EVD-025 (Models/TTerm.cs:16), EVD-026 (:143 คืน `sTermID` เป็น string) | คืนค่าว่าง/รายการเทอมหายเงียบ ๆ ไม่มี error · ลด: ปิด SA-Q1 ก่อน implement |
| R14 | **Blast radius กว้าง + ไม่มีอะไรจับความผิด** — ต้องเติม filter เทอมทุกจุดอ่าน/เขียนใน 2 repo รวมชุด conflict data ของ solver ขณะที่กติกาถูก implement ซ้ำหลายชั้นอยู่แล้ว (R5) และฐานข้อมูล **ไม่มี FK/unique/check** ให้จับ | §25.3, DES-001 Fallback, §27.4 | ลืมจุดเดียว = ข้อมูลข้ามเทอมเงียบ ๆ = AC-026 fail โดยไม่มีสัญญาณ · ลด: ทำรายการจุดอ่าน/เขียนให้ครบใน §34.2 และให้ test-planner คุมด้วยเคสข้ามเทอมโดยเฉพาะ |
| R15 | **แถวซ้ำมากขึ้นตามจำนวนเทอม** — `Tbl_Setting` ไม่มี unique index (D11) และจะมี 1 แถวต่อ (school, year, term) | D11, §27.5 (ง) | setting ซ้ำ → generator อ่านแถวผิด · ลด: ทำ unique index พร้อมรอบเดียวกัน |
| R16 | **Migration ไม่มีเครื่องมือรองรับ** — ไม่มี EF Migrations, DDL เป็น SQL มือ, และ backfill ต้องข้าม 2 host จึง join ใน SQL ไม่ได้ | §27.4, EVD-032 | backfill ผิด/ไม่ครบ = ข้อมูลกำพร้า (AC-028 fail) · ลด: ลำดับ 5 ขั้นใน §27.5 (จ) + รายงานให้คนอ่านก่อนขั้นถัดไป |
| R17 | **copy ไม่เป็น atomic** — ไม่มี transaction ทั้ง repo (D29) และ pattern การ save ที่มีอยู่แจ้งผลเท็จ (D26) | D29, D26 | ชุดกติกาถูกคัดลอกครึ่งเดียวโดยผู้ใช้เห็นว่า "สำเร็จ" · ลด: §35.3 บังคับ transaction ใน write path ใหม่ + frontend ต้องอ่าน `status` |
| R18 | **id ของ school DB ไม่ portable ข้ามเทอม/ปี** — ห้องเรียนเป็นแถวต่อเทอม (`TTermSubLevel2.nTerm`) และหลักสูตรผูกปี (`TCurriculum.nYear`) | EVD-030, WebAPIController.cs:434, D36 | copy ตรง ๆ = ตารางปลายทางชี้ห้องของเทอมต้นทาง · ลด: §35.4 map ด้วย natural key + รายงานที่จับคู่ไม่ได้ (รอ OQ-10) |

> **§32.1 ข้อ 3 (transaction + unique index) เปลี่ยนสถานะเฉพาะจุด:** ยังเป็น "ข้อเสนอ" สำหรับ write path เดิมทั้งหมด แต่**กลายเป็นข้อบังคับภายในสัญญาใหม่ DES-010 เท่านั้น** (write path ใหม่ที่ยังไม่มีใครเรียก จึงไม่เปลี่ยนพฤติกรรมของเดิม) — ข้ออื่นใน §32.1 ยังรอการตัดสินใจตามเดิม

**32.3 ความเสี่ยงของงาน Rev 5 (REQ-013 ฉบับแก้, REQ-014..REQ-019 — ความเสี่ยงของ *แผน* ไม่ใช่ของ code ที่มีอยู่):**

| # | Risk | หลักฐาน / ที่มา | ผลกระทบ · การลด |
|---|---|---|---|
| R19 | **REQ-019 เขียนข้ามระบบเข้า `/academic` โดยไม่มี transaction ร่วม** — `/academic` เป็นต้นทางเวลาเข้าเรียน/สาย และ Service Academic เพิ่งเปลี่ยน route/field แบบ breaking 2 รอบ (spec changelog 17/8/2569) · Rev 6: ธุรกิจยืนยัน "แทนที่ทั้งหมด" รวมแถวที่คนสร้างเองใน `/academic` | EVD-064, EVD-067, EVD-068, EVD-076..EVD-078 | ส่งครึ่งชุด / ข้อมูลที่คนสร้างใน `/academic` หาย (โดยเจตนาที่ยืนยันแล้ว) / กระทบการเช็คชื่อ · ลด: BR-48 ผลรายห้องเรียน, BR-61 Preview→Confirm→Apply ทุกครั้ง, §41.4 (T1 หรือ T2 — ห้าม T3), บันทึกผลการส่ง, SA-Q6/SA-Q11/SA-Q12 ยืนยันกับเจ้าของ, รอบ `security` |
| R20 | **REQ-017 เปลี่ยนหน่วยของ hard constraint หลักใน 2 ชั้นที่ implement ซ้ำกัน** (solver + validateDrop — R5) · Rev 6: M1 ยืนยันแล้ว = เพดานเดิมทุกโรงเรียนหมดผลที่ cutover | EVD-056, EVD-057, D38–D40 | ผสมหน่วยในรุ่นเดียว = ตารางผิดกติกาเงียบ ๆ; ผู้ใช้ไม่รู้ว่าเพดานหาย = ตารางหลัง cutover ไม่มีเพดาน · ลด: ฟังก์ชันเพดานตัวเดียวใช้ทั้ง 2 ชั้น, cutover รุ่นเดียว (SA-Q8), รายงาน (โรงเรียน, ปี) ที่เคยตั้งเพดานเพื่อสื่อสารก่อน deploy |
| R21 | **สุญญากาศสิทธิ์สอนจาก REQ-018** — แหล่งสิทธิ์ห้องแหล่งเดียวถูกยกเลิกโดยไม่ migrate (AC-046a) · Rev 6: แหล่งแทน BR-41 ยืนยันแล้ว — ความเสี่ยงเหลือที่ลำดับการออกรุ่น | EVD-058, EVD-060, D44 | ทุกวิชาถูกบล็อก (คู่กับ DES-011) ถ้าตัดของเดิมก่อน BR-41 ทำงาน · ครูได้สิทธิ์กว้างขึ้น (ทุกห้องของแผน) จนกว่าตั้ง flag — ผลที่ธุรกิจยืนยัน · ลด: ห้ามตัดแหล่งเดิมก่อนแหล่งใหม่ทำงาน (DES-015 Fallback), DES-015 ก่อน/พร้อม DES-011 (SA-Q8) |
| R22 | **REQ-015 เปลี่ยนโมเดล solver จาก "ช่อง" เป็น "บล็อก"** บน main thread ที่มีงบ backtrack คงที่ (R4) · Rev 6: ห้ามข้ามพัก + เพดานต่อเนื่องครูชนะ ทำให้ domain ของบล็อกแคบลง | §28.2, DES-006 Fallback | shortfall เพิ่ม/ช้าลง; บาง config จัดไม่ได้เลย · ลด: คำเตือน config ก่อน Generate (BR-53), วัดผลกับข้อมูลโรงเรียนจริงก่อนปรับงบ |
| R23 | **REQ-016 เพิ่มมิติ conflict แบบนับความจุ ข้ามตาราง + ข้ามระบบ** + ชนิด id ห้องเดิมไม่ตรง + schema `TRoom` รู้จากเพียง dump ที่ล้าสมัย | D42, D24, D46, EVD-049, EVD-072 | conflict data ใหญ่ขึ้น (R10); การนับพร้อมกันต้อง sweep เวลาจริง (ช่วงทับกันบางส่วนข้าม template); เทียบ id ผิดชนิดคืนว่างเงียบ · ลด: key `sRoomID` string (§27.6 ก), ฟังก์ชัน `canUseRoom` ตัวเดียว (§38.3), SA-Q5 |
| R24 | **งาน frontend ที่ยังไม่ commit นำหน้าสัญญา** — UI ส่งฟิลด์ที่ backend ทิ้ง, ป้ายหน่วยไม่ตรงการบังคับ, panel/modal เป็น mock, กติกาจาก tooltip | D38–D43, D45 | ถูก merge ในสภาพ "หน้าจอเสร็จ" ทั้งที่กติกาไม่ทำงาน — ผู้ใช้เชื่อว่าระบบบังคับ (รูปแบบเดียวกับ R6) · ลด: SA-Q8, `qa-engineer` ตรวจกับสัญญา §36–§41 ไม่ใช่กับหน้าจอ |
| R25 | **คัดลอกรายเมนู (REQ-013 ฉบับแก้) ทำให้ id อ้างลอย / ทับคอลัมน์ของอีกเมนู** — `Tbl_Setting` แถวเดียวถือ 2 เมนู; link subject และกลุ่มครูผูก template | §35.7, EVD-039 | ปลายทางมีกติกาที่ชี้ template ที่ไม่มี → Generate เพี้ยนเงียบ · ลด: partial-column update, รายงานใน Preview, Rev 6: template ที่อ้างหาย = บล็อกทั้งหมด (BR-67 — ยืนยันธุรกิจ) |
| R26 | **การนับห้องพึ่งระบบอื่นแบบสด** — ความพร้อมของ Service Academic (maintenance 503) และสัญญาที่เปลี่ยนแบบ breaking กลายเป็นเงื่อนไขของการ Generate | D46, D47, EVD-074 | `/academic` ล่ม = Generate ไม่ได้และวางมือวิชาที่มีห้องไม่ได้ (BR-57 fail-closed) · ลด: endpoint เดียวต่อเทอม (X2), ข้อความเหตุผลชัด, วิชาไม่มีห้องยังวางมือได้, SA-Q10 |
| R27 | **นับการใช้ห้องซ้ำกับสำเนาของตัวเองใน `/academic`** หลังส่งตาราง (REQ-019) | BR-56, §41.4 | ห้อง K=1 วางวิชานั้นไม่ได้อีกเลย / ความจุเต็มเท็จ · ลด: บันทึก `scheduleId` ที่ส่ง + ตัดออกตาม BR-56; บันทึกผลล้มเหลว → นับเข้ม ไม่หละหลวม · ต้องออก DES-016 (บันทึกผล) ก่อน/พร้อม DES-013 ส่วน (ค) (SA-Q8) |
| R28 | **"แทนที่ทั้งหมด" ใน `/academic` ไม่ atomic บน API ที่มีวันนี้** | EVD-076..EVD-078, D47 | T2 ค้างครึ่งทาง = แถวเก่า+ใหม่ซ้อนกันชั่วคราว (การเช็คชื่อ/รายงานของห้องเรียนนั้นเพี้ยนจนส่งซ้ำ) · ลด: T1 (ต้องมีเจ้าของสร้าง), ไม่งั้น T2 ที่ลู่เข้า + สถานะ `Partial` ชัดเจน, **ห้าม T3**, SA-Q12 |
| R29 | **คัดลอกรายเมนูแบบแทนที่ทั้งหมด ทำให้ของปลายทางนอก scope อ้าง template ที่ถูกลบ** — ระบบไม่มีการกันลบ template ที่ถูกใช้ (§5.4) | §35.8 BR-70 | ปลายทางมีกลุ่มครู/link/ตารางที่ชี้ template ที่ไม่มี · ลด: **บล็อก `DependentsWouldBeOrphaned` (ยืนยันธุรกิจ OQ-28 ก — 2026-09-29)** · ความเสี่ยงที่เหลือเป็นภาระผู้ใช้: ต้องแก้/ลบ dependents ที่ปลายทางก่อนคัดลอกโครงคาบเรียน — Preview ต้องแสดง `lstDependents` ครบพร้อมชื่อ (งาน UX) |
| R30 | **กลุ่มวิชาเป็น hard constraint ข้ามห้องเรียนและข้ามตาราง (G2)** เพิ่มความหนาแน่นของข้อบังคับบน solver งบคงที่ (R4, R22) และต้องมีรหัสวิชา+ครูของทุกตารางที่บันทึกแล้วของปีใน conflict data | DES-017, OQ-25 (ปิด) | shortfall เพิ่ม; conflict data ใหญ่ขึ้น (R10) · ลด: G เป็นพารามิเตอร์เดียวของชุดข้อมูลที่โหลด (BR-63), ข้อยกเว้นรหัสเดียวกัน-ครูต่างกัน (BR-64), กลุ่ม Link Subject นับเป็นการวางเดียว (BR-65), วัดผลกับข้อมูลโรงเรียนจริงก่อนปรับงบ |
| R31 | **ครูผู้ดูแลห้องเป็นตัวกรองสิทธิ์สอน + ค่าห้องต่อ (ปี, เทอม)** — วิชาที่ map กับห้องที่มีผู้ดูแลเหลือผู้สอนได้คนเดียว · ครูหนึ่งคนสอนหลายห้องเรียนพร้อมกันได้เฉพาะใน Link Subject (BR-11) → ความจุ ≥ 2 ใช้พร้อมกันในโมดูลได้เฉพาะผ่าน link · ทุกเทอม/ปีใหม่เริ่มโดยไม่มีค่าห้อง และยังไม่มีจุดคัดลอก | BR-71, BR-54, §27.6 ก2, OQ-31 | Generate ถูกบล็อกเพิ่ม (`NoEligibleTeacher` เมื่อผู้ดูแลไม่อยู่ใน `TPlanCourseTeacher` หรือถูกจำกัดห้อง) · shortfall เพิ่ม (ชุดผู้ดูแลที่นับได้แบกทุกคาบของห้อง ภายใต้เพดาน DES-014 — 2026-10-11 OQ-44/45 ผู้ดูแลหลายคน) · ความจุที่ตั้ง ≥ 2 ไม่มีผลนอก link · เทอมใหม่กลับเป็น K = 1 / ไม่มีผู้ดูแลเงียบ ๆ · ลด: ตัวกรองอยู่ในจุด eligibility เดียว (DES-015 §40.3), เหตุ `sDetail: RoomCaretaker` + คำเตือน `RoomSettingMissing` (DES-011), คำเตือนตอนบันทึก `CaretakerNotTeachingMappedSubject`, OQ-31 (ก)(ข)(ค) |

**32.4 ความเสี่ยงของงาน Rev 8 (DES-018..DES-021, OQ-4, OQ-8):**

| # | Risk | หลักฐาน / ที่มา | ผลกระทบ · การลด |
|---|---|---|---|
| R32 | **ความเสี่ยงที่ยอมรับชั่วคราว (OQ-4 — ตัดสินใจ 2026-09-29): production ใช้ backend + ฐานข้อมูลของ dev** (D17) | D17, requirement.md Constraints | ข้อมูลโรงเรียนจริงอยู่ในสภาพแวดล้อม dev; การ deploy/ทดสอบบน dev กระทบผู้ใช้จริง; เมื่อ DES-018 ใช้งาน dev backend ต้องถือ `token_secret` ของ production · **ไม่ออกแบบ override ตอนนี้ (ตามมติ)** · ลด: ทบทวนเมื่อมี prod backend (ไม่มีกำหนด), รอบ `security` รับทราบ |
| R33 | **เปิด auth แล้ว caller หลุด / secret รั่ว** — call ที่ไม่ส่ง Bearer (fire-and-forget D5, localhost dev) พังเป็น 401; `token_secret` ร่วมทั้งระบบ SB อยู่ใน repo (D49) · (Rev 9) ผู้ใช้ที่ไม่มีแถว `TGroupPermissionMenu` ของหน้าได้ 403 | EVD-089, EVD-090, EVD-093 | ฟีเจอร์เงียบพัง (คู่กับ D5/D26) / ปลอม token ได้ทั้งระบบ · ลด: fallback policy ทั่วทั้ง backend, ตรวจทุก call ของ 7 routes, 401/403 ต้องแสดงผล, ตรวจ MenuID ใน DB ก่อน deploy (SA-Q14) · **Rev 9: breaking อนุมัติ · `Token_Secret` ผู้ใช้เลือกไม่ rotate = ความเสี่ยงที่ผู้ใช้รับ (2026-09-29) — ยังเป็น finding Critical ที่ `security` ต้องตรวจก่อน production (ไม่ถือว่าปิด)** |
| R34 | **soft intensity ทำให้ solver ช้าลง/เลือก attempt ผิดลำดับ** | DES-019 BR-80, R4, R22 | ถ้า implement ผิด (ใช้เป็น hard) = shortfall เพิ่มเงียบ ๆ · ลด: shortfall ก่อน intensity ในการเลือก attempt, ห้าม backtrack เพราะ intensity, DES-020 แสดง shortfall ทุกครั้ง |
| R35 | **ลบโค้ด legacy ผิดชิ้น** — ชื่อ legacy ปนกับของที่ใช้อยู่ · (Rev 9) ไม่ DROP แล้ว — ความเสี่ยงข้อมูลหายตกไป | D52, EVD-108, EVD-111 | ลบ DTO/component ผิดตัว = หน้า manage-timetable/generate พัง · ลด: inventory §46.1, ตรวจรับ §46.2 ข้อ 3, ห้าม `Migrate()`/`EnsureCreated()` |
| R36 | **(Rev 11/12) สมมติฐาน "ข้อมูล legacy เป็นข้อมูลทดสอบ" (OQ-36/OQ-37) คู่กับ R32** — production ใช้ backend + ฐานข้อมูล dev · **Rev 12: ผู้ใช้ยืนยัน 2026-09-30 ว่าฐานข้อมูลโมดูลมีเฉพาะข้อมูลทดสอบ ไม่มีข้อมูลโรงเรียนจริง** — สมมติฐานยืนยันแล้ว ณ วันนั้น; ความเสี่ยงที่เหลือคือข้อมูลจริงเกิดขึ้นก่อน backfill ถูกรัน (production ชี้ฐานข้อมูลนี้อยู่) | OQ-36, OQ-37 (per user chat 2026-09-30), R32, D17 | ถ้ามีข้อมูลจริงในปีที่ไม่มี `TTerm` ก่อน backfill → หายจากมุมมองรายเทอมหลัง cutover โดยไม่มีใครรู้ · ปีที่มี `TTerm` ไม่เสี่ยง (ย้ายเข้าเทอมแรกเสมอ — AC-028) · ลด: ยืนยันซ้ำถ้ามีข้อมูลโรงเรียนจริงก่อน backfill (§27.5 จ) — ถ้ามี = OQ-36/OQ-37 เปิดใหม่ · ห้ามลบแถวอัตโนมัติ · ฉบับ Rev 11 ของแถวนี้อยู่ใน ประวัติ Git (`archive/pre-v3-unify`) |
| R37 | **(Rev 11) การจำแนกวิชาหนักพึ่งข้อความอิสระต่อโรงเรียน + ค่าแปลตามภาษา** — `sCourseGroupDesc` ของ `GetSubjectsByPlan` คืน `DescriptionEn` เมื่อ header `sblanguage=en` (backendProxy ส่งตาม cookie ภาษา) · `TCourseGroup.Description` เป็น VARCHAR(30) ต่อโรงเรียน ค่าจริงไม่ได้ตรวจ (dump ไม่มีแถวข้อมูล) | EVD-099, §44.1 หมายเหตุ Rev 11 | UI อังกฤษ = ทุกแผน "จำแนกวิชาหนักไม่ได้" → ความเข้มข้นไม่มีผลเงียบ ๆ · โรงเรียนที่ตั้งชื่อหมวดต่างรูป (เช่น "รายวิชาพื้นฐาน") = จำแนกไม่ได้ · ลด: BR-77 จับคู่ค่าภาษาไทยดิบ (`sCourseGroupDescTh`), สรุปแจ้ง "จำแนกวิชาหนักไม่ได้" (ห้ามเดา), `devops`/technical owner ตรวจค่าจริงใน school DB ก่อนเปิดใช้ (SA-Q18) |
| R38 | **(Rev 17) Generate/Save บนข้อมูลที่โหลดไม่สำเร็จ** — load required (§43.2b ข้อ 3) 4 ตัวตั้ง loaded ใน `finally` และกริดที่ period load ล้มยังรายงานพร้อม → solver ข้ามกติกาเงียบ ๆ หรือวางบนโครงคาบ placeholder · ไม่ใช่ regression (มีมาก่อน แบบเงียบ — ตอนนี้มี toast) | RV-11, RV-12, §43.2b | ตารางที่บันทึกละเมิด link subject / ชนตารางอื่น / เวลาไม่ว่างของครู หรือผิดโครงคาบ · `settings/[year]` Save ทับค่าจริงด้วยค่าเริ่มต้นเมื่อโหลดล้มชั่วคราว · 403 ไม่ทำให้บันทึกผิด (write คู่กันได้ 403 ตาม §43.2a) — ความเสี่ยงมาจาก 5xx/network/`status:-1` · **ลด (Rev 18 — SA-Q19 = A, ผู้ใช้เลือก 2026-10-01; วลี "ลด: SA-Q19 (คนตัดสิน)" อยู่ใน ประวัติ Git (`archive/pre-v3-unify`)):** §43.2b ข้อ 4 — Generate/Regenerate/Save ถูกบล็อกและ Generate ที่รออยู่ถูกยกเลิกเมื่อ required load ใดไม่สำเร็จ (รวม 200 + `status !== 1`) · `settings/[year]` Save ถูกบล็อกจน `setting/get` สำเร็จ · **ความเสี่ยงที่เหลือ:** (1) **ยังไม่ลดจนกว่างาน FE ของ §43.2b ข้อ 4 ถูก implement + verify** (as-built ยังเป็นแบบ R38 เดิม) (2) ทางกู้คืน = reload ทั้งหน้า จนกว่า UX-004 เซ็น — ผู้ใช้ที่ไม่ reload ทำงานต่อไม่ได้ (ไม่ใช่ความเสี่ยงความถูกต้อง) (3) load ของหน้าอื่นที่ยังไม่ถูกจัดชั้นตาม §43.2b ข้อ 3 ยังเป็นแบบเดิมจนกว่า engineer แตะหน้านั้น |

> **Rev 8 — ผลต่อความเสี่ยงเดิม:** R1 — OQ-1 ปิด: ไม่มี gateway ให้พึ่ง, การลด = DES-018 · R6 — ส่วน intensity มีสัญญาแล้ว (DES-019) · R3/R8 — ส่วน shortfall UI ของ §32.1 ข้อ 2 มี requirement แล้ว (DES-020) · R9 — D17 ยอมรับชั่วคราว (R32) · R12 — legacy `Schedule*` มีแผนลบ (DES-021) · R14/R30 — ขอบเขต conflict ข้ามเทอมปิดแล้ว (S1 — §34.3)

> **Rev 5 — ต่อจากหมายเหตุ §32.1 ข้อ 3 ข้างบน:** write path ใหม่ของ Rev 5 (`SubjectRoom/Set` — §38.3 ตั้งแต่ Rev 6) อยู่ภายใต้หลักเดียวกับ DES-010: ต้องอยู่ใน transaction เดียว เพราะเป็น path ใหม่ที่ยังไม่มี caller · write path เดิม (`Setting/Set` ที่ได้ฟิลด์ใหม่จาก DES-014/DES-015) ยังเป็นแถวเดียวต่อ request จึงไม่ต้องเพิ่ม transaction ในรอบนี้
> **Rev 6:** write path ใหม่เพิ่ม `RoomSetting/Set` (ถ้า C2 — §38.3) และ `Timetable/SetAcademicSyncResult` (§41.4) — อยู่ใต้หลักเดียวกัน (transaction เดียวต่อ request) · ข้อความ R19–R23, R25 ฉบับ Rev 5 ย้ายไป ประวัติ Git (`archive/pre-v3-unify`) แบบ verbatim
> **Rev 7:** R29/R30 แก้ตามคำตอบ OQ-28/OQ-25 (ฉบับ Rev 6 ย้ายไป ประวัติ Git (`archive/pre-v3-unify`) แบบ verbatim) · เพิ่ม R31 (ผลของคำตอบ OQ-26) · `RoomSetting/Set` ได้ขอบเขต (ปี[, เทอม]) — ยังอยู่ใต้หลัก transaction เดียวต่อ request

**32.5 หลักฐานนอก Target / ที่ hash ไม่ได้ (Rev 10 — `inferred` เชิงเล่า ไม่ใช่บรรทัด Evidence)**

> เหตุผล: `design-evidence-v1` ต้องการ path ภายใน Target + sha256 ของไฟล์ + basis ในชุดที่อนุญาต — รายการด้านล่างไม่ผ่านอย่างน้อยหนึ่งข้อ จึงถอนจาก Evidence โดย **ไม่ทิ้งข้อมูล** (บรรทัดเดิมทั้งหมดอยู่ใน ประวัติ Git (`archive/pre-v3-unify`) Rev 10) · ข้อสรุปที่พึ่งพารายการเหล่านี้ยังเป็นคำถามเทคนิคที่ต้องให้เจ้าของยืนยัน (คอลัมน์สุดท้าย) · ตรวจซ้ำที่ `c212ca6`/`6d997a3` ในรอบนี้ตามที่ระบุ

| id เดิม | แหล่ง (repo) | ข้อเท็จจริงที่อ้าง | สถานะ Rev 10 | พึ่งพาใน |
|---|---|---|---|---|
| EVD-034 | frontend `src/app/api/school/[schoolId]/` (directory) | ไม่มี proxy `years/[yearId]/terms` | **ยังจริงที่ `c212ca6`** (มีเพียง `curriculums`, `plans`) | DES-009 §34.2 ข้อ 1 |
| EVD-049, EVD-072 | backend repo root `school_db.sql:3799` (dump ล้าสมัย — D24; ไม่ได้ hash) | `TRoom` = `sRoomID varchar(10)`, `sRoomName`, `cDel`, `SchoolID` — ไม่มีความจุ/ผู้ดูแล | inferred | SA-Q5, SA-Q9 |
| EVD-073, EVD-068 | `school_db.sql:3836` | `TSchedule` ไม่มีคอลัมน์ห้อง | inferred | SA-Q10 (D46) |
| EVD-067 | `school_db.sql:4445` | `TTermTimeTable` ผูกเทอม | inferred | DES-016 BR-46 |
| EVD-052, 074, 075, 063, 064, 076, 077, 078 | frontend `_docs/academic/academic-api-spec.md` (spec ของ Service Academic — ไม่ใช่ source/schema) | 6.12 Get Rooms (1114) · 6.1 by-room ไม่มี `roomId` (801) · 6.5 detail มี `roomId` (880) · 12.3 Get Home Teacher (1366) · 6.9 import (989) · 6.6 upsert `calculate` required (926) · import row ไม่มี `calculate`/`roomId` (1003) · 6.8 delete (976) | inferred | SA-Q6, SA-Q10, SA-Q11, SA-Q12 |
| EVD-084 | frontend `src/app/[locale]/timetable/` (directory) | ไม่มี UI ตั้งความจุ/ผู้ดูแลห้อง | **ยังจริงที่ `c212ca6`** (grep `caretaker|roomCapacity|ความจุ|ครูผู้ดูแล|room-setting` ใน `src` = 0) | DES-013 §38.3 |
| EVD-062, 080, 098 (ส่วนข้อความ) | frontend `messages/th.json:617`, `:687-689`, `:711-716` (ไม่ได้ hash) | ข้อความ tooltip ครูประจำชั้น (D43), tooltip กลุ่มวิชา, ป้ายระดับความเข้มข้น (D51) | ตำแหน่ง key ยืนยันที่ `c212ca6` (617/687/711) · Evidence ย้ายไปบรรทัดที่ `src` ใช้ key | DES-015, DES-017, DES-019 |
| EVD-091 | repo `sb-web-academic-dev-1` @ `1ac95443…` `jabjaiuniversity/FingerprintPayment/BypassAcademic.aspx.cs:96-225, 357-405` (ไม่ใช่ Target) | JWT verify ด้วย `token_secret`; เมนูจาก `TGroupPermissionUser→TGroupPermissionMenu(Type='W')→TMenuPermission`; admin ได้ทุกเมนูที่ active; payload `Menus{id,role,url}` เก็บใน Session | inferred (อ่านจริง ไม่ใช่ Target) | DES-018 BR-74..BR-76 · SA-Q14 |
| EVD-092 | repo `sb-tech-upgrade-api-system` @ `4b587169…` `src/Web.API/Security/LegacyTokenAuthenticationHandler.cs:30` + `src/Web.API/Program.cs:159-167` (ไม่ใช่ Target — resolver อ่านเป็น path ของ frontend จึง "missing") | แบบอย่าง AuthenticationHandler + FallbackPolicy | inferred (แบบอย่าง ไม่บังคับ) | DES-018 §43.2 |
| EVD-095 | Knowledge repo `_docs/schema-map/jabjai-master-single-db.md:1203-1414` | `TMenuPermission(Id, MenuID, MenuName, MenuUrl)` ไม่มีข้อมูลอ่าน/เขียน; `TGroupPermissionMenu(MenuID, GroupID, Type, Role, …)` | inferred (schema-map ไม่ใช่ Target) | DES-018 BR-75 · SA-Q14 |
| EVD-110 | frontend `src/` (directory) | ไม่มี `page-old.tsx` | **ยังจริงที่ `c212ca6`** | DES-021 |
| EVD-112 | backend repo root `db_20260606.sql:108` (dump ล้าสมัย) | `Tbl_Timetable.nTeachingScheduleID` เคยมี | inferred — ไม่มีผลต่อสัญญาแล้ว (ไม่ DROP) | DES-021 (ข้อมูลประกอบ) |

> **ทางเลือกของผู้ใช้ (ยังไม่ตัดสิน):** การปฏิบัติต่อหลักฐานนอก Target — SA ใช้ข้อเสนอของ main session (ย้ายเป็นเรื่องเล่า + คงคำถาม SA-Q) · ถ้าผู้ใช้ต้องการให้เป็น Evidence จริง ต้อง bind repo เหล่านั้นเป็น Target หรือคำนวณ hash ของ dump/spec/messages ใน Target ที่มีอยู่ แล้ว amend

**32.1 Recommendation (ข้อเสนอ — ไม่ใช่ Current Architecture · ห้ามถือเป็น requirement · รอการตัดสินใจหลัง requirement interview):**

1. ยืนยัน auth ชั้น gateway ให้เป็นข้อเท็จจริงก่อนขึ้น production (R1 — ตรงกับ §23 ข้อ 1 และ open question §21.1)
2. แก้ R3/R8 ระดับ bug-fix: อ่าน status ตอน save, แจ้งผลล้มเหลว, shortfall UI — ไม่ต้อง redesign
3. R2: ครอบ multi-step write ด้วย DB transaction + เพิ่ม unique index (school, year) และ (timetable, class) — schema change เล็ก
4. R4/R10: หากพบโรงเรียนขนาดใหญ่จริงจาก requirement ค่อยพิจารณา Web Worker หรือย้าย solver ขึ้น server — **ยังไม่แนะนำทำตอนนี้** เพราะไม่มี requirement รองรับ
5. R5: รวมกติกาเป็น module เดียวที่ solver กับ UI ใช้ร่วมกัน — ทำเมื่อมี amend รอบใหญ่
6. เก็บกวาด dead code (D32, D33, legacy endpoints, OBS/MasterDB) เมื่อเริ่ม phase พัฒนาจริง

---

## Change Log

- 2026-10-11 — R31 wording: ผู้ดูแลคนเดียว → ชุดผู้ดูแลที่นับได้ ตาม DES-013 BR-71 (OQ-44/45)

---

## DES-001 — 6. Business Rules รวบรวม (ที่ code บังคับจริง)

- **Fallback:** กติกาทั้ง 21 ข้อถูกบังคับที่ app layer เท่านั้น (WebAPIController ฝั่ง server + solver/validateDrop ฝั่ง client) เพราะตารางฝั่ง A ไม่มี FK/unique/check — การ implement หรือแก้กติกาใด ๆ ต้องคงจุดบังคับเดิมไว้ และห้ามย้ายไปพึ่ง constraint ระดับฐานข้อมูลโดยไม่แก้ DES-004 ประกอบ

**เอกลักษณ์/ขอบเขตข้อมูล**
- BR-1 ทุกตารางผูกกับ `nSchoolID` (multi-tenant) + ส่วนใหญ่ผูก `nYear` — ปีการศึกษาคือขอบเขตของ settings/กติกา/ตาราง
- BR-2 id = 0 หมายถึง "สร้างใหม่" ในทุก endpoint แบบ Set
- BR-3 ลบทุกอย่างเป็น soft delete (`isDeleted`); ทุก read กรองของที่ลบแล้วออก
- BR-4 การตั้งค่า/กติกาต่อ (โรงเรียน, ปี) เป็นแถวเดียว (`Tbl_Setting` key = lookup ฝั่ง app ไม่มี unique index — D11)

**คาบเรียน (Class Period)**
- BR-5 ช่วงเวลาใน template ห้ามเริ่ม≥จบ และห้ามทับกัน — ตรวจทั้ง UI (minTime chaining) และ backend (`OverlappedTimeRanges`)
- BR-6 `sWeekdays` เก็บชื่อวันภาษาอังกฤษ; `null` = ทุกวัน — ค่านี้ถูก match แบบข้อความโดยหน้าอื่น (TeacherGroupsTab, Manage Time)
- BR-7 ชนิด template (มาตรฐาน/กำหนดเอง) ตายตัวตั้งแต่สร้าง; กลุ่มวันในแบบกำหนดเองห้ามซ้ำวันกัน

**เงื่อนไขครู (Setting)**
- BR-8 ลำดับความสำคัญเพดานคาบ/วันต่อครู: ค่ารายคน (jSetMaxPeriodIndividually) > ค่ารวม (isApplyMaxPeriodToAllTeachers เมื่อไม่อยู่ในรายยกเว้น) > ไม่จำกัด
- BR-9 จำนวนคาบต่อเนื่องไม่หยุดพักมีผลเสมอ เว้นแต่ครูนั้นมีค่ารายคนทับ
- BR-10 กติกาครูที่ปรึกษามีผลต่อ "ครูคนในมีสิทธิ์สอนห้องไหน" (homeroom ตามระดับ, ยกเว้นรายคน) → ใช้กรองทั้ง generate และวางมือ

**กติกาวิชา**
- BR-11 Link Subject = ตรึงวิชาที่วัน/ลำดับคาบที่กำหนด (ลำดับคาบนับเฉพาะคาบเรียน ไม่นับพัก) กับกลุ่มห้อง; ครู 1 คนสอนหลายห้องพร้อมกันได้เฉพาะในกลุ่มเดียวกัน; มี priority สูงสุดในการ generate และเขียนทับของเดิมได้
- BR-12 วันที่มีจำนวนคาบไม่พอตามลำดับที่ตรึง → ข้าม (ไม่ผิดพลาด)
- BR-13 Class Continuity (จำนวนคาบต่อเนื่องของวิชา) **ถูกเก็บไว้เท่านั้น** — ตัวกำเนิดปัจจุบันไม่ได้อ่านใช้ (D12, `Needs Confirmation` ว่าตั้งใจให้ผู้ใช้บังคับเองหรือยังไม่ implement)

**กลุ่มครู/การมอบหมาย**
- BR-14 สมาชิกกลุ่มครูและครูที่ปรึกษาเก็บเป็น CSV ของรหัสครู; SetTeachers = แทนที่ทั้งชุด
- BR-15 สล็อตเวลาไม่ว่างเป็นรายสล็อตต่อวัน (`isOn`); เปลี่ยน template ของกลุ่ม = ล้างเวลาทั้งหมด
- BR-16 assignment ครูที่ปรึกษาอ้างระดับ (nSubLevelID) + ห้อง (CSV) + ครู (CSV) + ปี — ไม่มีกันซ้ำระดับ

**การจัดตาราง/บันทึก**
- BR-17 การเทียบชนกันทั้งหมดใช้เวลาจริง start/end ของสล็อต เทียบข้าม template/ตารางได้
- BR-18 ตารางหนึ่งชุด = template คาบเดียว + หลักสูตรเดียว + หลายแผน + หลายห้อง
- BR-19 สร้างตารางใหม่ → `isActive=true` ทันที; toggle เป็นช่องเดียวควบคุม "ใช้งาน"
- BR-20 ตัวแทนค่าใน jsonb (`ItemTimetableSubject`) เก็บ snapshot (รหัส+ชื่อ+สีวิชา, ครู, ห้อง, เครดิต, isCoreCourse) — ข้อมูลตายายเวลาบันทึก
- BR-21 บันทึกแบบ upsert ต่อห้อง (soft-delete ห้องที่หายไปจาก payload ระดับ "แถวต่อห้อง"); แต่ `Timetable/SetAll` (endpoint backend) **ไม่**ลบตารางที่ไม่อยู่ใน payload (ต่างจาก `TeacherGroup/SetAll` ที่ sync เต็ม — D13)

> **Rev 5 — กติกาที่มีสัญญาเป้าหมายมาแทน (ยังไม่ implement — BR ข้างบนยังเป็น as-built จริง ณ 2026-09-23):** BR-8 → DES-014 (BR-37..BR-40: หน่วยนาที, เพดาน/สัปดาห์, ลำดับ 2 ระดับ) · BR-10 + BR-16 → DES-015 (BR-41..BR-44: flag ครูจำกัดห้อง; wizard/checkbox homeroom เดิมเลิกใช้) · BR-13 → DES-012 (BR-29..BR-32: continuity เป็น hard constraint) · Flow B.1 ข้อ 3 (ตัดวิชาเงียบ) → DES-011 (BR-27..BR-28) · BR-19 / ความหมายของ `isActive` → DES-016 (ขึ้นกับ OQ-13/OQ-18) · กติกาใหม่ที่ไม่มีคู่ใน as-built: กันห้องชน → DES-013 (BR-33..BR-36), ส่งเข้า `/academic` → DES-016 (BR-45..BR-49)

> **Rev 6 — ต่อจากหมายเหตุข้างบน (target ทั้งหมด — BR-1..BR-21 ยังเป็น as-built จริง ณ 2026-09-29):** BR-19 / `isActive` → **gate ของการส่ง** (DES-016 BR-58) · กันห้องชน BR-33..BR-36 เปลี่ยนเป็น **แบบความจุ + นับการใช้ห้องใน `/academic`** (DES-013 BR-54..BR-57) · กติกาใหม่: กลุ่มวิชาห้ามชนกันเอง → DES-017 (BR-62..BR-65) · REQ-013 แทนที่ทั้งหมด → DES-010 §35.8 (BR-66..BR-70) · DES-011 เพิ่ม BR-50..BR-51 · DES-012 เพิ่ม BR-52..BR-53 · DES-016 เพิ่ม BR-58..BR-61
> **Rev 7 (target — BR-1..BR-21 ยังเป็น as-built จริง ณ 2026-09-29):** กติกาใหม่ ครูผู้ดูแลห้องต้องเป็นผู้สอนวิชาที่ใช้ห้อง → DES-013 **BR-71** (ตัวกรองสิทธิ์ต่อจาก BR-41/BR-42) · BR-54 ความจุเป็นค่าต่อ (ปี, เทอม) · BR-63..BR-65 ของ DES-017 และ BR-60/BR-67/BR-70 เปลี่ยนจากข้อเสนอ/fallback เป็นกติกาที่ธุรกิจยืนยัน
> **Rev 8 (target — BR-1..BR-21 ยังเป็น as-built จริง ณ 2026-09-29):** BR-17 ขอบเขต → **BR-17a เทอมเดียวกัน** เมื่อ DES-009 ใช้งาน (OQ-8 — §34.3) · `nCourseIntensity` → DES-019 (soft, ต่อตาราง — BR-77..BR-81) · shortfall หลัง Generate → DES-020 (BR-82..BR-85) · auth/tenant/สิทธิ์เมนู → DES-018 (BR-72..BR-76) · legacy → DES-021

> path ด้านล่างสัมพัทธ์กับ repo backend `sb-api-academic-timetable-ai` @ `6d997a336feac50828aa84383437dfabe05566bc`

---

---

## DES-002 — 7. Validation Rules สรุปเฉพาะที่ backend บังคับ (นอกเหนือจากใน §5 รายหน้า)

- **Fallback:** ทุก endpoint ตอบ HTTP 200 + `{status: 1|0|-1, message, data}` เสมอ — VR-1 ปฏิเสธคาบเวลาย้อน/ทับด้วย `status 0 OverlappedTimeRanges`, VR-2..VR-6 ปฏิเสธรายการไม่ครบด้วยรหัส NotEmpty ราย endpoint (NoGroupsProvided, NoTeacherIDs, TeacherNotInGroup, NoLevelIDs), VR-7 คืน `status -1` พร้อมข้อความ exception ดิบ — frontend ต้องเช็ค `status===1` เสมอ ห้ามตัดสินสำเร็จจาก HTTP status

| รหัส | เงื่อนไข | ผลลัพธ์ |
|---|---|---|
| VR-1 | ClassPeriod/Set: ช่วงเวลา invalid/ทับกัน | `status 0` ข้อความ OverlappedTimeRanges |
| VR-2 | ทุก Set: แก้ของที่ไม่พบ (id+school+not deleted) | `status 0` NotFound เฉพาะรายการ |
| VR-3 | TeacherGroup/AddMultiple: `lstGroups` ว่าง | `status 0` NoGroupsProvided |
| VR-4 | TeacherGroup/AddTeacher: รายการครูว่าง | `status 0` NoTeacherIDs; ไม่มีคนใหม่เลย → `0` AllTeachersInGroup |
| VR-5 | TeacherGroup/RemoveTeacher: ครูไม่อยู่ในกลุ่ม | `status 0` TeacherNotInGroup |
| VR-6 | Classes/Courses โดยไม่ส่ง `sLevelIDs` | `status 0` NoLevelIDs / NoClassIDs |
| VR-7 | exception ที่ไม่ถูก catch ใด ๆ (เช่น CSV เสีย, parse ล้ม) | `status -1` "Server Error : ..." (HTTP ยังเป็น 200) |

**หมายเหตุโครงสร้าง response:** ทุก endpoint ตอบ HTTP 200 เสมอ + `{status: 1|0|-1, message, data}` — success คือ `status===1`; frontend ส่วนใหญ่เช็คตามนี้ **ยกเว้น** teacher-class-assignment set (เช็คแค่ `data.nAssignmentID` — D14) และหลาย call ที่เมิน response ทั้งหมด (D5)

> path ด้านล่างสัมพัทธ์กับ repo backend `sb-api-academic-timetable-ai` @ `6d997a336feac50828aa84383437dfabe05566bc`

---

## 8. Preconditions / Postconditions (ต่อ flow สำคัญ)

- **Fallback:** ทุก endpoint ตอบ HTTP 200 + `{status: 1|0|-1, message, data}` เสมอ — VR-1 ปฏิเสธคาบเวลาย้อน/ทับด้วย `status 0 OverlappedTimeRanges`, VR-2..VR-6 ปฏิเสธรายการไม่ครบด้วยรหัส NotEmpty ราย endpoint (NoGroupsProvided, NoTeacherIDs, TeacherNotInGroup, NoLevelIDs), VR-7 คืน `status -1` พร้อมข้อความ exception ดิบ — frontend ต้องเช็ค `status===1` เสมอ ห้ามตัดสินสำเร็จจาก HTTP status

> DES-003 — traceability: เงื่อนไขก่อน/หลังของทุก flow ผูกกับสถานะข้อมูลใน DES-003

**สร้างตาราง (Flow B)**
- Pre: login ผ่าน (มี token/schoolId — localhost ยอมให้ anonymous), มีปีการศึกษา, มี template คาบของปีนั้น (ไม่มี = เลือกไม่ได้), มีหลักสูตรของปีนั้น; การ Generate ต้องรอ conflict data โหลดเสร็จ
- Post: มี `Tbl_Timetable` + `Tbl_TimetableClass` ต่อห้อง (isActive=true), กลับหน้ารายการ · บันทึกไม่สำเร็จ = ไม่มีอะไรเปลี่ยน (แต่ผู้ใช้อาจไม่รู้ — D10)

**แก้ไขตาราง (Flow D)**
- Pre: `nScheduleID` ใน localStorage; Timetable/Get ตอบข้อมูล (ถ้าไม่เจอ ตอบ `status 1` + `data: null` — D15, หน้าจะ restore เป็นกริดเปล่า)
- Post: upsert ทับชุดเดิมตาม id

**ตั้งกติกาทั้ง 4 หน้า**
- Pre: เลือกปี (route `[year]`), schoolId จาก token
- Post: full-replace ตามชนิด (setting/continuity = แถวเดียวรายปี; link = ลบแล้วใส่ใหม่ทั้งชุด)

---

---

## DES-003 — 9. Status / State Transitions

- **Fallback:** สร้างตารางใหม่ = `isActive=true` เสมอ (WebAPIController.cs:2650) · toggle = Timetable/SetStatus เปลี่ยนคอลัมน์ `isActive` เท่านั้น · ลบทุกชนิด = `isDeleted=true` (soft delete กู้คืนไม่ได้ผ่าน API — UI ต้อง confirm ก่อนลบ ตาม Flow C) · ล็อกช่องกริดไม่ persist (D16) จึงห้ามใช้แทนสถานะจริงในข้อมูล

**สถานะที่มีจริงในข้อมูล:**

| สถานะ | อยู่ที่ | ค่า | การเปลี่ยน |
|---|---|---|---|
| ใช้งาน/ไม่ใช้งานตาราง | `Tbl_Timetable.isActive` | true/false (สร้างใหม่ = true) | Timetable/SetStatus (toggle จาก UI; UI เรียก "active/draft") |
| ลบแล้ว | `isDeleted` ทุกตาราง | true (irreversible ผ่าน API — ไม่มี undelete) | Delete endpoints |
| สล็อตเวลาครูเปิด/ปิด | `Tbl_TeacherGroup.s*Times[].isOn` | true/false | TeacherGroup/SetTimes (toggle ทีละสล็อตใน modal) |
| ช่องตารางล็อก | เฉพาะ UI (grid cell `locked`) — **ไม่ถูก persist เป็นฟิลด์** | — | toggle ใน grid; หายไปเมื่อปิดหน้า (D16) |

**สถานะ UI ชั่วคราว:** กำลัง Generate (isGeneratingTimetable), conflict data ยังไม่พร้อม (isConflictDataReady=false → กด Generate/ลากวางยังไม่ทำงาน), isSaving ต่าง ๆ — ไม่ persist

**ไม่มีสถานะ:** draft/published แยกจริง, approve workflow, version history, audit trail เชิงธุรกิจ (มีแค่ CreatedBy/UpdatedBy ที่เก็บ nTeacherID จาก client โดยไม่พิสูจน์)

> path ด้านล่างสัมพัทธ์กับ repo backend `sb-api-academic-timetable-ai` @ `6d997a336feac50828aa84383437dfabe05566bc`

---

## 10. Role / Permission (Current Behavior)

- **Fallback:** สร้างตารางใหม่ = `isActive=true` เสมอ (WebAPIController.cs:2650) · toggle = Timetable/SetStatus เปลี่ยนคอลัมน์ `isActive` เท่านั้น · ลบทุกชนิด = `isDeleted=true` (soft delete กู้คืนไม่ได้ผ่าน API — UI ต้อง confirm ก่อนลบ ตาม Flow C) · ล็อกช่องกริดไม่ persist (D16) จึงห้ามใช้แทนสถานะจริงในข้อมูล

> DES-005 — traceability: พฤติกรรมสิทธิ์ปัจจุบันเป็นผลโดยตรงจากสถาปัตยกรรม backend ที่ไม่มี authorization (DES-005)

- **ฝั่ง client:** ไม่มีการเช็ค role/permission ในทั้ง 5 trees และ Sidebar — ทุกคนที่มี session ทำได้ทุกอย่างในโมดูล
- **การเห็นเมนู:** คุมจาก menu API ฝั่ง upgrade-backend (`PortfolioService.getLeftMenu`) — เมนู Teaching Schedule ถูก inject เมื่อผู้ใช้มีกลุ่ม Academic (id "22"); cache เมนูอยู่ localStorage ต่อ school+employee
- **ฝั่ง backend:** ไม่มี authorization เลย (§1); identity (`nSchoolID`, `nTeacherID`) มาจาก client เสมอ
- **`Needs Confirmation`:** ชั้น gateway/infrastructure หน้า backend ใน production บังคับ auth หรือไม่ (frontend hardcode ชี้ `dev-service-academic-timetable-ai.schoolbright.co` — D17)
- **Rev 8:** Needs Confirmation ข้างบนปิดแล้ว (OQ-1: ไม่มี gateway — D1 เป็นช่องโหว่; OQ-4: ชี้ dev ต่อไปชั่วคราว) · สิทธิ์เป้าหมาย = §43 DES-018 (Bearer + tenant binding + MenuID; all-or-nothing จนกว่า role ยืนยัน) · การเห็นเมนูฝั่ง client ยัง inject ตามกลุ่ม "22" ไม่ผูก MenuID (D53) · **Rev 11:** สัญญาเป้าหมายของการแสดงเมนู = §47 DES-022 (ไม่มีสิทธิ์ = แสดงแบบปิด — OQ-35)

---

## 11. Settings และ Configuration ที่มีผลต่อพฤติกรรม (Reference)

- **Fallback:** สร้างตารางใหม่ = `isActive=true` เสมอ (WebAPIController.cs:2650) · toggle = Timetable/SetStatus เปลี่ยนคอลัมน์ `isActive` เท่านั้น · ลบทุกชนิด = `isDeleted=true` (soft delete กู้คืนไม่ได้ผ่าน API — UI ต้อง confirm ก่อนลบ ตาม Flow C) · ล็อกช่องกริดไม่ persist (D16) จึงห้ามใช้แทนสถานะจริงในข้อมูล

> DES-007 — traceability: ค่าทั้งหมดในหัวข้อนี้คือฝั่ง "ตั้งที่หน้า" ของผังอิทธิพลสู่ generation ใน DES-007

`Tbl_Setting` ต่อ (โรงเรียน, ปี) — ทุกค่า default 0/false ถ้ายังไม่เคยบันทึก:

| ค่า | ความหมาย | ใครใช้ |
|---|---|---|
| `nMaxTeachingPeriodPerDay` | เพดานคาบ/วันต่อครู | generator + วางมือ |
| `isApplyMaxPeriodToAllTeachers`, `isExceptMaxPeriodTeachers`, `sMaxPeriodExceptTeacherIDs` | ขอบเขตการบังคับ + ตัวยกเว้น | เดียวกัน |
| `jSetMaxPeriodIndividually` (jsonb) | ค่ารายคน `{nTeacherID, nMaxTeachingPeriodPerDay, nConsecutiveTeachingPeriodWithoutBreak}` | ชนะทุกชั้น (BR-8/9) |
| `nConsecutiveTeachingPeriodWithoutBreak` | คาบต่อเนื่องสูงสุดก่อนพัก | generator + วางมือ |
| `nCourseIntensity` (0 ต่ำ/1 กลาง/2 สูง) | "ความหนักตาราง" | **บันทึกได้แต่ไม่มีใครอ่านใช้** (D12) |
| `isUseAllHomeroomTeachers`, `isExceptHomeroomTeachers` + `sHomeroomExceptTeacherIDs` | ใช้ครูที่ปรึกษาเป็นผู้มีสิทธิ์สอน + ยกเว้น | สร้าง teacherEligibleClassesMap |
| `isUseOnlyPrimary/LowerSecondary/UpperSecondary(/Kindergarten)HomeroomTeachers` | จำกัดตามระดับ | เดียวกัน (**ปัจจุบัน ม.ต้น กับ ม.ปลาย filter ค่าเดียวกัน — D18**) |
| `jSetSubjectsClassContinuity` (jsonb) | วิชาต้องต่อเนื่อง N คาบ | เก็บเท่านั้น (D12) |

**Config ฝั่งระบบ:** `BACKEND_URL` hardcoded ใน `src/lib/config.ts`; proxy แนบ header `Authorization` + `sblanguage` ตาม cookie `NEXT_LOCALE`; TLS ฝั่ง proxy ปิดการตรวจ cert (`rejectUnauthorized: false` — D19); การแสดงปี พ.ศ./ค.ศ. อิง locale ทุกหน้า (ยกเว้น D20)

---

---

## DES-004 — 12. Data / Entity สำคัญ (มุมมองธุรกิจ)

- **Fallback:** ตารางฝั่ง A เขียนผ่าน DataContext เท่านั้น · ข้อมูลหลักโรงเรียนอ่านอย่างเดียวผ่าน StudentDataContext (`SchoolConnectionForPostgre`) — ห้ามเขียน school DB จาก backend นี้ · snapshot jsonb (`ItemTimetableSubject`) เก็บข้อมูลตายายเวลาบันทึก การแก้ข้อมูลหลักทีหลังไม่กระทบตารางเก่า (BR-20) · dump SQL ใน repo ล้าสมัยกว่า model (D24) ห้ามใช้ตัดสิน schema

**ฐานข้อมูล A — "AITimeTable" (ของโมดูลนี้, เขียนได้):**

| ตาราง | หน้าที่ | Key/โครงสร้างสำคัญ |
|---|---|---|
| `Tbl_Setting` | เงื่อนไขระบบต่อปี (รวม continuity jsonb) | (nSchoolID, nYear) — uniqueness ฝั่ง app เท่านั้น |
| `Tbl_ClassPeriod` | template คาบเรียน | `jPeriodConfig` jsonb + CSV ระดับ/แผน/ห้อง + isCustom + nYear |
| `Tbl_TeacherGroup` | กลุ่มครู + เวลาไม่ว่าง | sTeacherIDs CSV + 7 คอลัมน์ jsonb รายวัน + nClassPeriodID |
| `Tbl_TeacherClassAssignment` | ครูที่ปรึกษาประจำระดับ/ห้อง | nSubLevelID + CSV ห้อง + CSV ครู + nYear |
| `Tbl_Timetable` | หัวตารางสอน | ชื่อ, nYear, nClassPeriodID, nCurriculumID, sPlanIDs CSV, isActive |
| `Tbl_TimetableClass` | กริดรายห้อง (ลูก) | nTimetableID + nClassID + 7 คอลัมน์ jsonb รายวัน |
| `Tbl_LinkSubjectSetting` + `_Detail` | กติกาตรึงวิชา | พ่อผูก nSettingID+nPeriodID+nSubLevelID+CSV; ลูก = วิชา+sPlaneID(string)+nPeriod+nWeekday |
| `Tbl_TeachingSchedule` | หัวตารางแบบเก่า (ถูกหน้า page-old ใช้) | ยังมี endpoint อยู่ (Schedules/Schedule) แต่ 5 routes ไม่ใช้ — D21 |
| (`Tbl_ClassPeriodDetail` model) | model กากับาย ไม่มี DbSet/ไม่มีตาราง | — |

**ฐานข้อมูล B — School DB (อ่านอย่างเดียว):** `TYear`(ปี) → `TTerm`(ภาคเรียน) → `TLevel/TSubLevel`(ระดับ) → `TTermSubLevel2`(ห้องเรียน = nTermSubLevel2 ที่ `Tbl_TimetableClass.nClassID` อ้าง) · `TCurriculum`(หลักสูตร) → `TPlan`(แผน/แผนก) → `TPlanCourse`(วิชาในแผน) → `TPlane`(วิชาหลัก) + `TPlanCourseTeacher`(ครูผู้รับผิดชอบ) · `TEmployees`(ครู) · `TClassMember`(ครูที่ปรึกษา+ผู้ช่วย ของห้อง/เทอม)

**ฐานข้อมูล C — Master DB:** ลงทะเบียนแต่ไม่ถูกเรียกใช้โดย WebAPI (มีแต่ MenuController อ่าน TMessageSystem จาก school DB + cookie) — dead wiring (D22)

**ข้อสังเกตเชิงข้อมูล:** ตารางฝั่ง A ไม่มี FK/unique/check ใด ๆ เลย (มีแค่ PK) — ทุกความสัมพันธ์/กันซ้ำอยู่ที่ app layer; ระบบตารางสอน**เก่า** (`TSchedule, TTermTimeTable, TPeriod, TCourseAbbreviation` …) ยังอยู่ใน school DB และถูกอีก backend (Service Academic) ใช้อยู่ — สองระบบตารางคู่ขนานกัน ไม่ sync กัน

> path ด้านล่างสัมพัทธ์กับ repo backend `sb-api-academic-timetable-ai` @ `6d997a336feac50828aa84383437dfabe05566bc` · มุมมอง schema เชิงลึก (ER diagram, lifecycle ราย entity, snapshot semantics) อยู่ที่ `## Data Model` (§27)

---

## 13. API / Endpoint ที่รองรับแต่ละ Feature (ผ่าน Next proxy → backend)

- **Fallback:** ตารางฝั่ง A เขียนผ่าน DataContext เท่านั้น · ข้อมูลหลักโรงเรียนอ่านอย่างเดียวผ่าน StudentDataContext (`SchoolConnectionForPostgre`) — ห้ามเขียน school DB จาก backend นี้ · snapshot jsonb (`ItemTimetableSubject`) เก็บข้อมูลตายายเวลาบันทึก การแก้ข้อมูลหลักทีหลังไม่กระทบตารางเก่า (BR-20) · dump SQL ใน repo ล้าสมัยกว่า model (D24) ห้ามใช้ตัดสิน schema

> DES-008 — traceability: ตารางนี้คือเส้นทางที่ผัง integration ใน DES-008 อ้างถึง

| Feature | Proxy (frontend เรียก) | Backend | ชนิด |
|---|---|---|---|
| ปีการศึกษา | `/api/school/{id}/years` | `GET School/{id}/Years` | อ่าน |
| ระดับ/ห้อง/ครู/วิชา/หลักสูตร/แผน | `/api/school/{id}/levels|level-classes|classes|teachers|all-courses|courses|years/{y}/curriculums|curriculum-plans|years/{y}/plans|plan/{p}/subjects|sub-level/{l}/teachers` | `GET School/...` | อ่าน |
| F1 เงื่อนไขระบบ | `/api/setting/get`, `/api/setting/set` | `Setting/Get`, `Setting/Set` | อ่าน/เขียน |
| F2 วิชาต่อเนื่อง | `/api/class-continuity/set` (+get ผ่าน subject-settings) | `ClassContinuity/Set`, `Get` | เขียน |
| F3 ตรึงวิชา | `/api/link-subject-setting/set`, `/delete`; `/api/subject-settings/get` | `LinkSubjectSetting/Set,Delete`, `LinkSubjectSettings/Get`, `SubjectSettings/Get` | เขียน/อ่าน |
| F4 คาบเรียน | `/api/class-period/get`, `/set`, `/delete` | `ClassPeriod/Get,Set,Delete` | อ่าน/เขียน |
| F5 กลุ่มครู | `/api/teacher-group/get-all|add-multiple|update|delete|add-teacher|set-times` | `TeacherGroup/GetAll,AddMultiple,Update,Delete,SetTeachers,SetTimes` | อ่าน/เขียน |
| F6 ครูที่ปรึกษา | `/api/teacher-class-assignment/get-all|get-by-class|set|delete` | `TeacherClassAssignment/GetAll,GetTeachersByClass,Set,Delete` | อ่าน/เขียน |
| F7 รายการ/สถานะตาราง | `/api/timetable/get-all-by-year`, `/set-status`, `/delete`, `/get-all`, `/get` | `Timetable/GetAllByYear,SetStatus,Delete,GetAll,Get` | อ่าน/เขียน |
| F10 บันทึกตาราง | `/api/timetable/set-all` | **`Timetable/Set`** | เขียน |
| — (มีใน backend แต่ 5 routes ไม่ใช้) | — | `Schedule/Set,SetWithPeriods,Delete,Schedules/{id}`, `TeacherGroup/Add,RemoveTeacher,SetAll,Get,GetAllByYear`, `TeacherClassAssignment/GetAllByYear,GetTeachersBySubLevel`, `Timetable/SetAll`, `LinkSubjectSettings/Set`, `Setting/Edit(proxy)`, `SubjectSettings/Set`, `LinkSubjectSetting/Get` | — |
| **ภาคเรียน (REQ-012 · AC-027)** — *backend มีแล้ว ไม่มี proxy* | **ยังไม่มี** → ต้องเพิ่ม `/api/school/{id}/years/{y}/terms` | **`GET School/{schoolid}/Year/{yearid}/Terms` — มีอยู่แล้ว (EVD-026)** คืน `{sTermID, sTermNumber, dStart, dEnd}` | อ่าน |
| **copy กติกา/ตาราง (REQ-013)** — *ยังไม่มีทั้งสองฝั่ง* | ต้องเพิ่ม `/api/timetable/copy/preview`, `/api/timetable/copy/apply` | ต้องเพิ่ม `Timetable/Copy/Preview`, `Timetable/Copy/Apply` (สัญญา §35) | อ่าน/เขียน |
| **บล็อก Generate (REQ-014)** — *Rev 6* | ไม่มีใหม่ — GET plan subjects (+ `TPlanCourseTeacher`) ของ **ทุกแผนที่เลือก** + ข้อมูลครูจำกัดห้อง (DES-015) ซ้ำเพื่อตรวจใหม่ (§36) · ทางลัดไปหน้า "จัดการหลักสูตร/แผน" (นอกโมดูล) — URL จากข้อมูลเมนูฝั่ง server ที่ layout โหลดอยู่แล้ว (BR-51) | — | อ่าน |
| **คาบต่อเนื่อง + กลุ่มวิชา (REQ-015)** — *Rev 6* | ไม่มีใหม่ — `/api/class-continuity/set`, `/api/subject-settings/get` (blob รูปแบบ object `{continuityRows, subjectGroups}` — §37.2, §42) | `ClassContinuity/Set`, `SubjectSettings/Get` — **ไม่ต้องแก้** (เก็บ verbatim — EVD-045) | อ่าน/เขียน |
| **ห้อง + ความจุ + mapping วิชา→ห้อง + การใช้ห้องของ `/academic` (REQ-016)** — *Rev 6 · ยังไม่มีทั้งสองฝั่ง* | ต้องเพิ่ม `/api/school/{id}/rooms`, `/api/subject-room/get|set`, `/api/room-setting/set` (ถ้า SA-Q9 = C2) · การใช้ห้องของ `/academic`: X2 `/api/gateway/service-academic/timetables/room-usage?nTerm=…` (**endpoint ใหม่ของ Service Academic — ยังไม่มี**, SA-Q10) · **ห้ามต่อยอด** `/api/classroom-list/get|set` (D42) | ต้องเพิ่ม `GET School/{schoolid}/Rooms` (อ่าน `TClass` + `TClassSetting` + `TClassSettingCaretaker` (ผู้ดูแลหลายคน — รอ gate #2) — 2026-10-11 แทน TRoom; ความจุ/ผู้ดูแล **ของ (ปี[, เทอม])** — Rev 7), `SubjectRoom/Get|Set`, `RoomSetting/Set` (ถ้า C2 — ต่อ (ปี[, เทอม]) — Rev 7) · ถ้า SA-Q10 = X1: `GET School/{schoolid}/Terms/{nTerm}/AcademicRoomUsage` (อ่านอย่างเดียว) (§38.3–§38.4) | อ่าน/เขียน + อ่านข้ามระบบ |
| **เพดานชั่วโมง (REQ-017)** — *Rev 6* | `/api/setting/get|set` + ฟิลด์ `nMaxTeachingHoursPerDay`, `nMaxTeachingHoursPerWeek` (จำนวนเต็มชั่วโมง) | `Setting/Get|Set` เพิ่มฟิลด์ additive (§39.2) — วันนี้ `nMaxTeachingPeriodPerWeek` ที่ frontend ส่งถูกทิ้งเงียบ (D38) | อ่าน/เขียน |
| **ครูประจำชั้นจำกัดห้อง (REQ-018)** — *Rev 6* | `/api/setting/get|set` + `jHomeroomRestrictedTeachers` (`[{nTeacherID}]` — H1); `/api/teacher-class-assignment/get-by-class` คืน `lstRestrictedClasses` จาก `TClassMember` · `/api/teacher-class-assignment/set|delete` ไม่มี caller หลังเลิก wizard | `Setting/Get|Set`, `TeacherClassAssignment/GetTeachersByClass` (§40.3) | อ่าน/เขียน |
| **ส่งตารางเข้า `/academic` (REQ-019)** — *Rev 6 · Service Academic มีบางส่วน ฝั่งโมดูลยังไม่มี* | Preview: `GET /api/gateway/service-academic/timetables/by-room` ต่อ (ห้องเรียน, เทอม) · Apply: T1 endpoint แทนที่แบบ atomic (**ยังไม่มี** — SA-Q12) หรือ T2 `POST /timetables/by-room` + `DELETE /timetables/{scheduleId}` (มีแล้ว) · ฝั่งโมดูล: `/api/timetable/academic-sync-result/set|get` (**บังคับ**) | **Service Academic** `timetables/*` (คนละ backend, envelope `{code, message, messageTh, results}` — EVD-064) · ฝั่งโมดูล: `Timetable/SetAcademicSyncResult`, `Timetable/GetAcademicSyncResults` (§41.4) | เขียน (ข้ามระบบ) |

รูปแบบ response ทุกตัว: HTTP 200 + `{status, message, data}` (§7)

> **Rev 4 — ผลของ REQ-012 ต่อตารางนี้ (ยังไม่ implement):** endpoint ที่รับ `nYear` อยู่แล้วต้องรับคีย์เทอมเพิ่มเป็น **พารามิเตอร์ทางเลือก (optional, additive)** — `Setting/Get|Set`, `ClassPeriod/Get|Set`, `TeacherGroup/GetAll|GetAllByYear`, `TeacherClassAssignment/GetAll|GetAllByYear`, `Timetable/GetAllByYear|Set`, `SubjectSettings/Get` (ผ่าน `nSettingID`) · **ละเว้น = พฤติกรรมเดิมทั้งปี** เพื่อให้ช่วงย้ายข้อมูลไม่พัง แต่ทุกหน้าของโมดูลต้องส่งคีย์เทอมเสมอหลัง cutover (§34.2) — รูปแบบ request/response เป็นการ **เพิ่มฟิลด์** ไม่ลบ/ไม่เปลี่ยนชนิด จึงไม่ใช่ breaking change เชิงสัญญา ส่วนที่ผู้ใช้เห็นต่าง (หน้าเห็นเฉพาะข้อมูลของเทอมตัวเอง) คือส่วนที่ต้องได้ยืนยันจากคน · **Rev 14 — ถูกแทนบางส่วน:** "ละเว้น = พฤติกรรมเดิม" ใช้ได้เฉพาะภายใน release window ของ migration — SA-Q3/AC-065 (ไม่มีช่วงผ่อนผัน) ทำให้ request ที่ละเว้นเทอมถูกปฏิเสธ (VR-9) ตั้งแต่ release และ DES-009 เป็น `breaking` (§34 Compatibility, §27.5 จ)

> **Rev 5 — ผลต่อตารางนี้ (ยังไม่ implement):** `Timetable/Copy/Preview|Apply` รับ `scope` เป็น enum 5 ค่า (`all|systemConditions|subjectConditions|classPeriods|teacherConditions`) ตาม §35.7 แทน `["rules"|"timetable"]` · Service Academic อยู่หลัง API Gateway (school/user มาจาก JWT claims) และใช้ envelope `{code, message, messageTh, results}` — **ห้ามตีความผลของมันด้วยกติกา `{status, message, data}` ของ backend โมดูลนี้** (§7) · แถว REQ-016/017/018 ข้างบนเป็นการเพิ่มฟิลด์/endpoint แบบ additive ทั้งหมด แต่ REQ-017/018 เปลี่ยนความหมายของการบังคับกติกา (ดู Compatibility ของ DES-014/DES-015)

> **Rev 6 — ผลต่อตารางนี้ (ยังไม่ implement):** แถว REQ-014..REQ-019 ข้างบนแก้ในที่ตามคำตอบธุรกิจ 2026-09-28 · endpoint ที่ต้อง **มีเจ้าของระบบอื่นสร้าง** (ไม่อยู่ใน `## Targets` ของโมดูลนี้): X2 `timetables/room-usage` (DES-013) และ T1 endpoint แทนที่แบบ atomic (DES-016) — ถ้าคนเลือกทางนี้ ต้องเพิ่ม Target ของ Service Academic ผ่าน binding ก่อนวางงาน · `Copy/Preview|Apply` ได้ error ใหม่ `MissingTemplate`, `PartialMatchConfirmationRequired`, `DependentsWouldBeOrphaned` และ input `isConfirmPartial` (§35.8) · ข้อความ "Service Academic … 5 routes ไม่ยุ่ง" ใน §14 ไม่จริงอีกต่อไปสำหรับ DES-013 (อ่าน) และ DES-016 (เขียน)

---

## 14. Dependencies / Integrations

- **Fallback:** ตารางฝั่ง A เขียนผ่าน DataContext เท่านั้น · ข้อมูลหลักโรงเรียนอ่านอย่างเดียวผ่าน StudentDataContext (`SchoolConnectionForPostgre`) — ห้ามเขียน school DB จาก backend นี้ · snapshot jsonb (`ItemTimetableSubject`) เก็บข้อมูลตายายเวลาบันทึก การแก้ข้อมูลหลักทีหลังไม่กระทบตารางเก่า (BR-20) · dump SQL ใน repo ล้าสมัยกว่า model (D24) ห้ามใช้ตัดสิน schema

> DES-008 — traceability: ตารางนี้เป็นมุมมองรวมของผัง integration เชิงลึกใน DES-008

| องค์ประกอบ | บทบาท | สถานะจริง |
|---|---|---|
| PostgreSQL AITimeTable | ข้อมูลเฉพาะโมดูล | ใช้งานจริง |
| PostgreSQL JabjaiSchoolSingleDB | ข้อมูลหลักโรงเรียน (ปี/เทอม/ระดับ/ห้อง/ครู/วิชา/แผน) | อ่านอย่างเดียวจาก backend นี้ |
| PostgreSQL JabjaiMasterSingleDB | master user | ลงทะเบียนแต่ไม่ถูกใช้โดย WebAPI (dead) |
| Huawei Cloud OBS | file storage | **dead code** — APIController ไม่มี action ใด ๆ |
| `sbapi.schoolbright.co/api/menu` | แหล่งเมนู (MenuController proxy ต่อ) | ใช้โดย layout เมนูฝั่ง frontend |
| Legacy OCR `api-grade.schoolbright.co/api/TimeTable/ImportTimeTable` | import ตารางจาก PDF | ของโมดูล academic (ผ่าน `/api/timetable-pdf-import`) — ไม่เกี่ยวกับ 5 routes |
| kruai AI `dev-api-kruai.schoolbright.co` | AI import ตารางจากไฟล์ (xlsx/pdf) | ของโมดูล academic (`/api/import-timetable`) — ไม่เกี่ยวกับ 5 routes |
| Service Academic (gateway) | ตารางแบบใหม่อีกชุด (`/timetables/by-room` ฯลฯ) | โมดูล `/academic` ใช้ — คนละ backend กับ repo นี้; 5 routes ไม่ยุ่ง |
| Next.js proxy (`backendProxy`) | ชั้นกลางทุก call ของโมดูลนี้ | แนบ Authorization + sblanguage; TLS verify ปิด |

---

## 15. Manual vs Automatic Behavior (สรุปแยกชัด)

- **Fallback:** ตารางฝั่ง A เขียนผ่าน DataContext เท่านั้น · ข้อมูลหลักโรงเรียนอ่านอย่างเดียวผ่าน StudentDataContext (`SchoolConnectionForPostgre`) — ห้ามเขียน school DB จาก backend นี้ · snapshot jsonb (`ItemTimetableSubject`) เก็บข้อมูลตายายเวลาบันทึก การแก้ข้อมูลหลักทีหลังไม่กระทบตารางเก่า (BR-20) · dump SQL ใน repo ล้าสมัยกว่า model (D24) ห้ามใช้ตัดสิน schema

> DES-006 — traceability: การแบ่ง manual/automatic ตรงกับขอบเขตของ CP solver และกติกา 2 ชั้นใน DES-006

**อัตโนมัติ:** จัดตาราง (CP solver) ตาม §3.1 — ตรึง link subjects → รักษาช่องล็อก → เติมตามโควตา/เพดาน/ทับซ้อน · ลากเวลาเริ่มคาบถัดไปตามคาบก่อน (form) · สร้างแถว lunch อัตโนมัติ · ลากค่าครู-ห้องจาก assignment มาเป็นคุณสมบัติครู

**มือทั้งหมด:** ทุกการตั้งค่า (4 หน้า), การเลือกวิชา, การวาง/สลับ/ลบเซลล์, การสั่งบันทึก, การเปิด-ปิด/ลบตาราง, export

**ขอบเขตสำคัญ:** ไม่มีการตรวจ "ความครบของโควตา" อัตโนมัติก่อนบันทึก; ไม่มี auto-save; ไม่มี re-generate อัตโนมัติเมื่อกติกาเปลี่ยน (กติกาใหม่มีผลเมื่อ Generate ครั้งถัดไปหรือตอนวางมือจุดใหม่เท่านั้น); ตารางที่บันทึกแล้วไม่ถูกผลกระทบโดยการแก้ template/settings (snapshot)

---

## 16. Error / Failure Flows ที่ผู้ใช้เจอจริง

- **Fallback:** ตารางฝั่ง A เขียนผ่าน DataContext เท่านั้น · ข้อมูลหลักโรงเรียนอ่านอย่างเดียวผ่าน StudentDataContext (`SchoolConnectionForPostgre`) — ห้ามเขียน school DB จาก backend นี้ · snapshot jsonb (`ItemTimetableSubject`) เก็บข้อมูลตายายเวลาบันทึก การแก้ข้อมูลหลักทีหลังไม่กระทบตารางเก่า (BR-20) · dump SQL ใน repo ล้าสมัยกว่า model (D24) ห้ามใช้ตัดสิน schema

> DES-002 — traceability: พฤติกรรม error ทั้งหมดเกิดจากรูปแบบ response contract ใน DES-002

| สถานการณ์ | พฤติกรรมปัจจุบัน |
|---|---|
| Save setting/continuity/link ล้มเหลว (`status≠1` หรือ HTTP fail) | ข้อความแดง / ไม่ปิด modal — ผู้ใช้แก้แล้วลองใหม่ได้ |
| บันทึก template คาบผิดกติกาเวลา | backend ปฏิเสธ `OverlappedTimeRanges` → toast ข้อความจาก backend |
| ลบ template/กลุ่มครู/assignment/สถานะตาราง | fire-and-forget: UI ลบ/เปลี่ยนทันทีไม่ว่า backend สำเร็จหรือไม่ (D5) |
| บันทึกตาราง (manage-teaching-schedule) ล้มเหลว | เงียบสนิท — ไม่มี toast/error (D10) |
| Backend exception ใด ๆ | HTTP 200 + `status -1 "Server Error : ..."` (ข้อความ exception ดิบหลุดถึง client) |
| Token หมด/ไม่มี (นอก localhost) | หน้า SessionExpired พาไป `system.schoolbright.co` |
| เวลาทับกันตอนลากวาง | modal แดงตำแหน่ง fixed อธิบายเหตุผล (ทับซ้อนครู/เกินเพดาน/เกินต่อเนื่อง) |
| Generate แล้ววางไม่ครบ | ไม่แจ้งเตือนเป็นตัวเลข shortfall — ผู้ใช้ต้องสังเกตช่องว่างเอง (`Needs Confirmation` ว่าเคยมี UI แจ้งไหม) |

---

## 17. Edge Cases ที่ code จัดการไว้แล้ว (พฤติกรรมจริง)

- **Fallback:** ตารางฝั่ง A เขียนผ่าน DataContext เท่านั้น · ข้อมูลหลักโรงเรียนอ่านอย่างเดียวผ่าน StudentDataContext (`SchoolConnectionForPostgre`) — ห้ามเขียน school DB จาก backend นี้ · snapshot jsonb (`ItemTimetableSubject`) เก็บข้อมูลตายายเวลาบันทึก การแก้ข้อมูลหลักทีหลังไม่กระทบตารางเก่า (BR-20) · dump SQL ใน repo ล้าสมัยกว่า model (D24) ห้ามใช้ตัดสิน schema

> DES-001 — traceability: edge cases เหล่านี้คือกติกาใน DES-001 ที่ code จัดการไว้แล้ว

1. วันข้ามเที่ยงโดยไม่มีพัก → แทรกคอลัมน์ lunch 12:00–13:00 ให้อัตโนมัติ; ขอบเขต 12:00 ใน form → เว้นเป็น 13:00
2. ห้อง/ตารางอื่นใช้ template ต่างกัน → เทียบด้วยเวลาจริงเสมอ (คอลัมน์ที่ 3 ของกริดนี้ ≠ คอลัมน์ที่ 3 ของอีกกริด)
3. ครูคนเดียวสอนหลายห้องพร้อมกันโดย design (link subject) → นับเป็นสล็อตเดียว ไม่ถือว่าทับ
4. `jSetMaxPeriodIndividually` มาจาก backend เป็น string หรือ array → parse ได้ทั้งคู่
5. template id รูปแบบเก่า `basic-type-` → มี compatibility path (slotCount = 30) แม้ UI ปัจจุบันสร้างไม่ได้แล้ว
6. ปีที่ยังไม่เคยตั้ง setting → ตอบค่า default ครบทุกฟิลด์ (ไม่ error)
7. ผู้ใช้กด Generate ก่อน conflict data โหลด → รอ (ไม่ Generate ด้วยข้อมูลว่าง)
8. `Setting/Get` ตอนยังไม่มีแถว → ให้ default object ทันที (ไม่บังคับสร้างก่อน)
9. ลบห้องออกจาก payload ตอนบันทึก → แถว `Tbl_TimetableClass` ของห้องนั้นถูก soft delete ให้
10. แก้ template ของกลุ่มครู → เวลาไม่ว่างถูกล้าง (กันโครงเวลาค้างจาก template เก่า)

---

## 18. ข้อจำกัดที่พบจาก implementation (ข้อเท็จจริง ไม่ใช่ข้อเสนอ)

- **Fallback:** ตารางฝั่ง A เขียนผ่าน DataContext เท่านั้น · ข้อมูลหลักโรงเรียนอ่านอย่างเดียวผ่าน StudentDataContext (`SchoolConnectionForPostgre`) — ห้ามเขียน school DB จาก backend นี้ · snapshot jsonb (`ItemTimetableSubject`) เก็บข้อมูลตายายเวลาบันทึก การแก้ข้อมูลหลักทีหลังไม่กระทบตารางเก่า (BR-20) · dump SQL ใน repo ล้าสมัยกว่า model (D24) ห้ามใช้ตัดสิน schema

> DES-006 — traceability: ข้อจำกัดข้อ 1–2 มาจากการ compute ฝั่ง client ทั้งหมดใน DES-006

1. **ไม่มี AI ฝั่ง server** — ทุกอย่างคำนวณในเครื่องผู้ใช้; ตารางใหญ่/เครื่องอ่อน = ช้า (มี yield กันค้าง แต่ยังเป็น main thread)
2. ไม่รับประกันผลลัพธ์ครบ 100% — CP มีงบ backtrack 3,000 × 5 attempt; ตันแล้วปล่อยว่าง
3. **ไม่รองรับภาคเรียน** — ทุกอย่างจัดต่อปี; โครงสร้างข้อมูลไม่มี term ในตารางฝั่ง A — **(Rev 4: ยังจริงในฐานะ as-built แต่ถูกกลับโดย REQ-012 ที่ยืนยันธุรกิจแล้ว → เป้าหมายอยู่ที่ §34/DES-009 + §27.5 รอ schema confirmation จากคน ห้าม implement ก่อน)** · หมายเหตุสำคัญที่พบใน Rev 4: มิติเทอม **รั่วเข้ามาอยู่แล้วโดยไม่ตั้งใจ** เพราะห้องเรียนฝั่ง school DB (`TTermSubLevel2`) เป็นแถวต่อเทอม (EVD-030) และ endpoint Plans/LevelClasses ไม่กรองเทอม (D36)
4. ทุกห้องในตารางเดียวใช้ template คาบเดียวกัน (ห้องละ template ไม่ได้)
5. ไม่มี undo/redo/version history; ลบแล้วกู้ไม่ได้ผ่านระบบ
6. ไม่มี validation "ครบโควตา" ก่อนบันทึก; ไม่มีการเตือนวิชาค้าง
7. การเปลี่ยนข้อมูลหลัก (ย้ายครู/เปลี่ยนชื่อวิชา) หลังบันทึกตาราง **ไม่**อัปเดตตารางเดิม (by design — snapshot)
8. ความจุข้อมูลจำกัดโดยโครงสร้าง CSV/jsonb — ไม่มี index/query ระดับฐานข้อมูลบนเนื้อหาใน jsonb
9. dump SQL ใน repo ล้าสมัยกว่า schema จริง (ใช้ตัดสินอะไรจาก dump ไม่ได้ — §20 D24)
10. `Setting/Edit` proxy มีอยู่ใน frontend แต่ backend ไม่มี action `Setting/Edit` (D23)

---

## 19. พฤติกรรมที่รองรับจริง แต่ UI/documentation ไม่ได้บอก (Hidden Behaviors)

- **Fallback:** ตารางฝั่ง A เขียนผ่าน DataContext เท่านั้น · ข้อมูลหลักโรงเรียนอ่านอย่างเดียวผ่าน StudentDataContext (`SchoolConnectionForPostgre`) — ห้ามเขียน school DB จาก backend นี้ · snapshot jsonb (`ItemTimetableSubject`) เก็บข้อมูลตายายเวลาบันทึก การแก้ข้อมูลหลักทีหลังไม่กระทบตารางเก่า (BR-20) · dump SQL ใน repo ล้าสมัยกว่า model (D24) ห้ามใช้ตัดสิน schema

> DES-001 — traceability: พฤติกรรมซ่อนเหล่านี้คือกติกาใน DES-001 ที่ UI ไม่ได้บอก

1. ปุ่ม "User Guide" และ "Usage History" ทุกหน้าเป็นของตกแต่ง — ไม่มี event
2. Edit/Delete ของ template คาบซ่อนใน popup ที่ต้องกดการ์ดก่อน
3. ชื่อวันภาษาอังกฤษใน `sWeekdays` เป็นคีย์การ match ข้ามหน้า — localize แล้วระบบพัง
4. กด badge สถานะกลุ่มครู = ปุ่มเปิด Manage Time (ไม่ใช่แค่การแสดงผล)
5. ปิดสล็อตเวลาในกลุ่มครูคือกลไก "ครูลา/ติดธุระ" ที่ generator หลักใช้จริง
6. Generate ซ้ำเข้าใจช่องล็อก (Regenerate คงล็อกไว้)
7. สลับช่องตารางด้วยการกดค้าง 500 ms (นอกจากลากวาง)
8. export Excel/PDF ทำใน browser ทั้งหมด (ไม่มี API/export service)
9. ปีแสดงเป็น พ.ศ./ค.ศ. ตาม locale ของ UI ไม่ใช่ข้อมูล (ข้อมูลเก็บ numberYear เดียว)
10. ลบแถว continuity / ลบครูรายคนในกลุ่ม = ยังไม่บันทึกจริงจนกว่าจะ save รอบถัดไป (ดู D3)
11. `/api/timetable/set-all` ของ Next จริง ๆ ยิงเข้า `Timetable/Set` ของ backend
12. แท็บทั้งสองของ manage-timetable โหลดข้อมูลพร้อมกันตั้งแต่เปิดหน้า

---

## 20. Discrepancies / ข้อไม่สอดคล้องที่พบ (บันทึกไว้ ไม่แก้อะไร)

- **Fallback:** ตารางฝั่ง A เขียนผ่าน DataContext เท่านั้น · ข้อมูลหลักโรงเรียนอ่านอย่างเดียวผ่าน StudentDataContext (`SchoolConnectionForPostgre`) — ห้ามเขียน school DB จาก backend นี้ · snapshot jsonb (`ItemTimetableSubject`) เก็บข้อมูลตายายเวลาบันทึก การแก้ข้อมูลหลักทีหลังไม่กระทบตารางเก่า (BR-20) · dump SQL ใน repo ล้าสมัยกว่า model (D24) ห้ามใช้ตัดสิน schema

> DES-005 — traceability: D1–D35 ส่วนใหญ่เป็นผลจากสถาปัตยกรรม backend ชั้นเดียวใน DES-005 (ความเสี่ยงรวมดู `## Risks & Dependencies`)

> ทั้งหมดนี้เป็นข้อเท็จจริงจาก code ณ วันวิเคราะห์ — เสนอให้ระบุเจ้าของต่อใน review ไม่ใช่ scope ของเอกสารนี้ไปแก้

| # | ประเด็น | หลักฐาน | ความเสี่ยงเชิงธุรกิจ |
|---|---|---|---|
| D1 | Backend ไม่มี authorization ใด ๆ (Authorize ถูก comment, CORS เปิดหมด, เชื่อ nSchoolID จาก client); token JWT มี connection string ฝังใน payload | WebAPIController.cs:31, Startup.cs CORS | สูงถ้าไม่มี gateway คุม — `Needs Confirmation` |
| D2 | หน้า settings คำนวณ `isFormValid` แต่ Save ไม่ผูก — บันทึกค่าว่าง/0 ได้ | settings/[year]/page.tsx:164-168 vs 553-559 | เพดานเป็น 0 = ไม่มีผลบังคับโดยไม่รู้ตัว |
| D3 | ลบแถว continuity และลบครูรายคนในกลุ่ม = local-only; ลบ link detail error ถูกกลืน | subject-settings page.tsx:445, TeacherGroupsTab 255-259, 311-313 | UI กับข้อมูลจริงไม่ตรงกันหลัง refresh |
| D4 | Edit/Delete template ซ่อนใน popup | TimetableTypeCard | ผู้ใช้ใหม่หาไม่เจอ |
| D5 | ลบ (template, กลุ่มครู, assignment, toggle สถานะ) เมิน response ทั้งหมด | หลายจุด | ลบล้มเหลวเงียบ — state จอหลอน |
| D6 | badge สถานะไม่ใช้ค่า status ที่ส่งเข้า (สีคงที่) | ScheduleBadge.tsx:9-31 | สัญญาณสีบอกอะไรไม่ได้ |
| D7 | สร้าง assignment ระดับซ้ำได้ ไม่มีกัน | MainTeachingGradeTab | ข้อมูลซ้ำ/คลุมเครือครูที่ปรึกษา |
| D8 | โหลด template ใน manage-timetable ไม่ส่ง nYear → เห็นข้ามปี | TeacherGroupsTab.tsx:77 | เลือก template ปีอื่นได้ |
| D9 | ชื่อ proxy `set-all` ↔ backend `Timetable/Set` ไม่ตรง; backend มี `Timetable/SetAll` แต่ไม่มีใครใช้ | route.ts, WebAPIController.cs:2859 | สับสนตอน debug/ต่อยอด |
| D10 | Save ตารางล้มเหลวเงียบ (catch ว่าง) | manage-teaching-schedule page.tsx:663 | งานหายโดยไม่รู้ตัว |
| D11 | `Tbl_Setting` (school,year) ไม่มี unique index — lookup แล้วสร้าง; ชนกันได้ตอนเขียนพร้อมกัน | WebAPIController.cs:2046 | setting ซ้ำ 2 แถวเป็นไปได้ |
| D12 | `nCourseIntensity` และ `jSetSubjectsClassContinuity` ถูกเก็บแต่ generator ไม่อ่านใช้ | grep ทั้ง frontend | ผู้ใช้ตั้งแล้วคิดว่ามีผล — ไม่มีผล (`Needs Confirmation` เจตนาผลิตภัณฑ์) |
| D13 | `Timetable/SetAll` ไม่ลบของที่ไม่อยู่ใน payload ต่างจาก `TeacherGroup/SetAll` | WebAPIController.cs:2859 vs 1750 | สมมาตรของ sync ไม่เท่ากัน |
| D14 | teacher-class-assignment set เช็คสำเร็จจาก `data.nAssignmentID` ไม่ได้เช็ค `status` | MainTeachingGradeTab.tsx:618 | error ถูกถือว่าสำเร็จได้ในบางกรณี |
| D15 | `Timetable/Get` not-found ตอบ `status 1` + null (ไม่เหมือน endpoint อื่น) | WebAPIController.cs:2591 | client แยก "ไม่พบ" ออกจาก "สำเร็จ" ไม่ได้ตรง ๆ |
| D16 | สถานะล็อกช่องตารางไม่ถูก persist | grid cell state | ล็อกหายทุกครั้งที่ปิดหน้า |
| D17 | `BACKEND_URL` hardcoded เป็นโดเมน dev ใน frontend config | config.ts:3-4 | ต่อสภาพแวดล้อม production อย่างไร — `Needs Confirmation` |
| D18 | filter ครูที่ปรึกษา ม.ต้น/ม.ปลาย ใช้ค่า nSortValue เดียวกัน (300000) → สลับกันไม่ได้จริง | timetable-helpers.ts:121 | toggle 2 อันทำงานเหมือนกัน |
| D19 | proxy ปิด TLS verification (`rejectUnauthorized: false`) | backendProxy.ts:41 | ความปลอดภัยช่องทาง server-to-server |
| D20 | `LinkSubjectsModal` แปลงปีกลับด้าน (th: +543) ต่างจากทุกหน้าอื่น (th: แสดงตรง/en: −543) | LinkSubjectsModal.tsx:209-210 | ปีที่โชว์ผิดใน locale ใด locale หนึ่ง |
| D21 | `Schedule/SetWithPeriods` ทำงานเหมือน `Schedule/Set` เป๊ะ (ไม่รับ periods ทั้งที่ชื่อบอก) และ `Tbl_TeachingSchedule` ถูกใช้เฉพาะหน้า legacy | WebAPIController.cs:713-762 | endpoint หลอกผู้เรียกใช้ |
| D22 | MasterDataContext ลงทะเบียนแต่ไม่มี controller ไหนฉีดใช้ (ยกเว้น header service ที่ dead) | Startup.cs, APIController | wiring ตาย — ทำให้เข้าใจ auth ผิด |
| D23 | proxy `Setting/Edit` ชี้ endpoint ที่ backend ไม่มี | api/setting/edit/route.ts | ยิงแล้ว 404 จาก backend |
| D24 | dump SQL (`db_20260606.sql`) เก่ากว่า model จริงหลาย migration (ไม่มี nYear, Tbl_TimetableClass ไม่มีใน dump) | dump vs Models | ห้ามใช้ dump ตัดสิน schema |
| D25 | การโหลดห้องจาก `localStorage["schedules"]` ใน manage-teaching-schedule — ไม่มีใครเขียน key นี้แล้ว (legacy read path) | page.tsx:822 | สาขาที่ตาย/พึ่งพาไม่ได้ |
| D26 | บันทึกตาราง: **success modal แสดงเสมอโดยไม่อ่าน response body** (แม้ backend ตอบ status 0/-1) + `catch {}` เงียบ — รวมกับ D10: ผู้ใช้เห็น "สำเร็จ" แม้บันทึกล้มเหลว | manage-teaching-schedule/page.tsx:645-664 (modal :662, catch :663) | งานหายทั้งชุดทั้งที่ผู้ใช้เชื่อว่าสำเร็จ |
| D27 | Next proxy ไม่ตั้ง timeout ใด ๆ (raw http/https request, ไม่มี AbortSignal) — backend ค้าง = call ค้างไม่มีวันจบ | backendProxy.ts:25-86 | request ค้างสะสม ทรัพยากร server หมด |
| D28 | credentials จริงถูก commit ใน repo: `appsettings.json` (JWT `Token_Secret`, Huawei AK/SK, รหัสผ่าน PostgreSQL/SQL Server ทุกตัว), `app.config` (connection string SQL Server ภายนอก + LibraryManagement) — ขัดกับ comment ใน Dockerfile ที่บอกว่า secrets ต้อง inject ผ่าน compose/K8s | appsettings.json:12-34, app.config, Dockerfile:53 | ความลับรั่วผ่าน source control |
| D29 | **ไม่มี DB transaction ใด ๆ ทั้ง repo** (grep ไม่พบ BeginTransaction/TransactionScope) — flow หลาย SaveChanges เช่น LinkSubjectSetting/Set (สร้าง Setting → save → link → save → details), SubjectSettings/Set (ลบทั้งชุด → insert รายลิงก์ save ใน loop), Timetable/Set (บันทึกพ่อ → save → sync ลูก) ไม่เป็น atomic | WebAPIController.cs:1027-1123, 1199-1298, 2626-2682+2923-2971 | ล้มกลางทาง = ข้อมูลครึ่งก้อน (เช่น ตารางไม่มีกริดลูก, กติกาวิชาหายเปล่า) |
| D30 | Global exception handler ชี้ `/Home/Error` ซึ่ง**ไม่มี controller นี้อยู่** (จริง 404) — ชดเชยด้วย try/catch ราย action ทุกตัว แต่ exception ที่หลุดรอบนอกนั้นไม่มีทางไป | Startup.cs:92 | error path ที่ไม่เคยทำงานจริง |
| D31 | ไม่มี unique index บน (nTimetableID, nClassID) — `Timetable/Set` จับคู่แถวลูก in-memory; request ซ้อนเวลาสร้างแถวกริดซ้ำต่อห้องได้ | WebAPIController.cs:2923-2971 | กริดซ้ำ 2 แถวของห้องเดียว |
| D32 | โฟลเดอร์ legacy `create-classroom` / `create-courses-and-credits` / `create-teachers-schedule` มีแต่ `page-old.tsx` — **ไม่มี page.tsx = ไม่มี route เลย แม้ทาง URL** (ชี้ขาด §22 ที่เขียนแบบมีเงื่อนไข) | find ใน tree (ไม่มี page.tsx ทั้ง 3 โฟลเดอร์) | ตายสนิท — เหลือเพียง `ManageTimeModal` ที่ถูก reuse |
| D33 | Algorithm greedy (`handleAiGenerate`) ถูกเก็บไว้ใน code แต่**ไม่มี UI เรียก** — CP เป็นทางเดียวที่ active (`generationAlgorithmRef = "cp"`) | use-timetable-generation.ts:166-167, 486-565, 745-754 | dead code path — คนต่อไปอาจเข้าใจว่ามี 2 algorithm ใช้งานได้ |
| D34 | "ล้างทั้งหมด" (Clear All) **ลบช่องล็อกด้วย** — ต่างจาก Regenerate ที่เก็บล็อกไว้ | page.tsx:503-516 vs 366-382 | ล็อกหายโดยไม่ตั้งใจ |
| D35 | Backend synchronous ทั้งหมด (EF `SaveChanges` ไม่ async), ไม่มี cache, ไม่มี concurrency token/row version, ไม่มี background job — last-writer-wins ทุก endpoint | grep ทั้ง repo (ไม่พบ async EF/cache/queue) | รองรับผู้ใช้พร้อมกันต่ำ; แก้ทับกันเงียบ ๆ |
| D36 | **ห้องเรียนที่โมดูลใช้เป็น "ห้องต่อเทอม" อยู่แล้ว แต่ไม่มีการกรองเทอม** — `Tbl_TimetableClass.nClassID` = `TTermSubLevel2.nTermSubLevel2` ซึ่งมีคอลัมน์ `nTerm` (แถวหนึ่งต่อห้องต่อเทอม) ส่วน `School/{id}/Year/{y}/Plans` join `TPlanTermSubLevel2 → TTermSubLevel2` **โดยไม่กรองเทอม** และ `School/{id}/LevelClasses` ไม่กรองทั้งปีและเทอม | WebAPIController.cs:451-470 (Plans), :573-584 (LevelClasses), Models/TTermSubLevel2.cs:16 | ปีหนึ่งอาจคืน "ห้องเดียวกัน" หลายแถวจากหลายเทอม → ผู้ใช้เลือกห้องของเทอมอื่นได้โดยไม่รู้ตัว และเป็นรากของปัญหา map ห้องตอน copy (§35.4) — **พบใน Rev 4 ก่อนงาน REQ-012 จะเริ่ม** |
| D37 | **backend มี endpoint ภาคเรียนอยู่แล้ว แต่ frontend ไม่มี proxy route ให้เรียก** — `GET School/{schoolid}/Year/{yearid}/Terms` ทำงานได้ (:134-152) ขณะที่ `src/app/api/school/[schoolId]/**` ไม่มี route `years/[yearId]/terms` · คนละเส้นกับ `/api/directory/terms` ที่ proxy ไป **system API อีกตัว** (`proxyToSystemApi`) ไม่ใช่ backend ของโมดูลนี้ | WebAPIController.cs:134; ราย route ใต้ `src/app/api/school/[schoolId]` (ไม่มี terms); `src/app/api/directory/terms/route.ts:6` | งาน AC-027 ฝั่ง backend เกือบไม่มีต้นทุน แต่ต้องระวังไม่ไปดึงเทอมจากคนละแหล่ง (เสี่ยงคีย์ไม่ตรงกับที่ `Tbl_*` เก็บ) |
| D38 | **เพดาน/สัปดาห์ "รวม" ไม่ถูกบันทึกเลย** — หน้า settings (ยังไม่ commit) ส่ง `nMaxTeachingPeriodPerWeek` แต่ `RequestSetting` และ `Tbl_Setting` ไม่มีฟิลด์นี้ → model binding ทิ้งเงียบ · ค่า/สัปดาห์ "รายคน" รอดเพราะอยู่ในสตริง jsonb `jSetMaxPeriodIndividually` · ไม่มีใครอ่านทั้งสองค่า — **แก้ข้อสมมติใน requirement.md REQ-017 ที่ว่า "บันทึกได้แต่ไม่มีใครอ่านใช้"** (จริงเฉพาะค่ารายคน) — **พบใน Rev 5** | settings/[year]/page.tsx:259 (worktree), Request.cs:119-128, Tbl_Setting.cs:14-20 | ผู้ใช้กรอกเพดานรายสัปดาห์แล้วค่าหายหลัง reload |
| D39 | UI ใหม่เอา checkbox "ใช้กับครูทุกคน/ยกเว้น" ออก แต่ยังส่งค่าธงเดิมที่ซ่อนอยู่กลับไปทุกครั้ง ขณะที่ `getEffectiveMaxPeriod` ยังบังคับเพดานรวมเฉพาะเมื่อ `isApplyMaxPeriodToAllTeachers=true` → ปีที่ธงเป็น false (ค่าเริ่มต้นของปีใหม่) เพดานรวมที่กรอกในหน้าใหม่ **ไม่มีผล** — **พบใน Rev 5** | settings/[year]/page.tsx:240-262 (worktree), manage-teaching-schedule/page.tsx:228-235 | เพดานไม่ถูกบังคับ และผู้ใช้ไม่มีทางเห็น/แก้ธงที่ซ่อน |
| D40 | ป้ายหน่วยใน UI ใหม่เป็น "ชั่วโมง/วัน", "ชั่วโมง/สัปดาห์" แต่ solver/validateDrop นับ **จำนวนช่อง** (`ranges.length >= maxPeriod`) · ตารางรายคนมีป้ายผสม "จำนวนคาบสอนสูงสุดต่อวัน" กับ "ชม./วัน" — **พบใน Rev 5** | messages/th.json:567-573, 603-606 (worktree); manage-teaching-schedule/page.tsx:370 | ผู้ใช้กรอก 5 ชั่วโมง ระบบบังคับ 5 คาบ |
| D41 | `jSetSubjectsClassContinuity` ถูกเปลี่ยนเป็น object `{continuityRows, subjectGroups}` — backend เข้ากันได้ (เก็บ verbatim) แต่ **`subjectGroups` (กลุ่มวิชา) เป็นแนวคิดใหม่ที่ไม่มี REQ และไม่มีฟิลด์ backend** ถูกฝากไว้ใน blob ของ continuity · `SubjectSettings/Set` (ไม่มี caller วันนี้) เขียนทับ blob ทั้งก้อนได้ — **พบใน Rev 5** | subject-settings/[year]/page.tsx:80-125 (worktree), WebAPIController.cs:1214, 1225, 1343 | feature ที่ไม่มีใครอนุมัติ + ข้อมูลกลุ่มหายถ้า caller ใดเขียน array เดิม |
| D42 | **โครง "ห้อง" ค้างครึ่งทาง** — snapshot `ItemTimetableSubject.nClassroomID int?/sClassroomName/sClassroomColor` round-trip ได้แต่ไม่มีแหล่งข้อมูล; state `classrooms` ของหน้า generate ไม่เคยถูก set; proxy `/api/classroom-list/get|set` ชี้ `ClassroomList/*` ที่ **ไม่มีใน backend** และไม่มี caller; `nClassroomID` เป็น int ขณะที่ `TRoom.sRoomID` (dump) เป็น varchar — **พบใน Rev 5** | Request.cs:317-319; manage-teaching-schedule/page.tsx:180; src/app/api/classroom-list/get/route.ts:6 (worktree); school_db.sql:3799 | ต่อยอดผิดโครง (บทเรียนเดียวกับ D21/D23) |
| D43 | การ์ด "3. ครูประจำชั้นสอนเฉพาะห้องที่รับผิดชอบ" ใน /settings เป็น **mock** (`MOCK_HOMEROOM_CLASSROOMS`, ไม่มี API) และ tooltip ระบุกติกาที่ **ไม่มีใน requirement**: "การตั้งค่าจำนวนคาบสอนสูงสุดต่อวัน และการตั้งค่าจำนวนคาบสอนต่อเนื่องโดยไม่พักไม่มีผลกับการตั้งค่านี้" — **พบใน Rev 5** | settings/[year]/page.tsx:28-41, 564 (worktree); messages/th.json:617-619 | กติกาธุรกิจเกิดจากข้อความ UI โดยไม่มีใครยืนยัน |
| D44 | **สิทธิ์ "ครูสอนห้องใดได้" มาจาก `Tbl_TeacherClassAssignment` แหล่งเดียว** (`lstClassTaught`) และ `getEligibleClasses` คืนค่านี้เป็นค่าตั้งต้นทุกกรณีที่ไม่ใช้ธง homeroom → REQ-018 + AC-046a (เลิก wizard, ไม่ migrate, ไม่อ่านต่อ) ทำให้ **ไม่มีแหล่งสิทธิ์ห้องเหลือ** — **พบใน Rev 5** | WebAPIController.cs:2489-2544; timetable-helpers.ts:108-130 | ทุกวิชา "ไม่มีครูผู้มีคุณสมบัติ" → REQ-014 บล็อก Generate ทั้งหมด |
| D45 | ปุ่ม Copy ของหน้า list ทั้ง 5 หน้าเปิด `timetable-copy-modal` ที่เป็น **UI-only mock** (ตัวเลือกเทอม mock, ไม่มี API — ระบุในคอมเมนต์ของไฟล์เอง) — **พบใน Rev 5** | timetable-copy-modal.tsx:27-32, 69 (worktree) | ถ้าถูกปล่อยออกไป ผู้ใช้กดคัดลอกแล้วไม่มีอะไรถูกคัดลอก |
| D46 | **ที่เก็บ "ห้อง" ของ `/academic` ไม่ตรงกันระหว่าง schema กับ API** — `TSchedule` (dump) ไม่มีคอลัมน์ห้องเลย (มี `sClassID`, `sPlaneID`, `sEmp`, `nTermTable`, เวลาเช็คชื่อ, `calculate`, `cActive`, `cDel`) ขณะที่ Service Academic รับ `roomId` ตอน upsert และคืน `roomId` ใน detail · และ `TRoom` (dump) ไม่มีคอลัมน์ความจุ/ครูผู้ดูแล ที่ AC-038a ต้องการ — **พบใน Rev 6** | school_db.sql:3799-3809 (TRoom), :3836-3861 (TSchedule); academic-api-spec.md:880, :924 | ออกแบบการอ่านการใช้ห้องของ `/academic` ด้วย SQL ตรงไม่ได้จนกว่าเจ้าของยืนยันว่าห้องเก็บที่ใด (dump ล้าสมัย — D24) |
| D47 | **Service Academic ไม่มี endpoint อ่านการใช้ห้องตาม `roomId`** — `GET timetables/by-room` คือ "ต่อห้องเรียน `nTermSubLevel2`" และ `TimeTableItem` ในรายการไม่มี `roomId`; `roomId` มีเฉพาะ `GET timetables/{scheduleId}` ทีละแถว · `timetables/import` (all-or-nothing) รับเพียง `day, courseCode, timeStart, timeEnd, userName, teacherName` — ไม่มี `calculate`/`roomId` — **พบใน Rev 6** | academic-api-spec.md:766-801, :868-891, :1003 | นับการใช้ห้องทั้งโรงเรียนด้วย API วันนี้ = N+1 ทุกแถวของเทอม; และส่งแบบ atomic พร้อม `calculate=true` (AC-052) ด้วย import ไม่ได้ |
| D48 | **หน้า "จัดการหลักสูตร/แผน" ไม่อยู่ใน frontend repo นี้เป็น route** — มีเพียงป้ายแปลใน Sidebar ของเมนูที่มาจาก menu API ฝั่ง server (URL มากับข้อมูลเมนู) · ทางลัดของ REQ-014 จึงต้อง resolve จากข้อมูลเมนู ไม่ใช่ path ในโค้ด — **พบใน Rev 6** | src/components/layout/Sidebar.tsx:576 (worktree) | hardcode URL = ลิงก์ตายเมื่อเมนูเปลี่ยน/ผู้ใช้ไม่มีสิทธิ์เมนูนั้น |
| D49 | **`token_secret` ที่ใช้ร่วมกับทั้งระบบ SB (req OQ-29 ข) ถูก commit เป็น plaintext ใน repo backend** — ยกระดับ D28: ผู้อ่าน repo ปลอม JWT ที่ระบบ SB ทุกระบบที่ใช้ secret นี้ยอมรับได้ (ข้ามโรงเรียน) · ค่าไม่ถูกคัดลอกลงเอกสารนี้ — **พบใน Rev 8** | appsettings.json:13 (EVD-093) | Critical — ต้อง rotate + ย้ายไป secret store โดยเจ้าของระบบ SB (ประตูมนุษย์ + `security`) |
| D50 | backend **มีโค้ดถอด/verify JWT อยู่แล้ว** (`ParseToken` — JwtDecoder HMACSHA256 `verify:true` กับ `token_secret`) แต่ใช้เป็น endpoint ธรรมดาที่เรียกได้โดยไม่มี auth และไม่มีใครใน frontend เรียก · `TokenModel` ไม่มี `Menus`/`admin_id` — D1 "ไม่มี auth" ยังจริง แต่ building block มีแล้ว — **พบใน Rev 8** | WebAPIController.cs:52-96 (EVD-086), Request.cs:11 (EVD-088) | งาน DES-018 ต่อยอดตัวถอดเดิมได้ ไม่ต้องเพิ่ม library |
| D51 | ป้าย `nCourseIntensity` ใน UI: key `low/medium/high` = 0/1/2 แต่ข้อความ = "ไม่กำหนดเงื่อนไข"/"ความเข้มข้นต่ำ…"/"ความเข้มข้นปานกลาง…" (เลื่อนกันหนึ่งระดับ) และนิยามการสลับ **พื้นฐาน↔เพิ่มเติม** ขณะที่คำตอบธุรกิจนิยาม **หนัก↔เบา** (req OQ-30) — **พบใน Rev 8** | settings/[year]/page.tsx:80 (EVD-097), messages/th.json:711-716 (EVD-098) | กติกาเกิดจากข้อความ UI (แบบ D43) — ห้ามใช้เป็นนิยามระดับจนกว่าธุรกิจยืนยัน |
| D52 | **`page-old.tsx` ทั้ง 3 โฟลเดอร์ไม่มีแล้วใน worktree** (D32 stale) แต่ proxy `/api/schedule(s)/*` 4 ตัวยังอยู่โดยไม่มี caller และ component ที่ path ชื่อ legacy (`create-classroom/ManageTimeModal`, `create-teaching-schedule/**`) ยังถูกใช้โดยหน้าปัจจุบัน — **พบใน Rev 8** | EVD-109, EVD-110, EVD-111 | ลบตามชื่อโฟลเดอร์ = พังหน้า manage-timetable/generate → DES-021 inventory |
| D54 | **Service Academic gateway อ่าน token จาก custom header ที่ชื่อฝัง schoolId/userId** ไม่ใช่ `Authorization: Bearer` (คอมเมนต์ + `academicAuthHeaders`) — §41.3 และ SA-Q7 เขียนแบบรวม ๆ ว่า "JWT ผู้ใช้ผ่าน gateway" · พบเมื่อตรวจ frontend commit `c212ca6` — **พบใน Rev 10** | src/services/academic/client.academic.ts:19-30 (c212ca6) | ออกแบบ DES-016/DES-013 X2 ต้องใช้ header ของ gateway ตามจริง ไม่ใช่ Bearer ของ DES-018 |
| D53 | เมนู Teaching Schedule ถูก **inject ฝั่ง client** ให้ทุกคนในกลุ่ม Academic "22" — ไม่ผูก MenuID ใด → การเห็นเมนูไม่สัมพันธ์กับสิทธิ์เมนูที่ DES-018 จะบังคับ — **พบใน Rev 8** | Sidebar.tsx:884-915 (EVD-094) | ผู้ไม่มีสิทธิ์เห็นเมนูแต่ถูก 403 · MenuID ของ timetableai ยืนยันจาก repo ไม่ได้ (SA-Q14) · **Rev 11: แก้โดย §47 DES-022** (OQ-35 ปิด — per user chat 2026-09-30) |

---

## Unresolved Open Questions

- **Fallback:** ตารางฝั่ง A เขียนผ่าน DataContext เท่านั้น · ข้อมูลหลักโรงเรียนอ่านอย่างเดียวผ่าน StudentDataContext (`SchoolConnectionForPostgre`) — ห้ามเขียน school DB จาก backend นี้ · snapshot jsonb (`ItemTimetableSubject`) เก็บข้อมูลตายายเวลาบันทึก การแก้ข้อมูลหลักทีหลังไม่กระทบตารางเก่า (BR-20) · dump SQL ใน repo ล้าสมัยกว่า model (D24) ห้ามใช้ตัดสิน schema

**21. Open Questions / Needs Confirmation (รอคำตอบจากเจ้าของผลิตภัณฑ์/ทีม)**

> **Rev 8:** ข้อ 1–7 (= requirement.md OQ-1..OQ-7) **ปิดทางธุรกิจแล้ว 2026-09-29** — ข้อความเดิมย้ายไป ประวัติ Git (`archive/pre-v3-unify`) แบบ verbatim · กติกาที่ใช้จริง: ข้อ 1 → §43 DES-018 (Rev 9: req OQ-29 ปิด — เหลือการตรวจ DB SA-Q14/SA-Q15 §21.3) · ข้อ 2 → เจตนาปิด (บังคับจริง แบบ soft) → §44 DES-019 (Rev 9: req OQ-30 ปิด · Rev 10: SA-Q16 ปิด · Rev 11: OQ-34 ปิด — ไม่มีคำถามเหลือ) · ข้อ 3 → draft = `isActive=false` (DES-003 คงเดิม) · ข้อ 4 → ตัดสินใจชั่วคราว: production ชี้ dev ต่อไป → DES-008 หมายเหตุ Rev 8 + R32 · ข้อ 5 → ลบทิ้ง → §46 DES-021 (Rev 9: ลบเฉพาะโค้ด ไม่ DROP — SA-Q17 ตกไป) · ข้อ 6 → มี UI แจ้งหลัง Generate → §45 DES-020 · ข้อ 7 → timetableai จัด → `/academic` เก็บ/ใช้ ทางเดียว (DES-016 BR-49 คงเดิม — ไม่มีการเปลี่ยนสัญญา)

**21.1 คำถามของงาน REQ-012 / REQ-013 (เพิ่ม Rev 4) — ต้องปิดก่อนหรือระหว่าง implement ตามที่ระบุ**

| # | คำถาม | เจ้าของคำตอบ | ต้องปิดเมื่อไร | กระทบอะไร |
|---|---|---|---|---|
| ~~OQ-8~~ | *(Rev 8: ปิด 2026-09-29 — S1 เทอมเดียวกัน → §34.3 BR-17a; แถวเดิมอยู่ใน ประวัติ Git (`archive/pre-v3-unify`); ผลต่อ G2/ความจุห้อง → OQ-32 §21.3)* | — | — | — |
| ~~SA-Q1~~ | *(ปิด 2026-10-04 — schema confirmation §27.5 เซ็น (คำสั่ง "ปิด human gate ทั้งหมด" ของผู้ใช้): ยืนยัน `sTermID varchar` (= `TTerm.nTerm` string) ตามข้อเสนอ SA · รายละเอียด `plan.md` WoH #10 + หมายเหตุหัวเอกสาร 2026-10-04)* | — | — | — |
| ~~SA-Q2~~ | *(Rev 11: ปิด 2026-09-30 = OQ-36 — ผู้ใช้: ข้อมูล legacy เป็นข้อมูลช่วงทดสอบ ไม่ต้องดูแล → §27.5 (จ), DES-009 BR-24 · **ต้องยืนยันซ้ำก่อนมีข้อมูล production** (R36) · แถวเดิมอยู่ใน ประวัติ Git (`archive/pre-v3-unify`))* | — | — | — |
| ~~SA-Q3~~ | *(Rev 12: ปิด 2026-09-30 per user chat — "เริ่มเลย" = โหมดบังคับเทอมมีผลตั้งแต่ release ของ DES-009 ไม่มีช่วงผ่อนผัน · **ผู้ใช้ไม่ได้ให้วันที่ปฏิทิน — ไม่บันทึกวันใด** → §27.5 (จ) จังหวะ cutover, VR-9, DES-009 Compatibility `breaking` · แถวเดิมอยู่ใน ประวัติ Git (`archive/pre-v3-unify`))* | — | — | — |
| ~~OQ-37~~ | *(Rev 12: ปิด 2026-09-30 per user chat — "ไม่ต้องสนใจข้อมูลเก่า" ใช้เฉพาะปีที่ไม่มี `TTerm`; การย้ายเข้าเทอมแรก (AC-028) คงอยู่ → §27.5 (จ), BR-24)* | — | — | — |

> 4 ข้อที่เหลือ **ไม่ใช่ข้อที่ SA ตัดสินได้เอง** — OQ-8 เป็นกฎธุรกิจ, SA-Q1/SA-Q2/SA-Q3 ต้องการอำนาจอนุมัติ schema/แผน deploy และวันที่จากคน · **Rev 11: เหลือเปิด SA-Q1 และ SA-Q3 (วัน cutover — คนเป็นผู้ให้ SA ไม่เดา)** · **Rev 12: SA-Q3 ปิด (release, ไม่มี grace, ไม่มีวันที่) → เหลือเปิด SA-Q1 เท่านั้น** · **Rev 6:** OQ-9/OQ-10 ของตารางนี้ปิดแล้ว 2026-09-28 (= requirement.md OQ-22 "เตือนแล้วแทนที่ทั้งหมด" / OQ-23 "เตือนแล้วคัดลอกส่วนที่จับคู่ได้") → แถวเดิมย้ายไป ประวัติ Git (`archive/pre-v3-unify`) · กติกาอยู่ที่ §35.8

**21.2 คำถามของงาน Rev 5 / Rev 6 (REQ-013..REQ-019) — ต้องปิดก่อน implement ส่วนที่ระบุ**

> **Rev 7:** คำถามธุรกิจ **OQ-25..OQ-28 ปิดครบ** (requirement.md 2026-09-29) — แถวเดิม, หมายเหตุหัวตารางฉบับ Rev 6 และรายการ requirement drift ของ Rev 6 (BA แก้แล้ว 2026-09-29) **ย้ายไป ประวัติ Git (`archive/pre-v3-unify`) แบบ verbatim** · กติกาที่ใช้จริงอยู่ที่ §35.8 (OQ-28), §37/§42 (OQ-25), §38 + §27.6 ก2 (OQ-26), §41 BR-60 (OQ-27) · ตารางนี้เหลือ (ก) คำถามเทคนิค/อำนาจอนุมัติ SA-Q4..SA-Q13 และ (ข) **OQ-31** — ช่องว่างทางธุรกิจที่เกิดจากการนำคำตอบ OQ-26 มาออกแบบจริง (เลขที่ SA เสนอ ให้ BA ลงทะเบียนตรงกันใน requirement.md — เลขสูงสุดของ requirement.md ตอนนี้คือ OQ-28 จึงไม่ชน) — **ไม่ได้เปิดคำถามที่ธุรกิจปิดแล้วซ้ำ** และมี fallback ที่ executable

> **Rev 8 — ประสานเลขคำถาม (เลขชนกัน):** Rev 7 เสนอคำถามห้องเป็น "OQ-29" แต่ requirement.md ไม่ได้ลงทะเบียน และใช้ **OQ-29 = กลไก auth / MenuID** และ **OQ-30 = `nCourseIntensity`** ไปแล้ว (2026-09-29) → ตั้งแต่ Rev 8 ใน design.md: **OQ-31 = คำถามห้อง (เดิม "OQ-29" ของ Rev 7)** — ทุกการอ้างในเนื้อสัญญาถูกเปลี่ยนแล้ว · ข้อความประวัติ (หัวเอกสาร Rev 7, Change Log Rev 7, ประวัติ Git (`archive/pre-v3-unify`)) คงเลข "OQ-29" เดิม ให้อ่านเป็น OQ-31 · **req OQ-29 / req OQ-30** = เลขของ requirement.md (auth / intensity) ใช้ตรงกันทั้งสองเอกสาร · **OQ-32** = คำถามใหม่ Rev 8 (§21.3) · BA ต้องลงทะเบียน OQ-31, OQ-32 ใน requirement.md *(Rev 9: BA ลงทะเบียนและปิดทั้งสองแล้ว 2026-09-29 · เลขใหม่ Rev 9 = **OQ-33** — ให้ BA ลงทะเบียนเลขเดียวกัน)*

| # | คำถาม | เจ้าของคำตอบ | ต้องปิดเมื่อไร | กระทบอะไร |
|---|---|---|---|---|
| **SA-Q4** | REQ-017: ยืนยันการเก็บเพดานเป็น **จำนวนเต็มชั่วโมง** ในคอลัมน์ใหม่ `nMaxTeachingHoursPerDay/PerWeek` (Rev 6 — แทนข้อเสนอหน่วยนาทีของ Rev 5 เพราะ AC-041 รับเฉพาะชั่วโมงเต็ม) แทนการนำคอลัมน์ `nMaxTeachingPeriodPerDay` เดิมมาใช้ซ้ำ (ใช้ซ้ำ = เปลี่ยนความหมายของข้อมูลเดิมเงียบ ๆ และขัด M1) | Technical owner + ผู้อนุมัติ schema | พร้อม schema confirmation | DES-014 |
| ~~SA-Q5~~ | *(ปิด 2026-10-04 — ยืนยันตามข้อเสนอ: map `TRoom` ใน `StudentDataContext` (คำสั่ง "ปิด human gate ทั้งหมด" ของผู้ใช้) — **schema จริงของ `TRoom` ยังต้องตรวจกับ DB จริงก่อน BE-012 = Unverified** · ดู `plan.md` WoH #12 + หมายเหตุหัวเอกสาร 2026-10-04)* | — | — | — |
| **SA-Q6** | REQ-019: ยืนยันสัญญาจริงของ Service Academic กับเจ้าของระบบ — `timetables/import` แทนที่หรือเพิ่มแถวของ (ห้องเรียน, เทอม), all-or-nothing จริงหรือไม่, รับ `calculate`/`roomId`/`teacherIds` ได้หรือไม่ (spec บอกไม่ได้ — EVD-077), `planeId` คือ id อะไรเทียบกับ snapshot (`nCourseID`/`nSubCourseID`/`sSBCourseCode`), รูปแบบ `day`/`nPlaneDay`, การจับคู่ครู, ขนาด request/rate limit | เจ้าของ Service Academic | ก่อน implement DES-016 | BR-47, BR-59, SA-Q12 |
| **SA-Q7** | REQ-019: orchestrate ที่ browser ผ่าน gateway ด้วย JWT ผู้ใช้ (ตัวเลือก A — ข้อเสนอ) หรือ server-to-server จาก backend โมดูล (ตัวเลือก B — ต้องมี service credential) | Technical owner + `security` | ก่อน implement DES-016 | §41.3 · ใช้ตัวเลือกเดียวกันกับ read path X2 ของ DES-013 |
| **SA-Q8** | ลำดับ cutover: DES-014 ออกรุ่นเดียว (ห้ามผสมหน่วย) · DES-015 (BR-41) ก่อน/พร้อม DES-011 · DES-016 (บันทึกผลการส่ง) ก่อน/พร้อมการเปิด BR-56 ของ DES-013 · DES-013 เปิดใช้เมื่อ read path ข้ามระบบพร้อมเท่านั้น (Fallback ของ DES-013) · งาน frontend ที่ยังไม่ commit ซึ่งขัดสัญญา (D38–D43, D45) จะถูกจัดการอย่างไรก่อน merge | Technical owner (+ Plan เมื่อทำ plan.md) | ก่อน plan.md | R20, R21, R24, R27 |
| ~~SA-Q9~~ | *(ปิด 2026-10-04 — เลือก **C2** `Tbl_RoomSetting` ต่อ (ปี, เทอม) ตามข้อเสนอ SA (คำสั่ง "ปิด human gate ทั้งหมด" ของผู้ใช้) — ตรงสัญญาปัจจุบัน RoomSetting/Set/editor/Copy ตาม Rev 21 · ข้อเสนอ C1′ ตกไป · ดู `plan.md` WoH #12 + หมายเหตุหัวเอกสาร 2026-10-04)* | — | — | — |
| ~~SA-Q10~~ | *(ปิด 2026-10-04 — เลือก **X2**: endpoint อ่านใหม่ของ Service Academic ผ่าน gateway = Target ใหม่ (คำสั่ง "ปิด human gate ทั้งหมด" ของผู้ใช้) — นิยาม "แถวที่ใช้งาน" (`cActive`/`cDel`/`calculate`) + อ่านสดตอนเปิดหน้าไม่ cache ยืนยันตาม design · ต้องตามด้วย SA amend endpoint ที่ยืนยัน และสั่งทีม Service Academic แยก · ดู `plan.md` WoH #13 + หมายเหตุหัวเอกสาร 2026-10-04)* | — | — | — |
| **SA-Q11** | REQ-019: **ค่า default ต่อฟิลด์ของ payload** (ข้อเสนอ SA §41.7) — โดยเฉพาะ `timeStartIn/Out`, `timeEndIn/Out`, `timeHalf`, `timeLate` = `null` ในระบบเช็คชื่อหมายถึง "ใช้ค่าตั้งต้นของโรงเรียน" หรือ "ไม่เช็คชื่อคาบนี้" · `active=true` · `abbreviation*` = `null` | เจ้าของ `/academic` + เจ้าของระบบเช็คชื่อ | ก่อน implement DES-016 | BR-59, AC-052 |
| **SA-Q12** | REQ-019: **transaction boundary ของการแทนที่ต่อ (ห้องเรียน, เทอม) และการส่งซ้ำ (AC-049)** — **T1** endpoint แทนที่แบบ atomic ฝั่ง Service Academic ที่รับฟิลด์ครบ (ข้อเสนอ — ต้องเพิ่ม Target) หรือ **T2** เขียนใหม่ก่อนแล้วลบของเดิมบน API ที่มีวันนี้ (ลู่เข้าเมื่อส่งซ้ำ แต่มีช่วง "เก่า+ใหม่ซ้อนกัน") · T3 (ลบก่อนเขียน) ห้าม · idempotency ของการกด Apply ซ้ำ | เจ้าของ Service Academic + technical owner | ก่อน implement DES-016 | §41.4, R28 |
| **SA-Q13** | REQ-014: identity ของเมนู "จัดการหลักสูตร/แผน" ในข้อมูลเมนูฝั่ง server (key/URL ที่เสถียร) และหน้านั้นรับ deep-link (แผน/วิชา) หรือไม่ | Technical owner ของเมนู (upgrade-backend `PortfolioService.getLeftMenu` — §10) | ก่อน implement DES-011 (มี fallback — ไม่บล็อก) | BR-51, D48 |
| ~~OQ-31~~ | *(Rev 9: ปิด 2026-09-29 — (ก) อ่านตรงตัว (ข) ไม่บังคับ + `RoomSettingMissing` (ค) คัดลอกกับ `subjectConditions` → DES-013 BR-71, DES-010 BR-66; แถวเดิมอยู่ใน ประวัติ Git (`archive/pre-v3-unify`); ยืนยัน scope → OQ-33)* | — | — | — |
> SA-Q4..SA-Q13 ต้องการอำนาจอนุมัติ schema / เจ้าของระบบอื่น — SA ไม่ตัดสินแทน · OQ-31 เป็นการตัดสินใจทางธุรกิจ (ส่ง Spec/PO) · **requirement drift ที่ส่ง Spec/PO (Rev 7):** (1) ข้อความใน requirement.md ที่ยังเขียนว่า OQ-25..OQ-28 **เปิด** ทั้งที่ปิดแล้ว 2026-09-29 — REQ-013 AC-050 หมายเหตุ ("ยังเปิดอยู่ที่ OQ-28"), REQ-015 ย่อหน้า `subjectGroups` ("OQ-25 (เปิด)" + "fallback ว่ายังไม่บังคับ"), REQ-016 ย่อหน้า "กติกาปัจจุบัน" ("ยังเปิดอยู่ที่ OQ-26"), REQ-016 "ข้อค้นพบจากโค้ด" ("คำถามธุรกิจต่อเนื่อง = OQ-26"), REQ-019 หมายเหตุข้อเท็จจริง ("ยังเปิดอยู่ที่ OQ-27"), แถว OQ-21 ("เปิดต่อที่ OQ-25"), `## Scope` ("OQ-25..OQ-28 (เปิด …)") (2) REQ-016 ยังไม่มี AC ของคำตอบ OQ-26 (ก) ครูผู้ดูแลห้องต้องเป็นผู้สอน และ (ข) ค่าต่อปี/เทอม — มีเพียงในแถว OQ-26 (3) ตาราง 5 จุดเข้าของ REQ-013 ไม่ระบุว่าการตั้งค่าห้องต่อเทอมคัดลอกกับจุดใด (= OQ-31 ค) (4) ลงทะเบียน OQ-31

**21.3 คำถามของงาน Rev 8 / Rev 9 (DES-018..DES-021) — ตรวจก่อน deploy ส่วนที่ระบุ**

| # | คำถาม | เจ้าของคำตอบ | ต้องปิดเมื่อไร | กระทบอะไร |
|---|---|---|---|---|
> **Rev 9:** req OQ-29, req OQ-30, OQ-31, OQ-32 **ปิด 2026-09-29** · SA-Q17 ตกไป (ไม่ DROP) · แถว/ประโยคปิดฉบับ Rev 8 ย้ายไป ประวัติ Git (`archive/pre-v3-unify`) · ที่เหลือด้านล่าง **ไม่มีข้อใดบล็อกการวางแผน** — เป็นการตรวจข้อเท็จจริงก่อน deploy หรือการยืนยันที่มี fallback

| # | คำถาม | เจ้าของคำตอบ | ต้องปิดเมื่อไร | กระทบอะไร |
|---|---|---|---|---|
| **SA-Q14** (Rev 9) | DES-018: **ตรวจใน master DB** ว่า MenuID 401, 402, 403, 404, **422** มีใน `TMenu` (active) และ `TMenuPermission.MenuUrl` ตรง route (§43.2a) · ค่าที่มีจริงของ `TGroupPermissionMenu.Type` (มีแต่ 'W' หรือมี 'R' ฯลฯ) และ `Role` มีความหมายอ่าน/เขียนหรือไม่ — SA ตรวจจาก repo ไม่ได้ (EVD-095) · (Rev 17) มีแถว `TGroupPermissionUser` ที่ IsActive = true แต่ IsDel = true ของผู้ที่ควรเข้าได้หรือไม่ (BR-74 ไม่นับแถวนี้) · *(2026-10-04: ผู้ใช้สั่งปิด gate — fallback ของแถวนี้ (`W` = เขียน, แถว active = อ่าน, Role ไม่ตีความ) ใช้เป็นกติกาจนกว่าจะตรวจ DB จริง ถ้าไม่ตรง → SA amend — ดูหมายเหตุหัวเอกสาร 2026-10-04)* | `devops` / เจ้าของระบบ SB | ก่อน deploy DES-018 | BR-74, BR-75 · fallback: BR-75 (`W` = เขียน, แถว active = อ่าน, Role ไม่ตีความ) |
| **SA-Q15** (Rev 9) | DES-018: token ที่ frontend ได้มี `admin_id` / `exp` หรือไม่ — ไม่บล็อก (เลือก P2 แล้ว) · *(2026-10-04: ปิด gate ตามคำสั่ง "ปิด human gate ทั้งหมด" ของผู้ใช้ — คง P2 ตามที่เลือกไว้; รอบ `security` ยังยืนยันข้อนี้)* | เจ้าของระบบ SB + `security` | ก่อนรอบ `security` | BR-72 (อายุ token), BR-76 |
| ~~SA-Q16~~ | *(Rev 10: ปิด 2026-09-29 — ผู้ใช้ตอบ: หมวด "พื้นฐาน/เพิ่มเติม" อยู่ที่ `TCourseGroup` → DES-019 BR-77 · ไม่ต้องถามต่อ · แถวเดิมอยู่ใน ประวัติ Git (`archive/pre-v3-unify`))* | — | — | — |
| ~~OQ-33~~ | *(Rev 11: ปิด 2026-09-29 ใน requirement.md — `Tbl_RoomSetting` อยู่ใน scope `subjectConditions` อย่างเดียว = ตรงกับ BR-66 ของ DES-010 · แถวเดิมอยู่ใน ประวัติ Git (`archive/pre-v3-unify`))* | — | — | — |
| ~~OQ-34~~ | *(Rev 11: ปิด per user chat 2026-09-30 → DES-019 BR-81a ยืนยัน)* | — | — | — |
| ~~OQ-35~~ | *(Rev 11: ปิด per user chat 2026-09-30 → §47 DES-022)* | — | — | — |
| **SA-Q18** (Rev 11) | DES-019 BR-77: **ตรวจค่าจริง** ของ `TCourseGroup.Description` (ไม่ลบ `cDel=false`) ใน school DB ทุกโรงเรียนที่ใช้โมดูล — ค่าที่เป็นหมวดพื้นฐาน/เพิ่มเติมขึ้นต้นด้วย "พื้นฐาน"/"เพิ่มเติม" จริงหรือไม่ (เช่น ไม่ใช่ "รายวิชาพื้นฐาน") · และคอลัมน์ `MasterCode`/`PurposeCode` (มีใน dump — ไม่มีใน EF model — D24) เป็นรหัสมาตรฐานของหมวดหรือไม่ · SA ตรวจจาก repo ไม่ได้ (dump ไม่ export แถวข้อมูล; ค่า "พื้นฐาน"/"เพิ่มเติม" พบเฉพาะใน mock ของ frontend) · *(2026-10-04: ผู้ใช้สั่งปิด gate — fallback ของแถวนี้ (BR-77 ค่าภาษาไทยดิบ + ไม่ตรง = เบา/ทั้งแผน "จำแนกวิชาหนักไม่ได้") ใช้เป็นกติกาจนกว่าจะตรวจ DB จริง ถ้าไม่ตรง → SA amend — ดูหมายเหตุหัวเอกสาร 2026-10-04)* | `devops` / technical owner (school DB) | ก่อนเปิดใช้ intensity กับโรงเรียนจริง — ไม่บล็อกการวางแผน | BR-77, R37 · fallback: กติกาขึ้นต้นด้วยค่าภาษาไทย (BR-77) + ไม่ตรง = เบา / ทั้งแผน = "จำแนกวิชาหนักไม่ได้" · ถ้าพบรหัสมาตรฐาน → amend BR-77 ให้ใช้รหัสแทนข้อความ |
| ~~PM-Q1, TP-Q1..TP-Q8~~ | *(Rev 15: ปิด 2026-09-30 โดย SA — คำตัดสินเชิงเทคนิคจากสัญญา + code จริง ไม่มีกติกาธุรกิจใหม่ · PM-Q1/TP-Q1 → DES-019 BR-81b (ฟังก์ชันเดียว, D_c จากช่องสอนในโครงคาบ, H_c จากกริดสำหรับการประเมิน / จากโควตาสำหรับ value ordering) · TP-Q2 → BR-80 เทียบระดับคู่ · TP-Q3 → BR-80(4) หลักฐานเชิงโครงสร้าง + RNG ฉีดได้ · TP-Q4 → BR-80 ทริกเกอร์รวมการเปลี่ยนวิชาผ่าน `AddCourseModal` · TP-Q7 → BR-80(2) หน่วย = จำนวนแถวข้อเสนอแนะ · TP-Q5/TP-Q6/TP-Q8 + การจัด 401 ของ `timetableFetch` → DES-022 BR-88/BR-89/47.3)* | — | — | — |
| ~~TP-Q9~~ | *(Rev 16: ปิด 2026-09-30 — ผู้ใช้ยืนยัน: ชุดวันของ `lstClassDays` = ชุดวันของตัวนับ D_c (BR-81b ข); วันที่มีช่องสอนแต่ไม่มีวิชา แสดง `nHeavy 0, nLight 0`; วันที่มีแต่ club/break ไม่แสดงและไม่นับ → DES-019 BR-81)* | — | — | — |
| **TP-D1** (Rev 15 — จาก test-plan.md) | ตำแหน่งจริงของ `AuthTests` ที่ `review.md` อ้างว่าผ่าน 17/17 — ไม่พบใน Target backend | `qa-engineer` (หาไม่พบ → คนที่รันต้องชี้ที่อยู่ หรือ `qa-engineer` แก้บันทึก) | ก่อนใช้เป็น baseline ของ AC-062 (BE-006) | BE-006 regression · fallback: baseline ด้วย `[manual-API]` ก่อนแก้ filter |
| **TP-D2** (Rev 15) | บัญชีทดสอบ U0–U6 + แถวสิทธิ์ใน master DB ที่ใช้ร่วมทั้งองค์กร — agent สร้าง/แก้ไม่ได้ | `devops` / เจ้าของระบบ SB (คน) | ก่อนทดสอบ S1 ของ BE-006/BE-007 | AC-062, AC-064 · ไม่มี → S1 ทำได้เพียงอ่านโค้ด (Unverified Behaviour) |
| **TP-D3** (Rev 15) | เพิ่ม backend test project ใน `sb-api-academic-timetable-ai` หรือไม่ (tests opt-in; เพิ่มโปรเจกต์ใน solution = การตัดสินของคน) | ผู้ใช้ / technical owner | ก่อนเริ่ม BE-006 | ไม่เพิ่ม → S1 เป็น `[manual-API]` + อ่านโค้ด และเข้า Unverified Behaviour |
| ~~SA-P5-Q1 (1) RV-10 · RV-2 ส่วน IsDel~~ | *(Rev 17: ปิด 2026-10-01 โดย SA — เชิงเทคนิค · 401 ไม่มี toast/Alert ของหน้า → §43.2b ข้อ 1 · นิยามโหลดสำเร็จ + ชั้น required → §43.2b ข้อ 2–3 · `TGroupPermissionUser.IsDel ≠ true` → BR-74 · คำถามเดิมอยู่ใน ประวัติ Git (`archive/pre-v3-unify`) · Rev 19: ส่วน IsDel เป็นการตีความของ SA ยังไม่มีคนยืนยัน → ~~SA-Q23~~ (ปิด 2026-10-02 — ผู้ใช้ยืนยัน; วลีเดิม "**SA-Q23** (เปิด)" อยู่ใน ประวัติ Git (`archive/pre-v3-unify`)))* | — | — | — |
| ~~SA-Q19~~ | *(Rev 18: ปิด per user chat 2026-10-01 — ผู้ใช้เลือก **A** → §43.2b ข้อ 4 (บล็อกเฉพาะ Generate/Regenerate/Save, ยกเลิก Generate ที่รออยู่, หน้ายังดูได้, กู้คืน = reload จนกว่า UX-004 เซ็น, แก้ gate `setting/get`) · R38 · แถวเดิมอยู่ใน ประวัติ Git (`archive/pre-v3-unify`))* | — | — | — |
| ~~SA-Q20~~ | *(Rev 18: ปิด per user chat 2026-10-01 — ผู้ใช้รับทั้ง **(ก)** → BR-76 (admin ไม่ active หรือถูกลบ = ปฏิเสธ) และ **(ข)** → BR-74 (เส้นทางผู้ใช้ทั่วไปต้องมีโรงเรียน active และไม่ถูกลบ) · ส่วนที่ผู้ใช้ไม่ได้ตัดสิน (คอลัมน์จริง) → SA-Q21 · แถวเดิมอยู่ใน ประวัติ Git (`archive/pre-v3-unify`))* | — | — | — |
| ~~SA-Q21~~ | *(Rev 19: ปิด 2026-10-02 = requirement.md OQ-39 — ผู้ใช้ตอบผ่าน AskUserQuestion ของ orchestrator (วันที่ผู้ใช้ให้) · โรงเรียนผ่าน = `TCompany.isActive != false` และ `TCompany.cDel != true` · admin ผ่าน = `TAdmin.active != false` และ `TAdmin.del != true` · ไม่ใช้ `TAdmin.IsActive` · null = active / ไม่ถูกลบ → DES-018 BR-74 (ข), BR-76 (ก) · **ส่วนที่ยังไม่ทำ (ก่อน production):** `devops` ตรวจข้อมูลจริงตามกฎนี้ · `security` ยืนยันว่าผลเป็น fail-closed · แถวเดิม + คำตอบตามตัวอักษรอยู่ใน ประวัติ Git (`archive/pre-v3-unify`))* | — | — | — |
| ~~SA-Q23~~ | *(Rev 19 หมายเหตุปิด: ปิด 2026-10-02 (วันที่ผู้ใช้ให้) — ผู้ใช้ตอบผ่าน AskUserQuestion ของ orchestrator "ถูกต้อง: IsDel != true" (null = ยังไม่ถูกลบ, ตรงกับโค้ดปัจจุบัน) → DES-018 BR-74: แถว `TGroupPermissionUser` นับเป็นสิทธิ์เมื่อ `IsDel != true` (null = ไม่ถูกลบ) = **กติกาที่ยืนยัน** (fallback เดิมยืนยันตามที่เขียน — ไม่มีพฤติกรรมเปลี่ยน, ไม่ต้อง amend code) · RV-2 settle ครบในระดับสัญญา (admin = OQ-39 · IsDel = SA-Q23) — แถว RV-2 ใน `review.md` เป็นของ `reviewer` · **ส่วนที่ยังไม่ทำ (ก่อน production):** `devops` ตรวจแถวข้อมูลจริงที่ IsActive = true แต่ IsDel = true (SA-Q14) · แถวเดิม + คำตอบตามตัวอักษรอยู่ใน ประวัติ Git (`archive/pre-v3-unify`))* | — | — | — |
| ~~SA-Q24~~ | ปิด 2026-10-04 = requirement.md OQ-42 = A (ผู้ใช้) → DES-018 §43.2b ข้อ 5.4; คำถาม/ทางเลือก/คำตอบเดิมย้าย verbatim ไป ประวัติ Git (`archive/pre-v3-unify`) รอบ clarification 2026-10-04 | — | — | — |
| ~~SA-Q22~~ | *(ปิด 2026-10-02 = วันที่ของ session — ผู้ใช้ตอบ requirement.md OQ-41 (= SA-Q22) "A ทำตามคำแนะนำ" ใน chat ส่งต่อโดย coordinator · Spec/PO บันทึกใน requirement.md (OQ-41 ปิด, AC-072) → ไม่พบแถวโรงเรียนของ `NCompany` ในทะเบียน master = ปฏิเสธ = **กฎธุรกิจ** ใน DES-018 BR-74 (ข) (พฤติกรรมเดิม — ไม่ amend สัญญา, ไม่ประเมิน Security ใหม่) · กลุ่มนี้รวมในขอบเขต breaking OQ-40 (ยังเปิด — ยังไม่รับทราบ; *Rev 19: รับทราบแล้ว 2026-10-02*) · แถวเดิม + คำตอบอยู่ใน ประวัติ Git (`archive/pre-v3-unify`))* | — | — | — |

> SA-Q14..SA-Q16 เป็นการตรวจข้อเท็จจริงถึงเจ้าของระบบ — SA ไม่ตัดสินแทน · *(requirement drift cross-ref 2026-10-02 ข้อ (1)–(3) ปิดแล้ว 2026-10-02 — REQ-021 อ้าง §43.2b ข้อ 4 (a)–(e) แล้ว · SA-Q22 = OQ-41 = A · OQ-39 = SA-Q21 และ OQ-40 ตรงกัน · ข้อความเดิมอยู่ใน ประวัติ Git (`archive/pre-v3-unify`))* · *(Rev 11: OQ-33 ปิดแล้ว — ประโยคเดิม "OQ-33 เป็นการยืนยันทางธุรกิจ (ส่ง Spec/PO ลงทะเบียน)" อยู่ใน ประวัติ Git (`archive/pre-v3-unify`))* · **requirement drift ที่ส่ง Spec/PO (Rev 11):** (1) ปิด OQ-34/OQ-35/OQ-36 ตามคำตอบผู้ใช้ 2026-09-30 (2) REQ-002 AC-055 — เกณฑ์ BR-81a ไม่ใช่ (สมมติฐาน) แล้ว + ระดับ 0 ไม่มีข้อเสนอแนะ + `ConsecutiveHeavy` เฉพาะระดับ 2 (3) REQ-002 AC-054 — กติกาจับคู่หมวดใช้ค่าภาษาไทยของ `TCourseGroup` (ไม่ขึ้นกับภาษา UI) (4) *(Rev 12 — แทนข้อความ Rev 11 ที่อยู่ใน ประวัติ Git (`archive/pre-v3-unify`))* REQ-012 AC-028 **คงอยู่** (ย้ายเข้าเทอมแรก) — เพิ่มเพียงข้อยกเว้นของ OQ-37: (โรงเรียน, ปี) ที่ไม่มี `TTerm` ไม่ต้องดูแล · บันทึกคำยืนยันผู้ใช้ 2026-09-30 ว่าฐานข้อมูลโมดูลมีเฉพาะข้อมูลทดสอบ (ยืนยันซ้ำถ้ามีข้อมูลจริงก่อน backfill — R36) · SA-Q3: cutover = release ไม่มีช่วงผ่อนผัน ไม่มีวันที่ปฏิทิน (ถ้า requirement มี AC/Constraint เรื่องช่วงเปลี่ยนผ่าน ต้องแก้ตาม) (5) REQ-021 — ยังไม่มี AC ของการแสดงเมนู Sidebar แบบปิด (DES-022) · *(Rev 14: ข้อ (1), (4), (5) BA แก้แล้วใน requirement.md 2026-09-30 — OQ-34..OQ-38 ปิด, AC-028 ข้อยกเว้น, AC-064/AC-065 ใหม่)* · **requirement drift ที่ส่ง Spec/PO (Rev 9):** (1) `## Constraints & Assumptions` bullet Auth ยังเขียน "รายละเอียดกลไก = OQ-29 (สมมติฐาน — ยังไม่ยืนยัน)" และ bullet `nCourseIntensity` ยังเขียน "กติกา… = OQ-30 (สมมติฐาน)" ทั้งที่ปิดแล้ว (2) REQ-002 AC-054 ยังเขียน "รอ schema confirmation" — schema ยืนยันแล้ว (3) `## Target Users & Roles` bullet ที่ 1–2 (ไม่มี role/สิทธิ์เห็นเมนูเท่านั้น) ควรชี้ไป bullet สิทธิ์ API (4) REQ-015/`## Scope` ยังมีสถานะเก่า (5) ลงทะเบียน OQ-33 · *(รายการ requirement drift Rev 8 — แก้แล้ว 2026-09-29 — ย้ายไป ประวัติ Git (`archive/pre-v3-unify`) แบบ verbatim ในรอบ cross-ref 2026-10-02)*

---

## 22. Out of Scope / ระบบเพื่อนบ้าน (อย่าปนกับโมดูลนี้)

- **Fallback:** ตารางฝั่ง A เขียนผ่าน DataContext เท่านั้น · ข้อมูลหลักโรงเรียนอ่านอย่างเดียวผ่าน StudentDataContext (`SchoolConnectionForPostgre`) — ห้ามเขียน school DB จาก backend นี้ · snapshot jsonb (`ItemTimetableSubject`) เก็บข้อมูลตายายเวลาบันทึก การแก้ข้อมูลหลักทีหลังไม่กระทบตารางเก่า (BR-20) · dump SQL ใน repo ล้าสมัยกว่า model (D24) ห้ามใช้ตัดสิน schema

> DES-008 — traceability: ระบบเพื่อนบ้านถูกแยกขอบเขตออกจากผัง integration ของโมดูลนี้ (DES-008)

- `/academic/schedule*`, `/academic/import-timetable` — ระบบตารางอีกชุด (backend Service Academic ผ่าน gateway; มี import OCR/AI จริง) — ใช้ตารางเก่า `TSchedule*` ใน school DB
- `/api/timetable-pdf-import`, `/api/import-timetable` — proxy ไปยัง OCR service / kruai AI ของโมดูล academic
- หน้า `page-old.tsx` ภายใต้ `/timetable/create-classroom|create-courses-and-credits|create-teachers-schedule` — legacy ที่ยังอยู่ใน tree แต่ไม่มีเมนู (ยังเข้าได้ทาง URL ถ้ามี route file)
- Menu/notification (`MenuController`) — เป็นบริการเมนู/แจ้งเตือนรวม ไม่ใช่ตรรกะตาราง

> **Rev 5:** `/academic` ไม่ใช่ "ระบบที่ไม่เกี่ยว" อีกต่อไปในฐานะ **ปลายทางของการส่งตาราง** (REQ-019 ยืนยันธุรกิจ 2026-09-23 → §41 DES-016) — ยังเป็นระบบ/backend คนละตัว และโมดูลนี้ **ไม่** ใช้ข้อมูล/ตรรกะของ `/academic` ในการจัดตาราง · ข้อห้ามเขียน school DB ตรง (DES-004 Fallback) ยังมีผลเต็ม: การส่งต้องผ่าน API ของ Service Academic เท่านั้น (BR-45) · รายการอื่นในหัวข้อนี้ (OCR/kruai import, page-old, MenuController) ยังนอกขอบเขตเหมือนเดิม

> **Rev 8:** bullet `page-old.tsx` ไม่จริงแล้ว — ไฟล์หายจาก worktree (D52) และ OQ-5 ตัดสินให้ลบ legacy ทั้งชุด → §46 DES-021 · OQ-7 ปิด: timetableai จัด → `/academic` เก็บ/ใช้ ทางเดียว (ไม่เปลี่ยนสัญญา)

> **Rev 6:** ประโยค Rev 5 ข้างบนที่ว่าโมดูลนี้ "**ไม่** ใช้ข้อมูล/ตรรกะของ `/academic` ในการจัดตาราง" **ไม่จริงอีกต่อไปเฉพาะเรื่องห้อง**: AC-039 (แก้ 2026-09-28) ให้การกันห้องเกินความจุ **นับการใช้ห้องใน `/academic`** → โมดูล **อ่าน** การใช้ห้องของ `/academic` ตอนเปิดหน้า generate (§38 DES-013 BR-55; read path = SA-Q10) · ยังไม่อ่านอย่างอื่นของ `/academic` (ครู/วิชา/เวลาเช็คชื่อ) ในการจัดตาราง และไม่มี read-back ของเนื้อตาราง (OQ-12 ปิด — ทางเดียว) · ข้อห้ามเขียน school DB ตรงยังมีผลเต็ม

---

## 23. สิ่งที่ทีมต่อไปควรทำกับเอกสารนี้ (ข้อเสนอแนะกระบวนการ — ไม่ใช่ Current Behavior)

- **Fallback:** ตารางฝั่ง A เขียนผ่าน DataContext เท่านั้น · ข้อมูลหลักโรงเรียนอ่านอย่างเดียวผ่าน StudentDataContext (`SchoolConnectionForPostgre`) — ห้ามเขียน school DB จาก backend นี้ · snapshot jsonb (`ItemTimetableSubject`) เก็บข้อมูลตายายเวลาบันทึก การแก้ข้อมูลหลักทีหลังไม่กระทบตารางเก่า (BR-20) · dump SQL ใน repo ล้าสมัยกว่า model (D24) ห้ามใช้ตัดสิน schema

> DES-005 — traceability: ประเด็นที่เสนอให้เข้ารอบ security (D1/D17/D19) อยู่ในสัญญา DES-005 และ DES-008

- ประเด็น D1/D17/D19 ควรเข้ารอบ security (ตาม pipeline: `security` agent) โดยไม่รอ
- D2/D10/D3/D5 ควรถูกจัด priority เป็น bug list ของฝ่าย engineer — เอกสารนี้บันทึกไว้ให้แล้ว
- หากจะเดิน production pipeline ต่อ: ต้องมี `requirement.md` จากการ interview เจ้าของผลิตภัณฑ์ (เอกสารนี้เป็น reverse-engineering ล้วน ไม่ได้ invent requirement ใด) และ `plan.md` โดย Plan

---

## 24. Technical Architecture Overview (SA — Rev 2)

- **Fallback:** ตารางฝั่ง A เขียนผ่าน DataContext เท่านั้น · ข้อมูลหลักโรงเรียนอ่านอย่างเดียวผ่าน StudentDataContext (`SchoolConnectionForPostgre`) — ห้ามเขียน school DB จาก backend นี้ · snapshot jsonb (`ItemTimetableSubject`) เก็บข้อมูลตายายเวลาบันทึก การแก้ข้อมูลหลักทีหลังไม่กระทบตารางเก่า (BR-20) · dump SQL ใน repo ล้าสมัยกว่า model (D24) ห้ามใช้ตัดสิน schema

> DES-005 — traceability: system context นี้คือภาพรวมของสัญญา backend ใน DES-005

**System Context — ยืนยันจาก code จริงทั้งสองฝั่ง:**

```mermaid
graph TB
    subgraph Browser["Browser ผู้ใช้ — ทุกการคำนวณเกิดที่นี่"]
        UI["Next.js SPA — /timetable/** 7 routes (client components ทั้งหมด)"]
        SOLVER["CP Solver — use-timetable-generation.ts 822 บรรทัด<br/>MRV + forward checking + backtracking"]
        EXPORT["Export Excel (xlsx) / PDF (jspdf + html2canvas) — client-side ล้วน"]
        UI --> SOLVER
        UI --> EXPORT
    end
    subgraph Edge["Next.js Server runtime"]
        PROXY["API proxy routes /api/**<br/>backendProxy.ts — ส่งต่อ Authorization + sblanguage<br/>rejectUnauthorized: false · ไม่มี timeout"]
    end
    subgraph BE["AITimeTableBackend (.NET 10, container :8080)"]
        CTRL["WebAPIController ~2,970 บรรทัด<br/>ชั้นเดียว: Controller → EF Core ตรง<br/>ไม่มี service/repository layer"]
        MENU["MenuController — proxy ต่อเมนูกลาง"]
    end
    DBA[("PostgreSQL AITimeTable<br/>ข้อมูลเฉพาะโมดูล — เขียนได้")]
    DBB[("PostgreSQL JabjaiSchoolSingleDB<br/>ข้อมูลหลักโรงเรียน — อ่านอย่างเดียว")]
    MENUSRV["sbapi.schoolbright.co/api/menu"]
    UI -->|fetch /api/...| PROXY
    PROXY -->|HTTP/S ส่งต่อ| CTRL
    CTRL -->|Npgsql EF| DBA
    CTRL -->|Npgsql EF read| DBB
    MENU --> MENUSRV
```

**ข้อเท็จจริงเชิงสถาปัตยกรรมที่กำหนดทุกอย่างอื่น (fact จาก code):**

1. **การคำนวณทั้งหมดอยู่ฝั่ง client** — backend เป็น CRUD-over-EF ล้วน: grep ทั้ง repo ไม่พบ solver/ML/คำนวณตาราง/background job ใด ๆ (ยืนยันซ้ำต่างจากชื่อผลิตภัณฑ์ — §28.1)
2. **ชั้น backend แบนชั้นเดียว** — `WebAPIController` อ่าน request model → query EF → ตอบ anonymous object; ไม่มี application service / repository / DTO mapping / unit-of-work
3. **สองฐานข้อมูล สองบทบาทชัดเจน** — เขียนได้เฉพาะ `AITimeTable`; school DB ถูกอ่านอย่างเดียว (join เชิงธุรกิจทำใน controller ไม่ใช่ใน DB)
4. **ไม่มี state ฝั่ง server ระหว่าง request** — ไม่มี session/cache/queue; ทุก request อ่าน DB ใหม่เสมอ
5. **Deployment จริง:** frontend Next.js (Dockerfile), backend .NET 10 container 3-stage, non-root user, port 8080; ปลายทางที่ frontend ชี้จริงคือ `dev-service-academic-timetable-ai.schoolbright.co` hardcoded (D17) · Swagger ไม่มี · body limit 500 MB (FormOptions+Kestrel — สูงผิดปกติสำหรับโดเมนนี้)

---

## 25. Frontend Architecture

- **Fallback:** ตารางฝั่ง A เขียนผ่าน DataContext เท่านั้น · ข้อมูลหลักโรงเรียนอ่านอย่างเดียวผ่าน StudentDataContext (`SchoolConnectionForPostgre`) — ห้ามเขียน school DB จาก backend นี้ · snapshot jsonb (`ItemTimetableSubject`) เก็บข้อมูลตายายเวลาบันทึก การแก้ข้อมูลหลักทีหลังไม่กระทบตารางเก่า (BR-20) · dump SQL ใน repo ล้าสมัยกว่า model (D24) ห้ามใช้ตัดสิน schema

> DES-006 — traceability: สถาปัตยกรรม frontend นี้คือ host ของ solver และกติกา 2 ชั้น (solver + validateDrop) ใน DES-006

**25.1 แผนที่ route → responsibility → state → API** (ทุกหน้า `"use client"`; ไม่มี Zustand/Redux/Context ร่วม — state รายหน้า + localStorage เท่านั้น)

| Route (ไฟล์) | Responsibility | State หลัก | API ผ่าน proxy |
|---|---|---|---|
| `/timetable` (125 บรรทัด) | เลือกปี → ประตูเข้าโมดูล | useState | GET school/years (catch ทิ้ง) |
| `/timetable/[year]` (369) | รายการตารางของปี + toggle/ลบ/แก้ | useState; **เขียน localStorage `nScheduleID`/`nYear`** (จุดเดียวของโมดูล) | timetable/get-all-by-year, set-status*, delete* (*fire-and-forget D5) |
| `/timetable/settings/[year]` (680) | เงื่อนไขครูต่อปี + SetIndividuallyModal | form useState | setting/get, setting/set, school/teachers |
| `/timetable/subject-settings/[year]` (678) | กติกาวิชา (continuity + link wizard) | form useState | subject-settings/get, class-continuity/set, link-subject-setting/set\|delete, school/all-courses |
| `/timetable/create-class-period/[year]` (form 874) | template คาบเรียน มาตรฐาน/กำหนดเอง | form useState | class-period/get\|set\|delete, school/plans, level-classes |
| `/timetable/manage-timetable/[year]` (tab 645+621) | กลุ่มครู + ครูที่ปรึกษา — 2 tabs **mount พร้อมกัน** toggle ด้วย CSS hidden | useState ต่อ tab | teacher-group/* (7), teacher-class-assignment/*, class-period/get (**ไม่ส่ง nYear — D8**), school/* |
| `/timetable/manage-teaching-schedule` (1,514) | workspace สร้าง/แก้ตาราง + solver host | useState + refs จำนวนมาก: `gridRefsMap` (imperative handle ต่อห้อง), `gridPlacements` (mirror ของทุกกริดไว้ตรวจกติกาข้ามห้อง), refs สำหรับ conflict data | 13 GET (§5.7-6) + POST timetable/set-all → backend `Timetable/Set` (D9) |

**25.2 State architecture สำคัญ:**

- **ไม่มี shared client store** — 5 หน้าตั้งค่ากับหน้า generate ไม่แชร์ state เลย หน้า generate ดึง setting/กติกาใหม่จาก API เองทุกครั้ง → **single source of truth คือ DB เสมอ**
- สะพานข้ามหน้ามีแค่ `localStorage.nScheduleID` + `nYear` (เขียนโดย `/timetable/[year]` เท่านั้น); key `schedules` ถูกอ่านแต่ไม่มีใครเขียนแล้ว (D25)
- กริดแต่ละห้องเป็น **owner ของ rows ตัวเอง**; หน้าแม่ควบคุมผ่าน imperative ref (`TimetableGridHandle.getRows/setGridRows/getColumnMetas`) และเก็บ mirror `gridPlacements` ไว้ตรวจกติกาข้ามห้อง — สอง state นี้ต้อง sync กันทุก drop/add/clear (จุดเสี่ยง consistency ของ UI)

**25.3 Logic ที่ถูก implement ซ้ำกระจายหลายไฟล์ (จาก code จริง):**

| Logic ซ้ำ | จำนวนจุด |
|---|---|
| แปลงปี พ.ศ./ค.ศ. `displayYear` | 5 (4 หน้า year-list + MainTeachingGradeTab) |
| ชื่อวันภาษาอังกฤษ (คีย์ match `sWeekdays`) | 6+ (TimetableGrid, timetable-helpers, create-period form, TeacherGroupsTab, manage page, solver) |
| `parseJsonArray` (jsonb มาเป็น string หรือ array) | 3 ไฟล์ |
| `timeToMin`/เทียบเวลา | 3 จุด |
| แทรกคอลัมน์ lunch 12:00–13:00 | 2 จุด |
| **กติกาการวาง (เพดานครู/ทับซ้อน/ต่อเนื่อง)** | **2 ชั้นเต็ม: solver (`buildGenerationBase`) และ `validateDrop` ของหน้า — ตรวจซ้ำตอนลากวาง** |

ผลเชิงสถาปัตยกรรม: กติกาเดียว implement ซ้ำหลายจุด — การแก้กติกาต้องแก้หลายไฟล์ให้ตรงกัน (Risk R5)

**25.4 รูปแบบ error handling จริง 4 แบบ (catalog จาก code):**

1. ตรวจ `res.ok && status===1` ครบ — setting/set, class-continuity/set, link-subject-setting/set, class-period/set, teacher-group/add-multiple\|update (ทำถูกต้อง)
2. เช็คเฉพาะ field ข้อมูล — teacher-class-assignment/set เช็คแต่ `data.nAssignmentID` (D14)
3. fire-and-forget เมิน response — timetable/delete, set-status, class-period/delete, teacher-group/delete, set-times, teacher-class-assignment/delete (D5)
4. เมินทั้ง response และ error — **timetable/set-all (บันทึกตาราง)**: awaited แต่ไม่อ่าน body, success modal ขึ้นเสมอ, `catch {}` (D26)

---

## Change Log

- **Fallback:** ตารางฝั่ง A เขียนผ่าน DataContext เท่านั้น · ข้อมูลหลักโรงเรียนอ่านอย่างเดียวผ่าน StudentDataContext (`SchoolConnectionForPostgre`) — ห้ามเขียน school DB จาก backend นี้ · snapshot jsonb (`ItemTimetableSubject`) เก็บข้อมูลตายายเวลาบันทึก การแก้ข้อมูลหลักทีหลังไม่กระทบตารางเก่า (BR-20) · dump SQL ใน repo ล้าสมัยกว่า model (D24) ห้ามใช้ตัดสิน schema

- 2026-10-11 — แถว API REQ-016: Rooms อ่าน `TClassSettingCaretaker` เพิ่ม (ผู้ดูแลหลายคน OQ-44, ข้อเสนอรอ gate #2 — DES-013/§27.6 ก2)
- 2026-10-11 — แถว API REQ-016: ทะเบียน TRoom→TClass + TClassSetting ตามคำสั่ง jtrp98 (DES-013); D42/D46 เป็นบันทึก Rev 5/6 ไม่แก้ — สถานะใหม่ของ D46 (roomId=Tschedule.SClassId↔Tclass ตาม Academic source) อยู่ DES-013 §38.1

- 2026-10-07 — Migrated to split layout

---

## DES-005 — 26. Backend Architecture

- **Fallback:** as-built: backend ไม่มี authorization ใด ๆ (`[Authorize]` ถูก comment — WebAPIController.cs:31, CORS AllowAnyOrigin/AnyMethod/AnyHeader — Startup.cs:48-53, ทุก endpoint เชื่อ `nSchoolID/nTeacherID` จาก client) และ **ห้ามถือว่ามีชั้น gateway คุม** (OQ-1 ปิด) — endpoint ใหม่ใด ๆ ห้ามถูกปล่อย production ก่อน DES-018 ทำงาน · การแก้ไขเป็นไปตาม DES-018 เท่านั้น (ไม่แก้สัญญา as-built นี้)

**26.1 โครงสร้าง:** `WebAPIController` (`[Route("[controller]")]` → ฐาน `/WebAPI`) รวมทุก endpoint ของโดเมน — อ่าน request model → คิวรี่/เขียน EF ตรง → `Ok(new { status, message, data })` ทันที ไม่มีชั้นกลางใด ๆ · controller อื่น: `MenuController` (proxy เมนูกลาง + Messages งานเก่า), `apiController` (dead — ไม่มี action, เหลือแต่ wiring OBS)

**26.2 กติกาเชิง runtime (ยืนยันจาก code ทุกข้อ):**

- **Response contract:** HTTP 200 เสมอ + `{status: 1|0|-1, message, data}`; exception ราย action → `status:-1` พร้อม**ข้อความ exception ดิบหลุดถึง client** (`Messages.ServerError`) — ไม่มี global middleware ทำงานจริง (handler ชี้ controller ที่ไม่มี — D30)
- **Validation ฝั่ง server มีเฉพาะ:** เวลาย้อน/ทับ (`Utils.HasInvalidOrOverlapInPeriods` — Utils.cs:449-480 → `OverlappedTimeRanges`), กติกา NotEmpty ราย endpoint (NoGroupsProvided, NoTeacherIDs, TeacherNotInGroup, NoLevelIDs ฯลฯ = VR-1..VR-6) — **ไม่มี validation เชิงธุรกิจอื่นเลย** (โควตา/ความครบของตาราง/ความถูกของกริด ไม่เคยถูกตรวจฝั่ง server)
- **Auth: ไม่มี** — `[Authorize]` comment (WebAPIController.cs:31), ไม่มี `AddAuthentication`, `UseAuthorization()` ไม่มีของให้ใช้, CORS AllowAnyOrigin/Method/Header (Startup.cs:48-53), ทุก endpoint เชื่อ `nSchoolID/nTeacherID` จาก client; `HTTPHeaderParseService` ลงทะเบียน+inject แต่ไม่มีใครเรียก (dead)
- **Transaction: ไม่มี (D29)** · **Concurrency: last-writer-wins ไม่มี row version (D35)** · **Caching: ไม่มี** · **Async: sync EF ทั้งหมด** · **Background job: ไม่มี** · จุดเชื่อมภายนอกเดียวที่มีชีวิต: MenuController → sbapi.schoolbright.co (new HttpClient ต่อ request)
- **Secrets จริงใน repo (D28)** + app.config สืบทอดจาก LibraryManagement backend (connect string ที่ไม่มีใครอ่าน)

> path ด้านล่างสัมพัทธ์กับ repo backend `sb-api-academic-timetable-ai` @ `6d997a336feac50828aa84383437dfabe05566bc`

> **2026-10-04 (evidence refresh):** EVD-013 → `unresolved` — as-built ที่อ้าง (`[Authorize]` ถูก comment ที่ :31, ไม่มี `AddAuthentication`) ไม่จริงแล้วที่ `0beb200`: `[Authorize]` ใช้งานจริง (`WebAPIController.cs:33`), `AddAuthentication` + fallback `RequireAuthenticatedUser` (`Startup.cs:77-85`), `UseAuthentication` (`Startup.cs:137`) = งานของ DES-018 · bullet "Auth: ไม่มี" ของ §26.2 และ Fallback ของ section นี้ stale เทียบ code (drift — ไม่แก้ในรอบ evidence นี้)

> **Rev 8:** §21 ข้อ 1 (= OQ-1) ปิด 2026-09-29 — **ไม่มีสมมติฐานว่า gateway คุม auth; D1 เป็นช่องโหว่ที่ต้องแก้** · สัญญาเป้าหมาย = §43 DES-018 · สัญญานี้ยังบันทึก as-built (ข้อความ Fallback/Material ambiguity ฉบับก่อนอยู่ใน ประวัติ Git (`archive/pre-v3-unify`))

> ความกำกวม (รายละเอียด — Rev 10): OQ-1 ปิด 2026-09-29 (ความกำกวมเหลือของ auth อยู่ที่ DES-018: SA-Q14/SA-Q15)

---

## Data Model

- **Fallback:** as-built: backend ไม่มี authorization ใด ๆ (`[Authorize]` ถูก comment — WebAPIController.cs:31, CORS AllowAnyOrigin/AnyMethod/AnyHeader — Startup.cs:48-53, ทุก endpoint เชื่อ `nSchoolID/nTeacherID` จาก client) และ **ห้ามถือว่ามีชั้น gateway คุม** (OQ-1 ปิด) — endpoint ใหม่ใด ๆ ห้ามถูกปล่อย production ก่อน DES-018 ทำงาน · การแก้ไขเป็นไปตาม DES-018 เท่านั้น (ไม่แก้สัญญา as-built นี้)

**27. Data Architecture**

> DES-004 — traceability: หัวข้อนี้คือมุมมอง schema/ER เชิงลึกของ entity ที่สัญญา DES-004 สรุปไว้

**27.1 ความสัมพันธ์ข้อมูล (ฐาน A — AITimeTable, เขียนได้; ทุกเส้นคือ app-level reference — ไม่มี FK ใน schema จริง):**

```mermaid
erDiagram
    Tbl_Setting ||..o| Tbl_LinkSubjectSetting : "nSettingID - สร้างให้เองถ้ายังไม่มี"
    Tbl_LinkSubjectSetting ||..o{ Tbl_LinkSubjectSettingDetail : "full replace ทุกครั้งที่ save"
    Tbl_ClassPeriod ||..o{ Tbl_TeacherGroup : "nClassPeriodID - เปลี่ยน = ล้างเวลา 7 วัน"
    Tbl_ClassPeriod ||..o{ Tbl_Timetable : "nClassPeriodID"
    Tbl_Timetable ||..o{ Tbl_TimetableClass : "upsert รายห้องตาม nClassID"
    Tbl_TeacherClassAssignment }o..|| TSubLevel : "nSubLevelID - อ้าง school DB"
    TYear ||..o{ TTerm : "school DB อ่านอย่างเดียว"
    TCurriculum ||..o{ TPlan : "school DB"
    TPlan ||..o{ TPlanCourse : "school DB"
    TPlanCourse }o..|| TPlane : "วิชาแม่"
    TPlanCourse ||..o{ TPlanCourseTeacher : "ครูผู้รับผิดชอบ"
    TTermSubLevel2 }o..|| TSubLevel : "ห้องเรียน"
```

**27.2 Entity ฐาน A — responsibility / read / write / lifecycle:**

| Entity | Responsibility | ใครอ่าน | ใครเขียน | Lifecycle / ข้อจำกัด |
|---|---|---|---|---|
| `Tbl_Setting` | กติกากลางรายปี — แหล่งเดียวของเพดานครู/homeroom/continuity/intensity | generator + วางมือ (ผ่าน Setting/Get — default object ถ้ายังไม่มีแถว) | Setting/Set (lookup แล้วสร้างเอง — D11), ClassContinuity/Set, LinkSubjectSetting/Set (สร้างแทนถ้าไม่มี) | upsert แถวเดียวต่อ (school, year); **ไม่มี isDeleted**; ไม่มี unique index |
| `Tbl_ClassPeriod` | template คาบ = โครงกริดของทุกอย่าง | ทุกหน้า + generator | ClassPeriod/Set\|Delete | soft delete; **ไม่มีกันลบ template ที่ตารางกำลังใช้**; ไม่มีกันชื่อซ้ำ |
| `Tbl_TeacherGroup` (CLR class ชื่อ `Tbl_TeacherSchedule`) | กลุ่มครู + เวลาไม่ว่าง 7 วัน (jsonb รายวัน) | generator (isOn=false = ครูไม่ว่าง) + หน้ารายครู | TeacherGroup/* (SetTeachers = full replace CSV) | soft delete; เปลี่ยน template = backend ล้างเวลาทั้ง 7 วัน (WebAPIController.cs:1578-1592) |
| `Tbl_TeacherClassAssignment` | ครูที่ปรึกษารายระดับ/ห้อง → แหล่ง "คุณสมบัติครู" | หน้า generate (GetTeachersByClass) | Set\|Delete | soft delete; อนุญาตระดับซ้ำ (D7) |
| `Tbl_Timetable` | หัวตาราง 1 ชุด (ชื่อ/ปี/template/หลักสูตร/แผน CSV/isActive) | [year] page, generator (conflict) | Timetable/Set (upsert), SetStatus, Delete | สร้างใหม่ isActive=true; soft delete cascade ลูก |
| `Tbl_TimetableClass` | กริดรายห้อง = **snapshot jsonb 7 วัน** | Timetable/Get, GetAllByYear | Timetable/Set → UpsertTermSubLevel2Rows | จับคู่ in-memory ตาม nClassID (ไม่มี unique — D31); ห้องที่หายจาก payload ถูก soft delete |
| `Tbl_LinkSubjectSetting` + `_Detail` | กติกาตรึงวิชา (พ่อ: กลุ่มห้อง+template; ลูก: วิชา+คาบ+วัน) | generator (ผ่าน SubjectSettings/Get) | LinkSubjectSetting/Set (full replace รายลิงก์), Delete | soft delete; save = ลบของเดิมทั้งชุดแล้วใส่ใหม่ — non-atomic (D29) |

**27.3 Snapshot semantics (หัวใจของ data model):** เซลล์ jsonb (`ItemTimetableSubject` — Request.cs:298-320) เก็บทั้งโครงเวลา **และ** ข้อมูลวิชา/ครู/ห้อง/เครดิต/สี/รหัส SB ณ วินาทีบันทึก → ตารางที่บันทึกแล้ว**ไม่ผูกกับข้อมูลหลักด้วย key ใด ๆ** แก้ชื่อวิชา/ย้ายครูทีหลังไม่กระทบตารางเก่า (BR-20) และการ restore จับคู่เซลล์ด้วย `sStartTime` รายวัน ไม่ใช่ id

**27.4 ข้อเท็จจริง schema:** PK-only ทุกตาราง (ไม่มี FK/unique/check); **ไม่มี EF Migrations และไม่มี EnsureCreated/Migrate** — schema ดูแลด้วย SQL มือ (dump ใน repo เก่ากว่าจริง — D24); jsonb mapping ผ่าน fluent config เฉพาะ 7 คอลัมน์รายวันของ `Tbl_TimetableClass`; UTC converter กับทุก DateTime; school DB อ่านผ่าน `StudentDataContext` (TYear/TTerm/TSubLevel/TTermSubLevel2/TCurriculum/TPlan/TPlanCourse/TPlane/TPlanCourseTeacher/TEmployees/TClassMember)

**27.5 Target data model ของมิติภาคเรียน (REQ-012) — `Data/schema: changed` · รอ schema confirmation จากคน — เซ็นแล้ว 2026-10-04 (ผู้ใช้ — ดูหมายเหตุหัวเอกสาร 2026-10-04)**

> **สถานะ: ข้อเสนอทางเทคนิคที่ผูกกับ requirement ที่ยืนยันแล้ว — ยังไม่มีแถว/คอลัมน์ใดถูกแก้** สัญญาเชิงกติกาอยู่ที่ §34 (DES-009) หัวข้อนี้คือรูป schema เป้าหมายเท่านั้น · **ห้าม engineer แตะ schema ก่อนคนเซ็น** (ประตูมนุษย์: schema change + migration/backfill)

**(ก) ชนิดและชื่อของคีย์เทอม — จุดที่ต้องแก้ความเข้าใจจาก requirement.md**

`requirement.md` (REQ-012 หมายเหตุ) พูดถึง `nTermID`; **schema จริงไม่รองรับชื่อ/ชนิดนั้น**: PK ของ `TTerm` ใน school DB คือ **`nTerm` ชนิด `string`** ไม่ใช่ int (Models/TTerm.cs:16 — EVD-025) และ endpoint ที่มีอยู่แล้วก็คืนค่าเป็น `sTermID = x.nTerm` (WebAPIController.cs:143 — EVD-026) · ตารางอื่นของ school DB ที่อ้างเทอมก็ใช้ string ทั้งหมด (`TTermSubLevel2.nTerm`, `TClassMember.nTerm`)

→ **ข้อเสนอ: คอลัมน์ `sTermID varchar NULL` เก็บ `TTerm.nTerm` ตรง ๆ** — รูปแบบเดียวกับที่ `nYear` เก็บ `TYear.nYear` วันนี้ (อ่านอย่างเดียว ไม่มี FK ตามข้อเท็จจริง §27.4)
ห้ามใช้ `numberTerm`/`sTerm` เป็นคีย์: ทั้งสองไม่ unique ข้ามปี/ข้ามโรงเรียน ใช้ได้เฉพาะการแสดงผลและการเรียงลำดับ · ชื่อคอลัมน์/ชนิดสุดท้ายเป็น **SA-Q1 (รอยืนยัน)**

**(ข) ตารางที่ได้คอลัมน์ใหม่จริง — 4 ตาราง ("ราก" ที่วันนี้ถือ `nYear` เอง)**

| ตาราง | วันนี้ | หลังเปลี่ยน | จุดที่ต้องแก้ตาม |
|---|---|---|---|
| `Tbl_Setting` | `nYear int?` (Models/Tbl_Setting.cs:12) — 1 แถวต่อ (school, year) | + `sTermID` → 1 แถวต่อ **(school, year, term)** | lookup ที่ `Setting/Set` (:2046 — EVD-033) และ `Setting/Get` (:1967) ต้องเติมเงื่อนไขเทอม ไม่ใช่แค่ส่งค่าไปเก็บ |
| `Tbl_ClassPeriod` | `nYear int?` (:12) | + `sTermID` → template เป็นของเทอม | `ClassPeriod/Get` (:816), `Set` (:856) · **ตัวนี้เป็นตัวส่งต่อขอบเขตให้ `Tbl_TeacherGroup` และ `Tbl_LinkSubjectSetting`** |
| `Tbl_TeacherClassAssignment` | `nYear int?` (:11) | + `sTermID` | `TeacherClassAssignment/GetAll` (:2107), `GetAllByYear` (:2167), `Set` (:2289) |
| `Tbl_Timetable` | `nYear int` (:12) | + `sTermID` | `Timetable/GetAllByYear` (:2809 — EVD-035), `Get` (:2579), `Set` (:2626) · เป็นตัวกำหนด conflict set ของ BR-17 (§34.3) |

**(ค) ตารางที่ *ไม่* ได้คอลัมน์ใหม่ — เพราะวันนี้ก็ไม่ได้ถือ `nYear` เอง (derive ตามแม่)**

| ตาราง | ขอบเขตวันนี้ derive จากอะไร | หลักฐาน | ผลเมื่อแม่มี `sTermID` |
|---|---|---|---|
| `Tbl_TeacherGroup` (CLR `Tbl_TeacherSchedule`) | **ไม่มีคอลัมน์ปีเลย** — `TeacherGroup/GetAll|GetAllByYear` กรองปีด้วยการหาชุด `nPeriodID` ของปีนั้นก่อน แล้วค่อยกรองกลุ่มด้วย `nClassPeriodID` | Models/Tbl_TeacherSchedule.cs:12-20 (EVD-029) · WebAPIController.cs:1868-1875, 1921-1927 (EVD-028) | กลุ่มครูกลายเป็นของ (ปี, เทอม) ของ template ที่ผูกไว้ **โดยอัตโนมัติ** — แก้เฉพาะ query ที่หา `periodIDsInYear` ให้เป็น `periodIDsInYearTerm` |
| `Tbl_LinkSubjectSetting` + `_Detail` | ไม่มีทั้ง `nSchoolID`/`nYear` — ผูกผ่าน `nSettingID` (→`Tbl_Setting`) + `nPeriodID` (→`Tbl_ClassPeriod`) | Models/Tbl_LinkSubjectSetting.cs:9-14 (EVD-039) | ได้เทอมตาม setting/template ที่อ้าง |
| `Tbl_TimetableClass` | ลูกของ `nTimetableID` เท่านั้น | Models/Tbl_TimetableClass.cs:11-13 | ได้เทอมตามตารางแม่ · **และ `nClassID` เป็นห้องของเทอมอยู่แล้วโดยธรรมชาติ** (EVD-030) |

**ทางเลือกที่พิจารณาแล้วและไม่เลือก:** เติม `sTermID` ซ้ำลง 3 ตารางนี้ด้วย (denormalize ให้ query ตรง) — **ไม่เลือก** เพราะจะเกิดแหล่งความจริง 2 ที่ (คอลัมน์ของตัวเอง vs เทอมของแม่) ในระบบที่ **ไม่มี FK/constraint ใดคอยบังคับให้ตรงกัน** (§27.4, DES-001 Fallback) — ค่าที่ค้างไม่ตรงกันจะกลายเป็นข้อมูลข้ามเทอมเงียบ ๆ ซึ่งแย่กว่าการ join เพิ่มหนึ่งชั้น · หากผู้ตัดสิน schema เลือกทาง denormalize ต้องมาพร้อมกฎการเขียนที่อัปเดตทั้งสองที่พร้อมกันทุกครั้ง และ §34 ต้องถูก amend ก่อน implement

**(ง) index ที่ควรมาพร้อมกัน (ไม่ใช่ข้อบังคับของ REQ-012 แต่เป็นจุดที่ถูกที่สุดที่จะทำ)**

`Tbl_Setting` วันนี้ไม่มี unique index (D11) และการเพิ่มมิติเทอมทำให้จำนวนแถวต่อโรงเรียนคูณจำนวนเทอม → โอกาสได้แถวซ้ำเพิ่มขึ้นตามตัวคูณ (R15) · ข้อเสนอเดิม §32.1 ข้อ 3 (unique index) จึงมีน้ำหนักขึ้น: `unique (nSchoolID, nYear, sTermID)` บน `Tbl_Setting` และ `unique (nTimetableID, nClassID)` บน `Tbl_TimetableClass` (D31) — **เป็นการตัดสินใจ schema แยกเรื่อง ต้องยืนยันพร้อมกันในรอบเดียวกัน ไม่ใช่ของแถมที่ engineer เพิ่มเอง**

**(จ) Migration / backfill (AC-028) — ลำดับบังคับ**

ข้อจำกัดจริงที่กำหนดวิธีทำ: **ไม่มี EF Migrations และไม่มี EnsureCreated/Migrate** (§27.4) → DDL เป็น SQL มือ · และ **module DB กับ school DB อยู่คนละ host** (`ConnectionStrings` — `DefaultConnectionForPostgreSQL` ≠ `SchoolConnectionForPostgre` — EVD-032) → **backfill ไม่สามารถเป็น SQL join เดียวได้** ต้องอ่าน `TTerm` ผ่าน application/สคริปต์ที่ต่อได้ทั้งสองฝั่ง

1. เพิ่มคอลัมน์ `sTermID` แบบ **nullable ไม่มี default** ทั้ง 4 ตาราง (แถวเดิมทั้งหมด = NULL, ระบบเดิมยังทำงานได้เหมือนเดิม)
2. deploy code ที่ **อ่านแบบเข้ากันได้ย้อนหลัง**: `sTermID` ที่ส่งมาเป็น null/ละเว้น = พฤติกรรมเดิมทั้งปี และแถวที่ `sTermID IS NULL` ยังถูกอ่านเห็น (นี่คือ Fallback ของ DES-009)
3. backfill: ต่อ (nSchoolID, nYear) หา `TTerm` ที่ `SchoolID` ตรง, `nYear` ตรง, `cDel != "1"` แล้วเลือก **เทอมแรกตาม `dStart`** (tie-break: `numberTerm` น้อยสุด) → เขียน `sTermID` ของทุกแถวของ (school, year) นั้น — นี่คือคำแปลทางเทคนิคของ "default เป็นเทอม 1" ตาม AC-028 (ยึด `dStart` เพราะ `numberTerm` เป็น nullable ใน model จริง)
4. (Rev 11) รายงาน backfill บันทึกจำนวนแถวที่ยังเป็น NULL ต่อ (school, year) **เป็นข้อมูลประกอบ** — ไม่ใช่เงื่อนไขให้คนแก้ก่อนขั้นถัดไปอีกต่อไป (OQ-36)
5. เปิดโหมดที่ทุกการเขียนใหม่ต้องมี `sTermID` (บังคับที่ app layer เท่านั้น ตาม DES-001 Fallback)

**จังหวะ cutover (Rev 12 — SA-Q3 ปิด per user chat 2026-09-30: "เริ่มเลย"):** โหมดบังคับเทอม (ขั้น 5 + VR-9) **มีผลตั้งแต่ release ของ DES-009 — ไม่มีช่วงผ่อนผัน (grace period)** ให้ frontend เดิมที่ไม่ส่งเทอม → ขั้น 1–5 ทำใน release window เดียว: DDL → backfill → deploy backend + frontend ที่ส่ง `sTermID` **พร้อมกัน** · ความสามารถอ่านแถว NULL ของขั้น 2 ยังต้องมี (BR-17a, แถวของปีที่ไม่มี `TTerm`) แต่ไม่มีช่วงที่ backend รับ request ไม่มีเทอมหลัง release · **ไม่มีวันที่ตามปฏิทิน** — ผู้ใช้ไม่ได้ให้วัน; วัน release เป็นของคนที่สั่ง deploy (SA ไม่กำหนด ไม่เดา)

**ข้อมูลในฐานข้อมูลโมดูล (Rev 12 — แทนเงื่อนไขก่อนขั้น 3 ของ Rev 11 ที่อยู่ใน ประวัติ Git (`archive/pre-v3-unify`)):** ผู้ใช้ยืนยัน 2026-09-30 ว่าฐานข้อมูลโมดูล (backend dev ที่ production ชี้อยู่ — R32) **มีเฉพาะข้อมูลทดสอบ ไม่มีข้อมูลโรงเรียนจริง** → เงื่อนไขนี้ผ่านแล้ว ไม่ใช่จุดหยุดของ migration อีก · **ต้องยืนยันซ้ำถ้ามีข้อมูลโรงเรียนจริงเกิดขึ้นก่อน backfill ถูกรัน** (R36) — ถ้ามี → OQ-36/OQ-37 เปิดใหม่ (ข้อความ SA-Q2 เดิมใน ประวัติ Git (`archive/pre-v3-unify`))

**กรณีที่ backfill แปลไม่ได้ (Rev 11 — OQ-36 / SA-Q2 ปิด per user chat 2026-09-30: ข้อมูล legacy เป็นข้อมูลช่วงทดสอบ ไม่ต้องดูแล · ข้อความเดิมอยู่ใน ประวัติ Git (`archive/pre-v3-unify`) · Rev 12 — OQ-37: "ไม่ต้องสนใจข้อมูลเก่า" ใช้ **เฉพาะปีที่ไม่มี `TTerm`** — ปีที่มี `TTerm` ต้องย้ายเข้าเทอมแรกตามขั้น 3 / AC-028 เสมอ):** (school, year) ที่ **ไม่มีแถว `TTerm` เลย** → `sTermID` ค้าง NULL และ **ไม่มีการจัดการพิเศษ**: ไม่แสดงเป็น "ไม่ระบุเทอม", ไม่ต้องรายงานให้คนแก้, ไม่สร้างเทอมใน school DB (ห้ามตาม DES-004 Fallback) · ผลเชิงพฤติกรรม: หน่วยนั้นเลือกเทอมไม่ได้ จึงตกอยู่ใต้ Fallback เดิมของ DES-009 ("`TTerm` ว่าง → หน้าแจ้งผู้ใช้ ห้ามเดาเทอม") และแถว NULL ไม่ถูกแสดงในมุมมองรายเทอมใด · **ห้ามลบ/ย้ายแถวอัตโนมัติ** (การลบข้อมูลเป็นการกระทำแยกที่ต้องมีคนอนุมัติ — ไม่อยู่ในสัญญานี้)

**ผลของการย่อนี้ต่อประตู schema confirmation §27.5 (บันทึกเท่านั้น — ไม่ได้แก้ schema):** DDL ไม่เปลี่ยน (ยังเป็น `sTermID varchar NULL` บน 4 ตาราง + index (ง) — ต้องเป็น nullable ต่อไปเพราะแถวของปีที่ไม่มี `TTerm` ค้าง NULL) · SA-Q2 หลุดจากรายการที่ต้องปิดก่อนเซ็น (เหลือ SA-Q1) · ขั้น 4 ไม่เป็นจุดหยุดรอคนอีก · (Rev 12) **ขั้น 3 (backfill เข้าเทอมแรก) บังคับ — ข้ามไม่ได้** (OQ-37: AC-028 คงอยู่; ทางเลือก "ข้ามขั้น 3" ของ Rev 11 ตกไป — อยู่ใน ประวัติ Git (`archive/pre-v3-unify`)) · migration ทั้งหมดอยู่ใน release window เดียวกับ cutover (SA-Q3)

**27.6 Target data model ของ Rev 5 / Rev 6 (REQ-016 / REQ-017 / REQ-018 / REQ-019) — `Data/schema: changed` · รอ schema confirmation จากคน — เซ็นแล้ว 2026-10-04 (ผู้ใช้ — (ก2) เลือก C2 · ดูหมายเหตุหัวเอกสาร 2026-10-04)**

> **2026-10-11 pointer:** สำเนา §27.6 ในไฟล์นี้เป็นประวัติ Rev 6/7 (รวม C2/`Tbl_RoomSetting` และ `TRoom`) — สัญญา active ของ (ก)/(ก2) อยู่ `data-model.md` §27.6 และ DES-013 (ทะเบียน `TClass`, ที่เก็บ `TClassSetting` รอ gate #2) · ห้าม implement จากสำเนานี้

> **Rev 6:** แก้ในที่ตามคำตอบธุรกิจ 2026-09-28 — (ก) เพิ่มความจุ/ครูผู้ดูแลห้อง (ก2) · (ข) หน่วยเปลี่ยนเป็น **ชั่วโมงเต็ม** · (ค) รูปแบบ H1 เท่านั้น · (ง) **บังคับ** และเปลี่ยนจากคอลัมน์บน `Tbl_Timetable` เป็นตารางใหม่ · (จ) M1 — ไม่มี backfill · ทั้ง 4 ส่วนยังรอคนเซ็น

> **Rev 7:** แก้ในที่เฉพาะ (ก2) ตามคำตอบ OQ-26 (ข) — ความจุ/ครูผู้ดูแลเป็นค่า **ต่อ (ปี, เทอม)** → `Tbl_RoomSetting` ได้ `nYear` + `sTermID` และผู้ดูแลมีผลต่อการจัด (BR-71) · C1 (คอลัมน์บน `TRoom`) ตกไป → C1′ · (จ) เติมผลของ DES-009 backfill ต่อ (ก2) · ข้อความ (ก2) ฉบับ Rev 6 อยู่ใน ประวัติ Git (`archive/pre-v3-unify`) · ทั้ง 4 ส่วนยังรอคนเซ็น — **(ก2) ต้องเซ็นรูปใหม่**

> **สถานะ: ข้อเสนอทางเทคนิคที่ผูกกับ requirement ที่ยืนยันแล้ว — ยังไม่มีตาราง/คอลัมน์ใดถูกแก้** กติกาอยู่ที่ §38–§41 · **ห้าม engineer แตะ schema ก่อนคนเซ็น** · ตาราง/แถวราก ใหม่ทุกตัวต้องมี `sTermID` ตาม DES-009 **ถ้า** DES-009 ผ่านก่อนหรือพร้อมกัน (รูปแบบเดียวกับ §27.5 ข) · ฐานข้อมูลไม่มี FK/unique (§27.4) — uniqueness บังคับที่ app layer ตาม DES-001 Fallback เว้นแต่ผู้อนุมัติ schema เลือก unique index ในรอบเดียวกัน · REQ-014 และ REQ-015 **ไม่มี DDL** (REQ-015 เปลี่ยนรูปแบบภายใน jsonb เท่านั้น — §37.2)

**(ก) REQ-016 — ตารางใหม่ `Tbl_SubjectRoom` (ตารางราก ถือขอบเขตเอง) + key ห้องใน snapshot**

| คอลัมน์ | ชนิด | ความหมาย |
|---|---|---|
| `nSubjectRoomID` | int PK | |
| `nSchoolID` | int | |
| `nYear` | int | |
| `sTermID` | varchar NULL | ตาม DES-009 (ถ้ามี) |
| `sCourseCode` | varchar | key เดียวกับแถว continuity และ snapshot `sSBCourseCode` |
| `sRoomID` | varchar(10) | = `TRoom.sRoomID` (ความยาวตาม dump — ยืนยันที่ SA-Q5) |
| `isDeleted`, `CreatedBy/At`, `UpdatedBy/At` | | ตามแบบแผนตารางอื่นของโมดูล |

- uniqueness (app layer): `(nSchoolID, nYear, sTermID, sCourseCode)` ที่ `isDeleted=false` (BR-34)
- snapshot: `ItemTimetableSubject` + `sRoomID string?`, `sRoomName string?` — อยู่ใน jsonb รายวันของ `Tbl_TimetableClass` จึง **ไม่มี DDL** (เพิ่ม property ใน `Request.cs` เท่านั้น) · `nClassroomID/sClassroomName/sClassroomColor` เดิมคงไว้ไม่ใช้ (D42)
- school DB: map `TRoom` แบบอ่านอย่างเดียวใน `StudentDataContext` (ไม่เขียน — DES-004 Fallback)
- ทางเลือกที่ไม่เลือก: เก็บ mapping เป็น jsonb ใน `Tbl_Setting` — ไม่เลือกเพราะเป็น collection ที่ต้องตรวจ VR-10/VR-11 รายแถว และ `Tbl_Setting` ถือ 2 เมนูอยู่แล้ว (R25)
- Rev 6: 1 วิชา : 1 ห้อง ยืนยันแล้ว (OQ-15 ข) → uniqueness `(nSchoolID, nYear, sTermID, sCourseCode)` คงเดิม · ตั้งที่ `/timetable/subject-settings` (OQ-15 จ) → อยู่ในเมนู "กติกาวิชา" ของ REQ-013

**(ก2) REQ-016 — ความจุ + ครูผู้ดูแลห้อง ต่อ (ปี, เทอม) (Rev 7 — AC-038a + OQ-26 ก/ข ปิด 2026-09-29) · ที่เก็บ = SA-Q9**

ข้อเท็จจริง: `TRoom` (dump) มีเพียง `sRoomID varchar(10)`, `sRoomName`, `cDel`, `SchoolID` + audit — **ไม่มีคอลัมน์ความจุ/ครูผู้ดูแล** (EVD-072) · worktree frontend ยังไม่มี UI ตั้งค่าทั้งสอง (EVD-084) · Rev 7: ธุรกิจยืนยันว่าค่าทั้งสองเป็น **ของ (โรงเรียน, ปี, เทอม, ห้อง)** ไม่ใช่ของห้องกายภาพ → ที่เก็บต้องมีมิติปี/เทอม ซึ่ง `TRoom` (แถวต่อ `(SchoolID, sRoomID)`) ไม่มี

- **C2 — ข้อเสนอ SA:** ตารางใหม่ฝั่งโมดูล `Tbl_RoomSetting` — **ตารางราก ถือขอบเขตเอง** (รูปแบบเดียวกับ `Tbl_SubjectRoom` §27.6 ก และตารางรากของ §27.5 ข)

| คอลัมน์ | ชนิด | ความหมาย |
|---|---|---|
| `nRoomSettingID` | int PK | |
| `nSchoolID` | int | |
| `nYear` | int | ปีการศึกษาของค่า (OQ-26 ข) |
| `sTermID` | varchar NULL | = `TTerm.nTerm` ตาม DES-009 (§27.5 ก — ชนิดสุดท้าย = SA-Q1) · NULL = ทั้งปี (legacy ก่อน DES-009 — BR-22/BR-24) |
| `sRoomID` | varchar(10) | = `TRoom.sRoomID` (ความยาวตาม dump — SA-Q5) |
| `nCapacity` | int NULL | จำนวนห้องเรียนที่ใช้ห้องพร้อมกันได้ (≥ 1) · NULL = ยังไม่ตั้ง → K = 1 (BR-54) |
| `nCaretakerTeacherID` | int NULL | ครูผู้ดูแลห้อง → `TEmployees` · **มีผลต่อการจัด** (BR-71) · NULL = ไม่มีผู้ดูแลในหน่วยนี้ (fallback OQ-31 ข) |
| `isDeleted`, `CreatedBy/At`, `UpdatedBy/At` | | ตามแบบแผนตารางอื่นของโมดูล |

 - uniqueness (app layer): `(nSchoolID, nYear, sTermID, sRoomID)` ที่ `isDeleted=false` · ห้องที่ไม่มีแถวในหน่วยนั้น = ไม่ได้ตั้งทั้งสองค่า → K = 1 และไม่มีข้อบังคับผู้ดูแล (BR-54, BR-71)
 - **ไม่สืบค่าข้ามหน่วย:** เทอม/ปีใหม่ไม่รับค่าของเทอมก่อนอัตโนมัติ (ตรงคำตอบ "ต่อปี/เทอม") — ทางเดียวที่ได้ค่าเดิมคือการคัดลอก (REQ-013) ซึ่ง requirement ยังไม่ระบุจุด → **จนกว่า OQ-31 (ค) ตอบ: ไม่อยู่ใน scope คัดลอกใด** (§35.8 BR-66)
 - เหตุผลที่เสนอ C2: โมดูลเขียนเองได้ (DES-004 ห้ามเขียน school DB), คัดลอกข้ามเทอมได้ใน transaction เดียวกับ `Copy/Apply` (§35.3), ไม่ต้องรอทีม school DB
- **C1′ — ทางเลือก (แทน C1 ของ Rev 6):** ตารางใหม่ใน school DB คีย์ `(SchoolID, nYear, nTerm, sRoomID)` ที่เจ้าของ school DB สร้าง — ระบบอื่นเห็นค่าเดียวกัน แต่ **โมดูลเขียนไม่ได้** → ต้องมีช่องทางแก้ค่านอกโมดูล, `RoomSetting/Set` ไม่มี, และ REQ-013 คัดลอกค่าชุดนี้จากโมดูลไม่ได้ · **คอลัมน์บน `TRoom` ตรง ๆ (C1 เดิม) ตกไป** เพราะไม่มีมิติปี/เทอม
- ทางที่ไม่เลือก: เก็บความจุ/ผู้ดูแลใน `Tbl_SubjectRoom` ต่อวิชา — ผิดแบบจำลอง (เป็นของห้อง: สองวิชาที่ใช้ห้องเดียวกันต้องเห็นค่าเดียวกัน) · เก็บต่อห้องกายภาพทุกปี (ข้อเสนอ Rev 6) — ธุรกิจปฏิเสธ (OQ-26 ข)

**(ข) REQ-017 — `Tbl_Setting` + คอลัมน์เพดานหน่วยชั่วโมงเต็ม (Rev 6 — AC-041: จำนวนเต็มเท่านั้น)**

- `nMaxTeachingHoursPerDay int NOT NULL DEFAULT 0`, `nMaxTeachingHoursPerWeek int NOT NULL DEFAULT 0` (0 = ไม่กำหนด) — Rev 5 เสนอหน่วยนาทีเพื่อรองรับเศษ; ไม่จำเป็นแล้ว เก็บตรงตามค่าที่ผู้ใช้กรอก ไม่ต้องแปลง/ปัด
- jsonb `jSetMaxPeriodIndividually` แต่ละแถว + key `nMaxTeachingHoursPerDay`, `nMaxTeachingHoursPerWeek` (ไม่มี DDL)
- คอลัมน์เดิม `nMaxTeachingPeriodPerDay`, `isApplyMaxPeriodToAllTeachers`, `isExceptMaxPeriodTeachers`, `sMaxPeriodExceptTeacherIDs` **คงไว้ ไม่ลบ แต่ไม่ถูกอ่านหลัง cutover** · ชื่อ/ชนิดสุดท้าย = SA-Q4

**(ค) REQ-018 — `Tbl_Setting` + `jHomeroomRestrictedTeachers jsonb NULL`**

- รูปแบบ **H1** `[{nTeacherID}]` เท่านั้น (Rev 6 — OQ-17 ก ปิด: ห้องที่รับผิดชอบมาจาก `TClassMember` อัตโนมัติ; H2 ตกไป)
- ธง homeroom 7 คอลัมน์เดิม (`isUseAllHomeroomTeachers` … `sHomeroomExceptTeacherIDs`) คงไว้ ไม่อ่านหลัง cutover
- `Tbl_TeacherClassAssignment` **ไม่แก้ ไม่ลบ** (AC-046a — dead data; การลบเป็นการตัดสินใจแยกที่ต้องมีคนอนุมัติ)

**(ง) REQ-019 — ตารางใหม่ `Tbl_TimetableAcademicSync` (Rev 6 — บังคับ ไม่ใช่ทางเลือก)**

| คอลัมน์ | ชนิด | ความหมาย |
|---|---|---|
| `nSyncID` | int PK | |
| `nSchoolID` | int | |
| `nTimetableID` | int | ตารางต้นทาง (`Tbl_Timetable`) |
| `nClassID` | int | ห้องเรียน = `nTermSubLevel2` ที่ส่ง |
| `sTermID` | varchar | = `nTerm` ที่ส่ง (BR-46) |
| `nStatus` | int | 1 Sent / 2 Rejected / 3 Failed / 4 Partial (BR-48, §41.4) |
| `jScheduleIDs` | jsonb | `scheduleId` ที่ Service Academic คืนมาของชุดล่าสุดที่เขียนสำเร็จ (ใช้โดย BR-56 และการลู่เข้าของ T2) |
| `jDetail` | jsonb | ผลรายแถว/ข้อความจาก Service Academic |
| `dSentAt`, `nSentBy` | timestamp, int | ผู้ส่ง/เวลา (ค่าจาก client — §9) |
| `CreatedBy/At`, `UpdatedBy/At` | | |

- 1 แถวต่อ `(nTimetableID, nClassID, sTermID)` — upsert (uniqueness ที่ app layer) · เหตุผลที่เป็นตาราง ไม่ใช่คอลัมน์บน `Tbl_Timetable` ตามข้อเสนอ Rev 5: ผลเป็น **รายห้องเรียน** (BR-48) และ BR-56 ต้อง lookup ตาม `scheduleId` ทั้งปี
- ไม่มี state lock (OQ-13 ปิด — ไม่มี publish/lock) → DES-003 ไม่เปลี่ยน

**(จ) Migration / backfill (Rev 6)**

- (ก)(ก2)(ค)(ง): ตาราง/คอลัมน์ใหม่แบบ nullable/default → ไม่มี backfill · DDL เป็น SQL มือ (ไม่มี EF Migrations — §27.4)
- (ก)(ก2) กับ DES-009 (Rev 7): ถ้า `Tbl_SubjectRoom`/`Tbl_RoomSetting` ออกก่อน DES-009 แถวที่สร้างจะมี `sTermID` NULL (ทั้งปี) และถูก backfill ตาม §27.5 (จ) ข้อ 3 เป็น **เทอมแรกของปี** → เทอมอื่นของปีนั้นเริ่มโดยไม่มี mapping/ค่าห้อง (K = 1, ไม่มีผู้ดูแล) หลัง backfill — ผลที่ต้องแจ้งคนในรายงาน backfill (ขั้น 4) ไม่ใช่การคัดลอกให้อัตโนมัติ · ถ้าออกพร้อม/หลัง DES-009 ทุกแถวใหม่ต้องมี `sTermID` (BR-22) และไม่มี backfill
- (ข): **M1 — ไม่แปลง ไม่ backfill** (ยืนยันธุรกิจ — OQ-16 ข ปิด 2026-09-28): คอลัมน์ใหม่ default 0 = ไม่จำกัด จนกว่าผู้ใช้กรอกค่าใหม่เป็นชั่วโมง · ค่าเดิม `nMaxTeachingPeriodPerDay` ไม่ถูกแปลงและไม่ถูกอ่านหลัง cutover · M2/M3 ตกไป · ผลที่ต้องแจ้งคน: เพดานที่ทุกโรงเรียนตั้งไว้หมดผลทันทีที่ cutover — SA เสนอรายงานรายชื่อ (โรงเรียน, ปี) ที่เคยตั้งเพดานไว้เพื่อใช้สื่อสารผู้ใช้ก่อน deploy (เอกสารประกอบการสื่อสาร ไม่ใช่ขั้น migration)

**27.7 Target data model ของ Rev 8 — `Data/schema: changed` · รอ schema confirmation จากคน**

> **สถานะ (Rev 9): (ก) schema ยืนยันโดยผู้ใช้แล้ว — ยังไม่มีคอลัมน์ใดถูกแก้จริง (DDL เป็นงาน `devops`)** · (ข) ไม่มี DDL · DES-018 และ DES-020 **ไม่มี DDL**

**(ก) DES-019 — ความเข้มข้นต่อตาราง: `Tbl_Timetable` + 1 คอลัมน์ (Rev 9 — schema ยืนยันโดยผู้ใช้ 2026-09-29)**

| คอลัมน์ | ชนิด | ความหมาย |
|---|---|---|
| `nCourseIntensity` | smallint NULL | ระดับ L ของตารางนี้: 0 = ไม่กระจาย, 1 = พยายามกระจายวิชาหนัก, 2 = พยายามสลับหนัก-เบา (BR-78) · **NULL = 0** |

- DDL (SQL มือ — §27.4; `devops` รัน): `ALTER TABLE "Tbl_Timetable" ADD COLUMN "nCourseIntensity" smallint NULL;` · model `Tbl_Timetable.cs` + `int? nCourseIntensity`
- **ไม่ backfill** (ยืนยัน) — ตารางเดิม NULL · `Tbl_Setting.nCourseIntensity` **คงไว้ ไม่ลบ** (ยืนยัน) — ใช้เป็นค่า prefill ของตารางใหม่เท่านั้น
- ข้อขัดที่แก้: as-built เก็บต่อ (โรงเรียน, ปี) (EVD-096) แต่คำตอบธุรกิจ = ต่อตาราง · ไม่มีคอลัมน์ความหนักรายวิชา (ระบบคำนวณเท่านั้น — BR-77) · ถ้า DES-009 ออกพร้อมกัน ไม่มีผลเพิ่ม (คอลัมน์อยู่บนตารางราก `Tbl_Timetable`)

**(ข) DES-021 — ลบ legacy (Rev 9: ไม่มี DDL)**

- ผู้ใช้ตัดสินใจ 2026-09-29: **ไม่ DROP `Tbl_TeachingSchedule`** — ตารางและข้อมูลคงอยู่ (REQ-020 AC-059) · ลบเฉพาะโค้ด (§46) · คอลัมน์เก่า `Tbl_Timetable.nTeachingScheduleID` (ถ้ามีใน production — EVD-112) ก็ไม่ถูกแตะ · schema confirmation ของส่วนนี้ **หมดความจำเป็น (moot)** · ข้อความฉบับ Rev 8 อยู่ใน ประวัติ Git (`archive/pre-v3-unify`)

---

## Change Log

- **Fallback:** as-built: backend ไม่มี authorization ใด ๆ (`[Authorize]` ถูก comment — WebAPIController.cs:31, CORS AllowAnyOrigin/AnyMethod/AnyHeader — Startup.cs:48-53, ทุก endpoint เชื่อ `nSchoolID/nTeacherID` จาก client) และ **ห้ามถือว่ามีชั้น gateway คุม** (OQ-1 ปิด) — endpoint ใหม่ใด ๆ ห้ามถูกปล่อย production ก่อน DES-018 ทำงาน · การแก้ไขเป็นไปตาม DES-018 เท่านั้น (ไม่แก้สัญญา as-built นี้)

- 2026-10-11 — เพิ่ม pointer หัว §27.6: สำเนา Rev 6/7 (TRoom/C2) เป็นประวัติ; active = data-model §27.6 + DES-013 (TClass/TClassSetting) ตามคำสั่ง jtrp98

- 2026-10-07 — Migrated to split layout

---

## DES-006 — 28. Timetable Generation Architecture

- **Fallback:** งบ backtrack 3,000 step ต่อ attempt × 5 attempts (CP_MAX_ATTEMPTS) หมดแล้ววิชาใดยังไม่ได้วาง = ปล่อยว่าง (shortfall) — ระบบเลือก attempt ที่วิชาค้างน้อยสุด ช่องว่างให้ผู้ใช้จัดมือ ทุก move ผ่านกติกาเดียวกับ solver (validateDrop ตรวจซ้ำ 2 ชั้น) · solver yield ให้ browser วาดทุก 200 iteration บน main thread (ไม่มี Web Worker — YIELD_EVERY = 200)

**28.1 "AI" คืออะไรจาก code จริง:** ไม่มี AI/LLM/ML ทั้งสองฝั่ง (grep ยืนยัน backend และ timetable tree) — "AI Generate" คือ **CSP solver แบบ constraint programming รันใน browser** ที่ไฟล์เดียว `use-timetable-generation.ts` (822 บรรทัด); algorithm ที่ active คือ CP (`handleCpGenerate`, default ที่ `generationAlgorithmRef = "cp"`); มี greedy fill (`handleAiGenerate`) เหลือเป็น dead code (D33) ความสามารถ AI จริงของผลิตภัณฑ์ (OCR/kruai import) อยู่โมดูล `/academic` — คนละระบบ (§22)

**28.2 ผัง flow การ generate (จาก code):**

```mermaid
flowchart TD
    A["Input: วิชา-ครูที่ผู้ใช้ยืนยันจาก Schedule Summary<br/>+ template คาบ → กริดว่างต่อห้อง"] --> B["Preparation — buildGenerationBase ต่อ attempt<br/>structuredClone กริด · shuffle วิชา + sort จำนวนครูน้อยไปมาก<br/>seed ช่องที่มีอยู่และช่องล็อกเข้าโควตา<br/>โหลด conflict data: ตารางอื่นของปี + เวลาไม่ว่างกลุ่มครู"]
    B --> C["Fixed placement — Link Subject ที่ตรึงไว้ วางก่อนเสมอ<br/>เขียนทับของเดิมได้ (คืนสถิติครูของช่องเดิม)<br/>วันที่คาบไม่พอตามลำดับ = ข้ามวันนั้น"]
    C --> D["CP loop — runCpAttempt<br/>MRV เลือกตัวแปรที่ทางเลือกน้อยสุด<br/>domain recompute ทุก call = forward checking<br/>value: shuffle + เหลือความจุวันมากสุดก่อน"]
    D --> E{"วางได้ตามกติกา?"}
    E -->|ได้| F["เขียน cell + อัปเดต occupancy/usedCounts"]
    E -->|ตัน| G["backtrack — งบ 3,000 step"]
    G --> D
    F --> H{"ครบโควตา หรือ งบหมด?"}
    H -->|ยังไม่จบ attempt| D
    H -->|จบ attempt| I{"attempt ยังไม่ครบ 5 และ shortfall > 0?"}
    I -->|ใช่ — เริ่มใหม่ด้วย shuffle ใหม่| B
    I -->|ไม่| J["เลือก attempt ที่วิชาค้างน้อยสุด<br/>apply ลงกริดจริง + bump render key"]
    J --> K["ผู้ใช้ตรวจ/ปรับมือ — ทุก move ผ่านกติกา §3.2<br/>ไม่มี UI แจ้งจำนวนวิชาค้าง (§16)"]
    K --> L["Save → POST /api/timetable/set-all<br/>→ backend Timetable/Set — snapshot jsonb (D26: success modal เสมอ)"]
```

- Solver **async แบบ cooperative**: `YIELD_EVERY = 200` iteration → `setTimeout(0)` ให้ browser วาด spinner — main thread เดียว **ไม่มี Web Worker** (use-timetable-generation.ts:647-655)
- วิชาที่**ถูกตัดจากการจัดอัตโนมัติ**: ไม่มีครูผู้มีคุณสมบัติ หรือโควตา 0 — เหลือให้วางมือ/ผูกด้วย link subject เท่านั้น (:205-207)
- Gate ก่อนยิง: `isConflictDataReady` (ตารางอื่น + เวลาไม่ว่างโหลดครบ) **และ** กริดทุกห้องพร้อม (:757-801)

**28.3 Constraint — แยก hard / soft / ไม่บังคับ:**

| ประเภท | Constraint | บังคับที่ไหน |
|---|---|---|
| Hard | ครูไม่เกินเพดานคาบ/วัน — ลำดับ: รายคน > apply-all−ยกเว้น > ไม่จำกัด (page.tsx:203-210) | solver + validateDrop |
| Hard | ครูไม่เกินคาบต่อเนื่องไม่พัก (รายคนทับ global, เทียบด้วยนาทีจริง) | solver + validateDrop |
| Hard | ครูไม่ชน**ตารางอื่นที่บันทึกแล้วของปีเดียวกัน** — เทียบเวลาจริง start/end ข้าม template (externalBusyRanges) | solver + validateDrop |
| Hard | ครูไม่สอนในสล็อตที่กลุ่มครูปิด (`isOn=false`) | solver + validateDrop |
| Hard | ครูไม่สอน 2 ห้องพร้อมกัน — ยกเว้น link subject กลุ่มเดียวกัน (นับเป็นสล็อตเดียว) | solver (hasSlotConflict) + validateDrop |
| Hard | วิชาไม่เกินโควตา periods/week และ max/วัน รายห้อง | grid + solver |
| Hard (ลำดับ) | Link subject: วางก่อนเสมอ เขียนทับได้ วันคาบไม่พอ = ข้าม | solver pre-placement (:365-461) |
| Soft (สุ่มได้) | ลำดับวิชา/ครู/ค่า value ถูก shuffle — ผลต่างกันได้แต่ละรัน แล้วเลือก attempt ดีสุด | solver |
| **ไม่บังคับ** | Class continuity (`jSetSubjectsClassContinuity`) และ `nCourseIntensity` — เก็บเท่านั้น ไม่มีใครอ่าน (D12) | — |
| **ไม่มีเลย** | Scoring/ranking นอกจาก shortfall · validation หลัง generate · completeness check · conflict detection ฝั่ง server · retry อัตโนมัติหลัง save | — |

> **Rev 5 (target — ยังไม่ implement; ตารางข้างบนยังเป็น as-built):** แถว "ครูไม่เกินเพดานคาบ/วัน" → DES-014 (นาที/วัน + นาที/สัปดาห์, 2 ระดับ) · แถว "ไม่บังคับ: Class continuity" → DES-012 (hard constraint แบบบล็อก; `nCourseIntensity` ยังไม่บังคับ) · hard ใหม่: ห้องไม่ชนข้ามตารางของปี → DES-013 · ตัวกรองวิชาก่อน solve (ตัดเงียบ) → DES-011 (บล็อกแทน) · แหล่งสิทธิ์ห้องของครู (`teacherEligibleClassesMap`) → DES-015 · ทุกข้อต้องบังคับทั้ง solver และ validateDrop ด้วยฟังก์ชันร่วมตัวเดียว (R5)

> **Rev 6 (target — ต่อจากหมายเหตุ Rev 5):** ห้อง: จาก "ไม่ชน" เป็น **ไม่เกินความจุ นับรวมการใช้ห้องใน `/academic`** (DES-013) — การใช้ห้องของ `/academic` เป็นส่วนหนึ่งของ conflict data (gate `isConflictDataReady` — BR-57) · continuity: ห้ามข้ามพัก, วางเป็นบล็อกเต็มเท่านั้น, เพดานต่อเนื่องครูชนะ (DES-012) · เพดานครู: ชั่วโมงเต็ม (DES-014) · hard ใหม่: กลุ่มวิชาห้ามชนกันเอง (DES-017 — **ยังไม่บังคับ** จนกว่า OQ-25 ตอบ)

> **Rev 7 (target — ต่อจากหมายเหตุ Rev 6):** กลุ่มวิชา (DES-017) ขอบเขตยืนยันแล้ว = G2 (ชุดเดียวกับ BR-17) รหัสเดียวกันต่างห้องเรียนชนเฉพาะเมื่อครูคนเดียวกัน — **บังคับเมื่อ implement** (หมายเหตุ "ยังไม่บังคับ" ข้างบนหมดผล) · hard ใหม่: วิชาที่ใช้ห้องที่มีครูผู้ดูแลในหน่วย (ปี, เทอม) ต้องสอนโดยผู้ดูแลเท่านั้น (DES-013 BR-71) — ทำงานเป็นตัวกรองสิทธิ์ครูในจุด eligibility เดียวกับ DES-015 · ความจุห้องอ่านจากค่าของ (ปี, เทอม) ของตาราง (BR-54)

> **Rev 8 (target — ต่อจากหมายเหตุ Rev 7):** แถว hard "ครูไม่ชนตารางอื่นที่บันทึกแล้วของปีเดียวกัน" → **เทอมเดียวกัน** (BR-17a — §34.3) เมื่อ DES-009 ใช้งาน · แถว "ไม่บังคับ: `nCourseIntensity`" → **soft** (DES-019 — ไม่ปฏิเสธการวาง, ไม่ backtrack, ใช้ใน value ordering + เลือก attempt รองจาก shortfall) · แถว "ไม่มีเลย: scoring นอกจาก shortfall" → shortfall ถูกแสดงผู้ใช้ทุกครั้ง (DES-020) + intensity violation เป็นเกณฑ์รอง

**28.4 Manual override / failure handling:**

- มือ: ลากวาง, กดค้าง 500 ms เข้าโหมดสลับ (ตรวจทั้งสองทิศ), `AddCourseModal` เพิ่ม/เปลี่ยน (กลไกล็อกช่องอยู่ที่นี่ — `locked` flag), Regenerate (สร้างกริดเปล่า **คงช่องล็อก**), Clear All (**ลบล็อกด้วย — D34**); ล็อกไม่ persist (D16)
- ทุก move ผ่านกติกาเดียวกับ solver (ตรวจซ้ำ 2 ชั้น: ในกริด + `validateDrop` ของหน้า) — ผิด = modal แดงอธิบายเหตุผล
- ล้มเหลวบางส่วน: หมดงบ backtrack → วิชาค้าง (shortfall) → เลือก attempt ที่ค้างน้อยสุด → ช่องว่างให้จัดมือ; **ไม่มีการแจ้ง shortfall เป็นตัวเลข**
- Save: ไม่ตรวจความครบ, success modal ขึ้นเสมอ (D26) — ตารางยังวางไม่ครบบันทึกได้โดยไม่มีเตือน

> path ด้านล่างสัมพัทธ์กับ repo frontend `sb-tech-upgrade-web-system` @ `a2c9138d49602f49f50f860f038308089be10c0f` (solver รันทั้งหมดใน browser — ฝั่ง server ไม่มีการคำนวณตารางใด ๆ ตาม DES-005)

---

---

## DES-007 — 29. Settings → Generation Influence Map (ความสัมพันธ์ settings กับ generate/validate)

- **Fallback:** setting/กติกาทั้งหมดถูกอ่านตอนเปิดหน้า generate เท่านั้น — Generate หรือลากวางต้องรอ `isConflictDataReady` (ตารางอื่นของปี + เวลาไม่ว่างกลุ่มครูโหลดครบ) และกริดทุกห้องพร้อม · แก้กติกาขณะเปิดหน้าอยู่ไม่มีผลกับ session นั้น ต้องเปิดหน้าใหม่ · ตารางที่บันทึกแล้วไม่ re-validate ด้วยกติกาใหม่ (snapshot) · `nCourseIntensity` และ `jSetSubjectsClassContinuity` เก็บเท่านั้น ไม่มีผล (D12)

| ตั้งที่หน้า | Persist ที่ | ผลต่อ Generation | ผลต่อ Manual Edit | หมายเหตุ |
|---|---|---|---|---|
| create-class-period: template | `Tbl_ClassPeriod.jPeriodConfig` | โครงกริดทั้งหมด (วัน/คอลัมน์/เวลา) + เพดานสล็อตต่อห้อง | โครงกริดที่ลากวาง | server ตรวจ OverlappedTimeRanges (VR-1) |
| settings: เพดานคาบ/วัน + รายคน + ยกเว้น | `Tbl_Setting` | hard constraint ต่อครูต่อสล็อต | เดียวกัน (`getEffectiveMaxPeriod`) | ลำดับความสำคัญ BR-8 |
| settings: คาบต่อเนื่องไม่พัก | `Tbl_Setting` | hard constraint ต่อครู | เดียวกัน | มีผลเสมอ (BR-9) |
| settings: homeroom flags | `Tbl_Setting` | กำหนด `teacherEligibleClassesMap` (ครูไหนสอนห้องไหน) | เดียวกัน | ม.ต้น/ม.ปลาย filter ค่าเดียวกัน (D18) |
| settings: `nCourseIntensity` | `Tbl_Setting` | **ไม่มีผล (D12)** | ไม่มี | เก็บไว้อย่างเดียว |
| subject-settings: continuity | `Tbl_Setting.jSetSubjectsClassContinuity` | **ไม่มีผล (D12)** | ไม่มี | เก็บไว้อย่างเดียว |
| subject-settings: link subjects | `Tbl_LinkSubjectSetting(+Detail)` | pre-placement สูงสุด เขียนทับได้ | ช่อง `isLinkedSubject` ห้ามแตะ/สลับ | บังคับทั้ง generate และวางมือ |
| manage-timetable: กลุ่มครู + เวลา `isOn=false` | `Tbl_TeacherGroup` | hard: ครูไม่ว่างช่วงนั้น | เดียวกัน | แสดงเป็น unavailable ในมุมมองรายครู |
| manage-timetable: ครูที่ปรึกษา | `Tbl_TeacherClassAssignment` | แหล่งคุณสมบัติครู (eligible classes + วิชาที่รับผิดชอบ) | เดียวกัน | get-by-class |
| ตารางอื่นของปีเดียวกัน (บันทึกแล้ว) | `Tbl_TimetableClass` jsonb | hard: กันชนข้ามตารางด้วยเวลาจริง | เดียวกัน | โหลดครั้งเดียวตอนเปิดหน้า |

> **Rev 8 (target):** แถว `nCourseIntensity` → ค่า **ต่อตาราง** บน `Tbl_Timetable` (§27.7 ก) มีผลแบบ soft (DES-019) · แถว "ตารางอื่นของปีเดียวกัน" → เทอมเดียวกัน (BR-17a)

**จังหวะการอ่าน:** setting/กติกาทั้งหมดถูกอ่าน**ตอนเปิดหน้า generate** เท่านั้น — แก้กติกาขณะเปิดหน้าอยู่ไม่มีผลกับ session นั้น และตารางที่บันทึกแล้วไม่เคยถูก re-validate ด้วยกติกาใหม่ (snapshot — §15)

> path ด้านล่างสัมพัทธ์กับ repo frontend `sb-tech-upgrade-web-system` @ `a2c9138d49602f49f50f860f038308089be10c0f` (ค่าที่ persist ในตารางฝั่ง A ผูกกับ entity ตาม DES-004)

---

## 30. Important Sequence Flows

- **Fallback:** setting/กติกาทั้งหมดถูกอ่านตอนเปิดหน้า generate เท่านั้น — Generate หรือลากวางต้องรอ `isConflictDataReady` (ตารางอื่นของปี + เวลาไม่ว่างกลุ่มครูโหลดครบ) และกริดทุกห้องพร้อม · แก้กติกาขณะเปิดหน้าอยู่ไม่มีผลกับ session นั้น ต้องเปิดหน้าใหม่ · ตารางที่บันทึกแล้วไม่ re-validate ด้วยกติกาใหม่ (snapshot) · `nCourseIntensity` และ `jSetSubjectsClassContinuity` เก็บเท่านั้น ไม่มีผล (D12)

> DES-006, DES-008 — traceability: sequence ทั้งสองเดินตามกลไก generate ใน DES-006 และเส้นทาง integration ใน DES-008

**30.1 สร้างตารางใหม่: Generate + Save (happy path พร้อมจุดล้มเหลว):**

```mermaid
sequenceDiagram
    actor U as ผู้ใช้
    participant P as manage-teaching-schedule
    participant S as Solver (client)
    participant X as Next Proxy /api/*
    participant B as WebAPIController

    U->>P: ตั้งชื่อ + เลือกหลักสูตร + template (Modal)
    P->>X: GET curriculum-plans, plan/subjects, teacher-class-assignment/get-by-class
    X->>B: GET School/... , TeacherClassAssignment/GetTeachersByClass
    B-->>P: วิชา-ครู + คุณสมบัติครู สร้างเป็น maps
    U->>P: ติ๊กเลือกวิชา (Schedule Summary) ยืนยัน
    P->>X: GET timetable/get-all-by-year + teacher-group/get-all (conflict data)
    U->>P: กด AI Generate
    P->>S: beginGeneration — รอ conflict data + กริดพร้อม
    S->>S: 5 attempts × link placement → CP MRV/backtrack งบ 3,000 (yield ทุก 200)
    S-->>P: apply ผล attempt ที่ shortfall ต่ำสุด
    U->>P: ปรับมือ (ลาก/สลับ/ล็อก) — ทุก move ตรวจกติกา
    U->>P: Save
    P->>X: POST /api/timetable/set-all
    X->>B: POST /WebAPI/Timetable/Set
    B->>B: upsert Tbl_Timetable → sync Tbl_TimetableClass (soft-delete ห้องที่หาย) — ไม่มี transaction (D29)
    B-->>P: {status, message, data}
    Note over P: แสดง success modal เสมอ — ไม่อ่าน status (D26)
    P->>U: router.push /timetable/{year}
```

**30.2 แก้ไขตารางเดิม (Restore):**

```mermaid
sequenceDiagram
    actor U as ผู้ใช้
    participant Y as /timetable/[year]
    participant P as manage-teaching-schedule
    participant X as Next Proxy
    participant B as WebAPIController

    U->>Y: กดแก้ไข
    Y->>Y: localStorage nScheduleID=id, nYear
    Y->>P: push manage-teaching-schedule
    P->>X: GET timetable/get + class-period/get
    X->>B: GET Timetable/Get, ClassPeriod/Get
    B-->>P: snapshot jsonb + template (ไม่เจอ = status 1 + null — D15)
    P->>P: สร้างกริดจาก template → จับคู่เซลล์ด้วย sStartTime รายวัน<br/>เก็บฟิลด์ดิบครบ (detailId, รหัส SB, เครดิต) เพื่อ round-trip
    P->>X: GET setting/get + get-by-class + plan subjects (โหลดคุณสมบัติครูใหม่ — silent catch)
    P-->>U: กริดพร้อม Generate/แก้ต่อ
```

(4 หน้าตั้งค่าเป็น CRUD ตรง — รายละเอียดอยู่ §3 Flow A และ §5 ไม่ซ้ำด้วย diagram)

---

---

## DES-008 — 31. Dependency & Integration Map

- **Fallback:** proxy แนบ `Authorization` + `sblanguage` ทุก call แต่ปิด TLS verification (D19 — `rejectUnauthorized: false`) และไม่มี timeout (D27) — backend ค้าง = call ค้างไม่มีวันจบ · `BACKEND_URL` = โดเมน dev ทั้ง dev และ production (D17 — ยอมรับชั่วคราว, OQ-4) · เมื่อ DES-018 ใช้งาน backend ปลายทางนั้นต้อง verify token ของ production ได้ (R32) · Master DB และ Huawei OBS ลงทะเบียนแต่ไม่ถูกใช้โดย WebAPI (dead wiring — D22; Master DB จะถูกใช้ถ้า DES-018 เลือก P2)

| ขอบ | Direction / ข้อมูล | ถ้าล้มเหลว |
|---|---|---|
| `/timetable` routes → Next proxy → WebAPIController | JSON `{status,message,data}` + Authorization + sblanguage | หน้าโหลดไม่ได้/เขียนไม่ได้ — หลายจุดล้มเหลวเงียบ (D5, D26) |
| WebAPIController → PostgreSQL AITimeTable | CRUD ทุกตาราง `Tbl_*` (EF Npgsql, sync) | ทั้งโมดูลใช้ไม่ได้ — single point of failure |
| WebAPIController → PostgreSQL JabjaiSchoolSingleDB (อ่าน) | ปี/เทอม/ระดับ/ห้อง/ครู/วิชา/หลักสูตร/แผน | หน้า generate สร้าง catalog ไม่ได้; หน้าตั้งค่าบางส่วนยังทำงาน |
| Next proxy → backend (ชั้นกลาง) | ส่งต่อทุก call — TLS verify ปิด (D19), ไม่มี timeout (D27), URL dev hardcoded (D17) | call ค้างไม่จบ / ต่อ environment ผิด |
| MenuController → sbapi.schoolbright.co/api/menu | เมนูกลาง (Sidebar inject 5 รายการเมื่อได้กลุ่ม Academic id "22") | เมนูหาย — ไม่กระทบ logic ตาราง |
| (อย่าปน) /academic → kruai + api-grade OCR/AI | ของโมดูล academic — ไม่มี route ใดใน /timetable เรียก | ไม่กระทบโมดูลนี้ |

Internal dependencies (frontend): manage-teaching-schedule พึ่งข้อมูลจาก 4 หน้าตั้งค่า**ทางอ้อมผ่าน API เท่านั้น** (ไม่มี coupling ใน code); shared components: TimetableGrid/TimetableCell, ManageTimeModal, SuccessModal, modals ของ create-teaching-schedule; logic ที่ duplicate กระจายตาม §25.3

> path `src/…` สัมพัทธ์กับ repo frontend `sb-tech-upgrade-web-system` @ `a2c9138d49602f49f50f860f038308089be10c0f` · path `AITimeTableBackend/…` สัมพัทธ์กับ repo backend `sb-api-academic-timetable-ai` @ `6d997a336feac50828aa84383437dfabe05566bc`

> **Rev 8:** §21 ข้อ 4 (= OQ-4) ปิดเป็น **การตัดสินใจชั่วคราว** 2026-09-29 — production ชี้ `dev-service-academic-timetable-ai.schoolbright.co` ต่อไป **ไม่ต้องออกแบบกลไก override ในตอนนี้** · D17 = **ความเสี่ยงที่ยอมรับชั่วคราว (R32)** — ทบทวนเมื่อมี prod backend (ไม่มีกำหนด — ห้ามเดาวันที่) · ข้อความ Fallback/Material ambiguity ฉบับก่อนอยู่ใน ประวัติ Git (`archive/pre-v3-unify`)

> ความกำกวม (รายละเอียด — Rev 10): OQ-4 ปิด (ตัดสินใจชั่วคราว) 2026-09-29

---

## Modules

- **Fallback:** proxy แนบ `Authorization` + `sblanguage` ทุก call แต่ปิด TLS verification (D19 — `rejectUnauthorized: false`) และไม่มี timeout (D27) — backend ค้าง = call ค้างไม่มีวันจบ · `BACKEND_URL` = โดเมน dev ทั้ง dev และ production (D17 — ยอมรับชั่วคราว, OQ-4) · เมื่อ DES-018 ใช้งาน backend ปลายทางนั้นต้อง verify token ของ production ได้ (R32) · Master DB และ Huawei OBS ลงทะเบียนแต่ไม่ถูกใช้โดย WebAPI (dead wiring — D22; Master DB จะถูกใช้ถ้า DES-018 เลือก P2)

> DES-001 — traceability: การจัดกลุ่มต่อไปนี้สรุปจาก §4 Feature Catalog และตารางความครอบคลุมใน §33 เท่านั้น (การแบ่ง phase/task เป็นของ Plan — ยังไม่มี plan.md)

| Module | ครอบคลุม | อ้างอิงในเอกสาร |
|---|---|---|
| Module A — ตั้งค่ากติกาของปีการศึกษา | F1–F6: settings, subject-settings, create-class-period, manage-timetable (กลุ่มครู + ครูที่ปรึกษา) | §3 Flow A, §5.2–5.5, DES-007 |
| Module B — สร้าง/จัดการตารางสอน | F7–F11: รายการตารางของปี, Generate (CP solver), ปรับมือ, บันทึก, export | §3 Flow B–D, §5.6–5.7, DES-003, DES-006 |
| Module C — ฐานรากที่ใช้ร่วมทั้งโมดูล | F12 (ปีการศึกษาเป็นศูนย์กลางการเข้าถึง) + ชั้น proxy/backend/data ที่ทุกหน้าเรียกผ่าน | §13, §25, DES-004, DES-005, DES-008 |
| **Module D — มิติภาคเรียน + การคัดลอกข้ามเทอม-ปี** *(Rev 4 — ยังไม่ implement)* | REQ-012 (เปลี่ยนหน่วยการทำงานเป็น (โรงเรียน, ปี, เทอม) ทั้งโมดูล → กระทบทุก feature ของ Module A/B/C), REQ-013 (copy กติกา/ตาราง) | §27.5, §34 (DES-009), §35 (DES-010), §13 หมายเหตุ Rev 4, D36–D37, R13–R18 · Rev 5: §35.7 (5 จุดเข้า), D45, R25 · Rev 6: §35.8 (แทนที่ทั้งหมด/บล็อก/คัดลอกบางส่วน/เลือกบางตาราง), R29 |
| **Module E — กติกาการจัดตารางชุด UI redesign Phase 2** *(Rev 5/6 — ยังไม่ implement)* | REQ-014 (บล็อก Generate), REQ-015 (continuity บังคับจริง + กลุ่มวิชา), REQ-016 (ห้องประจำวิชา + ความจุ + ครูผู้ดูแลห้องเป็นข้อบังคับ + ค่าห้องต่อปี/เทอม + นับการใช้ห้องของ `/academic`), REQ-017 (เพดานชั่วโมงเต็ม), REQ-018 (ครูประจำชั้นจำกัดห้อง) — กระทบหน้า settings/subject-settings ของ Module A (+ หน้าตั้งค่าห้องที่ตำแหน่งยังไม่กำหนด — OQ-31 ค) และ solver + validateDrop ของ Module B · ส่วน REQ-016 มี read ข้ามระบบไป Service Academic และผูก Module D (ค่าห้องต่อเทอม) | §36–§40 (DES-011–DES-015), §42 (DES-017), §27.6 (ก–ค), D38–D44, D46–D48, R20–R24, R26, R30, R31 |
| **Module F — ส่งตารางเข้า `/academic`** *(Rev 5/6 — ยังไม่ implement · cross-backend)* | REQ-019 (ปุ่ม "ใช้งานตารางสอน" → Service Academic: แทนที่ทั้งหมดต่อ (ห้องเรียน, เทอม), หลายชุดต่อครั้ง, `isActive` เป็น gate, บันทึกผลการส่ง) — บันทึกผลการส่งถูกใช้ย้อนโดย Module E (BR-56) | §41 (DES-016), §27.6 (ง), §22 หมายเหตุ Rev 5/6, D47, R19, R27, R28 |
| **Module G — ความปลอดภัยของ API** *(Rev 8/9 — ยังไม่ implement · cross-cutting)* | OQ-1/req OQ-29: Bearer JWT ของระบบ SB, tenant binding, สิทธิ์เมนูต่อหน้า (401/402/403/404/422 — §43.2a) ครอบทุก endpoint ของ backend (รวม endpoint ใหม่ของ Module D/E/F โดยอัตโนมัติ) · D17 ยอมรับชั่วคราว · (Rev 11) การแสดงเมนู Sidebar ตามสิทธิ์เดียวกัน — ไม่มีสิทธิ์ = แสดงแบบปิด (OQ-35) | §43 (DES-018), §47 (DES-022), DES-005/DES-008 หมายเหตุ Rev 8, D49, D50, D53, R32, R33 |
| **Module B (เพิ่ม Rev 8)** — ผลการ Generate | REQ-008 แจ้ง shortfall หลัง Generate (OQ-6) + REQ-002 ความเข้มข้นแบบ soft ต่อตาราง + สรุปผล (req OQ-30) | §45 (DES-020), §44 (DES-019), §27.7 (ก), D51, R34 |
| **Module H — เก็บกวาด legacy** *(Rev 8/9)* | OQ-5 / REQ-020: ลบโค้ดที่อ้าง `Tbl_TeachingSchedule` + endpoint/proxy `Schedule*` (page-old หายแล้ว) — **ไม่ DROP ตาราง/ข้อมูล** (Rev 9) | §46 (DES-021), §27.7 (ข), D52, R35 |

---

## Risks & Dependencies

- **Fallback:** proxy แนบ `Authorization` + `sblanguage` ทุก call แต่ปิด TLS verification (D19 — `rejectUnauthorized: false`) และไม่มี timeout (D27) — backend ค้าง = call ค้างไม่มีวันจบ · `BACKEND_URL` = โดเมน dev ทั้ง dev และ production (D17 — ยอมรับชั่วคราว, OQ-4) · เมื่อ DES-018 ใช้งาน backend ปลายทางนั้นต้อง verify token ของ production ได้ (R32) · Master DB และ Huawei OBS ลงทะเบียนแต่ไม่ถูกใช้โดย WebAPI (dead wiring — D22; Master DB จะถูกใช้ถ้า DES-018 เลือก P2)

**32. Architecture Risks (จากหลักฐาน Current Architecture เท่านั้น)**

> Dependencies ของโมดูลอยู่ที่ §14 และ DES-008 — หัวข้อนี้ครอบคลุมฝั่งความเสี่ยง (R1–R12) และข้อเสนอแนะ 32.1 ที่ยังรอการตัดสินใจ

| # | Risk | หลักฐาน | ผลกระทบ |
|---|---|---|---|
| R1 | **Security boundary ไม่มีจริงใน app layer** — endpoint เชื่อ id จาก client, CORS เปิดหมด, secrets commit ใน repo | D1, D28 | ถ้าไม่มี gateway คุมจริง = อ่าน/เขียนข้ามโรงเรียนได้ (`Needs Confirmation` §21.1) |
| R2 | **Write ไม่ atomic + ไม่มี unique index** | D29, D11, D31 | ข้อมูลครึ่งก้อน/แถวซ้ำ — โดยเฉพาะ full-replace กติกาวิชา และบันทึกตาราง (พ่อ save แล้วลูกพัง) |
| R3 | **Save ตารางแจ้งผลเท็จ** | D26 | งานหายทั้งชุดทั้งที่ผู้ใช้เห็น "สำเร็จ" — ความเสี่ยงธุรกิจสูงสุดฝั่ง UX |
| R4 | **Compute ทั้งหมดบน client main thread** (yield แต่ไม่มี Worker) | §28.2 | ตารางใหญ่/เครื่องอ่อน = ช้า/กระตุก — เพดานขนาดโรงเรียนผูกกับเครื่องผู้ใช้ |
| R5 | **กติกา duplicate หลายชั้น** (solver / validateDrop / grid) + logic เล็กซ้ำกระจาย | §25.3 | แก้กติกาเดียวต้องแก้หลายไฟล์พร้อมกัน — เสี่ยงกติกาเหลื่อมกัน |
| R6 | **ค่าที่ผู้ใช้ตั้งแต่ไม่มีผล** (continuity, intensity) | D12 | ผู้ใช้เชื่อว่าระบบบังคับ — ตารางออกมาไม่ตรงความคาดหวัง |
| R7 | **ไม่มีตรวจความครบก่อนบันทึก + ตารางเก่าไม่ re-validate** เมื่อกติกา/ข้อมูลหลังเปลี่ยน | §28.4, §29 | ตารางเสียเงียบ ๆ — ไม่มีกลไกใดรู้ |
| R8 | **Response contract ไม่สม่ำเสมอ** (เมิน status / เช็คไม่ครบ / รูปแบบพิเศษ) ทั้งสองฝั่ง | D5, D14, D15, D26 | จุดผิดพลาดเงียบกระจายทั้งระบบ |
| R9 | **ชั้น proxy เปราะ** — ไม่มี timeout, TLS verify ปิด, URL dev hardcoded | D27, D19, D17 | call ค้าง / ต่อ production ผิด environment |
| R10 | **Performance ข้อมูล** — เปิดหน้า generate = อ่านตารางทั้งปีเป็น jsonb ทั้งก้อน + ไม่มี index บนเนื้อใน jsonb | §13, §18.8 | ยิ่งห้อง/ตารางเยอะ ยิ่งช้าทั้งโหลดและ solve |
| R11 | Backend instance sync-EF ไม่มี cache — throughput จำกัด | D35 | โดเมนนี้ผู้ใช้น้อย — ผลกระทบต่ำ-กลาง |
| R12 | **Maintainability: dead stack สืบทอด** (OBS, MasterDB, Messages, Schedule/Schedules legacy, greedy solver, page-old) | D21-D23, D32, D33, §26.2 | เข้าใจผิด/ต่อยอดผิด endpoint ได้ง่าย (พิสูจน์แล้วจาก D21, D23) |

**32.2 ความเสี่ยงของงาน REQ-012 / REQ-013 (เพิ่ม Rev 4 — ความเสี่ยงของ *แผน* ไม่ใช่ของ code ที่มีอยู่):**

| # | Risk | หลักฐาน / ที่มา | ผลกระทบ · การลด |
|---|---|---|---|
| R13 | **ชนิดคีย์เทอมผิด** — ถ้า implement เป็น `nTermID int` ตามที่หมายเหตุ requirement.md สมมติ จะ join `TTerm` (PK เป็น string) ไม่ติด | EVD-025 (Models/TTerm.cs:16), EVD-026 (:143 คืน `sTermID` เป็น string) | คืนค่าว่าง/รายการเทอมหายเงียบ ๆ ไม่มี error · ลด: ปิด SA-Q1 ก่อน implement |
| R14 | **Blast radius กว้าง + ไม่มีอะไรจับความผิด** — ต้องเติม filter เทอมทุกจุดอ่าน/เขียนใน 2 repo รวมชุด conflict data ของ solver ขณะที่กติกาถูก implement ซ้ำหลายชั้นอยู่แล้ว (R5) และฐานข้อมูล **ไม่มี FK/unique/check** ให้จับ | §25.3, DES-001 Fallback, §27.4 | ลืมจุดเดียว = ข้อมูลข้ามเทอมเงียบ ๆ = AC-026 fail โดยไม่มีสัญญาณ · ลด: ทำรายการจุดอ่าน/เขียนให้ครบใน §34.2 และให้ test-planner คุมด้วยเคสข้ามเทอมโดยเฉพาะ |
| R15 | **แถวซ้ำมากขึ้นตามจำนวนเทอม** — `Tbl_Setting` ไม่มี unique index (D11) และจะมี 1 แถวต่อ (school, year, term) | D11, §27.5 (ง) | setting ซ้ำ → generator อ่านแถวผิด · ลด: ทำ unique index พร้อมรอบเดียวกัน |
| R16 | **Migration ไม่มีเครื่องมือรองรับ** — ไม่มี EF Migrations, DDL เป็น SQL มือ, และ backfill ต้องข้าม 2 host จึง join ใน SQL ไม่ได้ | §27.4, EVD-032 | backfill ผิด/ไม่ครบ = ข้อมูลกำพร้า (AC-028 fail) · ลด: ลำดับ 5 ขั้นใน §27.5 (จ) + รายงานให้คนอ่านก่อนขั้นถัดไป |
| R17 | **copy ไม่เป็น atomic** — ไม่มี transaction ทั้ง repo (D29) และ pattern การ save ที่มีอยู่แจ้งผลเท็จ (D26) | D29, D26 | ชุดกติกาถูกคัดลอกครึ่งเดียวโดยผู้ใช้เห็นว่า "สำเร็จ" · ลด: §35.3 บังคับ transaction ใน write path ใหม่ + frontend ต้องอ่าน `status` |
| R18 | **id ของ school DB ไม่ portable ข้ามเทอม/ปี** — ห้องเรียนเป็นแถวต่อเทอม (`TTermSubLevel2.nTerm`) และหลักสูตรผูกปี (`TCurriculum.nYear`) | EVD-030, WebAPIController.cs:434, D36 | copy ตรง ๆ = ตารางปลายทางชี้ห้องของเทอมต้นทาง · ลด: §35.4 map ด้วย natural key + รายงานที่จับคู่ไม่ได้ (รอ OQ-10) |

> **§32.1 ข้อ 3 (transaction + unique index) เปลี่ยนสถานะเฉพาะจุด:** ยังเป็น "ข้อเสนอ" สำหรับ write path เดิมทั้งหมด แต่**กลายเป็นข้อบังคับภายในสัญญาใหม่ DES-010 เท่านั้น** (write path ใหม่ที่ยังไม่มีใครเรียก จึงไม่เปลี่ยนพฤติกรรมของเดิม) — ข้ออื่นใน §32.1 ยังรอการตัดสินใจตามเดิม

**32.3 ความเสี่ยงของงาน Rev 5 (REQ-013 ฉบับแก้, REQ-014..REQ-019 — ความเสี่ยงของ *แผน* ไม่ใช่ของ code ที่มีอยู่):**

| # | Risk | หลักฐาน / ที่มา | ผลกระทบ · การลด |
|---|---|---|---|
| R19 | **REQ-019 เขียนข้ามระบบเข้า `/academic` โดยไม่มี transaction ร่วม** — `/academic` เป็นต้นทางเวลาเข้าเรียน/สาย และ Service Academic เพิ่งเปลี่ยน route/field แบบ breaking 2 รอบ (spec changelog 17/8/2569) · Rev 6: ธุรกิจยืนยัน "แทนที่ทั้งหมด" รวมแถวที่คนสร้างเองใน `/academic` | EVD-064, EVD-067, EVD-068, EVD-076..EVD-078 | ส่งครึ่งชุด / ข้อมูลที่คนสร้างใน `/academic` หาย (โดยเจตนาที่ยืนยันแล้ว) / กระทบการเช็คชื่อ · ลด: BR-48 ผลรายห้องเรียน, BR-61 Preview→Confirm→Apply ทุกครั้ง, §41.4 (T1 หรือ T2 — ห้าม T3), บันทึกผลการส่ง, SA-Q6/SA-Q11/SA-Q12 ยืนยันกับเจ้าของ, รอบ `security` |
| R20 | **REQ-017 เปลี่ยนหน่วยของ hard constraint หลักใน 2 ชั้นที่ implement ซ้ำกัน** (solver + validateDrop — R5) · Rev 6: M1 ยืนยันแล้ว = เพดานเดิมทุกโรงเรียนหมดผลที่ cutover | EVD-056, EVD-057, D38–D40 | ผสมหน่วยในรุ่นเดียว = ตารางผิดกติกาเงียบ ๆ; ผู้ใช้ไม่รู้ว่าเพดานหาย = ตารางหลัง cutover ไม่มีเพดาน · ลด: ฟังก์ชันเพดานตัวเดียวใช้ทั้ง 2 ชั้น, cutover รุ่นเดียว (SA-Q8), รายงาน (โรงเรียน, ปี) ที่เคยตั้งเพดานเพื่อสื่อสารก่อน deploy |
| R21 | **สุญญากาศสิทธิ์สอนจาก REQ-018** — แหล่งสิทธิ์ห้องแหล่งเดียวถูกยกเลิกโดยไม่ migrate (AC-046a) · Rev 6: แหล่งแทน BR-41 ยืนยันแล้ว — ความเสี่ยงเหลือที่ลำดับการออกรุ่น | EVD-058, EVD-060, D44 | ทุกวิชาถูกบล็อก (คู่กับ DES-011) ถ้าตัดของเดิมก่อน BR-41 ทำงาน · ครูได้สิทธิ์กว้างขึ้น (ทุกห้องของแผน) จนกว่าตั้ง flag — ผลที่ธุรกิจยืนยัน · ลด: ห้ามตัดแหล่งเดิมก่อนแหล่งใหม่ทำงาน (DES-015 Fallback), DES-015 ก่อน/พร้อม DES-011 (SA-Q8) |
| R22 | **REQ-015 เปลี่ยนโมเดล solver จาก "ช่อง" เป็น "บล็อก"** บน main thread ที่มีงบ backtrack คงที่ (R4) · Rev 6: ห้ามข้ามพัก + เพดานต่อเนื่องครูชนะ ทำให้ domain ของบล็อกแคบลง | §28.2, DES-006 Fallback | shortfall เพิ่ม/ช้าลง; บาง config จัดไม่ได้เลย · ลด: คำเตือน config ก่อน Generate (BR-53), วัดผลกับข้อมูลโรงเรียนจริงก่อนปรับงบ |
| R23 | **REQ-016 เพิ่มมิติ conflict แบบนับความจุ ข้ามตาราง + ข้ามระบบ** + ชนิด id ห้องเดิมไม่ตรง + schema `TRoom` รู้จากเพียง dump ที่ล้าสมัย | D42, D24, D46, EVD-049, EVD-072 | conflict data ใหญ่ขึ้น (R10); การนับพร้อมกันต้อง sweep เวลาจริง (ช่วงทับกันบางส่วนข้าม template); เทียบ id ผิดชนิดคืนว่างเงียบ · ลด: key `sRoomID` string (§27.6 ก), ฟังก์ชัน `canUseRoom` ตัวเดียว (§38.3), SA-Q5 |
| R24 | **งาน frontend ที่ยังไม่ commit นำหน้าสัญญา** — UI ส่งฟิลด์ที่ backend ทิ้ง, ป้ายหน่วยไม่ตรงการบังคับ, panel/modal เป็น mock, กติกาจาก tooltip | D38–D43, D45 | ถูก merge ในสภาพ "หน้าจอเสร็จ" ทั้งที่กติกาไม่ทำงาน — ผู้ใช้เชื่อว่าระบบบังคับ (รูปแบบเดียวกับ R6) · ลด: SA-Q8, `qa-engineer` ตรวจกับสัญญา §36–§41 ไม่ใช่กับหน้าจอ |
| R25 | **คัดลอกรายเมนู (REQ-013 ฉบับแก้) ทำให้ id อ้างลอย / ทับคอลัมน์ของอีกเมนู** — `Tbl_Setting` แถวเดียวถือ 2 เมนู; link subject และกลุ่มครูผูก template | §35.7, EVD-039 | ปลายทางมีกติกาที่ชี้ template ที่ไม่มี → Generate เพี้ยนเงียบ · ลด: partial-column update, รายงานใน Preview, Rev 6: template ที่อ้างหาย = บล็อกทั้งหมด (BR-67 — ยืนยันธุรกิจ) |
| R26 | **การนับห้องพึ่งระบบอื่นแบบสด** — ความพร้อมของ Service Academic (maintenance 503) และสัญญาที่เปลี่ยนแบบ breaking กลายเป็นเงื่อนไขของการ Generate | D46, D47, EVD-074 | `/academic` ล่ม = Generate ไม่ได้และวางมือวิชาที่มีห้องไม่ได้ (BR-57 fail-closed) · ลด: endpoint เดียวต่อเทอม (X2), ข้อความเหตุผลชัด, วิชาไม่มีห้องยังวางมือได้, SA-Q10 |
| R27 | **นับการใช้ห้องซ้ำกับสำเนาของตัวเองใน `/academic`** หลังส่งตาราง (REQ-019) | BR-56, §41.4 | ห้อง K=1 วางวิชานั้นไม่ได้อีกเลย / ความจุเต็มเท็จ · ลด: บันทึก `scheduleId` ที่ส่ง + ตัดออกตาม BR-56; บันทึกผลล้มเหลว → นับเข้ม ไม่หละหลวม · ต้องออก DES-016 (บันทึกผล) ก่อน/พร้อม DES-013 ส่วน (ค) (SA-Q8) |
| R28 | **"แทนที่ทั้งหมด" ใน `/academic` ไม่ atomic บน API ที่มีวันนี้** | EVD-076..EVD-078, D47 | T2 ค้างครึ่งทาง = แถวเก่า+ใหม่ซ้อนกันชั่วคราว (การเช็คชื่อ/รายงานของห้องเรียนนั้นเพี้ยนจนส่งซ้ำ) · ลด: T1 (ต้องมีเจ้าของสร้าง), ไม่งั้น T2 ที่ลู่เข้า + สถานะ `Partial` ชัดเจน, **ห้าม T3**, SA-Q12 |
| R29 | **คัดลอกรายเมนูแบบแทนที่ทั้งหมด ทำให้ของปลายทางนอก scope อ้าง template ที่ถูกลบ** — ระบบไม่มีการกันลบ template ที่ถูกใช้ (§5.4) | §35.8 BR-70 | ปลายทางมีกลุ่มครู/link/ตารางที่ชี้ template ที่ไม่มี · ลด: **บล็อก `DependentsWouldBeOrphaned` (ยืนยันธุรกิจ OQ-28 ก — 2026-09-29)** · ความเสี่ยงที่เหลือเป็นภาระผู้ใช้: ต้องแก้/ลบ dependents ที่ปลายทางก่อนคัดลอกโครงคาบเรียน — Preview ต้องแสดง `lstDependents` ครบพร้อมชื่อ (งาน UX) |
| R30 | **กลุ่มวิชาเป็น hard constraint ข้ามห้องเรียนและข้ามตาราง (G2)** เพิ่มความหนาแน่นของข้อบังคับบน solver งบคงที่ (R4, R22) และต้องมีรหัสวิชา+ครูของทุกตารางที่บันทึกแล้วของปีใน conflict data | DES-017, OQ-25 (ปิด) | shortfall เพิ่ม; conflict data ใหญ่ขึ้น (R10) · ลด: G เป็นพารามิเตอร์เดียวของชุดข้อมูลที่โหลด (BR-63), ข้อยกเว้นรหัสเดียวกัน-ครูต่างกัน (BR-64), กลุ่ม Link Subject นับเป็นการวางเดียว (BR-65), วัดผลกับข้อมูลโรงเรียนจริงก่อนปรับงบ |
| R31 | **ครูผู้ดูแลห้องเป็นตัวกรองสิทธิ์สอน + ค่าห้องต่อ (ปี, เทอม)** — วิชาที่ map กับห้องที่มีผู้ดูแลเหลือผู้สอนได้คนเดียว · ครูหนึ่งคนสอนหลายห้องเรียนพร้อมกันได้เฉพาะใน Link Subject (BR-11) → ความจุ ≥ 2 ใช้พร้อมกันในโมดูลได้เฉพาะผ่าน link · ทุกเทอม/ปีใหม่เริ่มโดยไม่มีค่าห้อง และยังไม่มีจุดคัดลอก | BR-71, BR-54, §27.6 ก2, OQ-31 | Generate ถูกบล็อกเพิ่ม (`NoEligibleTeacher` เมื่อผู้ดูแลไม่อยู่ใน `TPlanCourseTeacher` หรือถูกจำกัดห้อง) · shortfall เพิ่ม (ชุดผู้ดูแลที่นับได้แบกทุกคาบของห้อง ภายใต้เพดาน DES-014 — 2026-10-11 OQ-44/45 ผู้ดูแลหลายคน) · ความจุที่ตั้ง ≥ 2 ไม่มีผลนอก link · เทอมใหม่กลับเป็น K = 1 / ไม่มีผู้ดูแลเงียบ ๆ · ลด: ตัวกรองอยู่ในจุด eligibility เดียว (DES-015 §40.3), เหตุ `sDetail: RoomCaretaker` + คำเตือน `RoomSettingMissing` (DES-011), คำเตือนตอนบันทึก `CaretakerNotTeachingMappedSubject`, OQ-31 (ก)(ข)(ค) |

**32.4 ความเสี่ยงของงาน Rev 8 (DES-018..DES-021, OQ-4, OQ-8):**

| # | Risk | หลักฐาน / ที่มา | ผลกระทบ · การลด |
|---|---|---|---|
| R32 | **ความเสี่ยงที่ยอมรับชั่วคราว (OQ-4 — ตัดสินใจ 2026-09-29): production ใช้ backend + ฐานข้อมูลของ dev** (D17) | D17, requirement.md Constraints | ข้อมูลโรงเรียนจริงอยู่ในสภาพแวดล้อม dev; การ deploy/ทดสอบบน dev กระทบผู้ใช้จริง; เมื่อ DES-018 ใช้งาน dev backend ต้องถือ `token_secret` ของ production · **ไม่ออกแบบ override ตอนนี้ (ตามมติ)** · ลด: ทบทวนเมื่อมี prod backend (ไม่มีกำหนด), รอบ `security` รับทราบ |
| R33 | **เปิด auth แล้ว caller หลุด / secret รั่ว** — call ที่ไม่ส่ง Bearer (fire-and-forget D5, localhost dev) พังเป็น 401; `token_secret` ร่วมทั้งระบบ SB อยู่ใน repo (D49) · (Rev 9) ผู้ใช้ที่ไม่มีแถว `TGroupPermissionMenu` ของหน้าได้ 403 | EVD-089, EVD-090, EVD-093 | ฟีเจอร์เงียบพัง (คู่กับ D5/D26) / ปลอม token ได้ทั้งระบบ · ลด: fallback policy ทั่วทั้ง backend, ตรวจทุก call ของ 7 routes, 401/403 ต้องแสดงผล, ตรวจ MenuID ใน DB ก่อน deploy (SA-Q14) · **Rev 9: breaking อนุมัติ · `Token_Secret` ผู้ใช้เลือกไม่ rotate = ความเสี่ยงที่ผู้ใช้รับ (2026-09-29) — ยังเป็น finding Critical ที่ `security` ต้องตรวจก่อน production (ไม่ถือว่าปิด)** |
| R34 | **soft intensity ทำให้ solver ช้าลง/เลือก attempt ผิดลำดับ** | DES-019 BR-80, R4, R22 | ถ้า implement ผิด (ใช้เป็น hard) = shortfall เพิ่มเงียบ ๆ · ลด: shortfall ก่อน intensity ในการเลือก attempt, ห้าม backtrack เพราะ intensity, DES-020 แสดง shortfall ทุกครั้ง |
| R35 | **ลบโค้ด legacy ผิดชิ้น** — ชื่อ legacy ปนกับของที่ใช้อยู่ · (Rev 9) ไม่ DROP แล้ว — ความเสี่ยงข้อมูลหายตกไป | D52, EVD-108, EVD-111 | ลบ DTO/component ผิดตัว = หน้า manage-timetable/generate พัง · ลด: inventory §46.1, ตรวจรับ §46.2 ข้อ 3, ห้าม `Migrate()`/`EnsureCreated()` |
| R36 | **(Rev 11/12) สมมติฐาน "ข้อมูล legacy เป็นข้อมูลทดสอบ" (OQ-36/OQ-37) คู่กับ R32** — production ใช้ backend + ฐานข้อมูล dev · **Rev 12: ผู้ใช้ยืนยัน 2026-09-30 ว่าฐานข้อมูลโมดูลมีเฉพาะข้อมูลทดสอบ ไม่มีข้อมูลโรงเรียนจริง** — สมมติฐานยืนยันแล้ว ณ วันนั้น; ความเสี่ยงที่เหลือคือข้อมูลจริงเกิดขึ้นก่อน backfill ถูกรัน (production ชี้ฐานข้อมูลนี้อยู่) | OQ-36, OQ-37 (per user chat 2026-09-30), R32, D17 | ถ้ามีข้อมูลจริงในปีที่ไม่มี `TTerm` ก่อน backfill → หายจากมุมมองรายเทอมหลัง cutover โดยไม่มีใครรู้ · ปีที่มี `TTerm` ไม่เสี่ยง (ย้ายเข้าเทอมแรกเสมอ — AC-028) · ลด: ยืนยันซ้ำถ้ามีข้อมูลโรงเรียนจริงก่อน backfill (§27.5 จ) — ถ้ามี = OQ-36/OQ-37 เปิดใหม่ · ห้ามลบแถวอัตโนมัติ · ฉบับ Rev 11 ของแถวนี้อยู่ใน ประวัติ Git (`archive/pre-v3-unify`) |
| R37 | **(Rev 11) การจำแนกวิชาหนักพึ่งข้อความอิสระต่อโรงเรียน + ค่าแปลตามภาษา** — `sCourseGroupDesc` ของ `GetSubjectsByPlan` คืน `DescriptionEn` เมื่อ header `sblanguage=en` (backendProxy ส่งตาม cookie ภาษา) · `TCourseGroup.Description` เป็น VARCHAR(30) ต่อโรงเรียน ค่าจริงไม่ได้ตรวจ (dump ไม่มีแถวข้อมูล) | EVD-099, §44.1 หมายเหตุ Rev 11 | UI อังกฤษ = ทุกแผน "จำแนกวิชาหนักไม่ได้" → ความเข้มข้นไม่มีผลเงียบ ๆ · โรงเรียนที่ตั้งชื่อหมวดต่างรูป (เช่น "รายวิชาพื้นฐาน") = จำแนกไม่ได้ · ลด: BR-77 จับคู่ค่าภาษาไทยดิบ (`sCourseGroupDescTh`), สรุปแจ้ง "จำแนกวิชาหนักไม่ได้" (ห้ามเดา), `devops`/technical owner ตรวจค่าจริงใน school DB ก่อนเปิดใช้ (SA-Q18) |
| R38 | **(Rev 17) Generate/Save บนข้อมูลที่โหลดไม่สำเร็จ** — load required (§43.2b ข้อ 3) 4 ตัวตั้ง loaded ใน `finally` และกริดที่ period load ล้มยังรายงานพร้อม → solver ข้ามกติกาเงียบ ๆ หรือวางบนโครงคาบ placeholder · ไม่ใช่ regression (มีมาก่อน แบบเงียบ — ตอนนี้มี toast) | RV-11, RV-12, §43.2b | ตารางที่บันทึกละเมิด link subject / ชนตารางอื่น / เวลาไม่ว่างของครู หรือผิดโครงคาบ · `settings/[year]` Save ทับค่าจริงด้วยค่าเริ่มต้นเมื่อโหลดล้มชั่วคราว · 403 ไม่ทำให้บันทึกผิด (write คู่กันได้ 403 ตาม §43.2a) — ความเสี่ยงมาจาก 5xx/network/`status:-1` · **ลด (Rev 18 — SA-Q19 = A, ผู้ใช้เลือก 2026-10-01; วลี "ลด: SA-Q19 (คนตัดสิน)" อยู่ใน ประวัติ Git (`archive/pre-v3-unify`)):** §43.2b ข้อ 4 — Generate/Regenerate/Save ถูกบล็อกและ Generate ที่รออยู่ถูกยกเลิกเมื่อ required load ใดไม่สำเร็จ (รวม 200 + `status !== 1`) · `settings/[year]` Save ถูกบล็อกจน `setting/get` สำเร็จ · **ความเสี่ยงที่เหลือ:** (1) **ยังไม่ลดจนกว่างาน FE ของ §43.2b ข้อ 4 ถูก implement + verify** (as-built ยังเป็นแบบ R38 เดิม) (2) ทางกู้คืน = reload ทั้งหน้า จนกว่า UX-004 เซ็น — ผู้ใช้ที่ไม่ reload ทำงานต่อไม่ได้ (ไม่ใช่ความเสี่ยงความถูกต้อง) (3) load ของหน้าอื่นที่ยังไม่ถูกจัดชั้นตาม §43.2b ข้อ 3 ยังเป็นแบบเดิมจนกว่า engineer แตะหน้านั้น |

> **Rev 8 — ผลต่อความเสี่ยงเดิม:** R1 — OQ-1 ปิด: ไม่มี gateway ให้พึ่ง, การลด = DES-018 · R6 — ส่วน intensity มีสัญญาแล้ว (DES-019) · R3/R8 — ส่วน shortfall UI ของ §32.1 ข้อ 2 มี requirement แล้ว (DES-020) · R9 — D17 ยอมรับชั่วคราว (R32) · R12 — legacy `Schedule*` มีแผนลบ (DES-021) · R14/R30 — ขอบเขต conflict ข้ามเทอมปิดแล้ว (S1 — §34.3)

> **Rev 5 — ต่อจากหมายเหตุ §32.1 ข้อ 3 ข้างบน:** write path ใหม่ของ Rev 5 (`SubjectRoom/Set` — §38.3 ตั้งแต่ Rev 6) อยู่ภายใต้หลักเดียวกับ DES-010: ต้องอยู่ใน transaction เดียว เพราะเป็น path ใหม่ที่ยังไม่มี caller · write path เดิม (`Setting/Set` ที่ได้ฟิลด์ใหม่จาก DES-014/DES-015) ยังเป็นแถวเดียวต่อ request จึงไม่ต้องเพิ่ม transaction ในรอบนี้
> **Rev 6:** write path ใหม่เพิ่ม `RoomSetting/Set` (ถ้า C2 — §38.3) และ `Timetable/SetAcademicSyncResult` (§41.4) — อยู่ใต้หลักเดียวกัน (transaction เดียวต่อ request) · ข้อความ R19–R23, R25 ฉบับ Rev 5 ย้ายไป ประวัติ Git (`archive/pre-v3-unify`) แบบ verbatim
> **Rev 7:** R29/R30 แก้ตามคำตอบ OQ-28/OQ-25 (ฉบับ Rev 6 ย้ายไป ประวัติ Git (`archive/pre-v3-unify`) แบบ verbatim) · เพิ่ม R31 (ผลของคำตอบ OQ-26) · `RoomSetting/Set` ได้ขอบเขต (ปี[, เทอม]) — ยังอยู่ใต้หลัก transaction เดียวต่อ request

**32.5 หลักฐานนอก Target / ที่ hash ไม่ได้ (Rev 10 — `inferred` เชิงเล่า ไม่ใช่บรรทัด Evidence)**

> เหตุผล: `design-evidence-v1` ต้องการ path ภายใน Target + sha256 ของไฟล์ + basis ในชุดที่อนุญาต — รายการด้านล่างไม่ผ่านอย่างน้อยหนึ่งข้อ จึงถอนจาก Evidence โดย **ไม่ทิ้งข้อมูล** (บรรทัดเดิมทั้งหมดอยู่ใน ประวัติ Git (`archive/pre-v3-unify`) Rev 10) · ข้อสรุปที่พึ่งพารายการเหล่านี้ยังเป็นคำถามเทคนิคที่ต้องให้เจ้าของยืนยัน (คอลัมน์สุดท้าย) · ตรวจซ้ำที่ `c212ca6`/`6d997a3` ในรอบนี้ตามที่ระบุ

| id เดิม | แหล่ง (repo) | ข้อเท็จจริงที่อ้าง | สถานะ Rev 10 | พึ่งพาใน |
|---|---|---|---|---|
| EVD-034 | frontend `src/app/api/school/[schoolId]/` (directory) | ไม่มี proxy `years/[yearId]/terms` | **ยังจริงที่ `c212ca6`** (มีเพียง `curriculums`, `plans`) | DES-009 §34.2 ข้อ 1 |
| EVD-049, EVD-072 | backend repo root `school_db.sql:3799` (dump ล้าสมัย — D24; ไม่ได้ hash) | `TRoom` = `sRoomID varchar(10)`, `sRoomName`, `cDel`, `SchoolID` — ไม่มีความจุ/ผู้ดูแล | inferred | SA-Q5, SA-Q9 |
| EVD-073, EVD-068 | `school_db.sql:3836` | `TSchedule` ไม่มีคอลัมน์ห้อง | inferred | SA-Q10 (D46) |
| EVD-067 | `school_db.sql:4445` | `TTermTimeTable` ผูกเทอม | inferred | DES-016 BR-46 |
| EVD-052, 074, 075, 063, 064, 076, 077, 078 | frontend `_docs/academic/academic-api-spec.md` (spec ของ Service Academic — ไม่ใช่ source/schema) | 6.12 Get Rooms (1114) · 6.1 by-room ไม่มี `roomId` (801) · 6.5 detail มี `roomId` (880) · 12.3 Get Home Teacher (1366) · 6.9 import (989) · 6.6 upsert `calculate` required (926) · import row ไม่มี `calculate`/`roomId` (1003) · 6.8 delete (976) | inferred | SA-Q6, SA-Q10, SA-Q11, SA-Q12 |
| EVD-084 | frontend `src/app/[locale]/timetable/` (directory) | ไม่มี UI ตั้งความจุ/ผู้ดูแลห้อง | **ยังจริงที่ `c212ca6`** (grep `caretaker|roomCapacity|ความจุ|ครูผู้ดูแล|room-setting` ใน `src` = 0) | DES-013 §38.3 |
| EVD-062, 080, 098 (ส่วนข้อความ) | frontend `messages/th.json:617`, `:687-689`, `:711-716` (ไม่ได้ hash) | ข้อความ tooltip ครูประจำชั้น (D43), tooltip กลุ่มวิชา, ป้ายระดับความเข้มข้น (D51) | ตำแหน่ง key ยืนยันที่ `c212ca6` (617/687/711) · Evidence ย้ายไปบรรทัดที่ `src` ใช้ key | DES-015, DES-017, DES-019 |
| EVD-091 | repo `sb-web-academic-dev-1` @ `1ac95443…` `jabjaiuniversity/FingerprintPayment/BypassAcademic.aspx.cs:96-225, 357-405` (ไม่ใช่ Target) | JWT verify ด้วย `token_secret`; เมนูจาก `TGroupPermissionUser→TGroupPermissionMenu(Type='W')→TMenuPermission`; admin ได้ทุกเมนูที่ active; payload `Menus{id,role,url}` เก็บใน Session | inferred (อ่านจริง ไม่ใช่ Target) | DES-018 BR-74..BR-76 · SA-Q14 |
| EVD-092 | repo `sb-tech-upgrade-api-system` @ `4b587169…` `src/Web.API/Security/LegacyTokenAuthenticationHandler.cs:30` + `src/Web.API/Program.cs:159-167` (ไม่ใช่ Target — resolver อ่านเป็น path ของ frontend จึง "missing") | แบบอย่าง AuthenticationHandler + FallbackPolicy | inferred (แบบอย่าง ไม่บังคับ) | DES-018 §43.2 |
| EVD-095 | Knowledge repo `_docs/schema-map/jabjai-master-single-db.md:1203-1414` | `TMenuPermission(Id, MenuID, MenuName, MenuUrl)` ไม่มีข้อมูลอ่าน/เขียน; `TGroupPermissionMenu(MenuID, GroupID, Type, Role, …)` | inferred (schema-map ไม่ใช่ Target) | DES-018 BR-75 · SA-Q14 |
| EVD-110 | frontend `src/` (directory) | ไม่มี `page-old.tsx` | **ยังจริงที่ `c212ca6`** | DES-021 |
| EVD-112 | backend repo root `db_20260606.sql:108` (dump ล้าสมัย) | `Tbl_Timetable.nTeachingScheduleID` เคยมี | inferred — ไม่มีผลต่อสัญญาแล้ว (ไม่ DROP) | DES-021 (ข้อมูลประกอบ) |

> **ทางเลือกของผู้ใช้ (ยังไม่ตัดสิน):** การปฏิบัติต่อหลักฐานนอก Target — SA ใช้ข้อเสนอของ main session (ย้ายเป็นเรื่องเล่า + คงคำถาม SA-Q) · ถ้าผู้ใช้ต้องการให้เป็น Evidence จริง ต้อง bind repo เหล่านั้นเป็น Target หรือคำนวณ hash ของ dump/spec/messages ใน Target ที่มีอยู่ แล้ว amend

**32.1 Recommendation (ข้อเสนอ — ไม่ใช่ Current Architecture · ห้ามถือเป็น requirement · รอการตัดสินใจหลัง requirement interview):**

1. ยืนยัน auth ชั้น gateway ให้เป็นข้อเท็จจริงก่อนขึ้น production (R1 — ตรงกับ §23 ข้อ 1 และ open question §21.1)
2. แก้ R3/R8 ระดับ bug-fix: อ่าน status ตอน save, แจ้งผลล้มเหลว, shortfall UI — ไม่ต้อง redesign
3. R2: ครอบ multi-step write ด้วย DB transaction + เพิ่ม unique index (school, year) และ (timetable, class) — schema change เล็ก
4. R4/R10: หากพบโรงเรียนขนาดใหญ่จริงจาก requirement ค่อยพิจารณา Web Worker หรือย้าย solver ขึ้น server — **ยังไม่แนะนำทำตอนนี้** เพราะไม่มี requirement รองรับ
5. R5: รวมกติกาเป็น module เดียวที่ solver กับ UI ใช้ร่วมกัน — ทำเมื่อมี amend รอบใหญ่
6. เก็บกวาด dead code (D32, D33, legacy endpoints, OBS/MasterDB) เมื่อเริ่ม phase พัฒนาจริง

---

## 33. SA Validation Summary — ผลการตรวจ BA Design และความครอบคลุม

- **Fallback:** proxy แนบ `Authorization` + `sblanguage` ทุก call แต่ปิด TLS verification (D19 — `rejectUnauthorized: false`) และไม่มี timeout (D27) — backend ค้าง = call ค้างไม่มีวันจบ · `BACKEND_URL` = โดเมน dev ทั้ง dev และ production (D17 — ยอมรับชั่วคราว, OQ-4) · เมื่อ DES-018 ใช้งาน backend ปลายทางนั้นต้อง verify token ของ production ได้ (R32) · Master DB และ Huawei OBS ลงทะเบียนแต่ไม่ถูกใช้โดย WebAPI (dead wiring — D22; Master DB จะถูกใช้ถ้า DES-018 เลือก P2)

> DES-001 — traceability: ผลการตรวจนี้ยืนยันสัญญา DES-001–DES-008 กับ code จริงทั้งสองฝั่ง

**ผลการตรวจ Rev 1 กับ code จริง** (SA อ่านซ้ำ + 2 explore passes อ่านครบ WebAPIController, solver, proxy, models, ทุก page):

- Business Summary / Flows / Use Cases (§1-3): **ตรงกับ implementation ทุกข้อที่ตรวจ**
- Business Rules BR-1..BR-21 (§6): ยืนยันครบ รวมจุดละเอียด — ลำดับเพดานรายคน (page.tsx:203-217), เทียบเวลาจริงข้าม template (externalBusyRanges), SetTeachers full-replace (WebAPIController.cs:1649-1676), เปลี่ยน template ล้างเวลา (:1578-1592)
- Validation Rules VR-1..VR-7 (§7): ยืนยัน (OverlappedTimeRanges = Utils.cs:449-480; status -1 พร้อม exception ดิบหลุด client)
- API map (§13): ยืนยันทุกเส้นทาง proxy→backend รวม D9 (`set-all` → `Timetable/Set`)
- Data (§12): ยืนยัน และเพิ่มข้อเท็จจริง: PK-only, ไม่มี migrations/EnsureCreated, `Tbl_Setting` ไม่มี isDeleted, UTC converter
- Discrepancies D1-D25 (§20): **ยืนยันทั้ง 25 ข้อ**; ปรับปรุง 3 จุด: D10 (แย่กว่านั้น — success modal ขึ้นเสมอ → D26), D15 (ไม่มี field `message` ด้วย), §22 (legacy ไม่มี route แม้ทาง URL → D32)
- ข้อใหม่ที่ BA ไม่ได้จับ: **D26-D35** (บันทึกใน §20) — เด่นสุด: D26 (save แจ้งผลเท็จ), D29 (ไม่มี transaction), D28 (secrets ใน repo), D27 (proxy ไร้ timeout)

**Technical Constraint เพิ่มเติมจาก SA** (นอกเหนือจาก §18 ของ BA): sync-EF ทั้งหมด/ไม่มี cache (D35), ไม่มี transaction (D29), body limit 500 MB, Swagger ไม่มี, backend สืบทอดจาก LibraryManagement (lineage อธิบาย dead stack ทั้งชุด)

**ความครอบคลุมของสถาปัตยกรรม (self-check ตามขอบเขตงาน):**

| ขอบเขต | ครอบคลุมที่ |
|---|---|
| `/timetable` (hub) | §5.1, §25.1 |
| `/timetable/create-class-period` | §5.4, §25.1, §29 |
| `/timetable/manage-timetable` | §5.5, §25.1, §29 |
| `/timetable/subject-settings` | §5.3, §25.1, §29 |
| `/timetable/settings` | §5.2, §25.1, §29 |
| `/timetable/[year]` + `/timetable/manage-teaching-schedule` (flow destinations) | §5.6-5.7, §25.1-25.2, §28, §30 |
| Backend ทุกกลุ่ม endpoint ที่เกี่ยว | §13 (Rev 1), §26 |
| Generation engine เชิงลึก | §28 |
| Data layer จริง | §27 |
| Integration / dependency | §31, §14 (Rev 1) |
| Risks + Recommendation (แยกกันชัดเจน) | §32 |

**Needs Confirmation ที่ยังค้าง** = §21 ของ BA (SA ไม่เพิ่ม) — โดยข้อ 1 (auth ชั้นไหนคุมจริง) และข้อ 4 (BACKEND_URL production) เป็น blocker ที่ต้องได้คำตอบก่อนเดิน production pipeline ตาม §23 · **Rev 4 เพิ่มคำถามของงานใหม่ไว้ที่ §21.1 (OQ-8, SA-Q1..SA-Q3, OQ-9, OQ-10)**

---

## Change Log

- **Fallback:** proxy แนบ `Authorization` + `sblanguage` ทุก call แต่ปิด TLS verification (D19 — `rejectUnauthorized: false`) และไม่มี timeout (D27) — backend ค้าง = call ค้างไม่มีวันจบ · `BACKEND_URL` = โดเมน dev ทั้ง dev และ production (D17 — ยอมรับชั่วคราว, OQ-4) · เมื่อ DES-018 ใช้งาน backend ปลายทางนั้นต้อง verify token ของ production ได้ (R32) · Master DB และ Huawei OBS ลงทะเบียนแต่ไม่ถูกใช้โดย WebAPI (dead wiring — D22; Master DB จะถูกใช้ถ้า DES-018 เลือก P2)

- 2026-10-11 — R31 wording: ผู้ดูแลคนเดียว → ชุดผู้ดูแลที่นับได้ ตาม DES-013 BR-71 (OQ-44/45)
- 2026-10-07 — Migrated to split layout

---

## DES-009 — 34. มิติภาคเรียน (Term Dimension) — สัญญาเป้าหมายของ REQ-012

- **Fallback:** (Rev 12) แถวในฐานข้อมูลที่ `sTermID` เป็น NULL = "ทั้งปี (legacy)" — อ่านได้ไม่ error และนับในชุด conflict ตาม BR-17a · request ที่ **ละเว้น** `sTermID` หลัง release → VR-9 `TermRequired` (ไม่มีช่วงผ่อนผัน — SA-Q3) · release ล้มกลางทาง (backfill ไม่ครบ/frontend ไม่ออกพร้อม) → ห้ามเปิดโหมดบังคับเทอมบางส่วน: ถอย release ทั้งชุด · ถ้า `TTerm` ของปีนั้นว่างหรือ endpoint Terms ล้มเหลว: หน้าที่ต้องเลือกเทอมต้องแจ้งผู้ใช้และ **ห้ามเดาเทอมเอง / ห้าม hardcode "เทอม 1"** (BR-23) · `sTermID` ที่ตรวจไม่ผ่าน VR-8 ถูกปฏิเสธก่อนเขียนทุกกรณี

> **สถานะสัญญา: `target`** — schema เป้าหมายอยู่ที่ `data-model.md` §27.5; ข้ออ้างเซ็น 2026-10-04 ไม่ใช่ human confirmation: `archive.md:2717` ระบุ AskUserQuestion ไม่ได้รับคำตอบแล้วใช้ข้อเสนอเอง (เก็บประวัติ verbatim) · การทำ dev ตามที่ผู้ใช้อนุญาตและ verdict BE-010 เดิมไม่เปลี่ยน; schema ใหม่/DDL/migration/shared-environment deploy ต้องรอเจ้าของยืนยันจริง ตาม `../../../../build/plan/INDEX.md` Waiting on Human #4/#5 และ deploy gates เดิม · ประวัติ gate Rev 8–12 อยู่ `archive.md` (ย้าย verbatim 2026-10-09); URL/preselect §34.2a และ UX partial approval คงเดิม

**34.1 กฎกำกับ (governing rule) และกติกาใหม่**

กฎกำกับ: **หน่วยขอบเขต (scoping unit) ของโมดูลคือ (nSchoolID, nYear, sTermID)** แทน (nSchoolID, nYear) — ขยาย BR-1 ของ DES-001 โดยไม่ยกเลิกกลไกเดิม: ตารางที่ถือขอบเขตเองได้คอลัมน์เทอม ตารางที่ derive ขอบเขตจากแม่ยัง derive ต่อ (§27.5 ข้อ ข/ค)

- **BR-22** ทุกการอ่านและเขียนของโมดูลผูกกับ (nSchoolID, nYear, sTermID) — การละเว้น `sTermID` อนุญาตเฉพาะช่วงย้ายข้อมูลและมีความหมายเดียวคือ "ทั้งปี (legacy)" ห้ามใช้เป็นพฤติกรรมปกติหลัง cutover (AC-026)
- **BR-23** รายการเทอมมาจาก `TTerm` ของ school DB **อ่านอย่างเดียว** ผ่าน endpoint ที่มีอยู่แล้ว `GET School/{schoolid}/Year/{yearid}/Terms` เท่านั้น — **ห้าม hardcode จำนวน/ชื่อเทอม** และ **ห้ามสร้าง/แก้ `TTerm`** (การเขียน school DB ถูกห้ามโดย DES-004 Fallback) โรงเรียนมีกี่เทอมก็ได้ตามที่ตั้งไว้ (AC-027) · ห้ามดึงเทอมจากแหล่งอื่น เช่น `/api/directory/terms` ที่ชี้ system API อีกตัว (D37)
- **BR-24** (Rev 11 — OQ-36 ปิด per user chat 2026-09-30; ถ้อยคำเดิมอยู่ใน ประวัติ Git (`archive/pre-v3-unify`)) `sTermID IS NULL` = แถว legacy ก่อน migration (ความหมาย "ทั้งปี") · ก่อน cutover ยังมองเห็นได้ตาม as-built · backfill เขียนเทอมแรกของปีตามลำดับ `dStart` เฉพาะ (school, year) ที่มี `TTerm` (§27.5 จ ขั้น 3) · (school, year) ที่ไม่มี `TTerm` → ค้าง NULL **ไม่มีการจัดการพิเศษ** (ข้อมูล legacy เป็นข้อมูลช่วงทดสอบ — ไม่ต้องรับประกันการมองเห็นหลัง cutover) · ห้ามลบ/ย้ายอัตโนมัติทุกกรณี · (Rev 12 — OQ-37) การ "ไม่ต้องดูแล" ใช้ **เฉพาะ (school, year) ที่ไม่มี `TTerm`** — ปีที่มี `TTerm` ต้อง backfill เข้าเทอมแรก (AC-028) เสมอ · ผู้ใช้ยืนยัน 2026-09-30 ว่าฐานข้อมูลโมดูลมีเฉพาะข้อมูลทดสอบ · **ต้องยืนยันซ้ำถ้ามีข้อมูลโรงเรียนจริงก่อน backfill** (§27.5 จ, R36) · ถ้อยคำ Rev 11 ของประโยคนี้อยู่ใน ประวัติ Git (`archive/pre-v3-unify`)
- **BR-25** เทอมของตารางลูก **ไม่ถูกเก็บซ้ำ** — กลุ่มครูได้เทอมจาก template (`nClassPeriodID`), link subject ได้จาก `nSettingID`/`nPeriodID`, กริดรายห้องได้จากตารางแม่ (`nTimetableID`) · การย้าย template ของกลุ่มครูจึงเท่ากับการย้ายเทอมของกลุ่มนั้น และยังคงล้างเวลาไม่ว่างทั้ง 7 วันตาม BR-15 เหมือนเดิม
- **BR-26** `sTermID` ที่รับจาก client ต้องอยู่ในชุดเทอมของ (school, year) นั้นจริง — ถ้าไม่ใช่ ให้ปฏิเสธ (ดู VR-8 ใน §34.4) ไม่เขียนค่าที่ตรวจไม่ผ่านลงฐาน

**34.2 จุดที่ต้องแก้ให้ครบ (inputs/outputs) — รายการนี้คือเกณฑ์วัด AC-026**

*ฝั่ง backend (`sb-api-academic-timetable-ai`) — เพิ่มพารามิเตอร์/ฟิลด์เทอมแบบ additive:*

| กลุ่ม | endpoint (บรรทัดปัจจุบัน) | สิ่งที่ต้องเปลี่ยน |
|---|---|---|
| Setting | `Setting/Get` (:1967), `Setting/Set` (:2036) | เงื่อนไข lookup ต้องรวม `sTermID` (**ไม่ใช่แค่เก็บค่า** — ถ้าเติมเฉพาะตอนเขียน จะได้แถวปีเดิมทับกันข้ามเทอม, EVD-033) |
| กติกาวิชา | `SubjectSettings/Get` (:1164), `ClassContinuity/Get|Set` (:1301/:1318), `LinkSubjectSetting/Get|Set|Delete` (:924/:1027/:1126) | ผูกผ่าน `nSettingID` ของ (school, year, term) — ตัว `Tbl_LinkSubjectSetting` ไม่ต้องมีคอลัมน์ใหม่ (EVD-039) |
| Class period | `ClassPeriod/Get` (:816), `Set` (:856), `Delete` (:790) | filter + เก็บ `sTermID` |
| กลุ่มครู | `TeacherGroup/GetAll` (:1859), `GetAllByYear` (:1915) | เปลี่ยน `periodIDsInYear` → ชุด period ของ (year, term) (EVD-028) · endpoint เขียนอื่นไม่ต้องแก้เพราะกลุ่มไม่ถือปี/เทอมเอง (EVD-029) |
| ครูที่ปรึกษา | `TeacherClassAssignment/GetAll` (:2107), `GetAllByYear` (:2167), `GetTeachersByClass` (:2252), `Set` (:2289) | filter + เก็บ `sTermID` |
| ตาราง | `Timetable/GetAllByYear` (:2809), `Get` (:2579), `Set` (:2626) | filter + เก็บ `sTermID`; `GetAllByYear` ต้องรับขอบเขต conflict ได้ตาม §34.3 |
| ห้องเรียน/แผน (school DB, อ่าน) | `School/{id}/Year/{y}/Plans` (:421), `School/{id}/LevelClasses` (:567) | **ต้องกรองเทอม** ผ่าน `TTermSubLevel2.nTerm` — วันนี้ไม่กรอง จึงคืนห้องข้ามเทอม (D36) นี่คือจุดที่ AC-026 พังได้ง่ายที่สุดเพราะไม่ได้อยู่ในตารางฝั่งโมดูล |
| เทอม (school DB, อ่าน) | `School/{id}/Year/{y}/Terms` (:134) | **ไม่ต้องแก้ — มีอยู่แล้ว** (EVD-026) |

*ฝั่ง frontend (`sb-tech-upgrade-web-system`):*

1. proxy route ใหม่ `/api/school/[schoolId]/years/[yearId]/terms` → `School/{id}/Year/{y}/Terms` (ยังไม่มี — D37, EVD-034) รูปแบบเดียวกับ `years/[yearId]/plans` ที่มีอยู่
2. ทุกหน้าใน 7 routes ที่วันนี้อ่าน `[year]` จาก route ต้องได้ **เทอมที่เลือก** เพิ่ม และส่งไปทุก call (§25.1 มีรายการ API ต่อหน้าอยู่แล้ว)
3. **สะพานข้ามหน้า `localStorage`** — วันนี้มีแค่ `nScheduleID` + `nYear` เขียนจาก `/timetable/[year]` เท่านั้น (§25.2) → ต้องพา `sTermID` ไปด้วย ไม่งั้นหน้า `manage-teaching-schedule` จะไม่รู้เทอมของตัวเอง (จุดนี้พลาดแล้วตารางจะถูกบันทึกผิดเทอมโดยไม่มีอะไรฟ้อง)
4. ชุด conflict data ของ solver (`isConflictDataReady` — ตารางอื่น + เวลาไม่ว่าง) ต้องโหลดตามขอบเขตที่ §34.3 ระบุ
5. การแสดงชื่อเทอมใช้ `sTermNumber`/`dStart` จาก endpoint — ห้ามคำนวณหรือ hardcode (BR-23) และห้าม localize คีย์ (บทเรียนเดียวกับชื่อวันภาษาอังกฤษ §19-3)

**34.2a URL query / preselect — amendment 2026-10-09**

- **คำอนุมัติ:** jtrp98 วันที่ 09/10/2026: OD-1 "ใช้ URL query เช่น ?term= เพื่อ refresh และแชร์ลิงก์ได้ (แนะนำ)"; OD-2 "ให้เลือกอัตโนมัติตามเงื่อนไขนี้ (แนะนำ)" ตาม `../uxui/UX-007-term-context.md` ส่วนคำตอบมนุษย์ · เฉพาะ layout/flow และเงื่อนไขนี้ ไม่ใช่ full artifact sign-off
- **Inputs / Outputs / states:** หน้าเข้าและหน้าที่เลือกเทอมใช้ query `term` เป็น `sTermID` opaque string; encode/decode ด้วย URL query API ไม่แปลงเป็นเลข/ชื่อเทอม · เมื่อมีปีจาก route/การเลือกปี โหลด Terms ของโรงเรียนปัจจุบัน/ปีนั้นก่อนใช้ candidate · ค่า URL ที่อยู่ใน Terms ใช้เป็นเทอมที่เลือกและคง `?term=<sTermID>` ระหว่างหน้าที่เลือกเทอมเพื่อ refresh/แชร์ลิงก์; query อื่นยังคงความหมายเดิม · query นี้ไม่มี school/year ใหม่ · เมื่อไม่มีค่า URL preselect ได้เฉพาะการเลือกเดิมที่จำคู่ school/year ได้และยังอยู่ใน Terms ที่โหลดใหม่ หรือเทอมเดียวจากรายการจริง; หลายเทอมและไม่มีค่าที่ใช้ได้ → รอเลือกเอง ไม่ใช้ option แรกเป็น fallback · key ผูกปีอย่างเดียว/global `sTermID` ไม่ใช่หลักฐานว่าเคยเลือกในโรงเรียน/ปีเดียวกัน
- **Errors / change:** Terms ล้ม/ว่าง → ไม่ใช้ candidate แทนข้อมูลจริง บล็อก call ที่ต้องมีเทอม · ค่า URL/ค่าที่จำไว้ไม่อยู่ในชุด → ล้างค่าที่ใช้ไม่ได้ แจ้งและรอเลือกใหม่ ไม่เดาเทอมอื่นแล้วส่งซ้ำ · VR-8/VR-9 คง §34.4; เปลี่ยนปี/โรงเรียนต้องตรวจ context ใหม่และทิ้งผลโหลดเก่าที่ตอบช้า · ถ้ามีงานไม่บันทึกให้ยืนยันก่อนเปลี่ยน URL/context แล้วโหลดใหม่; ยกเลิกคงเทอม/งานเดิม (behavior อนุมัติแล้ว; copy รายละเอียดยังไม่เซ็น)
- **Workspace / compatibility:** §34.2 ข้อ 3 คงเดิม: `/timetable/[year]` เขียน `localStorage.nScheduleID` + `nYear` + `sTermID` เป็นบริบทเดียวกันก่อนเปิด `manage-teaching-schedule`; workspace อ่านเทอมอย่างเดียวและกลับหน้ารายการเพื่อเปลี่ยน · URL ไม่แทน bridge หรือเปิดการเปลี่ยนเทอมของ workspace; การแชร์ลิงก์ workspace โดยไม่มี bridge ยังไม่อยู่ในสัญญานี้ · navigation additive, ไม่มี API field/status/error/schema/DDL/backfill ใหม่; breaking cutover และ release window เดิมคงอยู่
- **Trust / quality / fallback:** URL/browser storage เป็น untrusted input ไม่เพิ่มสิทธิ์; tenant/auth ตาม DES-018 และ backend ตรวจ VR-8/VR-9 · โหลด Terms ต่อ context ตามเดิม ทิ้ง stale response; ความล้มเหลวสังเกตจากสถานะ context ของ UX-007 เฉพาะ behavior ที่อนุมัติ · ไม่มี deployment/vendor/cost ใหม่จาก amendment นี้
- **Evidence (current working files อ่านจริง 2026-10-09):** backend `AITimeTableBackend/Controllers/WebAPIController.cs:56–66,170–181` = validation/Terms response; frontend `src/app/[locale]/timetable/_hooks/use-timetable-terms.ts:12–14,19–34,95–123` = URL ยังไม่ implement/key ไม่มี school; `src/app/[locale]/timetable/page.tsx:84,107–112` = year navigation ยังไม่มี query; `src/app/[locale]/timetable/[year]/page.tsx:229–235` + `src/app/[locale]/timetable/manage-teaching-schedule/page.tsx:987–1009` = bridge เดิม · working-tree evidence ไม่ใช่ผล QA

**34.3 ขอบเขตการกันชนของ BR-17 เมื่อมีเทอม — กลไกพร้อม แต่คำตอบเป็นของธุรกิจ (OQ-8)**

ข้อเท็จจริงเชิงกลไก: BR-17 เทียบ **เวลาจริง start/end** ไม่เทียบ index จึงเทียบข้าม template ได้อยู่แล้ว (DES-001, DES-006) — สิ่งที่กำหนด "ชนกับอะไร" ไม่ใช่ตัวเปรียบเทียบ แต่เป็น **ชุดตารางที่ถูกโหลดเข้าไปเป็น `externalBusyRanges`** ซึ่งวันนี้คือ `Timetable/GetAllByYear` = ทุกตารางของปีเดียวกัน (EVD-035)

→ **ข้อเสนอเชิงสถาปัตยกรรม: ทำ "ขอบเขต conflict" เป็นพารามิเตอร์เดียวของ query ไม่ใช่ตรรกะใน solver** เพื่อให้คำตอบของ OQ-8 ข้อใดก็ตามเป็นการเปลี่ยน scope ของการโหลดข้อมูล ไม่ใช่การแก้ solver (ลด R14/R5)

| ตัวเลือก | ความหมาย | สิ่งที่ต้องทำ |
|---|---|---|
| **S1** | กันชนเฉพาะภายใน (ปี, เทอม) เดียวกัน | `GetAllByYear` + `sTermID` — งานน้อยสุด และเท่ากับ "พฤติกรรมเดิมย่อลงมาที่หน่วยการทำงานใหม่" |
| **S2** | กันชนทุกเทอมของปีเดียวกัน (= พฤติกรรมเดิมเป๊ะ) | ไม่ต้องส่งเทอมในชุด conflict |
| **S3** | กันชนกับเทอมที่ **ช่วงวันที่ทับกัน** (`TTerm.dStart`–`dEnd`) ข้ามปีได้ | ต้องอ่าน `dStart/dEnd` ของเทอม (endpoint คืนมาให้แล้ว — EVD-026) แล้วส่งรายการเทอมที่ทับช่วงเข้าไปเป็นขอบเขต |

**คำตอบ (Rev 8 — OQ-8 ปิด 2026-09-29): S1** — "ไม่ต้องกัน (เทอมคนละช่วงเวลา) — การเช็คชน (BR-17) จำกัดเฉพาะตารางของ**เทอมเดียวกัน**" (requirement.md OQ-8) · ย่อหน้าเหตุผลเดิมย้ายไป ประวัติ Git (`archive/pre-v3-unify`)

- **BR-17a** (ใหม่ — แทน BR-17 ส่วนขอบเขตเมื่อ DES-009 ใช้งาน) ชุด conflict (`externalBusyRanges`) = ตาราง `Tbl_Timetable` ที่บันทึกแล้ว ของ `(nSchoolID, nYear)` เดียวกัน **และ** (`sTermID` = เทอมของตารางที่กำลังแก้ **หรือ** `sTermID IS NULL`) ยกเว้นตัวเอง · แถว NULL (legacy ทั้งปี — BR-24) ถูกนับในทุกเทอมของปีนั้นจนกว่า backfill (เข้มกว่า ไม่หละหลวม) · ตัวเทียบเวลาจริงไม่เปลี่ยน · implement เป็นพารามิเตอร์ของ `Timetable/GetAllByYear` (+ `sTermID`) ตามข้อเสนอเดิมข้างบน — solver/validateDrop ไม่แก้
- **ก่อน DES-009 cutover:** ไม่มีเทอมในข้อมูล → BR-17 คง as-built (ทั้งปี)
- **ผลต่อสัญญาที่ใช้ชุด conflict เดียวกัน (การอ่านของ SA — ตามที่ Rev 7 บันทึกไว้ในแถว OQ-8 และคำตอบไม่ได้ขอข้อยกเว้น):** DES-017 G2 ส่วน (2) และ DES-013 กฎกำกับ (ข) ย่อเป็นเทอมเดียวกันด้วย (เหตุผลเดียวกัน: เทอมไม่ทับเวลา) · DES-013 (ค) `/academic` เป็นรายเทอมอยู่แล้ว (BR-55) · **Rev 9: ยืนยันธุรกิจ — OQ-32 ปิด 2026-09-29 (ใช้เทอมเดียวกันทั้งสองเรื่อง)**
- AC-015 ความหมายเปลี่ยน: "ไม่ชนตารางอื่นที่บันทึกแล้วของ**ปี**เดียวกัน" → "ของ**เทอม**เดียวกัน" — ส่ง BA แก้ REQ-008/AC-015

**34.4 Validation / errors ที่เพิ่ม (ต่อจาก DES-002)**

| รหัส | เงื่อนไข | ผลลัพธ์ |
|---|---|---|
| VR-8 | `sTermID` ที่ส่งมาไม่อยู่ในชุดเทอมของ (nSchoolID, nYear) นั้น (เทียบกับ `TTerm` ตาม BR-23/BR-26) | `status 0` `TermNotInYear` — ไม่เขียนอะไรลงฐาน |
| VR-9 | request ที่ไม่มี `sTermID` มาถึง endpoint ที่ต้องมีเทอม | `status 0` `TermRequired` ไม่เขียนอะไร — **มีผลตั้งแต่ release ของ DES-009 ไม่มีช่วงผ่อนผัน** (Rev 12 — SA-Q3 ปิด: "เริ่มเลย"; ไม่มีวันที่ตามปฏิทิน · ถ้อยคำเดิมอยู่ใน ประวัติ Git (`archive/pre-v3-unify`)) |

โครงสร้าง response ยังเป็น HTTP 200 + `{status, message, data}` ตาม DES-002 ทุกกรณี — และ frontend ต้องเช็ค `status===1` จริง (ห้ามทำซ้ำ D5/D26)

**34.5 Traceability** — REQ-012 · AC-026 (§34.2 = รายการจุดที่ต้องครบ), AC-027 (BR-23 + EVD-026), AC-028 (BR-24 + §27.5 (จ)) · ขยาย BR-1/BR-17 ของ DES-001 · schema เป้าหมาย §27.5 · ความเสี่ยง R13–R16, R18

**34.6 UI / UX — ไม่ใช่ขอบเขตของเอกสารนี้**

ผู้ใช้แจ้งว่า UI ของส่วนที่กระทบกำลังถูก redesign และให้ลิงก์ Figma: `https://www.figma.com/design/2GIsX1uMROXVApM7tcyXNk/AI-Powered-Timetabling?node-id=5964-151249` · ที่ตรวจได้ในรอบนี้ (ผ่าน Figma connector ที่เพิ่ง authenticate ระหว่าง session): node ที่ให้มาเป็น **board ภาพรวมทั้งเฟส ไม่ใช่หน้าจอเดียว** ชื่อ "Phase 2 — AI Timetable to SB System" จัดกลุ่มหน้าจอเป็น จัดตารางสอนด้วย AI (general / >1 item / edge cases), เพิ่มวิชาเรียนและล็อค, การย้ายและสลับวิชา, กรองข้อมูล, เปลี่ยนแบบการแสดงข้อมูล Over Views, ตารางสอนของครู, ภาพรวม, Export File — **กินเกือบทุกหน้าจอของ REQ-002..REQ-011** · ที่ระดับ zoom ที่อ่านได้ **ไม่มีรายละเอียดระดับ "เทอม" ที่อ่านออก** จึง**ไม่บันทึกข้อสรุป UX ใด ๆ จากภาพย่อ**

→ ผลต่อเอกสารนี้: บันทึกเป็น **dependency ภายนอก** ว่ามี UI redesign รอบใหญ่กำลังดำเนินอยู่ · การออกแบบหน้าจอ/route/ตำแหน่งตัวเลือกเทอม/หน้าตา flow ยืนยันการเขียนทับ เป็นงานของ **`UX/UI`** หลังจาก design นี้ผ่าน schema confirmation แล้ว และต้องมีคนเซ็นรับ UX artifact ก่อน `frontend-engineer` เริ่ม — เอกสารนี้กำหนดเฉพาะ **สัญญา**: ทุกหน้าต้องมีเทอมเป็นส่วนหนึ่งของ context, เทอมมาจาก `TTerm` เท่านั้น, และการเขียนทับต้องมีขั้นยืนยัน (§35.2)

> path `AITimeTableBackend/…` สัมพัทธ์กับ repo backend `sb-api-academic-timetable-ai` @ `6d997a336feac50828aa84383437dfabe05566bc` (HEAD ปัจจุบัน ตรงกับที่บันทึกไว้) · path `src/…` สัมพัทธ์กับ repo frontend `sb-tech-upgrade-web-system` @ `927ef84334935f9b99001fdb6daf5f6541ce4071` (**HEAD ปัจจุบัน — เลื่อนจาก `a2c9138d…` ที่ Rev 1–3 ใช้**) · `hash=pending-sha256` ทุกบรรทัด: ไม่มี shell ใน session นี้ ดูหมายเหตุหัวเอกสาร

> **Rev 10:** EVD-034 (ไม่มี proxy `years/[yearId]/terms`) ถอนออกจาก Evidence เพราะชี้ directory (hash ไม่ได้) — ข้อเท็จจริงยังจริงที่ `c212ca6` (มีเพียง `years/[yearId]/curriculums|plans`) → บันทึกใน §32.5 · บรรทัดของ EVD-026/028/031/035 ถูกแก้ให้ชี้บรรทัดประกาศ method (เดิมชี้ attribute/บรรทัดใกล้เคียง)

> ความเข้ากันได้ (รายละเอียด — Rev 12; ฉบับ Rev 10 อยู่ใน ประวัติ Git (`archive/pre-v3-unify`)): เพิ่มพารามิเตอร์/ฟิลด์ `sTermID` (ไม่ลบ/ไม่เปลี่ยนชนิดของเดิม) และเปลี่ยนความหมายของข้อมูลที่ผู้ใช้เห็น (แต่ละหน้าเห็นเฉพาะข้อมูลของเทอมตัวเอง) · **breaking ตั้งแต่ release:** SA-Q3 ปิด ("เริ่มเลย" — ผู้ใช้ 2026-09-30) = ไม่มีช่วงผ่อนผัน → caller ใดที่ไม่ส่ง `sTermID` ได้ `TermRequired` (VR-9) ทันทีที่ release · ผู้ใช้ยอมรับพฤติกรรมนี้แล้ว (เลือก "เริ่มเลย") · เงื่อนไขปฏิบัติ: backend + frontend ต้องออกใน release เดียวกัน · caller ภายนอกโมดูลที่เรียก endpoint เหล่านี้ไม่ทราบ (ไม่มีใน 2 Target)
> ข้อมูล/schema (รายละเอียด — Rev 10): changed — เพิ่มคอลัมน์ `sTermID varchar NULL` บน `Tbl_Setting`, `Tbl_ClassPeriod`, `Tbl_TeacherClassAssignment`, `Tbl_Timetable` (4 ตาราง) + index ที่แนะนำใน §27.5 (ง) · `Tbl_TeacherGroup`, `Tbl_TimetableClass`, `Tbl_LinkSubjectSetting(+Detail)` **ไม่เปลี่ยน** (derive ตามแม่) · **ต้องมี schema confirmation จากคนก่อน implement — SA ไม่เซ็นแทน**
> Migration (รายละเอียด — Rev 10): ลำดับ 5 ขั้นที่ §27.5 (จ): เพิ่มคอลัมน์ nullable → deploy code ที่อ่าน NULL ได้ → backfill เป็นเทอมแรกของปีตาม `dStart` (AC-028) → รายงานแถวที่แปลไม่ได้ให้คนอ่าน → เปิดโหมดบังคับเทอม · ไม่มี EF Migrations (DDL เป็น SQL มือ) และ backfill ข้าม 2 host จึง join ใน SQL เดียวไม่ได้ · **Rev 11:** ขั้น 4 เป็นข้อมูลประกอบ (ไม่ใช่จุดหยุดรอคน) · แถวของปีที่ไม่มี `TTerm` ค้าง NULL ไม่มีการจัดการพิเศษ (OQ-36) · **Rev 12:** ขั้น 3 บังคับสำหรับปีที่มี `TTerm` (OQ-37 — AC-028 คงอยู่) · ผู้ใช้ยืนยันว่าฐานข้อมูลโมดูลมีเฉพาะข้อมูลทดสอบ (เงื่อนไข Rev 11 ผ่านแล้ว — ยืนยันซ้ำถ้ามีข้อมูลจริงก่อน backfill, R36) · ขั้น 1–5 อยู่ใน release window เดียว (SA-Q3 — ไม่มี grace, ไม่มีวันที่ปฏิทิน) · ยังเป็นประตูมนุษย์ (migration/backfill — คนสั่งรัน `devops`)
> ความปลอดภัย (รายละเอียด — Rev 10): `sTermID` เป็น identity เพิ่มอีกตัวที่ backend **เชื่อจาก client** เหมือน `nSchoolID`/`nYear` วันนี้ (D1) จึงต้องผ่าน VR-8 ทุกครั้ง และไม่เปลี่ยนสมมติฐานว่าการคุม auth อยู่ชั้น gateway (OQ-1 ยังเป็น blocker ก่อน production) · *Rev 8: OQ-1 ปิด — ไม่มีสมมติฐาน gateway อีกต่อไป; auth = DES-018 (tenant binding BR-73 ครอบ `nSchoolID`; `sTermID` ยังต้องผ่าน VR-8)*
> ความกำกวม (รายละเอียด — Rev 12): SA-Q1 (ชื่อ/ชนิดคีย์เทอม) — ต้องได้คำตอบจากคน ก่อน implement · **SA-Q3 ปิด 2026-09-30** ("เริ่มเลย" = มีผลตั้งแต่ release ไม่มี grace; ผู้ใช้ไม่ได้ให้วันที่ปฏิทิน — ไม่มีการกำหนดวัน) · **OQ-37 ปิด 2026-09-30** ("ไม่ต้องสนใจข้อมูลเก่า" เฉพาะปีที่ไม่มี `TTerm`; AC-028 คงอยู่) · **SA-Q2 ปิด 2026-09-30 (OQ-36 — per user chat: legacy ไม่ต้องดูแล → BR-24, §27.5 จ; ต้องยืนยันซ้ำก่อนมีข้อมูล production)** · (Rev 8) OQ-8 **ปิด** 2026-09-29 → S1 / BR-17a (§34.3; บรรทัดเดิมอยู่ใน ประวัติ Git (`archive/pre-v3-unify`)) · (Rev 9) OQ-32 **ปิด** 2026-09-29 · ข้อความ Rev 10 ของบรรทัดนี้อยู่ใน ประวัติ Git (`archive/pre-v3-unify`)

---

## Change Log

- **Fallback:** (Rev 12) แถวในฐานข้อมูลที่ `sTermID` เป็น NULL = "ทั้งปี (legacy)" — อ่านได้ไม่ error และนับในชุด conflict ตาม BR-17a · request ที่ **ละเว้น** `sTermID` หลัง release → VR-9 `TermRequired` (ไม่มีช่วงผ่อนผัน — SA-Q3) · release ล้มกลางทาง (backfill ไม่ครบ/frontend ไม่ออกพร้อม) → ห้ามเปิดโหมดบังคับเทอมบางส่วน: ถอย release ทั้งชุด · ถ้า `TTerm` ของปีนั้นว่างหรือ endpoint Terms ล้มเหลว: หน้าที่ต้องเลือกเทอมต้องแจ้งผู้ใช้และ **ห้ามเดาเทอมเอง / ห้าม hardcode "เทอม 1"** (BR-23) · `sTermID` ที่ตรวจไม่ผ่าน VR-8 ถูกปฏิเสธก่อนเขียนทุกกรณี

- 2026-10-09 — แก้เฉพาะหัว approval provenance: บันทึกเซ็น 2026-10-04 ไม่ใช่คำตอบมนุษย์ตาม archive.md:2717; ไม่เปลี่ยน technical contract/URL/preselect/bridge/VR-8/VR-9 หรือ verdict BE-010; schema ใหม่/DDL/migration/shared-environment deploy รอยืนยันเจ้าของจริง

- 2026-10-09 — amend §34.2a ตาม OD-1 URL query และ OD-2 preselect ของ jtrp98 วันที่ 09/10/2026; คง workspace bridge/VR-8/VR-9/schema/cutover; approval เฉพาะ layout/flow ไม่ใช่ full artifact sign-off · ย้ายหัวประวัติ gate Rev 8–12 ที่ถูกแทนไป archive.md verbatim; หลักฐานใหม่อ้าง current working files

- 2026-10-07 — Migrated to split layout

---

## DES-010 — 35. การคัดลอกกติกา/ตารางข้ามเทอม-ปี — สัญญาเป้าหมายของ REQ-013

- **Fallback:** ถ้า `Copy/Apply` ล้มเหลวกลางทาง → **rollback ทั้ง transaction** ปลายทางต้องเหมือนก่อนเรียกทุกกรณี (ไม่มีสถานะครึ่งก้อน) · ถ้าปลายทางถูกแก้ไประหว่าง Preview→Apply → `status 0 DestinationChanged` และต้อง preview ใหม่ ห้ามเขียนต่อ · ถ้าผู้ใช้ไม่ยืนยันขณะปลายทางมีข้อมูล → `status 0 ConfirmationRequired` ไม่เขียนอะไร (AC-031 — ห้ามเขียนทับเงียบ ๆ) · ถ้า transaction ใช้ไม่ได้ในสภาพแวดล้อมจริง **ห้าม fallback ไปเขียนทีละชิ้นแบบเงียบ ๆ** ต้องกลับมา amend สัญญาก่อน · (Rev 5) `scope` ที่ไม่อยู่ใน enum ของ §35.7 → `status 0 InvalidCopyScope` ไม่เขียนอะไร · (Rev 6) artifact อ้าง template ที่ปลายทางไม่มี → `status 0 MissingTemplate` ไม่เขียนอะไร (BR-67) · จับคู่ได้บางส่วนโดยไม่ยืนยัน → `PartialMatchConfirmationRequired` (BR-68) · ของปลายทางนอก scope จะอ้าง template ที่ถูกลบ → `DependentsWouldBeOrphaned` (BR-70 — ยืนยันธุรกิจ OQ-28 ก) · (2026-10-11) capacity/ผู้ดูแลไม่อยู่ใน Copy ทุก scope; อ่านหน่วยปลายทางจาก School DB ตาม DES-013; ไม่เขียน/แทนที่ค่าชุดนี้ · (Rev 9) ผู้ใช้ไม่มีสิทธิ์เขียนของเมนูของ scope (DES-018 §43.2a) → 403 ไม่เขียนอะไร

> **สถานะสัญญา: `target` · `blocked-by` DES-009** — ต้องมีมิติเทอมก่อนจึงจะมี "เทอม-ปีปลายทาง" ให้เลือก (REQ-013 ระบุเอง) · write path นี้ **ยังไม่มีอยู่** ทั้งสองฝั่ง

**35.1 กฎกำกับ + ขอบเขตของ artifact**

กฎกำกับ: **คัดลอก = สร้างแถวใหม่ทั้งชุดที่ปลายทาง แล้ว re-point ทุก id ภายในชุดให้ชี้กันเองที่ปลายทาง** ห้ามแชร์แถวหรือ id ข้ามปลายทาง-ต้นทางเด็ดขาด (AC-032 — สอดคล้องกับ snapshot semantics §27.3)

| กลุ่ม (ผู้ใช้เลือกได้ตาม AC-030) | อ่านจากต้นทาง | เขียนที่ปลายทาง | id ที่ต้อง re-point |
|---|---|---|---|
| (1) กติกา/การตั้งค่า | `Tbl_Setting` 1 แถว (รวม `jSetMaxPeriodIndividually`, `jSetSubjectsClassContinuity`) | 1 แถวของ (school, year, term) ปลายทาง | — (แถวเดียวต่อหน่วย ตาม BR-4) |
| | `Tbl_ClassPeriod` (template ที่เลือก/ทั้งหมด) | แถวใหม่ `nPeriodID` ใหม่ | ทุกที่ที่อ้าง `nPeriodID` เดิม |
| | `Tbl_TeacherGroup` (`sTeacherIDs` + jsonb เวลา 7 วัน) | แถวใหม่ | `nClassPeriodID` → template ใหม่ (ถ้าไม่ re-point กลุ่มจะยังอยู่เทอมต้นทางตาม BR-25) |
| | `Tbl_TeacherClassAssignment` | แถวใหม่ | `sClassIDs` (ดู §35.4) |
| | `Tbl_LinkSubjectSetting` + `_Detail` | แถวใหม่ | `nSettingID` → setting ปลายทาง, `nPeriodID` → template ใหม่ |
| (2) ตารางที่สร้างเสร็จแล้ว | `Tbl_Timetable` + `Tbl_TimetableClass` (snapshot jsonb รายห้อง) | ตารางชุดใหม่ `isActive` ตามกติกา BR-19 | `nClassPeriodID` → template ปลายทาง, `nClassID` (ดู §35.4) |

**35.2 Phase 1 — `Copy/Preview` (อ่านอย่างเดียว ไม่เขียนอะไรเลย) — กลไกที่ทำให้ AC-031 เป็นจริง**

- **Input:** `{nSchoolID, src:{nYear, sTermID}, dst:{nYear, sTermID}, scope:["rules"|"timetable"], lstTimetableIDs?}` (ปลายทางเป็นเทอม-ปีใดก็ได้ที่ผู้ใช้เลือก รวมข้ามปี — AC-029)
- **Output:** (ก) รายการของที่ **มีอยู่แล้วที่ปลายทาง** แยกตามชนิด artifact พร้อมชื่อ/จำนวน (ข) รายการที่จะ **เพิ่ม** และที่จะ **ถูกเขียนทับ** (ค) คำเตือนการตรวจสอบก่อนคัดลอก: ห้องที่จับคู่ปลายทางไม่ได้, หลักสูตร/แผนที่ไม่มีในปีปลายทาง, template ที่ปลายทางมีชื่อซ้ำ (ง) `sPreviewToken` = ลายนิ้วมือสถานะปลายทางตอน preview
- **กติกา:** ถ้าปลายทางมี artifact ของ scope ที่เลือกอยู่แล้ว **แม้ชิ้นเดียว** ต้องคืนสถานะ "ต้องยืนยัน" — UI ห้ามข้ามขั้นนี้ และ **ห้ามมี code path ใดเรียก Apply ได้โดยไม่ผ่าน Preview**

**35.3 Phase 2 — `Copy/Apply` (เขียน) — synchronous, มี transaction, อ่านผลจริง**

- **Input:** `{nSchoolID, src, dst, scope, lstTimetableIDs?, sPreviewToken, isConfirmOverwrite:true, nTeacherID}`
- **Errors:** `status 0 ConfirmationRequired` (ไม่มี `isConfirmOverwrite` ขณะปลายทางมีข้อมูล) · `status 0 DestinationChanged` (`sPreviewToken` ไม่ตรงสถานะปลายทางปัจจุบัน → ต้อง preview ใหม่ — นี่คือสิ่งเดียวที่ป้องกัน last-writer-wins ได้ เพราะระบบไม่มี row version, D35) · `status 0 TermNotInYear` (VR-8) · `status 0 NothingToCopy` · `status -1` ตาม DES-002
- **Output:** `{status:1, data:{ mapping: [...], lstCreated: [...], lstOverwritten: [...], lstSkipped: [{reason}] }}` — **frontend ต้องอ่าน `status` และแสดงผลจริง** ห้ามทำซ้ำ D26/D10 (success modal ที่ไม่อ่าน response)
- **ชนิดการทำงาน:** **synchronous CRUD ครั้งเดียว ไม่ต้องมี job/queue/worker** — ปริมาณคือ setting 1 แถว + template จำนวนหลักหน่วย + กลุ่มครู (jsonb 7 คอลัมน์) + ตาราง 1 ชุด (แถวต่อห้อง) ซึ่งอยู่ในระดับเดียวกับ `Timetable/Set` ที่ทำ sync อยู่แล้ว (EVD-036, EVD-037) และ backend ไม่มี async/job ให้ใช้ (DES-005, D35)
- **Atomicity — ข้อบังคับของสัญญานี้:** `Copy/Apply` ต้องอยู่ใน **DB transaction เดียว** (commit ทั้งชุด หรือ rollback ทั้งชุด) · repo วันนี้ไม่มี transaction ที่ไหนเลย (D29) แต่ **นี่คือ path ใหม่ที่ยังไม่มีใครเรียก** จึงเพิ่ม transaction ได้โดยไม่เปลี่ยนพฤติกรรมของเดิม — และจำเป็น เพราะชุดกติกาที่คัดลอกครึ่งเดียว (เช่น ได้ template แต่ไม่ได้ link subject) เป็นความผิดที่ผู้ใช้มองไม่เห็น (R17)
- **ลำดับการเขียน (คงที่ เพื่อให้ re-point ได้):** `Tbl_Setting` → `Tbl_ClassPeriod` → `Tbl_TeacherGroup` → `Tbl_TeacherClassAssignment` → `Tbl_LinkSubjectSetting(+Detail)` → `Tbl_Timetable` → `Tbl_TimetableClass`
- **ความหมายของ "เขียนทับ" ต่อชนิดข้อมูล — Rev 6: แทนด้วย BR-66 (§35.8)** — ข้อเสนอ "เพิ่มซ้อน (additive) เป็นค่าเริ่มต้น" ของ Rev 4 **ถูกผู้ใช้ปฏิเสธ** (requirement.md OQ-22 ปิด 2026-09-28: เตือนแล้วแทนที่ทั้งหมด) · ข้อความเดิมอยู่ใน ประวัติ Git (`archive/pre-v3-unify`)

**35.4 การอ้างข้อมูล school DB — จุดที่คัดลอกตรง ๆ ไม่ได้**

`nClassID` ที่โมดูลเก็บคือ `TTermSubLevel2.nTermSubLevel2` ซึ่ง **เป็นแถวต่อเทอม** (มีคอลัมน์ `nTerm` — EVD-030) ดังนั้นการคัดลอกค่า id ตรง ๆ ไปเทอม-ปีอื่น จะทำให้ตาราง/assignment ปลายทางชี้ห้องของ **เทอมต้นทาง** = ข้อมูลข้ามเทอมโดยไม่ตั้งใจ (ผิด AC-026) และ `TCurriculum` ก็ผูกปี (`curr.nYear` — WebAPIController.cs:434) ทำให้การคัดลอกข้ามปีอาจอ้างหลักสูตรที่ปลายทางไม่มี

- **ข้อเสนอ: map ด้วย natural key** — ห้องปลายทาง = แถวของ `TTermSubLevel2` ที่ `(SchoolID, nTerm = เทอมปลายทาง, nTSubLevel, nTSubLevel2)` ตรงกับห้องต้นทาง (คู่ `nTSubLevel`+`nTSubLevel2` คือ "ม.1/1" ที่ผู้ใช้เข้าใจ) · หลักสูตร/แผน = จับคู่ตามปีปลายทาง
- **สิ่งที่จับคู่ไม่ได้** ต้องถูกรายงานใน Preview (§35.2 ค) · **Rev 6:** ผู้ใช้ตัดสินแล้ว (requirement.md OQ-23 ปิด 2026-09-28) = **เตือนแล้วคัดลอกส่วนที่จับคู่ได้ต่อ** → กติกาอยู่ที่ BR-68 (§35.8)
- **ค่าใน snapshot jsonb ไม่ต้อง map** — ชื่อวิชา/ครู/เครดิต/สี เป็น snapshot ตาม BR-20 (EVD-038) การคัดลอกคือการคัดลอก snapshot ตามเจตนาเดิมของ REQ-010

**35.5 สิทธิ์ / ความปลอดภัยของ path ใหม่**

- **ปลายทางต้องเป็นโรงเรียนเดียวกับต้นทางเสมอ** — endpoint ต้องไม่รับ `nSchoolID` ปลายทางแยก (ไม่มี requirement ให้คัดลอกข้ามโรงเรียน และ backend ไม่มี authorization ใด ๆ ที่จะกันได้ — D1)
- copy เป็น **write ที่แรงที่สุดต่อหนึ่ง request** ในโมดูล (หนึ่ง call สร้างชุดกติกาทั้งชุด) จึงต้องเข้ารอบ `security` ก่อน production พร้อมกับ D1/OQ-1 — และต้องบันทึก `CreatedBy/UpdatedBy` จาก `nTeacherID` เหมือน endpoint อื่น (ยังเป็นค่าที่ client ส่งมาโดยไม่พิสูจน์ — §9)

**35.6 Traceability** — REQ-013 · AC-029 (§35.2 input), AC-030 (`scope`), AC-031 (§35.2 + `ConfirmationRequired`/`DestinationChanged`), AC-032 (§35.1 กฎกำกับ + §35.4) · ขึ้นกับ DES-009 · ความเสี่ยง R17, R18

**35.7 Rev 5 — กลไก 5 จุดเข้า (`requirement.md` REQ-013 แก้ 2026-09-23) — amend สัญญานี้ในที่**

> สัญญานี้ยังไม่มี caller ใด (ไม่มี endpoint ทั้งสองฝั่ง และ UI Copy ปัจจุบันเป็น mock — EVD-071, D45) จึงแก้ในที่ภายใต้ `.v1` โดยไม่ bump version · §35.1–§35.5 ยังมีผล ยกเว้นจุดที่หัวข้อนี้ระบุว่าแทน

กฎกำกับเพิ่ม: **ขอบเขตการคัดลอกถูกกำหนดโดยจุดเข้าที่ผู้ใช้กด เพียงค่าเดียวต่อครั้ง — ไม่มีการผสมเมนูเอง** (AC-030) · `scope` ของ `Copy/Preview` และ `Copy/Apply` เปลี่ยนจาก `["rules"|"timetable"]` เป็น enum ค่าเดียว (แทน §35.2 input และคอลัมน์ "กลุ่ม" ของ §35.1):

| `scope` | จุดเข้า | artifact ที่คัดลอก | re-point / ขอบเขตตรวจ AC-031 |
|---|---|---|---|
| `all` | `/timetable` | ทุกแถวของ §35.1 (1)+(2) — 4 เมนู + ตารางที่สร้างเสร็จแล้ว (+ `Tbl_SubjectRoom` — DES-013) | ลำดับเขียนเดิมของ §35.3 · ตรวจครอบคลุมทุก artifact |
| `systemConditions` | `/timetable/settings` | **เฉพาะคอลัมน์เงื่อนไขระบบ** ของ `Tbl_Setting`: เพดานเดิม + ชั่วโมง (DES-014), คาบต่อเนื่องไม่พัก, `jSetMaxPeriodIndividually`, `nCourseIntensity`, ธง homeroom เดิม + `jHomeroomRestrictedTeachers` (DES-015 — Rev 6: ยืนยันว่าอยู่เมนูนี้, OQ-20 ข) | `Tbl_Setting` แถวเดียวถือ 2 เมนู → **partial-column update ห้ามทับ `jSetSubjectsClassContinuity` ของปลายทาง** · Rev 6: H1 เก็บเพียง `nTeacherID` (ระดับโรงเรียน) → ไม่ต้อง map |
| `subjectConditions` | `/timetable/subject-settings` | `Tbl_Setting.jSetSubjectsClassContinuity` (ทั้ง blob รวม `subjectGroups` — DES-017) + `Tbl_LinkSubjectSetting(+Detail)` + `Tbl_SubjectRoom` (Rev 6: ตั้งที่หน้านี้ — OQ-15 จ) | partial-column update ของ `Tbl_Setting` (เฉพาะ blob) · link ผูก `nPeriodID` → จับคู่ template ปลายทางตาม BR-67; จับคู่ไม่ได้ = **บล็อกทั้งหมด** (Rev 6 — OQ-20 ก) |
| `classPeriods` | `/timetable/create-class-period` | `Tbl_ClassPeriod` | ไม่มี artifact อื่นในชุดอ้างกลับ · `lstPlanIDs/lstClassIDs` ของ template ต้อง map ตาม §35.4 · Rev 6: ของปลายทางนอก scope ที่อ้าง template ที่จะถูกแทนที่ → BR-70 |
| `teacherConditions` | `/timetable/manage-timetable` | `Tbl_TeacherGroup` (+เวลาไม่ว่าง 7 วัน) เท่านั้น · Rev 6: `Tbl_TeacherClassAssignment` **ไม่คัดลอกในทุก scope** (REQ-006 ยกเลิก — requirement.md REQ-013 แก้ 2026-09-28) | กลุ่มผูก `nClassPeriodID` → จับคู่ template ปลายทางตาม BR-67; จับคู่ไม่ได้ = บล็อกทั้งหมด |

- **AC-031 ต่อ scope:** Preview คืน "ต้องยืนยัน" เมื่อปลายทางมี artifact **ของ scope นั้น** อยู่แล้ว — สำหรับ `systemConditions`/`subjectConditions` หมายถึงคอลัมน์ของเมนูตัวเองใน `Tbl_Setting` มีค่าที่ไม่ใช่ค่าเริ่มต้น (ไม่ใช่แค่ "มีแถว `Tbl_Setting`")
- ตารางที่สร้างเสร็จ (กลุ่ม (2) ของ §35.1) คัดลอกได้ **เฉพาะ `scope=all`** · `lstTimetableIDs` ใช้ได้เฉพาะ `all` — Rev 6: เลือกบางตารางได้ (BR-69)
- error เพิ่ม: `status 0 InvalidCopyScope` (ค่า `scope` ไม่อยู่ใน enum หรือส่ง `lstTimetableIDs` กับ scope ที่ไม่ใช่ `all`)
- ลำดับเขียนของ §35.3 ใช้ได้กับทุก scope โดยข้ามตารางที่ไม่อยู่ใน scope · transaction เดียวต่อ `Copy/Apply` ยังบังคับ
- Traceability เพิ่ม: AC-029 (ทั้ง 5 จุดเข้า), AC-030 (enum ค่าเดียว), AC-031 (ตรวจต่อ scope) · R25, D45 · OQ-20

**35.8 Rev 6 — กติกาที่ธุรกิจปิดแล้ว (requirement.md 2026-09-28: OQ-20 ก–ค, OQ-22, OQ-23) — amend สัญญานี้ในที่**

> ยังไม่มี caller → แก้ในที่ภายใต้ `.v1` (precedent ข้างบน) · หัวข้อนี้ **แทน** bullet "ความหมายของเขียนทับ" ของ §35.3 และการตัดสินที่ค้างใน §35.4/§35.7 · §35.1–§35.7 ส่วนอื่นยังมีผล (Preview→Apply, transaction เดียว, ลำดับเขียน, re-point, map ห้องด้วย natural key, `scope` enum)

กฎกำกับเพิ่ม: **การคัดลอกทับข้อมูลปลายทาง = แทนที่ทั้งหมดของ scope นั้นหลังผู้ใช้ยืนยัน · การอ้าง template ที่ปลายทางไม่มี = บล็อกทั้งคำสั่ง · ข้อมูล school DB ที่จับคู่ไม่ได้บางส่วน = คัดลอกส่วนที่จับคู่ได้หลังผู้ใช้ยืนยัน** — สองกรณีหลังแยกกันโดยเจตนาของธุรกิจ

- **BR-66 แทนที่ทั้งหมด (AC-031 — OQ-22 ปิด):** ปลายทางมี artifact ของ scope อยู่แล้ว → Preview คืน "ต้องยืนยัน" + รายการสิ่งที่จะถูกลบ/ทับ → Apply ที่มี `isConfirmOverwrite:true` **soft-delete ทุก artifact ของ scope นั้นที่ปลายทาง แล้วเขียนชุดที่คัดลอก ใน transaction เดียวกัน** (§35.3) — ห้ามเพิ่มซ้อน · ต่อ scope: `systemConditions` = ทับเฉพาะคอลัมน์เงื่อนไขระบบของ `Tbl_Setting` รวม `jHomeroomRestrictedTeachers` · `subjectConditions` = ทับ blob continuity ทั้งก้อน (รวม `subjectGroups`) + ลบ/เขียน `Tbl_LinkSubjectSetting(+Detail)` + `Tbl_SubjectRoom` · `classPeriods` = ลบ/เขียน `Tbl_ClassPeriod` · `teacherConditions` = ลบ/เขียน `Tbl_TeacherGroup` · `all` = ทุกข้อข้างบน **+ ตารางสอนทุกชุดของปลายทางถูกแทนด้วยชุดที่เลือก** (คำเตือนต้องแสดงรายชื่อตารางปลายทางที่จะถูกลบทุกชุด) · **2026-10-11 — jtrp98 ยืนยัน C1′ read-only แทน OQ-31 (ค)/OQ-33 เฉพาะค่าห้อง:** ความจุ/ครูผู้ดูแลอยู่ School DB ไม่คัดลอก/ลบ/ทับในทุก scope รวม `subjectConditions` และ `all`; mapping `Tbl_SubjectRoom` ยังอยู่สอง scope นี้ · Preview/Apply แสดงชัดว่าค่าห้องอ่านจากหน่วยปลายทาง ไม่สืบค่าของต้นทาง; DB transaction ของ Copy ครอบเฉพาะ module artifacts ไม่เขียน School DB ไม่มี distributed/external-write contract · ประวัติคำยืนยัน Rev 7/9/11 เก็บใน archive.md verbatim

- **BR-67 template ที่อ้างหาย = บล็อกทั้งหมด (AC-050 — OQ-20 ก ปิด):** scope `subjectConditions`/`teacherConditions` — ทุก `nPeriodID`/`nClassPeriodID` ที่ artifact อ้าง ต้องจับคู่ได้กับ template ที่ **มีอยู่แล้วที่ปลายทาง** · กติกาจับคู่ (**ยืนยันธุรกิจ — OQ-28 ข ปิด 2026-09-29**): ชื่อ template ตรงกันทุกตัวอักษร (ตัดช่องว่างหัวท้าย) **และ** ชนิดเดียวกัน (มาตรฐาน/กำหนดเอง — BR-7) **และ** พบเพียงแถวเดียว · 0 แถว หรือ > 1 แถว = "ไม่มี template ที่อ้าง" → Preview คืน `lstMissingTemplates:[{sourceTemplateName, referencedBy}]` และ Apply ปฏิเสธ **ทั้งคำสั่ง** ด้วย `status 0 MissingTemplate` (ไม่เขียนอะไร — ไม่ข้าม ไม่นำ template มาเอง) · scope `all` ไม่เข้ากติกานี้ (template ถูกคัดลอกมาด้วยและ re-point ตาม §35.1) · scope `systemConditions`/`classPeriods` ไม่มีการอ้าง template
- **BR-68 จับคู่ได้บางส่วน = เตือนแล้วคัดลอกส่วนที่จับคู่ได้ (AC-051 — OQ-23 ปิด):** ห้องเรียน/หลักสูตร/แผน ที่ map ตาม §35.4 ไม่ได้ → Preview คืน `lstUnmatched:[{kind:"class"|"curriculum"|"plan", source, reason}]` · Apply ต้องมี `isConfirmPartial:true` (ไม่มี ขณะที่ `lstUnmatched` ไม่ว่าง = `status 0 PartialMatchConfirmationRequired` ไม่เขียนอะไร) แล้วข้ามเฉพาะส่วนที่จับคู่ไม่ได้: แถวกริด (`Tbl_TimetableClass`) ของห้องเรียนที่จับคู่ไม่ได้ถูกข้าม · แผนที่จับคู่ไม่ได้ถูกตัดออกจาก `sPlanIDs`/`lstPlanIDs` · ห้องเรียนที่จับคู่ไม่ได้ถูกตัดออกจาก `lstClassIDs` ของ template · ตารางที่ **หลักสูตร** จับคู่ไม่ได้ถูกข้ามทั้งชุด (ตาราง = หลักสูตรเดียว — BR-18) · ทุกสิ่งที่ข้ามอยู่ใน `lstSkipped:[{kind, source, reason}]` ของผล
- **BR-69 เลือกบางตาราง (AC-030 — OQ-20 ค ปิด):** `scope=all` รับ `lstTimetableIDs` = ตารางต้นทางที่ผู้ใช้เลือก (0..ทุกชุด; **ไม่** จำกัดเฉพาะ `isActive=true`) · 0 ชุด = คัดลอก 4 เมนูโดยไม่มีตาราง (ตารางปลายทางยังถูกแทนตาม BR-66 — คำเตือนต้องบอกชัด) · id ที่ไม่ใช่ตารางของ (school, src) → `status 0 InvalidCopyScope` · `lstTimetableIDs` กับ scope อื่นยังเป็น `InvalidCopyScope` (§35.7)
- **BR-70 ของปลายทางนอก scope ที่อ้าง template ที่จะถูกแทนที่ (R29 — ยืนยันธุรกิจ OQ-28 ก ปิด 2026-09-29: บล็อก):** scope `classPeriods` แทนที่ template ของปลายทาง ขณะที่กลุ่มครู/link/ตารางของปลายทาง (นอก scope) ยังอ้าง `nPeriodID` เดิม → หลัง Apply จะอ้างของที่ถูกลบ (ไม่มีการกันลบ template ที่ถูกใช้ — §5.4) · **กติกา:** Preview คืน `lstDependents:[{kind, name, nPeriodID}]` และ Apply ปฏิเสธ **ทั้งคำสั่ง** ด้วย `status 0 DependentsWouldBeOrphaned` เมื่อมี dependents (ไม่เขียนอะไร — ไม่ปล่อยอ้างลอย ไม่ re-point เอง) · ผู้ใช้ต้องจัดการ dependents ที่ปลายทางก่อน แล้ว Preview ใหม่ · scope อื่นไม่เกิดกรณีนี้ (`all` แทนที่ dependents ทั้งหมดด้วย; เมนูอื่นไม่ลบ template)

*Inputs เพิ่ม:* `isConfirmPartial?: bool` ใน `Copy/Apply` · *Outputs เพิ่ม:* `lstMissingTemplates`, `lstUnmatched`, `lstDependents` ใน Preview; `lstSkipped` ใน Apply (มีอยู่แล้วใน §35.3 — ความหมายตาม BR-68)

*Errors เพิ่ม:* `status 0 MissingTemplate` (BR-67) · `status 0 PartialMatchConfirmationRequired` (BR-68) · `status 0 DependentsWouldBeOrphaned` (BR-70) — ทุกตัวไม่เขียนอะไร · ลำดับตรวจใน Apply: `InvalidCopyScope` → `TermNotInYear` → `DestinationChanged` → `MissingTemplate` → `DependentsWouldBeOrphaned` → `ConfirmationRequired` → `PartialMatchConfirmationRequired`

*Traceability เพิ่ม:* AC-030 (BR-69), AC-031 (BR-66), AC-050 (BR-67 + BR-70 — OQ-28 ปิด Rev 7), AC-051 (BR-68) · R25, R29 · OQ-28 (ปิด) · OQ-31 (ค)/OQ-33 overridden เฉพาะ capacity/ผู้ดูแล 2026-10-11; mapping วิชา→ห้องยังคัดลอกตามเดิม

> path `AITimeTableBackend/…` สัมพัทธ์กับ repo backend `sb-api-academic-timetable-ai` @ `6d997a336feac50828aa84383437dfabe05566bc` · path `src/…` สัมพัทธ์กับ repo frontend `sb-tech-upgrade-web-system` @ `927ef84334935f9b99001fdb6daf5f6541ce4071` · `hash=pending-sha256` (ไม่มี shell ใน session นี้ — ดูหมายเหตุหัวเอกสาร)

> **Rev 10:** EVD-041 อ่านเนื้อไฟล์แล้วที่ `c212ca6` → `confirmed`: modal นี้เรียก `TimetableService.copy` → Service Academic `timetables/copy` (`timetable-service.academic.ts:221`) = คัดลอกตาราง `/academic` รายห้องเรียน **ไม่ใช่** precedent ของ REQ-013 (ยืนยันหมายเหตุ Rev 5 ข้างล่าง) · ข้อความ Rev 4 ต่อไปนี้คงไว้เป็นประวัติ
> ~~**EVD-041 เป็น `inferred` เท่านั้น** — ทราบเพียงว่ามีไฟล์ชื่อนี้อยู่ในโมดูล `/academic`~~ (ซึ่งอยู่นอกขอบเขต §22) **ยังไม่ได้อ่านเนื้อหา** ห้ามใช้เป็นฐานของสัญญานี้หรืออ้างว่ามี precedent ที่ตรงกัน — บันทึกไว้เพื่อให้รอบถัดไปตรวจว่ามีอะไรใช้ซ้ำได้หรือไม่ · *(Rev 5: ไฟล์นี้เรียก Service Academic `timetables/copy` ซึ่งคัดลอกตาราง `/academic` รายห้อง-เทอม — คนละข้อมูลกับ `Tbl_*` ของโมดูลนี้ ใช้เป็น precedent ของ REQ-013 ไม่ได้)*

> Rev 5 — path `src/…` ด้านล่างสัมพัทธ์กับ repo frontend @ `e7a916e9a98e2ed7b84009c8929d9d833615777c+worktree` (ยังไม่ commit)

> ความเข้ากันได้ (รายละเอียด — Rev 10): endpoint ใหม่ 2 ตัว (`Timetable/Copy/Preview`, `Timetable/Copy/Apply`) + proxy 2 route ไม่มีการเปลี่ยน endpoint เดิม จึงไม่กระทบ caller ใด · ขึ้นกับ DES-009 ที่ต้องเสร็จก่อน
> ข้อมูล/schema (clarification 2026-10-04): REQ-013 ไม่เพิ่มตาราง/คอลัมน์ของ Copy เอง แต่ consume schema ของ DES-009/§27.5 และ DES-013/014/015/§27.6 เพื่อคัดลอกครบ artifact ตาม §35.9; gates การยืนยัน schema เหล่านั้นยังเปิด · C1′ เป็น external read-only dependency ไม่มี write/edit/copy contract ภายนอกที่ต้องเพิ่ม; ถ้ารอบ implement ต้องใช้ batch id ใหม่ต้องกลับ SA amend ก่อน ไม่เพิ่มเอง · วลี Rev 10 เดิมอยู่ใน ประวัติ Git (`archive/pre-v3-unify`)
> ความปลอดภัย (รายละเอียด — Rev 10): write ที่แรงที่สุดต่อ request ในโมดูล บน backend ที่ไม่มี authorization (D1) · บังคับปลายทาง = โรงเรียนเดียวกับต้นทาง (§35.5) และต้องเข้ารอบ `security` ก่อน production พร้อม OQ-1
> ความกำกวม (2026-10-11): SA-Q9 storage/permission ปิดตาม jtrp98 C1′ read-only; OQ-31 ค/OQ-33 overridden เฉพาะค่าห้อง ไม่ขอ external writer/edit/copy ใหม่; DES-009/schema mapping DES-013 ยังถือ gates ตาม §35.9; DES-014/015 schema+breaking ยืนยัน dev เท่านั้น ไม่มี DDL/release approval

---

**35.9 Dependencies / conditional implementation (amend 2026-10-11)**

- Copy ครบ 5 scopes consume term model/API (DES-009, BE-010), mapping `Tbl_SubjectRoom` (DES-013, BE-012) และคอลัมน์ชั่วโมง/`jHomeroomRestrictedTeachers` (DES-014/015, BE-013) ก่อน BE-011 เสร็จ · all/subjectConditions รวม mapping แต่ไม่รวม capacity/ผู้ดูแลจาก School DB; all/systemConditions รวมชั่วโมง/flag · ไม่ต้องรอ FE-024/FE-025/FE-027 เพื่อเขียน backend Copy แต่ schema/read/API ที่เกี่ยวข้องต้องยืนยันครบ
- **C1′ chosen (jtrp98 2026-10-11)**: Copy transaction เขียนเฉพาะ module DB; School DB อ่านอย่างเดียว ไม่มี RoomSetting/Set/editor/proxy/copy/external writer · ไม่ลบ/ทับ capacity/ผู้ดูแลของปลายทาง · BR-66 เปลี่ยนตามคำตอบธุรกิจจริง ไม่ได้ยกเลิกโดยอนุมาน; ประวัติ C2 และช่องทาง write ที่เคยรออยู่ archive.md
- **Auth ของ endpoint ใหม่เป็นส่วนของ BE-011:** Copy/Preview และ Copy/Apply ใช้สิทธิ์เขียนของ MenuID ตาม parsed scope ทั้งคู่ และสิทธิ์อ่านต้นทางเมนูเดียวกัน (§43.2a); scope ไม่ถูกต้อง = InvalidCopyScope ตาม §35.7 · tenant/audit ใช้ BR-73 (nTeacherID จาก client ไม่ใช่ identity ที่เชื่อถือได้) ซึ่งแทนคำอธิบาย as-built ใน §35.5 · ไม่เพิ่มสิทธิ์หรือข้อยกเว้น authentication

## Change Log

- **Fallback:** ถ้า `Copy/Apply` ล้มเหลวกลางทาง → **rollback ทั้ง transaction** ปลายทางต้องเหมือนก่อนเรียกทุกกรณี (ไม่มีสถานะครึ่งก้อน) · ถ้าปลายทางถูกแก้ไประหว่าง Preview→Apply → `status 0 DestinationChanged` และต้อง preview ใหม่ ห้ามเขียนต่อ · ถ้าผู้ใช้ไม่ยืนยันขณะปลายทางมีข้อมูล → `status 0 ConfirmationRequired` ไม่เขียนอะไร (AC-031 — ห้ามเขียนทับเงียบ ๆ) · ถ้า transaction ใช้ไม่ได้ในสภาพแวดล้อมจริง **ห้าม fallback ไปเขียนทีละชิ้นแบบเงียบ ๆ** ต้องกลับมา amend สัญญาก่อน · (Rev 5) `scope` ที่ไม่อยู่ใน enum ของ §35.7 → `status 0 InvalidCopyScope` ไม่เขียนอะไร · (Rev 6) artifact อ้าง template ที่ปลายทางไม่มี → `status 0 MissingTemplate` ไม่เขียนอะไร (BR-67) · จับคู่ได้บางส่วนโดยไม่ยืนยัน → `PartialMatchConfirmationRequired` (BR-68) · ของปลายทางนอก scope จะอ้าง template ที่ถูกลบ → `DependentsWouldBeOrphaned` (BR-70 — ยืนยันธุรกิจ OQ-28 ก) · (2026-10-11) capacity/ผู้ดูแลไม่อยู่ใน Copy ทุก scope; อ่านหน่วยปลายทางจาก School DB ตาม DES-013; ไม่เขียน/แทนที่ค่าชุดนี้ · (Rev 9) ผู้ใช้ไม่มีสิทธิ์เขียนของเมนูของ scope (DES-018 §43.2a) → 403 ไม่เขียนอะไร

- 2026-10-11 — amend BR-66/§35.9 ตาม REQ-013 และ jtrp98: C1′ School DB read-only จึงไม่ copy/delete/overwrite ค่าห้องทุก scope; mapping ยัง copy ใน subjectConditions/all, module transaction เดียว; เก็บข้อกำหนดเดิมที่ถูกแทน archive.md verbatim ไม่เปลี่ยน REQ/BR IDs

- 2026-10-07 — Migrated to split layout

