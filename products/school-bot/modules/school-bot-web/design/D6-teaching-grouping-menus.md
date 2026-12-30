---
module: school-bot-web
design: D6
covers: [R21, R22, R23, R7, R2]
canvas: C2
updated: 2026-12-03
---

# D6 เมนู "การสอน" + "จัดกลุ่มเรียน" (แยกจาก /management)

## Canvas
- C2 https://claude.ai/artifact/CHSZF5fmfWpDPqH8ruN5aZ · **publish Version 43 v 1796286216-1855** (2026-12-03 · canvas shared ด้วยลิงก์ ผู้ใช้อนุมัติ publish แล้ว OQ141)
- DS: School Bot Web v19 (1796278442-0772) · `sbw/bundle.css`, `sbw/tokens.css` บน C2 sha256 ตรง DS
- artboard ใหม่ (คอลัมน์ x 12800 / 14400 · ไม่แตะ artboard อื่น · Mgmt* เดิมเก็บไว้เทียบ):
  - `Teach.dc.html` การสอน แท็บเปิดด่าน & ตรวจงาน · ตัวเลือกกลุ่มร่วม (มี optgroup "Solo ของครู · Level N") · แถบเตือนผ่าน Level · ตารางด่าน + ปุ่มตรวจงาน
  - `TeachGrades.dc.html` แท็บคะแนน · ตารางคะแนน · ส่งเกรดทีละห้อง (ห้องที่ไม่มีสิทธิ์วิชา = ปุ่มปิดใช้ + เหตุผล)
  - `TeachRegroup.dc.html` หน้าต่างจัดกลุ่มคนที่ผ่าน Level (เข้ากลุ่มที่มีอยู่ / สร้างกลุ่มใหม่ / Solo ของครู · แสดงเฉพาะกลุ่ม Level ปลายทาง)
  - `TeachEmpty.dc.html` state ว่าง ครูยังไม่มีกลุ่ม → ปุ่ม "ไปที่จัดกลุ่มเรียน"
  - `Grouping.dc.html` จัดกลุ่มเรียน แท็บกลุ่มเรียน: คิวรอจัดกลุ่ม (ทางเดียวเข้ากลุ่ม) + แถบจัดกลุ่มตามห้อง (ตัวอย่างผลแยก "ห้อง · Level N" ก่อนยืนยัน) + ตารางกลุ่ม (ปิดกลุ่มปิดใช้เมื่อมีงานรอตรวจ + เหตุผล · Solo ไม่มีปุ่มปิด · ไม่มี "เพิ่มสมาชิก")
  - `GroupingStudents.dc.html` แท็บนักเรียน: Level, กลุ่ม, "พร้อมเลื่อน · แนะนำให้จบงานก่อน", ปรับ Level ปิดใช้เมื่อมีงานด่านบังคับรอตรวจ, เด็กกลุ่มครูอื่น "ดูได้อย่างเดียว · ครูกลุ่ม B เป็นผู้ปรับ", ชื่อลิงก์ไป /organization, "ยกเลิก Level นี้" เฉพาะผู้ดูแล (เมนู ⋯ danger · annotation)
- note `noteD6` บน canvas

## ค่าที่ใช้ (DS School Bot Web เท่านั้น · ไม่มีค่าใหม่)
| องค์ประกอบ | DS |
|---|---|
| แถบบน | `NavBar` (`sbw-nav` บุคลากร) |
| แท็บ 2 แท็บต่อเมนู (เปลี่ยน URL) | `Tabs` แบบ `<nav>` + `a.sbw-tab[aria-current]` · ป้ายจำนวนคิว `sbw-badge--warn` |
| ตัวเลือกกลุ่ม / กลุ่มปลายทาง | `Form` `sbw-field` + `sbw-select` (`optgroup` ของ native select) |
| แถบเตือน | `Notice` (`sbw-notice`, `role="note"`) |
| ตาราง | `Table` (`sbw-table-wrap`, `sbw-table`, `sbw-table__meta`) |
| ปุ่ม | `Button` primary / secondary / ghost · ปิดใช้ `sbw-btn[disabled]` (opacity .5) + `sbw-hint` + `aria-describedby` |
| ปุ่มท้ายแถว | `RowActions` (`sbw-rowact`) |
| สถานะ | `StatusBadge` on (เปิดแล้ว/เปิดเรียนอยู่) · off (ยังไม่เปิด/ยังไม่ส่ง) · wait (รอจัดกลุ่ม) |
| Level | `Badge` `sbw-badge--level` · จำนวน `sbw-badge` / `--zero` / `--warn` |
| หน้าต่าง | `Modal` `sbw-overlay` + `sbw-modal--md` · วิธีจัด `sbw-segment` (`aria-pressed`) · `sbw-check` |
| state ว่าง | `State` `sbw-state` ในการ์ด `sbw-card` |
| ค้นหา | `sbw-search` + `sbw-input` |
| ระยะ/ตัวอักษร | `space-*`, `content-max`, h1 28 / h2 20 / lead 14 (เท่า artboard D4) |

