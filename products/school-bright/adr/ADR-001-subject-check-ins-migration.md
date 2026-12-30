# ADR-001: ย้ายระบบเช็กชื่อรายวิชา (Subject Check-Ins) จาก sb-web-system สู่ sb-service-student-affiar + Gateway SSE

- **Status:** Accepted
- **Date:** 2026-11-26
- **Context:** ระบบเดิม `sb-web-system` กำลังจะถูกปิดใช้งาน ปัจจุบันหน้า `/pages/student-affair/subject-check-ins` ใน `sb-tech-upgrade-web-system` ยังเรียกใช้ `AttendanceController.cs` (`/api/Attendance/AttendancePlanCourseSectionPeriod`, `/api/Attendance/UpdateScanStatus`) และ SignalR 2.x (`AttendanceHub.cs`) ผ่าน proxy `/api/attendance/*` อยู่เพียงส่วนเดียวของงานกิจการนักเรียน

## Options Considered

1. **Service Placement:**
   - **Option A (Chosen):** ไว้ที่ **`sb-service-student-affiar`** และอ่าน `TPlanCourseSection`, `TPlanCourseSectionPeriod`, `TPlanCourseSectionEnrollment`, `TPlanCourseTeacher` แบบ **read-only** จาก `JabjaiSchoolSingleDB` (แนวทางเดียวกับ `TSchedule`/`TUser`/`TB_StudentViews` ตาม ADR-SA-03)
   - **Option B:** ไว้ที่ `sb-service-student-affiar` แต่เรียก gRPC ข้ามไป `sb-service-academic-general` เพื่อตรวจสอบ section/enrollment — เพิ่ม network hop และต้องเพิ่ม RPC ใหม่ใน `academic-general`
   - **Option C:** ไว้ที่ `sb-service-academic-general` — ไม่ได้ต่อ `AttendanceDB` (`TLogUserTimeScan`) และจะซ้ำซ้อนสิทธิ์เขียนกับ `student-affiar`

2. **Real-time Transport:**
   - **Option A (Chosen):** **Redis Pub/Sub + gRPC Server-Stream → Gateway SSE (`text/event-stream`)** ตามแพทเทิร์น `StudentCall` (ADR-GA-05) และ `fetch()` stream client ใน `sb-tech-upgrade-web-system`
   - **Option B:** ASP.NET Core SignalR Hub บน Gateway — ต้องดูแล SignalR backplane บน Gateway และคนละ protocol กับ SignalR 2.x เดิมอยู่ดี

## Decision & Rationale

- **Placement:** ใช้ `sb-service-student-affiar` (`SubjectCheckIn.proto` / `SubjectCheckInService`) + `sb-api-gateway` (`Controllers/StudentAffair/SubjectCheckIns/`)
- **Auth & Callers:** รองรับเฉพาะเว็บ `sb-tech-upgrade-web-system` ผ่าน Gateway `[Authorize]` (`JabjaiWebKey-<schoolId>-<userId>`) ไม่รองรับ `jabjaikey-*` เดิม และตรวจสิทธิ์ครูผู้สอนใน `sb-service-student-affiar` (`section.SEmp == employeeId || TPlanCourseTeachers`)
- **Locked Row (`bLockStatus == true`) [A1]:** คืน `FailedPrecondition` (`ATTENDANCE_ROW_LOCKED` → HTTP 409) และไม่เขียนทับใบลาอนุมัติแทนการข้ามเงียบๆ แบบ legacy
- **Activity Log `nMenu 133` [A2]:** Gateway `POST .../check-ins` บันทึก `TSystemlog` (`nMenu 133`) แบบ best-effort ให้อัตโนมัติหลังเช็กชื่อสำเร็จ และคง `/api/student-affair/subject-check-ins/activity` ไว้ชั่วคราว
- **Legacy Cleanup [A3]:** ลบ `/api/attendance/get`, `/api/attendance/scan-status` และ `src/lib/attendance-signalr.ts` ออกจาก `sb-tech-upgrade-web-system` ในรอบเดียวกัน

## Consequences & Cluster Prerequisites

- **Database GRANT:** DB user `svc_student_affair` ต้องได้รับสิทธิ์ `SELECT` บน `TPlanCourseSection`, `TPlanCourseSectionPeriod`, `TPlanCourseSectionEnrollment`, `TPlanCourseTeacher` ใน `JabjaiSchoolSingleDB`
- **Redis Secret:** `student-affair-secrets` ต้องมี `Redis__ConnectionString` เพื่อเปิดใช้งาน real-time SSE ข้าม pod (หากยังไม่ตั้งค่า: REST `GET`/`POST` ยังทำงานได้ปกติ, stream ตอบ `503 REALTIME_NOT_CONFIGURED`, `/health/deep` รายงาน `Degraded`)

## Rollback Plan

- API ใหม่อยู่ใต้ path `/api/student-affair/subject-check-ins/*` แยกจากระบบเดิมและไม่แก้ schema DB จึงสามารถ rollback เฉพาะฝั่ง `sb-tech-upgrade-web-system` กลับไปใช้ proxy เดิมได้โดยไม่กระทบ service อื่น
