# ADR-bridge-tenant-001 — Bridge และการเข้าสู่ระบบ

> เอกสารส่วนหนึ่งของ [ADR-bridge-tenant-001 Rev 9](./adr-bridge-tenant-001.md) ที่ผู้ใช้อนุมัติเมื่อ 2026-11-19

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

> **SUPERSEDED บางส่วนโดย Rev 10 (Accepted 2026-11-19)**: แผนภาพ "หน้า login กลาง" และ bullet `x-school-id`/OrgResolver ของ SB-linked ในหัวข้อนี้ถูกแทนด้วย §3.9 ส่วน token standalone และกติการหัสผ่าน (AD-32) ยังใช้กับองค์กร standalone ข้อความด้านล่างเก็บเป็นประวัติของ Rev 9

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
| หลังรีเซ็ต | ไม่บังคับเปลี่ยนรหัส (AD-45) — `MustChangePassword` คงเป็น `false` เสมอในเฟสแรก (คอลัมน์เผื่อไว้ภายหลัง) |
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

**§3.8 ฉบับ Rev 10 (Accepted 2026-11-19) — ตารางด้านบน SUPERSEDED ทั้งหมด (AD-62 แทน AD-10)**

มติผู้ใช้ 2026-11-19: "ทำแบบที่เคยทำมา เพราะไม่อยากแก้อะไร gateway มากนัก" งาน SL-P0-02 ถูกหยุด และงานที่ยังไม่ commit อยู่ใน git stash ของทั้งสอง repo

| หัวข้อ | Rev 10 |
|---|---|
| กลไก | เหมือน `sb-service-*` อื่น คือ NetworkPolicy ให้ ingress 8080 ของ backend รับเฉพาะ pod gateway และใช้ header `x-caller: api-gateway` เดิม (✔ `API/ConfiguredGatewayPeerVerifier.cs:8`) ไม่มี `x-sb-service-key`, `ServiceSchoolBotKey`, `ServiceSchoolBotKeyNext` และไม่มี startup check ทั้งสองฝั่ง |
| deploy ปัจจุบัน ✔ | base: `target/sb-web-school-robot/deploy/base/school-bot-grpc.yaml:185-200` รับ 8080 จาก `podSelector app.kubernetes.io/name: api-gateway` · dev: `deploy/overlays/dev/kustomization.yaml:56-70` patch เป็น `namespaceSelector: {}` + `app.kubernetes.io/component: gateway` (ทุก namespace) และรับ 8081 จาก namespace `platform`/`monitoring` |
| gateway | ไม่แก้เพื่อเรื่องนี้ ทั้ง `SchoolBotRequestPreparation` และ `DeviceEntitlementVerifier` ใช้รุ่นที่ commit แล้ว |
| ความเสี่ยงที่เหลือ | R-27 CNI ต้องบังคับ NetworkPolicy จริง · R-28 overlay dev กว้างกว่า base · R-29 backend เชื่อ identity headers จากผู้เรียกที่ผ่าน NetworkPolicy (ดู §R10.4 ของหน้าหลัก) มาตรการเป็น**งานตรวจ** (AC-R10-9) ส่วนการให้ backend ตรวจ token ซ้ำรอ OQ-R10-6 |
| `x-caller` | ยังเป็นค่าคงที่ จึงใช้แยกผู้เรียกได้ แต่ไม่ใช่หลักฐานตัวตน |

---

> **§3.9–3.13 เป็นส่วนของ Rev 10 (Accepted 2026-11-19, ผู้ใช้อนุมัติในแชท "อนุมัติ Rev 10")** [สรุปมติและผลกระทบอยู่ที่ §R10 และบันทึกการอนุมัติอยู่ที่ §12.1 ของหน้าหลัก](./adr-bridge-tenant-001.md)

### 3.9 (Rev 10) Login กลางของ School Bot

> ปรับตามมติผู้ใช้ 2026-11-19 ที่ปิด OQ-R10-1 ("FE แยกทาง + แลก token"), 3, 4, 5, 6 ส่วนแบบเดิมที่ให้ backend ส่งต่อรหัสผ่านไป SB (route `auth/sb/*`, `SchoolBrightCredentialClient`) **ถูกยกเลิก**

**หลักการ**
1. School Bot เป็นผู้ออก token และ session เดียว (AD-54)
2. บัญชี SB ตรวจรหัสที่ SB โดยตรงจาก client แล้ว**แลก token** (AD-55) รหัสผ่านของ SB จึงไม่ผ่าน School Bot
3. ทุกโหมดใช้ token ES256 ของ School Bot (AD-56)
4. ทุก login/exchange บันทึก audit (AD-57)
5. ไม่แตะ auth ของ SB (AD-59)

