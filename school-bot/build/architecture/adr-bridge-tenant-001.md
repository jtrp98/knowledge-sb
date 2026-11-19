---
owner: arch
status: proposed
module: auth
affects: [curriculum, management, licenses, app-shell, quiz]
updated: 2026-11-18
---

# ADR-bridge-tenant-001: องค์กรเป็นแกน tenant + Bridge (canonical model + port/adapter) + login แบบ standalone

> Rev 7 · แก้ล่าสุด 2026-11-19 · เขียนโดย arch · ขอโดย นายช่าง (ตามโจทย์ผู้ใช้ D1–D8, คำแก้เรื่อง Bridge, คำตอบ §10, คำตอบชุด P1, คำตอบ OQ-B9..B12 วันที่ 2026-11-18, คำตอบ OQ-B13..B15/OQ-30/32/33/B4/B8 และคำตอบชุดสุดท้าย OQ-11/12/B7/49/B16/B17 วันที่ 2026-11-19)
> สคริปต์ reset ที่ออกแบบตาม ADR นี้: [reset-schoolbotdb-rev8-precheck.sql](../db/reset-schoolbotdb-rev8-precheck.sql), [reset-schoolbotdb-rev8.sql](../db/reset-schoolbotdb-rev8.sql) (ร่าง ยังไม่มีใครรัน — ผู้ใช้จะรันเอง)
> สถานะ: **Proposed** — ผู้ใช้ตอบคำถามออกแบบแล้ว (ดู [Decisions](#decisions-ผใชตดสน-2026-11-18)) แต่ยังไม่ได้สั่ง Accept ADR
> ฐาน requirement: [standalone-login-spec-draft.md](../../modules/auth/standalone-login-spec-draft.md) (D1–D8, OQ-21..35)
> แก้/แทนบางส่วนของ: มติ 010 (ใช้ Login/User เดิม), มติ 011 (ใช้ DB เดิม 4 ตัว) และ baseline [schoolbot_db.sql](../db/schoolbot_db.sql) Rev7 (ดู §4.4)

ตัวย่อ path: `BE` = `target/sb-web-school-robot/backend/src`, `INF` = `BE/ServiceSchoolBot.Infrastructure`, `APP` = `BE/ServiceSchoolBot.Application`, `API` = `BE/ServiceSchoolBot.API`, `ENT` = `INF/Entities/SchoolBotDb`, `SBE` = `INF/Entities/JabjaiSchoolSingleDB` (EF model ของ school DB SchoolBright), `GW` = `target/schoolbright-microservice/sb-api-gateway/src`, `DESK` = `target/sb-web-school-robot/app`, `FE` = `target/sb-web-school-robot/frontend`
หลักฐานที่ arch เปิดอ่านเองมีเครื่องหมาย ✔ ที่เหลือมาจาก subagent สำรวจ (read-only) ยังไม่ได้ตรวจซ้ำ ดู [§11](#11-ระดับความมั่นใจของหลักฐาน)

## Decisions (ผู้ใช้ตัดสิน 2026-11-18)

> source: คำตอบผู้ใช้ส่งต่อโดยนายช่าง 2026-11-18 (สรุปจากคำพูดจริง) · คำพูดที่ยกมา: Bridge "ระบบใดๆ ก็ตามแต่ จะทำฟังก์ชั่น ตัวแปรเดียว และให้ port ไปลง db นั้นๆ เอง", องค์กร "สร้างหน้าผูกให้หน่อย และสร้าง SchoolBotOrganization จัดการที่นั้น มีระบบผูก", ข้อมูลเดิม "มันยังไม่ได้เริ่มใช้ school-bot เลย เพราะงั้น SchoolBotDB เคลียร์ได้ไม่มีปัญหา"

| # | การตัดสินใจ | กระทบส่วน |
|---|---|---|
| AD-1 | Bridge = **canonical model + port/adapter ใน backend** ไม่ใช่ MCP/JSON protocol | §3 |
| AD-2 (OQ-21) | ชื่อ entity องค์กร = **`SchoolBotOrganization`** (คอลัมน์ `OrgId`) | ทั้งเอกสาร |
| AD-3 (OQ-22) | ผู้ใช้ standalone: **ตารางเดียว + enum `Kind`** + **ตาราง credential แยก** + **ตาราง role** | §4.1 |
| AD-4 | **backend ออก token** ของ standalone, **gateway เป็นผู้ตรวจ** | §3.7 |
| AD-5 (OQ-19) | **หน้า login กลางหน้าเดียว เลือกองค์กรก่อน**: ผูก SB → login SchoolBright เหมือนเดิม; ไม่ผูก → บัญชี SchoolBot · **username unique ต่อองค์กร** | §3.7 |
| AD-6 (OQ-7) | **บังคับมีเทอม** ระบบสร้างเทอมเริ่มต้นให้ | §4.3 |
| AD-7 (OQ-24) | **ไม่สร้างองค์กรอัตโนมัติ**: หน้า TAdmin สร้าง/จัดการ `SchoolBotOrganization` และผูก/เลิกผูกโรงเรียน SB | §4.2 |
| AD-8 | principal string และ hash **อิง `OrgId`** | §4.5 |
| AD-9 (OQ-23) | ข้อมูลนักเรียนเท่ากันทั้ง 2 โหมด: รหัส, ชื่อ, นามสกุล + **เลขที่ (nullable)** | §3.4 |
| AD-10 | **ไม่ใช้ mTLS**: shared key จาก env (`ServiceSchoolBotKey`) ระหว่าง gateway กับ backend | §3.8 |
| ~~AD-11~~ | ~~แยก role ของ TAdmin ในเฟสแรก~~ — **ถูกแทนด้วย AD-25** | §4.6 |
| AD-12 (OQ-13) | standalone ทำได้ทุกอย่าง **รวม export คะแนน**; ขาดแค่ **ผูกวิชา** และ **ส่งเกรด/คะแนนเข้า SchoolBright** | §3.2 |
| AD-13 (OQ-25) | **admin ขององค์กร** รีเซ็ตรหัสผ่านผู้ใช้ในองค์กร | §3.7 |
| AD-14 (OQ-29) | กฎรายองค์กรเฟสแรก: **จำนวนบัญชีสูงสุด + สิทธิ์รายบัญชี**; กฎ username/password ยังไม่ทำ | §4.2 |
| **AD-15** | **School Bot ยังไม่เริ่มใช้งานจริง SchoolBotDB เคลียร์ได้** → ไม่มีข้อมูลเดิมที่ต้องรักษา ออกแบบ schema ใหม่ผูก `OrgId` ตั้งแต่ต้น (ตัดแผน expand/contract, adoption, rewrite/rehash ทั้งหมด) | §4.4, §5 |
| ~~AD-16~~ (OQ-B6) | ~~role TAdmin = content_author / content_approver / org_admin~~ — **ถูกแทนด้วย AD-25** | §4.6 |
| AD-17 (OQ-B3) | **TAdmin** (ทุกคน ตาม AD-25) **สร้าง admin คนแรกขององค์กร** และ **รีเซ็ตรหัสให้ admin องค์กร** | §3.7, §4.6 |
| AD-18 | องค์กรที่สร้างใหม่ **เริ่มแบบปิด** เปิดได้เมื่อมี **license active**; **ไม่ลบ** ใช้การปิดใช้งานแทน | §4.2 |
| AD-19 (OQ-B2) | **เลิกผูก SB → องค์กรถูกปิดใช้งาน** จนกว่าจะผูกใหม่ ข้อมูลยังอยู่ | §4.2 |
| AD-20 (OQ-B5, OQ-30 บางส่วน) | **โควตาบัญชีนับรวมทั้งองค์กร** (ไม่แยกครู/นักเรียน) และ **ใช้เฉพาะ standalone** | §4.2 |
| **AD-21** (OQ-B11) | **คงแนว PK-only** ตามมติเดิม 2026-10-26: **ไม่มี FK** ให้ `OrgId` — ตรวจในโค้ด + **index บน `OrgId`** | §4.4 |
| **AD-22** (OQ-B9) | license หมดอายุ/ถูกยกเลิก: **องค์กรยังเปิดค้าง** แต่ทุกคำสั่งได้ `LICENSE_REQUIRED`; ต่อ license แล้ว **ใช้ต่อได้ทันที** | §4.2 |
| **AD-23** (OQ-B10) | ผูกใหม่กับโรงเรียน SB **คนละโรงได้ถ้าองค์กรยังไม่เคยใช้งาน** (เช่น ผูกผิด); **ถ้าเคยใช้งานแล้ว ต้องผูกโรงเรียนเดิมเท่านั้น** — นิยามตาม AD-26 | §4.2 |
| **AD-24** (OQ-B12) | **หลักสูตรกลางล้างทิ้งได้ ไม่ต้อง seed กลับ**; **ผู้ใช้จะล้าง DB เอง** และขอให้ arch เขียน SQL ให้ | §4.4 |
| **AD-25** | **ยกเลิกการแยก role ของ TAdmin**: ทุก username ใน TAdmin ทำได้ทุกอย่างเหมือนปัจจุบัน → ไม่มีตาราง `SchoolBotAdminRole`, ไม่ seed TAdmin | §4.6 |
| **AD-26** | "องค์กรเคยใช้งานแล้ว" = **มีข้อมูลการเรียนในองค์กรแล้ว** (attempt, คะแนน, project, CourseRun หรือการมอบหมาย) | §4.2 |
| **AD-27** (OQ-29 ส่วนสิทธิ์) | "สิทธิ์รายบัญชี" = **กำหนด role ให้บัญชีในองค์กร** (admin องค์กร / ครู / นักเรียน) **แต่ละ role มีสิทธิ์คงที่** ไม่มีการเปิด/ปิดรายฟีเจอร์ | §4.1 |
| **AD-28** (OQ-B13) | **ไม่มี UNIQUE เลย** คง PK-only ทั้งหมด → กฎไม่ซ้ำบังคับในโค้ดด้วย lock (ล็อกแถวองค์กรหรือ advisory lock ตอนสร้าง username/ออก token); R-14 เป็น risk ที่ยอมรับ | §4.1, §6 |
| **AD-29** (OQ-B15, OQ-46) | "เคยใช้งาน" **นับแบบกว้าง**: รวม `LessonMissionAccessEvent`, `LearnerLevel`, `RetakeGrant` และ **นับข้อมูลที่ยกเลิก/ลบไปแล้วด้วย** (soft delete ที่ยังอยู่ในตาราง) | §4.2 |
| **AD-30** (OQ-B14) | **บัญชีบุคลากรมีหลาย role ได้** (`teacher` + `org_admin`); **นักเรียนมีแค่ `student`** | §4.1 |
| **AD-31** (OQ-32) | **ครูแก้ Level ของนักเรียนด้วยมือได้ทั้ง 2 โหมด**; โหมด SB ค่าเริ่มต้นมาจากระดับชั้น ครู override ได้ | §4.3 |
| **AD-32** (OQ-B4) | **รหัสผ่านขั้นต่ำ 6 ตัว** คู่กับ **การล็อกเมื่อใส่ผิดหลายครั้ง** (arch เสนอ algorithm hash) | §3.7 |
| **AD-33** (OQ-B8) | เทอมเริ่มต้น = **ปีการศึกษาไทย 2 เทอม** เช่น `2569-1` (พ.ค.–ต.ค.) และ `2569-2` (พ.ย.–มี.ค.) **รูปแบบเดียวกับ SB**; admin แก้ได้ | §4.3 |
| **AD-34** (OQ-33) | map ระดับชั้นจาก **Master code ของ SchoolBright** (ผู้ใช้: "มันมี Master code อยู่ของ school bright") → ออกแบบให้ `SchoolBotLevel.MasterCode` = `TSubLevel.MasterCode` และตัดตาราง `SchoolBotLevelMapping` (รายละเอียดการออกแบบเป็นข้อเสนอของ arch) | §3.4, §4.3 |
| **AD-35** (OQ-30) | โควตา **นับเฉพาะบัญชีที่เปิดอยู่**; ลดโควตาต่ำกว่าจำนวนที่มี → **บัญชีเดิมใช้ต่อได้ แต่สร้างเพิ่มไม่ได้** | §4.2 |
| **AD-36** (OQ-9, OQ-11, ส่วนของ OQ-12) | หน่วยมอบหมาย = **"หลักสูตร"** หรือ **"บทเรียน" ภายในหลักสูตร** (ด่านตามบทเรียน **ไม่มอบรายด่าน**); มอบทั้งรายกลุ่มและรายคน → นักเรียนเห็น **รวมกัน (union)**; นักเรียน **เห็นเฉพาะบทเรียนที่ถูกมอบหมาย** บทเรียนที่ไม่ได้มอบหมายไม่แสดง | §4.3.1 |
| **AD-37** (OQ-B7) | export คะแนนเป็น **Excel (.xlsx)** | §3.3 |
| **AD-38** (OQ-49) | โหมด SB: Level ที่ครูแก้ **ใช้แค่ในเทอมนั้น** (ผูก `TermKey`); เทอม/ปีใหม่กลับไปใช้ค่าจากระดับชั้น SB ครูแก้ใหม่ได้ | §4.3 |
| **AD-39** (OQ-B16) | เฟสแรกรองรับ **แค่ ป.1–6 (master code 211–216)**; ระดับชั้นอื่นไม่มี Level อัตโนมัติ ครูกำหนดเองด้วยมือ ขยายภายหลัง (ค่าจริงยังต้องยืนยันจาก DB — TODO-11) | §4.3 |
| **AD-40** (OQ-B17) | วันเทอมเริ่มต้น: **เทอม 1 = 16 พ.ค.–31 ต.ค.**, **เทอม 2 = 1 พ.ย.–31 มี.ค.** | §4.3 |
| **AD-41** | ยืนยันล็อก **ผิด 5 ครั้ง ล็อก 15 นาที** (ตรง AD-32) และ **admin องค์กรปลดล็อกได้ทันที** | §3.7 |

## 0. ความหมายของ Bridge (คำแก้จากผู้ใช้)

> "ไม่ได้บอกว่าให้ทำ MCP นะ ... ระบบใดๆ ก็ตามแต่ จะทำฟังก์ชั่น ตัวแปรเดียว และให้ port ไปลง db นั้นๆ เอง เช่น User Student Name: standalone ใช้ SchoolBot.Name สมมุติ, schoolbright ใช้ TUser.sStudentName เราก็จะส่งผ่านกลางคือ StudentName แล้วก็ map ไปยังส่วนต่างๆ เหมือนสะพาน ... ทุกระบบเลยนะ เก็บคะแนน บลาๆ แต่แค่ ส่งออกไม่ได้"

- Bridge = canonical domain model + port + adapter ใน process: ฟีเจอร์ใช้ field กลาง adapter ของแต่ละแหล่ง map ไปคอลัมน์จริงทั้งอ่านและเขียน
- ครอบทุกระบบ (เก็บคะแนน, CourseRun, Lesson Missions, การมอบหมาย, project ฯลฯ)
- ข้อยกเว้น (AD-12): ผูกวิชาและส่งเกรดเข้า SchoolBright มีเฉพาะองค์กรที่ผูก SB; export คะแนนเป็นไฟล์ใช้ได้ทั้ง 2 โหมด

## 1. บริบท (as-built)

1. tenant ปัจจุบันคือ `SchoolId` ของ SchoolBright: **34 entity ในโค้ดมี `SchoolId`** (23 `int`, 11 `int?` NULL = เนื้อหากลาง); baseline ใน knowledge [schoolbot_db.sql](../db/schoolbot_db.sql) Rev7 มี **32 ตาราง PRIMARY KEY อย่างเดียว** (ผู้ใช้สั่งถอน UNIQUE/FK/CHECK 2026-10-26 ✔ บรรทัด 2,8) → โค้ดกับ baseline ต่างกัน 2 ตาราง (ต้องกระทบยอดตอนทำ baseline ใหม่); schema ในโค้ดเป็น scaffold ไม่มี EF migration มีแค่ `INF/Migrations/002_lesson_import_source.sql`
2. DB เดียวทุกโรงเรียน แยก tenant ด้วย `Where(SchoolId == ...)` เขียนมือ ไม่มี global query filter
3. backend ไม่ตรวจ JWT เชื่อ header จาก gateway ✔ `API/GrpcServices/GatewayIdentity.cs:8-15,24-40`; peer เชื่อ `x-caller: api-gateway` อย่างเดียว ✔ `API/ConfiguredGatewayPeerVerifier.cs:8`
4. `GatewayPrincipalResolver` ✔ `API/GrpcServices/GatewayPrincipalResolver.cs:76-115`: TAdmin ได้ทุก role (79-81) → `Tcompanies` active (83) → desktop entitlement + Tusers/Temployees (85-100) → web employee + license (103-114); principal ฝัง `SchoolId` (98, 112)
5. entitlement Desktop: ES256 JWS claim `school_id` ✔ ตรวจที่ `GatewayPrincipalResolver.cs:138,150,157`; ออกที่ `APP/.../Licensing/LicenseDeviceService.cs:354`; lease 3 วัน (`DESK/internal/license/types.go:35`); Desktop ใช้ `school_id` จาก entitlement เป็น schoolId ตอน login gateway (`DESK/internal/license/host_token.go:27-43`) และตรวจ `PostalCode == schoolId` (`DESK/gatewaysession.go:43,70`)
6. การอ่าน SchoolBright อยู่หลัง interface อยู่แล้ว ✔ DI `INF/Extensions/InfrastructureServiceExtensions.cs:32-39,44`
7. gateway: Bearer issuer เดียว HS256 (`GW/.../JwtKeyRing.cs:40-46`); metadata School Bot จาก allowlist ✔ `GW/ApiGateway.Application/Services/Implementations/SchoolBotRequestPreparation.cs:26-42`; route ปิดใน Production (`GW/ApiGateway.API/SchoolBot/SchoolBotRegistration.cs:33-37`)
8. ไม่มี shared key gateway→service ✔ — มีแค่ค่าคงที่ `x-caller` (`GW/ApiGateway.Infrastructure/Common/Grpc/GatewayCallMetadataInterceptor.cs:25,68`, `SchoolBotRequestPreparation.cs:29`, `GW/.../DeviceEntitlementVerifier.cs:25`); `ApiKeyStore` เป็น key ขาเข้าของ partner

## 2. การตัดสินใจที่เสนอ (สรุปการออกแบบ)

| # | เรื่อง | ข้อเสนอ |
|---|---|---|
| P-1 | Bridge | canonical model + port + adapter ใน backend (AD-1) |
| P-2 | ขอบเขต | ทุก use case เรียก port; ข้อมูลของ School Bot ใช้ repository + `OrgId`; ข้อมูลของ SB มี adapter 2 ตัว |
| P-3 | เลือก adapter | `SchoolBotOrganization.DirectorySource` ตั้งจากการผูก/เลิกผูกในหน้า TAdmin |
| P-4 | tenant key | **ทุกตารางใน SchoolBotDB ใช้ `OrgId` แทน `SchoolId` ตั้งแต่ต้น** (ไม่มี `SchoolId` เหลือ); `SchoolBrightId` อยู่ที่ตารางองค์กรที่เดียว |
| P-5 | สร้าง schema | **baseline ใหม่ (Rev8) แทน Rev7 และเคลียร์ DB ทุก environment** (AD-15, AD-24, §4.4) — PK-only + index บน `OrgId` (AD-21); SQL อยู่ที่ `build/db/reset-schoolbotdb-rev8*.sql` |
| P-6 | token standalone | backend ออก ES256, gateway ตรวจ (AD-4) |
| P-7 | gateway↔backend | `ServiceSchoolBotKey` (AD-10) |
| P-8 | principal/hash | `org:{OrgId}:...` และ hash ที่มี `OrgId` ตั้งแต่ต้น (AD-8) |
| P-9 | คะแนน | export ไฟล์ทั้ง 2 โหมด; ส่งเข้าสมุดคะแนน SB เฉพาะ SB-linked |

## 3. Bridge

### 3.1 ภาพรวม

```text
 ฟีเจอร์ (Application services): TeacherRun, LessonMission, Assessment/Score, ScoreReport(export), Assignment, Project, LevelPromotion ...
        │  ใช้แค่ canonical model: Student{StudentCode, FirstName, LastName, NumberInClass?}, Group{Name, Level}, Term{Year, Code, StartsOn, EndsOn} ...
        ▼
 Ports (Application)   IPeoplePort · IGroupPort · ITermPort · ILevelPort · ITeachingPort · ISchoolBrightGradebookPort
        │  OrgContext (OrgId, DirectorySource, SchoolBrightId?) → BridgeAdapterFactory
        ├──────────────────────────────┬──────────────────────────────────┐
        ▼                              ▼                                  │
 SchoolBright adapters            Standalone adapters                     │
 (ห่อ SchoolAssessmentAuthority,   (EF บน SchoolBotDb:                     │
  LessonMissionClassroomAuthority,  SchoolBotUser, SchoolBotGroup,         │
  SchoolProfileRepository,           SchoolBotTerm ...)                    │
  PostgresGradeDestination)                                                │
        ▼ school DB / PGGrade               ▼ SchoolBotDb                  │
 ข้อมูลที่ School Bot เป็นเจ้าของ (Attempt, Submission, CourseRun, Project, License, Assignment ...) ──┘
 → repository บน SchoolBotDb กรองด้วย OrgId ใช้เหมือนกันทั้ง 2 โหมด ไม่มี adapter
```

### 3.2 ขอบเขต "ทุกระบบ"

| ระบบ / use case | ของ School Bot (repository + `OrgId`) | ต้องผ่าน adapter | ทั้ง 2 โหมด? |
|---|---|---|---|
| ตัวตน / login | `SchoolBotSession`, `SchoolBotUserCredential` | ใครคือคนนี้/active/ครูหรือนักเรียน (`IPeoplePort`) | ได้ (flow ต่างตาม AD-5) |
| องค์กร / การผูก SB | `SchoolBotOrganization`, `SchoolBotOrgBindingHistory`, `SchoolBotOrgPolicy` | ค้นโรงเรียน SB (`MasterAccountRepository.SearchSchoolsAsync`) | หน้า TAdmin |
| License / device | `SchoolBotLicense`, `SchoolBotLicenseBinding` | - | ได้ |
| หลักสูตรกลาง / บทเรียน / ภารกิจ / คลังข้อสอบ | ทั้งหมด (global `OrgId NULL`) | - | ได้ |
| CourseRun | `CourseRun`, `CourseRunActivity`, `ScoringPolicy` | ห้อง, เทอม, สิทธิ์ครู; วิชาเฉพาะ SB | ได้ (standalone ไม่ผูกวิชา) |
| เก็บคะแนน / attempt / ส่งงาน / rubric / สอบซ่อม | `Attempt` (`EarnedScore`, `MaxScore` ✔ `ENT/SchoolBotAttempt.cs:30,32`), `Submission`, `GradingJob`, `Criterion`, `RetakeGrant` | roster, สิทธิ์ครูตรวจ, ชื่อนักเรียน | ได้ |
| Scoreboard / preview | `ScorePreview`, `ScorePreviewItem` | roster, ชื่อ | ได้ |
| Export คะแนนเป็นไฟล์ (ใหม่) | อ่านจาก `Attempt`/`ScorePreview` | ชื่อ/รหัส/เลขที่/ห้อง | ได้ทั้ง 2 โหมด |
| ส่งเกรด/คะแนนเข้าสมุดคะแนน SB | `GradeSlot`, `ScoreMapping`, `ScoreExport`, `ScoreOutbox` | `ISchoolBrightGradebookPort` = `PostgresGradeDestination` ✔ `INF/Repositories/Databases/PostgresGradeDestination.cs:39,41` | SB-linked เท่านั้น |
| Lesson Missions | `LessonMissionAccessEvent`, `LessonMissionAttempt` | เทอมปัจจุบัน, ห้องของนักเรียน, roster, สิทธิ์ครู | ได้ |
| การมอบหมายรายคน/รายกลุ่ม | `SchoolBotAssignment` (ใหม่) | ตรวจกลุ่ม/นักเรียน + สิทธิ์ครู | ได้ |
| Level / เลื่อน Level | `SchoolBotLearnerLevel`, `LevelProposal`, `LevelPromotionPolicy` | ชั้นปีจากแหล่ง (`ILevelPort`) | ได้ |
| Project / cloud save | `SchoolBotProject`, `ProjectRevision` | owner active | ได้ |
| จัดการผู้ใช้/กลุ่ม/เทอม (F3) | - | standalone adapter เขียน; SB adapter `NOT_SUPPORTED` | standalone |
| Audit / idempotency | `AuditEvent`, `Idempotency` | - | ได้ |

คอลัมน์ id ข้ามแหล่ง (`LearnerId`, `ClassroomId`, `Nyear/Nterm`, `PlanCourseId`, `OwnerId`) เป็น int หมายถึง "id ในแหล่งขององค์กรนี้" — SB: `TUser.SId`/`TTermSubLevel2.NTermSubLevel2`; standalone: `SchoolBotUserId`/`SchoolBotGroupId` (R-6)

### 3.3 Port และกติกา adapter

| Port | method ตัวอย่าง (canonical) | แทนของเดิม |
|---|---|---|
| `IPeoplePort` | `GetStudentsAsync(ids)`, `GetTeacherAsync(id)`, `IsActiveAsync(kind, id)`, `CreateStudentAsync(...)` (standalone) | `ISchoolProfileRepository`, `GetLearnerProfilesAsync` |
| `ITermPort` | `GetCurrentAsync()`, `GetNextAsync(term)`, `ListAsync()` | อ่าน `Tterm/Tyear` ใน 2 Authority |
| `IGroupPort` | `GetNamesAsync(ids)`, `GetRosterAsync(group, term)`, `GetGroupOfLearnerAsync(learner, term)`, `SetMembersAsync(...)` (standalone) | `GetClassroomNamesAsync`, `GetRosterAsync`, `GetLearnerClassroomAsync`, `GetLearnerIdsAsync` |
| `ITeachingPort` | `GetTeacherContextAsync()`, `CanManageAsync(group, term, subjects?)`, `CanReviewAsync(run, learner)`, `GetSubjectsAsync(...)` (SB เท่านั้น) | `ITeacherManagementAuthority`, `IAssessmentAuthority`, `ILessonMissionClassroomAuthority.RequireTeacherAsync` |
| `ILevelPort` | `GetLevelOfLearnerAsync(learner, term)`, `GetLevelOfGroupAsync(group)` | ใหม่ (D5) |
| `ISchoolBrightGradebookPort` | `IsAvailable`, `ListSlotsAsync(run)`, `SendAsync(...)` | `IGradeDestination` |

Export คะแนนเป็นไฟล์ **Excel (.xlsx)** (AD-37) เป็น use case ใน Application (ไม่ใช่ port) — ต้องเพิ่ม library สร้าง xlsx ใน backend (ตัวเลือก: `DocumentFormat.OpenXml` ของ Microsoft หรือ `ClosedXML` ที่ใช้ง่ายกว่า — ให้ build เลือกและบันทึก license ของ library) ส่งไฟล์ผ่าน gRPC เป็น bytes; คอลัมน์ขั้นต่ำ: รหัสนักเรียน, เลขที่, ชื่อ, นามสกุล, กลุ่ม/ห้อง แล้วตามด้วยคะแนนรายกิจกรรมและรวม อ่านคะแนนจาก SchoolBotDb แล้วเติมชื่อ/รหัส/เลขที่ผ่าน port จึงใช้ได้ทั้ง 2 โหมด (ตั้งชื่อไม่ให้ชนกับ `SchoolBotScoreExport` ที่หมายถึงส่งเข้า SB)

กฎของ adapter (adapter conformance test ชุดเดียวกันทั้ง 2 adapter):
- รับ `OrgContext` จาก server ไม่รับ org จาก client
- รับ id เป็นชุดคืน dictionary — ห้าม query ใน loop
- แหล่งล่ม → `AUTH_UNAVAILABLE`/`DIRECTORY_UNAVAILABLE` ไม่คืนรายการว่าง (AC-7.3)
- canonical `Student` = `StudentCode, FirstName, LastName, NumberInClass?` เท่ากันทั้ง 2 โหมด (AD-9)
- method เขียนมีเฉพาะ standalone; SB โยน `NOT_SUPPORTED` และ UI ซ่อนเมนู
- SB adapter อ่านสด ไม่ cache ข้อมูลสิทธิ์; cache เฉพาะชื่อ/เทอมปัจจุบัน TTL สั้น (เสนอ 60 วินาที)

### 3.4 ตัวอย่าง field mapping (canonical → SchoolBright → SchoolBot)

ฝั่ง SB อ้าง EF model (`SBE/*.cs`) และ query ใน `SchoolAssessmentAuthority.cs`; ✔ = arch เปิดอ่านเอง · ฝั่ง SchoolBot = ตารางใน baseline ใหม่

| Canonical | field | SchoolBright (คอลัมน์จริง) | SchoolBot |
|---|---|---|---|
| **Student** | `StudentRef` | `TUser.SId` ✔ `SBE/Tuser.cs:8` | `SchoolBotUser.SchoolBotUserId` (Kind=student) |
| | `StudentCode` | `TUser.SStudentId` ✔ `SBE/Tuser.cs:62` | `SchoolBotUser.StudentCode` |
| | `FirstName` / `LastName` | `TUser.SName` / `SLastname` ✔ `SBE/Tuser.cs:12,14` | `SchoolBotUser.FirstName` / `LastName` |
| | `StudentName` (แสดงผล) | `"{SName} {SLastname}"` ✔ `SchoolAssessmentAuthority.cs:300,306` | `"{FirstName} {LastName}"` |
| | `NumberInClass` (nullable) | `TUser.NStudentNumber` ✔ `SBE/Tuser.cs:102` (หรือต่อเทอม `TStudentClassroomHistory.NStudentNumber` ✔ `SBE/TstudentClassroomHistory.cs:16`) | `SchoolBotGroupMember.NumberInClass` |
| | `IsActive` | `TUser.CDel == null \|\| '0'` ✔ `SBE/Tuser.cs:50` | `SchoolBotUser.Status = active` |
| | `Org` | `TUser.SchoolId` ✔ `SBE/Tuser.cs:142` = `SchoolBotOrganization.SchoolBrightId` | `SchoolBotUser.OrgId` |
| **Teacher** | `TeacherRef` | `TEmployee.SEmp` ✔ `SBE/Temployee.cs:8` | `SchoolBotUser.SchoolBotUserId` (Kind=teacher/admin) |
| | `FirstName` / `LastName` | `TEmployee.SName` / `SLastname` ✔ `SBE/Temployee.cs:10,12` | `SchoolBotUser.FirstName` / `LastName` |
| | `IsActive` | `TEmployee.CDel` ✔ `SBE/Temployee.cs:46` | `SchoolBotUser.Status` |
| | `IsOrgAdmin` | hard-code false (`SchoolProfileRepository.cs:21`, ไม่ได้ตรวจเอง) | `SchoolBotUserRole.Role` = `org_admin` |
| **Level (ชั้นปี)** | `LevelRef` | `TSubLevel.MasterCode` ✔ `SBE/TsubLevel.cs:40` (varchar(20), มี index ✔ `JabjaiSchoolSingleDBPostgreSQLDBContext.cs:9655,9692`) → `SchoolBotLevel` ที่ `MasterCode` เท่ากัน (AD-34) | `SchoolBotLearnerLevel.LevelId` (ค่า manual ของครู) → `SchoolBotLevel` |
| | ชื่อ | `TSubLevel.SubLevel` ✔ `SBE/TsubLevel.cs:10` | `SchoolBotLevel.Title` |
| **Group** | `GroupRef` | `TTermSubLevel2.NTermSubLevel2` ✔ `SBE/TtermSubLevel2.cs:8` | `SchoolBotGroup.SchoolBotGroupId` |
| | `GroupName` | `"{TSubLevel.SubLevel}/{TTermSubLevel2.NTsubLevel2}"` ✔ `SchoolAssessmentAuthority.cs:317-321,348-355` | `SchoolBotGroup.Name` |
| | `Level` ของกลุ่ม | `TTermSubLevel2.NTsubLevel` ✔ `SBE/TtermSubLevel2.cs:12` | `SchoolBotGroup.LevelId` |
| | `Active` | `CDel=false && NWorkingStatus==1` ✔ `SchoolAssessmentAuthority.cs:173` | `SchoolBotGroup.IsActive` |
| | `Roster` | `TStudentClassroomHistory(SId, NTerm, NTermSubLevel2, CDel)` ✔ `SBE/TstudentClassroomHistory.cs:10,12,14,28` | `SchoolBotGroupMember` |
| | `Teachers` | `TClassMember`, `TPlanCourseTeacher` ✔ query `SchoolAssessmentAuthority.cs:123,129` | `SchoolBotGroupTeacher` |
| **Term** | `TermRef` (คีย์ภายใน) | `(TTerm.NYear, TTerm.NTerm)` ✔ `SBE/Tterm.cs:8,10` — เป็น id ภายใน ไม่ใช่เลขปี | `(AcademicYear, TermCode)` ของ `SchoolBotTerm` |
| | ปี/เทอมที่แสดง | `TYear.NumberYear` ✔ `SBE/Tyear.cs:10`, `TTerm.NumberTerm` ✔ `SBE/Tterm.cs:12` (ชื่อ `TTerm.STerm` :18) | `SchoolBotTerm.AcademicYear` (พ.ศ.) / `TermCode` ('1','2') → แสดง `2569-1` (AD-33) |
| | `StartsOn` / `EndsOn` | `TTerm.DStart` / `DEnd` ✔ `SBE/Tterm.cs:20,22` | `SchoolBotTerm.StartsOn` / `EndsOn` |
| | `IsCurrent` | วันนี้อยู่ใน `DStart..DEnd` ✔ `SchoolAssessmentAuthority.cs:156-168` | เหมือนกัน |
| **Subject** (SB เท่านั้น) | ref / ชื่อ | `TPlanCourse.PlanCourseId`, `TPlane.CourseCode/SPlaneName` ✔ `SchoolAssessmentAuthority.cs:330-338` | ไม่มี |
| **Score** | `EarnedScore` / `MaxScore` | — | `SchoolBotAttempt.EarnedScore/MaxScore` ✔ `ENT/SchoolBotAttempt.cs:30,32` |
| **ส่งเข้า SB** | ช่องคะแนน | PGGrade `Pgtgrade.NGradeId`, `Pgtassessment` ✔ `PostgresGradeDestination.cs:39,41,50` | ไม่มี |

### 3.5 ตำแหน่งของ Bridge

ใน process ของ backend (AD-1): seam มีอยู่แล้ว (`InfrastructureServiceExtensions.cs:32-39,44` ✔), ไม่มี network hop, อ่านใน transaction เดียวกับ `RecheckAsync` ได้ (`GatewayPrincipalResolver.cs:74-75` ✔)

### 3.6 Non-goals

- JSON contract / protocol แบบ MCP และ Custom provider/HTTP adapter
- ผูกวิชาและส่งเกรดเข้า SchoolBright สำหรับ standalone
- เชื่อมบัญชี SB กับ standalone (D4)
- กฎ username/password รายองค์กรในเฟสแรก (ใช้ค่าขั้นต่ำของระบบ: รหัสผ่าน ≥ 6 ตัว — AD-32)
- **ย้าย/รักษาข้อมูลเดิมใน SchoolBotDB** (AD-15)

### 3.7 Login และ auth flow

**หน้า login กลาง (AD-5)**
```text
[เลือกองค์กร] ← SchoolBotOrganization ที่ IsSchoolBotEnabled (แทนการค้น Tcompanies ตรงใน LoginForm)
    ├─ SchoolBrightId != null → flow SchoolBright เดิม: POST GW /api/auth/web/login {schoolId = SchoolBrightId, username, password}
    └─ SchoolBrightId == null → flow SchoolBot: POST GW /api/service-school-bot/auth/login {orgId, username, password, channel}
Desktop: license → entitlement มี org_id เสมอ + school_id (= SchoolBrightId) เฉพาะองค์กรที่ผูก SB → เลือก flow เอง
```

**Token standalone (AD-4)**
```text
1. Login   GW (anonymous route, rate-limit) ─gRPC StandaloneAuth.Login─► backend
           องค์กร enabled + license active? → user active? → ไม่ถูกล็อก? → verify hash (PBKDF2-HMAC-SHA256) → นับผิด/ล็อก (AC-1.2)
           → SchoolBotSession(TokenHash ของ refresh) → access JWT ES256 (kid=schoolbot-auth-N, 15 นาที) + refresh ทึบ
2. ใช้งาน  GW scheme "SchoolBotIdp" ตรวจ iss/aud/exp/kid ด้วย public key
           → metadata x-org-id, x-idp=schoolbot, x-user-id, x-user-type, x-session-id (+ x-device-entitlement, x-sb-service-key)
           backend: session ไม่ถูก revoke → principal
3. Refresh rotation + ตรวจ reuse
4. Reset   admin องค์กร (AD-13) รีเซ็ตผู้ใช้ในองค์กรตัวเอง (AC-1.5b); TAdmin (ทุกคน, AD-25) รีเซ็ต admin องค์กร (AD-17)
           ทุกการรีเซ็ต: เปลี่ยน hash + revoke ทุก session ของ user (AC-1.5) + audit
```
**รหัสผ่านและการล็อก (AD-32)**

| หัวข้อ | ข้อเสนอ |
|---|---|
| ขั้นต่ำ | ≥ 6 ตัวอักษร (ผู้ใช้ตัดสิน); ไม่บังคับชนิดตัวอักษรในเฟสแรก; ตัดช่องว่างหัวท้ายไม่ได้ (เทียบตรงตัว) |
| hash | **PBKDF2-HMAC-SHA256** ผ่าน `Rfc2898DeriveBytes.Pbkdf2` ของ .NET (ไม่ต้องเพิ่ม dependency), 600,000 รอบ (ค่าแนะนำ OWASP 2023), salt สุ่ม 16 byte, ผลลัพธ์ 32 byte, เก็บรูป PHC `$pbkdf2-sha256$i=600000$<salt>$<hash>` + `HashAlgo='pbkdf2-sha256-v1'` |
| ทางเลือก | Argon2id ทนการเดาด้วย GPU ดีกว่าแต่ต้องเพิ่ม library — เปลี่ยนภายหลังได้ด้วย `HashAlgo` + rehash ตอน login สำเร็จ |
| ล็อก | ผิดติดกัน 5 ครั้ง → ล็อก 15 นาที (`FailedCount`, `LockedUntil`); สำเร็จแล้วรีเซ็ตตัวนับ; **admin องค์กรปลดล็อกได้ทันที** (ตั้ง `LockedUntil=NULL`, `FailedCount=0`) โดยไม่ต้องรีเซ็ตรหัส + audit (AD-41); TAdmin ทำแทนได้; เสริม rate limit ต่อ IP ที่ gateway |
| ข้อความ error | เหมือนกันทั้ง "ไม่มี username" / "รหัสผิด" / "ถูกล็อก" ต่อผู้ใช้ทั่วไป (AC-1.2) — บอกเหตุผลจริงใน audit เท่านั้น |
| เหตุผลของตัวเลข | รหัส 6 ตัวมีพื้นที่เดาน้อย การล็อก + rate limit จึงเป็นด่านหลักกันเดาแบบ online; hash รอบสูงกันกรณี DB หลุด (เดาแบบ offline) |

- Claims: `iss`, `aud`, `sub`, `org_id`, `kind`, `sid`, `ch`, `iat`, `exp`, `jti` — ไม่มี `PostalCode`/`NCompany`
- SB-linked: gateway ส่ง `x-school-id` เหมือนเดิม → `OrgResolver` แปลง `SchoolBrightId → OrgId`; ไม่มีองค์กรที่ผูกหรือองค์กรปิด = ปฏิเสธ (AC-2.5, AC-1.9)
- standalone: `x-org-id` + `x-idp=schoolbot` ห้ามมี `x-school-id`; มีทั้งคู่/ไม่มีเลย = ปฏิเสธ
- FE: BFF ต้อง verify signature ก่อนเชื่อ cookie (`FE/middleware.ts:14-32`) — P0

### 3.8 Shared key gateway ↔ backend (AD-10)

| หัวข้อ | ข้อเสนอ |
|---|---|
| ชื่อ/ที่เก็บ | env `ServiceSchoolBotKey` ทั้ง 2 ฝั่ง จาก K8s Secret / `secrets.env` — ห้ามอยู่ใน `appsettings*.json` |
| ค่า | สุ่ม ≥ 256 bit |
| ส่ง | metadata `x-sb-service-key` ใส่ที่ ✔ `SchoolBotRequestPreparation.cs:26-30` และ `DeviceEntitlementVerifier.cs:25`; ถ้าย้ายไป `GatewayCallMetadataInterceptor` (`Common/Grpc`) ต้อง Light review |
| ตรวจ | `ConfiguredGatewayPeerVerifier` เทียบแบบ constant-time; ผิด/ไม่มี → `Unauthenticated` (จุดเรียก `SchoolBotGrpcRunner.cs:39-40`); config ว่าง = fail closed ตอน startup (ยกเว้น memory/dev) |
| ไม่ log | ตัด header นี้จาก log/trace; ไม่ส่งต่อ |
| rotation | backend รับ 2 ค่า (`ServiceSchoolBotKey` + `ServiceSchoolBotKeyNext`) → gateway สลับ → เอาค่าเก่าออก; เสนอทุก 90 วันและทันทีเมื่อสงสัยรั่ว |
| risk ที่เหลือ | gRPC ใน cluster เป็น `http://` (`GW/.../InfrastructureServiceExtensions.cs:832`) ดักแล้วเห็น key; replay ได้; อยู่ใน env ของ pod; gateway ถูกเจาะ = key หลุด → ยังพึ่ง NetworkPolicy; ยกระดับเป็น HMAC ต่อ request ภายหลังได้ |

## 4. Data model

### 4.1 ผู้ใช้ (AD-3)

ทุกกฎ "ไม่ซ้ำ/อ้างอิง" ด้านล่างบังคับในโค้ด (PK-only, AD-21) และมี index รองรับ
- `SchoolBotUser(SchoolBotUserId, OrgId, Kind[student|staff], StudentCode?, FirstName, LastName, Status[active|disabled], audit)` — `Kind` บอกแค่ว่าเป็นนักเรียน (มีรหัสนักเรียน) หรือบุคลากร; `(OrgId, StudentCode)` ไม่ซ้ำเมื่อ Kind=student (OQ-31)
- `SchoolBotUserCredential(SchoolBotUserCredentialId, OrgId, UserId, Username, PasswordHash, HashAlgo, PasswordChangedAt, MustChangePassword, FailedCount, LockedUntil)` — 1:1 กับ user; `(OrgId, Username)` ไม่ซ้ำ; อ่านได้เฉพาะ repository ของ auth
- `SchoolBotUserRole(SchoolBotUserRoleId, OrgId, UserId, Role[org_admin|teacher|student], GrantedBy)` — **สิทธิ์รายบัญชี = role ที่กำหนดให้บัญชี** แต่ละ role มีชุดสิทธิ์คงที่ในโค้ด ไม่มีการเปิด/ปิดรายฟีเจอร์ (AD-27):

| Role | สิทธิ์ (คงที่) |
|---|---|
| `org_admin` | จัดการผู้ใช้/กลุ่ม/เทอมขององค์กร, กำหนด role, รีเซ็ตรหัสผู้ใช้ในองค์กร (AD-13), เห็นข้อมูลทุกกลุ่ม (เทียบ `IsSchoolAdmin` ของโหมด SB) |
| `teacher` | จัดการ CourseRun/เปิดปิดด่าน/ตรวจงาน/มอบหมาย/export คะแนนของกลุ่มที่ตนสอน (`SchoolBotGroupTeacher`) |
| `student` | เรียน/ทำด่าน/ส่งงาน/project ของตน |

  บัญชี `Kind=staff` มีได้หลาย role (`teacher` และ/หรือ `org_admin`); `Kind=student` มีได้แค่ `student` (AD-30) — ตรวจในโค้ดตอนกำหนด role

**การบังคับกฎไม่ซ้ำโดยไม่มี UNIQUE (AD-28):**
- สร้าง/เปลี่ยน username หรือ `StudentCode`: ใน transaction เดียว ถือ `pg_advisory_xact_lock(<hash ของ "user:{OrgId}:{lower(username)}">)` (หรือ `SELECT … FOR UPDATE` แถว `SchoolBotOrganization`) → ตรวจซ้ำ → INSERT → COMMIT (lock ปล่อยเอง)
- นับโควตา (AD-35) ใช้ lock แถวองค์กรเดียวกันเพื่อกันสร้างเกินโควตาพร้อมกัน
- `TokenHash` ของ session: token สุ่ม ≥ 256 bit โอกาสชนแทบเป็นศูนย์ + ตรวจซ้ำก่อน INSERT (ตาม `WebSessionRepository.cs:26` เดิม); `KeyHash` ของ license สร้างโดย TAdmin ใต้ lock เดียวกัน
- test ขนาน (2 คำขอพร้อมกัน username เดียวกัน → สำเร็จ 1 ล้มเหลว 1)
- `SchoolBotStaffRole` เดิม (ไม่มีผู้ใช้ในโค้ด) — **ตัดออกจาก baseline ใหม่**

### 4.2 องค์กร, สถานะ และกฎ (AD-2, AD-7, AD-14, AD-18, AD-19, AD-20)

- `SchoolBotOrganization(OrgId, Name, OrgType[school|company|other], SchoolBrightId?, DirectorySource[schoolbright|standalone], IsSchoolBotEnabled default false, DisabledReason?, audit)` — **ไม่มีการลบ** (ไม่มีคอลัมน์ `IsDelete`); "หนึ่ง `SchoolBrightId` ต่อหนึ่งองค์กร" บังคับในโค้ด (AD-21)
- `SchoolBotOrgBindingHistory(OrgId, SchoolBrightId, Action[bind|unbind], ActorAdminId, At)`
- `SchoolBotOrgPolicy(OrgId, MaxAccounts?)` — ใช้เฉพาะ `DirectorySource=standalone`; **นับเฉพาะ `SchoolBotUser` ที่ `Status=active` และไม่ถูกลบ** (AD-35); สร้างบัญชีใหม่หรือเปิดบัญชีที่ปิดอยู่ถูกปฏิเสธเมื่อจำนวน active ≥ `MaxAccounts`; ลดโควตาต่ำกว่าที่มี → บัญชีเดิมใช้ต่อได้ แต่สร้าง/เปิดเพิ่มไม่ได้จนกว่าจำนวนจะต่ำกว่าโควตา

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

**นิยาม "เคยใช้งาน" (AD-26 + AD-29 นับแบบกว้าง)** = มี **ข้อมูลการเรียน** ใน `OrgId` นั้นอย่างน้อย 1 แถว **รวมแถวที่ยกเลิกหรือ soft delete แล้ว** (query ไม่กรอง `IsDelete`/`Status`/`Lifecycle` เพราะ id ของโรงเรียนเดิมยังถูกอ้างในแถวเหล่านั้น) — ไม่นับ login, การ activate เครื่อง, การสร้างผู้ใช้/กลุ่ม หรือการกระทำของ TAdmin:

| ข้อมูลการเรียน | ตาราง |
|---|---|
| attempt | `SchoolBotAttempt`, `SchoolBotLessonMissionAttempt` |
| คะแนน / การตรวจ / สอบซ่อม | `SchoolBotSubmission`, `SchoolBotAssessment`, `SchoolBotScorePreview`, `SchoolBotRetakeGrant` |
| การเปิด/ปิดด่าน | `SchoolBotLessonMissionAccessEvent` |
| Level ของนักเรียน | `SchoolBotLearnerLevel` |
| project | `SchoolBotProject` |
| CourseRun | `SchoolBotCourseRun` |
| การมอบหมาย | `SchoolBotAssignment` |

query ตรวจ (ใช้ตอนผูกใหม่ — ทุกตารางมี index นำด้วย `OrgId` ใน Rev8 จึงเป็น index lookup; ข้อมูลที่ hard delete ไปแล้วไม่มีให้นับ ซึ่งยอมรับได้เพราะไม่มี id ค้างอ้าง):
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
    OR EXISTS (SELECT 1 FROM public."SchoolBotAssignment"               WHERE "OrgId" = @orgId) AS "HasLearningData";
```
ไม่ใช้คอลัมน์ `FirstUsedAt` (Rev 5 รอบแรกเสนอไว้ ตัดออกแล้ว) — query ตรงเป็นแหล่งความจริงเดียว ไม่มีปัญหาโค้ดลืมตั้งค่า; ใน repository ให้ทำเป็น method เดียว `HasLearningDataAsync(orgId)` และรันใน transaction เดียวกับการผูก (ล็อกแถวองค์กรด้วย `SELECT ... FOR UPDATE` กันการเริ่มเรียนแทรกระหว่างตรวจ)

**กติกาผูก/ผูกใหม่:**
- หนึ่ง `SchoolBrightId` ผูกได้หนึ่งองค์กร (ตรวจในโค้ด)
- ผูกครั้งแรก: เฉพาะองค์กรที่ยังไม่มีข้อมูล standalone (`SchoolBotUser`/`SchoolBotGroup`) — กัน id ชน (R-6)
- เลิกผูก → Disabled (AD-19)
- ผูกใหม่ (AD-23): ถ้า `HasLearningData = false` ผูกกับโรงเรียน SB ใดก็ได้ (แก้กรณีผูกผิด); ถ้า `true` ผูกได้เฉพาะ `SchoolBrightId` ล่าสุดใน `SchoolBotOrgBindingHistory` (เหตุผล: `LearnerId/ClassroomId` ในข้อมูลเดิมเป็น id ของโรงเรียนเดิม)
### 4.3 Term / กลุ่ม / Level / การมอบหมาย (AD-6)

(ทุกตารางมี `OrgId` + index; การอ้างอิงและกฎไม่ซ้ำบังคับในโค้ด — AD-21)
- `SchoolBotTerm(SchoolBotTermId, OrgId, AcademicYear, TermCode, Name, StartsOn, EndsOn, IsCurrent)` `(OrgId, AcademicYear, TermCode)` ไม่ซ้ำ; current ได้หนึ่งเดียว
  - **เทอมเริ่มต้น (AD-33):** สร้างองค์กร standalone แล้วระบบสร้างปีการศึกษาไทยปัจจุบัน 2 เทอม รูปเดียวกับ SB (`TYear.NumberYear` + `TTerm.NumberTerm` ✔ `SBE/Tyear.cs:10`, `SBE/Tterm.cs:12`): `AcademicYear` = ปี พ.ศ., `TermCode` = `'1'` (16 พ.ค.–31 ต.ค.) และ `'2'` (1 พ.ย.–31 มี.ค. ปีถัดไป) → แสดง `2569-1`, `2569-2`; `IsCurrent` = เทอมที่วันนี้อยู่ในช่วง (ถ้าอยู่ระหว่างปิดภาคเรียน เม.ย.–กลาง พ.ค. ให้เทอมถัดไปเป็น current); admin องค์กรแก้ชื่อ/วันที่/เพิ่มเทอมได้ — วันที่ผู้ใช้ยืนยันแล้ว (AD-40)
  - ปีการศึกษาไทยเริ่ม พ.ค. ดังนั้นเดือน ม.ค.–เม.ย. ยังนับเป็นปีการศึกษาของปีก่อน (เช่น ก.พ. 2570 = ปีการศึกษา 2569 เทอม 2)
  - CourseRun ของ standalone เก็บ `NYear` = `AcademicYear`, `NTerm` = `TermCode`; โหมด SB เก็บ id ภายในของ SB (`TYear.NYear`, `TTerm.NTerm`) เหมือนเดิม — UI แสดงผ่าน `ITermPort` เสมอ ไม่แสดงค่าดิบ
- `SchoolBotGroup(SchoolBotGroupId, OrgId, TermId, Name, LevelId?, Kind[classroom|custom], IsActive)`
- `SchoolBotGroupMember(SchoolBotGroupMemberId, OrgId, GroupId, UserId, NumberInClass?, JoinedAt, LeftAt?)`
- `SchoolBotGroupTeacher(SchoolBotGroupTeacherId, OrgId, GroupId, UserId, Role[homeroom|teacher])`
- `SchoolBotLearnerLevel(SchoolBotLearnerLevelId, OrgId, LearnerId, TermKey, LevelId, Source[provider|manual], SetBy)` — ใช้ `TermKey = "{NYear}-{NTerm}"` แทน `TermId` เพื่อใช้ได้ทั้ง 2 โหมด (โหมด SB ไม่มีแถวใน `SchoolBotTerm`)
- **Level ของนักเรียน (AD-31, AD-34):** `ILevelPort.GetLevelOfLearnerAsync` = แถว `Source=manual` ใน `SchoolBotLearnerLevel` ถ้ามี (ครูแก้ได้ทั้ง 2 โหมด) มิฉะนั้นค่าจากแหล่ง:
  - โหมด SB: ห้องของนักเรียนในเทอม (`TStudentClassroomHistory` → `TTermSubLevel2.NTsubLevel` → `TSubLevel.MasterCode`) → `SchoolBotLevel` ที่ `MasterCode` เท่ากัน; ไม่พบ/ว่าง → ไม่มี Level (UI ให้ครูเลือกเอง)
  - โหมด standalone: Level ของกลุ่ม (`SchoolBotGroup.LevelId`) หรือแถว manual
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
index: (OrgId, TermKey, TargetKind, TargetRef), (OrgId, CurriculumKey, LessonKey)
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
- **ยกเลิก:** ตั้ง `Status=cancelled` (ไม่ลบ) บทเรียนหายจากแผนที่ของนักเรียนที่ได้มาจาก assignment นั้นเท่านั้น (ถ้ายังได้จาก assignment อื่นก็ยังเห็น); ผล/ความคืบหน้าเดิมไม่ถูกลบ — การยกเลิกหลังนักเรียนเริ่มทำแล้ว ห้ามหรือยอม (OQ-12 ส่วนที่เหลือ) ข้อเสนอ: ยอมให้ยกเลิก ผลเดิมเก็บไว้และครูยังเห็นในรายงาน
- **ใช้ทั้ง 2 โหมด** (D1): โหมด SB `TargetRef` ของกลุ่ม = ห้อง SB

**ผลกระทบต่อ Lesson Missions ปัจจุบัน** (✔ `APP/.../Curriculum/LessonMissionCatalog.cs:9-18,51,74-83` จาก grep):
- ตอนนี้แผนที่ด่านอิงหลักสูตรที่เผยแพร่ **1 ชุดต่อ Level** (`CONFLICTING_PUBLISHED_MAP` :83) และนักเรียนเห็นครบ 6 Level โดยครูเปิด/ปิดด่านด้วย `SchoolBotLessonMissionAccessEvent` (ห้อง × Level × เทอม × ด่าน)
- หลัง AD-36: แผนที่ของนักเรียนสร้างจาก `visibleLessons` แทนการเห็นทุก Level — หน้าเลือก Level 1–6 เปลี่ยนเป็นรายการหลักสูตร/บทเรียนที่ได้รับ (จัดกลุ่มตาม Level ของหลักสูตรได้)
- `AccessEvent` (เปิด/ปิดรายด่าน) ยังใช้ได้เป็น **ชั้นที่สอง** ภายในบทเรียนที่มอบหมายแล้ว (มอบหมาย = เห็นบทเรียน, AccessEvent = ด่านไหนเปิดเล่น) — หรือเลิกใช้ถ้าผู้ใช้ต้องการให้มอบหมายแล้วเปิดทุกด่าน (OQ-B18)
- ข้อจำกัด "1 map ต่อ Level" (OQ-15) ไม่จำเป็นอีกต่อไปเพราะนักเรียนเห็นตามที่มอบหมาย ไม่ใช่ตาม Level — ยกเลิกได้ภายหลังโดยไม่ขัด AD-36 (คงไว้ในเฟสแรกเพื่อลดงาน)
- **พฤติกรรมเปลี่ยนสำหรับทุกองค์กร:** นักเรียนจะเห็นแผนที่ว่างจนกว่าครูมอบหมาย — UI ต้องมีสถานะ "ครูยังไม่ได้มอบหมายบทเรียน" และหน้าครูต้องมีทางลัด "มอบหมายทั้งหลักสูตรให้ทั้งห้อง" (R-15)
- Level ของนักเรียน (§4.3) ใช้เป็นค่าเริ่มต้น/ตัวช่วยกรองหลักสูตรตอนครูมอบหมาย ไม่ได้จำกัดสิ่งที่นักเรียนเห็น
- CourseRun (สอบ/งาน) ไม่เปลี่ยน — ยังผูกห้อง × หลักสูตรตามเดิม (การมอบหมายควบคุมแค่การมองเห็นบทเรียนใน Lesson Missions)

### 4.4 Schema ใหม่และการเคลียร์ SchoolBotDB (AD-15)

**หลักการ schema ใหม่**
- ทุกตารางที่มี `SchoolId` → เปลี่ยนเป็น `OrgId` (ไม่มี `SchoolId` เหลือใน SchoolBotDB); ตารางเนื้อหากลางเป็น `OrgId NULL`
- **PK-only (AD-21)**: ไม่มี FOREIGN KEY / UNIQUE / CHECK ตามมติ 2026-10-26 (✔ `schoolbot_db.sql:8`); `OrgId` เป็น logical reference ไป `SchoolBotOrganization` — บังคับในโค้ด (repository ทุกตัวรับ `OrgId` จาก `OrgContext`) + isolation test (AC-2.1)
- **index ธรรมดา (non-unique) บน `OrgId`** นำหน้าคอลัมน์ค้นหาหลักของทุกตาราง tenant (ต่างจาก Rev7 ที่ไม่ประกาศ index) — กฎไม่ซ้ำที่สำคัญต่อความปลอดภัย (`(OrgId, Username)`, `TokenHash`, `KeyHash`) ยังเป็น index ธรรมดา บังคับในโค้ดภายใต้ lock — **ไม่มี UNIQUE เลย (AD-28)**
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
- [reset-schoolbotdb-rev8.sql](../db/reset-schoolbotdb-rev8.sql) — หัวไฟล์เตือนทำลายข้อมูล + คำแนะนำ `pg_dump` + ลำดับ env; PART A DROP (รายชื่อชัดเจน) → PART B CREATE 45 ตาราง + index (ใน `BEGIN … COMMIT` เดียว) → PART C VERIFY หลัง COMMIT; ไม่มี seed (AD-24, AD-25); TODO ที่ค้าง: 1, 2, 8, 9 (งาน build/DBA) และ 11 (ยืนยัน master code) — 3, 5, 6, 7, 10 ปิดใน Rev 6, 4 ปิดใน Rev 7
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

## 5. Phase plan (ฉบับสั้นตาม AD-15)

| Phase | ส่งมอบ | เกณฑ์เสร็จ (AC) | ขึ้นกับ |
|---|---|---|---|
| P0 Hardening | FE: BFF verify signature, ปิด shared-password/fallback ใน non-dev, บังคับ `SESSION_SECRET`, refresh · `ServiceSchoolBotKey` gateway↔backend | AC-1.6, AC-1.7; ยิงตรงเข้า backend ไม่มี key = `Unauthenticated` | - |
| P1 Org foundation | baseline Rev8 (`OrgId` ทุกตาราง, PK-only + index) + ผู้ใช้รัน `reset-schoolbotdb-rev8.sql` ตาม §4.4 + entity/DbContext/memory/`DatabaseSelfCheck` · `SchoolBotOrganization` + state machine + หน้า TAdmin (สร้าง/ผูก/ผูกใหม่ตาม `HasLearningData`/เลิกผูก/เปิดปิด, license ผูกองค์กร) · `OrgResolver` + principal/hash `org:{OrgId}` · entitlement `org_id` (+`school_id` สำหรับ SB) | AC-1.9, 2.2 (SB), 2.3, 2.4, 2.5, 2.7; regression SB ทั้งหมด | P0 |
| P2 Bridge (SB adapters) | canonical model + ports + SchoolBright adapters; ทุก use case §3.2 เรียก port; conformance test | พฤติกรรมเดิมไม่เปลี่ยน, AC-7.3 | P1 |
| P3 Standalone identity + login กลาง | `SchoolBotUser/Credential/UserRole`, `StandaloneAuth` gRPC, ES256 key, gateway scheme + login route, หน้า login เลือกองค์กร, refresh/lockout, TAdmin สร้าง admin คนแรก, reset (admin องค์กร / TAdmin) | AC-1.1, 1.2, 1.5, 1.5b | P1 |
| P4 Standalone adapters + จัดการองค์กร + export | Term (เริ่มต้น)/Group/Member/Teacher + standalone adapters ทุก port + หน้าจัดการผู้ใช้/กลุ่ม + import CSV idempotent + export คะแนนทั้ง 2 โหมด + โควตาบัญชี + สิทธิ์รายบัญชี | AC-3.1–3.4, 7.1, 6.1, 6.2, 2.6 | P2, P3 |
| P5 Desktop standalone | Desktop อ่าน `org_id` เลือก flow ตามโหมด, Go verifier รับ token standalone, release installer | AC-1.3, 1.4, 2.2 (standalone) | P3 |
| P6 Level + Assignment | `ILevelPort` (master code ป.1–6 + override รายเทอม), `SchoolBotAssignment` (หลักสูตร/บทเรียน, union, เห็นเฉพาะที่มอบหมาย) ทั้ง 2 โหมด, ปรับแผนที่ Lesson Missions + หน้าครูมอบหมาย (§4.3.1) | AC-4.x, 5.x | P2/P4, TODO-11, OQ-B18 |
| ภายหลัง | กฎ username/password รายองค์กร | AC-1.8 | AD-14 |

P2 และ P3 ทำขนานกันได้หลัง P1 (คนละส่วนของโค้ด) · ตาราง Assignment/LearnerLevel และคอลัมน์ `SchoolBotLevel.MasterCode` อยู่ใน baseline Rev8 ตั้งแต่ P1 เพื่อไม่ต้องทำ migration เพิ่ม ถ้า OQ ของ P6 ยังไม่ปิดตอน P1 ให้เพิ่มเป็น migration แรกหลัง baseline

## 6. Risk หลัก

| # | Risk | ระดับ | มาตรการ |
|---|---|---|---|
| R-1 | shared key ไม่เข้ารหัสใน cluster, replay ได้, อยู่ใน env ของ pod | กลาง | NetworkPolicy, rotation 2 ค่า, ไม่ log, HMAC ต่อ request ภายหลัง |
| R-2 | FE ไม่ verify signature, fallback/shared password, secret default (`FE/lib/auth.ts:9`) | สูง | P0 ก่อน P3 |
| R-3 | รหัสผ่าน standalone: brute force — ขั้นต่ำแค่ 6 ตัว (AD-32) และเฟสแรกไม่มีกฎรายองค์กร | สูง | ล็อก 5 ครั้ง/15 นาที + rate limit ต่อ IP ที่ gateway, PBKDF2-HMAC-SHA256 600k รอบ, credential ตารางแยก, error ไม่เปิดเผยเหตุผล |
| R-4 | tenant leak / แถวกำพร้า: query ลืม filter `OrgId` และไม่มี FK กันข้อมูลอ้างองค์กรที่ไม่มีจริง (AD-21) | สูง | conformance + isolation test (AC-2.1) ทุก endpoint, arch test ห้าม feature code ใช้ DbContext SB ตรง, EF global query filter `OrgId`, repository รับ `OrgId` จาก `OrgContext` เท่านั้น |
| R-5 | **สมมติฐาน "ยังไม่ใช้งาน" ผิดใน env ใด env หนึ่ง** (มี license/Desktop ของผู้ทดสอบหรือโรงเรียนนำร่อง) | กลาง | §4.4 ข้อ 1 นับแถวก่อนเคลียร์ทุก env + backup + human confirmation; พบข้อมูลจริง = หยุดและถามผู้ใช้ |
| R-6 | id namespace: `LearnerId/ClassroomId` ของ SB กับ standalone ชนเมื่อเปลี่ยนโหมด/ผูกคนละโรงเรียน | กลาง | ผูกครั้งแรกได้เฉพาะองค์กรที่ไม่มีข้อมูล standalone; ผูกโรงเรียนอื่นได้เฉพาะเมื่อ `HasLearningData=false` (AD-23, AD-26); principal ของ standalone มี namespace `sb` |
| R-7 | baseline ใหม่ไม่ตรงโค้ด | ต่ำ | กระทบยอดแล้ว (34 entity/484 property = Rev7 + 2 ตาราง Lesson Missions + `ImportSource`); `DatabaseSelfCheck` เป็นตัวตัดสินหลังแก้ entity |
| R-15 | AD-36 เปลี่ยนพฤติกรรม Lesson Missions ของทุกองค์กร: นักเรียนเห็นแผนที่ว่างจนกว่าครูมอบหมาย — ถ้าเปิดใช้กลางเทอมนักเรียนจะ "หายบทเรียน" | กลาง | สถานะว่างที่อธิบายชัด, ปุ่มมอบหมายทั้งหลักสูตรให้ทั้งห้องในคลิกเดียว, ประกาศครูก่อนเปิด P6 |
| R-14 | **(ยอมรับแล้ว AD-28)** กฎไม่ซ้ำด้านความปลอดภัย (`(OrgId, Username)`, `TokenHash`, `KeyHash`) ไม่มี UNIQUE ใน DB — โค้ดที่ลืมถือ lock หรือเขียนตรงเข้า DB อาจสร้างซ้ำ (username ซ้ำ = login ได้บัญชีผิดคน) | กลาง | ทุกเส้นทางเขียนผ่าน repository เดียวที่ถือ advisory lock/lock แถวองค์กร (§4.1), test ขนาน, ห้ามเขียนตรงเข้า DB; ตรวจเป็นระยะด้วย query `GROUP BY "OrgId", lower("Username") HAVING count(*) > 1` |
| R-8 | performance: SB adapters อ่าน school DB หลายครั้งต่อ request + `OrgResolver` | กลาง | cache org, batch, วัด p95 ก่อน/หลัง P2 |
| R-9 | Desktop รุ่นเก่าไม่รู้จัก `org_id`/token standalone (`gatewaysession.go:43,70`) | กลาง | P5 release; คง `school_id` ใน entitlement ของ SB-linked |
| R-10 | TAdmin ทุกคนมีอำนาจเต็ม (AD-25): ปิดองค์กร/เลิกผูก/รีเซ็ตรหัส admin องค์กรได้ทุกคน กดผิดกระทบทั้งโรงเรียน | กลาง | audit ทุกการกระทำ (`Actor = admin:{id}`), หน้าจอยืนยันก่อนปิด/เลิกผูก, เลิกผูกไม่ลบข้อมูล (AD-19) จึงย้อนได้ด้วยการผูกโรงเรียนเดิม |
| R-11 | `SchoolBotSliceGate` ปิด route ใน Production | ข้อมูล | ทีม gateway เปิดพร้อม P1/P3 |
| R-12 | PDPA: standalone เก็บข้อมูลเด็กเอง (OQ-10) | กลาง | จำกัด AD-9, audit, ตอบ OQ-10 ก่อน P4 production |
| R-13 | signing key ของ entitlement ใน Desktop เป็น dev key (`trusted_keys.go:10-25`) | กลาง | ใช้จังหวะเคลียร์ DB ออก production key ก่อนใช้งานจริง |

## 7. Learning notes

- **Canonical model / Port / Adapter**: ฟีเจอร์พูดภาษากลาง (`Student.FirstName`) adapter แปลไปคอลัมน์จริง (`TUser.SName` หรือ `SchoolBotUser.FirstName`) — มีต้นแบบแล้วคือ `IAssessmentAuthority` กับ `SchoolAssessmentAuthority`
- **Greenfield reset vs expand/contract**: expand/contract ใช้เมื่อมีข้อมูลจริงที่ต้องรักษาระหว่างเปลี่ยน; เมื่อยังไม่มีผู้ใช้ (AD-15) การสร้าง schema ใหม่ให้ถูกตั้งแต่ต้นถูกกว่าและเข้าใจง่ายกว่ามาก — แต่หลังเริ่มใช้งานจริง ทุกการเปลี่ยน schema ต้องกลับไปใช้ migration เพิ่มเท่านั้น
- **State machine ขององค์กร**: เขียนสถานะและเงื่อนไขเปลี่ยนสถานะให้ชัด (Disabled → Enabled ต้องมี license) ช่วยให้ test ครบทุกทาง
- **Shared key vs mTLS**: shared key พิสูจน์ว่าผู้เรียกรู้ความลับ แต่ไม่เข้ารหัสช่องทางและ replay ได้; mTLS พิสูจน์ตัวตนด้วย certificate และเข้ารหัสด้วย

## 8. Decision Quality Gate (ร่าง รอผู้ใช้ทวน)

1. แก้ปัญหาอะไร: tenant/ข้อมูลองค์กรผูกกับ SchoolBright 100% ขายให้องค์กรที่ไม่มี SchoolBright ไม่ได้
2. ทำไมตอนนี้: ยังไม่มีผู้ใช้จริง (AD-15) — เป็นจังหวะที่เปลี่ยน tenant key ได้ถูกที่สุด หลังเปิดใช้จะต้องทำ expand/contract ที่แพงกว่ามาก
3. ทางที่ง่ายกว่า: คง `SchoolId` แล้วให้ standalone ใช้เลขติดลบ — ขัด D1 และเปราะ; คง Rev7 + migration ซ้อน — ได้ผลเท่ากันแต่อ่านยากกว่า
4. ทำไมแนวทางนี้เหมาะ: schema ถูกตั้งแต่ต้น, Bridge ใช้ seam เดิม, ไม่เพิ่ม service
5. สมมติฐานที่ยังไม่พิสูจน์: ทุก env ไม่มีข้อมูลจริง (ตรวจด้วย precheck); สคริปต์ Rev8 ยังไม่เคยรันจริง (ควรรันบน DB ว่างใน local ก่อน dev); ทีม gateway รับ scheme + service key; latency SB DB
6. ถ้าล่ม: SB DB ล่ม → `DIRECTORY_UNAVAILABLE`; deploy baseline ล้ม → transaction rollback ทั้งไฟล์ + restore จาก backup; key หลุด → rotation; signing key หลุด → หมุน kid + revoke session
7. ทดสอบ: `DatabaseSelfCheck`, conformance test, isolation test (AC-2.1), test state machine องค์กร, regression SB (AC-1.7), test ยิงตรงไม่มี key
8. 6 เดือนข้างหน้า: baseline เดียว + `OrgId` ทุกตาราง + principal รูปเดียว + mapping §3.4 + adapters ที่เดียว

## 9. Rollback plan

- P0 key: config ปิดการบังคับเฉพาะช่วง rollout
- P1 (baseline): ก่อนเปิดให้ใช้งาน rollback = restore backup จาก §4.4 ข้อ 2 + deploy โค้ดรุ่นเดิม; หลังมีผู้ใช้จริงแล้วไม่มี rollback ด้วยการ reset อีก
- P2: DI กลับไปใช้ Authority เดิม (adapter ห่อของเดิมอยู่แล้ว)
- P3/P5: ถอด scheme `SchoolBotIdp` ที่ gateway = ปิด standalone ทันที บัญชี SB ไม่กระทบ
- องค์กรใดมีปัญหา: ปิดใช้งาน (ไม่ลบ, AD-18)

## 10. คำถามที่ยังค้าง

ปิดแล้ว: Q1–Q14 ของ Rev 2, OQ-7, 9 (AD-36), 11 (AD-36), 13, 15 (ไม่จำเป็นแล้ว คงไว้เฟสแรก), 19, 21, 22, 23, 24, 25, 29, 30 (AD-35), 32 (AD-31, AD-38), 33 (AD-34, AD-39), 49 (AD-38), OQ-B1..B17 (ทุกข้อ; B7 = AD-37, B16 = AD-39, B17 = AD-40)

| # | คำถาม | ทำไมสำคัญ |
|---|---|---|
| OQ-12 (ส่วนที่เหลือ) | ยกเลิกการมอบหมายหลังนักเรียนเริ่มทำบทเรียนแล้ว: ยอม (เสนอ — ซ่อนบทเรียน ผลเดิมเก็บไว้ในรายงานครู) หรือห้าม | §4.3.1 |
| OQ-B18 (ใหม่) | หลังมีการมอบหมาย ยังให้ครูเปิด/ปิดรายด่านด้วย `AccessEvent` เป็นชั้นที่สองไหม (เสนอ: คงไว้ เพราะมีอยู่แล้วและให้ครูคุมจังหวะได้) | ผลกระทบ Lesson Missions §4.3.1 |

ยังเปิดจาก spec (ไม่บล็อก P0–P5): OQ-8 (นักเรียนเห็น Level อื่นไหม — AD-36 ทำให้คำถามนี้ลดความสำคัญ เพราะเห็นตามที่มอบหมาย), OQ-10 (PDPA — บล็อก production ของ P4), OQ-20 (มอบหมายข้าม Level: อนุญาตเสรี?), OQ-27 (คิดเงิน), OQ-28 (บังคับเปลี่ยนรหัสหลังรีเซ็ต), OQ-31 (รหัสนักเรียน unique/ใช้เป็น username), OQ-34 (ย้ายงานข้ามบัญชี), OQ-35 (องค์กร standalone ที่มีข้อมูลแล้วจะผูก SB — ตอนนี้บล็อก), AC-5.5 (หลักสูตรถูก retire หลังมอบหมาย)

TODO ใน SQL ที่ยังค้าง: TODO-11 (ยืนยันค่า master code 211–216 จาก DB จริง) · งาน build/DBA: TODO-1 (`License.SchoolName`), TODO-2 (คอลัมน์ refresh ของ Session), TODO-8 (ความยาว AdminId), TODO-9 (`CreateBy` integer เก็บ AdminId ไม่ได้) · งานตรวจ: รัน precheck ทุก env, ทดลองรัน reset บน DB ว่างใน local, ตรวจว่า prod ใช้ dev signing key หรือไม่

## 11. ระดับความมั่นใจของหลักฐาน

- arch เปิดอ่านเอง (✔): `GatewayIdentity.cs:1-41`; `GatewayPrincipalResolver.cs:60-159`; `InfrastructureServiceExtensions.cs:20-78`; `SchoolAssessmentAuthority.cs` ช่วงที่ระบุ; `PostgresGradeDestination.cs` (grep); `SBE/Tuser.cs`, `Temployee.cs`, `TsubLevel.cs`, `TtermSubLevel2.cs`, `Tterm.cs`, `TstudentClassroomHistory.cs` (grep); `ENT/SchoolBotAttempt.cs:1-45`; `ConfiguredGatewayPeerVerifier.cs:8` (grep); `GW/.../GatewayCallMetadataInterceptor.cs:1-80`; `GW/.../SchoolBotRequestPreparation.cs:20-44`; knowledge `build/db/schoolbot_db.sql` ทั้งไฟล์ (Rev7, ใช้เป็นฐานของ Rev8); `DatabaseSelfCheck/Program.cs:95-174`; `SchoolBotDbContext.cs:200-244`; entity `SchoolBotLessonMissionAccessEvent.cs`, `SchoolBotLessonMissionAttempt.cs`; (Rev 6) `SBE/TsubLevel.cs:1-45`, `SBE/Tlevel.cs:1-31`, `SBE/TmasterDatum.cs:1-21`, `SBE/Tyear.cs:1-25`, `SBE/Tterm.cs:1-33`, `JabjaiSchoolSingleDBPostgreSQLDBContext.cs:9649-9699`, `sb-service-student-affiar/.../EqRules.cs:1-40`, `.../ScoreWindowResolver.cs:94-115`, `sb-service-personal-information/.../ReportRepository.cs:548-577`
- ไม่ได้ตรวจ: ค่าจริงของ `TSubLevel.MasterCode` ใน DB (โค้ดบอกได้แค่ค่าที่ถูกอ้าง), legacy `VisitHomeLogic.cs`/`BehaviorHistory.cs` ที่ comment อ้างถึง
- ไม่พบคอลัมน์ `TUser.sStudentName` ตามตัวอย่างของผู้ใช้ ชื่ออยู่ที่ `TUser.SName` + `SLastname`
- มาจาก subagent (ยังไม่ตรวจซ้ำ): file:line อื่นใน §1, §4.7, §6 รวม entity 33 ตัว, `DeviceEntitlementVerifier.cs:25` (grep), gateway pipeline, Desktop, FE, `SchoolProfileRepository.cs:21`, `LessonMissionClassroomAuthority.cs`, `ProjectService.cs:168`, `LicenseAdminService.cs:78`, `DatabaseSelfCheck/Program.cs`
- ยังไม่มีใครตรวจ: จำนวนแถวจริงในแต่ละ env, การรันสคริปต์ Rev8 จริง (ไม่มีใครรัน), คอลัมน์ของ `TclassMember`/`TplanCourseTeacher`

## Changelog
- 2026-11-18 arch: Rev 1 สร้าง ADR draft (Proposed) จาก D1–D8 และการสำรวจโค้ด read-only
- 2026-11-18 arch: Rev 2 Bridge = canonical model + port/adapter ใน process; ตัด JSON contract/MCP และ Custom provider; ขยายเป็นทุกระบบ; ตาราง field mapping
- 2026-11-18 arch: Rev 3 บันทึก AD-1..AD-14; หน้า TAdmin ผูก/เลิกผูก + adoption; rewrite/rehash; `ServiceSchoolBotKey`; แยก role TAdmin; export ทั้ง 2 โหมด
- 2026-11-18 arch: Rev 4 บันทึก AD-15..AD-20 · **AD-15 SchoolBotDB เคลียร์ได้** → ตัด expand/contract, dual-write, legacy columns, adoption job, rewrite/rehash, reconcile, cutover gate และ risk R-5/R-6 ของ Rev 3 · เพิ่ม §4.4 baseline Rev8 (`OrgId` ทุกตาราง, เสนอแทน baseline เดิม) + ขั้นตอนเคลียร์ต่อ env + การจัดการ license/entitlement ที่ออกไปแล้ว + `DatabaseSelfCheck` · principal/hash อิง `OrgId` ตั้งแต่ต้น · role TAdmin = content_author/content_approver/org_admin (ไม่มี license_admin) · TAdmin org_admin สร้าง/รีเซ็ต admin องค์กร · state machine องค์กร (เริ่มปิด, เปิดเมื่อมี license, ไม่ลบ, เลิกผูก = ปิด) · โควตารวมทั้งองค์กรเฉพาะ standalone · phase เหลือ P0–P6 · เพิ่ม OQ-B9..B12 (B11: FK ขัดกับคำสั่ง PK-only 2026-10-26)
- 2026-11-18 arch: Rev 5 บันทึก AD-21..AD-27 · PK-only ไม่มี FK + index บน `OrgId` (AD-21) · license หมดอายุ = องค์กรเปิดค้างแต่ `LICENSE_REQUIRED` (AD-22) · ผูกโรงเรียน SB อื่นได้ถ้าไม่มีข้อมูลการเรียน + นิยามและ query `HasLearningData` (AD-23, AD-26; ตัดคอลัมน์ `FirstUsedAt`) · ไม่ seed หลักสูตรกลาง ผู้ใช้ล้าง DB เอง (AD-24) · **ยกเลิกแยก role TAdmin** — ตัด `SchoolBotAdminRole`/seed, AD-11/AD-16 ถูกแทน, R-10 เปลี่ยนเป็นความเสี่ยงอำนาจเต็มของ TAdmin (AD-25) · สิทธิ์รายบัญชี = role คงที่ org_admin/teacher/student ใน `SchoolBotUserRole`, `SchoolBotUser.Kind` = student|staff (AD-27) · `LearnerLevel`/`Assignment` ใช้ `TermKey` แทน `TermId` · กระทบยอดโค้ดกับ Rev7 แล้ว · เพิ่มสคริปต์ `build/db/reset-schoolbotdb-rev8-precheck.sql` และ `build/db/reset-schoolbotdb-rev8.sql` (46 ตาราง, ยังไม่มีใครรัน) · เพิ่ม R-14, OQ-B13..B15
- 2026-11-19 arch: Rev 6 บันทึก AD-28..AD-35 · ไม่มี UNIQUE เลย กฎไม่ซ้ำใช้ advisory lock/lock แถวองค์กร, R-14 ยอมรับ (AD-28) · "เคยใช้งาน" นับแบบกว้างรวม AccessEvent/LearnerLevel/RetakeGrant และแถวที่ลบ/ยกเลิกแล้ว (AD-29) · บุคลากรหลาย role ได้ (AD-30) · ครูแก้ Level ได้ทั้ง 2 โหมด (AD-31) · รหัสผ่าน ≥ 6 + ล็อก 5 ครั้ง/15 นาที + PBKDF2-HMAC-SHA256 600k (AD-32) · เทอมเริ่มต้นปีการศึกษาไทย 2 เทอมรูปแบบ SB (AD-33) · map Level ผ่าน `TSubLevel.MasterCode` (พบที่ `SBE/TsubLevel.cs:40`) เพิ่ม `SchoolBotLevel.MasterCode` และตัด `SchoolBotLevelMapping` (AD-34) · โควตานับเฉพาะบัญชีที่เปิด (AD-35) · SQL: เหลือ 45 ตาราง, ปิด TODO-3/5/6/7/10, เพิ่ม TODO-11 · เพิ่ม OQ-B16 (ยืนยันความหมาย master code), OQ-B17 (วันที่เทอมเริ่มต้น)
- 2026-11-19 arch: Rev 7 บันทึก AD-36..AD-41 · ออกแบบ `SchoolBotAssignment` จบ (§4.3.1): หน่วย = หลักสูตร (`LessonKey` NULL) หรือบทเรียน, อ้างด้วย `CurriculumKey`/`LessonKey` ข้าม revision, union กลุ่ม+รายคน, เห็นเฉพาะที่มอบหมาย, ยกเลิก = `Status=cancelled` · ระบุผลกระทบต่อ Lesson Missions (เลิกเห็นครบ 6 Level, AccessEvent เป็นชั้นที่สอง) + R-15 · export = .xlsx (AD-37) · override Level รายเทอม (AD-38) · เฟสแรก ป.1–6 = 211–216 (AD-39) · วันเทอมยืนยัน (AD-40) · admin องค์กรปลดล็อกได้ทันที (AD-41) · SQL: ปิด TODO-4 (ตาราง Assignment ใหม่), เหลือ TODO-11 · OQ ที่เหลือ: OQ-12 ส่วนที่เหลือ, OQ-B18 + รายการจาก spec
