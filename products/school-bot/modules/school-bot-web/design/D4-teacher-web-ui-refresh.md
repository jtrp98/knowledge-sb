---
module: school-bot-web
design: D4
covers: []
canvas: C2
updated: 2026-12-03
---

# D4 ปรับ UI หน้าเว็บ dev ฝั่งครู (คง flow เดิม)

ที่มา: ผู้ใช้สั่ง 2026-12-03 "แก้ UI ก่อน คง flow เดิม" (ข้ามขั้น approved บันทึกใน INDEX) · ยังไม่มี R# (flow พักไว้ที่ OQ140) จึงใช้ `covers: []` · แก้ปัญหา `../../../system/audit.md` AU37 (contrast จัด ขอบเข้ม ปุ่มนูนทุกตัว ระยะห่างไม่สม่ำเสมอ) · ข้อมูลตัวอย่างจาก `system/web-dev-snapshot.md` และให้ตรงกับ Dashboard A (นักเรียน 9 · กลุ่ม 2 · รอจัดกลุ่ม 2)

## Publish

C2 https://claude.ai/artifact/CHSZF5fmfWpDPqH8ruN5aZ · **รอบ 13 (2026-12-03 · OQ180): publish แล้ว Version 42 v 1796280077-d9c1** · แก้ข้อมูลตัวอย่างเทอมเท่านั้น (ไม่เปลี่ยน DS/โครง): OrgTerms เพิ่มแถว 2570/1 "ภาคเรียนที่ 1 / 2570" 16 พ.ค. 2570–31 ต.ค. 2570 `sbw-status--wait` + `sbw-rowact` "แก้ไข" + ⋯ (`sbw-menu` id tm3 "เปลี่ยนเป็นเทอมปัจจุบัน") โครงเดียวกับแถว 2569/1 · OrgTermSwitch ข้อความเป็น "ภาคเรียนที่ 1 / 2570" · OrgRoomPromote ปลายทาง select = 1/2570 (ตัวเลือกรอง 1/2569) และบรรทัดสรุป "…ไป ภาคเรียนที่ 1 / 2570" · ต้นทางคง 2/2569 · เทอมปัจจุบัน 2/2569 ไม่แตะ · ตรวจ OrgAddTerm (placeholder 2570 ตรงอยู่แล้ว), OrgRooms, Organization, OrgAddRoom, OrgRoomMembers, MgmtCreateGroup, Management ไม่มีเทอมปลายทางต้องแก้ · **รอบ 12 (2026-12-03 · OQ178): publish แล้ว Version 41 v 1796279824-b8bb (ผู้ใช้อนุมัติ 2026-12-03)** (C2 แชร์จากองค์กรอื่น ไม่ใช่ private) · แก้ `OrgTermSwitch.dc.html` ในเครื่อง (ต่อจาก C2 v 1796279502-a59e ที่อ่านล่าสุด ใหม่กว่า Version 39) ตามกล่องเว็บ dev: หัว "ยืนยันเปลี่ยนเทอมปัจจุบัน" · ข้อความเว็บ dev · `sbw-notice` (พื้น `role-subtle`) ห่อ `sbw-check` ติ๊กค่าเริ่ม "คัดลอกโครงสร้างกลุ่มเรียนและสมาชิก…(ไม่เปลี่ยนระดับชั้น)" · ท้าย ยกเลิก `--secondary` / ยืนยัน `--primary` · เทอมปลายทางตัวอย่างยังไม่แก้ (OQ180) · **Version 39 v 1796278770-b27a** (2026-12-03 รอบ 11: DS v19 `1796278442-0772` · `project/sbw/bundle.css` = DS `project/components/bundle.css` sha256 `b90829e02c6321d8a847b13cf27370edd426e4b4026be4693e21fd734b20bf4a` (22460) ยืนยันหลัง publish · tokens.css/tokens.json ไม่เปลี่ยน (sha ตรง DS เดิม) · นำเข้าแบบ `files {from}` จากไฟล์ที่ `read` จาก DS (`{artifact, path}` ถูกปฏิเสธ: C2 คนละองค์กร) · Footer/Notice ของ v18 มาพร้อม bundle · **แท็บ (OQ174):** 10 artboard (Management, MgmtQueue, MgmtProgress, MgmtGrades, Organization, OrgTeachers, OrgRooms, OrgTerms, Curriculum, CurriculumSchool) เอา `role="tablist"`/`role="tab"`/`aria-selected` ออก แท็บหน้าปัจจุบันใส่ `aria-current="page"` (`<nav class="sbw-tabs" aria-label>` + `<a class="sbw-tab" href>`) · 9 modal ที่แท็บพื้นหลัง inert เปลี่ยน `aria-selected` เป็น `aria-current="page"` ให้ตรงกัน · **OrgRoomPromote (OQ176):** `sbw-notice` (role=note, aria-live=polite, ไอคอน Lucide info) "จะเลื่อน 6 กลุ่ม · นักเรียน 20 คน ไป ภาคเรียนที่ 1 / 2569" + บรรทัดรอง "ป.6/1 · นักเรียน 4 คน จบการศึกษา ไม่เลื่อนระดับและไม่สร้างกลุ่มใหม่" · แถว ป.6/1 เพิ่ม `sbw-hint` "· จบการศึกษา" · ช่อง MasterCode 216 แทน select ด้วย `sbw-hint` "จบการศึกษา ไม่เลื่อนระดับ ไม่สร้างกลุ่มใหม่" (ไม่ใช้ select disabled เพราะ DS ไม่มี style `:disabled` ของ `sbw-select`) · การ์ด annotation (`sbw-card`/`sbw-row` แบบ Main) ข้าง modal: สรุปคำนวณจากกลุ่มที่ติ๊ก · ไม่ได้เลือกกลุ่มหรือเลือกเฉพาะ ป.6 = ปุ่มยืนยัน disabled · หลังยืนยัน `sbw-toast--success` "เลื่อนระดับชั้นแล้ว" / `sbw-toast--error` คง modal · OQ177 ป้ายรหัสยืนยันแล้ว) · v 1796277908-79c9 (รอบ 10: OrgRoomPromote) · v 1796273210-c455 (2026-12-03 รอบ 9 ต่อจาก v 1796270406-068b ที่มีคน publish ระหว่างทาง: DS v17 `1796272803-39b1` · ไฟล์ DS 3 ไฟล์บน C2 sha256 ตรงกับ DS ทุกไบต์: `project/sbw/bundle.css` = DS `project/components/bundle.css` `33f36beb6ad0ddc7d8b4d7a7554c90b8ba01fbf8dda626271c4ba756174ea432` (19714) · `project/sbw/tokens.css` = DS `project/tokens.css` `13a5f56dc1cbdc04f21e6b47c2361c8b4d72489273bc3143faf51bb1e0b5e263` (1443) · `project/ds/school-bot-web/tokens.json` = DS `project/tokens.json` `6798dd2e99f426dae7cdf1745e156b5b454352f6335038db57dabeae82f8f9fd` (9426) · นำเข้าฝั่งเซิร์ฟเวอร์ `files {artifact, path}` ถูกปฏิเสธอีก (C2 อยู่คนละองค์กร) จึงใช้ `files {from}` จากไฟล์ที่ `read` จาก DS ตามข้อยกเว้นที่ผู้ใช้ยอมรับ · ขอบ `sbw-input`/`sbw-select` ใช้ `border-input` #8792A5 จาก bundle (OQ164) · Main: การ์ด "หลักสูตรพร้อมสอน" ลิงก์ไป `Curriculum` (/curriculum ตรงกับ annotation) · แถว "หลักสูตรโรงเรียนที่ยังเป็นฉบับร่าง" 0 → 1 (`sbw-badge--warn`) ตรงกับ "ตอง Test" ใน CurriculumSchool · MgmtQueue ปุ่ม "ปรับ Level" 9 แถวมี `aria-label="ปรับ Level <ชื่อ>"` · `<main>` ของ 6 artboard modal เพิ่ม `inert` · artboard ใหม่ 3 ตัว: `OrgTermSwitch` (ยืนยันเปลี่ยนเทอม OQ154) · `OrgRoomMembers` (สมาชิกห้อง ป.1/1 · ปุ่ม "สมาชิก" แถว ป.1/1 ของ OrgRooms ลิงก์มาที่นี่) · `OrgRoomTeacher` (ครูผู้รับผิดชอบห้อง) · แท็บยังไม่แก้ (DS gap OQ174) · modal เลื่อนระดับชั้น/นำเข้า CSV ยังไม่ออกแบบ (OQ175)) · v 1796266327-72d1 (2026-12-03 รอบ 8: DS v16 `1796266260-4f08` · ปุ่ม ⋯ + เมนูห่อ `sbw-rowact__more` (OrgRooms 7 แถว, OrgTerms 1 แถว) · ไอคอน ⋯ จุดทึบ 3 จุด r=2 `fill=currentColor` · `navbar.js` ยึดตำแหน่งเมนูจากปุ่ม ⋯ อยู่แล้ว · เมนูมีเฉพาะงานของตารางนั้น (ห้องระดับชั้น: ครู, แก้ไข · ปีเทอม: เปลี่ยนเป็นเทอมปัจจุบัน) · ยังไม่มีรายการลบ/ปิดในเมนูใด จึงไม่ได้ใช้ `sbw-menu__item--danger` · "เปลี่ยนเป็นเทอมปัจจุบัน" ตัดสินเองว่าไม่นับเป็นงานผลแรง (ย้อนกลับได้ ถามไม่ได้) · bundle.css บน C2 sha256 `0086ead4bcb2bdd0efed953f327c254d9392305a1d602ba3ce5b487c1f8a3fb9` 19708 ไบต์ ตรงกับ DS v16) · v 1796265875-7787 (2026-12-03 รอบ 7: DS v14 `1796265693-65e7` · `project/sbw/bundle.css` = ไฟล์ DS v14 คัดลอกฝั่งเครื่องด้วย `files {from}` **sha256 บน C2 `da801f85e962a6c9d24456880e487c7d7dfaf4db15e3dabb0555a7a002882965` ตรงกับ DS ทุกไบต์ (19340 ไบต์)** · ปุ่มท้ายแถวตาราง/รายการเป็น `sbw-rowact`: ห้องระดับชั้น = "สมาชิก" + ⋯ (ครู, แก้ไข) · ปีเทอม = "แก้ไข" + ⋯ (เปลี่ยนเป็นเทอมปัจจุบัน) · แถวที่มีงานเดียว (กลุ่มเรียน=สมาชิก, ปรับ Level, ปิดด่าน, ตรวจ/ดูผลงาน, ย้ายไปรอจัดกลุ่ม, แก้ไขครู/นักเรียน) = ปุ่ม secondary ไม่มี ⋯ · ⋯ เปิดได้จริงผ่าน `navbar.js` (Esc/คลิกนอกปิด โฟกัสกลับ ลูกศรขึ้นลง เมนู fixed ไม่ถูกตารางตัด) · ตรวจแท็บ: tier 1 `sbw-tabs` ใช้ถูกทุกหน้า (ส่วนของหน้า) · tier 2 `sbw-segment` ใช้เป็นตัวกรองสถานะ (A2/A3) และสลับภาษา TH/EN ใน NavBar · ไม่ต้องแก้ · OQ153) · v 1796264857-c8dc (2026-12-03 รอบ 6: เมนูแถบบนกดเปิด mega menu ได้ใน 12 artboard (Main, Management, MgmtQueue, MgmtProgress, MgmtGrades, Organization, OrgTeachers, OrgRooms, OrgTerms, Curriculum, CurriculumSchool, Quizzes) ด้วย `project/navbar.js` ไฟล์เดียวที่หัวแต่ละหน้า + `data-here` ที่ `<nav>` เน้นการ์ดหน้าปัจจุบัน · 6 modal ที่แถบบน inert ไม่ทำ · OQ152) · v 1796263943-f853 (2026-12-03 รอบ 5: คืนการ์ด "คู่มือ Arm Lab" (/robox) ใน NavMenus ตาม OQ150 answered · แก้เฉพาะ NavMenus) · v 1796263549-dfbb (2026-12-03 รอบ 4: แทน `sbw-topbar` ด้วย NavBar บุคลากร `sbw-nav` (`data-role` น้ำเงิน) ทุก artboard · `bundle.css` ตาม DS v13 · ลูกศร `sbw-select` ใหม่ · artboard ใหม่ `NavMenus.dc.html` · แก้เมนูที่อยู่ของ Quizzes เป็น "ชั้นเรียน") · v 1796254922-3042 (2026-12-03 รอบ 3: A3 แท็บครู/ห้องระดับชั้น/ปีเทอม + modal 3 ตัว · โควตา 27/40 คงเหลือ 13 ทุก artboard ของ A3 · DS v7 1796252194-40d2) · v 1796251853-ac9b (2026-12-03 รอบ 2: นำเข้า bundle.css ของ DS v6 · ตัด selector เสริมใน helmet ทุก artboard · noteTerms ยืนยันแล้ว OQ142) · รอบ 1 v 1796251600-a2b0 (ผู้ใช้อนุมัติให้ publish ลง C2 ที่แชร์ด้วยลิงก์ · OQ141)