**Flow ฝั่ง FE**
```text
FE (BFF เว็บ / Desktop / Admin Console)
 1. เลือกองค์กร: GET /api/service-school-bot/auth/orgs?q= → {orgId, name, mode: standalone|schoolbright, schoolBrightId? (เฉพาะผูก SB เพราะ FE ต้องส่ง schoolId ให้ SB)}
 2a. standalone → POST /api/service-school-bot/auth/login {orgId, username, password, channel, deviceEntitlement?, deviceId?}
 2b. ผูก SB    → login ที่ SB ตรง (2FA/contact/first-password ของ SB ทำครบที่นี่ School Bot ไม่เกี่ยว)
                  web     : POST /api/auth/web/login {schoolId, username, password, lang, trustedDeviceToken?}   (ทำจาก BFF ฝั่ง server เหมือนวันนี้ OQ-R10-7 = ก)
                  desktop : POST /api/auth/login     {user, password, schoolId}   (ไม่ส่ง imei/deviceEntitlement)
                  admin   : POST /api/auth/web/staff/login {username, password} (+OTP ของ SB)   (ไม่มี orgId · ทำจาก BFF ฝั่ง server)
               เว็บ/admin: token ของ SB อยู่ใน BFF ฝั่ง server เท่านั้น ไม่ส่งถึง browser และไม่แก้ CORS ของ gateway · SB เห็น IP ของ BFF เหมือนวันนี้ (R-33)
               desktop  : เรียก SB ตรงจากเครื่องผู้ใช้ SB จึงเห็น IP จริง
               → ได้ token ของ SB → POST /api/service-school-bot/auth/exchange {sbToken, orgId?, channel, deviceEntitlement?, deviceId?}
               → ได้ access/refresh ของ School Bot → FE ทิ้ง token ของ SB ทันที (ไม่เก็บใน cookie/storage)
```

**Route ใน School Bot slice ของ gateway**

ทุก route เป็น anonymous และใช้ rate limit ของ slice เอง ไม่ใช้ policy ของ SB

| Route | gRPC `SchoolBotAuth` | หมายเหตุ |
|---|---|---|
| `GET /api/service-school-bot/auth/orgs?q=` | `ListOrgs` | คืนองค์กรที่ `IsSchoolBotEnabled` ต้องพิมพ์ ≥ 2 ตัวอักษร คืน ≤ 8 รายการ (กันดึงรายชื่อลูกค้าแบบเดียวกับ ✔ `WebAuthController.cs:121-124`) |
| `POST .../auth/login` | `Login` | **เฉพาะ standalone** `{orgId, username, password, channel: web\|desktop, deviceEntitlement?, deviceId?}` ถ้าส่ง orgId ขององค์กรผูก SB จะได้ `USE_SCHOOLBRIGHT_LOGIN` |
| `POST .../auth/exchange` | `Exchange` | **เฉพาะองค์กรผูก SB และ TAdmin** `{sbToken, orgId?, channel: web\|desktop\|admin, deviceEntitlement?, deviceId?}` |
| `POST .../auth/refresh` · `/logout` | `Refresh` · `Logout` | logout ต้องมี token |

route อื่นทั้งหมดใต้ `/api/service-school-bot/**` รวม `admin/*` ต้องผ่าน scheme `SchoolBotIdp` อย่างเดียว (AD-58, OQ-R10-3) โดยลงทะเบียน scheme เป็น named scheme ใน `SchoolBotRegistration` และไม่เปลี่ยน default scheme ของ gateway

