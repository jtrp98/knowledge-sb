# หลักฐานสำรวจ Standalone Login และองค์กร

> หลักฐานโค้ดสำรวจแบบ read-only จาก `target/sb-web-school-robot` (branch dev/golf) และ `sb-api-gateway` (dev/golf/school-bot) เมื่อ 2026-11-18

ตัวย่อ path
- `FE` = `target/sb-web-school-robot/frontend`
- `BE` = `target/sb-web-school-robot/backend/src`
- `APP` = `target/sb-web-school-robot/app` (Desktop Go/Wails)
- `GW` = `target/schoolbright-microservice/sb-api-gateway/src`

## 1. สถานะ auth ปัจจุบัน (as-built)

### 1.1 สรุปสั้น
School Bot **ไม่มีบัญชีผู้ใช้ของตัวเองเลย** ตัวตนทุกอย่างมาจาก SchoolBright ผ่าน API Gateway ส่วน backend ไม่ตรวจ JWT เอง เชื่อ identity headers ที่ gateway ใส่มา

| ช่องทาง | ผู้ใช้ | วิธี login | หลักฐาน |
|---|---|---|---|
| Teacher Web (`school_web`) | ครู / admin โรงเรียน | เลือกโรงเรียน + username/password → BFF → `POST GW /api/auth/web/login` ตรวจกับ master DB `Tusers` (`CType='1'`, `NCompany=schoolId`) → เก็บ JWT ใน cookie `sb_auth` (30 วัน) | `FE/features/auth/components/LoginForm.tsx:59-86`, `FE/app/api/auth/web/login/route.ts:22-64`, `GW/.../WebLoginService.cs:55-58` |
| Desktop (`desktop`) | นักเรียน (และพนักงาน) | ต้องมี license + device entitlement ก่อน → `POST GW /api/auth/login` (`user, password, schoolId จาก license, imei, deviceEntitlement`) → token อยู่ใน memory | `APP/desktopservice.go:317-380`, `GW/.../AuthService.cs:102-210` |
| Admin Console (`staff_admin`) | เจ้าหน้าที่กลาง TAdmin | `POST GW /api/auth/web/staff/login` → cookie `sb_admin_auth` (HMAC, ≤1 วัน) | `FE/lib/server/staff-login-gateway.ts:24-140`, `FE/lib/auth-admin.ts:35-70` |
| sb-web-helper | back-office | NextAuth ของ helper เอง + ES256 staff assertion ส่งไป gateway | `sb-web-helper/src/auth.ts:226-348`, `GW/.../SchoolBotStaffAssertionValidator.cs:12-50` |

### 1.2 Claims → headers → principal
- Gateway ออก token: web token (`user_id, NCompany, IsAdmin, user_type…`, HS256, 12 ชม.) `GW/.../LegacyWebTokenFactory.cs:15,49-66`; desktop token (`Sid, PostalCode=schoolId, AccessLevel`) `GW/.../JwtTokenService.cs:83-90`
- Gateway แปลง claims เป็น gRPC metadata `x-school-id, x-user-id, x-admin-id, x-is-admin, x-employee-id, x-user-type, x-device-entitlement` และ lookup `TUsers.CType` เพื่อรู้ว่าเป็นนักเรียน/พนักงาน `GW/ApiGateway.Application/.../SchoolBotHttpPipeline.cs:264-296`
- Backend อ่าน headers เป็น `GatewayIdentity(SchoolId, UserId, UserType, AdminId, IsSchoolAdmin, EmployeeId, DeviceEntitlement)` `BE/ServiceSchoolBot.API/GrpcServices/GatewayIdentity.cs:8-41`
- Backend ไม่มี `AddAuthentication/AddJwtBearer/[Authorize]` เชื่อ peer จาก header `x-caller: api-gateway` + NetworkPolicy `BE/.../ConfiguredGatewayPeerVerifier.cs:7-8`, `deploy/base/school-bot-grpc.yaml:185-200`
- `GatewayPrincipalResolver` ตรวจ: โรงเรียน active (`Tcompanies`), พนักงาน/นักเรียน active ใน school DB, โรงเรียนมี `SchoolBotLicense` active `BE/.../GatewayPrincipalResolver.cs:30-160`

