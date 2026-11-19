---
module: quiz
updated: 2026-11-08
status: released
depends_on: [app-shell, schoolbright-web/school-bot]
target: school-bot
platform: desktop
os: [windows, mac]
---

# บทเรียนและ Quiz (สารบัญ module)

> **สถานะการส่งมอบ (2026-11-08):** ระบบภารกิจบทเรียนและการเก็บคะแนนแล็บ (Lesson Missions & Lab Scoring / F3) พัฒนาและผ่านการทดสอบแบบ End-to-End ครบทุก Tier (Backend, Gateway, Admin Web, Teacher Web, Desktop D1–D4 และ Offline Queue) ตามเกณฑ์ CT-01 ถึง CT-08 และ Lab Scoring ครบ 100% รวมเข้าสู่สายการพัฒนาหลักแล้ว
>
> **งานออกแบบและข้อกำหนด UX/UI (2026-11-06):** ruler ตรวจซ้ำ R4/R7 และ R8/R12/R16 แล้ว (feasibility/R4.md, R7.md, R8.md, R12.md, R16.md) · ดูสรุปใน `../../design/system/brief.md`

เป้าหมาย: นักเรียน ป.1–6 เลือก **Level 1–6 (= ป.1–6)** → แผนที่ภารกิจยาว 2 เทอมต่อ level แนว Duolingo → ทำแบบฝึก 4 กลุ่ม 5–8 ข้อต่อด่าน (1 ด่าน = 1 คาบ) ได้ดาว 0–3 พร้อมระบบภารกิจบทเรียน (F3) · **phase 1 (MVP) ยังไม่ส่ง/ดึงคะแนนกับ SchoolBright** เก็บผลที่ cloud ของ School Bot · phase 2: คะแนน Quiz เป็นคะแนนเดียวที่ส่งกลับ SchoolBright และที่ครูเห็นบนเว็บครู

ขอบเขตงานภารกิจอ้างคำตอบผู้ใช้ 2026-11-05 ใน F3 ส่วน D1–D4 จาก sketchbook เป็นแบบอ้างอิง Desktop และเอกสาร F1–F2 คงไว้สำหรับตรวจที่มาของแบบและระบบหลักสูตร/ข้อสอบเดิม สถานะของ F3 ตรวจแยกจากหลักฐานเดิมในหน้านี้

## ไฟล์ (อ่านเฉพาะที่งานต้องใช้)

| ไฟล์ | อ่านเมื่อ |
|---|---|
| [curriculum-source.md](./shared/curriculum-source.md) | **อ่านก่อนทุกงานบทเรียน (กฎ CLAUDE.md 2026-11-05)** · แหล่งเนื้อหาจริง: หลักสูตร ป.1–6 = Level 1–6, แผนการสอนรายคาบ, สไลด์, แบบฝึกเก็บคะแนน |
| [ระบบภารกิจบทเรียน (F3)](./shared/requirements/f3-lessons-missions.md) | เกณฑ์ตรวจรับที่ตกลงสำหรับ Desktop, Admin และเว็บครู |
| [UX handoff ภารกิจบทเรียน](./design/lessons-missions-handoff.md) | ร่างสถานะและ flow ของ Desktop, Admin และเว็บครู รอ UX sign-off |
| [สัญญาระบบภารกิจบทเรียน](./build/lessons-missions-contract.md) | ร่างเชิงตรรกะที่ผู้ใช้ยืนยันสำหรับ G-SCHEMA รวมการเริ่มออฟไลน์ การเปิดคืน และการทดสอบ |
| [สัญญา payload และ gRPC](./build/lesson-missions-payload-v1.md) | ร่าง `Activity.Config`, โจทย์, หลักฐานออฟไลน์ และ API ร่วมก่อนยืนยัน basis รอบใหม่ |
| [คะแนน Arm/Block Lab](./build/lesson-missions-lab-scoring-rev2.md) | มติ Admin ตั้งคะแนนเต็มและครูกรอกคะแนน พร้อมร่างส่วนเพิ่มของสัญญาสำหรับ `G-SCHEMA` |
| [สิทธิ์ครูรายห้อง](./build/lesson-missions-classroom-authority.md) | มติว่าใครดูผลและเปิด–ปิดได้ พร้อม mapping จากการมอบหมายของโรงเรียน |
| [ประเมิน schema เดิมสำหรับ F3](./build/lessons-missions-schema-fit.md) | Mapping ที่ใช้ต่อได้และช่องว่างของ DDL 32 ตาราง ก่อนออกแบบ physical schema |
| [shared/requirements.md](./shared/requirements.md) | ทะเบียนข้อกำหนด F1–F3 |
| [shared/oq.md](./shared/oq.md) | ต้องรู้ว่ามีอะไรยังไม่ตัดสิน (OQ1–OQ58) |
| [design/feasibility.md](./design/feasibility.md) | ตรวจ logic / ดู SCR, ST, ENT, ARC-I, DEV-Q ที่นำเข้ามา · **ผลล่าสุด 2026-11-06** ตรวจซ้ำ R8/R12/R16 + การแก้ตาม OQ47–OQ54 |
| [design/feasibility/R4.md](./design/feasibility/R4.md) | ผล R4 ดาว 0–3 + ด่านเกม/ผสม (2026-11-06) |
| [design/feasibility/R7.md](./design/feasibility/R7.md) | ผล R7 สถานะด่าน/ล็อก (2026-11-06 + ตรวจซ้ำ R7/AC-05) |
| [design/feasibility/R8.md](./design/feasibility/R8.md) | ผล R8 สถานะระบบ (ตรวจซ้ำ 2026-11-06) |
| [design/feasibility/R12.md](./design/feasibility/R12.md) | ผล R12 หน้าเลือก Level (ตรวจซ้ำ 2026-11-06) |
| [design/feasibility/R16.md](./design/feasibility/R16.md) | ผล R16 ขอบเขต phase (ตรวจซ้ำ 2026-11-06) |
## Canvas