**ลำดับใน backend**
```text
ร่วม: รับ metadata x-caller (AD-62) + x-client-ip + x-request-id → rate limit ภายในต่อ IP (+ ต่อ (OrgId, lower(username)) สำหรับ Login)

Login (standalone):
  1. OrgResolver.ResolveByOrgId → ไม่พบ/ปิด = ORG_UNAVAILABLE · DirectorySource != standalone = USE_SCHOOLBRIGHT_LOGIN · license ไม่ active = LICENSE_REQUIRED (AD-22)
  2. channel = desktop → ตรวจ deviceEntitlement/deviceId/OrgId ใน process (AD-60) ไม่ผ่าน = DEVICE_NOT_ENTITLED
  3. ตรวจ hash + ล็อก ตาม §3.7/AD-32 (เหมือน Rev 9)

Exchange (ผูก SB / TAdmin):
  1. channel ≠ admin → OrgResolver.ResolveByOrgId(orgId) → ไม่พบ/ปิด = ORG_UNAVAILABLE · DirectorySource ≠ schoolbright = ORG_MISMATCH · license = LICENSE_REQUIRED
  2. channel = desktop → ตรวจ entitlement เหมือน Login ข้อ 2 (AD-60)
  3. SchoolBrightTokenVerifier.VerifyAsync(sbToken, channel) (§3.11) → identity {schoolId, userRef, kind?, adminId?, expiresAt, issuedAt?}
       ไม่ผ่าน = SB_TOKEN_INVALID · หมดอายุ = SB_TOKEN_EXPIRED · SB ไม่ตอบ = SB_AUTH_UNAVAILABLE (503)
  4. ผูกองค์กร: identity.schoolId (จากผลตรวจ ไม่ใช่จาก client) == org.SchoolBrightId ไม่ตรง = ORG_MISMATCH
  5. ใช้ครั้งเดียว: h = SHA-256(sbToken) ถือ advisory lock ของ h แล้วตรวจว่ามี SchoolBotSession.SourceTokenHash = h แล้วหรือไม่ ถ้ามี = SB_TOKEN_REUSED (409)
     ถ้าผลตรวจให้ issuedAt ด้วย ให้รับเฉพาะ token ที่ออกไม่เกิน 5 นาที (กัน token เก่าที่หลุดมาแลกภายหลัง)
  6. map ผ่าน IPeoplePort (§3.10) → inactive = ACCOUNT_INACTIVE · TAdmin ใช้ adminId จากผลตรวจ
ร่วม (สำเร็จ): ใน transaction เดียว INSERT SchoolBotSession (+SourceTokenHash, AbsoluteExpiresAt = now + 12 ชม. สำหรับ SB-linked/TAdmin) + INSERT SchoolBotLoginEvent(result=success)
             → access JWT ES256 15 นาที + refresh ทึบ · ทิ้ง sbToken (ไม่ log ไม่เก็บ ไม่ส่งต่อ)
ร่วม (ไม่สำเร็จ): SchoolBotLoginEvent(result, reason) แบบ best-effort แล้วตอบรหัสตามข้างบน
```

**Token และ metadata**
- Claims: `iss=schoolbot-auth`, `aud=schoolbot-api`, `sub`, `org_id`, `src` (`standalone`/`schoolbright`/`tadmin`), `kind` (`student`/`staff`/`tadmin`), `sid`, `ch` (`web`/`desktop`/`admin`), `dev` (เฉพาะ desktop, hash ของ deviceId), `iat`, `exp`, `jti` และไม่ใส่ `SchoolBrightId` หรือชื่อหรือข้อมูลส่วนบุคคล
- `sub`: standalone = `sb:{kind}:{SchoolBotUserId}` (เดิม), SB-linked = `sbr:{kind}:{ref}` (`ref` = `TEmployee.SEmp` สำหรับ staff, `TUser.SId` สำหรับ student), TAdmin = `admin:{id}`
- gateway (`SchoolBotIdp`) ตรวจ `iss/aud/exp/kid` แล้วส่ง `x-idp=schoolbot`, `x-org-id`, `x-user-src`, `x-user-kind`, `x-user-ref`, `x-session-id`, `x-channel`, `x-client-ip`, `x-caller`, **access token ของ School Bot** (OQ-R10-6 ปิดแล้ว) (+ `x-device-entitlement` ต่อ request ของ desktop เพื่อตรวจ license เหมือนเดิม) **และไม่ส่ง `x-school-id`**
- **backend ตรวจ access token ES256 ซ้ำเอง** ด้วย public key ของตัวเอง (`iss/aud/exp/kid`) แล้วเทียบ identity headers กับ claim ถ้าไม่ตรงหรือไม่มี token ให้ `Unauthenticated` (ปิด R-29) จากนั้นตรวจว่า session ยังไม่ถูก revoke แล้วใช้ `OrgContext` จาก `OrgId` (`SchoolBrightId` มาจาก DB ไม่ใช่ header) และสร้าง principal ตาม §4.5 (รูปเดิม) ถ้ามี `x-school-id` หรือไม่มี `x-idp=schoolbot` บน route ที่ต้อง auth ให้ปฏิเสธ

**Refresh (OQ-R10-5 ปิดแล้ว)**
- rotate ทุกครั้ง + ตรวจ reuse (เหมือน Rev 9)
- **SB-linked และ TAdmin: อายุ absolute 12 ชม. นับจาก exchange** เกินแล้วต้อง login ที่ SB ใหม่
- **refresh ไม่เรียก SB** เพราะ token ของ SB ถูกทิ้งไปแล้ว
- ตรวจองค์กรยังเปิดและยังผูก `SchoolBrightId` เดิม (ข้อมูลของ School Bot ถ้าไม่ผ่านให้ revoke)
- ตรวจ active ผ่าน `IPeoplePort` แบบ best-effort: ถ้าพบว่า inactive ให้ revoke (`account_inactive`) ถ้าอ่าน SB DB ไม่ได้ให้ผ่าน (ไม่เกิน absolute) แล้ว log/audit `reason=directory_unavailable`
- ผลเมื่อ SB ล่ม: login/exchange ใหม่ไม่ได้ แต่ session ที่มีอยู่ใช้ได้จนหมดอายุ (มติผู้ใช้)

