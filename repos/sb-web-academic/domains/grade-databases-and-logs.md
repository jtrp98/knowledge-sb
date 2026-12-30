# Catalog ฐานข้อมูลคะแนนและ Log (`sb-web-academic`)

commit: 38aee8450
db: PGGradeDB, PGGradeDBHistory, JabjaiSchoolSingleDB, JabjaiMasterSingleDB, JabjaiSchoolLogs · tables: PGTGrade, PGTGradeDetail, PGTGradeHistory, PGTGradeDetailHistory, PGTGradeAuditLog, PGTGradeAuditLog_History, TGradeAuditLog, TGradeDetailAuditLog, TAcademicLog, TAcademicLog_History, TSystemlog, TSystemLog_History_Backup, api_logs, TAPIRequestResponse, TB_Send_API_Log · keys: nGradeId, nGradeDetailId, GradeAuditLogId, AcademicLogID, SystemLogID, SchoolID, sID, sEmp

> ใช้เอกสารนี้เช็ก **DB Ownership + ชื่อตาราง + ชื่อคอลัมน์จริง** ก่อนเขียน Diagnostic SQL เสมอ (ห้ามเดาชื่อคอลัมน์บนตาราง `*_History` / `*_Backup` / `api_logs*`)

## Database Ownership Matrix

| Database (PostgreSQL) | DbContext / Config | Primary / Replica | ตารางสำคัญ |
|---|---|---|---|
| **`PGGradeDB`** | `PGGradeDBEntities` (`jabjaiuniversity/PostgreSQL/PostgreSQL/PGGradeDB.Context.cs`) | Primary `:9499` · ReadReplica `:5432` (`PGGradeDBReadReplicaEntities`) | `public."PGTGrade"`, `public."PGTGradeDetail"`, `public."PGTAssessment"`, `public."PGTGradeEdit"`, `public."PGTGradeAuditLog"` *(legacy/commented)*, `public."PGTGradeShareInfo"` |
| **`PGGradeDBHistory`** | `PGGradeDBHistoryContainer` (`jabjaiuniversity/PostgreSQL/PostgreSQL/PGGradeDBHistory.Context.cs`) | Primary `:9499` · ReadReplica `:5432` (`PGGradeDBReadReplicaHistoryContainer`) | `public."PGTGradeHistory"`, `public."PGTGradeDetailHistory"`, `public."PGTAssessmentHistory"`, `public."PGTGradeEditHistory"`, `public."PGTGradeAuditLog_History"` *(ไม่ใช่ `PGTGradeAuditLog`!)* |
| **`JabjaiSchoolSingleDB`** | `PGSchoolSingleDBEntities` (`jabjaiuniversity/PostgreSQL/PostgreSQL/SchoolDB/JabjaiSchoolSingleDB.cs`) | Primary `:9499` | `public."TRoomChange"`, `public."TB_StudentViews_Academic"`, `public."TPlanCourseStudents"`, `public."TEmployees"`, `public."TTitleList"`, `public."TTerm"` |
| **`JabjaiMasterSingleDB`** | `PGMasterDBEntities` (`jabjaiuniversity/PostgreSQL/PostgreSQL/MasterDB/JabjaiMasterSingleDBEntities.cs`) | Primary `:9499` | `public."TAdmins"`, `public."TCompany"` |
| **`JabjaiSchoolLogs`** | `JabjaiSchoolLogsContainer` (`jabjaiuniversity/PostgreSQLLogs/JabjaiSchoolLogs.Context.cs`) & `jabjaiuniversity/FingerprintPayment/NLog.config` | `:5432` | `public."TGradeAuditLog"`, `public."TGradeDetailAuditLog"`, `public."TAcademicLog"`, `public."TAcademicLog_History"`, `public."TSystemlog"`, `public."TSystemLog_History_Backup"` *(commented legacy)*, `api_logs`, `public."TAPIRequestResponse"`, `public."TB_Send_API_Log"` |

## Exact Table & Column Reference

