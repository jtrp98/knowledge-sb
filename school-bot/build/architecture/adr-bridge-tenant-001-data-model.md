# ADR-bridge-tenant-001 — แบบข้อมูลและฐานข้อมูล

> เอกสารส่วนหนึ่งของ [ADR-bridge-tenant-001 Rev 9](./adr-bridge-tenant-001.md) ที่ผู้ใช้อนุมัติเมื่อ 2026-11-19

## 4. Data model

### 4.1 ผู้ใช้ (AD-3)

ทุกกฎ "ไม่ซ้ำ/อ้างอิง" ด้านล่างบังคับในโค้ด (PK-only ไม่มี index อื่น — AD-21, AD-53)
- `SchoolBotUser(SchoolBotUserId, OrgId, Kind[student|staff], StudentCode?, FirstName, LastName, Status[active|disabled], audit)` — `Kind` บอกแค่ว่าเป็นนักเรียน (มีรหัสนักเรียน) หรือบุคลากร; `(OrgId, StudentCode)` ไม่ซ้ำเมื่อ Kind=student (OQ-31)
- `SchoolBotUserCredential(SchoolBotUserCredentialId, OrgId, UserId, Username, PasswordHash, HashAlgo, PasswordChangedAt, MustChangePassword, FailedCount, LockedUntil)` — 1:1 กับ user; `(OrgId, Username)` ไม่ซ้ำ; อ่านได้เฉพาะ repository ของ auth
- `SchoolBotUserRole(SchoolBotUserRoleId, OrgId, UserId, Role[org_admin|teacher|student], GrantedBy)` — **สิทธิ์รายบัญชี = role ที่กำหนดให้บัญชี** แต่ละ role มีชุดสิทธิ์คงที่ในโค้ด ไม่มีการเปิด/ปิดรายฟีเจอร์ (AD-27):

| Role | สิทธิ์ (คงที่) |
|---|---|
| `org_admin` | จัดการผู้ใช้/กลุ่ม/เทอมขององค์กร, กำหนด role, รีเซ็ตรหัสผู้ใช้ในองค์กร (AD-13), เห็นข้อมูลทุกกลุ่ม (เทียบ `IsSchoolAdmin` ของโหมด SB) |
| `teacher` | จัดการ CourseRun/เปิดปิดด่าน/ตรวจงาน/มอบหมาย/export คะแนนของกลุ่มที่ตนสอน (`SchoolBotGroupTeacher`) |
| `student` | เรียน/ทำด่าน/ส่งงาน/project ของตน |

  บัญชี `Kind=staff` มีได้หลาย role (`teacher` และ/หรือ `org_admin`); `Kind=student` มีได้แค่ `student` (AD-30) — ตรวจในโค้ดตอนกำหนด role

**กติกาบัญชี (AD-46, AD-51):**
- สร้างนักเรียน: `StudentCode` บังคับและไม่ซ้ำในองค์กร; username เริ่มต้น = `StudentCode` (admin เปลี่ยน username ได้ภายหลัง แต่ยังต้องไม่ซ้ำในองค์กร)
- สร้างบุคลากร: admin กำหนด username เอง
- `Kind` เปลี่ยนไม่ได้หลังสร้าง (staff↔student ต้องสร้างบัญชีใหม่) — ป้องกันข้อมูลการเรียนของนักเรียนไปผูกกับบัญชีครู
- ถอน `org_admin` หรือปิดบัญชี: ถ้าทำให้องค์กรไม่เหลือ `org_admin` ที่ active → ปฏิเสธเมื่อผู้ทำเป็น admin องค์กร; TAdmin ทำได้เสมอ (เพื่อแก้กรณีฉุกเฉิน) — ตรวจใต้ lock แถวองค์กรกัน admin 2 คนถอนกันเองพร้อมกัน

**การบังคับกฎไม่ซ้ำโดยไม่มี UNIQUE (AD-28):**
- สร้าง/เปลี่ยน username หรือ `StudentCode`: ใน transaction เดียว ถือ `pg_advisory_xact_lock(<hash ของ "user:{OrgId}:{lower(username)}">)` (หรือ `SELECT … FOR UPDATE` แถว `SchoolBotOrganization`) → ตรวจซ้ำ → INSERT → COMMIT (lock ปล่อยเอง)
- นับโควตา (AD-35) ใช้ lock แถวองค์กรเดียวกันเพื่อกันสร้างเกินโควตาพร้อมกัน
- `TokenHash` ของ session: token สุ่ม ≥ 256 bit โอกาสชนแทบเป็นศูนย์ + ตรวจซ้ำก่อน INSERT (ตาม `WebSessionRepository.cs:26` เดิม); `KeyHash` ของ license สร้างโดย TAdmin ใต้ lock เดียวกัน
- test ขนาน (2 คำขอพร้อมกัน username เดียวกัน → สำเร็จ 1 ล้มเหลว 1)
- `SchoolBotStaffRole` เดิม (ไม่มีผู้ใช้ในโค้ด) — **ตัดออกจาก baseline ใหม่**

### 4.2 องค์กร, สถานะ และกฎ (AD-2, AD-7, AD-14, AD-18, AD-19, AD-20)

ก่อนส่งงานส่วนผูกองค์กรใน SL-P1-03 ให้ยืนยัน [กติกาผูกครั้งแรกและหลักฐานหลัง hard delete](../../modules/auth/shared/oq.md) เทียบกับ AC-8.4b และ D32 ข้อความใน §4.2 บันทึกแบบเดิมที่ใช้ตั้งต้นทบทวนสองกรณีนี้

- `SchoolBotOrganization(OrgId, Name, OrgType[school|company|other], SchoolBrightId?, DirectorySource[schoolbright|standalone], IsSchoolBotEnabled default false, DisabledReason?, audit)` — **ไม่มีการลบ** (ไม่มีคอลัมน์ `IsDelete`); "หนึ่ง `SchoolBrightId` ต่อหนึ่งองค์กร" บังคับในโค้ด (AD-21)
- `SchoolBotOrgBindingHistory(OrgId, SchoolBrightId, Action[bind|unbind], ActorAdminId, At)`
- `SchoolBotOrgPolicy(OrgId, MaxAccounts)` — ใช้เฉพาะ `DirectorySource=standalone`; **`MaxAccounts` บังคับกรอกตอน TAdmin สร้างองค์กร standalone ไม่มีค่าเริ่มต้น และไม่ผูกกับ license** (AD-47) — องค์กรที่ผูก SB ไม่มีแถวนี้; **นับเฉพาะ `SchoolBotUser` ที่ `Status=active` และไม่ถูกลบ** (AD-35); สร้างบัญชีใหม่หรือเปิดบัญชีที่ปิดอยู่ถูกปฏิเสธเมื่อจำนวน active ≥ `MaxAccounts`; ลดโควตาต่ำกว่าที่มี → บัญชีเดิมใช้ต่อได้ แต่สร้าง/เปิดเพิ่มไม่ได้จนกว่าจำนวนจะต่ำกว่าโควตา

สถานะองค์กร (state machine):