### 3.10 (Rev 10) token ของ SB ที่นำมาแลก, ข้อมูลที่ต้องได้จากการตรวจ และการ map

**ผล login ของ SB ที่ FE ต้องจัดการเอง** (School Bot ไม่เห็นรหัสผิด, 2FA หรือการล็อกของบัญชี SB เพราะอยู่ใน `TB_LoginAttempts` ของ SB)

| ช่องทาง | ผลจาก SB (✔ หลักฐาน) | FE ทำ |
|---|---|---|
| web `/api/auth/web/login` (บุคลากรเท่านั้น ✔ `WebLoginService.cs:65`) | 200 `results.{token, expiresAt, user{userId, schoolId, name, nameEn, schoolName}, trustedDeviceToken?}` ✔ `WebAuthController.cs:313-320` · `next = two-factor \| contact` + `challengeToken` ✔ :269-284 · `requirePasswordChange` + `changeToken` ✔ :321-326 · 401/403/429 ✔ :327-344 | ได้ `token` แล้วแลกที่ School Bot · ระหว่างนั้นทำ 2FA/contact/first-password กับ SB เอง · แสดง error ของ SB ตามที่ได้ |
| desktop `/api/auth/login` (ทุกคน ✔ `AuthService.cs:220`) | 200 `results.{id, type, schoolId, temporaryToken, forceResetPassword}` ✔ `AuthService.cs:310-336` (หลัง SL-P0-03 ได้ `temporaryToken` เสมอเมื่อไม่มี IMEI ที่ verify แล้ว) · 401/403 ✔ :131-174,276-285 | `forceResetPassword = true` → แจ้งให้ไปเปลี่ยนรหัสที่ SB (เหมือนวันนี้ ✔ `DESK/gatewaysession.go:63-64`) · ไม่งั้นนำ `temporaryToken` ไปแลกพร้อม entitlement |
| admin `/api/auth/web/staff/login` | 200 `results.{next, admin{adminId2, adminId, username, name}, accessToken, expiresIn}` ✔ `WebStaffAuthController.cs:55-66` · 401/403 ✔ :44-53 | แลก `accessToken` ด้วย `channel=admin` |

**ข้อมูลที่ School Bot ต้องได้จาก "การตรวจ token" (ไม่ใช่จาก client)** สิ่งที่ FE ส่งมานอกจาก token ใช้ไม่ได้เป็นหลักฐาน เช่น `results.user` หรือ `schoolId` ที่ client ส่ง

| ข้อมูล | ใช้ทำอะไร | ที่คาดว่ามีใน token (ยังไม่ได้ยืนยันว่าตรวจผ่าน endpoint ใดได้ → SL-P3-SURVEY) |
|---|---|---|
| `schoolId` | ผูกกับ `orgId` (กันแลกข้ามองค์กร) | web: claim `NCompany` ✔ `WebLoginService.cs:299` · desktop: claim `PostalCode` ✔ `DESK/gatewaysession.go:38` |
| user ref | map เป็น subject | web: claim `user_id` (= `NSystemId ?? SId` ✔ `WebLoginService.cs:272,300`) · desktop: claim `Sid` (= `TUser.SId` ✔ `DESK/gatewaysession.go:39`) · admin: `admin_id` |
| `exp` (และ `iat` ถ้ามี) | ปฏิเสธ token ที่หมดอายุ และ freshness 5 นาที | web/desktop: `exp` ✔ `DESK/gatewaysession.go:40` |
| ชนิดผู้ใช้ | student/staff | web: staff เสมอ · desktop: อ่าน `TUser.CType` ผ่าน port |

**การ map เป็นผู้ใช้ School Bot (ไม่สร้างแถว `SchoolBotUser`)**

| ช่องทาง | อ่านเพิ่มผ่าน `IPeoplePort` (SB adapter อ่านอย่างเดียว) | subject |
|---|---|---|
| web | `ResolveSchoolBrightStaffAsync(SchoolBrightId, userId)`: `userId` อาจเป็น `NSystemId` หรือ `SId` (✔ `WebLoginService.cs:272`) ให้หา `TUser` (`NCompany`, `CType='1'`, `CDel` ว่าง) ที่ `NSystemId = userId` ก่อน ถ้าไม่มีจึงใช้ `NSystemId IS NULL AND SId = userId` ถ้าไม่พบหรือพบหลายแถวให้ fail closed (`SB_AUTH_CONTRACT`) จากนั้นได้ `TEmployee.SEmp` + active | `sbr:staff:{SEmp}` |
| desktop | `ResolveSchoolBrightUserAsync(SchoolBrightId, SId)`: student → `TUser.SId` + active, staff → `TUser.NSystemId` = `TEmployee.SEmp` (✔ ความหมายจาก `AuthService.cs:297-299`) | `sbr:student:{SId}` / `sbr:staff:{SEmp}` |
| admin | ไม่ต้อง map องค์กร | `admin:{adminId}` (§4.6) |