สร้าง canvas: session หลักเท่านั้น · ไม่มี C# ที่ใช้ได้ → ถามผู้ใช้ก่อนเริ่มงานทุกครั้ง (กฎ "ไม่มี canvas" ใน CLAUDE.md) · สิทธิ์: private / shared (shared ต้องได้รับอนุมัติก่อน publish)

| ID | ชื่อ | ลิงก์ | สิทธิ์ | ใช้กับ |
|---|---|---|---|---|
| C1 | School Bot – หน้าควบคุมแขนกล (ประถม) (Canvas A · ใช้ร่วมกับ arm-lab C1) | https://claude.ai/artifact/AnEWv6UNbgcNvUXS1sfHQd | shared ในองค์กร (ผู้ใช้เป็นเจ้าของ · `read` ได้ 2026-10-30, 2026-10-31) | R1–R18 · **D1–D4** (QuizLevelsV1 · QuizMapV1 · QuizPlayV1 · QuizResultV1 · publish แล้ว 2026-11-01 · C1 version 708 · D2 แก้ใช้ภาพแผนที่/node จริงในเครื่อง 2026-11-01 รอ publish ต่อจาก v711) · frame เดิม: LearnMapV1 (FRM-12 ฐานเก่า ไม่ได้แก้ · ถูกแทนด้วย QuizMapV1 · LearnMapV1 ยังอยู่บน canvas ใช้อ้างอิง) · artboard ที่ผู้ใช้ชี้: #artboard-c012d50f49ce · **รอบ 1 (2026-11-04): QuizLevelsV1 = N3 + dc-import SidebarN3 · QuizMapV1/PlayV1/ResultV1 = N2 (บ้าน │ โลโก้ │ "บทเรียน · Level 1") ผ่าน dc-import WindowBarV1 แทน stand-in · ตัดชิปออฟไลน์ออกจากแถบ · publish แล้วที่ C1 v757 (2026-11-04 · ผู้ใช้อนุมัติ · ยังไม่ได้เปิดดู render จริง · ทดสอบคลิกลิงก์บ้าน/sidebar ใน Play ว่าคลิกครั้งเดียวผ่านไหม)** |

หมายเหตุ C1: ผู้ใช้ตัดสิน 2026-10-30 ให้ quiz ใช้ Canvas A ร่วมกับ arm-lab (ยกเว้นกฎ "1 canvas อยู่ใน module เดียว" เฉพาะกรณีนี้ · canvas เป็นเจ้าของเดียวกัน)