```text
          สร้าง (TAdmin)
                 │
                 ▼
            [Disabled] ──(เปิด: ต้องมี license active ≥ 1)──► [Enabled]
                 ▲                                              │
                 └──────(ปิดด้วยมือ / เลิกผูก SB)────────────────┘
 ผูก SB:      ทำได้เฉพาะองค์กรที่ไม่มีข้อมูล standalone (ไม่มี SchoolBotUser/Group) → DirectorySource=schoolbright
 เลิกผูก SB:  → Disabled (DisabledReason=unbound) ข้อมูลอยู่ครบ; เปิดได้อีกเมื่อผูกใหม่ (AD-19)
 license หมดอายุ/ถูก revoke ระหว่าง Enabled (AD-22): องค์กรยัง Enabled แต่ทุก API ได้ LICENSE_REQUIRED (AC-2.3)
                                              ต่อ/ออก license ใหม่แล้วใช้ต่อได้ทันที ไม่ต้องเปิดองค์กรใหม่
```

**นิยาม "เคยใช้งาน" (AD-26, AD-29, D32)** = เคยมีข้อมูลการเรียนใน `OrgId` นั้นอย่างน้อย 1 แถว นับข้อมูลที่ยกเลิก ถูก soft delete หรือถูกลบถาวร การ login, activate เครื่อง, สร้างผู้ใช้หรือกลุ่ม และงาน TAdmin เพียงอย่างเดียวไม่นับ

| ข้อมูลการเรียน | ตาราง |
|---|---|
| attempt | `SchoolBotAttempt`, `SchoolBotLessonMissionAttempt` |
| คะแนน / การตรวจ / สอบซ่อม | `SchoolBotSubmission`, `SchoolBotAssessment`, `SchoolBotScorePreview`, `SchoolBotRetakeGrant` |
| การเปิด/ปิดด่าน | `SchoolBotLessonMissionAccessEvent` |
| Level ของนักเรียน | `SchoolBotLearnerLevel` |
| project | `SchoolBotProject` |
| CourseRun | `SchoolBotCourseRun` |
| การมอบหมาย | `SchoolBotAssignment` |

การตรวจตอนผูกหรือผูกใหม่ใช้หลักฐานใน `SchoolBotAuditEvent` ร่วมกับแถวข้อมูลการเรียนทั้ง 11 ตาราง วัด query นี้ใน R-18 ตาม AD-53
```sql
SELECT EXISTS (SELECT 1 FROM public."SchoolBotAttempt"                  WHERE "OrgId" = @orgId)
    OR EXISTS (SELECT 1 FROM public."SchoolBotLessonMissionAttempt"     WHERE "OrgId" = @orgId)
    OR EXISTS (SELECT 1 FROM public."SchoolBotLessonMissionAccessEvent" WHERE "OrgId" = @orgId)
    OR EXISTS (SELECT 1 FROM public."SchoolBotSubmission"               WHERE "OrgId" = @orgId)
    OR EXISTS (SELECT 1 FROM public."SchoolBotAssessment"               WHERE "OrgId" = @orgId)
    OR EXISTS (SELECT 1 FROM public."SchoolBotScorePreview"             WHERE "OrgId" = @orgId)
    OR EXISTS (SELECT 1 FROM public."SchoolBotRetakeGrant"              WHERE "OrgId" = @orgId)
    OR EXISTS (SELECT 1 FROM public."SchoolBotLearnerLevel"             WHERE "OrgId" = @orgId)
    OR EXISTS (SELECT 1 FROM public."SchoolBotProject"                  WHERE "OrgId" = @orgId)
    OR EXISTS (SELECT 1 FROM public."SchoolBotCourseRun"                WHERE "OrgId" = @orgId)
    OR EXISTS (SELECT 1 FROM public."SchoolBotAssignment"               WHERE "OrgId" = @orgId)
    OR EXISTS (SELECT 1 FROM public."SchoolBotAuditEvent"
               WHERE "OrgId" = @orgId AND "Event" = 'organization_learning_started'
                 AND "EntityType" = 'organization' AND "EntityId" = @orgId) AS "HasLearningData";
```
ใช้ `SchoolBotAuditEvent` เดิมเก็บ `organization_learning_started` หนึ่งรายการต่อองค์กรใน transaction ที่เขียนข้อมูลการเรียนครั้งแรก ใช้ `OrgId` และ `EntityId` เป็นรหัสองค์กร เก็บหลักฐานตลอดอายุองค์กรเพื่อให้นับข้อมูลที่ถูกลบถาวรตาม D32 และเก็บเฉพาะข้อมูลระดับองค์กร การผูกและการเขียนข้อมูลการเรียนต้องล็อกแถวองค์กรเดียวกันด้วย `SELECT ... FOR UPDATE` และตรวจบริบทโรงเรียนอีกครั้งภายใน transaction

**กติกาผูก/ผูกใหม่:**
- หนึ่ง `SchoolBrightId` ผูกได้หนึ่งองค์กร (ตรวจในโค้ด)
- ผูกครั้งแรกเมื่อ `HasLearningData = false` แม้มี `SchoolBotUser` หรือ `SchoolBotGroup` แล้ว ให้ TAdmin ยืนยันคำเตือนว่าบัญชี standalone จะเข้าใช้ไม่ได้หลังผูกและคงบัญชีเดิมไว้ องค์กร standalone ที่เคยใช้งานแล้วผูกครั้งแรกไม่ได้ (AD-50, AC-8.4/8.4b)
- เลิกผูก → Disabled (AD-19)
- ผูกใหม่ (AD-23): ถ้า `HasLearningData = false` ผูกกับโรงเรียน SB ใดก็ได้ (แก้กรณีผูกผิด); ถ้า `true` ผูกได้เฉพาะ `SchoolBrightId` ล่าสุดใน `SchoolBotOrgBindingHistory` (เหตุผล: `LearnerId/ClassroomId` ในข้อมูลเดิมเป็น id ของโรงเรียนเดิม)
### 4.3 Term / กลุ่ม / Level / การมอบหมาย (AD-6)