- ref ที่ได้ตรงกับ `StudentRef`/`TeacherRef` ใน §3.4 จึงใช้กับ Bridge adapters ต่อได้ทันที (สิทธิ์ครูตรวจจาก `ITeachingPort` ตามเดิม)
- **ห้าม decode payload ของ token ของ SB แล้วเชื่อโดยไม่ตรวจ** และห้ามตรวจลายเซ็นด้วย secret ของ SB เอง (R-31) ข้อมูลต้องมาจากผลตรวจของ SB เท่านั้น

### 3.11 (Rev 10) `SchoolBrightTokenVerifier` และกติกาความปลอดภัย

> แทน `SchoolBrightCredentialClient` ของร่างก่อนหน้า (ยกเลิกตาม OQ-R10-1) backend จึงไม่เรียก login หรือ 2FA ของ SB อีก

| หัวข้อ | กติกา |
|---|---|
| ที่อยู่ | ใน `INF` เป็น typed `HttpClient` ตัวเดียว ใช้ config `SchoolBright__GatewayBaseUrl` (ไม่ลับ, URL ภายใน cluster) เรียกเฉพาะ endpoint "ตรวจ token" ที่ได้จาก SL-P3-SURVEY (สูงสุดหนึ่งตัวต่อชนิด token) |
| **SL-P3-SURVEY (งานสำรวจ อ่านอย่างเดียว ทำก่อน P3)** | หา endpoint **ที่มีอยู่แล้ว** ของ gateway ที่รับ token ของ SB แล้วคืนตัวตน (`schoolId`, user ref, `exp`) โดย gateway ตรวจลายเซ็นให้ ครอบ 3 ชนิด: (1) web legacy token ซึ่งมีตัวเลือกแรกคือ `POST /api/auth/parse-legacy-token` (AllowAnonymous ✔ `AuthController.cs:42-57` แต่ยังไม่ได้อ่าน `ILegacyWebTokenService` ว่าตรวจลายเซ็นและคืนอะไร) (2) token ของ `/api/auth/login` **รวม `temporaryToken` (`AccessLevel 0`)** ซึ่งอาจถูกปฏิเสธโดย policy ของ endpoint ทั่วไป (3) staff accessToken · เกณฑ์: ไม่แก้โค้ดหรือ config ของ SB, ไม่ใช้ secret ของ SB, endpoint ไม่มีผลข้างเคียง (ไม่เขียน log ของ SB เกินปกติ ไม่ต่ออายุ token) · **ถ้าชนิดใดไม่มีทาง ให้หยุดและถามผู้ใช้** (มติ 2026-11-19) |
| token ของ SB | รับจาก gRPC แล้วใช้ตรวจครั้งเดียว **ไม่เขียนลง DB (ยกเว้น SHA-256 เพื่อกันใช้ซ้ำ), cache, log, trace, exception message หรือ audit** · DTO ไม่ override `ToString()` ที่พิมพ์ token · ปิด body/header logging ของ client นี้ · ทิ้งทันทีหลังตรวจ (R-31) |
| ใช้ครั้งเดียว / หมดอายุ | SHA-256 เก็บใน `SchoolBotSession.SourceTokenHash` (§4.8) ตรวจซ้ำใต้ advisory lock · ซ้ำ = `SB_TOKEN_REUSED` · หมดอายุ (จากผลตรวจ) = `SB_TOKEN_EXPIRED` → FE ต้อง login ที่ SB ใหม่ · ถ้ามี `iat` ให้รับเฉพาะ token อายุ ≤ 5 นาที |
| ข้ามองค์กร | `schoolId` จากผลตรวจต้องเท่ากับ `SchoolBrightId` ขององค์กรที่ขอ ไม่ตรง = `ORG_MISMATCH` + audit |
| timeout / retry | timeout 5 วินาที, route exchange ใน gateway deadline 8 วินาที · เป็นคำขออ่าน จึง retry ได้ 1 ครั้งเมื่อ connect ล้มหรือได้ 5xx |
| การล็อกและ 2FA | เป็นของ SB ทั้งหมดและเกิดก่อน exchange · School Bot มีแค่ rate limit ของ exchange ต่อ IP |
| SB ล่ม | exchange = `SB_AUTH_UNAVAILABLE` (503) เฉพาะองค์กรผูก SB/TAdmin, standalone ไม่กระทบ, session ที่มีอยู่ใช้ต่อได้ (§3.9 Refresh) · ไม่มี fallback |
| สัญญา | parser เข้มงวด ไม่ตรง = `SB_AUTH_CONTRACT` + log ระดับ error (ไม่มี body/token) · contract test ยิง gateway จริงใน dev (R-22) |

