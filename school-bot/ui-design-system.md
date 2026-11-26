# UI Design System: school-bot (School Bot Studio)

เอกสารกลางสรุปจาก `design/design-taste.md`, `design/system/brief.md` และ `design/system/ds-build.md`

## 1. Brand & Tokens Foundation

- **CI แม่:** School Bot Studio ยึดโครงสร้างและสไตล์ของ **Arm Lab** เป็นต้นแบบร่วมทั้งระบบ (ห้ามสร้างสไตล์ใหม่แยกต่างหาก)
- **Theme:** Light theme (`background: #F4F7FB`), sidebar กว้าง `120` (กาง `264`, 5 รายการ ไม่มีหัวกลุ่ม/ตัวคั่น, ไม่มีโลโก้ใน sidebar), แถบหัวโลโก้ใช้ข้อความ `School Bot`
- **Typography (Thai):** `IBM Plex Sans Thai` (พร้อม fallback `Leelawadee UI`, `Tahoma`) — ใช้กฎภาษาไทยของโปรเจกต์แทนกฎ Title Case ภาษาอังกฤษ
- **Components หลักใน DS (v22):** `WindowBar`, `Sidebar`, `Button`, `DeviceStatus`, `JobName`, `Tab`, `Card` (`sb-card-media`), `FilterChip` (`sb-chips`/`sb-chip`), `Tag` (`sb-tag`), `GoalList` (`sb-goals`/`sb-goal`), `Skeleton` (`sb-skel`), `Banner` (`sb-banner-warn`), `Tooltip`, `Popover`, `Dialog`, `Toast`, `EmptyState`, `Focus`, `Cover`, `sb-actionbar`, `sb-notice`, `sb-check`

## 2. กฎ UX/UI สำคัญ (Approved Design Taste 1–19)

- **ต้องใช้งานได้จริง (No Static Fake):** การซูม, เลื่อน, เปลี่ยนชื่อ, ลาก-วาง ต้องคงขนาดและตำแหน่งเดิม (ไม่หด/ขยาย/ดีด)
- **ลดของรก & จัดกลุ่ม:** ปุ่มที่ทำงานเกี่ยวกันรวมเป็นกรอบเดียว, ไม่มีชิปแนะนำหรือกรอบที่ไม่จำเป็น, มีระยะหายใจไม่ชนขอบ
- **สถานะเริ่มต้นต้องนิ่ง:** เปิดหน้ามาต้องไม่อยู่ในโหมดกำลังทำงาน/จำลอง, แจ้งเตือนแบบ inline/ตอนกดสั่งรัน (ไม่ขึ้นแผงเตือนถาวร)
- **Confirm ใกล้จุดกด:** ใช้ popup ใต้ปุ่ม/แท็บที่กดแทน modal มืดทั้งจอเมื่อทำได้
- **Modal Scrim (`sb-scrim-lab`):** อะไรที่อยู่หลังฉากหลังมืดต้องกดไม่ได้ (`inert`) ยกเว้นแถบ nav ตามมติ OQ82/OQ83 — หากต้องกด "หยุด" ขณะ modal เปิด ให้ใส่ปุ่มหยุดไว้ใน modal เอง
- **วาดจริงไม่ตัดรูป:** shape เวกเตอร์ (เช่น ด่าน/node) ต้องวาดใหม่และใส่ข้อความจริงข้างใน ห้ามตัดภาพมาแปะ

## 3. UI States & Accessibility Gate

- **5 UI States บังคับทุกหน้าจอ:** `loading` (`Skeleton`/`sb-spin-sm`) · `empty` (`EmptyState`) · `error` (`sb-notice` error / `sb-banner-warn`) · `disabled` (`aria-disabled` + `off-bg`) · `success` (พร้อมสถานะอุปกรณ์หลุด `warning-strong` สำหรับ Lab)
- **Keyboard & Focus:** `sb-ring` / `sb-ring-inset` (รองรับ `prefers-reduced-motion` — `is-shake` ไม่สั่นและแสดง tooltip เหตุผลแทน), `Tab` วนใน dialog แล้วไป nav, คืน focus หลังปิด dialog, ผ่าน WCAG AA