| Artboard | หน้า (เว็บ dev) | หมายเหตุ |
|---|---|---|
| `Main.dc.html` | Dashboard A | เปลี่ยนเป็นคลาส `sbw-*` ทั้งหมด เนื้อหาและลิงก์เท่าเดิม |
| `Management.dc.html` | A2 /management แท็บกลุ่มเรียน | ป้ายหัว · ปุ่มเครื่องมือบัญชี/จัดการองค์กร · Segment สถานะ · ตาราง · ปุ่มสมาชิก |
| `MgmtQueue.dc.html` | A2 แท็บลงทะเบียน &amp; รอจัดกลุ่ม | กล่องตามหลักสูตร+Level (checkbox, กลุ่มปลายทาง, 3 ปุ่ม) + ตารางลงทะเบียน |
| `MgmtProgress.dc.html` | A2 แท็บเปิดด่าน &amp; ตรวจงาน | เลือกกลุ่ม · เปิดอยู่ 4/4 · รายการด่าน + ปิดด่าน · ตาราง นักเรียน × ด่าน |
| `MgmtGrades.dc.html` | A2 แท็บคะแนน &amp; ส่งเกรด | ตารางคะแนน · ส่งเกรดเข้า SchoolBright |
| `MgmtCreateGroup.dc.html` | modal สร้างกลุ่มเรียนใหม่ (`sbw-modal` sm) | 3 ช่องเท่าเว็บ dev · ยกเลิก/บันทึก |
| `MgmtMembers.dc.html` | modal สมาชิกกลุ่มเรียน (`sbw-modal--lg`) | รายการ checkbox + ตารางสมาชิกและประวัติ |
| `Organization.dc.html` | A3 /organization แท็บนักเรียน | breadcrumb · โควตา · ค้นหา · Segment สถานะ · นำเข้า CSV · เพิ่มนักเรียน |
| `OrgAddStudent.dc.html` | modal สร้างบัญชีผู้ใช้ใหม่ (`sbw-modal--md` 2 คอลัมน์) | 6 ช่องเท่าเว็บ dev · ช่องชื่อผู้ใช้แสดง state ผิดพลาด |
| `OrgTeachers.dc.html` | A3 แท็บครู | ค้นหา · dropdown สถานะ · ปุ่มค้นหา · เพิ่มครู (primary) · ตาราง ชื่อ/ชื่อผู้ใช้/บทบาท/สถานะ/แก้ไข |
| `OrgAddTeacher.dc.html` | modal เพิ่มครู (`--md`) | ฟอร์มสร้างบัญชีเดียวกับนักเรียน บทบาทเริ่มต้น "ครู" ไม่มีรหัสนักเรียน (อนุมานจากโค้ด ยังไม่ได้เปิดจริง) |
| `OrgRooms.dc.html` | A3 แท็บห้องระดับชั้น | เลือกภาคเรียน · เลื่อนระดับชั้น / นำเข้าสมาชิกห้อง CSV (secondary) · เพิ่มห้องระดับชั้น (primary) · ปุ่มรายแถว สมาชิก/ครู/แก้ไข เป็น ghost |
| `OrgAddRoom.dc.html` | modal เพิ่มห้องระดับชั้น (sm) | ภาคเรียน · ชื่อห้องระดับชั้น · ระดับชั้น (ชื่อช่องจาก i18n ของโค้ด) |
| `OrgTerms.dc.html` | A3 แท็บปีเทอม | ข้อความระบบไม่สลับเทอมเอง · สร้างเทอมใหม่ (primary) · ตาราง · "เปลี่ยนเป็นเทอมปัจจุบัน" เป็น ghost รายแถว (เว็บ dev เป็นปุ่มส้ม) |
| `OrgAddTerm.dc.html` | modal สร้างภาคเรียนใหม่ (`--md`) | ปีการศึกษา (พ.ศ.) · รหัสเทอม · ชื่อเทอม · วันเริ่มต้น · วันสิ้นสุด (จาก i18n ของโค้ด) |
| `OrgTermSwitch.dc.html` | modal ยืนยันเปลี่ยนเป็นเทอมปัจจุบัน (`sbw-modal` sm · OQ154) | ตามกล่องเว็บ dev (OQ178): หัว "ยืนยันเปลี่ยนเทอมปัจจุบัน" + ปิด (ghost icon) · "ต้องการเปลี่ยนเทอมปัจจุบันเป็น "ภาคเรียนที่ 1 / 2569" หรือไม่? ระบบจะไม่เปลี่ยนระดับชั้นของนักเรียนโดยอัตโนมัติ" · `sbw-notice` + `sbw-check` ติ๊กค่าเริ่ม คัดลอกโครงสร้างกลุ่มเรียนและสมาชิก · ยกเลิก (secondary) / ยืนยัน (primary = `action-primary` ไม่ใช่ส้มของเว็บ dev) · เทอมปลายทางตัวอย่าง OQ180 · ไม่ใช้สีแดง (OQ154) · `aria-describedby` · เมนู ⋯ ใน OrgTerms ยังเป็นปุ่ม (เปิดผ่าน navbar.js ลิงก์มาไม่ได้) |
| `OrgRoomMembers.dc.html` | modal สมาชิกห้อง (`--lg`) | โครงเดียวกับ MgmtMembers (H4): เพิ่มนักเรียนที่ยังไม่มีห้อง (checkbox · ปุ่ม secondary disabled + เหตุผล) · ตารางสมาชิก 5 คน + ปุ่ม "นำออกจากห้อง" มี aria-label ชื่อ · ท้าย "เสร็จสิ้น" (primary) · เนื้อหาอนุมานจาก MgmtMembers/snapshot ยังไม่ได้เทียบโค้ด (OQ179) |
| `OrgRoomPromote.dc.html` | modal เลื่อนระดับชั้นตาม MasterCode (`sbw-modal--lg`) · เปิดจากปุ่ม "เลื่อนระดับชั้น" ใน OrgRooms (secondary · ลิงก์แล้ว) | ตามภาพเว็บ dev 2026-12-03 คง flow/ข้อความ: คำอธิบาย `sbw-hint` (ผูก `aria-describedby` ของ dialog) · `sbw-field`+`sbw-label`+`sbw-select` 2 ช่องเทอม (grid 2 คอลัมน์ `space-4`) · `fieldset`/`legend` "เลือกกลุ่มที่จะเลื่อนระดับชั้น" กรอบ `border-subtle` `radius-md` checkbox `sbw-check` 7 กลุ่ม (4 คอลัมน์ · จำนวนคนเป็น `sbw-table__meta`) + "คัดลอกครูที่รับผิดชอบ…" · เส้นคั่น `border-subtle` · fieldset MasterCode 6 ช่อง `sbw-select` ค่าเริ่ม "เลื่อนขึ้นระดับถัดไปอัตโนมัติ" ป้าย "211 · ระดับ 1 (ป.1)" (OQ177) · ท้าย ปิด `--secondary` / ยืนยันเลื่อนระดับชั้น `--primary` (DS = action-primary ไม่ใช้ส้มแบบเว็บ dev) · `sbw-notice` สรุปก่อนยืนยัน + ป.6 จบการศึกษา (แถวกลุ่ม, ช่อง 216, บรรทัดสรุป) + annotation ปุ่ม disabled/toast (OQ176) · จอแคบ: ช่องเป็น 1 คอลัมน์ กลุ่ม 2 คอลัมน์ |
| `OrgRoomTeacher.dc.html` | modal ครูผู้รับผิดชอบห้อง (sm) | ห้อง ป.2/1 · `sbw-select` รายชื่อครูจากแท็บครู + "ยังไม่ระบุ" · hint ทางแก้ถ้าไม่พบชื่อ · ยกเลิก/บันทึก · ครูได้ 1 คนต่อห้องอนุมานจากคอลัมน์ "ครูผู้รับผิดชอบ" (OQ179) |
| `Curriculum.dc.html` | A4 แท็บหลักสูตรกลาง (/curriculum) | ตัวกรอง Level · state ว่าง |
| `CurriculumSchool.dc.html` | A4 แท็บของโรงเรียน (/sandbox) | 2 ปุ่มสร้าง · การ์ดหลักสูตร ใช้งานอยู่/ฉบับร่าง |
| `Quizzes.dc.html` | A5 /quizzes | ปุ่มสร้าง · checkbox แสดงตัวอย่างจากหลักสูตรกลาง · การ์ด 2 ใบ |
| `States.dc.html` | state ร่วม | ว่าง · ค้นหาไม่เจอ · กำลังโหลด · ผิดพลาด · toast · ปุ่ม disabled |
| `NavMenus.dc.html` | NavBar บุคลากร · เมนูย่อย (ใหม่) | 3 แถวเปิดแผง: หลักสูตร (หลักสูตรกลาง ปัจจุบัน · คอร์สปรับพื้นฐาน · ออกแบบหลักสูตรโรงเรียน) · ชั้นเรียน (จัดการเรียนการสอน ปัจจุบัน · คลังแบบทดสอบโรงเรียน · ข้อมูลโรงเรียน) · ห้อง Lab (Block Lab · ติดตั้งโปรแกรม · คู่มือ Arm Lab → /robox · OQ150 answered คงการ์ดและ aside "เอกสารแขนกล RoboX" · "ไม่แสดงงาน Arm/Block" หมายถึงผลงานนักเรียนเท่านั้น) + การ์ด annotation สำหรับ dev · ไม่ใช่หน้าของเว็บ dev |

