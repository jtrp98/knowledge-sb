---
project: school-bot
updated: 2026-12-02
---

# Inventory: เว็บ School Bot ฝั่งครู (auditor 2026-12-02 · รอบเว็บใน brief.md)

ที่มา: `web-dev-snapshot.md` (session หลักเก็บจากเว็บจริง) + ภาพหน้าจอ modal สมาชิก · **ข้อจำกัด:** agent `read` C2 ไม่ได้ (artifact not found) และไม่ได้อ่าน DS "School Bot Web" (ผู้ใช้ปฏิเสธการเรียก) → คอลัมน์ C2 อิงบันทึกในตาราง Canvas ของ `modules/school-bot-web/INDEX.md` เท่านั้น ยังไม่ได้เห็นจริง (OQ134) · คอลัมน์ DS = "ยังไม่ได้เทียบ"

## Site Map (เว็บ dev)

| หน้า / แท็บ / modal | เข้าจาก | ไปต่อ | มีใน C2 (ตาม INDEX) |
|---|---|---|---|
| แถบบน (โลโก้ · ป้าย "องค์กรอิสระ" · dropdown หลักสูตร/ชั้นเรียน/ห้อง Lab · TH/EN · ออกจากระบบ) | ทุกหน้า | ทุกหน้า | ไม่ระบุ (มีใน Main เท่าที่เห็นจากบันทึก) |
| /dashboard ภาพรวมการเรียนการสอน | login, แถบบน | /management, /block-lab-tutorial, /curriculum, /quizzes, /sandbox, /install, /organization, /foundation, /robox | มี `Main.dc.html` (A รอบ 13) + B, C |
| /management แท็บ 1 กลุ่มเรียน | Dashboard (การ์ด/แถว/ดูทั้งหมด) | modal สร้างกลุ่ม, modal สมาชิก | มี `Management.dc.html` (A2 · เฉพาะรายการกลุ่ม) |
| modal สร้างกลุ่มเรียนใหม่ | แท็บกลุ่มเรียน | กลับตาราง (ไม่ทราบปลายทางหลังบันทึก) | ไม่มี |
| modal สมาชิกกลุ่มเรียน (เพิ่ม + ประวัติ + ย้ายออกเข้าคิว) | ปุ่ม "สมาชิก" ในแถว | คิว | ไม่มี |
| เมนู "ซิงค์กลุ่มเริ่มต้น Level 1" (… ข้างปุ่มสร้าง) | แท็บกลุ่มเรียน | - | ไม่มี (OQ133 ให้ตัดออก) |
| /management แท็บ 2 ลงทะเบียน & คิวรอจับกลุ่ม (คิว + ตารางลงทะเบียน 1:1 + ปรับ Level) | Dashboard (รายการที่ควรติดตาม) | กลุ่ม, สร้างกลุ่มใหม่, Solo | ไม่มี (มีเป็นปลายทาง annotation เท่านั้น) |
| modal ปรับ Level | แท็บ 2 | - | ไม่มี · ยังไม่ได้เก็บจากเว็บ |
| /management แท็บ 3 เปิดด่าน & ตรวจงานรายกลุ่ม | แท็บ | - | ไม่มี |
| /management แท็บ 4 คะแนน & ส่งเกรด | แท็บ | ส่งเกรด SchoolBright | ไม่มี |
| /organization จัดการข้อมูลองค์กร (นักเรียน/ครู/ห้องระดับชั้น/ปีเทอม) | ปุ่ม "จัดการองค์กร" ใน /management, การ์ดข้อมูลโรงเรียน, การ์ดนักเรียนทั้งหมด (C2) | modal สร้างบัญชี, นำเข้า CSV, แก้ไข | มี `Organization.dc.html` (A3 รอบ 2 · แท็บนักเรียนเท่านั้น) |
| modal สร้างบัญชีผู้ใช้ใหม่ | "เพิ่มนักเรียน" | - | ไม่มี |
| modal นำเข้า CSV / แก้ไขนักเรียน | /organization | - | ไม่มี · ยังไม่ได้เก็บ |
| "เครื่องมือบัญชี" (ปุ่มใน /management) | /management | ไม่ทราบ | ไม่มี · ยังไม่ได้เก็บ |
| /curriculum หลักสูตรกลาง | Dashboard, แถบบน | - | มี `Curriculum.dc.html` (A4 + note ข้อเสนอรวม /sandbox) |
| /sandbox ออกแบบหลักสูตรของโรงเรียน (+ ตัวต่อบล็อก, โคลน, เปิดใช้งาน) | Dashboard (ทางลัด, ร่าง 1) | ตัวต่อบล็อก | ไม่มี (มีเฉพาะ note ใน A4) |
| /quizzes คลังควิซและแบบทดสอบ (+ ดูตัวอย่าง/แก้ไข/มอบหมาย) | Dashboard | modal สร้าง/มอบหมาย (ยังไม่ได้เก็บ) | มี `Quizzes.dc.html` (A5 · รายการ) |
| /foundation คอร์สปรับพื้นฐาน | ทางลัด Dashboard | ดูหลักสูตร | ไม่มี |
| /install ติดตั้งโปรแกรมและไดรเวอร์ | Dashboard | คู่มือ | ไม่มี |
| /block-lab-tutorial, /robox | Dashboard | - | อยู่ใน C1 (Guideline) ไม่อยู่ในรอบนี้ |
| state loading / error / ว่าง | ทุกหน้า | - | มีเฉพาะ state ว่างของรายการที่ควรติดตาม (C2 A) · เว็บ dev ยังไม่ได้เก็บ |

