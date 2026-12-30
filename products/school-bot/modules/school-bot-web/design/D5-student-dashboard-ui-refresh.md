---
module: school-bot-web
design: D5
covers: []
canvas: C2
updated: 2026-12-03
---

# D5 · Dashboard นักเรียน (/student) ปรับ UI ตาม DS School Bot Web (คง flow)

- ขอบเขต: ปรับผิวหน้า `/student` ของเว็บ dev ให้เป็นแบบเดียวกับ D4 ฝั่งครู · คง flow และเนื้อหาเดิม (ข้อความจากภาพที่ผู้ใช้ส่ง 2026-12-03) · ยังไม่มี R# (ข้ามขั้นตามที่ผู้ใช้สั่ง ดู INDEX "ข้ามขั้น 2026-12-03 (แก้ UI ก่อน flow)")
- Canvas: C2 https://claude.ai/artifact/CHSZF5fmfWpDPqH8ruN5aZ
- Artboard: `StudentDashboard.dc.html` (https://claude.ai/artifact/CHSZF5fmfWpDPqH8ruN5aZ#artboard-StudentDashboard · 1440×1300 · page Design · x 11200)
- Publish: C2 Version 38 · v 1796278095-2e9b (2026-12-03) · ก่อนหน้า Version 36 v 1796277705-c2c6
- DS: School Bot Web v18 (1796277994-c137) · `./sbw/bundle.css` บน C2 = `project/components/bundle.css` ของ DS v18 ไบต์ต่อไบต์ (22409 bytes · sha256 be91c095…fa55 ตรงกัน) · files {artifact,path} ถูกปฏิเสธ (C2 ต่างองค์กร) จึง `read` จาก DS แล้ว publish ไบต์เดิม · `./sbw/tokens.css` คงเดิม · bundle ใหม่ใช้ร่วมกับ artboard ฝั่งครูทุกอันบน C2: ค่า `role-action` ของบุคลากร = `action-primary` เดิม จึงไม่ควรเปลี่ยนหน้าตา (ยังไม่ได้ render ตรวจ)

## โครงหน้า

ราก `.sbw-page` + `data-role="student"` → NavBar → หัวข้อ + คำอธิบาย → กล่องแจ้งเตือน Lab ที่โรงเรียน → การ์ดสถิติ 4 → ปุ่ม 3 → การ์ด "แบบทดสอบของฉัน" → footer

## ค่าที่ใช้ (ชื่อ DS)

| ส่วน | DS |
|---|---|
| แถบบน | `sbw-nav` · ป้าย `sbw-nav__role` "นักเรียน" (`role-subtle` = robot-subtle #FFF3E6 + `role-text` = student-text #8F3500) · เมนูที่อยู่ "หน้าหลัก" `aria-current="page"` (`role-primary` = student-primary #EA5D09 + ตัวขาว · ข้อยกเว้น AA) · hover `role-primary-hover` #C74A00 · "ห้อง Lab" ปุ่ม dropdown `sbw-nav__chev` · ภาษา `sbw-segment` · ออกจากระบบ `sbw-btn--secondary` |
| โลโก้ | asset โลโก้บน C2 (`/_blob/2756841b…` เดียวกับ D4) สูง `logo-h` 32 |
| หัวข้อ | h1 28 · คำอธิบาย `text-secondary` |
| กล่องแจ้งเตือน | `Notice`: `sbw-notice` `role="note"` (พื้น `role-subtle` ขอบ `role-action` = ส้ม) · `sbw-notice__icon` (Lucide laptop) · `sbw-notice__title` · `sbw-notice__text` |
| การ์ดสถิติ | `sbw-stat` × 4 + `sbw-icon--orange` (book-open, flag, star, clipboard-check) · ตัวเลข `stat-number` 36 · ไม่เป็นลิงก์ (เว็บ dev ไม่มีลิงก์) |
| ปุ่ม | หลัก `sbw-btn--primary` "เปิดแผนที่ด่านบทเรียน" · รอง `sbw-btn--secondary` × 2 · ปุ่มหลัก/ลิงก์/`:focus-visible` ใช้ `role-action` = `student-primary-hover` #C74A00 (ขอบล่าง/hover `role-action-dark` #8F3500) จาก `data-role="student"` |
| แบบทดสอบของฉัน | `sbw-card` + `sbw-row` · ป้าย `sbw-status--wait` "รอทำ" · meta "ทำแล้ว 0 / 3 ครั้ง" · ปุ่ม `sbw-btn--secondary` "เริ่มทำควิซ" |
| footer | `Footer`: `<footer class="sbw-footer">` › `sbw-footer__in` › `sbw-footer__brand` (`sbw-footer__logo` โลโก้ asset + `sbw-footer__mode` "โหมดนักเรียน" · `sbw-footer__tag`) + `sbw-footer__copy` "สงวนลิขสิทธิ์ © 2026 SchoolBright" |
| ระยะ/กว้าง | `content-max` 1280 · `space-4/6/8/12` · จอ ≤640 ลด gutter เป็น `space-4` (ตาม D4) |

## DS gap

- DS gap (เดิม): NavBar บนจอแคบ (OQ151) · ธีมมืด

## Heuristics

H1 เมนูที่อยู่พื้นส้ม + ป้าย "นักเรียน" บอกว่าอยู่หน้าไหนในบทบาทไหน · H4 โครงเดียวกับ D4 ฝั่งครู (การ์ด สถิติ ปุ่ม) · H6 ป้าย "รอทำ" + จำนวนครั้งเห็นในแถว ไม่ต้องจำ · H8 ปุ่มนูนตัวเดียวต่อพื้นที่ · H10 กล่องแจ้งเตือนอธิบายว่าทำไมบางด่านทำที่บ้านไม่ได้

## WCAG AA

- ตัวขาวบน `student-primary` 3.5:1 = ข้อยกเว้นที่ผู้ใช้อนุมัติเฉพาะเมนูที่อยู่ (README DS)
- `student-text` บน `robot-subtle` 7.1:1 · `robot-text` #B85E00 บน `robot-subtle` (ไอคอน ไม่ใช่ข้อความ · ≥3:1) · `text-secondary` บน `surface` ผ่าน · `sbw-status--wait` ตัว `text-primary` บน `warning-bg` ผ่าน
- เป้ากด: เมนู `control-h` 44 · ปุ่ม `button-h` 48 · ปุ่มในแถว 48
- ใช้ `<a>`/`<button>` จริง · ไอคอน `aria-hidden` · ลิงก์โลโก้มี `aria-label` · section มี `aria-labelledby`
- state loading/error/empty: ใช้ `sbw-state`/`sbw-skeleton` ตาม artboard States ของ D4 (ยังไม่วาดแยกสำหรับหน้านี้)

## หมายเหตุ

- คำ "ควิซ" ในการ์ดสถิติ ปุ่ม และแถว คงตามเว็บ dev · OQ146 ยัง open (DS ใช้ "แบบทดสอบ" · หัวการ์ดและเมนูเป็น "แบบทดสอบ" อยู่แล้วตาม dev)
- การ์ดสถิติไม่ใส่ลิงก์ (เว็บ dev ไม่มี) · ลิงก์ปุ่มและเมนูยังเป็น `#` เพราะยังไม่มี artboard แผนที่ด่าน/แบบทดสอบฝั่งนักเรียน

## ข้อเสนอแนะ

- เติม `role-*` ให้ `sbw-btn--primary`, `.sbw-link`, `:focus-visible`, `sbw-tab` ใน DS แล้วหน้านี้จะเปลี่ยนเป็นส้มเองโดยไม่ต้องแก้ artboard
- เพิ่ม component notice ใน DS (พื้น `role-subtle`) ใช้ได้ทั้ง 2 บทบาท
- ทำ artboard แผนที่ด่าน/แบบทดสอบฝั่งนักเรียนต่อ เพื่อผูกลิงก์