(ทุกตารางมี `OrgId`; ไม่มี index อื่นนอกจาก PK; การอ้างอิงและกฎไม่ซ้ำบังคับในโค้ด — AD-21, AD-53)
- `SchoolBotTerm(SchoolBotTermId, OrgId, AcademicYear, TermCode, Name, StartsOn, EndsOn, IsCurrent)` `(OrgId, AcademicYear, TermCode)` ไม่ซ้ำ; current ได้หนึ่งเดียว
  - **เทอมเริ่มต้น (AD-33):** สร้างองค์กร standalone แล้วระบบสร้างปีการศึกษาไทยปัจจุบัน 2 เทอม รูปเดียวกับ SB (`TYear.NumberYear` + `TTerm.NumberTerm` ✔ `SBE/Tyear.cs:10`, `SBE/Tterm.cs:12`): `AcademicYear` = ปี พ.ศ., `TermCode` = `'1'` (16 พ.ค.–31 ต.ค.) และ `'2'` (1 พ.ย.–31 มี.ค. ปีถัดไป) → แสดง `2569-1`, `2569-2`; admin องค์กรแก้ชื่อ/วันที่/เพิ่มเทอมได้ — วันที่ผู้ใช้ยืนยันแล้ว (AD-40)
  - **เทอมปัจจุบัน (AD-44):** = เทอมที่วันนี้อยู่ในช่วง; ช่วงปิดภาคเรียน **1 เม.ย.–15 พ.ค.** ถือ **เทอมล่าสุดที่จบไปแล้ว** (เทอม 2 ของปีก่อน) เป็นเทอมปัจจุบัน นักเรียนยังเข้าได้ — เลือกตามกฎนี้ใน `ITermPort.GetCurrentAsync` ไม่พึ่ง flag `IsCurrent` ที่ต้องตั้งมือ (`IsCurrent` ใช้เมื่อ admin บังคับเลือกเท่านั้น); เทอมที่ admin แก้วันจนช่วงเวลาซ้อน/เว้น ใช้กฎ "เทอมที่เริ่มล่าสุดแต่ไม่เกินวันนี้"
  - **สร้างปีถัดไปอัตโนมัติ (AD-44):** งานตามเวลา (scheduled job) สร้างปีการศึกษาถัดไป 2 เทอมให้ทุกองค์กร standalone ล่วงหน้า (เสนอวันที่ 1 มี.ค. ของทุกปี) แบบ idempotent (ข้ามถ้ามีแล้ว ตรวจใต้ lock แถวองค์กร); ทำไม่ทันหรือ job ล้ม → สร้างแบบ lazy ตอนเรียก `GetCurrentAsync` ครั้งแรกที่ไม่พบเทอม
  - โหมด SB ใช้เทอมของ SchoolBright เหมือนเดิม — กฎ 1 เม.ย.–15 พ.ค. ใช้เฉพาะ standalone (โหมด SB เดิมโยน `AuthNotConfigured` เมื่อไม่มีเทอมปัจจุบัน — ควรใช้กฎเดียวกันไหมเป็นงาน build/check พิจารณาใน P2)
  - ปีการศึกษาไทยเริ่ม พ.ค. ดังนั้นเดือน ม.ค.–เม.ย. ยังนับเป็นปีการศึกษาของปีก่อน (เช่น ก.พ. 2570 = ปีการศึกษา 2569 เทอม 2)
  - CourseRun ของ standalone เก็บ `NYear` = `AcademicYear`, `NTerm` = `TermCode`; โหมด SB เก็บ id ภายในของ SB (`TYear.NYear`, `TTerm.NTerm`) เหมือนเดิม — UI แสดงผ่าน `ITermPort` เสมอ ไม่แสดงค่าดิบ
- `SchoolBotGroup(SchoolBotGroupId, OrgId, TermId, Name, LevelId?, Kind[classroom|custom], IsActive)`
- `SchoolBotGroupMember(SchoolBotGroupMemberId, OrgId, GroupId, UserId, NumberInClass?, JoinedAt, LeftAt?)`
- `SchoolBotGroupTeacher(SchoolBotGroupTeacherId, OrgId, GroupId, UserId, Role[homeroom|teacher])`
- `SchoolBotLearnerLevel(SchoolBotLearnerLevelId, OrgId, LearnerId, TermKey, LevelId, Source[provider|manual], SetBy)` — ใช้ `TermKey = "{NYear}-{NTerm}"` แทน `TermId` เพื่อใช้ได้ทั้ง 2 โหมด (โหมด SB ไม่มีแถวใน `SchoolBotTerm`)
- **Level ของนักเรียน (AD-31, AD-34):** `ILevelPort.GetLevelOfLearnerAsync` = แถว `Source=manual` ใน `SchoolBotLearnerLevel` ถ้ามี (ครูแก้ได้ทั้ง 2 โหมด) มิฉะนั้นค่าจากแหล่ง:
  - โหมด SB: ห้องของนักเรียนในเทอม (`TStudentClassroomHistory` → `TTermSubLevel2.NTsubLevel` → `TSubLevel.MasterCode`) → `SchoolBotLevel` ที่ `MasterCode` เท่ากัน; ไม่พบ/ว่าง → ไม่มี Level (UI ให้ครูเลือกเอง)
  - โหมด standalone: Level ของกลุ่ม (`SchoolBotGroup.LevelId`) หรือแถว manual
  - **ใช้ทำอะไร (AD-43):** ช่วยครูเลือก (แนะนำหลักสูตรที่ Level ตรงกับนักเรียน/กลุ่ม, กรองและจัดกลุ่มนักเรียนตาม Level ในหน้ามอบหมาย) และแสดงในรายงาน/export — **ไม่มอบหมายอัตโนมัติ** และไม่จำกัดว่าครูมอบหมายหลักสูตร Level ไหนได้
  - ครูยกเลิกการ override ได้ (ลบแถว manual แบบ soft) → กลับไปใช้ค่าจากแหล่ง
  - **override มีผลเฉพาะเทอมนั้น (AD-38):** ค้นแถว manual ด้วย `TermKey` ของเทอมปัจจุบันเท่านั้น — เทอม/ปีใหม่ไม่มีแถว manual จึงกลับไปใช้ระดับชั้นจาก SB อัตโนมัติ ครูแก้ใหม่ได้; ใช้กฎเดียวกันกับ standalone เพื่อให้พฤติกรรมเหมือนกัน
  - **เฟสแรกเฉพาะ ป.1–6 (AD-39):** TAdmin สร้าง `SchoolBotLevel` ที่มี `MasterCode` `211`–`216` เท่านั้น; ระดับชั้น SB อื่น (อนุบาล, ม.1–6) ไม่มี Level อัตโนมัติ → ครูกำหนดเอง; ขยายภายหลังแค่เพิ่มแถว Level พร้อม master code ไม่ต้องแก้ schema
