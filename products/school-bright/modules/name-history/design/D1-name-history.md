---
module: name-history
design: D1
covers: [R1, R2]
canvas: C2
updated: 2026-11-27
---

# D1: ประวัติชื่อ-สกุล + ชื่อกลาง (หน้านักเรียนรายคน SB เว็บใหม่)

Canvas C2 (Design canvas https://claude.ai/artifact/Gz5x6WDCTrcVcZEjn2T6X8) · วาดใหม่จาก C1 (Figma · อ้างอิงอย่างเดียว ไม่แก้ · node id อยู่ในตาราง Canvas ของ INDEX.md)
Publish: 2026-11-27 ครบ 9 artboard · version ล่าสุดของ C2 = Version 11 (id `1795769787-dae3` · แก้ตาม review รอบ 2: N1 hint/error ช่วงวันที่ในโมดัลเพิ่ม A3/A4, N2 error ยาว → ข้อความสั้น + Alert ที่ A4/A5, N6 ถ้อยคำ "ชื่อเดิม" ใน A5, N9 `4&nbsp;MB` ใน A3/A4/A5/A8) · v10 (`1795769046-05a0` · แก้ตาม R1 ใหม่ OQ22–OQ28: แก้ A1, A5, A6 · เพิ่ม A8, A9) · ก่อนหน้า v9 (`1795768080-bdac`) · ข้อความไทยใช้ Sarabun จาก Google Fonts, `lang="th"` · ทุก artboard `is_interactive` กด Play ได้ (ผู้ใช้สั่ง 2026-11-27)

## Prototype (กด Play)
เริ่มที่ https://claude.ai/artifact/Gz5x6WDCTrcVcZEjn2T6X8#play-Main · เชื่อมด้วยลิงก์ระหว่าง artboard (แต่ละ artboard แสดง state คงที่ ไม่แชร์ state ข้ามหน้า)
- A1: ลิงก์ใน Alert / ปุ่ม "เปลี่ยนชื่อ-สกุล" → A3 · แถวล่าสุด: แก้ → A5, ลบ → A6 · แถวเก่า: แก้ → A8 (ไม่มีปุ่มลบ) · หมายเหตุใต้ตาราง: ลิงก์ → A9 (ก) ยืนยันแก้คำผิด, A9 (ข) บันทึกสำเร็จ · ปุ่มย้อนกลับ → A7
- A2 (ก): ปุ่ม "เปลี่ยนชื่อ-สกุล" → A3
- A3 (ก): ยกเลิก → A5 (ข) ยืนยันทิ้งข้อมูล · ลิงก์ "ดูกรณีกดบันทึกแล้วข้อมูลไม่ครบ" → A4 (ปุ่มบันทึกของ (ก) ปิดระหว่างอัปโหลดตามแบบ) · (ค): บันทึก (ลองใหม่สำเร็จ) → A1, ยกเลิก → A5 (ข)
- A4 (ก): บันทึก (แก้แล้ว) → A3 · ยกเลิก → A5 (ข) · (ข): ยกเลิก → A5 (ข)
- A5 (ก): ยกเลิก → เลื่อนไป (ข) ในหน้าเดียวกัน · (ข): "กลับไปแก้ไข" → A3, "ทิ้งข้อมูล" → A1
- A5 (ค): ยกเลิก → (ข), บันทึก → A9 (ข) · (ง): "โหลดใหม่"/ยกเลิก → A1
- A6: ยกเลิก → A1 · (ข) ลบ → A9 (ข) · (ค) "โหลดใหม่" → A1 · (ก) ปุ่มลบปิด (พิมพ์เหตุผลไม่เปิดปุ่ม เพราะไม่ได้ทำ state)
- A7: คลิกชื่อแถวแรก → A1
- A8: ยกเลิก → A1 · บันทึก → A9 (ข)
- A9 (ก): ยกเลิก → A1 · "แก้ชื่อและบันทึก" → (ข) · (ข): "กลับหน้านักเรียน" → A1
- ข้อจำกัด: ช่องกรอกพิมพ์ได้แต่ไม่ตรวจค่า, ไม่มี state ข้ามหน้า
DS ที่ใช้: โค้ด `~/Documents/sb-tech-upgrade-web-system` (อ่าน 2026-11-27 · `DESIGN.md`, `src/app/globals.css`, `src/components/shared/schoolbright/*`, `shared/form-field/*`, `shared/file-drop`, `shared/confirm-dialog`, `shared/button`, `shared/skeleton`, `ui/custom/custom-textarea.tsx`, `ui/history-section.tsx`) · ไม่มีเลข version ของ DS (อ่านจากโค้ดวันนี้) · brand.md ยังเป็นแม่แบบว่าง (ยังไม่มี brand ของโปรเจกต์)

## Artboard (C2)

| Artboard | ไฟล์ | ลิงก์ | แสดง |
|---|---|---|---|
| D1-A1 หน้านักเรียน · ข้อมูลส่วนตัว + ประวัติชื่อ-สกุล | `project/Main.dc.html` | https://claude.ai/artifact/Gz5x6WDCTrcVcZEjn2T6X8#artboard-Main | R2 ชื่อกลาง 3 ภาษา, Alert + ลิงก์ไปปุ่มเปลี่ยนชื่อ, ส่วน "ประวัติชื่อ-สกุล" + ตาราง + ปุ่ม, HistorySection · หมายเหตุ OQ23 |
| D1-A2 ว่าง / กำลังโหลด / อ่านอย่างเดียว | `project/D1-A2-states.dc.html` | https://claude.ai/artifact/Gz5x6WDCTrcVcZEjn2T6X8#artboard-D1-A2-states | EmptyCardBody (`--fg-subtle`), SkeletonLines, ตารางส่วนกลางไม่มีปุ่ม/คอลัมน์จัดการ |
| D1-A3 Modal เปลี่ยนชื่อ-สกุล · อัปโหลด / กำลังบันทึก / บันทึกไม่สำเร็จ | `project/D1-A3-change-modal.dc.html` | https://claude.ai/artifact/Gz5x6WDCTrcVcZEjn2T6X8#artboard-D1-A3-change-modal | (ก) hint วันที่ "ตั้งแต่ <วันที่มีผลของรายการล่าสุด> ถึงวันนี้" (N1) · กรอกแล้ว + ไฟล์กำลังอัปโหลด + เส้นโฟกัส · (ข) `Button pending` · (ค) `Alert danger` บันทึกไม่สำเร็จ |
| D1-A4 Modal · validation error | `project/D1-A4-validation.dc.html` | https://claude.ai/artifact/Gz5x6WDCTrcVcZEjn2T6X8#artboard-D1-A4-validation | (ก) ชื่อซ้ำ/วันที่อนาคต/เหตุผลว่าง/ไฟล์ผิดชนิด เป็น `FormField error` ทุกช่อง (ข้อความบรรทัดเดียว) + โฟกัส error แรก · (ข) อัปโหลดไม่สำเร็จ · (ค) วันที่มีผลก่อนรายการล่าสุด: `FormField error` สั้น + `Alert warning` บอกทางแก้ (N1/N2 · artboard สูงขึ้นเป็น 2100) |
| D1-A5 แก้ไขรายการล่าสุด + ยืนยันทิ้งข้อมูล + error | `project/D1-A5-edit-latest.dc.html` | https://claude.ai/artifact/Gz5x6WDCTrcVcZEjn2T6X8#artboard-D1-A5-edit-latest | (ก) Alert เตือน, ชื่อเดิมอ่านอย่างเดียว (OQ28), hint วันที่ "ตั้งแต่ <วันที่มีผลรายการก่อนหน้า> ถึงวันนี้", ไฟล์เดิม + "เปลี่ยนไฟล์" + แถวไฟล์ใหม่กำลังอัปโหลด · (ข) `ConfirmDialog` ก่อนปิดเมื่อมีการแก้ · (ค) วันที่มีผลก่อนรายการก่อนหน้า `FormField error` บอกวันขั้นต่ำ (บรรทัดเดียว) + `Alert warning` เหนือช่องบอกทางแก้ (N2) · (ก) มี note ถ้อยคำ error ชื่อซ้ำ "ชื่อใหม่ยังเหมือนชื่อเดิม" (N6) · (ง) ข้อมูลเปลี่ยนระหว่างเปิดหน้า `Alert danger` + "โหลดใหม่" |
| D1-A6 ยืนยันลบ + เหตุผล | `project/D1-A6-delete-confirm.dc.html` | https://claude.ai/artifact/Gz5x6WDCTrcVcZEjn2T6X8#artboard-D1-A6-delete-confirm | ลบได้เฉพาะรายการล่าสุด (เตือนชื่อกลับเป็นชื่อก่อนหน้า) · (ก) ปุ่มลบปิดจนกรอกเหตุผล (ข) กรอกแล้ว (ค) ลบไม่ได้ ข้อมูลเปลี่ยน + "โหลดใหม่" |
| D1-A7 รายชื่อนักเรียน · ค้นด้วยชื่อเดิม | `project/D1-A7-search-old-name.dc.html` | https://claude.ai/artifact/Gz5x6WDCTrcVcZEjn2T6X8#artboard-D1-A7-search-old-name | ป้าย `Status soft primary` "ชื่อเดิม: …" ใต้ชื่อปัจจุบัน |
| D1-A8 แก้ไขรายการเก่า | `project/D1-A8-edit-old.dc.html` | https://claude.ai/artifact/Gz5x6WDCTrcVcZEjn2T6X8#artboard-D1-A8-edit-old | `Modal` · `Alert primary` อธิบายว่าแก้ได้เฉพาะเหตุผล/หลักฐาน ต้องลบรายการที่ใหม่กว่าก่อนถ้าจะแก้ชื่อ/วันที่ · ชื่อเดิม/ชื่อใหม่/วันที่มีผลเป็นข้อความอ่านอย่างเดียว · เหตุผล (`CustomTextarea`) · ไฟล์ปัจจุบัน + "เปลี่ยนไฟล์" (ไม่มีปุ่มเอาไฟล์ออก) |
| D1-A9 ยืนยันแก้คำผิดชื่อ + บันทึกสำเร็จ | `project/D1-A9-typo-confirm.dc.html` | https://claude.ai/artifact/Gz5x6WDCTrcVcZEjn2T6X8#artboard-D1-A9-typo-confirm | (ก) `ConfirmDialog tone="primary"` เมื่อบันทึกฟอร์มหลักที่แก้ชื่อขณะมีประวัติ: แก้ "ชื่อใหม่" ของรายการล่าสุดตาม (OQ27) · (ข) `Alert variant="success"` "บันทึกแล้ว" ที่หัวส่วนประวัติ (OQ24) |

## แก้ตาม review รอบ 2026-11-27 (ข้อ "กลาง")

| RV | แก้อย่างไร | ที่ |
|---|---|---|
| RV1 | ลิงก์ทุกจุดใช้ `Button` link variant ใหม่สี `--primary-solid` + ขีดเส้นใต้ (OQ19 · dev เพิ่ม variant) | A1 Alert + ลิงก์ไฟล์, A2 (ค), A5 ไฟล์เดิม |
| RV2 | `EmptyCardBody` สี `--fg-subtle` · เส้นโฟกัส `Input` (และกล่องหลายบรรทัด) `--primary-solid` 2px (OQ20 · ทีม DS แก้ทั้งระบบ) | A2 (ก), A3 (ก) ช่องนามสกุล (ไทย), A4 ช่องชื่อ (ไทย) |
| RV3 | เอา placeholder ที่อ่านเหมือนค่า ("ไม่บังคับ", "ชื่อในภาษาอื่น", "นามสกุลในภาษาอื่น") ออก ใช้ `FormField hint` "เว้นว่างได้" · placeholder ที่เหลือเป็นตัวอย่างเท่านั้น สี `text-gray-400` (OQ21) | A1, A3, A4, A5, A6 |
| RV4 | ช่องหลายบรรทัด (เหตุผล, เหตุผลที่ลบ) = กล่องแบบ `CustomTextarea` (`rounded-sm` 4px, `border-line-strong`, error `border-red-500`) ตาม OQ21 | A3, A4, A5, A6 |
| RV5 | `FileDrop` ตาม component: `rounded-xl border-2 border-dashed border-line-strong px-6 py-10`, `label` ข้อความเดียว `text-sm` · "PDF, JPG, PNG · ไม่เกิน 4 MB" ย้ายไป `FormField hint` · error ใช้ `FormField error` | A3, A4 |
| RV6 | ชื่อปัจจุบัน/ชื่อเดิม = ข้อความใน `FormField` (label 120px ของ modal) ไม่มีกล่องพื้นหลัง | A3, A4, A5 |
| RV7 | ขนาดไฟล์/สถานะอัปโหลดใช้ `text-fg-subtle` | A3, A4, A5 |
| RV8 | แก้แล้ว (v10 ตาม OQ22): แก้ชื่อ/วันที่/ลบได้เฉพาะรายการล่าสุด · แถวเก่ามีปุ่มแก้แบบจำกัดช่อง (A8) ไม่มีปุ่มลบ · ลบหมายเหตุ "รอ OQ22" ใน A5, A6 | A1, A5, A6, A8 |
| RV9 | ระบุตาม OQ23: บันทึก Modal แล้ว ฟอร์มหลักคงการแก้อื่นไว้ อัปเดตเฉพาะช่องชื่อเป็นชื่อใหม่ · dev กันการบันทึกฟอร์มหลักเขียนชื่อเก่าทับ (หมายเหตุใน A1) | A1 |
| RV10 | ปิด Modal (ยกเลิก / Esc / คลิกพื้นหลัง) ขณะมีการแก้หรือไฟล์ → `ConfirmDialog tone="primary"` ถามก่อนทิ้ง · ไม่มีการแก้ = ปิดทันที · ถ้อยคำเป็นข้อเสนอ รอ OQ25 | A5 (ข) ใช้กับ A3 และ A5 |
| RV11 | กำลังบันทึก = `Button pending` (ปิดยกเลิก/ลบไฟล์ และ Esc/พื้นหลังไม่ปิด แบบ ConfirmDialog busy) · บันทึกไม่สำเร็จ = `Alert variant="danger"` เหนือปุ่ม ข้อมูลยังอยู่ · อัปโหลดล้มเหลว = แถวไฟล์ขอบ `border-red-500` + `CircleAlert` + `FormField error` · A5 เปลี่ยนไฟล์มีแถวไฟล์ใหม่ + progress · ผลบันทึกสำเร็จ: `Alert success` "บันทึกแล้ว" (A9 ข · OQ24) · ถ้อยคำอนุมัติแล้ว (OQ25) | A3 (ข)(ค), A4 (ข), A5 (ก), A9 (ข) |
| RV12 | error ชื่อซ้ำย้ายจาก `Alert` เป็น `FormField error` ของ "ชื่อ (ไทย)" (role=alert) · กดบันทึกแล้วโฟกัสไปช่อง error แรก · ทุก error ผูก `aria-describedby` | A4 |

ข้อ "ต่ำ" RV13–RV17 ไม่ได้แก้ (ไปอยู่ใน handoff)

## แก้ตาม R1 ใหม่ (CHANGELOG 2026-11-27 · feasibility "R1: หลัง OQ22")

| เงื่อนไข / OQ | D1 ทำอย่างไร | ที่ |
|---|---|---|
| OQ22 + เงื่อนไข 8 | แถวล่าสุด: แก้ + ลบ · แถวเก่า: ปุ่มแก้ (aria-label "แก้ไขเหตุผล/หลักฐาน") ไม่มีปุ่มลบ (เว้นช่องให้คอลัมน์ตรงกัน) · ฟอร์มรายการเก่าแก้ได้เฉพาะเหตุผล/ไฟล์ ชื่อ/วันที่อ่านอย่างเดียว + Alert อธิบายให้ลบรายการที่ใหม่กว่าก่อน · เปลี่ยนไฟล์ได้ เอาไฟล์ออกให้ว่างไม่ได้ | A1, A8 |
| เงื่อนไข 1 | "รายการล่าสุด" = ท้ายสายประวัติ (วันที่มีผล แล้วเวลาบันทึก) · ป้าย "ชื่อปัจจุบัน" อยู่แถวนี้ · logic ของ dev | A1 |
| เงื่อนไข 2 | hint วันที่ "ตั้งแต่ <วันที่รายการก่อนหน้า> ถึงวันนี้" · error (ค) บอกวันขั้นต่ำ + ทางแก้ (ลบแล้วบันทึกใหม่ตามลำดับ) · ใช้กับ Modal เพิ่ม (A3/A4) ด้วย: ขั้นต่ำ = วันที่มีผลของรายการล่าสุด | A5 (ก)(ค) |
| เงื่อนไข 3 / OQ28 | "ชื่อเดิม" ข้อความอ่านอย่างเดียว | A5 (ก) |
| เงื่อนไข 4 | ชื่อใหม่เทียบกับ "ชื่อเดิม" ของรายการนั้น (error ชื่อซ้ำแบบ A4) · logic ของ dev | A5 |
| เงื่อนไข 5 / OQ27 | บันทึกฟอร์มหลักที่แก้ชื่อขณะมีประวัติ → `ConfirmDialog tone="primary"` แสดงชื่อเดิม → ชื่อที่แก้ + ทางไปปุ่มเปลี่ยนชื่อ · ยืนยัน = บันทึก + แก้ "ชื่อใหม่" รายการล่าสุด (ไม่สร้างรายการ) | A9 (ก) |
| เงื่อนไข 6 / OQ23 | แก้/ลบรายการล่าสุดใน Modal: ฟอร์มหลักคงการแก้อื่น อัปเดตเฉพาะช่องชื่อ (เหมือน Modal เปลี่ยนชื่อ) | A1 หมายเหตุ |
| เงื่อนไข 7 | server ตรวจซ้ำตอนบันทึก/ลบ (เช่น 409) → `Alert danger` + `Button secondary-outline` `RotateCw` "โหลดใหม่" · ปุ่มบันทึกปิด / ConfirmDialog ลบซ่อนปุ่มลบ · ถ้อยคำรอ OQ29 | A5 (ง), A6 (ค), ใช้กับ A8 |
| เงื่อนไข 9 | ค้นด้วยชื่อในสายประวัติปัจจุบันเท่านั้น · A7 ไม่เปลี่ยน (logic ของ dev) | A7 |
| OQ24 | แบบเดิมของหน้านักเรียน (ตรวจโค้ด `personal-information/_shared/_components/form-actions.tsx`: `saved` → `Alert variant="success"` ข้อความ `common.saved` "บันทึกแล้ว" เหนือปุ่ม · ไม่มี toast) → ส่วนประวัติแสดง Alert เดียวกันที่หัวส่วนหลังเปลี่ยนชื่อ/แก้/ลบสำเร็จ, `role="status"` | A9 (ข) |
| OQ26 | ช่องเหตุผลคง `CustomTextarea` · dev เพิ่ม prop ความกว้าง label ให้เป็น 120px ใน `Modal` (ระบุใน handoff ไม่แก้ DS) | A3, A4, A5, A8 |

## แก้ตาม review รอบ 2 (C2 v11 · 2026-11-27)

| ข้อ | แก้อย่างไร | ที่ |
|---|---|---|
| N1 (กลาง) | โมดัลเพิ่มมี hint ช่วงวัน "ตั้งแต่ 15/08/2568 (วันที่มีผลของรายการล่าสุด) ถึงวันนี้" · เพิ่ม state (ค) error "วันที่มีผลต้องไม่ก่อน 15/08/2568 (วันที่มีผลของรายการล่าสุด)" + Alert ทางแก้ "ถ้าการเปลี่ยนชื่อนี้เกิดก่อนรายการล่าสุดจริง ให้ลบรายการล่าสุดก่อน แล้วบันทึกใหม่ตามลำดับ" (ถ้อยคำใหม่ เป็นข้อเสนอ) | A3 (ก), A4 (ค) |
| N2 (กลาง) | `FormField error` เป็น string บรรทัดเดียว `h-4` (ตรวจ `form-field.tsx`) และ hint ถูกซ่อนเมื่อมี error → error ให้สั้นพอบรรทัดเดียว ส่วนวิธีแก้ยาวใช้ `Alert` (component DS ที่มี · ใส่ ReactNode/ข้อความหลายบรรทัดได้) วางเหนือช่อง · ชื่อซ้ำ A4: "ชื่อใหม่ยังเหมือนชื่อปัจจุบัน · แก้อย่างน้อย 1 ส่วน" (ตัดรายการในวงเล็บ) · A5 (ค): error "วันที่มีผลต้องไม่ก่อน 03/06/2566 (วันที่มีผลของรายการก่อนหน้า)" + Alert warning ทางแก้ · ไม่ต้องเติมค่าใหม่ใน DS | A4 (ก)(ค), A5 (ค) |
| N6 (ต่ำ) | A5 ระบุ error ชื่อซ้ำเป็น "ชื่อใหม่ยังเหมือนชื่อเดิม · แก้อย่างน้อย 1 ส่วน" (เทียบชื่อเดิมของรายการ · ถ้อยคำใหม่ เป็นข้อเสนอ · วาดเป็น note ไม่ได้ทำ state) | A5 (ก) |
| N9 (ต่ำ) | `4&nbsp;MB` ทุกที่ที่มี (hint + error ไฟล์) | A3, A4, A5, A8 |
| N4 (ต่ำ) | "OQ ที่เกี่ยวข้อง" ท้ายไฟล์: OQ29 answered | D1 |

## Flow
ผู้ใช้ยืนยัน 2026-11-27: OQ6, OQ9–OQ16 ใช้ตาม D1 ทั้งหมด (ตำแหน่งในแท็บข้อมูลนักเรียน, Modal บันทึกทันที, ไฟล์หลักฐานบังคับ 1 ไฟล์ PDF/JPG/PNG ≤ 4 MB, ตั้งต้นด้วยชื่อปัจจุบัน, เหตุผลพิมพ์อิสระ, ล่าสุดอยู่บน, log แก้/ลบใน HistorySection รายการที่ลบไม่แสดงในตาราง, ชื่อกลางระหว่างชื่อกับนามสกุล)

1. หน้านักเรียน แท็บ "ข้อมูลนักเรียน" → ส่วน "ประวัติชื่อ-สกุล" (FormSection bar ต่อจาก "ข้อมูลส่วนตัว") → ปุ่ม "เปลี่ยนชื่อ-สกุล" → Modal (A3) → บันทึกทันที (ไม่ผูกกับ FormActions ของฟอร์มหลัก) → แถวใหม่บนสุด + ชื่อในหัวหน้า/ฟอร์มเปลี่ยนเป็นชื่อใหม่ · ฟอร์มหลักมีแก้ค้าง: คงการแก้อื่น อัปเดตเฉพาะช่องชื่อ (OQ23) · แจ้งผล `Alert success` "บันทึกแล้ว" (A9 ข · OQ24)
2. Alert ในกลุ่ม "ชื่อและข้อมูลพื้นฐาน" บอกว่าแก้ช่องชื่อ = แก้คำผิด และมีลิงก์ "เปลี่ยนชื่อ-สกุล" (เลื่อนไปส่วนประวัติแล้วเปิด modal) · แก้คำผิดเมื่อมีประวัติ → ยืนยันก่อนบันทึก (A9 ก · OQ27)
3. รายการล่าสุด: แก้ (A5) / ลบ (A6) พร้อมข้อความเตือนผลต่อชื่อปัจจุบัน · รายการเก่า: แก้เหตุผล/หลักฐาน (A8) ไม่มีลบ (OQ22) · ข้อมูลเปลี่ยนระหว่างเปิดหน้า → บันทึก/ลบไม่ได้ + โหลดใหม่ (A5 ง, A6 ค)
4. ปิด Modal ขณะมีการแก้ → ยืนยันก่อนทิ้ง (A5 ข)
5. ผู้ดูอย่างเดียว (ส่วนกลาง) เห็นตารางไม่มีปุ่ม (A2 ค)
6. ค้นหาในหน้ารายชื่อด้วยชื่อเดิม → แถวมีป้าย "ชื่อเดิม: …" (A7)

## ค่าที่ใช้ (DS)

| องค์ประกอบ | component / token ของ DS (+ ค่า) |
|---|---|
| หน้า | `PageShell` (`gap-section` 40px) · `PageHeader` (ของเดิม) · ขอบนอก artboard 40px เป็นกรอบภาพ ไม่ใช่ค่าหน้าจริง |
| การ์ด | `Card` headerLayout="inline" (`rounded-xl` 12px, `border-line-subtle` #f3f4f6, `bg-surface`, `shadow-xs`, `px-card-x` 32 / `pt-card-y` 16) · `.sb-icon-badge` (`--primary-solid` #0e7490, 36px, radius 10px, ไอคอนขาว) + `text-base font-semibold text-fg` |
| แท็บ | `RadioTabButton` fullWidth (ของเดิม · `border-primary`, active `bg-primary-solid` ตัวขาว) |
| หัว section | `FormSection` variant="bar" (`bg-info` #1e69d2, ตัวขาว `text-base font-semibold`, `rounded-md px-4 py-2.5`) · `FormGroup` title (`text-sm font-semibold text-fg-secondary` #364153) |
| ช่องกรอก | `FormField` (label `text-sm font-medium text-fg` 190px ชิดขวา · ใน `Modal` 120px อัตโนมัติ · `*` จองเสมอ `text-danger` · hint `text-xs text-fg-subtle` · error `text-xs text-danger` role=alert) + `Input` (min-h 2.75rem, `px-4 py-2`, ค่า `text-fg-subtle`, เส้นล่าง 1px `bg-fg-subtle`, โฟกัส 2px `--primary-solid` ตาม OQ20) · placeholder `text-gray-400` (OQ21) · `NativeDateInput` (พ.ศ.) · `Dropdown` (คำนำหน้า) |
| ช่องหลายบรรทัด | กล่องแบบ `CustomTextarea` (`rounded-sm` 4px, `border-line-strong`, `p-2 text-sm text-black`, error `border-red-500`, โฟกัส `--primary-solid`) ตาม OQ21 · ดู DS gap |
| ชื่อกลาง (R2) | `Input` 3 ช่อง ไม่ required: ชื่อกลาง (ไทย)/(อังกฤษ)/(อื่นๆ) ระหว่างชื่อกับนามสกุล ใน `FieldGrid width="form" track="fill"` (2 คอลัมน์ `gap-y-field-row` 24 / `gap-x-field-col` 32) · hint "เว้นว่างได้" · ป้าย i18n ใหม่ `fields.middleName*` |
| คำอธิบายใกล้ช่องชื่อ | `Alert` variant="primary" (`border-l-4 border-primary bg-primary/10`, ข้อความ #0a6b78) + ลิงก์ variant ใหม่ `--primary-solid` (OQ19) |
| ปุ่ม | `Button` (schoolbright) primary (`bg-primary-solid`, `rounded-lg px-6 py-3`) + `UserPen` · `secondary-outline` (`border-secondary` #1f2937) · `pending` (แถว 2px `--progress-track`/`--progress-bar`) · disabled opacity .6 |
| ตารางประวัติ | `DataTable` striped (หัว `--table-head-fg` #5b6675 weight 500 `py-1.5`, เซลล์ `12px 16px`, ลาย `--table-stripe-bg` #f1f5f9, hover `--table-hover-bg`) ในกล่อง `rounded-xl border-line-subtle` เลื่อนแนวนอนได้ · `mobileLayout="cards"` < 640px |
| ป้าย | `Status soft` success ("ชื่อปัจจุบัน": `border-success bg-green-50`, จุด `bg-success`, ตัว `text-gray-800`) / soft primary ("ชื่อเดิม: …": `border-primary bg-cyan-50`) |
| คอลัมน์จัดการ | `Button` iconOnly md 40px `secondary-outline` (`Pencil`) + `danger-outline` (`Trash2`, ปุ่มสุดท้าย) · `Tooltip` ไทย + `aria-label` |
| ไฟล์หลักฐาน | `FileDrop` (ไอคอน `FileUp` 28px `text-primary-solid`, label เดียว) · แถวไฟล์แบบ `ModalImport` (`rounded-md border-[#B6C2C8] px-2 pt-1`, ชื่อ `text-sm`, ขนาด/สถานะ `text-xs text-fg-subtle`, progress `h-1 bg-primary rounded-full`, สำเร็จ `CircleCheck text-success`) · ล้มเหลว `border-red-500` + `CircleAlert text-danger` · ปุ่มลบไฟล์ iconOnly md `danger-outline` `X` · "เปลี่ยนไฟล์" `Button` md `secondary-outline` + `FileUp` |
| Modal ฟอร์ม | `Modal` size="dialog" (672px, `rounded-[20px]`, `shadow-2xl`, หัว `px-8 pt-8 pb-4 text-xl font-semibold` กลาง, เส้น `border-gray-200`, พื้นหลัง `bg-black/40`) + เนื้อหา `px-8 py-6` |
| Alert ใน Modal | `Alert` warning (#8a5a00 บน warning/10) · `Alert` danger (#8a1a10 บน danger/10) |
| ยืนยันลบ / ทิ้งข้อมูล | `ConfirmDialog` (`max-w-md` 448px, `rounded-xl p-6`, title `text-xl font-bold`, message `text-sm text-fg-muted`, พื้นหลัง `bg-black/50`, ปุ่ม shared `Button` outline/danger/primary `min-h-11 rounded-sm`) · ลบ = tone="danger" + `confirmDisabled` · ทิ้งข้อมูล = tone="primary" |
| ว่าง / โหลด | `EmptyCardBody` (ไอคอน `History` 60px, `py-16`, สี `--fg-subtle` ตาม OQ20) · `SkeletonLines` 3 แถว (`h-4`, `rounded-md`, `--skeleton-base`) |
| log แก้/ลบ | `HistorySection` (Card "ประวัติการใช้งาน" + ลิงก์ปุ่ม primary `LayoutGrid` "ดูทั้งหมด") |
| ฟอนต์ | Sarabun (`--font-app`) · base 14px (`--font-size-base`) · `text-xs` 12/16, `text-base` 16/24, `text-xl` 20/28 |
| ไอคอน | lucide-react (วาดเป็น inline SVG ตาม path ของ lucide): User, UserPen, History, Pencil, Trash2, ExternalLink, FileUp, FileText, CircleCheck, CircleAlert, TriangleAlert, Info, X, Calendar, ChevronDown, ArrowLeft, ArrowRight, LayoutGrid, Search · ขนาดไอคอนในปุ่มกำหนดโดยผู้เรียก (วาด 18px แบบ HistorySection 17–18px) |
| วันที่ | พ.ศ. `dd/mm/yyyy` (`isoToBuddhistSlashDate`) |

## DS gap
- DS gap: ช่องหลายบรรทัดแบบกล่องที่ใช้ใน `Modal`/`FormField` (label 120px) · ใช้ที่ A3/A4/A5 "เหตุผล" · ใกล้เคียงที่สุดใน DS: `CustomTextarea` (กล่องตาม OQ21 แต่ label `sm:w-[190px]` คงที่ ไม่ตามกฎ 120px ใน modal และไม่ใช่ `FormField`) / `Input multiline` (อยู่ใน `FormField` ได้ แต่เป็นเส้นใต้) → OQ26 ตัดสินแล้ว: คง `CustomTextarea` + dev เพิ่ม prop label 120px ใน Modal (ไม่แก้ DS)
- รอบ v11 (N1/N2): ไม่มี DS gap ใหม่ (ใช้ `Alert` warning + `FormField error` สั้น) · DS gap เปิดอยู่เรื่องเดียวคือ a11y ของ component (OQ30 · ตัดสินแล้ว: dev ขยาย component ตอน build · ไม่กระทบ design)
- รอบ v10: ไม่มี DS gap ใหม่ (ใช้ `Alert` success/danger/primary, `ConfirmDialog`, `Modal`, `Button`, `CustomTextarea`, ไอคอน lucide `RotateCw`/`CircleCheck` ที่มีอยู่)
- ตัดสินแล้ว (ไม่แก้ DS): OQ17 ปุ่มไอคอน 40px · OQ18 แถวไฟล์แบบ `ModalImport` · OQ19 link variant `--primary-solid` (dev เพิ่ม) · OQ20 `EmptyCardBody`/เส้นโฟกัส `--primary-solid` (ทีม DS แก้) · OQ21 placeholder `text-gray-400`, ช่องหลายบรรทัดเป็นกล่อง

## Heuristics / HIG / UD
- H1: progress อัปโหลด, `Button pending`, skeleton, ป้าย "ชื่อปัจจุบัน", Alert "บันทึกแล้ว" (OQ24)
- H5 (v10): แถวเก่าไม่มีปุ่มลบ, ชื่อเดิม/วันที่รายการเก่าอ่านอย่างเดียว, ยืนยันก่อนแก้คำผิดที่กระทบประวัติ, hint ช่วงวันที่ที่รับ · H9: error วันที่บอกวันขั้นต่ำ + ทางแก้, ข้อมูลเปลี่ยน → โหลดใหม่ · H10: Alert ใน A8 บอกวิธีแก้ชื่อรายการเก่า
- H2: "เปลี่ยนชื่อ-สกุล", "หลักฐาน", วันที่ พ.ศ.
- H3: ยกเลิก/Esc/พื้นหลังปิดได้ + ยืนยันก่อนทิ้งข้อมูล (RV10) · "กลับไปแก้ไข"
- H4: component เดิมของหน้านักเรียน (FormSection bar, DataTable, Modal, ConfirmDialog, FileDrop, ModalImport row)
- H5: ชื่อต่างอย่างน้อย 1 ส่วน, เหตุผลบังคับ, วันที่ไม่เกินวันนี้, ลบต้องยืนยัน + เหตุผล, ปุ่มบันทึกรออัปโหลด, Alert แยกแก้คำผิดกับเปลี่ยนชื่อ, ฟอร์มหลักไม่ถูกเขียนชื่อเก่าทับ (OQ23)
- H6: แสดงชื่อปัจจุบัน/ชื่อเดิมใน Modal, ชื่อใหม่ตั้งต้นด้วยชื่อปัจจุบัน
- H8: ชื่ออังกฤษเป็นบรรทัดรอง · hint แทน placeholder ซ้ำ (RV3)
- H9: error บอกสาเหตุ + วิธีแก้ ทั้งฝั่งกรอกและฝั่งระบบ (RV11)
- H10: Alert + ลิงก์ไปปุ่มเปลี่ยนชื่อ, hint วันที่มีผล/ชนิดไฟล์
- UD4: ป้ายสถานะ = ข้อความ + จุดสี, สถานะไฟล์ = ข้อความ + ไอคอน + สี · UD5: ยืนยันก่อนลบ/ทิ้ง ปุ่มลบสีแดงอยู่ท้าย
- HIG: ไม่ใช่ app Mac ไม่ได้เปิด hig-macos

## WCAG AA (คำนวณจากค่าโทเคน)
- ข้อความ: `text-fg` #1f262d ~15:1 · `text-fg-subtle` #6a7282 ~4.8:1 (ค่าใน input, hint, ขนาดไฟล์, empty state) · `--table-head-fg` #5b6675 ≥ 4.5:1 · `text-fg-muted` #4a5565 ~7.5:1
- ลิงก์ `--primary-solid` #0e7490 บนขาว 5.36:1, บนพื้น Alert primary ~4.9:1 (RV1)
- ตัวขาวบน `--primary-solid` 5.36:1 · บน `bg-info` ~5:1 · บน red-600 (#e7000b) ~4.8:1
- Alert success #1f6e23 บน success/10 ~5.9:1 (ประมาณ) · Alert primary #0a6b78 ~5.6:1 · warning #8a5a00 ~5.3:1 · danger #8a1a10 บน danger/10 > 7:1 (ประมาณ) · error `text-danger` #da1a0c ~5.1:1
- non-text 1.4.11: เส้นใต้ #6a7282 ~4.8:1 · เส้นโฟกัส `--primary-solid` 5.36:1 (OQ20) · ขอบกล่อง `border-line-strong` #d1d5dc ~1.5:1 (ช่องยังระบุได้ด้วย label + ตำแหน่ง · ตาม DS) · ขอบ error #fb2c36 ~3.6:1
- placeholder `text-gray-400` #99a1af ~2.6:1 ต่ำกว่า 4.5:1: ผู้ใช้เลือกตาม DESIGN.md (OQ21) · ใช้เฉพาะตัวอย่าง ไม่ใช้แทน label/hint
- touch target: ปุ่มหลัก ≥ 44px · ปุ่มไอคอน 40px (OQ17 · ผ่าน 2.5.8) · ปุ่ม ConfirmDialog `min-h-11` 44px
- keyboard/focus: Modal/ConfirmDialog โฟกัสเข้า dialog, Esc ปิด (ยกเว้นกำลังบันทึก), คืนโฟกัสปุ่มที่เปิด · กดบันทึกแล้วโฟกัส error แรก · Alert บันทึกไม่สำเร็จรับโฟกัส (role=alert) · ปุ่มไอคอนมี `aria-label` + tooltip · progress มี `role="progressbar"` + ข้อความ %
- label: ทุกช่องมี label มองเห็นได้ · ช่องบังคับมี `*` + error
- ยังไม่ได้ตรวจ: dark mode, จอมือถือ (ไม่ได้วาด < 640px · RV16 ต่ำ), ค่าประมาณบางคู่ยังไม่ได้วัดด้วยเครื่องมือ, ไม่ได้ render ตรวจ artboard ซ้ำ

## ข้อเสนอแนะ
- dev: เพิ่ม `Button` link variant `--primary-solid` (OQ19) · แก้ `EmptyCardBody` + เส้นโฟกัส `Input` (OQ20) · placeholder `Input` → `text-gray-400` (OQ21) · บันทึกเปลี่ยนชื่อเป็น transaction เดียวกับการอัปเดตชื่อปัจจุบัน · ฟอร์มหลักอัปเดตเฉพาะช่องชื่อหลังบันทึก Modal และกันการเขียนชื่อเก่าทับ (OQ23) · คีย์ i18n ใหม่ th/en
- `Input` ไม่เปลี่ยนเส้นล่างเป็นสีแดงเมื่อ error (DESIGN.md ตาราง Form field กำหนด error border) · artboard วาดตาม component (เส้นไม่เปลี่ยน มีข้อความ error) · ควรให้ทีม DS ตัดสิน
- `RadioTabButton` แท็บที่ไม่เลือก `text-primary` ~2.1:1 (ของเดิม) ส่งทีม DS
- C1 (Figma) ใช้เป็นอ้างอิงเท่านั้น ข้อความไทยใน C1 แสดงสระ/วรรณยุกต์เพี้ยน ให้ยึด C2

## OQ ที่เกี่ยวข้อง
OQ6, OQ9–OQ30 (answered) · ยังเปิด: OQ1, OQ7, OQ8 (ไม่ block) · ดู `oq.md`