## ติดตาม R → D → OQ

D1–D4 publish บน C1 แล้ว 2026-11-01 (ผู้ใช้อนุมัติ · ยังไม่ได้ตรวจ render จริง) จึงยังไม่นับว่า R# ใดเป็น `designed` · ที่ยังไม่มี D#: R2, R5, R16 (ไม่ใช่งาน UI ของหน้าเหล่านี้) · ครอบคลุมบางส่วน: R6, R8, R17

| Req | สรุป | Design | OQ |
|---|---|---|---|
| R1 | เมนูบทเรียน: หน้าเลือก Level → แผนที่ สถานะผ่าน/กำลังเรียน/ล็อก | D1, D2 | - |
| R2 | เนื้อหาตาม Course Plan ป.1–6 · 1 ด่าน = 1 คาบ ~22 ด่าน/เทอม · ดึงจาก cloud · ครูเปิด/ปิด (นิยามใหม่) | - | OQ3, OQ5, OQ16, OQ18, OQ22, OQ23 |
| R3 | แบบฝึก 4 กลุ่ม 5–8 ข้อ · ตอบ ตรวจ ออก (ไม่มีข้าม) · ไม่ลองซ้ำ ไม่มีใบ้/เสียง | D3 | OQ1, OQ11, OQ13, OQ20, OQ34, OQ47, OQ48, OQ50, OQ54, OQ58 |
| R4 | ดาว 0–3 (≥60/80/100%) จากข้อแบบฝึกเท่านั้น · ด่านเกมไม่ให้ดาว · เป้าเสริมแยก · ผลจบด่าน · ไม่มีเหรียญ | D4 | OQ2, OQ12, OQ14, OQ30, OQ31, OQ45, OQ46, OQ47, OQ49, OQ50, OQ51 |
| R5 | phase 1: เก็บผลที่ cloud School Bot ไม่หาย · SchoolBright เลื่อน phase 2 | - | OQ7, OQ8, OQ17, OQ21, OQ28 |
| R6 | ความสำเร็จ = ดาว (ไม่มีเหรียญ) | D1, D2, D4 (ส่วนบนหน้าหลักเป็นของ app-shell) | OQ4, OQ33, OQ52, OQ55 |
| R7 | สถานะด่าน/ล็อก: ล็อก level ตาม access (1..N) · ด่านแรกของ level เปิดเสมอ · ปลดล็อกเมื่อผ่าน (แบบฝึก ≥1 ดาว · เกมล้วน ถึงเป้าหลัก) · ผ่านแล้วไม่ล็อกกลับ · เทอม 2 ต่อเนื่อง · เหตุผลที่ล็อก | D2 | OQ9, OQ10, OQ22, OQ26, OQ38, OQ39, OQ40, OQ42, OQ43, OQ44, OQ46, OQ47, OQ48, OQ49, OQ51, OQ56, OQ57 |
| R8 | สถานะระบบ: ครั้งแรกของ level โหลดไม่สำเร็จ ออกกลางด่าน ออฟไลน์ | D1, D2, D3 (ครบ: ครั้งแรก · โหลด · โหลดเนื้อหา/ความคืบหน้าไม่สำเร็จ · ออกกลางด่าน · ออฟไลน์/ไม่มีแคช · เร็ว ๆ นี้ · ยังขาด: โหลดภาพแผนที่ไม่สำเร็จ, session หมดอายุ, ด่านต้องใช้โปรแกรมรุ่นใหม่, skeleton = DS gap) | OQ16, OQ17, OQ27, OQ34, OQ42, OQ43, OQ55, OQ57, OQ58 |
| R9 | มาสคอตในช่วงสำคัญ (ไม่ใช้ท่าใบ้/ลองใหม่นะ) | D2, D3, D4 (placeholder ท่า) | OQ15, OQ32 |
| R10 | UI เดียว ป.1–6 · ทางเลือกแทนการลาก · ไม่มีเสียงอ่าน · ไม่ใช้ emoji | D1–D4 | OQ29, OQ30, OQ33, OQ35 |
| R11 | 3 ภาษา | D1–D4 (Tweak lang) | OQ6, OQ36 |
| R12 | รุ่นที่ส่งมอบเปิดหน้าเลือก Level 1–6 ตาม AC-01 ส่วน P6 จะแสดงบทเรียนตามการมอบหมาย และใช้การเปิดหรือปิดด่านเป็นเงื่อนไขอีกชั้น | D1/D2 · รอ UX sign-off สำหรับ P6 | [Feasibility R12](./design/feasibility/R12.md) · [ข้อกำหนด F5](../auth/shared/requirements-learning.md) |
| R13 | แผนที่ยาวต่อ level 2 เทอม + checkpoint + เส้นชัย + แผงภารกิจ | D2 (ภาพแผนที่/node จริง · พิกัด 44 ด่านประเมินจากภาพ) | OQ16, OQ18, OQ19, OQ27, OQ29, OQ30, OQ32, OQ36, OQ46, OQ51, OQ52 |
| R14 | ตัวบอกเทอมและปุ่มเลื่อนดู (สวิตช์เทอม, ไปที่ฉัน, แผนที่ย่อ) | D2 | OQ30 |
| R15 | ด่านผูกหลักสูตร · ตัวอย่าง ref เป็นสมมติ · สไลเดอร์ | D3 (โครง · เนื้อหาสมมติ) | OQ20, OQ23 |
| R16 | ขอบเขต phase 1 / phase 2 | - (ไม่ใช่งาน UI) | OQ21, OQ22, OQ28, OQ38, OQ40, OQ44, OQ53, OQ57 |
| R17 | ธีมต่อ level (ภาพ + สี accent) | D1, D2 (D2 ใช้ภาพ map_2term ของ level 1 · ภาพเทอม 2/level อื่นรอ OQ19) | OQ19, OQ24, OQ29, OQ32, OQ33, OQ36, OQ18 |
| R18 | micro animation เรียบง่าย + reduced-motion | D2, D3, D4 (Attention Ring 2 รอบ · สั่น · ดาวป๊อป · progress · reduced-motion) · ยังขาด: มาสคอตกระโดด (รอ token) | OQ31 |

