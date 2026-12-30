# เทียบโอน (Grade transfer v.1)

commit: c7ad0b549

- `Pages/Grade/GradeTransfer.aspx` loads `scripts/GradeTransfer.js` (not `Setting/scripts/GradeTransfer.js`, which is old/unused).
- Term dropdown: `SubjectOnChange` ← `api/gradesetting/GetPlanCourseWithGradeTemplate` (`PlanRepository.GetPlanCourseDetails`, sets `IsPrimary`). "รายปี" (`M206508`, value `YEARLY`) shows for primary courses with >1 term.
- Save: `ScoreOnChange` → `api/AssessmentScore/UpdateStudentsGradeTransferDetails`; yearly → `saveYearlyGradeTransfer` (uses `api/Common/GetTermsBynYear`, saves every term).
- Single-row Delete / Restore (`ACA-5664`, separated from `AssessmentScore` regular score entry):
  - `scripts/GradeTransfer.js` calls `api/AssessmentScore/DeleteTransferStudentScore` and `api/AssessmentScore/RestoreTransferStudentScore` (NOT `DeleteStudentScore` / `RestoreDeletedStudentScore`, which belong to regular `AssessmentScore` pages).
  - Backend-only `GradeScoreMutationScope` (`Assessment = 0`, `TransferOnly = 1` in `SchoolBright.DTO/Parameters/CommonRequest.cs`) is passed from `IGradeService.DeleteTransferStudentScore` / `RestoreTransferStudentScore` (`GradeService.cs`) to `IGradeRepository` / `IGradeHistoryRepository` (`GradeRepository.cs`, `GradeHistoryRepository.cs`), enforcing `PGTGrade.nTermSubLevel2 IS NULL` for transfer rows across both `PGGradeDB` and `PGGradeDBHistory`.
  - Unit tests: `jabjaiuniversity/SchoolBright.Tests/Services/GradeDeleteSeparationTests.cs`.
- SuperAdmin-only Bulk Delete / Restore (`ACA-5579`): gated via `PGMasterDBEntities.TAdmins` (`w.id == userData.AdminID && w.id2 == userData.UserID`, default deny, `403 Forbidden` in API) on both `GradeTransfer.aspx.cs` and `AssessmentScoreController.cs`.
  - Endpoints: `POST api/AssessmentScore/GetTransferGradesForBulkAction`, `BulkDeleteGradeTransfer`, `BulkRestoreGradeTransfer` (1 room or current student × 1 transfer year; `PGTGrade.nTermSubLevel2 IS NULL` enforced at repository layer for both new and legacy delete APIs on `PGGradeDB` and `PGGradeDBHistory`).
  - Restore prevents duplicates by skipping active `(sID, sPlaneID, nTerm)` (including score-entry grades), picking only the latest deleted row, and syncing a deleted History row when the exact same `nGradeDetailId` is already active in Main.
  - Runtime gotcha (`ACA-5579` beta hotfix): `SchoolBright.DataAccess` compiles against Npgsql 4.1.3 while `FingerprintPayment` runs Npgsql 6.0.9 (`bindingRedirect`) — bulk SQL methods in `GradeRepository.cs` / `GradeHistoryRepository.cs` MUST invoke `((DbCommand)cmd).ExecuteReader()` (not 0-arg `NpgsqlCommand.ExecuteReader()`), use Primary (not ReadReplica) for bulk preview/restore to avoid replication lag, and pass `@updatedDate` as `NpgsqlDbType.Timestamp` (`DateTimeKind.Unspecified`).
  - Activity Log: `UserControls/logActivityDisplay.ascx` mounted on `GradeTransfer.aspx` with global `filter = { Menu: 109, keyGroup: [{ keyContain: ["เทียบโอนผลการเรียน"] }] }`, fed by `database.InsertAcademicLog(..., 109, action: 4/3, 1, schoolId)` (`TAcademicLog`) plus `TGradeAuditLog` (`Called`/`Completed` with PK lists, including partial Main PKs on History failure).