### 1.3 จุดที่ผูกกับ SchoolBright (ต้องมีของแทนถ้า standalone)
| ข้อมูล | อ่านจาก SchoolBright | หลักฐาน |
|---|---|---|
| บัญชี/รหัสผ่าน | master DB `Tusers`, gateway | `GW/.../WebLoginService.cs:55-58` |
| โรงเรียน (tenant) | `Tcompanies` + claim `PostalCode/NCompany` | `BE/.../MasterAccountRepository.cs:28-60` |
| นักเรียน/พนักงาน active | school DB `Tusers`, `Temployees` | `BE/.../SchoolProfileRepository.cs` |
| ปีการศึกษา/เทอม | `Tterm`, `Tyear` | `BE/.../SchoolAssessmentAuthority.cs:154-169`, `LessonMissionClassroomAuthority.cs:94-106` |
| ห้อง/ระดับชั้น | `TtermSubLevel2`, `TsubLevel` | `SchoolAssessmentAuthority.cs:171-182,317-321` |
| รายชื่อนักเรียนในห้อง | `TstudentClassroomHistory`, `TplanCourseStudent` | `SchoolAssessmentAuthority.cs:35-59` |
| ครูประจำชั้น/ครูประจำวิชา | `TclassMember`, `TplanCourseTeacher` | `SchoolAssessmentAuthority.cs:103-136` |
| วิชา | `TplanCourse`, `TplanCourseTerm`, `TplanTermSubLevel2`, `Tplane` | `TeacherRunService.cs:34-79` |
| สมุดคะแนน (ส่งคะแนน) | PGGradeDB `Pgtgrade`, `Pgtassessment` | `BE/.../PostgresGradeDestination.cs:28-148` |
| License | **ของ School Bot เอง** (`SchoolBotLicense`, ผูก `SchoolId` ของ SchoolBright) | `BE/.../Entities/SchoolBotDb/SchoolBotLicense.cs` |

ตารางที่มีอยู่แล้วแต่ยังไม่ได้ใช้ในเส้นทาง auth: `SchoolBotSession` (`AccountId/ProfileKind/ProfileId`), `SchoolBotStaffRole` — อาจเป็นฐานของ standalone identity ได้ (ให้ arch ประเมิน)

### 1.4 ข้อสังเกตที่กระทบงานนี้ (ส่งต่อ arch/check ไม่ใช่ requirement)
1. `FE/middleware.ts:14-33` ไม่ตรวจลายเซ็น JWT ตรวจแค่ `exp`
2. shared-password login (`Teacher`/`SB2026`) และ fallback เมื่อ gateway ล่ม ยังเปิดทุก environment `FE/app/api/login/route.ts:4-30`, `FE/app/api/auth/web/login/route.ts:79-103`, secret ค่าเริ่ม hard-code `FE/lib/auth.ts:9`
3. ไม่มี token refresh: cookie 30 วัน แต่ token 12 ชม.
4. BFF ไม่รองรับขั้น 2FA/ตั้งรหัสครั้งแรกที่ gateway ส่งกลับ
5. flag admin โรงเรียนเป็น false เสมอ (`WebLoginService.cs:281`, `SchoolProfileRepository.cs:78-83`)
6. `SchoolBotSliceGate` ปิด route School Bot บน gateway ใน Production (`GW/ApiGateway.API/SchoolBot/SchoolBotRegistration.cs:34-37`)
7. TAdmin ทุกคนได้ role `content_author/content_approver/license_admin` ครบ (`GatewayPrincipalResolver.cs:79-81`)

## 2. Inventory ฟีเจอร์ × การพึ่ง SchoolBright

สัญลักษณ์: **สูง** = ใช้ไม่ได้เลยถ้าไม่มีข้อมูล SchoolBright · **กลาง** = ใช้ตัวตน/tenant/license · **ไม่มี** = local ล้วน

### 2.1 นักเรียน (Desktop)
| ฟีเจอร์ | พึ่ง SchoolBright | ข้อมูลที่ใช้ | standalone ต้องมีอะไรแทน |
|---|---|---|---|
| Block Lab (Blockly, ส่งขึ้นบอร์ด, serial) | ไม่มี | - | - |
| Arm Lab (ควบคุมแขนกล, pose, group) | ไม่มี | - | - |
| Code Lab (DSL + Phaser) | ไม่มี | - | - |
| บันทึกงาน local (1 slot/โหมด) | ไม่มี | - | - |
| เปิดใช้ License / device binding | กลาง | `SchoolId` ใน license | license ผูก "องค์กร standalone" แทนโรงเรียน |
| Login Desktop | สูง | `Tusers`, schoolId จาก license | บัญชี standalone + ผูก license/องค์กร |
| Lesson Missions: แผนที่ Level 1–6, ทำด่าน, ดาว, offline | สูง | เทอมปัจจุบัน `Tterm`, ห้อง `TstudentClassroomHistory`, `TtermSubLevel2` | เทอม/ช่วงเวลา, กลุ่มเรียน (ห้อง), สมาชิกกลุ่ม |
| สอบจับเวลา (attempt) — backend เสร็จ แต่ UI desktop ยังไม่ mount | สูง | CourseRun + roster SchoolBright | CourseRun ที่ผูกกลุ่มเรียน standalone |
| ส่งงานโปรเจกต์ + ตรวจอัตโนมัติ — ยังไม่มี UI ส่งจริง | สูง | CourseRun, roster | เช่นเดียวกัน |
| Cloud projects — backend มี, frontend ยังไม่เรียก | กลาง | owner = `TUser.sId`/`sEmp` | owner = user id ของ School Bot |

