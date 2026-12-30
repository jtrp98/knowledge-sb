# บันทึกคะแนนและย้ายห้องเรียน (Assessment Score & Room Move)

commit: c7ad0b549
db: PGGradeDB, PGGradeDBHistory, JabjaiSchoolSingleDB, JabjaiSchoolLogs · tables: PGTGrade, PGTGradeDetail, PGTAssessment, PGTGradeEdit, PGTGradeHistory, PGTGradeDetailHistory, TRoomChange, TGradeAuditLog, TAcademicLog · keys: nGradeId, nGradeDetailId, sID, sPlaneID, nTerm, nTermSubLevel2, SchoolID

## Flows
- หน้าบันทึกคะแนนหลัก — `jabjaiuniversity/FingerprintPayment/grade/GradeRoomList.aspx` → `jabjaiuniversity/FingerprintPayment/Pages/Grade/AssessmentScore.aspx` (`Scripts/AssessmentScore.js`, ใช้ `CacheManager` lock key `{nYear}_{nTerm}_{nTSubLevel}_{nTermSubLevel2}_{sPlaneId}`) → `api/AssessmentScore/GetStudentAssessmentScore` & `UpdateStudentAssessmentScore` (`jabjaiuniversity/FingerprintPayment/Controllers/AssessmentScoreController.cs`) → `jabjaiuniversity/SchoolBright.Business/Classes/GradeService.cs` → `jabjaiuniversity/SchoolBright.DataAccess/Repository/GradeRepository.cs` / `GradeHistoryRepository.cs`
- หน้าบันทึกคะแนนรุ่นใหม่ / รุ่นเก่า — `jabjaiuniversity/FingerprintPayment/Pages/Grade/AssessmentScoreNew.aspx` (`Scripts/AssessmentScoreNew.js`, ไม่มี `CacheManager` lock ใน `Page_Load`), `jabjaiuniversity/FingerprintPayment/Pages/Grade/AssessmentScoreOld.aspx`, `AssessmentScoreImport.aspx`, `grade/AssessmentScoreExport.aspx`, `grade/AssessmentScoreHistoryExport.aspx`
- Parallel API copies (ต้องเช็ก impact ทุกครั้งที่แก้ API): `jabjaiuniversity/SchoolBright.GradeAPI/Controllers/AssessmentScoreController.cs`, `jabjaiuniversity/JabJaiAPI/Controllers/Grade/AssessmentScoreController.cs`
- การย้ายคะแนนเมื่อนักเรียนย้ายห้อง — ถูกเรียกอัตโนมัติใน `GradeService.GetStudentAssessmentScore` (เมื่อ `SchoolId != 41`) → `GradeRepository.MoveGradeFromOldRoomToNewRoom` (Main) และ `GradeHistoryRepository.MoveGradeFromOldRoomToNewRoomHistory` (History) โดยอ้างอิง `TRoomChange` จาก `JabjaiSchoolSingleDB` (`RoomChangeRepository.cs`)
- อ่านคะแนน/Assessment ผ่าน PostgreSQL functions — `GetAssessmentDetails_V2` เรียก `getassessmentdetails_v2(...)` + `FilterToCanonicalGradeAssessments`, และ `GetAssessmentScore` เรียก `public."get_student_assessmentscore_json_v5"(...)`

## Rules & gotchas
- **Asymmetry ของการย้ายคะแนนข้ามห้อง (`MoveGradeFromOldRoomToNewRoom` vs History):**
  - Main (`GradeRepository.MoveGradeFromOldRoomToNewRoom`) **ไม่กรอง `!c.cDel`** บน `TRoomChanges` และจับคู่ห้องเก่าด้วย `g.nTermSubLevel2 != null && g.nTermSubLevel2 != request.nTermSubLevel2` (วิชา/เทอมเดียวกัน)
  - History (`GradeHistoryRepository.MoveGradeFromOldRoomToNewRoomHistory`) **กรอง `!c.cDel`** บน `TRoomChanges` และจับคู่ `roomChangedStudents.Any(a => a.Level2Old == g.nTermSubLevel2 && a.sID == s.sID)`
  - ทั้งคู่ **ย้ายแถว `PGTGradeDetail` / `PGTGradeDetailHistory` แบบ in-place** (`oldRoomGradeDetail.nGradeId = request.nGradeId`) และ remap `ScoreData` JSON (`AssessmentId`) ตาม `MaxScoreIdentifier.Replace("max", "score") == score.ScoreIdentifier` · หากห้องปลายทางมีแถวว่าง (`ScoreData` ว่าง + `getSpecial == "-1"`) โค้ดตั้ง `cDel = true` ถูก comment ไว้ (set `null` แค่ใน memory) และสั่ง `Thread.Sleep(5000)` เพื่อรอ read-replica sync
