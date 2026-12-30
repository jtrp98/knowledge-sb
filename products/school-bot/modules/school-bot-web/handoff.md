---
module: school-bot-web
updated: 2026-12-03
---

# Handoff: D4 ปรับ UI เว็บ School Bot ฝั่งครู (คง flow เดิม)

## ขอบเขต (ผู้ใช้ตัดสิน 2026-12-03)

- **อยู่ในรอบนี้:** ปรับผิว UI หน้าเว็บ dev ฝั่งครู (บุคลากร) ตาม DS School Bot Web · **flow, API, ข้อมูล และลำดับขั้นคงเดิมทุกอย่าง** · ยังไม่มี R# (D4 `covers: []` · แก้ `system/audit.md` AU37)
- **ไม่อยู่ในรอบนี้:**
  - flow นักเรียนใหม่ → Level → กลุ่ม (AU29–AU31, OQ130–OQ132, OQ140) · ฟอร์มสร้างนักเรียนยังไม่มีช่องห้อง/Level ตามเว็บ dev เดิม
  - ฝั่งนักเรียน (OQ143–OQ148) · สีบทบาทนักเรียน `data-role="student"`
  - NavBar จอแคบ < 1024 (DS gap · OQ151 รอเติม DS) · ธีมมืด (DS gap)
  - แยก /management เป็นเมนูสอน/จัดการ (OQ155–OQ162)
  - modal นำเข้าสมาชิกห้อง CSV (OQ175) → คง UI เดิมของเว็บ dev (ใช้ component DS)