### 3.12 (Rev 10) ย้ายการตรวจ entitlement ของ Desktop และแผนถอด

**สภาพก่อน SL-P0-03**: Desktop → `POST /api/auth/login {user, password, schoolId, imei, deviceEntitlement}` ✔ `DESK/desktopservice.go:342-345` → `AuthService.cs:199-204` ✔ → `DeviceEntitlementVerifier.VerifyAsync` → gRPC `License.VerifyDeviceEntitlement` ของ School Bot (subagent: `LicenseGrpcRepository.cs:32-37`, `LicenseGrpcService.cs:63-69`) → ถ้าผ่านได้ token `AccessLevel 1` ✔ :207-209

**สภาพปัจจุบัน (หลัง `f057dc07` บน gateway `dev/golf/school-bot`)**: `AuthService` ไม่ตรวจ `deviceEntitlement` แล้ว (คืนเป็นแบบ `baeb3693^`) Desktop จึงได้ `temporaryToken` → `verification_required` ✔ `DESK/gatewaysession.go:66-67` และ **Desktop login ใน dev ใช้ไม่ได้จนถึงขั้น 1–2 ด้านล่าง** (ผู้ใช้ยอมรับ R-25) ส่วน production ไม่กระทบเพราะ School Bot ยังไม่เปิด

**สภาพหลัง Rev 10 (แบบ exchange ตาม OQ-R10-1)**
- standalone: Desktop → `POST /api/service-school-bot/auth/login {orgId, username, password, channel:"desktop", deviceEntitlement, deviceId}`
- ผูก SB: Desktop → `POST /api/auth/login {user, password, schoolId}` ของ SB ตรง (IP จริง, ไม่ส่ง `imei`/`deviceEntitlement`) → `temporaryToken` → `POST /api/service-school-bot/auth/exchange {sbToken, orgId, channel:"desktop", deviceEntitlement, deviceId}`
- ทั้งสองทาง backend ตรวจ entitlement ใน process ก่อน (§3.9 ใช้ service เดียวกับที่ `LicenseGrpcService.cs:63-69` เรียก) แล้วออก token ของ School Bot

ลำดับเปลี่ยนตามมติผู้ใช้ 2026-11-19 "อยากให้แยกเป็นเอกเทศกันเลย": ถอดออกจาก auth ของ SB **ก่อน** (เดิมวางเป็นขั้น 3 SL-P5-REV หลัง Desktop รุ่นใหม่)

| ขั้น | งาน | ขึ้นกับ | สถานะ / ผลต่อ Desktop |
|---|---|---|---|
| 0 | **SL-P0-03 (target gateway)** revert ผลของ `baeb3693` + `2910b33c`: `AuthService.cs`, `LoginRequest.cs`, `LoginRequestValidator.cs`, `ApplicationServiceExtensions.cs` กลับเป็นแบบ `baeb3693^` ทุกบรรทัด และลบ `DeviceEntitlementVerifier.cs`, `IDeviceEntitlementVerifier.cs`, `DeviceEntitlementVerifierTests.cs` · คง `License.proto` RPC `VerifyDeviceEntitlement`, `LicenseGrpcRepository`, `ILicenseGrpcRepository` ใน School Bot slice | - | **`done-local`** `f057dc07` (ยังไม่ push, รอ Developer เปิด PR เข้า `release/development` R-30) · Desktop login ใน dev ใช้ไม่ได้ (R-25) |
| 1 | P3: `SchoolBotAuth.Login` (standalone) และ `Exchange` รองรับ `channel=desktop` และตรวจ entitlement ใน backend · วิธีตรวจ `temporaryToken` จาก SL-P3-SURVEY (R-32) | P1-04 (`org_id` ใน entitlement), P2 people, SL-P3-SURVEY | ยังไม่เริ่ม |
| 2 | P5: Desktop รุ่นใหม่ส่ง `orgId` จาก entitlement, แยกทางตามโหมด (login ของ School Bot หรือ login ของ SB ตามด้วย exchange), ใช้ access/refresh ของ School Bot แทน `gatewayClaims` (✔ `DESK/gatewaysession.go:13-47` ตรวจ `PostalCode`/`AccessLevel`) | ขั้น 1 | Desktop login ได้อีกครั้งหลังอัปเดต (build เดียวกัน AD-48) |
| 3 | ทบทวนว่า client RPC `VerifyDeviceEntitlement` ใน School Bot slice ของ gateway ยังมีผู้เรียกหรือไม่ ถ้าไม่มีให้ลบฝั่ง gateway + backend (sync proto จาก backend ห้ามแก้ proto มือที่ gateway) | ขั้น 2 | - |