### 2.2 ครู (Teacher Web `/management`)
| ฟีเจอร์ | พึ่ง SchoolBright | ข้อมูลที่ใช้ | standalone ต้องมีอะไรแทน |
|---|---|---|---|
| Login + ค้นหาโรงเรียน | สูง | `Tusers`, `Tcompanies` | บัญชี + องค์กรของ School Bot |
| Teacher context (ปี/เทอม/ห้อง/วิชา) | สูง | `Tterm/Tyear`, `TtermSubLevel2/TsubLevel`, `TplanCourse*`, `TclassMember`, `TplanCourseTeacher` | ปี/เทอม (หรือรอบเรียน), ห้อง/กลุ่ม, (วิชา?) , การมอบหมายครู |
| เปิด/ปิดด่านรายห้อง × Level × เทอม | สูง | เทอมปัจจุบัน, ห้อง, ครูประจำชั้น/วิชา | กลุ่มเรียน + สิทธิ์ครูต่อกลุ่ม |
| ผลรายห้อง (ดาว, attempt, รีวิวงานแล็บ) | สูง | roster `TstudentClassroomHistory` + `Tuser` (ชื่อ, เลขประจำตัว) | roster + โปรไฟล์นักเรียน |
| CourseRun (สร้าง/แก้/ยกเลิก, lifecycle) | สูง | ห้อง, ปี/เทอม, `PlanCourseIds` | กลุ่มเรียน + รอบเวลา; วิชาอาจไม่จำเป็น |
| Scoring policy / exam policy / retake | สูง (ผ่าน CourseRun) | roster | roster |
| Scoreboard / คะแนนรวม | สูง | roster + `TplanCourseStudent` | roster |
| ตรวจงานโปรเจกต์ (rubric) | สูง | roster | roster |
| เลื่อน Level ทั้งห้อง | สูง | เทอมถัดไป `Tterm`, roster | รอบเวลาถัดไป |
| Grade mapping + ส่งคะแนนเข้าสมุดคะแนน (ตอนนี้ fail-closed) | สูงมาก | PGGradeDB | **ไม่มีของแทนโดยธรรมชาติ** → export CSV/รายงาน? (OQ) |
| หน้าหลักสูตร/แผนการสอน/Foundation/Block tutorial/Install (static) | ไม่มี (ใช้แค่ cookie) | - | ต้องมี session ของ standalone |

### 2.3 Admin โรงเรียน
| ฟีเจอร์ | พึ่ง SchoolBright | หมายเหตุ |
|---|---|---|
| bypass สิทธิ์ CourseRun, เขียน grade mapping | สูง | flag `IsAdmin` จาก token ซึ่งปัจจุบันเป็น false เสมอ |
| จัดการครู/นักเรียน/ห้อง | **ไม่มีในระบบ** — ทำใน SchoolBright | standalone ต้องสร้างใหม่ทั้งหมด (ผู้ใช้, ห้อง/กลุ่ม, มอบหมายครู, นำเข้ารายชื่อ) |

### 2.4 เจ้าหน้าที่กลาง (TAdmin, Admin Console `/admin`)
| ฟีเจอร์ | พึ่ง SchoolBright | หมายเหตุ |
|---|---|---|
| Authoring หลักสูตร/บทเรียน/ภารกิจ/คลังข้อสอบ, publish 4-eyes, import | กลาง (บัญชี TAdmin) | เนื้อหาเป็น global อยู่แล้ว ใช้ร่วม standalone ได้ |
| License management (ค้นหาโรงเรียนจาก `Tcompanies`) | กลาง | ต้องเลือก "องค์กร standalone" ได้ด้วย |
| Release management | กลาง (บัญชี TAdmin) | ไม่กระทบ |

## 3. โมเดลหลักสูตรปัจจุบันเทียบไอเดียผู้ใช้