- **Master code ระดับชั้น (AD-34) — ผลสำรวจ:**
  - พบคอลัมน์ `TSubLevel.MasterCode` ✔ `SBE/TsubLevel.cs:40` (varchar(20) มี index `public_TSubLevel_INDEX_VV_120101_120100` ✔ `JabjaiSchoolSingleDBPostgreSQLDBContext.cs:9655,9692`) และ `TLevel.MasterCode` ✔ `SBE/Tlevel.cs:28` (ตารางที่ `TSubLevel.NTlevel` ✔ `SBE/TsubLevel.cs:12` อ้างถึง — น่าจะเป็นระดับใหญ่ เช่น ประถม/มัธยม ยังไม่ยืนยันค่า)
  - ค่าที่ใช้จริงในโค้ด SchoolBright (service อื่น อ่านเองแล้ว): ประถม `211`–`216`, ม.ต้น `311`–`313`, ม.ปลาย `411`–`413`, อนุบาล `100`, `111`, `113` ✔ `target/schoolbright-microservice/sb-service-student-affiar/src/ServiceStudentAffair.Application/Assessments/Rules/EqRules.cs:17-19` และ `.../Behavior/Rules/ScoreWindowResolver.cs:100-115` (ช่วงชั้นสะสม 211→216 ฯลฯ)
  - **ยังไม่ยืนยัน (อนุมานจากลำดับ):** `211` = ป.1 … `216` = ป.6, `311` = ม.1 … `413` = ม.6; รายการอนุบาลอาจไม่ครบ (มี `100`, `111`, `113` แต่ไม่เห็น `112`) — ไม่พบตาราง master ที่ระบุชื่อของรหัสเหล่านี้ใน EF model (`TMasterData` มี `MasterCode/MasterType` ✔ `SBE/TmasterDatum.cs:8-18` แต่โค้ดที่พบใช้กับสัญชาติ/ศาสนา/เชื้อชาติเท่านั้น) → ต้องดึง `SELECT DISTINCT "MasterCode", "SubLevel" FROM "TSubLevel"` จาก DB จริงก่อนกำหนดค่า (TODO-11)
  - **ออกแบบ:** เพิ่ม `SchoolBotLevel.MasterCode varchar(20) NULL` (Level เป็นเนื้อหากลาง TAdmin กำหนดรหัสตอนสร้าง Level) — หนึ่ง Level ต่อหนึ่ง master code (ไม่ซ้ำ บังคับในโค้ด); Level ที่ไม่มีรหัสใช้ได้กับ standalone/override เท่านั้น
  - **ไม่ต้องมี `SchoolBotLevelMapping` แล้ว** เพราะ master code เป็นรหัสกลางเหมือนกันทุกโรงเรียน (ตาราง mapping รายโรงเรียนจำเป็นเฉพาะถ้าโรงเรียนใส่ master code ผิดหรือว่าง — กรณีนั้นใช้ override ของครูแทน); ถ้าภายหลังพบว่าหลายโรงเรียนไม่กรอก master code ค่อยเพิ่ม mapping เป็น migration
- CourseRun ของ standalone: `PlanCourseIds` ว่างเสมอ

#### 4.3.1 การมอบหมาย (AD-36)

```text
SchoolBotAssignment(
  SchoolBotAssignmentId, OrgId, TermKey,
  TargetKind  [group | learner],
  TargetRef   group: ClassroomId (SB) / SchoolBotGroupId · learner: TUser.SId (SB) / SchoolBotUserId
  CurriculumKey uuid           -- หลักสูตร (คงที่ข้าม revision)
  LessonKey     uuid NULL      -- NULL = ทั้งหลักสูตร, มีค่า = บทเรียนเดียวในหลักสูตรนั้น
  Status [active | cancelled], AssignedBy, AssignedAt, CancelledBy?, CancelledAt?, audit)
index: ไม่มี (PK-only, AD-53)
```

- **หน่วย:** หลักสูตรทั้งหลักสูตร หรือบทเรียนเดียว — ไม่มีรายด่าน (ด่าน/กิจกรรมตามบทเรียนที่ได้รับ)
- **ทำไมใช้ Key ไม่ใช่ Id:** `SchoolBotCurriculum` มีหลาย revision (`CurriculumKey` + `Revision` ✔ `schoolbot_db.sql` Rev7 Section 003) id เปลี่ยนทุก revision แต่ `CurriculumKey`/`LessonKey` คงที่ → มอบหมายครั้งเดียวใช้ได้ต่อเมื่อหลักสูตรเผยแพร่ revision ใหม่; ตอนแสดงใช้ revision ที่เผยแพร่ล่าสุด
- **ห้ามซ้ำ:** `(OrgId, TermKey, TargetKind, TargetRef, CurriculumKey, LessonKey)` ที่ active ได้แถวเดียว — โค้ด + lock + idempotency ledger (AD-28, AC-5.2); มอบทั้งหลักสูตรแล้วมอบบทเรียนในหลักสูตรเดียวกันซ้ำอีก = ไม่ผิดแต่ไม่มีผลเพิ่ม (union)
- **สิ่งที่นักเรียนเห็น (union):**
  ```text
  assigned(learner, term) = active assignments ที่
        (TargetKind=learner AND TargetRef=learner)
     OR (TargetKind=group   AND TargetRef ∈ groups ของ learner ในเทอมนั้น — จาก IGroupPort)
  visibleLessons = ∪ { ทุกบทเรียนของหลักสูตร  ถ้า LessonKey IS NULL
                       บทเรียน LessonKey       ถ้ามีค่า }   (ใน revision ที่เผยแพร่ล่าสุด)
  ```
  บทเรียนที่ไม่อยู่ใน `visibleLessons` **ไม่แสดงเลย** (ไม่ใช่แสดงแบบล็อก)
- **query:** อ่าน assignment ของนักเรียนครั้งเดียวต่อการเปิดแผนที่ — group ids มาจาก `IGroupPort.GetGroupOfLearnerAsync` แล้วใช้ `TargetRef = ANY(@groupIds)` (ไม่ query ใน loop)
- **ยกเลิก (AD-49):** ตั้ง `Status=cancelled` (ไม่ลบ) ได้แม้นักเรียนเริ่มทำแล้ว — บทเรียนซ่อนจากนักเรียน (ถ้ายังได้จาก assignment อื่นก็ยังเห็น); attempt/คะแนน/ความคืบหน้าเดิม **ไม่ถูกลบ** และยังแสดงในรายงานครูและ export; มอบหมายกลับ = สร้างแถว active ใหม่ นักเรียนทำต่อจากความคืบหน้าเดิมได้ (ความคืบหน้าผูกกับนักเรียน + บทเรียน/กิจกรรม ไม่ได้ผูกกับ assignment id)
- **หลักสูตร retire หลังมอบหมาย (AD-52):** assignment ที่ active ยังใช้ได้จนจบเทอมของ `TermKey` นั้น โดยแสดง **revision ที่เผยแพร่ล่าสุดก่อน retire** (revision สุดท้าย); หลังจบเทอมไม่แสดงอีก; หน้าครูไม่ให้เลือกหลักสูตรที่ retire แล้วสำหรับการมอบหมายใหม่ (รวมการมอบหมายกลับหลังยกเลิก)
- **ตรวจตอนมอบหมาย:** หลักสูตรต้องเผยแพร่อยู่และไม่ retire; `LessonKey` ต้องอยู่ใน revision ที่เผยแพร่ล่าสุด; target อยู่ในองค์กรและครูมีสิทธิ์ (`ITeachingPort`)
- **ใช้ทั้ง 2 โหมด** (D1): โหมด SB `TargetRef` ของกลุ่ม = ห้อง SB