## เพิ่มจากโค้ด (รอบ 2 · 2026-12-02 · `sb-web-school-robot/frontend/features/`)
C2 อ่านได้แล้ว (https://claude.ai/artifact/CHSZF5fmfWpDPqH8ruN5aZ): ยืนยัน Main, Management (แท็บกลุ่มเรียนอย่างเดียว ไม่มีปุ่ม/modal), Organization (แท็บนักเรียน), Curriculum (รวม sandbox แบบ note), Quizzes (ตาราง) · ไม่มี modal ใดใน C2

| หน้า/modal (โค้ด) | ที่ | หลังบันทึกไปไหน | ใน C2 |
|---|---|---|---|
| สร้างกลุ่มเรียน (/management) | `management/components/StudyGroupsTab.tsx:160-170` | สลับไปแท็บ "เปิดด่าน & ตรวจงาน" (`ManagementWorkspace.tsx:160-163`) | ไม่มี |
| แก้ไขกลุ่ม (ชื่อ + สถานะ เปิด/ปิด) | `StudyGroupsTab.tsx:173-180, 498-530` | ปิด modal | ไม่มี |
| ตั้งครูกลุ่ม | `StudyGroupsTab.tsx:182-190` + `organization/components/GroupTeachersModal.tsx` | ปิด modal | ไม่มี |
| สมาชิกกลุ่ม (เพิ่ม + ประวัติ + นำออก) | `StudyGroupsTab.tsx:532-600` | อยู่ที่เดิม | ไม่มี |
| ปิดกลุ่ม (ยืนยัน) | `StudyGroupsTab.tsx:201-209` | แจ้ง "ย้ายสมาชิก n คนเข้าคิว" | ไม่มี |
| คิว: เข้ากลุ่มที่เลือก / สร้างกลุ่มใหม่จากคิว / Solo | `EnrollmentsAndQueueTab.tsx:162-207` | 2 แบบแรกสลับไปแท็บกลุ่มเรียน · Solo อยู่ที่เดิม | ไม่มี |
| ปรับ Level | `organization/components/PromoteLevelModal.tsx` | ยังไม่ได้อ่าน | ไม่มี |
| เครื่องมือบัญชี (standalone เท่านั้น) | `management/components/account-actions.tsx` · `ManagementWorkspace.tsx:127-133` | ยังไม่ได้อ่าน | ไม่มี |
| เปิดด่าน/ตรวจงาน, คะแนน/ส่งเกรด | `GroupLearningTab.tsx`, `run-panel.tsx`, `review-panel.tsx`, `GroupScoringAndGradesTab.tsx`, `grade-panel.tsx` | - | ไม่มี |
| /organization: ผู้ใช้, นำเข้า CSV, กลุ่ม, สมาชิกกลุ่ม CSV, ห้อง, เทอม, เลื่อนเทอม | `UserFormModal`, `UsersCsvImportModal`, `GroupFormModal`, `GroupMembersCsvImportModal`, `ClassroomsTab`, `TermFormModal`, `AdvanceTermModal` | ทุกตัวแค่ปิด modal | มีแค่แท็บนักเรียน |
| /quizzes: สร้าง/แก้ (builder), ดูตัวอย่าง, มอบหมาย + ซิงก์ | `QuizBuilderEditor`, `QuizPreviewModal`, `QuizAssignAndSyncModal` | ยังไม่ได้อ่าน | รายการเท่านั้น |
| /sandbox: รายการหลักสูตร, ตัวต่อบล็อก, ด่านกำหนดเอง, กฎเงื่อนไขก่อนเรียน | `TrackListPanel`, `TrackBlockBuilder`, `CustomStageEditorModal`, `PrerequisiteRuleModal` | - | ไม่มี |

แท็บและกลุ่มที่เลือกใน /management ไม่อยู่ใน URL (`ManagementWorkspace.tsx:45-46`)

## Theme ที่โค้ดใช้จริง (ไม่ได้มาจาก DS เว็บ)
`frontend/app/globals.css` + `tailwind.config.ts` + `components/ui/{button,badge}.tsx`: ink rgb(20 25 36) · muted rgb(64 73 89) · faint rgb(78 88 104) · line rgb(193 205 219) · line-control rgb(116 130 148) · orange rgb(244 97 10) · blue rgb(13 116 196) · r-control 12px · r-card 16px · ฟอนต์หัว Plus Jakarta Sans + เนื้อ IBM Plex Sans Thai · ปุ่มนูน (ขอบ 2px + เงาล่าง 4px) · ป้ายมีขอบทุกแบบ
C2 ใช้ Hex ชุดของตัวเอง (#14243D, #1866C9, #EEF1F6, #DCE3EC, #5A6377, #FF8A00) ไม่ตรงกับโค้ดและไม่นำเข้า DS

## ของกลางที่ใช้ซ้ำ (เท่าที่เห็นจากภาพ/บันทึก · ยังไม่ได้เทียบ DS)

| ของกลาง | ที่พบ | ข้อสังเกต |
|---|---|---|
| แถบบน | ทุกหน้า | header ลอยมุมมน · ป้าย "องค์กรอิสระ" (TH) vs "Standalone Organization" (/organization) |
| แท็บ | /management, /organization | แท็บขีดเส้นใต้ส้ม + ไอคอน |
| ป้ายสถานะ (pill) | ตาราง/สมาชิก | ขอบเข้มทุกป้าย (นำออก/ย้าย = เทา, กำลังเรียน = เขียว) contrast สูงเกิน |
| ปุ่มหลัก | ส้ม (จัดการเรียนการสอน), ปุ่มรอง ขอบหนา+เงาล่าง | สไตล์ปุ่มรองแบบ 3D ไม่ตรงบันทึก DS (Secondary/Tertiary ตาม OQ32 admin-crm) |
| modal | กลุ่ม, สมาชิก, บัญชี | ปุ่มปิด X ขอบฟ้าเข้ม · ไม่มีความกว้างมาตรฐาน (DS gap ความกว้าง Dialog ตาม ds-build) |
| ตาราง | ทุกหน้า | แถวไม่มี hover (DS gap ตาม ds-build) |

## คำเรียกที่ใช้จริง

| เรื่อง | คำที่พบ (หน้า) |
|---|---|
| นักเรียนไม่มีกลุ่ม | "รอจัดกลุ่ม" (Dashboard) · "รอจับกลุ่ม" / "รอจับกลุ่มใหม่" (/management, modal) · "Regroup Queue" · "เข้าคิว" (ปุ่มย้ายออกเข้าคิว) · ข้อตัดสิน C2: "รอจัดกลุ่ม" ทั้งระบบ |
| แบบทดสอบ | "แบบทดสอบ" (Dashboard) · "ควิซ" (/quizzes ปุ่ม/การ์ด) · "คลังควิซและแบบทดสอบ" |
| หลักสูตรโรงเรียน | "ออกแบบหลักสูตรโรงเรียน" (Dashboard) · URL /sandbox · ป้าย "Sandbox" (ตาราง) · "หลักสูตรโรงเรียน" (การ์ดสถิติ) |
| หลักสูตรกลาง | "หลักสูตรกลาง" · "ส่วนกลาง" (ป้าย) · "หลักสูตรกลาง (ตาม Level)" |
| ระดับ | "Level 1 · ระดับ 1 (ป.1)" · OQ133 ข้อ 7: ใช้ชื่อหน่วยในหลักสูตร |
| องค์กร | "องค์กรอิสระ" · "Standalone Organization" |
| เมนูแถบบน | หลักสูตร / ชั้นเรียน / ห้อง Lab — ไม่ตรงชื่อหน้า (ระบบจัดการการสอน, จัดการข้อมูลองค์กร) |
| คำเทคนิคหลุด | "CourseRun", "GradeBook", "Equal weight (default)", "1:1", "Solo", "arm", เหตุผลอังกฤษดิบ |