## DS gap (OQ189 · open · ไม่เติมค่า)
- DS gap: ปุ่มการกระทำใน `Notice` ("จัดกลุ่ม", "ยืนยันจัดกลุ่มตามห้อง") · ใช้ที่ Teach, Grouping · ใกล้เคียงที่สุดใน DS: `Notice` + `Button` (ไม่มีตำแหน่ง/ระยะ)
- DS gap: ตัวเลขคิวบนเมนู NavBar · ใช้ที่ NavBar ทุก artboard · ใกล้เคียงที่สุดใน DS: `sbw-badge--warn` ของ `Tabs`
- DS gap: สถานะ "พร้อมเลื่อน" · ใช้ที่ GroupingStudents · ใกล้เคียงที่สุดใน DS: `StatusBadge` (ไม่มีความหมายนี้) → แสดงเป็น `sbw-hint` ชั่วคราวเป็นข้อความเท่านั้น
- DS gap: ด่านล็อก "รอครูจัดกลุ่ม" ฝั่งนักเรียน · ใช้ที่หน้านักเรียน (ยังไม่ทำ artboard) · ใกล้เคียงที่สุดใน DS: `Notice` บทบาทนักเรียน
- ไม่เป็น gap: ชิป "รอจัดกลุ่ม(ใหม่)" = `sbw-status--wait` · ตัวเลือก Solo = `optgroup` ใน `sbw-select` · ปุ่มปิดใช้พร้อมเหตุผล = ตาม Button README

## Heuristics
H1 (ป้ายจำนวนคิว/งานรอตรวจ, สถานะ) · H2 (คำ "รอจัดกลุ่ม", "Solo ของครู · Level N") · H3 (ยกเลิก/ปิดหน้าต่าง) · H4 (ใช้ Tabs/RowActions/Notice แบบเดียวกับ D4) · H5 (ปุ่มปิดใช้ + เหตุผลแทนการกดแล้ว error · 1 กลุ่ม = 1 Level กรองปลายทาง) · H6 (ตัวเลือกกลุ่มเลือกครั้งเดียวใช้ 2 แท็บ) · H8 (2 แท็บต่อเมนู) · H10 (state ว่างบอกทางไปต่อ)

## WCAG AA
- ปุ่ม `button-h` 48 / `control-h` 44 / `sbw-check` 44 ≥ 44px
- ปุ่มปิดใช้: ไม่อยู่ในเกณฑ์ contrast (1.4.3 ยกเว้น inactive) · เหตุผลเป็นข้อความ `text-secondary` ผูก `aria-describedby`
- สถานะทุกจุดมีข้อความ ไม่พึ่งสี (1.4.1) · แท็บใช้ `aria-current="page"` · หน้าต่าง `role="dialog" aria-modal` + `aria-labelledby` · checkbox ในตารางมี `aria-label` รายชื่อ · ช่องค้นหามี `aria-label`
- ยังไม่ได้ตรวจ: render/screenshot, ลำดับ focus จริง, จอ 1024 / แคบ

## ข้อเสนอแนะ
- ตัดสิน OQ190 (ตำแหน่ง 2 เมนูใน NavBar + เลิก /management เดิม) แล้วปรับ NavMenus และ Main (ลิงก์ "รอจัดกลุ่ม")
- R2: เมนูทั้งสองไม่มีตัวกรองปี/เทอม/ห้อง ใช้ตัวเลือกกลุ่มแทน (ตาม R2 ที่แก้)
- R7/R23: ขอบเขตเห็นข้อมูลแสดงเป็นคำอธิบายใต้หัวหน้า · มุมมองผู้ดูแล (เห็นทั้งโรงเรียน, ตั้งครูประจำกลุ่ม, ยกเลิก Level) ยังไม่มี artboard แยก
- หน้านักเรียนด่านล็อก รอ OQ189 (4)