**ผลกระทบต่อ Lesson Missions ปัจจุบัน** (✔ `APP/.../Curriculum/LessonMissionCatalog.cs:9-18,51,74-83` จาก grep):
- ตอนนี้แผนที่ด่านอิงหลักสูตรที่เผยแพร่ **1 ชุดต่อ Level** (`CONFLICTING_PUBLISHED_MAP` :83) และนักเรียนเห็นครบ 6 Level โดยครูเปิด/ปิดด่านด้วย `SchoolBotLessonMissionAccessEvent` (ห้อง × Level × เทอม × ด่าน)
- หลัง AD-36: แผนที่ของนักเรียนสร้างจาก `visibleLessons` แทนการเห็นทุก Level — หน้าเลือก Level 1–6 เปลี่ยนเป็นรายการหลักสูตร/บทเรียนที่ได้รับ (จัดกลุ่มตาม Level ของหลักสูตรได้)
- `AccessEvent` (เปิด/ปิดรายด่าน) **คงไว้เป็นชั้นที่สอง** ภายในบทเรียนที่มอบหมายแล้ว (AD-42): มอบหมาย = เห็นบทเรียน, AccessEvent = ด่านไหนเปิดเล่น; ด่านของบทเรียนที่ไม่ได้มอบหมายไม่แสดงแม้มี AccessEvent เปิด
- ข้อจำกัด "1 map ต่อ Level" (OQ-15) ไม่จำเป็นอีกต่อไปเพราะนักเรียนเห็นตามที่มอบหมาย ไม่ใช่ตาม Level — ยกเลิกได้ภายหลังโดยไม่ขัด AD-36 (คงไว้ในเฟสแรกเพื่อลดงาน)
- **พฤติกรรมเปลี่ยนสำหรับทุกองค์กร:** นักเรียนจะเห็นแผนที่ว่างจนกว่าครูมอบหมาย — UI ต้องมีสถานะ "ครูยังไม่ได้มอบหมายบทเรียน" และหน้าครูต้องมีทางลัด "มอบหมายทั้งหลักสูตรให้ทั้งห้อง" (R-15)
- Level ของนักเรียน (§4.3) ใช้เป็นตัวช่วยแนะนำ/กรองตอนครูมอบหมาย ไม่ได้จำกัดสิ่งที่นักเรียนเห็นและไม่มอบหมายอัตโนมัติ (AD-43)
- CourseRun (สอบ/งาน) ไม่เปลี่ยน — ยังผูกห้อง × หลักสูตรตามเดิม (การมอบหมายควบคุมแค่การมองเห็นบทเรียนใน Lesson Missions)

### 4.4 Schema ใหม่และการเคลียร์ SchoolBotDB (AD-15)

**หลักการ schema ใหม่**
- ทุกตารางที่มี `SchoolId` → เปลี่ยนเป็น `OrgId` (ไม่มี `SchoolId` เหลือใน SchoolBotDB); ตารางเนื้อหากลางเป็น `OrgId NULL`
- **PK-only (AD-21)**: ไม่มี FOREIGN KEY / UNIQUE / CHECK ตามมติ 2026-10-26 (✔ `schoolbot_db.sql:8`); `OrgId` เป็น logical reference ไป `SchoolBotOrganization` — บังคับในโค้ด (repository ทุกตัวรับ `OrgId` จาก `OrgContext`) + isolation test (AC-2.1)
- **ไม่มี index อื่นนอกจาก PRIMARY KEY (AD-53)** — เหมือนแนว Rev7 ที่ไม่ประกาศ index; กฎไม่ซ้ำที่สำคัญต่อความปลอดภัย (`(OrgId, Username)`, `TokenHash`, `KeyHash`) บังคับในโค้ดภายใต้ lock — **ไม่มี UNIQUE เลย (AD-28)**; query ที่กรองด้วย `OrgId`/`TokenHash`/`KeyHash` เป็น sequential scan — วัดใน P1 และเพิ่ม index ได้เฉพาะเมื่อผู้ใช้อนุมัติ (R-18)
- เพิ่มตารางใหม่ §4.1–4.3 (12 ตาราง; รวม 33 + 12 = 45 ตาราง); ตัด `SchoolBotStaffRole`; **ไม่มี `SchoolBotAdminRole`** (AD-25) และ **ไม่มี `SchoolBotLevelMapping`** (AD-34); `SchoolBotLevel` เพิ่มคอลัมน์ `MasterCode`
- กระทบยอดแล้ว ✔: โค้ด 34 entity / 484 property = Rev7 32 ตาราง / 450 คอลัมน์ + `SchoolBotLessonMissionAccessEvent` (13) + `SchoolBotLessonMissionAttempt` (20) + `SchoolBotLesson.ImportSource` (1) (`DatabaseSelfCheck/Program.cs:100-136`, `SchoolBotDbContext.cs:221-244`) — Rev8 รวมทั้งหมดนี้แล้ว

**ทางเลือกการ reset**

| | A. แทน baseline ด้วย `schoolbot_db.sql` Rev8 (เสนอ) | B. คง Rev7 + migration เดียวที่ drop/recreate |
|---|---|---|
| ความเข้าใจใน 6 เดือน | อ่านไฟล์เดียวรู้ schema ทั้งหมด | ต้องอ่าน Rev7 + 002 + migration ใหม่ ซ้อนกัน และส่วนใหญ่ของ Rev7 ถูก drop ทิ้ง |
| ความเสี่ยง | ต้องเคลียร์ DB ทุก env (ตกลงแล้วว่าทำได้) | เท่ากัน (ก็ drop ทั้งหมดอยู่ดี) |
| ประวัติ | git history + changelog ใน header | ใน migration chain |
| `002_lesson_import_source.sql` | รวมคอลัมน์ `ImportSource` เข้า baseline แล้วเลิกใช้ไฟล์ 002 | คงไว้ |

เหตุผลที่เสนอ A: ยังไม่มีข้อมูลจริงและไม่มีระบบ migration chain (ไม่มี EF migration) การมี baseline เดียวที่ตรงกับโค้ดทำให้ `DatabaseSelfCheck` และ scaffold ตรงกันง่ายที่สุด; หลังจากนี้ (เมื่อเริ่มใช้งานจริง) การเปลี่ยน schema ต้องเป็น migration เพิ่มเท่านั้น

**สคริปต์ (AD-24 — ผู้ใช้รันเอง arch ไม่ได้รัน):**
- [reset-schoolbotdb-rev8-precheck.sql](../db/reset-schoolbotdb-rev8-precheck.sql) — อ่านอย่างเดียว: นับแถวทุกตาราง `SchoolBot%`, license/binding ที่ active, ร่องรอยการใช้งานต่อ `SchoolId`, เนื้อหากลาง, ตารางอื่นใน schema
- [reset-schoolbotdb-rev8.sql](../db/reset-schoolbotdb-rev8.sql) — หัวไฟล์เตือนทำลายข้อมูล + คำแนะนำ `pg_dump` + ลำดับ env; PART A DROP (รายชื่อชัดเจน) → PART B CREATE 45 ตาราง PK-only ไม่มี index อื่น (ใน `BEGIN … COMMIT` เดียว) → PART C VERIFY หลัง COMMIT; ไม่มี seed (AD-24, AD-25); TODO ที่ค้าง: 1, 2, 8, 9 (งาน build/DBA) และ 11 (ยืนยัน master code) — 3, 5, 6, 7, 10 ปิดใน Rev 6, 4 ปิดใน Rev 7
- `schoolbot_db.sql` Rev7 และ `schoolbot_db_rollback.sql` คงไว้เป็นประวัติ — เมื่อผู้ใช้ Accept ADR ให้ DBA ยก CREATE ของ Rev8 เป็น `schoolbot_db.sql` Rev8 (baseline ใหม่) และปรับ rollback ตาม

