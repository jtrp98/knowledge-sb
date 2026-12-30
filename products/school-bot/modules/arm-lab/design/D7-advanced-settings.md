---
module: arm-lab
design: D7
covers: [R19, R17]
canvas: C3
updated: 2026-12-11
---

# D7 ตั้งค่าขั้นสูงและเสียง (BT-122)

- Artboard: `canvas/C3-armlab-redesign/index.html` (เมนู ☰ → "ตั้งค่าขั้นสูง" · ฟังก์ชัน `advDlg`)
- Publish: ไม่ publish (C3 เป็น HTML ในเครื่อง) · ยังไม่ได้เปิดดู render
- DS: DS เดียวกับ D6 (`ds/bundle.css` คลาส `sb-*` ที่ C3 ใช้อยู่)
- อ้างอิง: `backlog/BT/2026-12-10_armlab-advanced-setting_BT-122/case1.md`, `case1-2.png`

## สิ่งที่ทำ
1. เมนู ☰ กลุ่ม "ตั้งค่า": ตัด "เสียงตอนเปลี่ยนท่า" · เพิ่ม "ตั้งค่าขั้นสูง" (ไอคอน `cog`, sub "เสียง")
2. Modal "ตั้งค่าขั้นสูง": หัว + ✕ (ไม่มีปุ่มบันทึก) · หัวข้อ "เสียง" · สวิตช์หลัก "เสียงทั้งหมดของ Arm Lab" · ย่อย 3 ตัว (ตอนตั้งค่าหุ่น / ตอนรันหุ่น / จอยสติ๊ก) · ปิดหลัก → ย่อยแสดงปิดและ disabled · เปิดหลักกลับ → ย่อยคืนค่าเดิม (รอ OQ168 (4)) · ข้อความ "เสียงแจ้งเตือนเปิดเสมอ" + ไอคอน `lock`
3. เปลี่ยนค่ามีผลทันที · Esc ปิด (ตาม R17 handler เดิม) · โฟกัสเริ่มที่ ✕ คืนโฟกัสที่ปุ่ม ☰ เมื่อปิด

## ค่าที่ใช้ (DS)
| ส่วน | DS |
|---|---|
| modal | `sb-scrim sb-scrim-lab`, `sb-dialog`, `sb-dialog-head`, `sb-dialog-title` |
| ปุ่ม ✕ | `sb-ibtn` (`control-sm`) + ไอคอน `x` |
| หัวข้อ "เสียง" | `sb-card-title` |
| สวิตช์ | `sb-switch` + `sb-switch-track` (ปิดใช้ `input:disabled` + `.is-disabled`) · คำอธิบาย `sb-card-meta` |
| แถวย่อย | `sb-switch-group` (เยื้อง + เส้นกลุ่มซ้าย) |
| เสียงแจ้งเตือน | `sb-notice` + ไอคอน `lock` |

## DS gap
ไม่มี DS gap · 3 ข้อเดิม (switch, สถานะปิดใช้, แถวย่อย) ปิดแล้ว: DS เติม `sb-switch` / `sb-switch-group` ตาม OQ168 answered (2026-12-11) · OQ168 (4) คืนค่าเดิม · (5) เริ่มเปิด จำต่อเครื่อง (ตรงกับแบบ)

## Heuristics / HIG / WCAG AA
- H1 สถานะเห็นทันที (ติ๊ก = เปิด) · H5 ปิดหลักแล้วกดย่อยไม่ได้ กันสับสน · H3 ปิดด้วย ✕/Esc · H4 ใช้ `sb-dialog` แบบเดียวกับ dialog อื่น · H6 คำอธิบายใต้แต่ละแถว
- WCAG: แถว `sb-switch` สูง >= `control-sm` (44) · คอนทราสต์รางตาม README Switch (6.0:1 / 5.3:1) · ✕ `sb-ibtn` 44×44 มี `aria-label="ปิด"` · `role="switch"` + `aria-describedby` · โฟกัสใช้ `focus-visible` ของ DS · contrast ใช้สีข้อความของ DS (ยังไม่ได้วัดจริง) · 

## ข้อเสนอแนะ
- แหล่งเสียง (คอม/บอร์ด) รอ OQ167 · เสียงเตือนซ้ำ ≤1 ครั้ง/วิ เป็นพฤติกรรม ไม่มี UI
