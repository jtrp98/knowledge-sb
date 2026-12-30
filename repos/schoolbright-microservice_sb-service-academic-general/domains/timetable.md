# Timetable & Individual Enrollment Section Settings (NEW_SB-223, 224, 226, 295)

commit: 5f8b9b5 (PR open #107, GW #694)

- `Timetable.proto` / `TimeTableDetailDto.cs` / `TimetableGrpcService.cs` — `TimeTableDetailResponse` includes `optional int32 n_term_sub_level2 = 17` (forwarded by `sb-api-gateway`) so FE can edit classroom-saved periods via `upsertByRoom`
- `TimetableRepository.cs` — `GetTimetableDetail` & `GetTimetableByTeacher` fall back to `TSchedule.sEmp` when active `TScheduleTeacher` rows are empty (matches legacy `dataJSONArray.ashx.cs`); `GetTimetableByTeacher` also includes classroom periods linked to the target plan
- `TimetableRepository.cs` — `ImportIndividualRegistrationTimetable` matches `sPlaneID` inside the target study plan (handles duplicate `CourseCode` across plans); `ImportTimetable` matches room plan first null-safely (`?? []`) and accepts TH/EN day names
- `PlanCourseRepository.cs` — `GetPlanCourseDdlByPlanIdAsync` populates `CourseCodeTH` and `CourseCodeEN`
- `PlanCourseSection.proto` / `PlanCourseSectionGrpcService.cs` / `PlanCourseSectionService.cs` / `PlanCourseSectionRepository.cs` — `DeletePlanCourseSectionSetting` RPC (GW: `DELETE /service-academic/plan-course-sections/{planCourseId}/setting?nTerm=...`) guards `IsLocked == true` and soft-deletes setting, section, period, allowed room, and linked schedules in one `SaveChangesAsync()`