**ขั้นตอนเคลียร์ต่อ environment** (ทุกขั้นห้ามพิมพ์ค่า secret; การ drop เป็นงานทำลายข้อมูล ต้องมี human confirmation แยกตามนโยบาย DBA)
1. **ยืนยันว่าไม่ได้ใช้งานจริง**: รัน precheck บันทึกผลลง runbook — พบการใช้งานจริงให้หยุดและถามผู้ใช้
2. backup (`pg_dump` ของตาราง `SchoolBot*` ตามคำแนะนำในหัวไฟล์) แม้จะเคลียร์ได้
3. รัน `reset-schoolbotdb-rev8.sql` ทั้งไฟล์ แล้วดูผล VERIFY ทุกข้อต้องเป็น `ok`
4. re-scaffold/แก้ entity ใน `ENT/` + `SchoolBotDbContext.cs` ให้ตรง Rev8; ปรับ memory store (`INF/Repositories/Storage/Memory/*`, `LicenseStoreSnapshot.cs`, `CurriculumStoreSnapshot.cs`)
5. ปรับ `DatabaseSelfCheck` (ปัจจุบันตรวจ 34 entity / 484 property และชนิด `SchoolId` ของ Session/Idempotency — `backend/tools/ServiceSchoolBot.DatabaseSelfCheck/Program.cs:98-172`, `:154`, `:157`) ให้ตรง 45 ตาราง Rev8 แล้วรันผ่าน
6. ไม่ seed อะไร: หลักสูตรกลางล้างทิ้ง (AD-24), TAdmin ใช้สิทธิ์เดิมไม่ต้องมีตาราง role (AD-25) — TAdmin สร้างองค์กร/license/หลักสูตรใหม่ผ่านหน้าจอ
7. ถ้าข้อ 1 พบ license/binding: ออก license ใหม่ให้องค์กรใหม่ และให้ Desktop ที่เกี่ยวข้อง activate ใหม่

ลำดับ env: local/dev (memory mode ไม่ต้องทำ) → dev → staging (ถ้ามี) → prod; prod ทำเมื่อข้อ 1 ยืนยันว่า 0 แถวที่เป็นการใช้งานจริง

**License / entitlement ที่ออกไปแล้ว**
- ถ้ามี (ตรวจในข้อ 1): หลังเคลียร์ `license_id/binding_id` ใน entitlement จะหาไม่เจอ → `DesktopKeyAsync` คืน null → Desktop ได้ `LICENSE_REQUIRED` (ปลอดภัย fail closed) ต้อง activate ใหม่ด้วย license ใหม่
- ไม่ต้องหมุน signing key เพราะ entitlement เก่าใช้ไม่ได้อยู่แล้ว (อายุ ≤ 3 วัน และ license ไม่มี) — หมุนเฉพาะถ้า key เป็น dev key ใน prod (`DESK/internal/license/trusted_keys.go:10-25` ฝังแค่ `schoolbot-dev-1`)
- entitlement รูปใหม่: `org_id` (เสมอ) + `school_id` (เฉพาะ SB-linked เพราะ Desktop ใช้ส่งให้ gateway login) → Desktop ต้องออกรุ่นใหม่ที่อ่าน `org_id` (P5); รุ่นเก่ายังใช้ได้กับองค์กรที่ผูก SB ถ้ายังส่ง `school_id`

### 4.5 Principal และ hash อิง `OrgId` (AD-8)

ตั้งแต่ baseline ใหม่ ไม่มีรูปเก่าให้รองรับ:
- web: `org:{OrgId}:{profileId}` (แทน `{SchoolId}:{profileId}` ✔ `GatewayPrincipalResolver.cs:112`)
- desktop: `org:{OrgId}:desktop:{type}:{id}` (แทน ✔ `GatewayPrincipalResolver.cs:98`)
- standalone: `org:{OrgId}:sb:{kind}:{userId}` (namespace `sb` แยกจาก id ของ SB เผื่อองค์กรเคยเปลี่ยนโหมด)
- owner key ของ project (`ProjectService.cs:168`) และ query `(OrgId, OwnerKind, OwnerId)` (แทน `ProjectRepository.cs:49`)
- hash ที่มี tenant เป็น input ใช้ `OrgId`: ✔ `SchoolAssessmentAuthority.cs:79`, `LicenseAdminService.cs:78`, idempotency tuple `(OrgId, Principal, Operation, RequestKey)` (แทน `SchoolId` ใน [idempotency-001.md](./idempotency-001.md) §1 — ต้องแก้เอกสารนั้นตาม)
- `admin:{id}` ของ TAdmin ไม่เปลี่ยน

### 4.6 สิทธิ์ของ TAdmin (AD-25, AD-17)

- **ไม่แยก role**: ทุก username ใน TAdmin ทำได้ทุกอย่างเหมือนปัจจุบัน (✔ `GatewayPrincipalResolver.cs:79-81` ให้ `content_author/content_approver/license_admin` ครบอยู่แล้ว) — งานใหม่ (จัดการองค์กร, ผูก/เลิกผูก SB, กฎองค์กร, สร้าง admin คนแรกขององค์กร, รีเซ็ตรหัส admin องค์กร) เพิ่มให้ TAdmin ทุกคนแบบเดียวกัน
- ไม่มีตาราง `SchoolBotAdminRole` และไม่มี seed
- การกระทำของ TAdmin ต่อองค์กรบันทึกใน `SchoolBotOrgBindingHistory` / `SchoolBotAuditEvent` (`Actor = admin:{id}`) เพื่อย้อนดูได้ว่าใครทำ
- ข้อจำกัดที่ยอมรับ: TAdmin คนใดก็ปิดองค์กร/เลิกผูก/รีเซ็ตรหัส admin องค์กรได้ — ลดความเสี่ยงด้วย audit + ข้อความยืนยันบนหน้าจอ (R-10)

### 4.7 ไฟล์ที่ต้องเปลี่ยนจาก `SchoolId` เป็น `OrgId` (file:line; ✔ = arch ตรวจเอง)

