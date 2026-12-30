---
updated: 2026-12-27
---

# หน้าจอ School Bright ที่ใช้ตรวจ TOR

ใช้เริ่มค้นตอนเปิดเว็บเทียบ TOR จะได้ไม่ต้องหาเมนูใหม่ทุกโครงการ · รายการนี้มาจากการเปิดเว็บเทียบ TOR พัทยาเมื่อ 2026-12-27 ไม่ใช่เมนูทั้งหมดของระบบ

**ข้อควรรู้**

- ต้องล็อกอินก่อน และเห็นเมนูตามสิทธิ์ของบัญชี · ⛔ = บัญชีที่ใช้รอบนั้นไม่มีสิทธิ์ ต้องใช้บัญชีผู้ดูแลเกรดหรือฝ่ายวิชาการ
- ดูอย่างเดียว ห้ามบันทึก แก้ หรือลบ จนกว่าผู้ใช้อนุญาตเป็นครั้ง ๆ
- หน้านี้เคยใช้กับข้อไหน ให้ค้นส่วนท้ายของ URL ใน `mapping.md` ของโครงการ
- เจอลิงก์ที่ย้ายหรือเปิดไม่ได้ ให้แก้ที่นี่พร้อมวันที่

## เว็บใหม่

ขึ้นต้นด้วย `https://prod-system.schoolbright.co/pages`

| เรื่อง | ที่อยู่ต่อท้าย | หมายเหตุ |
|---|---|---|
| หน้าแรกและกราฟ | `/user/dashboard` | |
| รายชื่อและประวัตินักเรียน | `/personal-information/students` | ค้นและกรองอยู่ที่นี่ |
| นำเข้ารูปนักเรียน | `/personal-information/students/photo-import` | |
| เลื่อนชั้น ย้ายห้อง บันทึกจบ | `/personal-information/enrollment` | |
| ศิษย์เก่า | `/personal-information/alumni` | |
| บุคลากร | `/personal-information/staff` | |
| อนุมัติข้อมูลรายคน | `/personal-information/data-approvals` | |
| ส่งข้อมูล REGIS (สช.) | `/personal-information/regis-export` | ไม่ใช่การส่ง สป.ศธ. |
| รายงานรายชื่อนักเรียน | `/personal-information/reports/students` | |
| รายงานสถิตินักเรียน | `/personal-information/reports/student-statistics` | |
| รายงานนักเรียนใหม่ | `/personal-information/reports/incoming-students` | |
| รายงานลาออก | `/personal-information/reports/student-resignations` | |
| รับสมัคร: รอบ | `/personal-information/admission/intakes` | |
| รับสมัคร: แผนการเรียน | `/personal-information/admission/plans` | |
| รับสมัคร: ฟอร์ม | `/personal-information/admission/form-settings` | |
| รับสมัคร: ผู้สมัคร | `/personal-information/admission/applicants` | มีข้อมูลส่วนตัว ห้ามจดชื่อลงไฟล์ |
| รายวิชา | `/academic/subjects` | |
| หลักสูตรและแผน | `/academic/curricula` | หน้าแผนมีเลขของโรงเรียนต่อท้าย |
| ตารางสอน | `/academic/timetable/schedules` | |
| บันทึกคะแนน | `/academic/score-record` | ต้องใช้บัญชีครูที่มีรายวิชา |
| แก้ผลการเรียน | `/academic/score-record/grade-adjustments` | ⛔ |
| นำเข้าเกรด | `/academic/score-record/grade-import` | |
| นำเข้า O-NET | `/academic/score-record/onet-import` | |
| ตั้งค่าการวัดผล | `/academic/score-record/settings` | |
| ช่วงเวลาบันทึกคะแนน | `/academic/score-record/settings/time-periods` | ⛔ |
| อนุมัติให้ผู้ปกครองดูเกรด | `/academic/score-record/settings/parent-grade-access` | ⛔ |
| ปพ.1, 2, 3, 5, 6, 7 | `/academic/documents/pw1` เปลี่ยนเลขท้าย | ปพ.5 ต้องใช้บัญชีครู · ปพ.7 ชื่อหน้าคือ "ใบรับรองผลการศึกษา" |
| ตั้งค่าเอกสาร | `/academic/documents/settings` | |
| ส่งเกรด REGIS (สช.) | `/academic/regis-grade-submissions` | |
| รายงาน GPA และ GPAX | `/academic/reports/cumulative-gpax` | เลือกปี เทอม ชั้น ห้องก่อน |
| รายงานไม่ผ่านรายวิชา | `/academic/reports/failing-students` | เลือกปี เทอม ชั้น ห้องก่อน |
| ใบสำรวจผลการเรียน | `/academic/reports/grade-transcript` | |
| รายงานจำนวนนักเรียนแยกเกรด | `/academic/reports/learning-outcome-summaries` | เลือกปี เทอม ชั้น ห้องก่อน |
| อันดับคะแนนรายวิชา | `/academic/reports/subject-score-rankings` | |
| คุณลักษณะ และอ่านคิดวิเคราะห์ | `/academic/reports/characteristic-summaries` | |
| ข้อมูลโรงเรียน | `/initial-setup/school-profile` | |
| ห้องเรียน | `/initial-setup/classrooms` | |
| ครูประจำชั้น | `/initial-setup/homeroom-teachers` | |
| กลุ่มสิทธิ์และสิทธิ์รายคน | `/initial-setup/permissions` | |
| Log การใช้งาน | `/reports/system-login` | |

หน้ารับสมัครของผู้สมัครขึ้นต้นด้วย `https://prod-system.schoolbright.co/apply/` ตามด้วยรหัสรอบ ลิงก์เปลี่ยนทุกรอบ ให้เอาจากหน้ารอบรับสมัคร · รอบทดสอบที่ใช้กับพัทยาปิด 31 ธ.ค. 2569

## เว็บเก่าและหน้าอื่น

| เรื่อง | ลิงก์ | หมายเหตุ |
|---|---|---|
| ลงทะเบียนเรียน | https://academic.schoolbright.co/BP1/Course.aspx | ⛔ |
| ตั้งคาบและจัดตาราง | https://academic.schoolbright.co/Modules/TimeAttendance/plans-term.aspx | ⛔ |
| ปพ.7 แบบเดิม | https://academic.schoolbright.co/grade/BP7List.aspx | |
| นโยบายความเป็นส่วนตัว | https://system.schoolbright.co/privacypolicy.aspx | ภาษาอังกฤษ |

## EduZone UAT ของ กทม.

ขึ้นต้นด้วย `https://uat-bkk-web-eduzone.schoolbright.co` · **ใช้ดูเป็นตัวอย่างเท่านั้น** เจอที่นี่ไม่ได้แปลว่าโครงการอื่นมีแล้ว

| เรื่อง | ที่อยู่ต่อท้าย |
|---|---|
| ยอดรวมทุกโรงเรียน | `/Default` |
| สรุปผลการเรียน | `/report/AcademicSummary` |
| GPA รายภาค | `/report/TermGPA` |
| ย้ายโรงเรียนในสังกัด | `/report/BmaSchoolDataTransfer` |
| การออกเอกสารการศึกษา | `/report/EducationalCertificate` |
| สถิติการใช้งาน | `/Report/Usage` |

## ตรวจจากเว็บไม่ได้

แอปครู แอปผู้ปกครองและนักเรียน ทดสอบโหลด ที่ตั้ง server และ API ต้องใช้มือถือ ผลทดสอบ หรือถามพี่เสือ
