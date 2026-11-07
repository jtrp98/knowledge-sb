---
module: block-lab
updated: 2026-11-04
status: draft
depends_on: [app-shell, my-work]
target: school-bot
platform: desktop
os: [windows, mac]
---

# Block Lab (สารบัญ module)

เป้าหมาย: นักเรียน ป.1–6 ต่อบล็อกสั่งบอร์ด Arduino Uno (โค้ด C++ อ่านอย่างเดียว) ทดสอบด้วยตัวจำลองบอร์ดต่อสายอิสระ + stage มาสคอต + แผงข้อความจากบอร์ด แล้วส่งลงบอร์ดจริง · พื้นที่เล่นอิสระ ไม่มีภารกิจ

นำเข้าจากระบบเก่า 2026-10-21 · **sketchbook เป็นแหล่งความจริงแล้ว** (ไม่ต้องเปิดโฟลเดอร์ `~/Documents/School Bot/`) · ป้ายหลักฐานดู `../../context.md`

## ไฟล์ (อ่านเฉพาะที่งานต้องใช้)

| ไฟล์ | อ่านเมื่อ |
|---|---|
| requirements.md | ต้องรู้ว่าต้องทำอะไร (R1–R13, ตารางหมวดบล็อก 16 หมวด, AC, edge case) |
| oq.md | ต้องรู้ว่ามีอะไรยังไม่ตัดสิน / ตัดสินแล้ว |
| feasibility.md | ตรวจ logic / ดูเงื่อนไขจาก role 2 (ผลรวมล่าสุด 2026-10-29) · ตารางผลรายข้อ · ข้อขัดแย้ง X1–X27 · ผลกระทบ module พึ่งพา · R12, R13 · BUG-13–20 |
| feasibility/R1..R21.md | ผลวิเคราะห์ความเป็นไปได้แยกตามข้อกำหนด R1 ถึง R21 (ดู [feasibility.md](./design/feasibility.md)) |
| design/ | แก้หรือตรวจ design (เลือกไฟล์ D# จากตาราง Design) · D1–D5 |
| sensor-list.md | รายชื่อเซนเซอร์ 33 รายการ (หมวด Sensor · ข้อ 1.12 · ถอดจากภาพผู้ใช้ 2026-10-28) |
| review.md | ดูผลตรวจ / รายการที่ highlighter ต้องตรวจเป็นพิเศษ |
| handoff.md | ส่งต่อ dev (ยังไม่มี) |

อ่านเพิ่มเมื่อออกแบบ: `../../brand.md` (§1–7 token, §8 มาสคอต, §9–10 ข้อตัดสินและ DSG) · `../../context.md` · module พึ่งพา: `../app-shell/` (แถบหน้าต่าง ชิปอุปกรณ์ Uno) และ `../my-work/` (งานของฉัน/บันทึก/export) เฉพาะ INDEX + requirements

## Canvas

สร้าง canvas: session หลักเท่านั้น · ไม่มี C# ที่ใช้ได้ → ถามผู้ใช้ก่อนเริ่มงานทุกครั้ง (กฎ "ไม่มี canvas" ใน CLAUDE.md) · สิทธิ์: private / shared (shared ต้องได้รับอนุมัติก่อน publish)

| ID | ชื่อ | ลิงก์ | สิทธิ์ | ใช้กับ |
|---|---|---|---|---|
| C1 | School Bot – Block Lab | https://claude.ai/artifact/YYgSHL2aCtVbkDTgBQBzTV | shared ในองค์กร | v385 (ดูประวัติการเปลี่ยนแปลงทั้งหมดที่ [changelog/canvas-history.md](./changelog/canvas-history.md)) |

| C1 | School Bot – Block Lab | https://claude.ai/artifact/YYgSHL2aCtVbkDTgBQBzTV | shared ในองค์กร | v385 (ดูประวัติการแก้ไขและเวอร์ชันทั้งหมดที่ [changelog/canvas-history.md](./changelog/canvas-history.md)) |

## ติดตาม R → D → OQ (Requirement & Design Traceability)

> ดูรายละเอียดและบันทึกข้อขัดแย้งเชิงลึกที่ [r-to-d-oq-trace.md](./shared/requirements/r-to-d-oq-trace.md) และ [shared/requirements.md](./shared/requirements.md)

| Req | สาระสำคัญ | Design | OQ ที่เกี่ยวข้อง |
|---|---|---|---|
| R1 | หมวดบล็อก 14 หมวด (+ ตัวละคร) สำหรับ Uno | D1 | OQ21, OQ22, OQ23, OQ33 |
| R2 | รูปทรงและกฎต่อบล็อก (มน/หกเหลี่ยม, setup/loop) | D1 | OQ17, OQ18, OQ20 |
| R3 | ดูโค้ด Arduino C++ อ่านอย่างเดียว + Auto-complete | D1 | OQ13, OQ16, OQ203, OQ204 |
| R4–R6 | ตัวจำลองบอร์ดต่อสายอิสระ, ความเสียหาย, โต้ตอบปุ่มกด | D2 | OQ1, OQ9, OQ15, OQ25, OQ28, OQ34 |
| R7 | Stage + ตัวละครมาสคอต | D3 | OQ14, OQ19, OQ27 |
| R8 | แผงข้อความจากบอร์ด (Serial Monitor) | D4, D1 | OQ10, OQ11, OQ31 |
| R9 | เชื่อม Uno, ส่งลงบอร์ด, หยุดทั้งหมด (E-Stop) | D5 | OQ2, OQ8, OQ29, OQ30 |
| R10–R12 | จำลองพร้อมกัน, โครงหน้าต่างไม่มีภารกิจ, UI ป.3–6 | D1 | OQ3, OQ4, OQ5, OQ12 |
| R14–R17 | เสียง/Effect, ตัวจำลอง Popover, ตรวจก่อนรัน (Preflight) | D1, D2 | OQ49, OQ50, OQ51 |
| R18–R20 | 16 หมวดบล็อก, Tab โหมด บล็อก/โค้ด, ขนาดบล็อก | D1 | OQ180, OQ181, OQ195..OQ207 |
| R21–R22 | เมนูคลิกขวาตรง Mixly, ลากออกนอกพื้นที่เพื่อลบ | D1 | OQ210..OQ216, OQ226, OQ228 |

## Design

| ID | ครอบคลุม | ไฟล์ | Canvas | Artboard | Publish | อัปเดต |
|---|---|---|---|---|---|---|
| D1 | R1..R3, R10..R12, R14, R16..R18, R21..R22 | [design/D1-editor.md](./design/D1-editor.md) | C1 | Main-A2, BlocksPaneA2 | published | 2026-11-04 (ดูรายละเอียดใน [design/D1-editor.md](./design/D1-editor.md)) |
| D2 | R4, R5, R6 | design/D2-simulator.md | C1 | `SimStates.dc.html` (B) · ชิ้นส่วน `SimPane` | canvas v12 (2026-10-22 · ปรับความสูง `SimPane` 514→498 · ถาด 64 · `SimStates`) · ส่วนอื่นยังเป็น v6 | 2026-10-22 |
| D3 | R7 | design/D3-stage.md | C1 | `StageStates.dc.html` (C) · ชิ้นส่วน `StagePane` | canvas v12 (2026-10-22 · ปรับความสูง `StagePane` 514→498 · `StageStates`) · ส่วนอื่นยังเป็น v6 | 2026-10-22 |
| D4 | R8 | design/D4-serial-panel.md | C1 | `SerialStates.dc.html` (D) · ชิ้นส่วน `SerialPane` · **terminal ของ A2 = `TerminalA2` (ใหม่ รอบ 14)** | canvas v6 (2026-10-21) · **A2: canvas v245 (2026-10-27 · terminal พิมพ์ส่งเข้า Serial ได้ · ดู D4 รอบ 14)** | 2026-10-27 |
| D5 | R9 | design/D5-upload-board.md | C1 | `SendStates.dc.html` (E) · ชิ้นส่วน `Cards` | canvas v12 (2026-10-22 · แถบหน้าต่าง ST-39 สูง 60 · artboard E สูง 2364) · ส่วนอื่นยังเป็น v6 | 2026-10-22 |

## ขั้นถัดไปที่ระบบเก่าวางไว้ (ข้อ 3 ทำแล้วใน C1 รอบ 2026-10-21 · ข้อ 1 ทำแล้วบางส่วน: แถบหน้าต่างเป็นสำเนาชั่วคราว · ดู D1–D5)
1. Designer เริ่ม Canvas C (FRM-16–19 + SCR-26) หลังแก้แถบหน้าต่างที่ต้นฉบับ Canvas B ตาม CR-10 ทาง ก (ลดชั้นต่ำกว่า z-stop) + AUD-F04/F05/F06 แล้วสำเนาไป Canvas C · ตัดแถบภารกิจ · ใช้มาสคอตจริง (ตัดแยกท่า DEL-09) · พื้นที่ 856 (CR-09)
2. ขอ dev ตอบ DEV-Q13 (ความเสียหาย) · DEV-Q14 (Serial จริง) · DEV-Q16 (หยุดทั้งหมดบน Uno)
3. Block Lab ตัวแก้ไขต้องมี "งานใหม่ (Ctrl+N)" + "งานของฉัน" (CR-07 · ตำแหน่ง Delegated)
4. ทำ token สีหมวดบล็อก (ยังไม่มีใน design system) · จับคู่บล็อกรายตัวจาก 126 บล็อกกับ dev

## สถานะปัจจุบัน

- **สถานะ:** draft (ส่งมอบพร้อมระบบหลัก)
- **ฟังก์ชัน:** ต่อบล็อกคำสั่ง Arduino Uno, ตัวจำลองบอร์ด, เวทีมาสคอต, และส่งโค้ดลงบอร์ดจริง
- **ประวัติ:** ดูบันทึกการดำเนินงานและมติเดิมทั้งหมดที่ [changelog/status-history.md](./changelog/status-history.md)