| กลุ่ม | ไฟล์:บรรทัด |
|---|---|
| Entity `SchoolId int` (23) | `ENT/SchoolBot{Assessment:42, Attempt:44 ✔, CourseRun:38, CourseRunActivity:30, GradeSlot:40, GradingJob:34, LessonMissionAccessEvent:7, LessonMissionAttempt:7, LevelProposal:38, License:36, LicenseBinding:36, Project:30, ProjectRevision:28, RetakeGrant:30, ScoreExport:28, ScoreMapping:28, ScoreOutbox:44, ScorePreview:34, ScorePreviewItem:30, ScoringPolicy:26, Session:40, StaffRole:30 (ตัด), Submission:36}.cs` |
| Entity `SchoolId int?` (11) | `ENT/SchoolBot{Activity:36, AuditEvent:32, Criterion:32, Curriculum:38, Idempotency:42, Lesson:32, Level:28, LevelPromotionPolicy:28, Mission:32, QuestionBank:34, Release:36}.cs` |
| DbContext / schema | `INF/Common/Databases/SchoolBotDbContext.cs`; `INF/Migrations/002_lesson_import_source.sql`; knowledge `build/db/schoolbot_db.sql`, `schoolbot_db_rollback.sql` |
| Trust boundary | ✔ `API/ConfiguredGatewayPeerVerifier.cs:8`; ✔ `API/GrpcServices/GatewayIdentity.cs:8-40`; ✔ `GatewayPrincipalResolver.cs:64-70,79-81,83,92-93,98,104-114,138,150,157`; `GatewayExportPrincipalResolver.cs:18-19`; `PrincipalResolvers.cs:11-50`; `SchoolBotGrpcRunner.cs:32,39-40`; `SchoolBotGrpcMetadata.cs:29,32,191`; `LicenseGrpcService.cs:67,76,91,225` |
| License | `LicenseRepository.cs:35,61,145,172,183`; `LicenseRepository.Mapping.cs:11,28`; `LicenseAdminService.cs:31,65-66,78,241`; `LicenseDeviceService.cs:354`; `LicenseDeviceService.Persistence.cs:50,138`; `INF/Protos/ServiceSchoolBot/License.proto:34,56,68,79` (เปลี่ยน `school_id` เป็น `org_id` ได้เลยเพราะยังไม่ใช้งาน — ต้อง sync proto ไป gateway) |
| Session | `WebSessionRepository.cs:15,22-33,42-43,57`; `WebSessionRepository.Mapping.cs:11,30`; `TenantRecheckService.cs:27,33,59` |
| Application services | `TeacherRunService.cs:22,49,53,54,58,73,100,105,293-294,344-345,492-493,605`; `LearningSubmissionService.cs:34-35,42,46,49,111-112,195,200,273,278`; `ScoreExportService.cs:40-41,56,63,209,251,370`; `AssessmentReadService.cs:26,65,84,170`; `LevelPromotionService.cs:90`; `ProjectService.cs:138,168,188,200`; `ProjectAuthorizationService.cs:29`; `CurriculumService.Content.cs:62,82,99,123`; `LessonMissionService.cs:22,59,119,183,208`; `LessonMissionGrpcService.cs:121-122` |
| Repositories SchoolBotDb | `AssessmentRepository.cs:20-35,49,61`; `ScoreExportRepository.cs:15,20,42`; `ProjectRepository.cs:49,85,96`; `LessonMissionRepository.cs:32,39,47,56,64,78`; `IdempotencyRepository.cs:24,35`; `CurriculumRepository.cs:226-248`; `ReleaseRepository.cs:16,131`; `SchoolBotUnitOfWork.cs:102` |
| เป็น SchoolBright adapters | ✔ `SchoolAssessmentAuthority.cs` (อ่านเองช่วง 42-49, 66-79, 92-129, 150-214, 274-279, 300-372); `LessonMissionClassroomAuthority.cs:27-123`; `SchoolProfileRepository.cs:12-28`; `MasterAccountRepository.cs:29`; ✔ `PostgresGradeDestination.cs:39-50,87,109,234,262,330`; DI ✔ `InfrastructureServiceExtensions.cs:32-39,44`; `ApplicationServiceExtensions.cs:50-51` |
| Gateway | ✔ `SchoolBotRequestPreparation.cs:26-42`; ✔ `GatewayCallMetadataInterceptor.cs:25,68`; `DeviceEntitlementVerifier.cs:25` (grep); `SchoolBotHttpPipeline.cs:264-296`; `ApiServiceExtensions.cs:37-58,72-118`; `JwtKeyRing.cs:40-46` |
| Desktop | `DESK/desktopservice.go:317-366`; `DESK/gatewaysession.go:43,49-83`; `DESK/internal/license/types.go:35,54-69`; `host_token.go:27-43`; `verifier.go:59,112,142,149-159`; `trusted_keys.go:10-25` |
| Frontend | `FE/features/auth/components/LoginForm.tsx:59-86`; `FE/middleware.ts:14-32`; `FE/lib/auth.ts:1,7-9,48-58`; `FE/app/api/auth/web/login/route.ts:32-62,80-103`; `FE/app/api/service-school-bot/[...path]/route.ts:31,76,88` |
| Tooling | `backend/tools/ServiceSchoolBot.DatabaseSelfCheck/Program.cs:98-172` |

---

### 4.8 (Rev 10) Session และ audit การ login

> Rev 10 (Accepted 2026-11-19, ผู้ใช้อนุมัติในแชท "อนุมัติ Rev 10") [สรุปมติอยู่ที่ §R10 ของหน้าหลัก](./adr-bridge-tenant-001.md) และ flow อยู่ที่ §3.9 ของ[เอกสาร Bridge](./adr-bridge-tenant-001-bridge.md) ตารางทั้งหมดยังเป็น PK-only (AD-21, AD-28, AD-53)

**ผู้ใช้ของ SB-linked ไม่มีแถวใน `SchoolBotUser`** (AD-55): ตัวตนเก็บใน session (`IdentityProvider=schoolbright`, `ProfileKind`, `ProfileId`) ส่วนชื่อ สถานะ และสิทธิ์อ่านสดจาก SB ผ่าน `IPeoplePort` ตาม §3.3 ทั้งนี้ D4/AD-3 ไม่เปลี่ยน และโควตา (AD-20) ยังนับเฉพาะ standalone

**`SchoolBotSession` (มีใน Rev8 แล้ว ✔ `reset-schoolbotdb-rev8.sql:296-318`) — ปรับก่อนตรึง baseline ใน SL-P1-01**

| คอลัมน์ | Rev8 | Rev 10 เสนอ |
|---|---|---|
| `IdentityProvider` | `schoolbright \| schoolbot \| tadmin` (TODO-2) | ใช้ค่าเดียวกับ claim `src`: `standalone \| schoolbright \| tadmin` (เปลี่ยน `schoolbot` เป็น `standalone` เพื่อไม่ให้สับสนกับชื่อระบบ) |
| `ProfileKind` / `ProfileId` | มีแล้ว | = `kind` / `ref` ของ subject (`student` → `TUser.SId`, `staff` → `TEmployee.SEmp`, standalone → `SchoolBotUserId`) |
| `Channel` | default `'desktop'` | `web \| desktop \| admin` **ไม่มีค่าเริ่มต้น** (บังคับใส่) |
| `SourceTokenExpiresAt` | อายุ token ของแหล่งเดิม | **ตัดออก** เพราะ Rev 10 ไม่เก็บ token ของ SB แล้ว |
| `SourceTokenHash` | - | **เพิ่ม** `varchar(64) NULL` เก็บ SHA-256 (hex) ของ token ของ SB ที่ใช้ exchange เพื่อกันแลกซ้ำ (OQ-R10-1) **ไม่เก็บตัว token** · ตรวจซ้ำใต้ `pg_advisory_xact_lock(hash("sbtoken:{SourceTokenHash}"))` ตามแนว AD-28 เป็น sequential scan (R-18) จึงตรวจเฉพาะ session ที่ `CreateDate` ยังอยู่ในอายุ token ของ SB (≤ 12 ชม.) |
| `AbsoluteExpiresAt` | - | **เพิ่ม** `timestamptz NOT NULL` เป็นอายุสูงสุดของ session family **SB-linked/TAdmin = exchange + 12 ชม.** (OQ-R10-5 ปิดแล้ว) ส่วน standalone ใช้ค่าเริ่มต้นของระบบ (ยังไม่กำหนดใน ADR นี้) |
| `RevokeReason` | - | **เพิ่ม** `varchar(32) NULL` (`logout`, `reuse`, `password_reset`, `org_disabled`, `account_inactive`, `admin`) |
| `DeviceJkt` | มีแล้ว | ใช้เก็บ hash ของ `deviceId` ของ desktop (claim `dev`) |

