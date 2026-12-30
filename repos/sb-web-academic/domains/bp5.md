# แบบบันทึกผลการพัฒนาคุณภาพผู้เรียน (ปพ.5) / BP5
commit: 292ecd812
db: PGSchoolSingleDB, PGGradeDB · tables: PGTReportSettings, TEmpSigner, TEmployees, TTitleList, TSchedule, TTermTimeTable · keys: reportsettingid, nYear, ClassLevelId, sEmp, SignerID

## Flows
- ตั้งค่ารูปแบบ ปพ.5 — `jabjaiuniversity/FingerprintPayment/Setting/PW5Setting.aspx` → `/api/reportsettings/GetSignerByYear` (`ReportSettingController`) → `/api/reportsettings/AddOrUpdateReportSettings` → `jabjaiuniversity/FingerprintPayment/Helper/ReportSettingHelper.cs` → `PGGradeDB.PGTReportSettings.settings` (JSON; รวม `sign3titletop`, `sign4titletop`, `sign5titletop`)
- พิมพ์หน้าปก ปพ.5 — `jabjaiuniversity/FingerprintPayment/grade/GradeRoomList.aspx` (`/api/reportsettings/GetReportSettingById` แปลง key เป็น query string โดยตัด `_\d+` ท้าย key) → `jabjaiuniversity/FingerprintPayment/grade/BP5cover-print.aspx` → `BP5cover-print.aspx/GetSignerList` (`BP5cover-print.aspx.cs`) → `jabjaiuniversity/FingerprintPayment/Helper/ServiceHelper.cs` (`GetTeacherNameParts`)

## Rules & gotchas
- `BP5cover-print.aspx` มี 3 บล็อกหน้าปกหลักที่ active: `cover1` (`ddlcover=0,3,4`), `cover3` (`ddlcover=1`), `cover4` (`.book2`, `ddlcover=5,6`) · `cover3schoolheadsign` เป็น `<asp:Label>` (render เป็น `<span>`) จึงต้องอัปเดตด้วย `textContent` ไม่ใช่ `.value`
- `BP5cover-print.aspx.cs` `GetSignerList` ใช้ cache key `GetSignerList-PW5-v2-{sEntities}-{year}` (ต้อง bump เวอร์ชันทุกครั้งที่เปลี่ยน shape ของ object ที่ส่งคืน)
- `BP5cover-print-w.aspx` เป็นสำเนาเก่าที่ไม่ถูกเรียกใช้งาน และ `BP5coverallrooms-print.aspx` ไม่ได้เชื่อมกับ `PW5Setting` (`settingid`/`GetSignerList`)

## Diagnostic SQL starters
- ตรวจคำนำหน้าและชื่อผู้ลงนาม: `SELECT e."sEmp", e."sTitle", t."titleDescription", e."sName", e."sLastname" FROM "TEmployees" e LEFT JOIN "TTitleList" t ON t."SchoolID" = e."SchoolID" AND CAST(t."nTitleid" AS TEXT) = e."sTitle" WHERE e."SchoolID" = <schoolId> AND e."sEmp" IN (<empIds>);`
- ตรวจ JSON ตั้งค่า ปพ.5: `SELECT reportsettingid, schoolid, nyear, classlevelid, settingname, settings FROM pgtreportsettings WHERE reportsettingid = <settingId>;`
