---
module: name-history (ประวัติชื่อ-สกุลนักเรียน)
updated: 2026-11-27
status: proposed
depends_on: [students]
---

# name-history (ประวัติชื่อ-สกุลนักเรียน) (สารบัญ module)

เป้าหมาย: บันทึก/แก้ประวัติการเปลี่ยนชื่อ-สกุลนักเรียน + ฟิลด์ชื่อกลาง (TOR 5.2.1 ข้อ 1.5, 1.2.1) บน SB เว็บใหม่

## ไฟล์ (อ่านเฉพาะที่งานต้องใช้)

| ไฟล์ | อ่านเมื่อ |
|---|---|
| requirements.md | ต้องรู้ว่าต้องทำอะไร (R#, กฎ, edge case) |
| oq.md | ต้องรู้ว่ามีอะไรยังไม่ตัดสิน |
| feasibility.md | ตรวจ logic / ดูเงื่อนไขจาก role 2 |
| design/ | แก้หรือตรวจ design (เลือกไฟล์ D# จากตาราง Design) |
| review.md | ดูผลตรวจ |
| handoff.md | ส่งต่อ dev (มีเมื่อทำ handoff แล้ว) |

## Canvas

สร้าง canvas: session หลักเท่านั้น · ไม่มี C# ที่ใช้ได้ → ถามผู้ใช้ก่อนเริ่มงานทุกครั้ง  · สิทธิ์: private / shared (shared ต้องได้รับอนุมัติก่อน publish)

| ID | ชื่อ | ลิงก์ | สิทธิ์ | ใช้กับ |
|---|---|---|---|---|
| C1 | (ไม่ใช้ต่อ · เก็บเป็นอ้างอิง แทนด้วย C2 ตามผู้ใช้สั่ง 2026-11-27) Figma: name-history (หน้าข้อมูลนักเรียน SB เว็บใหม่) | https://www.figma.com/design/cYfFMBQpfh8HRfYhaZqCkM · fileKey `cYfFMBQpfh8HRfYhaZqCkM` | private | D1 (R1, R2) · page `0:1` "Design" · artboard `9:2` A1, `10:2` A2, `11:2` A3, `11:149` A4, `12:2` A5, `12:95` A6, `10:121` A7 · node `1:3` "History" (code-instance เดิม ไม่ได้แก้) |
| C2 | Design canvas: TOR พัทยา name-history | https://claude.ai/artifact/Gz5x6WDCTrcVcZEjn2T6X8 | private | D1 (R1, R2) · v11 · artboard `Main` (A1), `D1-A2-states`, `D1-A3-change-modal`, `D1-A4-validation`, `D1-A5-edit-latest`, `D1-A6-delete-confirm`, `D1-A7-search-old-name`, `D1-A8-edit-old`, `D1-A9-typo-confirm` · กด Play ได้ (เริ่ม `#play-Main`) |

## ติดตาม R → D → OQ

| Req | สรุป | Design | OQ |
|---|---|---|---|
| R1 | ประวัติเปลี่ยนชื่อ-สกุล | D1 | OQ1, OQ3, OQ5, OQ6, OQ7, OQ9–OQ15, OQ17–OQ30 |
| R2 | ฟิลด์ชื่อกลาง | D1 | OQ2, OQ4, OQ8, OQ16, OQ21 |

## Design

| ID | ครอบคลุม | ไฟล์ | Canvas | Artboard | Publish | อัปเดต |
|---|---|---|---|---|---|---|
| D1 | R1, R2 | design/D1-name-history.md | C2 | `Main`, `D1-A2-states`, `D1-A3-change-modal`, `D1-A4-validation`, `D1-A5-edit-latest`, `D1-A6-delete-confirm`, `D1-A7-search-old-name`, `D1-A8-edit-old`, `D1-A9-typo-confirm` | 2026-11-27 v11 (แก้ N1/N2/N4/N6/N9 · prototype กด Play ได้) | 2026-11-27 |

## สถานะ
- 2026-11-27 Design แก้ข้อ "กลาง" N1/N2 + ต่ำ N4/N6/N9 บน C2 v11 (สถานะคง `reviewed`) · OQ30 ตัดสินแล้ว (dev ขยาย component ตอน build) → handoff.md พร้อมส่ง dev
- reviewed 2026-11-27 (Review · review รอบ 2 บน C2 v10: ไม่มีข้อสูง · กลาง 3 (N1–N3) ต่ำ 11 · RV1–RV12 รอบก่อนแก้ครบ · DS gap เปิด 1 = OQ30 a11y ของ component DS) · เขียน handoff.md แล้ว แต่ยังไม่พร้อมส่ง dev เต็มรูปจนกว่าผู้ใช้ตัดสิน OQ30 · ควรให้ Design แก้ N1/N2 ก่อน (ไม่ block)
- designed 2026-11-27 (Design · D1 บน C2 v10 ตาม R1 ใหม่: แก้ A1/A5/A6 · เพิ่ม A8 แก้รายการเก่า, A9 ยืนยันแก้คำผิด + บันทึกสำเร็จ · RV8 แก้แล้ว · OQ29 เปิดใหม่ ไม่ block ก่อน handoff) · review รอบ 2026-11-27 เป็นของ v9 ต้องตรวจซ้ำ
- 2026-11-27 R1 เปลี่ยนตาม OQ22/OQ27/OQ28 → draft → feasibility ใหม่ ทำได้มีเงื่อนไข → ผู้ใช้ยืนยัน approved · รอ Design แก้ D1 บน C2
- Feasibility R1 หลัง OQ22: ทำได้มีเงื่อนไข (2026-11-27 · Feasibility · 9 เงื่อนไขใน feasibility.md หัวข้อ "R1: หลัง OQ22") · OQ เปิดใหม่: OQ27 (แก้คำผิดในฟอร์มปกติหลังมีประวัติ), OQ28 (ชื่อเดิมของรายการล่าสุดแก้ได้ไหม) ไม่ block design ส่วนอื่น ต้องตัดสินก่อน handoff
- Feasibility: ทำได้ (2026-11-27 · จาก Feasibility รอบ students แล้วแยก module)
- approved 2026-11-27 (ผู้ใช้ยืนยันแยก module และให้ approved)
- designed 2026-11-27 (Design · D1 บน C1 ครอบคลุม R1, R2)
- 2026-11-27 ผู้ใช้สั่งย้าย design จาก Figma (C1) ไป Artifact (C2): สถานะกลับเป็น approved จนกว่า Design publish D1 บน C2 → publish บน C2 แล้ว 2026-11-27 (v9 ครบ 7 artboard + prototype กด Play · แก้ RV1–RV7, RV9–RV12) → designed
- designed 2026-11-27 (Design · D1 บน C2 ครอบคลุม R1, R2)
- OQ ที่ยังเปิด: OQ1, OQ7, OQ8 (ไม่ block) · OQ6, OQ9–OQ30 ผู้ใช้ตอบแล้ว (OQ30 = dev ขยาย component a11y ตอน build) 2026-11-27 (OQ17–OQ21, OQ26 ตัดสินแล้ว ไม่แก้ DS ใน คลังความรู้)
- Review: รอบ 2 2026-11-27 (Review · C2 v10) ไม่มีข้อสูง → reviewed · กลาง 3 ต่ำ 11 · ดู review.md (รอบ 1 อยู่ archive) · handoff.md เขียนแล้ว รอ OQ30
- ข้ามขั้น: -