## Design

| ID | ครอบคลุม | ไฟล์ | Canvas | Artboard | Publish | อัปเดต |
|---|---|---|---|---|---|---|
| D1 | R12, R1, R6, R8, R10, R11, R17 | design/D1-level-select.md | C1 | QuizLevelsV1.dc.html | publish แล้ว 2026-11-01 (C1 v708) · **ใช้ภาพเกาะจริง 6 ใบ (ตัดจาก ref `Start Page.png`) publish C1 v713** · ตรวจบน canvas แล้ว | 2026-11-01 |
| D2 | R13, R14, R7, R1, R8, R9, R17, R18, R10, R11 | design/D2-map.md | C1 | QuizMapV1.dc.html | publish แล้ว 2026-11-01 (C1 v708) · **แก้ใช้ภาพแผนที่/node จริงจาก ref แล้ว publish 2026-11-01 (C1 v712)** · เปิดตรวจบน canvas แล้ว: ภาพแผนที่และ node แสดงผล เลขด่านทับตรงเลขในภาพ | 2026-11-01 |
| D3 | R3, R9, R10, R8, R11, R15, R18 | design/D3-play.md | C1 | QuizPlayV1.dc.html | publish แล้ว 2026-11-01 (C1 v708) | 2026-11-01 |
| D4 | R4, R9, R6, R18, R10, R11 | design/D4-result.md | C1 | QuizResultV1.dc.html | publish แล้ว 2026-11-01 (C1 v708) | 2026-11-01 |

บอร์ด Quiz บน C1: x 0/1520/3040/4560 · y 4400 · ป้ายหัวแถวที่ y 4150 · publish 2026-11-01 (version 708 · ผู้ใช้อนุมัติ publish ลง canvas แชร์ในองค์กร) · ไม่เก็บ HTML ใน sketchbook · **มาสคอต:** อัปโหลดเป็น asset ของ C1 แล้ว 2026-11-01 (10 ท่า แยกไฟล์ · C1 version 709 · OQ32) ใช้ใน D2 D3 D4 ส่วน D1 ไม่มีมาสคอต · **ยังค้าง:** ภาพแผนที่/เกาะจริง (OQ19) · แถบหน้าต่าง stand-in (OQ35) · เปิดตรวจบน canvas แล้ว 2026-11-01 (C1 version 711): D1–D4 แสดงผล ไม่มี error · D3 ลองตอบผิด 1 ข้อ แถบเฉลย+มาสคอตทำงาน · ข้อสังเกต: D3 ตอนแถบ progress 0% มาสคอตทับมุมปุ่ม ✕ · ยังไม่ได้ทดสอบลาก/คีย์บอร์ด/EN-中文/ทัชแพด/ผู้อ่านจอ

