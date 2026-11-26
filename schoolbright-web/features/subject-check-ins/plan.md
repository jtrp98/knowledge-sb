# Migration Plan: Subject Check-Ins (`AttendanceController` & `AttendanceHub`)

- **Feature:** `subject-check-ins`
- **ADR:** [ADR-001](../../decisions/ADR-001-subject-check-ins-migration.md)
- **Repos:** `sb-service-student-affiar` → `sb-api-gateway` → `sb-tech-upgrade-web-system`

## Contracts

1. `sb-service-student-affiar`: `SubjectCheckInService` (`ListPeriodCheckIns`, `RecordPeriodCheckIn`, `SubscribeCheckInEvents`)
2. `sb-api-gateway`:
   - `GET /api/student-affair/subject-check-ins/periods/{planCourseSectionPeriodId}/check-ins`
   - `POST /api/student-affair/subject-check-ins/periods/{planCourseSectionPeriodId}/check-ins` (รวม best-effort logger `nMenu 133`)
   - `GET /api/student-affair/subject-check-ins/periods/{planCourseSectionPeriodId}/stream` (SSE `ready`, `checked-in`, `heartbeat`, `error`)
3. `sb-tech-upgrade-web-system`:
   - ปรับ `subject-check-ins/_api/attendance-api.ts` และ `sheet/page.tsx` ใช้ `/api/gateway/student-affair/subject-check-ins/...` + `webSessionAuthHeaders()` + SSE (`check-in-stream-api.ts`)
   - ลบ `/api/attendance/get`, `/api/attendance/scan-status`, `src/lib/attendance-signalr.ts`

## Acceptance Criteria

- **AC-1:** `ListPeriodCheckIns` คืนเฉพาะนักเรียน `APPROVED` (`cDel != true`) ใน section ที่สแกนช่วง `[tStart, tEnd]` วันนี้ตามเวลาไทย (`schedule` ไม่มีเวลา → 400, ไม่พบ → 404)
- **AC-2:** `RecordPeriodCheckIn` ตรวจ section/period/enrollment/teacher/ช่วงเวลาคาบก่อนเขียน `TLogUserTimeScan` (`LogType="0"`, `DeviceType=5`, `SchoolId` จาก token; ต่างโรงเรียน/ไม่ได้สอน/ไม่ได้ลงทะเบียน → 403; นอกคาบ → 409)
- **AC-3:** แถว `bLockStatus == true` → 409 `ATTENDANCE_ROW_LOCKED`; `xmin` ชน → 409 `CONCURRENCY_CONFLICT`
- **AC-4:** บันทึกสำเร็จ → publish `SubjectCheckInEvent` ลง Redis Pub/Sub เฉพาะ `(schoolId, periodId)`; บันทึกล้ม → ไม่ publish; Redis ล้มตอน publish → ไม่ทำให้บันทึกหลักพัง
- **AC-5:** Stream ส่ง `ready`, `checked-in`, `heartbeat`, `error` เฉพาะ `(schoolId, periodId)`; Redis ไม่ตั้งค่า → 503 `REALTIME_NOT_CONFIGURED`
- **AC-6:** Gateway บังคับ `[Authorize]`, ใช้ actor/tenant จาก token, บันทึก `nMenu 133` best-effort
- **AC-7:** หน้า `subject-check-ins/sheet` ใช้ Gateway + SSE (reload ตอน `ready`, upsert ตอน `checked-in`), ลบ legacy proxy routes
- **AC-8:** Build + Unit/Integration/Platform tests + `gen_student_affair_gateway.py --check` + `baan --lint-knowledge` ผ่านทั้งหมด