- **Main vs History Routing & Dual-DB Writes:**
  - แม้เป็นปีการศึกษาปัจจุบัน แต่ถ้าเทอมจบแล้ว (`dEnd < DateTime.Now`) และมีข้อมูลใน History (`GetGradeDetailHistoryCount > 0`) ระบบจะสลับไปอ่าน/เขียน `PGGradeDBHistory`
  - `GradeRepository.MoveGradeDataToHistoryByNGradeId` คัดลอก `PGTGrade`, `PGTAssessment`, `PGTGradeDetail`, `PGTGradeEdit` ไป `PGGradeDBHistory` แล้วตั้ง `cDel = true` บน Main `PGTGradeDetail` (แต่คง `PGTGrade` / `PGTAssessment` ไว้ใน Main)
  - `GradeHistoryRepository.AddOrUpdateTGradeDetailsHistory` เมื่อยังไม่มีแถว active ใน History จะเปิด transaction 2 DB พร้อมกัน: insert Main `PGTGradeDetail` ก่อนเพื่อสร้าง `nGradeDetailId`, insert `PGTGradeDetailHistory` ด้วย ID เดียวกัน, แล้วตั้ง Main `cDel = true`
- **Read Replica vs Primary:** เมธอดอ่านจำนวนมาก (`GetGradeInfo`, `GetStudentGradeInfo`, `GetGradeLog`) วิ่งผ่าน Read Replica (`PGGradeDBReadReplicaEntities` / `PGGradeDBReadReplicaHistoryContainer`, port 5432) ส่วนเมธอดเขียนใช้ Primary (port 9499) — ระวัง replication lag หลังเขียน/ย้ายห้อง
- **Soft Delete (`cDel`):** `PGTGradeDetail.cDel` และ `PGTGradeDetailHistory.cDel` เป็น `bool` non-null (`false` = active, `true` = ลบแล้วหรือย้ายไป History) · การลบคะแนนจะเรียก `DeactivateStaleGradeEdits` / `DeactivateStaleGradeEditsHistory` ด้วย
- **Concurrency & Recompute (ACA-5604):** `GradeDetailLockManager` ล็อกใน process ด้วย `AddGrade_{SchoolId}_{nTerm}_{room}_{sPlaneId}` และ `{nGradeId}_{sID}` · `GradeRepository.AddOrUpdateTGradeDetails` เรียก `ApplyTotalsFromScoreData` + `ApplyDerivedScoresForStaleTotals` เพื่อกัน 2 แท็บทับกัน (หมายเหตุ: `GradeHistoryRepository.AddOrUpdateTGradeDetailsHistory` ไม่ได้เรียก `ApplyTotalsFromScoreData`)
- **Grade Transfer vs AssessmentScore Delete/Restore Separation (`ACA-5664`, `nTermSubLevel2 IS NULL`):**
  - คะแนนเทียบโอนเก็บ `nTermSubLevel2 = NULL` ใน `PGTGrade` (`GetStudentGradeInfo` รวม `NULL` เสมอ ส่วน `CheckStudentGradeExistByTerm` กรอง `IS NOT NULL`)
  - เส้นทางลบ/กู้คืนคะแนนถูกแยกด้วย backend-only enum `GradeScoreMutationScope` (`SchoolBright.DTO/Parameters/CommonRequest.cs`):
    - หน้าบันทึกคะแนนปกติ (`AssessmentScore.js` / `AssessmentScoreNew.js`) ใช้ `DeleteStudentScore` / `RestoreDeletedStudentScore` → `GradeScoreMutationScope.Assessment`
    - หน้าเทียบโอน (`GradeTransfer.aspx` / `scripts/GradeTransfer.js`) ใช้ `DeleteTransferStudentScore` / `RestoreTransferStudentScore` → `GradeScoreMutationScope.TransferOnly` ซึ่งบังคับ `PGTGrade.nTermSubLevel2 IS NULL` ทั้งใน `GradeRepository` และ `GradeHistoryRepository` (ห้ามใช้ `DeleteStudentScore` ร่วมกันเพราะจะกระทบแถวคะแนนปกติ)
    - Unit tests: `jabjaiuniversity/SchoolBright.Tests/Services/GradeDeleteSeparationTests.cs`

## Diagnostic SQL starters
- ตรวจคะแนนใน Main (`PGGradeDB`): `SELECT g."nGradeId", g."nTerm", g."nTermSubLevel2", g."sPlaneID", gd."nGradeDetailId", gd."sID", gd."cDel", gd."CreatedDate", gd."UpdatedDate", gd."ScoreData" FROM public."PGTGrade" g JOIN public."PGTGradeDetail" gd ON gd."nGradeId" = g."nGradeId" AND gd."SchoolID" = g."SchoolID" WHERE g."SchoolID" = <schoolId> AND g."nTerm" = '<nTerm>' AND g."sPlaneID" = <sPlaneId> AND gd."sID" = <sID>;`
- ตรวจคะแนนใน History (`PGGradeDBHistory`): `SELECT g."nGradeId", g."nTerm", g."nTermSubLevel2", g."sPlaneID", gd."nGradeDetailId", gd."sID", gd."cDel", gd."CreatedDate", gd."UpdatedDate", gd."ScoreData" FROM public."PGTGradeHistory" g JOIN public."PGTGradeDetailHistory" gd ON gd."nGradeId" = g."nGradeId" AND gd."SchoolID" = g."SchoolID" WHERE g."SchoolID" = <schoolId> AND g."nTerm" = '<nTerm>' AND g."sPlaneID" = <sPlaneId> AND gd."sID" = <sID>;`
- ตรวจประวัติย้ายห้อง (`JabjaiSchoolSingleDB`): `SELECT * FROM public."TRoomChange" WHERE "SchoolID" = <schoolId> AND "sID" = <sID> ORDER BY "CreatedDate" DESC;`