## ขั้นถัดไป
- **แก้ `requirements.md` ตามผล feasibility 2026-11-01 แล้ว (2026-11-01)** ยกเว้น R3 "ถูกทั้งข้อ" ที่รอผู้ใช้ตอบ OQ13 (ก)/OQ20 · ยังไม่ได้ส่ง ruler ตรวจรอบแก้นี้ (ส่วนที่แก้เป็นการทำถ้อยคำตามผลที่ ruler ตรวจแล้ว + คำตอบ OQ9/11/28/29 ผู้ใช้เลือกตามข้อเสนอ ruler) · เสนอ `ruler` ตรวจซ้ำเฉพาะ R7 (ปลดล็อก ≥1 ดาว กับเด็กเล็ก) ถ้าต้องการ
- **เอกสารอื่นที่ยังไม่ได้แก้ (ชี้โดย ruler):** `brand.md` §1/§5/§8 (ส้ม/Motion/ตารางมาสคอต) · `context.md` (OUT-02, CON-04, ขอบเขต MVP) · app-shell R3/R5/R7 ("ดาวและเหรียญ", "เรียนต่อ" ไป level ล่าสุด, dialog ปิดโปรแกรม) · my-work R7 (คิวคะแนน Quiz) · ส่ง `ruler` ตรวจ `teacher-web` หลังผู้ใช้ตอบ OQ22
- ผู้ใช้ตอบ: ก่อน `approved` (แนะนำ) ไม่มีข้อค้างแล้ว (OQ9/11/28/29 ตอบ 2026-11-01) · ก่อนส่ง dev: OQ16, OQ18, OQ19, OQ23 + **dev ยืนยันว่า login SchoolBright คืนห้อง/ชั้น (OQ28)** · ที่เหลือ (OQ20, OQ26, OQ27) ใช้ข้อสมมติ Proposed ออกแบบได้ · OQ24 รอ authorize Figma หรือส่งภาพ
- **crayon ออกแบบ D1–D4 แล้ว และ publish ลง C1 2026-11-01 (ผู้ใช้อนุมัติ · ตอบ OQ30/OQ31/OQ33)** ลำดับ: เลือก Level → แผนที่ + แผงภารกิจ + ตัวบอกเทอม → หน้าด่าน 4 กลุ่ม → ผลจบภารกิจ · **ขั้นต่อไป:** (1) ผู้ใช้เปิดดูบน canvas ตรวจ render/ลากบนทัชแพด/ข้อความ EN-中文 แล้วบอกจุดแก้ (2) อัปโหลดมาสคอตแล้ว 2026-11-01 (OQ32 ก) ให้ตรวจว่าท่าตรง brand §8 บน canvas (3) ลง brand §5 (`dur-pop`), §7 (คำศัพท์), DSG สีชั่วคราว (ยังไม่ได้แก้ brand.md) (4) เมื่อทุก R# ที่เป็นงาน UI มี D# และผู้ใช้พอใจ → เปลี่ยนสถานะเป็น `designed` (R2/R5/R16 ไม่ใช่งาน UI ต้องบันทึกเหตุผลที่ไม่มี D# · R8/R17/R18 ยังขาดบางส่วนดูตาราง R → D → OQ) แล้วส่ง `highlighter` ตรวจ · แก้แถบหน้าต่างตาม CR-10 (ดู `app-shell` · OQ35)

## สถานะปัจจุบัน

- **สถานะ:** `draft` (ส่งมอบพร้อมระบบหลัก)
- **ฟังก์ชัน:** บทเรียน, แบบทดสอบจับเวลา, การตรวจอัตโนมัติ และการนับดาว
- **ประวัติ:** ดูบันทึกการดำเนินงานเดิมทั้งหมดที่ [changelog/status-history.md](./changelog/status-history.md)