### 1. Grade Core Tables (`PGGradeDB` / `PGGradeDBHistory`)
- **`public."PGTGrade"`** (`PGGradeDB`) / **`public."PGTGradeHistory"`** (`PGGradeDBHistory`)
  - PK: `"nGradeId"` (`int4`)
  - Scope/FK: `"SchoolID"` (`int4`), `"nTerm"` (`text`), `"sPlaneID"` (`int4?`), `"nTermSubLevel2"` (`int4?`, `NULL` = เทียบโอน), `"PlanId"` (`int4?`)
  - Timestamps/Audit: `"dAdd"`, `"dUpdate"`, `"nUserAdd"`, `"nUserUpdate"`, `"CreatedDate"`, `"UpdatedDate"`, `"CreatedBy"`, `"UpdatedBy"`
  - Soft delete: `"cDel"` (`bool`, non-null)
- **`public."PGTGradeDetail"`** (`PGGradeDB`) / **`public."PGTGradeDetailHistory"`** (`PGGradeDBHistory`)
  - PK: `"nGradeDetailId"` (`int4`)
  - Scope/FK: `"nGradeId"` (`int4`), `"sID"` (`int4`), `"SchoolID"` (`int4`), `"PlanId"` (`int4?`)
  - Timestamps/Audit: `"CreatedDate"`, `"UpdatedDate"`, `"CreatedBy"`, `"UpdatedBy"`
  - Soft delete: `"cDel"` (`bool`, non-null; `true` = ลบแล้ว หรือถูกย้ายไป History แล้ว)

### 2. Grade Audit Logs (ระวัง DB และชื่อตาราง!)
- **`public."TGradeAuditLog"`** — Owner: **`JabjaiSchoolLogs`** *(ตารางหลักที่ `AuditLogRepository.cs` เขียนจริงในปัจจุบัน!)*
  - Composite PK: `("GradeAuditLogId", "SchoolId")`
  - Columns: `"GradeAuditLogId"` (`int8`), `"MethodName"`, `"Parameter"`, `"Application"`, `"Logdate"` (`timestamp`), `"SchoolId"` (`int4`), `"sEmp"` (`int4?`)
- **`public."TGradeDetailAuditLog"`** — Owner: **`JabjaiSchoolLogs`** *(fallback raw SQL ใน catch block ของ `AuditLogRepository.CreateGradeAuditLog`)*
  - Columns: `"Application"`, `"MethodName"`, `"Parameter"`, `"Logdate"`, `"SchoolId"`, `"sEmp"`
- **`public."PGTGradeAuditLog"`** (`PGGradeDB`) และ **`public."PGTGradeAuditLog_History"`** (`PGGradeDBHistory`)
  - PK: `"GradeAuditLogId"` (`int8`) · Columns เหมือน `TGradeAuditLog` (`"Logdate"`, `"SchoolId"`, `"MethodName"`, `"Parameter"`, `"Application"`, `"sEmp"`)
  - **Gotcha:** ใน `PGGradeDBHistory` ตารางชื่อ `PGTGradeAuditLog_History` (ไม่มี `PGTGradeAuditLog`) และในโค้ดปัจจุบัน `AuditLogRepository` comment การเขียนลง `PGTGradeAuditLog` ออกแล้วเปลี่ยนไปลง `JabjaiSchoolLogs.TGradeAuditLog` แทน

### 3. Academic & System Activity Logs (`JabjaiSchoolLogs`)
- **`public."TAcademicLog"`** & **`public."TAcademicLog_History"`** (`ServiceHelper.GetGradeLog` อ่านทั้ง 2 ตาราง; flush ผ่าน `Global.asax.cs`)
  - Composite PK: `("AcademicLogID", "sEmp", "dLog", "SchoolID")`
  - Key columns: `"AcademicLogID"`, `"sEmp"`, `"dLog"` (`timestamp`), `"sLog"` (`varchar`), `"nSession"`, `"nMenu"`, `"action"`, `"systemtype"`, `"ip"`, `"SchoolID"`, `"CreatedBy"`, `"UpdatedBy"`, `"CreatedDate"`, `"UpdatedDate"`, `"cDel"`