แถบบนทุกหน้า: โลโก้ School Bot · ป้าย "บุคลากร" · เมนู หลักสูตร / ชั้นเรียน / ห้อง Lab (กดเปิดแผงได้ผ่าน `navbar.js`: สร้างแผง `sbw-nav__panel` ตอนโหลด เปิดได้ทีละเมนู สลับ `aria-expanded` · Esc หรือคลิกนอกแผงปิดและ Esc คืนโฟกัสปุ่ม · เนื้อหาการ์ดเขียนซ้ำใน JS ให้ตรงกับ NavMenus ต้องแก้ 2 ที่ถ้าเนื้อหาเปลี่ยน · ลิงก์การ์ดไปหน้าอื่นใช้ href แบบ artboard ส่วนที่ไม่มี artboard เป็น `#` · เมนูที่อยู่เป็นปุ่มแบนสี role: Management/Mgmt* และ Organization/Org* และ Quizzes = ชั้นเรียน · Curriculum* = หลักสูตร · Main ไม่มี) · TH/EN · ออกจากระบบ · การ์ดหน้าปัจจุบันของแต่ละหน้าระบุใน `NavMenus` · ตัดลิงก์ "ดูหลักสูตรกลางทั้งหมด" และชิป "องค์กรอิสระ" ออก (ตามผู้ใช้สั่ง) · modal artboard ตั้ง `aria-hidden` + `inert` ที่แถบบน
ไอคอนการ์ด "ข้อมูลโรงเรียน" เลือก Lucide building-2 เอง (DS ไม่ระบุคู่)

