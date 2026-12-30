# Timetable editor (ACA-5626)

commit: 2c859f780

- `src/app/api/activity-log/route.ts` — BFF for timetable usage history (proxy WebAPI ActivityLog)
- `src/app/[locale]/pages/academic/timetable/teaching-schedules/editor/_utils/hard-rules.ts` — validateHardRules (teacher double-booking, same-day subject, pins, unavailable periods, subject groups)
- `src/app/[locale]/pages/academic/timetable/class-periods/_components/system-templates.ts` + `_hooks/use-resolve-system-template.ts` — free system templates 1–3
- `src/app/[locale]/pages/academic/timetable/teaching-schedules/editor/_hooks/use-timetable-generation.ts` — solver ฝั่ง client: `buildGenerationBase` วางคาบที่ผูก (Link Subject) ก่อน แล้ว `runCpAttempt` จัดส่วนที่เหลือ; หยุดลองซ้ำเมื่อเหลือแค่ `PinnedSubjectMissing`; ใช้ `createSolverBudget` + `activeSubjectGroupCodes` และมี `reloadConflictData` โหลดคาบงดสอน/ตารางอื่นใหม่ก่อนจัด
- `src/app/[locale]/pages/academic/timetable/teaching-schedules/editor/_utils/solver-budget.ts` — เพดานตัดรอบ (ไม่คืบหน้า 5 วิ + ย้อน 200 ครั้ง), เพดานรวม 30 วิ, yield ทุก 100 ms และคำนวณ `%` ต่อเนื่องไม่ถอยหลัง
- `src/app/[locale]/pages/academic/timetable/teaching-schedules/editor/_utils/subject-constraints.ts` — `activeSubjectGroupCodes` + `canPlaceBySubjectGroup` ข้ามการตรวจกลุ่มวิชาทันทีเมื่อวิชาไม่อยู่ในกลุ่มที่ใช้งาน
- `src/app/[locale]/pages/academic/timetable/teaching-schedules/editor/_utils/generation-inputs.ts` + `_hooks/use-generation-inputs.ts` — ตัวโหลดข้อมูลล่าสุดแบบ all-or-nothing (settings, `buildTeacherMaps` ผ่าน `getEligibleClasses`, rooms, subject-rooms, link-subject-settings, academic room usage) ใช้ร่วมกันทั้งปุ่ม "ตรวจสอบข้อมูลใหม่" (`recheck`), ปุ่ม "จัดตารางสอนด้วย AI" (`prepareGeneration`) และ `use-schedule-summary.ts`
- `src/app/[locale]/pages/academic/timetable/teaching-schedules/editor/_utils/pin-teachers.ts` — `planPinTeachers` เลือกครูของคาบที่ผูกทั้งสัปดาห์ ใช้ร่วมกันโดย solver และ `generate-precheck.ts` (`PinnedTeacherShortage`)
- `src/components/shared/schoolbright/dual-list-panel.tsx` — ใช้ `min-w-min break-words` แทน `w-max min-w-full` เพื่อไม่ให้แถวข้อความยาว (เช่น รายชื่อห้องครูประจำชั้นข้อ 4) ดันคอลัมน์ปุ่ม "เพิ่ม" ออกนอกกรอบ
- กฎคาบที่ผูก: ครูคนเดียวหลายห้องพร้อมกันได้เฉพาะครู+วิชา+ห้องร่วมเดียวกัน (ตรงกับ `IsCombinedLesson` ใน `TimetableSlotValidator.cs` ของ API); ครูไม่พอ = เตือน จัดต่อ แต่บันทึกไม่ได้; API ไม่ตรวจครูซ้อนภายในตารางเดียวกันตอนบันทึก
- `src/app/[locale]/pages/academic/timetable/subject-conditions/[year]/page.tsx` + `_components/create-teaching-schedule/link-subject-detail-modal.tsx` — ผูกวิชากับคาบ และคำเตือนครูไม่พอ

## Schedules, Individual Enrollment & InputTime (NEW_SB-47, 48, 183, 211, 212, 223, 295)

commit: 8670e7827 (PR open #1477)

- `academic/timetable/schedules/schedule-copy-modal.tsx` — `mobileLayout="cards"` on confirm & `skipped-table` for 375–480px mobile view
- `academic/timetable/schedules/schedule-timetable-grid.tsx` — per-item `<button>` with `e.stopPropagation()` for overlapping periods (`NEW_SB-183`); day row headers use `t("days.${dayIndex}")` instead of `day?.dayNameTh` (`NEW_SB-212`); subject code/name follow `locale` (`NEW_SB-295`)
- `academic/timetable/schedules/page.tsx` — `INDIVIDUAL` mode exposes the 3rd classroom tab (`/schedules/classrooms`, PDF OCR import); `subjects/page.tsx` & `_utils/schedule-workbook.ts` follow `locale`
- `academic/timetable/schedules/schedule-result-card.tsx` + `schedule-upsert-modal.tsx` — classroom-saved periods editable/deletable via `upsertByRoom` using `nTermSubLevel2` (bulk delete still guarded); warns with link to individual enrollment settings when no periods are available
- `components/shared/schoolbright/input-time.tsx` — 3-digit loose parsing only on blur (`loose=true`) and `lastCommittedDisplay` prevents typing `1000` from turning into `01:000`
- `academic/individual-enrollment/settings/individual-enrollment-setting-modal.tsx` + `services/academic/plan-course-section-service.academic.ts` — `deleteSetting(planCourseId, nTerm)` with `ModalConfirm` and disabled tooltip when any section is locked