- **acceptance ของ SL-P0-03 (ตามที่ coordinator ตรวจ)**:
  - `git diff baeb3693^ HEAD` ของ 4 ไฟล์ auth ว่าง
  - build ผ่าน 0 error
  - test School Bot + auth ที่ไม่ใช้ Docker ผ่าน 250/252 อีก 2 ข้อของ `ControllerAuthorizationCoverageTests` (`NewControllers_MustCheckMenuPermission`, `Baselines_OnlyShrink`) ล้มอยู่แล้วบน HEAD ก่อนแก้
  - **ยังไม่ได้รัน** `WebLoginTests`/`WebTwoFactorTests` (Docker ปิด) ควรรันก่อน PR merge
  - ทำโดย Claude Code ไม่ผ่าน verifier ของ BAAN
- **ก่อน promote `release/development` ขึ้น production**: PR ของ `f057dc07` ต้อง merge แล้ว เพราะ `baeb3693`/`2910b33c` อยู่ใน `release/development` แต่ไม่อยู่ใน `release/production` (R-30)

### 3.13 (Rev 10) เกณฑ์ตรวจรับเพิ่ม (AC-R10)

| AC | เกณฑ์ |
|---|---|
| AC-R10-1 | ทุก PR ของทุก target ไม่มีไฟล์ในรายการห้ามของ AD-59 (ยกเว้น SL-P0-03 ที่ diff ตรงกับการ revert ไปเป็น `baeb3693^`) — ตรวจด้วยสคริปต์ diff ใน CI หรือ checklist ของ `check` |
| AC-R10-2 | regression `/api/auth/login` (mobile + IMEI) และ `/api/auth/web/login` (+2FA ถ้าเปิด) ของ SB ผ่านเหมือนก่อนเริ่ม Rev 10 |
| AC-R10-3 | gateway start ได้และ `/health/ready` ผ่านเมื่อไม่มี public key ของ `SchoolBotIdp` โดย route School Bot ถูกปฏิเสธ (401/503) และ route SB ปกติ (ไม่มี service key ให้ทดสอบแล้วตาม AD-62) |
| AC-R10-4 | login ของ standalone และ exchange ขององค์กรผูก SB (web, desktop) กับ TAdmin (admin) สำเร็จด้วย token ของ School Bot โดยมี `SchoolBotLoginEvent` 1 แถวต่อครั้ง ส่วนผลไม่สำเร็จทุกชนิดตาม §3.9 มี audit พร้อมเหตุผลจริง |
| AC-R10-5 | ค้น log/trace ของ gateway, backend, BFF และ Desktop ระหว่าง test แล้วไม่พบรหัสผ่าน, token ของ SB (รวม `temporaryToken`/staff accessToken), `trustedDeviceToken` หรือ OTP · DB มีแค่ `SourceTokenHash` |
| AC-R10-6 | ส่ง `x-school-id`, JWT ของ SB หรือ staff Bearer เข้า route School Bot (รวม `admin/*`) แล้วถูกปฏิเสธทั้งหมด · ส่ง orgId ขององค์กรผูก SB ไปที่ `auth/login` แล้วได้ `USE_SCHOOLBRIGHT_LOGIN` |
| AC-R10-7 | SB ล่มหรือ timeout: exchange ได้ 503 `SB_AUTH_UNAVAILABLE` เฉพาะองค์กรผูก SB/TAdmin, standalone login ได้ และ **session ที่ออกไปแล้ว refresh ได้จนครบ absolute 12 ชม.** (refresh ไม่เรียก SB) |
| AC-R10-8 | Desktop login ขององค์กรผูก SB แล้ว IP ที่ SB บันทึกใน `TB_LoginAttempts` เป็น IP ของเครื่องจริง · เว็บ/Admin: token ของ SB ไม่ปรากฏใน response ที่ส่งถึง browser และ cookie (ตรวจด้วย Playwright/HAR) ส่วน IP ที่ SB เห็นเป็นของ BFF ตาม OQ-R10-7 = ก (R-33) |
| AC-R10-10 | exchange: token ขององค์กร B ที่แลกในชื่อองค์กร A ได้ `ORG_MISMATCH` · แลก token เดิมครั้งที่สองได้ `SB_TOKEN_REUSED` (รวม 2 คำขอพร้อมกันที่ต้องสำเร็จแค่ 1) · token หมดอายุหรือปลอมได้ `SB_TOKEN_EXPIRED`/`SB_TOKEN_INVALID` · desktop ที่ไม่มี entitlement ได้ `DEVICE_NOT_ENTITLED` · ทุกกรณีมี audit |
| AC-R10-11 | backend ตรวจ access token ซ้ำ: เรียก backend ตรง (หรือผ่าน gateway) ด้วย identity header ที่ไม่ตรง claim, token ปลอม หรือไม่มี token แล้วได้ `Unauthenticated` (OQ-R10-6) |
| AC-R10-9 | **งานตรวจ (ไม่ใช่ใบงานโค้ด) ต่อ env** ให้บันทึกผลทุกข้อ: (1) CNI บังคับ `NetworkPolicy` จริง (2) pod ทดสอบใน namespace อื่นที่ไม่มี label gateway เรียก `service-school-bot:8080` ไม่ได้ ส่วนจาก pod gateway เรียกได้ (3) รายชื่อ pod ที่มี `app.kubernetes.io/component: gateway` ทุก namespace (dev) และผู้มีสิทธิ์สร้าง pod หรือตั้ง label นี้ (4) overlay prod ใช้รูป base ไม่ใช่ patch ของ dev (5) gateway ทิ้ง header `x-*` ที่ client ส่งมาเองก่อนเติมค่าของตัวเอง (R-27..R-29) |