แท็บและปุ่มเป็นลิงก์ prototype ระหว่าง artboard · sticky `noteTerms` บน canvas = ข้อเสนอแทนคำเทคนิค

## DS ที่ใช้

"School Bot Web" https://claude.ai/artifact/JUEkztsTaGk9ApKEMuPGqN · **v19 `1796278442-0772`** (bundle.css sha256 `b90829e0…` ตรง DS · tokens.css/tokens.json ไม่เปลี่ยนจาก v17 · component ทั้งหมดอนุมัติแล้ว OQ163 · token `border-input` OQ164 · hash ดูหัวข้อ Publish รอบ 11 และ 9 · ข้อความด้านล่างที่อ้าง v13 และ "tokens.json ยังอ้าง v7" เป็นประวัติ ปิดแล้ว) · **ข้อยกเว้นการนำเข้า (ผู้ใช้ยอมรับ): การอัปโหลด bundle.css/โลโก้เข้า C2 แทนการนำเข้าฝั่งเซิร์ฟเวอร์ · session หลักตรวจ hash แล้ว: bundle.css บน C2 v 1796263549-dfbb sha256 ตรงกับ DS v13 ทุกไบต์ (aa0655fd…) · ข้อความ "ยังไม่ได้ตรวจ hash" ด้านล่างจึงปิดแล้ว** · (บันทึกเดิม) **หมายเหตุการนำเข้า (ตัวบล็อกบางส่วน):** C2 อยู่คนละองค์กรกับ DS → การคัดลอกฝั่งเซิร์ฟเวอร์ (`files {artifact, path}`, `asset_ids`) ถูกปฏิเสธ · โลโก้: อ่านจาก DS แล้วอัปโหลด (sha ตรงกับต้นฉบับ) · `project/sbw/bundle.css`: **คัดลอกมือจากเนื้อหา DS v13 ผ่านไฟล์ local ไม่ใช่การนำเข้าฝั่งเซิร์ฟเวอร์ · เคยต่างต้นฉบับ 1 ไบต์ (newline ท้ายไฟล์) แก้แล้วใน v 1796263549-dfbb แต่ยังไม่ได้ตรวจ hash ซ้ำ** · `tokens.css` ไม่ได้ส่ง (ตามสั่ง) · `tokens.json` ไม่ได้อัปเดต (ค่าใน canvas ยังอ้าง v7) · ควรให้ session หลักซิงก์ bundle.css/tokens.json จากบัญชีองค์กรเดียวกับ C2 · component NavBar (`sbw-nav*`) ผู้ใช้อนุมัติแล้ว (OQ149)