- **ตัดสินแล้ว OQ179 (ผู้ใช้ 2026-12-03): dev คงพฤติกรรมเดิมของเว็บ dev ใช้เฉพาะหน้าตาจาก C2** (เดิม: OQ179 เนื้อหา modal สมาชิกห้อง/ครูห้อง ที่อนุมาน (ขัดกับเว็บ dev ให้ยึดเว็บ dev) · · OQ180 เทอมตัวอย่างใน modal (ข้อมูลตัวอย่าง ไม่กระทบ dev) · (ตัดสินแล้ว 2026-12-03: OQ178 กล่องเปลี่ยนเทอมตามเว็บ dev + checkbox คัดลอกโครงสร้างกลุ่ม ติ๊กค่าเริ่ม · OQ174 แท็บที่เปลี่ยน URL = ลิงก์ + `aria-current="page"` (DS v19) · OQ176 สรุปก่อนยืนยัน/ป.6 จบการศึกษา · OQ177 ป้าย MasterCode "211 · ระดับ 1 (ป.1)" · OQ163 component อนุมัติแล้ว · OQ164 ใช้ token `border-input`)

## Canvas และ DS

- C2 https://claude.ai/artifact/CHSZF5fmfWpDPqH8ruN5aZ · **ล่าสุด Version 42 v 1796280077-d9c1** (รอบ 13 OQ180: ข้อมูลตัวอย่างเทอมปลายทาง = ภาคเรียนที่ 1 / 2570 ใน OrgTerms (แถวใหม่ 2570/1 รอดำเนินการ + ⋯ เปลี่ยนเป็นเทอมปัจจุบัน), OrgTermSwitch, OrgRoomPromote · ค่าตัวอย่าง ไม่ใช่ logic) · Version 41 v 1796279824-b8bb (รอบ 12 OQ178 OrgTermSwitch) · **Version 39 v 1796278770-b27a** (รอบ 11: DS v19, แท็บเป็นลิงก์ + `aria-current` ทุก artboard, OrgRoomPromote ตาม OQ176 · review รอบแรก v 1796270406-068b สูง 0 · **review ครั้งที่ 2 (2026-12-03) ที่ Version 39: สูง 0 · กลาง 2 (OQ178, OQ179) · ต่ำ 6** ครอบคลุม modal ใหม่ 4 ตัวและการเปลี่ยนรอบ 9–11)
- DS "School Bot Web" https://claude.ai/artifact/JUEkztsTaGk9ApKEMuPGqN · **v19 `1796278442-0772`** (ไฟล์บน C2 sha256 ตรง DS: bundle.css `b90829e0…`, tokens.css `13a5f56d…`, tokens.json `6798dd2e…` · Footer/Notice จาก v18 อยู่ใน bundle · D4 ใช้ `sbw-notice` ใน OrgRoomPromote เท่านั้น)
- **dev ใช้ไฟล์จาก DS โดยตรง:** `project/tokens.css` (ตัวแปร `--<token>`) + `project/components/bundle.css` (คลาส `sbw-*`) · ฟอนต์ IBM Plex Sans Thai 400/500/600/700 · ไอคอน Lucide stroke 2.4 ขนาด `icon` · โลโก้ `school-bot-logo.png` จาก asset DS สูง `logo-h` 32
- ไม่คัดลอก HTML จาก canvas · อ้างชื่อ token/component เท่านั้น · ห้ามใส่ hex ในโค้ดหน้า
- DS gap ที่ยังไม่ปิด: ธีมมืด, NavBar จอแคบ (ทั้งคู่นอกขอบเขตรอบนี้ตามผู้ใช้สั่ง)

## แผนผัง artboard ↔ route เว็บ dev

| Artboard (C2 `project/`) | Route / ส่วน | Component DS หลัก |
|---|---|---|
| `Main.dc.html` | `/dashboard` | NavBar, `sbw-btn--primary/--secondary`, `sbw-stat` ×4, `sbw-card` + `a.sbw-row`, `sbw-badge--level/--warn/--zero`, `sbw-tile`, `sbw-icon--*`, `sbw-link` |
| `Management.dc.html` | `/management` แท็บกลุ่มเรียน | `sbw-tabs`, `sbw-segment` (ตัวกรองสถานะ), `sbw-table`, `sbw-rowact` |
| `MgmtQueue.dc.html` | `/management` แท็บลงทะเบียน & รอจัดกลุ่ม | `sbw-select`, `sbw-check`, `sbw-status--wait/--on/--off`, `sbw-table`, `sbw-rowact` |
| `MgmtProgress.dc.html` | `/management` แท็บเปิดด่าน & ตรวจงาน | `sbw-table`, `sbw-badge`, `sbw-rowact` |
| `MgmtGrades.dc.html` | `/management` แท็บคะแนน & ส่งเกรด | `sbw-table .num`, `sbw-btn--primary` |
| `MgmtCreateGroup.dc.html` | modal สร้างกลุ่มเรียนใหม่ | `sbw-modal` (sm), ฟอร์ม |
| `MgmtMembers.dc.html` | modal สมาชิกกลุ่มเรียน | `sbw-modal--lg`, `sbw-check`, `sbw-table` |
| `Organization.dc.html` | `/organization` แท็บนักเรียน | `sbw-search`, `sbw-segment`, `sbw-badge` (โควตา), `sbw-table`, `sbw-rowact` |
| `OrgAddStudent.dc.html` | modal สร้างบัญชีผู้ใช้ใหม่ | `sbw-modal--md`, ฟอร์ม 2 คอลัมน์, `sbw-error` + `aria-invalid` |
| `OrgTeachers.dc.html` | `/organization` แท็บครู | `sbw-search`, `sbw-select`, `sbw-table` |
| `OrgAddTeacher.dc.html` | modal เพิ่มครู | `sbw-modal--md` |
| `OrgRooms.dc.html` | `/organization` แท็บห้องระดับชั้น | `sbw-select`, `sbw-rowact` + `sbw-rowact__more` + `sbw-menu` (⋯: ครู, แก้ไข) |
| `OrgAddRoom.dc.html` | modal เพิ่มห้องระดับชั้น | `sbw-modal` (sm) |
| `OrgTerms.dc.html` | `/organization` แท็บปีเทอม | `sbw-table`, `sbw-rowact` (แก้ไข + ⋯ เปลี่ยนเป็นเทอมปัจจุบัน · `sbw-menu__item` ปกติ ไม่ใช่ danger · OQ154) |
| `OrgAddTerm.dc.html` | modal สร้างภาคเรียนใหม่ | `sbw-modal--md` |
| `OrgTermSwitch.dc.html` | modal ยืนยันเปลี่ยนเป็นเทอมปัจจุบัน (เปิดจาก ⋯ แถวปีเทอม · OQ154) | `sbw-modal` (sm), `aria-describedby`, หัว "ยืนยันเปลี่ยนเทอมปัจจุบัน" · ข้อความเดิมเว็บ dev · `sbw-notice` ห่อ `sbw-check` (checked ค่าเริ่ม) คัดลอกโครงสร้างกลุ่มเรียนและสมาชิก (OQ178) · ยกเลิก `--secondary` / ยืนยัน `--primary` (ไม่ใช้ส้มของเว็บ dev · ไม่ใช้สีแดง) · **artboard รอบ 12 publish แล้ว Version 41 v 1796279824-b8bb (ผู้ใช้อนุมัติ 2026-12-03)** |
| `OrgRoomMembers.dc.html` | modal สมาชิกห้อง (ปุ่ม "สมาชิก" รายแถว) | `sbw-modal--lg`, `sbw-check`, ปุ่ม `disabled` + `sbw-hint`, `sbw-table`, `sbw-rowact`, `sbw-badge--level` · เนื้อหาอนุมาน OQ179: พฤติกรรมยึดเว็บ dev (ขัดเว็บ dev ให้ยึดเว็บ dev) |
| `OrgRoomPromote.dc.html` | modal เลื่อนระดับชั้นตาม MasterCode (ปุ่ม "เลื่อนระดับชั้น" แถบเครื่องมือ OrgRooms) · C2 Version 39 · ผ่าน review ครั้งที่ 2 · `sbw-notice` ที่อัปเดตตามการเลือกให้ใช้ `role="status"` (artboard ใส่ `role="note"`+`aria-live`) · การ์ด annotation ข้าง modal เป็นโน้ต ไม่ใช่ UI · เทอมปลายทางในตัวอย่าง (1/2569) เป็นค่าตัวอย่าง ของจริงคือเทอมถัดไปที่ผู้ใช้เลือก | `sbw-modal--lg`, `sbw-field`/`sbw-label`/`sbw-select` (เทอม 2 + MasterCode 6), `fieldset`+`legend`, `sbw-check`, `sbw-table__meta`, ปิด `--secondary` / ยืนยัน `--primary` (ไม่ใช้ส้ม) · `sbw-notice` (role=note, aria-live=polite) สรุป "จะเลื่อน N กลุ่ม · นักเรียน N คน ไป <เทอมปลายทาง>" + บรรทัด ป.6 จบการศึกษา (OQ176) · ป.6: `sbw-hint` ในแถวกลุ่มและแทน select MasterCode 216 · ไม่ได้เลือกกลุ่ม/เลือกเฉพาะ ป.6 = ปุ่มยืนยัน disabled · หลังยืนยัน `sbw-toast--success`/`--error` (annotation บน artboard) · ป้ายรหัส OQ177 ยืนยันแล้ว |
| `OrgRoomTeacher.dc.html` | modal ครูผู้รับผิดชอบห้อง (⋯ "ครู") | `sbw-modal` (sm), `sbw-select` + `sbw-hint` · OQ179: พฤติกรรมยึดเว็บ dev (ครู 1 คน/ห้อง, "ยังไม่ระบุ" ล้างได้) |
| `Curriculum.dc.html` | `/curriculum` | `sbw-tabs`, `sbw-select` (Level), `sbw-state` |
| `CurriculumSchool.dc.html` | `/sandbox` | `sbw-card`, `sbw-status--on/--off` |
| `Quizzes.dc.html` | `/quizzes` | `sbw-btn--primary`, `sbw-check`, `sbw-card` |
| `States.dc.html` | state ร่วมทุกหน้า | `sbw-state`, `sbw-state--error`, `sbw-skeleton`, `sbw-toast--success/--error`, ปุ่ม `disabled` + `sbw-hint` |
| `NavMenus.dc.html` | NavBar mega menu (ไม่ใช่หน้า) | `sbw-nav__panel/aside/cards/card/here` |

ไม่มี artboard (คง UI เดิมของ dev แต่ใช้ component DS): `/foundation`, `/install`, `/block-lab-tutorial`, `/robox`, modal นำเข้าสมาชิกห้อง CSV (OQ175 · ส่วนเลื่อนระดับชั้นได้ข้อมูลจากภาพเว็บ dev แล้ว → `OrgRoomPromote`)

## Layout

- หน้า `sbw-page` พื้น `page-bg` · เนื้อหา max `content-max` 1280 กลางจอ · padding `space-12` บน/ล่าง `space-8` ข้าง (≤640px: `space-4`) · ระยะระหว่างส่วน `space-8` (Dashboard) / `space-6`
- ออกแบบที่ 1440 · รองรับ ≥1024 · ต่ำกว่า 1024 ยังไม่มีแบบ NavBar
- การ์ดสถิติ: grid `auto-fit minmax(240px,1fr)` gap `space-4` สูงเท่ากัน ไม่มีข้อความย่อย · 2 คอลัมน์การ์ด `minmax(380px,1fr)` · tile `auto-fill minmax(260px,1fr)`
- หัวข้อ `h1` 28/700 · `h2` 20/700 · ตัวเลขสถิติ 36/700 · เนื้อหา 16 · เล็ก 14 (ตามสเกลใน DS README)

## Token ที่ใช้ (DS v19 · token เท่า v17)

สี: `page-bg`, `surface`, `off-bg`, `hover-bg`, `border`, `border-subtle`, `border-input` #8792A5 (ขอบ `sbw-input`/`sbw-select` · OQ164), `text-primary`, `text-secondary`, `action-primary`, `action-primary-dark`, `action-primary-subtle`, `action-robot` (จุดหน้าป้าย Level เท่านั้น), `robot-subtle`, `robot-text`, `group`, `group-bg`, `warning-bg`, `success-bg`, `success-text`, `danger-bg`, `danger-text`, `overlay`, `role-*` (บุคลากร = action-primary ชุด) · ระยะ `space-1`…`space-12` · มุม `radius-sm/md/lg/pill` · เงา `shadow-card`, `shadow-card-hover`, `shadow-modal` · ขนาด `control-h` 44, `button-h` 48, `input-h` 44, `table-row-h` 56, `topbar-h` 64, `icon-box` 40, `icon` 20, `modal-sm/md/lg` 480/640/880, `content-max` 1280

## State

- ปุ่ม: ปกติ / hover / active (primary ยุบขอบล่าง) / focus-visible / `disabled` + เหตุผลใกล้ปุ่ม (`aria-describedby`) · ปุ่มนูน (`--primary`) 1 ตัวต่อพื้นที่
- NavBar เมนู: ปกติ / hover / `aria-expanded="true"` / `aria-current="page"` (พื้น `role-primary`) · แผงเปิดทีละเมนู · Esc/คลิกนอกปิด · Esc คืนโฟกัสปุ่ม · การ์ดหน้าปัจจุบัน `aria-current` + ข้อความ "ปัจจุบัน"
- รายการที่ควรติดตาม (Dashboard): แสดงเฉพาะข้อที่ค่า > 0 (`sbw-badge--warn`) · ทุกข้อเป็น 0 → "ไม่มีรายการที่ต้องติดตาม" · artboard แสดงครบ 4 ข้อเป็นตัวอย่างเท่านั้น
- ตาราง/รายการ: ว่าง · ค้นหาไม่เจอ (ปุ่มล้างการค้นหา) · กำลังโหลด (skeleton `aria-busy`) · ผิดพลาด (ปุ่มลองอีกครั้ง) · ปรับคำตามหน้า (`States.dc.html`)
- ฟอร์ม: ผิดพลาด `aria-invalid="true"` + `sbw-error` บอกวิธีแก้
- ผลการกระทำ: `sbw-toast--success` (`role="status"`) / `--error` (`role="alert"`)
- RowActions: 1 ปุ่มหลัก + ⋯ เมื่อมีมากกว่า 1 งาน · แถวงานเดียวไม่มี ⋯ · เมนู Esc/คลิกนอกปิด โฟกัสกลับ ลูกศรขึ้นลง · เมนูไม่ถูกตารางตัด

## ข้อความ

ใช้ข้อความตาม artboard ทุกตัว (คำกลางตาม OQ142 / DS README): "แบบทดสอบ" (ไม่ใช้ "ควิซ") · "รอจัดกลุ่ม" · "กลุ่มเรียน" · Sandbox → "ของโรงเรียน" · ส่วนกลาง → "หลักสูตรกลาง" · Solo → "ให้เรียนอิสระ" · รอจับกลุ่ม → "รอจัดกลุ่ม" · ย้ายออกเข้าคิว → "ย้ายไปรอจัดกลุ่ม" · Equal weight (default) → "น้ำหนักเท่ากันทุกด่าน (ค่าเริ่มต้น)" · CourseRun → "รอบส่งเกรด" · GradeBook → "สมุดคะแนน SchoolBright" · เหตุผลอังกฤษ → "ครูปรับ Level จาก 1 เป็น 2" · ป้ายชนิดด่าน sandbox/arm → "หลักสูตรโรงเรียน"/"Arm Lab" · ตัดวงเล็บ Study Groups / Regroup Queue · ห้องที่ไม่มีครู → "ยังไม่ระบุ" · ข้อความ hint สีเทาในกรอบ artboard ที่ขึ้นต้นด้วย "ฟอร์มเท่ากับเว็บ dev…", annotation และ sticky `noteTerms` เป็นโน้ตสำหรับ dev ไม่ใช่ข้อความหน้าจอ

## a11y

- Landmark: `<header>` > `<nav aria-label="เมนูหลัก">` · `<main>` · `lang="th"` (สลับเป็น `en` เมื่อเลือก EN)
- ลำดับโฟกัส: โลโก้ → เมนู หลักสูตร/ชั้นเรียน/ห้อง Lab (แผงอยู่ต่อจากปุ่มใน `li`) → TH/EN → ออกจากระบบ → h1/ปุ่มหัวหน้า → แท็บ → ตัวกรอง → ตาราง (ปุ่มรายแถว) 
- แท็บที่เปลี่ยน URL (`/management`, `/organization`, `/curriculum`↔`/sandbox`): `<nav class="sbw-tabs" aria-label>` + `<a class="sbw-tab" href>` แท็บของหน้าปัจจุบันใส่ `aria-current="page"` · ไม่ใช้ role=tab/tabpanel ไม่มีปุ่มลูกศร (ใช้ Tab ปกติ) ตาม Tabs README DS v19 (OQ174)
- `sbw-segment`: `role="group"` + `aria-label` · ปุ่ม `aria-pressed`
- Accessible name: โลโก้ลิงก์ `aria-label="School Bot หน้าแรก"` + `img alt=""` · ปุ่มปิด modal `aria-label="ปิด"` · ปุ่ม ⋯ และปุ่มรายแถว `aria-label` ต่อชื่อแถว (เช่น "ปรับ Level ภูมิ รักเรียน" · artboard MgmtQueue ใส่แล้ว) · ช่องค้นหา `aria-label` · ทุกช่อง `<label for>` · ไอคอนประกอบ `aria-hidden="true"`
- Modal: `role="dialog" aria-modal="true" aria-labelledby` · ขังโฟกัส · Esc ปิด · คืนโฟกัสปุ่มเปิด · เนื้อหาหลัง modal `inert` ทั้ง header และ main
- Focus ring: `:focus-visible` 3px `action-primary` (มาจาก bundle อย่าปิด)
- Contrast: ผ่านทุกคู่ข้อความ (ตาราง review) · ขอบช่องกรอกใช้ `border-input` (DS v17 · OQ164) · `sbw-segment` สูง 36px (ผู้ใช้คงไว้ OQ142)
- `prefers-reduced-motion` ปิด transition/skeleton (มีใน bundle)

## Edge case

- ตัวเลขบน Dashboard ต้องมาจากแหล่งเดียวกับหน้าปลายทาง (artboard: นักเรียน 9 · กลุ่ม 2 · รอจัดกลุ่ม 2 · กลุ่ม A 5 คน · ฉบับร่างหลักสูตร 1 = "ตอง Test")
- prototype: ⋯ "ครู" และ "เปลี่ยนเป็นเทอมปัจจุบัน" ยังไม่ลิงก์ไป modal และปุ่ม "สมาชิก" ลิงก์เฉพาะแถว ป.1/1 · ของจริงทุกแถวเปิด modal ตามผังด้านบน
- เลื่อนระดับชั้น: ป.6 จบการศึกษา ไม่สร้างกลุ่มใหม่ · ไม่เลือกกลุ่ม/เลือกเฉพาะ ป.6 = ปุ่มยืนยัน disabled · ล้มเหลว = toast error คง modal
- ปลายทางการ์ดสถิติ: นักเรียนทั้งหมด → `/organization` แท็บนักเรียน · กลุ่มเรียนที่เปิดสอน → `/management` แท็บกลุ่มเรียน (ตัวกรองเปิดเรียนอยู่) · หลักสูตรพร้อมสอน → `/curriculum` (artboard แก้ให้ตรงแล้ว) · ตัวเลขทุกจุดตรงกับข้อมูลจริง (หลักสูตรใช้งานอยู่ 1 · ฉบับร่าง 1) · แบบทดสอบที่เผยแพร่ → `/quizzes`
- รายการที่ควรติดตาม: รอจัดกลุ่ม → `/management` แท็บลงทะเบียน & รอจัดกลุ่ม · ไม่ได้ระบุครู → `/management` · หลักสูตรฉบับร่าง → `/sandbox` · แบบทดสอบฉบับร่าง → `/quizzes`
- ข้อความยาว: ปุ่ม/ป้าย `white-space:nowrap` · ตารางเลื่อนแนวนอนใน `sbw-table-wrap` · รองรับ EN ยาวขึ้น
- โควตาบัญชี (A3) แสดงเหมือนกันทุกแท็บของ /organization
- ชื่อด่าน 2–4 ใน MgmtProgress เป็นตัวยึด ใช้ข้อมูลจริง · เว็บ dev ติดป้าย arm ให้ด่าน Block Lab ให้ตรวจข้อมูล
- กล่องหลักสูตรกลางในคิวมีปุ่ม "จัดกลุ่มเริ่มต้นอัตโนมัติ" (`sbw-btn--secondary`) แสดงเมื่อมีนักเรียนในหลักสูตรกลาง
- เนื้อหาเมนู NavBar ทำจากข้อมูลชุดเดียว (`navbar.js` ของ canvas เขียนซ้ำเพื่อ prototype เท่านั้น)
- ชื่อผู้ใช้ใช้ฟอนต์หลัก ไม่ใช้ monospace (OQ143 บรรทัด design)

## OQ ที่ยังเปิด (เกี่ยวกับรอบนี้)

OQ175 (นำเข้า CSV · คง UI เดิมเว็บ dev) · ตอบแล้ว: OQ180 (เทอมตัวอย่าง 1/2570 · Version 42), OQ179 (เนื้อหา modal สมาชิกห้อง/ครูห้อง · พฤติกรรมยึดเว็บ dev), OQ178 (กล่องเปลี่ยนเทอม), OQ174 (ARIA แท็บ · DS v19), OQ176, OQ177 (OrgRoomPromote) · OQ151 (NavBar จอแคบ · ตอบแล้ว รอเติม DS · นอกรอบ) · นอกรอบ: OQ130–OQ132, OQ140, OQ143–OQ148, OQ157–OQ162