## Changelog

- 2026-11-19 arch: บันทึกการอนุมัติ Rev 10 (ผู้ใช้: "อนุมัติ Rev 10") · ป้าย §3.9–3.13 เปลี่ยนจาก Proposed เป็น Accepted · §3.7 (บางส่วน) และ §3.8 (ทั้งตาราง Rev 9) ทำเครื่องหมาย SUPERSEDED
- 2026-11-19 arch: OQ-R10-7 = (ก) โดย §3.9 ระบุว่า login ของ SB สำหรับเว็บและ admin ทำจาก BFF ฝั่ง server, token ของ SB ไม่ถึง browser, ไม่แก้ CORS และ Desktop เรียก SB ตรง · AC-R10-8 เพิ่มการตรวจว่า token ของ SB ไม่ถึง browser
- 2026-11-19 arch: ปิด OQ ตามมติผู้ใช้
  - §3.9 เปลี่ยนเป็นแบบ "FE แยกทาง + แลก token" (OQ-R10-1)
    - เพิ่ม flow ฝั่ง FE และ route `auth/exchange`
    - ตัด route `auth/sb/*` และ `auth/admin/login`
    - เพิ่มลำดับ Exchange (ผูกองค์กร, ใช้ครั้งเดียว, หมดอายุ, freshness)
    - backend ตรวจ access token ซ้ำ (OQ-R10-6)
    - Refresh: absolute 12 ชม. ไม่เรียก SB และตรวจ active แบบ best-effort (OQ-R10-5)
    - `admin/*` ไม่มีข้อยกเว้น (OQ-R10-3)
  - §3.10 เปลี่ยนเป็นข้อมูลที่ต้องได้จากการตรวจ token และการ map (web, desktop, admin)
  - §3.11 แทน `SchoolBrightCredentialClient` ด้วย `SchoolBrightTokenVerifier` + งานสำรวจ SL-P3-SURVEY
  - §3.12 flow ของ Desktop แบบ exchange และแก้หัวตารางที่ซ้ำ
  - §3.13 แก้ AC-R10-4..8 และเพิ่ม AC-R10-10/11
- 2026-11-19 arch: §3.12 บันทึกว่าการถอดออกจาก auth ของ SB ทำแล้วเป็น SL-P0-03 (`f057dc07`, `done-local`, รอ push + PR) แทน SL-P5-REV โดยเรียงขั้นใหม่ 0–3, ระบุสถานะปัจจุบันว่า Desktop login ใน dev ใช้ไม่ได้จนถึง P3+P5, ใส่หลักฐาน acceptance และเงื่อนไขก่อน promote (R-30) · AC-R10-1 อ้าง SL-P0-03
- 2026-11-19 arch: sync กับหน้าหลัก (ร่าง Rev 10 ฉบับปรับ) ดังนี้
  - §3.8 เพิ่มฉบับ Rev 10 (AD-62: ยกเลิก service key, ใช้ NetworkPolicy + `x-caller`) แทนแถว Rev 10 เดิมที่อ้าง AD-61 และข้อยกเว้น `DeviceEntitlementVerifier`
  - §3.9 metadata ใช้ `x-caller` แทน `x-sb-service-key`
  - §3.12 ช่วงรอยต่อ: Desktop ใช้ได้ตามเดิมเพราะไม่มี key
  - §3.13 แก้ AC-R10-3 และเพิ่ม AC-R10-9 (งานตรวจ NetworkPolicy)
  - ส่วน Rev 9 (§3.1–3.8 ตารางเดิม) ไม่แก้
- 2026-11-19 arch: เพิ่ม §3.9–3.13 (ร่าง Rev 10 Proposed) และหมายเหตุใน §3.7/§3.8