**`SchoolBotLoginEvent` (ใหม่ — AD-57) ตารางที่ 46**

```sql
CREATE TABLE public."SchoolBotLoginEvent" (
    "SchoolBotLoginEventId" bigint GENERATED ALWAYS AS IDENTITY NOT NULL,
    "OccurredAt"     timestamptz  NOT NULL,
    "OrgId"          integer      NULL,          -- NULL เมื่อ orgId ที่ส่งมาไม่มีจริง (เก็บค่าที่ส่งมาใน "OrgIdRequested")
    "OrgIdRequested" integer      NULL,
    "Source"         varchar(16)  NOT NULL,      -- standalone | schoolbright | tadmin
    "Channel"        varchar(16)  NOT NULL,      -- web | desktop | admin
    "Step"           varchar(24)  NOT NULL,      -- password (standalone) | exchange (SB-linked/TAdmin) | refresh | logout
    "Username"       varchar(100) NULL,          -- standalone: lower(trim) ของที่ผู้ใช้พิมพ์ · exchange: NULL (School Bot ไม่เห็น username/รหัสของบัญชี SB) · ไม่มีรหัสผ่านหรือ token ในตารางนี้เด็ดขาด
    "ProfileKind"    varchar(16)  NULL,          -- รู้เมื่อ map สำเร็จ
    "ProfileId"      integer      NULL,
    "SessionId"      integer      NULL,          -- logical ref → SchoolBotSession (ไม่มี FK)
    "Result"         varchar(32)  NOT NULL,      -- success | invalid_credentials | account_locked | account_inactive | org_unavailable | org_mismatch | use_schoolbright_login | license_required | device_not_entitled | rate_limited | sb_token_invalid | sb_token_expired | sb_token_reused | sb_unavailable | sb_contract | session_revoked
    "Reason"         varchar(200) NULL,          -- เหตุผลจริงสำหรับคนตรวจ (เช่น "SB 403 AccountLocked") ห้ามมีค่าลับ
    "UpstreamStatus" integer      NULL,          -- HTTP status จาก SB (เฉพาะ schoolbright)
    "ClientIp"       varchar(45)  NULL,
    "DeviceJkt"      varchar(64)  NULL,
    "UserAgent"      varchar(256) NULL,
    "RequestId"      uuid         NOT NULL,
    "LatencyMs"      integer      NULL,
    CONSTRAINT "PK_SchoolBotLoginEvent" PRIMARY KEY ("SchoolBotLoginEventId")
);
```

- **การเขียน**: login/refresh ที่สำเร็จ INSERT ใน transaction เดียวกับ `SchoolBotSession` ถ้า audit ล้มจะไม่ออก session (fail closed) ส่วนผลที่ไม่สำเร็จเขียนแบบ best-effort ถ้าล้มให้ log error พร้อม `RequestId` แต่ยังตอบ client ตามปกติ
- **ห้ามเก็บ**: รหัสผ่าน, token ของ SB/School Bot (เก็บได้แค่ `SourceTokenHash` ใน session), `trustedDeviceToken`, OTP และ body ของ response จาก SB
- **ขอบเขตของ audit (OQ-R10-1)**: รหัสผิด การล็อก และ 2FA ของบัญชี SB เกิดที่ SB ก่อน exchange จึงอยู่ใน `TB_LoginAttempts` ของ SB ไม่อยู่ในตารางนี้ ตารางนี้มีทุก login ของ standalone, ทุก exchange (สำเร็จหรือล้ม), refresh และ logout
- **การอ่าน**: TAdmin เห็นทุกองค์กร ส่วน admin องค์กร (`org_admin`) เห็นเฉพาะ `OrgId` ของตน (หน้าจอทำใน P3/P4 ตาม UX) การ export ต้องผ่าน audit ของ TAdmin
- **ระยะเก็บ**: **180 วัน** (OQ-R10-4 ปิดแล้ว 2026-11-19) ลบด้วย job รายวันแบบ batch และยังผูกกับ OQ-10 (PDPA) ก่อนเปิด production
- **performance (R-18)**: PK-only จึงเป็น sequential scan เมื่อค้นตาม `OrgId`/`Username` และตารางนี้โตเร็วที่สุดในระบบ ให้วัดใน SL-P1-05 พร้อม query ตัวแทน "login ของ username X ในองค์กร Y 30 วันล่าสุด" ถ้าเกินเกณฑ์ ให้เสนอ index (`OrgId, OccurredAt`) ให้ผู้ใช้อนุมัติตาม AD-53 · rate limit ในขั้น 1 ของ §3.9 **ห้ามนับจากตารางนี้** ให้ใช้ตัวนับในหน่วยความจำหรือ Redis แทน
- **ผลต่อสคริปต์**: `reset-schoolbotdb-rev8.sql` (PART B + VERIFY นับ 46 ตาราง) และ `DatabaseSelfCheck` ต้องปรับใน SL-P1-01/02 ซึ่งทำได้แล้วเพราะ Rev 10 อนุมัติแล้ว 2026-11-19 (arch ยังไม่แก้ SQL เพราะเป็นงานของ DBA)

## Changelog

- 2026-11-19 arch: บันทึกการอนุมัติ Rev 10 (ผู้ใช้: "อนุมัติ Rev 10") · ป้าย §4.8 เปลี่ยนจาก Proposed เป็น Accepted · ข้อความ "หลังผู้ใช้อนุมัติ" ของผลต่อสคริปต์เปลี่ยนเป็นทำได้แล้ว

- 2026-11-19 arch: §4.8 ปรับตามการปิด OQ
  - เพิ่ม `SchoolBotSession.SourceTokenHash` กันแลก token ของ SB ซ้ำ (OQ-R10-1)
  - `AbsoluteExpiresAt` = exchange + 12 ชม. สำหรับ SB-linked/TAdmin (OQ-R10-5)
  - `SchoolBotLoginEvent` เปลี่ยน `Step`/`Result` เป็นแบบ exchange (ตัดขั้น `sb_*` ของการส่งต่อ 2FA) และ `Username` ว่างสำหรับ exchange
  - ระบุขอบเขตของ audit (รหัสผิดของบัญชี SB อยู่ที่ SB)
  - เก็บ 180 วัน (OQ-R10-4)
- 2026-11-19 arch: เพิ่ม §4.8 (ร่าง Rev 10 Proposed) session และ audit การ login