- **`public."TSystemlog"`** & **`public."TSystemLog_History_Backup"`**
  - Composite PK: `("SystemLogID", "sEmp", "dLog", "SchoolID")`
  - **Gotcha:** ไม่มีคอลัมน์ `"nLog"`! คอลัมน์ข้อความคือ `"sLog"`, คอลัมน์เวลาคือ `"dLog"`, PK คือ `"SystemLogID"` (และ `TSystemLog_History_Backup` เป็นตารางเก่าที่ถูก comment ออกใน `ServiceHelper.cs` — หากต้อง query ให้ตรวจ `information_schema.columns` ก่อนใน Batch 1)

### 4. API Request/Response Logs (`JabjaiSchoolLogs`)
- **`api_logs`** (lowercase unquoted; เขียนผ่าน NLog ใน `jabjaiuniversity/FingerprintPayment/NLog.config` จาก `RequestResponseLoggingHandler.cs` → `LogBuffer.cs`)
  - Columns: `path`, `requestbody`, `responsebody`, `exceptions`, `starttime`, `endtime`, `responsetime`, `sourceip`, `requestheader`, `applicationname` (ค่า `'Academic'`), `schoolid`
  - **Gotcha:** คอลัมน์เวลาคือ `starttime` / `endtime` (ไม่ใช่ `created_at`!) · สำหรับตาราง partition/แยกชื่ออย่าง `api_logs_academic` ที่ไม่ได้อ้างตรงในโค้ด `sb-web-academic` ให้ probe `information_schema.columns` ใน Batch 1 ก่อนเสมอ
- **`public."TAPIRequestResponse"`** — PK `"ID"`; cols `"MethodName"`, `"ExamID"`, `"SchoolID"`, `"StudentID"`, `"RequestData"`, `"ResponseData"`, `"Tstamp"`, `"ServerIP"`, `"Status"`
- **`public."TB_Send_API_Log"`** — PK `"GUID"`; cols `"ID"`, `"Api_Name"`, `"Info"`, `"Result"`, `"SchoolID"`, `"ResponseTime"`, `"Tstamp"`, `"CreatedDate"`

## Diagnostic SQL starters
- Probe schema ตาราง History/Backup/Partition ที่ยังไม่ยืนยันชื่อคอลัมน์ (ใส่รวมใน Batch 1 เสมอ):
  `SELECT table_name, column_name, data_type FROM information_schema.columns WHERE table_schema = 'public' AND table_name IN ('TSystemLog_History_Backup', 'api_logs', 'api_logs_academic') ORDER BY table_name, ordinal_position;`
- ตรวจ Grade Audit Log (`JabjaiSchoolLogs`):
  `SELECT "GradeAuditLogId", "Logdate", "MethodName", "sEmp", LEFT("Parameter", 400) AS param FROM public."TGradeAuditLog" WHERE "SchoolId" = <schoolId> AND "Logdate" BETWEEN '<from>' AND '<to>' ORDER BY "Logdate" DESC LIMIT 50;`
- ตรวจ Academic Activity Log (`JabjaiSchoolLogs`):
  `SELECT "AcademicLogID", "dLog", "sEmp", "nMenu", "action", "sLog" FROM public."TAcademicLog" WHERE "SchoolID" = <schoolId> AND "dLog" BETWEEN '<from>' AND '<to>' ORDER BY "dLog" DESC LIMIT 50;`
- ตรวจ API Log (`JabjaiSchoolLogs`):
  `SELECT starttime, endtime, path, schoolid, LEFT(requestbody, 400) AS req FROM api_logs WHERE schoolid = <schoolId> AND applicationname = 'Academic' AND starttime BETWEEN '<from>' AND '<to>' ORDER BY starttime DESC LIMIT 50;`
