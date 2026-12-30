# Timetable activity log (ACA-5626)
commit: c26497f
db: JabjaiMasterSingleDB / sb-service-logger · tables: `TSystemlog`, `TEmployees`, `Tbl_Setting` · keys: `nSchoolID`, `nYear`, `sTermID`, `nMenuID`

## Flows
- อ่านประวัติการใช้งาน — `AITimeTableBackend/Controllers/WebAPIController.ActivityLog.cs` (`GET School/{schoolid}/ActivityLog`) → `AITimeTableBackend/Logging/TimetableActivityLog.cs` (`ListEntityActivityAsync`, entity `academic_timetable`) → กรอง entity type ตามเมนู (`TimetableActivityCatalog.EntityTypesForMenu`) + คำค้นปี/เทอม (`(ปีการศึกษา N)` / `(ภาคเรียน M/N)`)
- เขียนประวัติการใช้งาน — `AITimeTableBackend/Logging/TimetableActivityLogFilter.cs` (global action filter หลัง `status == 1`) → รับ `TimetableActivityCatalog.EntriesItemKey` (0..N รายการ; 0 = ไม่ลงประวัติ) หรือ fallback ข้อความจาก `TimetableActivityCatalog.Describe` → `TimetableActivityLog.WriteAsync` (`LogSystemActivity`)
- บันทึกเงื่อนไขระบบ & คาบเรียนคู่/ชมรม — `AITimeTableBackend/Controllers/WebAPIController.cs` (`SetSetting`, `SetClassContinuity`) → `TimetableActivityCatalog.DescribeSetSetting` (คืนว่างเมื่อไม่มีฟิลด์เปลี่ยน + เทียบ JSON รายบุคคลตามความหมาย) / `DescribeClassContinuity` (เปลี่ยน `clubSchedule` → entity `setting`; เปลี่ยนคาบคู่/กลุ่มวิชา → `class_continuity`) + `KeepStoredClubSchedule` คงค่าคาบชมรมเดิมเมื่อ request ไม่ได้ส่งมา

## Rules & gotchas
- `Setting/Set` และ `ClassContinuity/Set` ที่ไม่มีค่าใดเปลี่ยนจะส่ง `EntriesItemKey` เป็น list ว่าง → `TimetableActivityLogFilter` ไม่เขียน log
- `ClassContinuity/Set` เมื่อ request ไม่มี `clubSchedule` จะคงค่าเดิมจากแถวเทอม (หรือแถวทั้งปี `sTermID == null` ถ้าแถวเทอมไม่มี blob) เพื่อไม่ให้บันทึกคาบคู่/กลุ่มวิชาไปรีเซ็ตคาบชมรมเงียบ ๆ
- เอกสารตัดสินใจ: `docs/decisions/usage-history-via-service-logger.md`