### 3.1 as-built
- `SchoolBotLevel` (global, `Ordinal`) ← `SchoolBotCurriculum.LevelId` ← `SchoolBotLesson` ← `SchoolBotActivity` / `SchoolBotMission` (ไม่มี FK จริง ทุกอย่างบังคับใน app) `BE/ServiceSchoolBot.Infrastructure/Common/Databases/SchoolBotDbContext.cs`
- เนื้อหาทั้งหมดเป็น **หลักสูตรกลาง** (`SchoolId IS NULL`) ไม่มีหลักสูตรของโรงเรียน `LessonMissionCatalog.cs:17,22,25`
- Lesson/Activity **ไม่มี level ของตัวเอง** รับผ่าน Curriculum; `RecommendedGrades` เป็น free-text ใช้กรองเท่านั้น
- Level 1–6 ถูกตีความเป็น ป.1–6 ใน Lesson Missions และ UI (`LessonMissionCatalog.cs:14-44`, `FE/features/management/components/classroom-access-panel.tsx:210`) แต่ไม่มีการผูกกับระดับชั้น SchoolBright (`NTsubLevel`) จริง
- Lesson Missions อนุญาต **published map ได้ 1 ชุดต่อ Level** (`LessonMissionCatalog.cs:67,82-83`)
- การมอบหมายมี 2 ทาง และ **รายห้องเท่านั้น ไม่มีรายคน**:
  - (A) `SchoolBotCourseRun` = หลักสูตร × ห้อง × ปี × เทอม × วิชา ครูเลือกหลักสูตรใดก็ได้ไม่จำกัด Level (`TeacherRunService.cs:34-79`)
  - (B) Lesson Missions: นักเรียนเห็นครบ 6 Level, ครูเปิด/ปิดได้ระดับ ห้อง × Level × เทอม × ด่าน (`SchoolBotLessonMissionAccessEvent`)
- รายคนมีแค่ `SchoolBotRetakeGrant` (สิทธิ์สอบซ่อม)

### 3.2 เทียบไอเดีย
| ไอเดียผู้ใช้ | มีแล้ว | ช่องว่าง |
|---|---|---|
| หลักสูตรกลางมีหลายระดับ | มี: Level + Curriculum global | ความหมาย Level (ความยาก vs ชั้นปี) ยังขัดกันระหว่างเอกสาร DB กับโค้ด |
| Lesson ผูกกับ Level | ทางอ้อมผ่าน Curriculum | ถ้าต้องการให้บทเรียนเดี่ยวผูก Level ได้หลายค่า หรือเลือกบทเรียนข้ามหลักสูตร ต้องเพิ่มโมเดล |
| User ผูกกับ Level (ระดับชั้นของนักเรียน) | **ไม่มี** — ใช้ห้อง SchoolBright และไม่ล็อก Level | ต้องมี "ระดับปัจจุบันของนักเรียน" สำหรับ standalone (และนิยามว่าใช้กับ SchoolBright ด้วยไหม) |
| ครูเลือกได้อิสระว่าจะให้นักเรียนคนนั้นเรียนอะไร | **ไม่มีรายคน** มีแค่รายห้อง | ต้องมีการมอบหมายระดับ นักเรียน/กลุ่ม × บทเรียน/ด่าน/หลักสูตร |

## 5. Knowledge gaps (ที่พบระหว่างสำรวจ)
- เอกสาร `products/school-bot/modules/school-bot-web` (R1–R8) อธิบายเว็บครูที่ไม่ตรงกับโค้ดจริง
- `KB/modules/quiz/build/contracts/course-run-selection-001.md` บอกว่า "admin เท่านั้น/ไม่มี write path" แต่โค้ดให้ครูที่ได้รับมอบหมายสร้าง CourseRun ได้
- `data-contract-rules-learning.md` บอก 1 run ต่อห้อง/ปี/เทอม แต่โค้ดบังคับต่อหลักสูตร
- ความหมาย `SchoolBotLevel` (เอกสาร DB: ไม่ใช่ชั้นปี / โค้ดและ UI: Level N = ป.N) — ผู้ใช้ตัดสินแล้วว่า Level = ชั้นปี (D5) เอกสาร DB ต้องแก้ตาม (งาน arch)
- `SchoolBotSession`, `SchoolBotStaffRole` มีตารางแต่ไม่ถูกใช้ใน auth path

## 6. ผู้ตรวจต่อ
- arch: รูปแบบ identity (เก็บใน School Bot DB หรือ IdP แยก, ใช้ gateway เดิมออก token หรือไม่), `SchoolBotOrganization` (D1, D10) ซึ่งไม่ต้องมีแผน migrate (D19), ตารางผู้ใช้เดียว+enum (D11), โมเดลกลางของ Bridge และ mapping แทน `SchoolAssessmentAuthority`/`LessonMissionClassroomAuthority` รวมการเก็บคะแนน (D9, OQ-23)
- pm: ขนาดงาน (F3 จัดการผู้ใช้/กลุ่มเป็นงานใหญ่ที่สุด), ลำดับ phase
- check/security: ข้อสังเกต §1.4