| องค์ประกอบ | DS (ค่า) |
|---|---|
| พื้นหน้า / ข้อความ | `sbw-page` · `page-bg` #FAFBFD · `text-primary` #14243D · `text-secondary` #5A6377 |
| แถบบน | NavBar `sbw-nav` (`data-role` บุคลากร · `role-primary` น้ำเงิน) · `sbw-nav__logo` (`logo-h` 32) · `sbw-nav__role` · `sbw-nav__item` · `sbw-nav__chev` · `sbw-nav__panel/aside/cards/card/here` (เฉพาะ NavMenus) · `sbw-segment` TH/EN · `sbw-btn--secondary` ออกจากระบบ · `sbw-select` ลูกศรใหม่ |
| หัวหน้า | `h1` 28/700 · `h2` 20/700 · `small` 14 |
| แท็บ / ตัวกรองสถานะ | `sbw-tabs` `sbw-tab` (`control-h` 44 · เส้นล่าง `action-primary`) · `sbw-segment` |
| ตาราง | `sbw-table-wrap` `sbw-table` (`table-row-h` 56 · หัว `page-bg`) · `.num` · `sbw-table__meta` |
| ฟอร์ม | `sbw-field` `sbw-label` `sbw-input` `sbw-select` (`input-h` 44 · ขอบ `border-input` #8792A5) · `sbw-search` · `sbw-check` · `sbw-error` (`danger-text`) · `sbw-hint` |
| ปุ่ม | `sbw-btn--primary` 1 ตัวต่อพื้นที่ (`button-h` 48 · ขอบล่าง 4 `action-primary-dark`) · `--secondary` (`border`) · `--ghost` |
| ป้าย | `sbw-badge` · `--warn` (`warning-bg`) · `--zero` · `--level` (จุด `action-robot`) · `sbw-status--on/--off/--wait` (`success-bg`/`success-text`, `off-bg`, `warning-bg`) |
| การ์ด | `sbw-card` (`radius-lg` 16 · `shadow-card` · `space-6`) · `sbw-stat` · `sbw-tile` · `sbw-row` |
| Modal | `sbw-overlay` (`overlay`) · `sbw-modal` sm 480 / `--md` 640 / `--lg` 880 · `shadow-modal` |
| State / Toast | `sbw-state` · `--error` · `sbw-skeleton` · `sbw-toast--success/--error` |
| ระยะ | `space-1`…`space-12` · `content-max` 1280 · gutter `space-8` (มือถือ `space-4`) |

## ปุ่มท้ายแถวที่ยังไม่แก้ (นอกตาราง)
ปุ่ม ghost ในการ์ด `Quizzes` (ดูตัวอย่าง/แก้ไข) และ `CurriculumSchool` (โคลนจากปีก่อน/เปิดใช้งานหลักสูตร) และปุ่ม "รีเฟรช" ในหัวหน้า ยังเป็น `sbw-btn--ghost` เพราะไม่ใช่แถวตาราง · ถ้าผู้ใช้ต้องการให้ตามกฎ RowActions ต้องสั่งเพิ่ม

## DS gap

- DS gap: NavBar จอแคบ (ต่ำกว่า 1024) · ใช้ที่ แถบบนทุกหน้า · ใกล้เคียงที่สุดใน DS: ไม่มี (OQ151)
- ปิดแล้ว: ไฟล์โลโก้ (DS v13 มี `school-bot-logo.png` นำเข้าแล้ว)
- DS gap: ธีมมืด · ใช้ที่ ทุกหน้า · ใกล้เคียงที่สุดใน DS: ไม่มี (ทำเฉพาะธีมสว่าง)
- DS gap / DS ขัดกัน (2026-12-03 รอบ 9): แท็บระดับหน้าที่เปลี่ยน URL แบบลิงก์ + `aria-current="page"` · ใช้ที่ แท็บของ Management, Mgmt*, Organization, Org*, Curriculum* · ใกล้เคียงที่สุดใน DS: `sbw-tab[aria-selected="true"]` (bundle เน้นแท็บที่เลือกด้วย `aria-selected` เท่านั้น ไม่มี style ของ `aria-current` · Tabs README กำหนด role=tablist/tab/tabpanel + ลูกศร ขัดกับข้อเสนอของ review ข้อ 3) · ~~ยังไม่แก้ artboard (OQ174)~~ ปิดแล้ว 2026-12-03: ผู้ใช้อนุมัติ DS v19 เติม `.sbw-tab[aria-current="page"]` + Tabs README · artboard แก้แล้วใน Version 39

## ข้อพบเรื่อง DS

- สีลิงก์ทับปุ่ม/แท็บที่เป็น `<a>`: DS v6 แก้แล้ว (กฎสีลิงก์ใช้เฉพาะ `a:not([class])` และ `.sbw-link` · เพิ่ม `a.sbw-tab{text-decoration:none}`) · ตัด selector เสริมออกจากทุก artboard แล้ว · ลิงก์ที่มีคลาสอื่นและต้องเป็นสีลิงก์ใส่ `sbw-link` (Dashboard: ลิงก์ดาวน์โหลดโปรแกรม)
- `.sbw-segment button` สูง 36px: ผู้ใช้ตัดสินคงตาม DS ไว้ก่อน (OQ142)
- ข้อสงสัย (ยังไม่ได้ render): `.sbw-nav__card span` (specificity 0,1,1) อาจทับสีไอคอน `.sbw-icon--*` ในการ์ดของ NavMenus · ให้ตรวจตอน render

## คำที่เปลี่ยนบนหน้าจอ (sticky `noteTerms` · ความหมายเดิม · ยืนยันแล้ว OQ142)

Sandbox → ของโรงเรียน · ส่วนกลาง → หลักสูตรกลาง · ให้เรียนแบบอิสระ (Solo) → ให้เรียนอิสระ · ตัดวงเล็บ Study Groups / Regroup Queue · รอจับกลุ่ม → รอจัดกลุ่ม · ย้ายออกเข้าคิว → ย้ายไปรอจัดกลุ่ม · Equal weight (default) → น้ำหนักเท่ากันทุกด่าน (ค่าเริ่มต้น) · CourseRun → รอบส่งเกรด · GradeBook → สมุดคะแนน SchoolBright · เหตุผลอังกฤษ → "ครูปรับ Level จาก 1 เป็น 2" · ควิซ → แบบทดสอบ · ป้ายชนิดด่าน sandbox/arm → หลักสูตรโรงเรียน/Arm Lab

## Heuristics

H1 (state โหลด/ผิดพลาด/toast · ป้ายนับบนแท็บ) · H2 (คำของครู ไม่มีคำเทคนิค) · H4 (คำเดียวทั้งระบบ: แบบทดสอบ, รอจัดกลุ่ม, กลุ่มเรียน · component เดียวกันทุกหน้า) · H5 (ปุ่ม disabled + เหตุผลใกล้ปุ่ม · ช่องผิดพลาดบอกวิธีแก้) · H8 (ปุ่มนูน 1 ตัวต่อพื้นที่ · ขอบอ่อน `border-subtle` · ตัดกรอบเส้นประของ note เดิม) · H9 (ข้อความ error บอกสาเหตุและทางแก้) · UD: ไม่พึ่งสีอย่างเดียว (StatusBadge มีข้อความ)

## WCAG AA

- Contrast (ค่าจาก DS): `text-primary` บน `page-bg`/`surface` 15:1 · `text-secondary` 5.8:1 · ตัวขาวบน `action-primary` 5.6:1 · `success-text` บน `success-bg` และ `danger-text` บน `danger-bg` ยังไม่ได้วัด (DS ไม่ระบุอัตราส่วน)
- เป้ากด: ปุ่ม 48 · ghost/แท็บ/ช่องกรอก/checkbox 44 · **`sbw-segment` 36px ต่ำกว่า 44** (ใช้ที่ตัวกรองสถานะ A2/A3) · ผู้ใช้คงไว้ก่อน (OQ142)
- Label: ทุกช่องมี `<label for>` · ช่องค้นหามี `aria-label` · ปุ่มไอคอนอย่างเดียวมี `aria-label="ปิด"` · ปุ่มแก้ไขรายแถวมี `aria-label` ระบุชื่อ
- ขอบช่องกรอก (1.4.11): `border-input` #8792A5 บน `surface` ค่าจาก DS v17 (OQ164) ยังไม่ได้วัดเอง
- Focus: `:focus-visible` 3px `action-primary` จาก bundle · artboard modal ตั้ง `aria-hidden` + `inert` ทั้งแถบบนและ `<main>` (รอบ 9) · modal ระบุ `role="dialog" aria-modal` (ขังโฟกัส/Esc ตาม README Modal เป็นหน้าที่ dev)
- NavBar: ปุ่มเมนู `aria-expanded` · แถบมี `aria-label="เมนูหลัก"` · ความสูงเมนู 44 · ตัวขาวบนน้ำเงิน `role-primary` = `action-primary` 5.6:1 (ฝั่งนักเรียนส้มเป็นข้อยกเว้นที่อนุมัติ ไม่เกี่ยวกับ D4)
- ยังไม่ได้ render ตรวจจริง (รวม NavBar/NavMenus และการทำงานของ `navbar.js` · ไม่มีเครื่องมือ render ในรอบนี้ · ยังไม่ยืนยันว่า runtime ของ canvas โหลด script หัวไฟล์/ดักลิงก์การ์ด และสีไอคอนการ์ด)

## ข้อเสนอแนะ

1. ความสูง segment 36px ยังต่ำกว่าเกณฑ์ 44px (คงไว้ตามผู้ใช้ · ควรกลับมาดูก่อน handoff)
3. ชื่อด่าน 2–4 ใน `MgmtProgress` เป็นตัวยึด `[ชื่อด่านจากเว็บ dev]` (snapshot มีชื่อด่านเดียว) · เว็บ dev ติดป้าย arm ให้ด่าน Block Lab ต้องให้ dev ตรวจ
4. ปิดแล้ว (รอบ 9): Dashboard ฉบับร่าง = 1 ตรงกับ CurriculumSchool
5. modal รองของ A3: ออกแบบแล้ว ยืนยันเปลี่ยนเทอม, สมาชิกห้อง, ครูผู้รับผิดชอบห้อง · เลื่อนระดับชั้น (`OrgRoomPromote` 2026-12-03 · C2 v 1796277908-79c9 · ไม่มี DS gap · OQ176 สรุปก่อนยืนยัน, OQ177 ป้าย MasterCode) · ยังไม่ได้ออกแบบ นำเข้าสมาชิกห้อง CSV (ไม่รู้ขั้นตอน/รูปแบบไฟล์ของเว็บ dev · OQ175) · เมนู ⋯ "ครู" ใน OrgRooms และ "เปลี่ยนเป็นเทอมปัจจุบัน" ใน OrgTerms ยังไม่ลิงก์ไป modal (เมนูสร้างจาก navbar.js)
6. เว็บ dev แสดงชื่อผู้ใช้ครูเป็น monospace · DS ไม่มีฟอนต์ monospace จึงใช้ฟอนต์หลัก (ถ้าต้องการ = DS gap)
7. ห้องที่ไม่มีครูแสดง "ยังไม่ระบุ" แทน "-" ของเว็บ dev ให้ตรงกับหน้ากลุ่มเรียน
