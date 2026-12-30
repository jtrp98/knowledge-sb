---
module: name-history (ประวัติชื่อ-สกุลนักเรียน)
updated: 2026-11-27
---

# name-history: Handoff ให้ dev

สถานะ: `reviewed` (review รอบ 2 2026-11-27 ไม่มีข้อ "สูง" · Design แก้ N1/N2/N4/N6/N9 แล้วบน C2 v11) · OQ30 (a11y ของ component) ตัดสินแล้ว: dev ขยาย component ตอน build (ดูงาน dev ข้อ 8)
แหล่ง: `requirements.md` (R1, R2) · `design/D1-name-history.md` · `review.md` รอบ 2 · `feasibility.md` "R1: หลัง OQ22" · `oq.md`
DS: โค้ด `~/Documents/sb-tech-upgrade-web-system` (อ่าน 2026-11-27 · ไม่มีเลข version) · กฎ UI `DESIGN.md` · `src/app/globals.css` · component `src/components/shared/*`, `src/components/ui/*` · ใน handoff อ้างชื่อ component และ class/ตัวแปร CSS จากโค้ดจริง
ห้ามคัดลอก HTML ของ canvas · ภาพอ้างอิงอยู่ใน C2

## C2 (Design canvas)
https://claude.ai/artifact/Gz5x6WDCTrcVcZEjn2T6X8 · v11 (`1795769787-dae3`) · กด Play เริ่ม `#play-Main` · ข้อความไทย Sarabun
C1 (Figma) ไม่ใช้ต่อ ข้อความไทยใน C1 เพี้ยน ให้ยึด C2

## R# → D# → artboard

| R | D | Artboard (ลิงก์ `…/Gz5x6WDCTrcVcZEjn2T6X8#artboard-<ชื่อ>`) | แสดง |
|---|---|---|---|
| R1, R2 | D1 | `Main` (A1) | แท็บข้อมูลนักเรียน: ฟอร์ม "ข้อมูลส่วนตัว" (+ชื่อกลาง 3 ภาษา) + Alert ชี้ปุ่ม + ส่วน "ประวัติชื่อ-สกุล" (ตาราง + ปุ่มเปลี่ยนชื่อ-สกุล + ปุ่มแก้/ลบ) + `HistorySection` |
| R1 | D1 | `D1-A2-states` | ว่าง / กำลังโหลด / ดูอย่างเดียว (ส่วนกลาง) |
| R1, R2 | D1 | `D1-A3-change-modal` | Modal เปลี่ยนชื่อ-สกุล: (ก) กรอก+อัปโหลด (ข) กำลังบันทึก (ค) บันทึกไม่สำเร็จ |
| R1 | D1 | `D1-A4-validation` | error ทุกช่อง + อัปโหลดล้มเหลว + (ค) วันที่มีผลก่อนรายการล่าสุด |
| R1 | D1 | `D1-A5-edit-latest` | แก้รายการล่าสุด · (ข) ยืนยันทิ้งข้อมูล · (ค) error วันที่ · (ง) ข้อมูลเปลี่ยนระหว่างเปิดหน้า |
| R1 | D1 | `D1-A6-delete-confirm` | ยืนยันลบ + เหตุผล · (ค) ลบไม่ได้ข้อมูลเปลี่ยน |
| R1 | D1 | `D1-A7-search-old-name` | ค้นด้วยชื่อเดิม + ป้าย |
| R1 | D1 | `D1-A8-edit-old` | แก้รายการเก่า (เหตุผล/ไฟล์เท่านั้น) |
| R1 | D1 | `D1-A9-typo-confirm` | (ก) ยืนยันแก้คำผิดชื่อในฟอร์มหลัก (ข) Alert "บันทึกแล้ว" |

Layout: หน้านักเรียนรายคนใช้ `PageShell` (`gap-section`) → `Card` headerLayout="inline" (`rounded-xl`, `border-line-subtle`, `shadow-xs`) → `RadioTabButton` (ของเดิม) → `FormSection variant="bar"` (`bg-info`) · ฟอร์ม `FieldGrid width="form" track="fill"` 2 คอลัมน์ · Modal `size="dialog"` 672px

## Component และ class/ตัวแปรจากโค้ด DS

| ใช้กับ | Component (ไฟล์) | ค่า/class |
|---|---|---|
| ตารางประวัติ | `DataTable` striped (`shared/schoolbright/data-table.tsx`) | หัว `--table-head-fg`, ลาย `--table-stripe-bg`, hover `--table-hover-bg` · `mobileLayout="cards"` < 640px · เลื่อนแนวนอนได้ |
| ฟอร์ม | `FormField` (`shared/form-field/form-field.tsx`) + `Input` (`shared/schoolbright/input.tsx`) · `NativeDateInput` (พ.ศ. `isoToBuddhistSlashDate`) · `Dropdown` (คำนำหน้า) | ใน Modal `labelWidth="compact"` (120px) · `*` จอง `aria-hidden` · error id `${htmlFor}-error` `role="alert"` · hint id `${htmlFor}-hint` |
| ช่องเหตุผล | `CustomTextarea` (`ui/custom/custom-textarea.tsx`) | `rounded-sm border border-line-strong p-2 text-sm text-black` · error `border-red-500` · งาน dev ดูด้านล่าง |
| ไฟล์หลักฐาน | `FileDrop` (`shared/file-drop/file-drop.tsx`) | `accept=".pdf,.jpg,.jpeg,.png"` `multiple={false}` · `icon` = `FileUp` 28px `text-primary-solid` · `rounded-xl border-2 border-dashed border-line-strong px-6 py-10` · label เดียว `text-sm` |
| แถวไฟล์ | โครงแถวเดียวกับ `ModalImport` (`shared/schoolbright/modal-import.tsx`) | `rounded-md border-[#B6C2C8] px-2 pt-1` · ขนาด/สถานะ `text-xs text-fg-subtle` · progress `h-1 bg-primary rounded-full` + `role="progressbar"` + % · สำเร็จ `CircleCheck text-success` · ล้มเหลว `border-red-500` + `CircleAlert text-danger` · ปุ่มลบไฟล์ `Button iconOnly` md `danger-outline` (`X`) |
| ปุ่ม | `Button` (`shared/schoolbright/button.tsx`) | primary (`bg-primary-solid`) + `UserPen` · `secondary-outline` · `danger-outline` · `pending` (แถบใต้ปุ่ม ไม่ใช้ spinner) · iconOnly md = `h-10 w-10` (40px · ยกเว้นตาม OQ17) |
| Alert | `Alert` (`shared/schoolbright/alert.tsx`) `variant` primary / warning / danger / success | primary `text-[#0a6b78]` · warning `#8a5a00` · danger `#8a1a10` · success `#1f6e23` · `text` เป็น ReactNode ใส่ลิงก์/ปุ่มได้ |
| ป้าย | `Status soft` (`shared/schoolbright/status.tsx`) | `color="success"` ("ชื่อปัจจุบัน") · `color="primary"` ("ชื่อเดิม: …") · `text-gray-800` |
| Modal | `Modal size="dialog"` (`shared/schoolbright/modal.tsx`) | `rounded-[20px] shadow-2xl bg-black/40` หัว `px-8 pt-8 pb-4 text-xl font-semibold` · body เลื่อน |
| ยืนยัน | `ConfirmDialog` (`shared/confirm-dialog/confirm-dialog.tsx`) | `tone="danger"` + `confirmDisabled` (ลบ) · `tone="primary"` (ทิ้งข้อมูล, แก้คำผิด) · `busy` · `children` ใส่ช่องเหตุผลที่ลบ · `max-w-md` · ปุ่ม `min-h-11` |
| ว่าง/โหลด | `EmptyCardBody` (`shared/schoolbright/empty-card-body.tsx`) · `SkeletonLines` | ไอคอน `History` 60px · `py-16` |
| log | `HistorySection` (`ui/history-section.tsx`) | แสดงผู้แก้/ผู้ลบ + เวลา + เหตุผลลบ (OQ15) |
| tooltip ปุ่มไอคอน | `Tooltip` (`shared/schoolbright/tooltip.tsx`) | ข้อความไทย + `aria-label` |
| ไอคอน | lucide-react | User, UserPen, History, Pencil, Trash2, ExternalLink, FileUp, FileText, CircleCheck, CircleAlert, TriangleAlert, Info, X, RotateCw, ArrowLeft, LayoutGrid, Search |
| ตัวอักษร/สี | `--font-app` Sarabun · base 14px · `text-fg`, `text-fg-subtle` #6a7282, `text-fg-muted`, `--primary-solid` #0e7490, `--info`, `--danger`, `--success` | ใช้ชื่อ token ไม่ใช้ hex |

## กฎและพฤติกรรม (R1, R2)

### สิทธิ์
- ผู้มีสิทธิ์แก้หน้านักเรียน (เจ้าหน้าที่ทะเบียนโรงเรียน ตามการตั้งค่าสิทธิ์เดิม): เห็นปุ่ม "เปลี่ยนชื่อ-สกุล" และคอลัมน์ "จัดการ" (แก้/ลบ) บันทึกได้
- ผู้ดูอย่างเดียว (เจ้าหน้าที่ส่วนกลางเมืองพัทยา): เห็นตารางประวัติ (A2 ค) ไม่มีปุ่ม "เปลี่ยนชื่อ-สกุล" ไม่มีคอลัมน์จัดการ · ค้นด้วยชื่อเดิมได้ · server ต้องปฏิเสธการเขียนจากผู้ไม่มีสิทธิ์ด้วย

### เปลี่ยนชื่อ (Modal A3)
- เปิดจากปุ่ม "เปลี่ยนชื่อ-สกุล" หรือลิงก์ใน Alert ที่ช่องชื่อ (เลื่อนไปส่วนประวัติแล้วเปิด Modal) · แก้ชื่อในฟอร์มปกติ = แก้คำผิด ไม่เกิดประวัติ
- แสดง "ชื่อปัจจุบัน" (อ่านอย่างเดียว) · ฟอร์ม "ชื่อใหม่" ตั้งต้นด้วยชื่อปัจจุบัน (OQ12): คำนำหน้า*, ชื่อ ไทย*/อังกฤษ/อื่นๆ, ชื่อกลาง ไทย/อังกฤษ/อื่นๆ (ไม่บังคับ), นามสกุล ไทย*/อังกฤษ/อื่นๆ · ชื่อกลางอยู่ระหว่างชื่อกับนามสกุลของแต่ละภาษา (OQ16)
- วันที่มีผล* (พ.ศ. `dd/mm/yyyy`): ไม่เกินวันนี้ (OQ3) และไม่ก่อนวันที่มีผลของรายการล่าสุด (วันเดียวกันได้) · รายการแรก: มีแค่ขอบบน · hint "ตั้งแต่ <วันที่มีผลของรายการล่าสุด> ถึงวันนี้" · error (A4 ค) "วันที่มีผลต้องไม่ก่อน <วันที่> (วันที่มีผลของรายการล่าสุด)" + `Alert warning` ทางแก้ (ลบรายการล่าสุดก่อน แล้วบันทึกใหม่ตามลำดับ)
- เหตุผล* พิมพ์อิสระ (OQ13) · ไฟล์หลักฐาน* บังคับ 1 ไฟล์ (OQ11)
- ผู้บันทึกและเวลาเก็บอัตโนมัติ (ไม่มีช่องกรอก)
- ชื่อใหม่ต้องต่างจากชื่อเดิมอย่างน้อย 1 ส่วน (คำนำหน้า ชื่อ ชื่อกลาง นามสกุล · ทุกภาษา)
- บันทึกทันที แยกจาก `FormActions` ของฟอร์มหลัก (OQ10) · บันทึกเปลี่ยนชื่อ + อัปเดตชื่อปัจจุบันใน transaction เดียว · ไม่ตรวจชื่อกับทะเบียนราษฎร (OQ5)
- หลังบันทึก: แถวใหม่บนสุด · ชื่อในหัวหน้า/ฟอร์มเปลี่ยนเป็นชื่อใหม่ · `Alert variant="success"` "บันทึกแล้ว" ที่หัวส่วนประวัติ `role="status"` (OQ24)
- ฟอร์มหลักมีแก้ค้าง: คงการแก้อื่น อัปเดตเฉพาะช่องชื่อ ชื่อใหม่ · **dev ต้องกันการกด "บันทึก" ฟอร์มหลักเขียนชื่อเก่าทับ** (OQ23) · กฎเดียวกันหลังแก้/ลบรายการล่าสุด

### ลำดับและ "รายการล่าสุด"
- เรียงตามวันที่มีผล ถ้าเท่ากันใช้เวลาบันทึก · ตารางล่าสุดอยู่บน (OQ14) · "รายการล่าสุด" = รายการท้ายสายประวัติ (ชื่อใหม่ = ชื่อปัจจุบัน) ไม่ใช่วันที่มากสุดอย่างเดียว
- ประวัติเป็นสายเดียวต่อกันเสมอ: ชื่อเดิมของรายการ n = ชื่อใหม่ของรายการ n-1 · ชื่อเดิมของรายการแรก = ชื่อก่อนบันทึกครั้งแรก

### แก้รายการล่าสุด (A5)
- แก้ได้ทุกช่องยกเว้น "ชื่อเดิม" (อ่านอย่างเดียว · OQ28) · Alert warning แจ้งว่าแก้ชื่อใหม่แล้วชื่อปัจจุบันเปลี่ยนตาม
- ชื่อใหม่เทียบกับ "ชื่อเดิม" ของรายการนั้น ไม่ใช่ชื่อปัจจุบัน · error ใน A5: "ชื่อใหม่ยังเหมือนชื่อเดิม · แก้อย่างน้อย 1 ส่วน" (N6 แก้แล้ว)
- วันที่: ตั้งแต่วันที่มีผลของรายการก่อนหน้า ถึงวันนี้ (hint + error บอกวันขั้นต่ำ + ทางแก้)
- เหตุผลบังคับ · ไฟล์: เปลี่ยนได้ (ไฟล์ใหม่แทนที่เมื่อกดบันทึก · ลบไฟล์ใหม่ = ใช้ไฟล์เดิมต่อ) เอาไฟล์ออกให้ว่างไม่ได้
- บันทึกแล้วชื่อปัจจุบันเปลี่ยนตาม · log ผู้แก้ + เวลาใน `HistorySection`

### แก้รายการเก่า (A8)
- แก้ได้เฉพาะเหตุผล (บังคับ) และไฟล์หลักฐาน · ชื่อเดิม/ชื่อใหม่/วันที่มีผล อ่านอย่างเดียว · ไม่มีปุ่มลบ · ไม่กระทบชื่อปัจจุบัน
- Alert primary อธิบาย: ถ้าต้องแก้ชื่อ/วันที่ ให้ลบรายการที่ใหม่กว่าก่อน (ทีละรายการจากล่าสุด)

### ลบ (A6)
- ลบได้เฉพาะรายการล่าสุด · `ConfirmDialog tone="danger"` แสดงวันที่มีผล + ชื่อเดิม → ชื่อใหม่ + Alert warning "ชื่อปัจจุบันจะกลับเป็น <ชื่อเดิมของรายการ>"
- ต้องกรอก "เหตุผลที่ลบ" (บังคับ) ปุ่มลบ disabled จนกรอก (`confirmDisabled`)
- รายการที่ลบไม่แสดงในตาราง (OQ15) · เก็บผู้ลบ + เวลา + เหตุผลใน `HistorySection` · ลบทีละรายการจนหมด → ชื่อปัจจุบัน = ชื่อเดิมก่อนรายการแรก · แสดง empty state (A2 ก)

### แก้คำผิดในฟอร์มปกติเมื่อมีประวัติ (A9 ก · OQ27)
- ขึ้นเมื่อกด "บันทึก"/"บันทึกและคนถัดไป" ของฟอร์มหลัก และช่องชื่อ-สกุล (ทุกภาษา รวมชื่อกลาง) ถูกแก้ ขณะที่มีประวัติ · ไม่มีประวัติ = บันทึกตามเดิม ไม่ถาม
- `ConfirmDialog tone="primary"` หัว "แก้ชื่อในประวัติล่าสุดด้วย?" แสดงชื่อที่เปลี่ยน + บอกให้กดยกเลิกแล้วใช้ปุ่ม "เปลี่ยนชื่อ-สกุล" ถ้าเป็นการเปลี่ยนตามกฎหมาย · "ยกเลิก" = กลับฟอร์ม การแก้ยังอยู่ ไม่บันทึก · "แก้ชื่อและบันทึก" = บันทึกฟอร์ม + แก้ "ชื่อใหม่" ของรายการล่าสุด (ไม่สร้างรายการใหม่ · log ผู้แก้ใน `HistorySection`)

### ข้อมูลเปลี่ยนระหว่างเปิดหน้า (A5 ง, A6 ค · ใช้กับ A8 และ Modal เพิ่ม)
- server ตรวจซ้ำตอนบันทึก/ลบ ว่ารายการที่แก้/ลบยังเป็นรายการล่าสุด (และวันที่ยังผ่านกฎ) · ไม่ผ่าน (เช่น 409) → `Alert variant="danger"` ข้อความ "บันทึกไม่ได้ เพราะประวัติชื่อ-สกุลของนักเรียนคนนี้ถูกเปลี่ยนระหว่างที่เปิดหน้านี้ รายการนี้อาจไม่ใช่รายการล่าสุดแล้ว · กดโหลดใหม่…" + ปุ่ม `secondary-outline` `RotateCw` "โหลดใหม่" (ปิด Modal/dialog แล้วโหลดส่วนประวัติใหม่ ข้อมูลที่กรอกหาย) · ปุ่มบันทึก/ลบซ่อนหรือ disabled (ถ้อยคำอนุมัติแล้ว OQ29)

### ค้นด้วยชื่อเดิม (A7)
- คำค้นในช่องชื่อ-สกุลของหน้ารายชื่อจับชื่อเดิมด้วย · ค้นจากประวัติที่ยังอยู่เท่านั้น (ไม่รวมรายการที่ลบ ไม่รวมค่าก่อนแก้) · แถวที่ตรงเพราะชื่อเดิมแสดง `Status soft` primary "ชื่อเดิม: <ชื่อที่ตรง>" ใต้ชื่อปัจจุบัน (ข้อความ + จุดสี) · ชื่อยาว: แสดงเฉพาะส่วนที่ตรงหรือให้ตัดบรรทัด (review RV17)

### เอกสาร
- เอกสารที่ออกใหม่ใช้ชื่อปัจจุบัน (ฝั่ง dev ไม่มี UI) · เอกสารที่ออกก่อนหน้า (พิมพ์ซ้ำ) ยังไม่ตัดสิน = OQ7

### ไฟล์หลักฐาน
- ชนิด PDF / JPG / PNG เท่านั้น · ขนาดไม่เกิน 4 MB ต่อไฟล์ (`MAX_UPLOAD_BYTES` เดิมของ SB · OQ6) · **บังคับ 1 ไฟล์ต่อรายการ** (OQ11) · ไม่บันทึกถ้ายังไม่มีไฟล์ที่อัปโหลดเสร็จ
- ปุ่มบันทึก disabled ระหว่างอัปโหลด (A3 ก) พร้อมข้อความอธิบาย
- ผิดชนิด/ใหญ่เกิน: ไม่อัปโหลด + error แบบ A4 `ไฟล์ "<ชื่อ>" ใช้ไม่ได้ · รับเฉพาะ PDF, JPG, PNG ขนาดไม่เกิน 4 MB` / `ไฟล์ "<ชื่อ>" (6.3 MB) ใหญ่เกิน 4 MB · ลดขนาดหรือสแกนใหม่แล้วเลือกอีกครั้ง` · อัปโหลดล้มเหลว (เครือข่าย) = แถวไฟล์ขอบแดง + "อัปโหลดไม่สำเร็จ · ตรวจสอบการเชื่อมต่อ แล้วลบไฟล์และเลือกใหม่อีกครั้ง"
- ต้องตรวจชนิดและขนาดเอง: `FileDrop` `accept` ไม่กรองตอนลาก-วาง และ `onFile` ได้ไฟล์ทุกไฟล์ที่ลาก · ลากหลายไฟล์ → รับแรกหรือ error "เลือกได้ 1 ไฟล์" (D1 ไม่ได้ระบุ · review N8)
- ลิงก์เปิดไฟล์ `target="_blank"` ใส่ `rel="noopener noreferrer"`

### ปิด Modal / state
- ยกเลิก / Esc / คลิกพื้นหลัง ขณะมีการแก้หรือไฟล์ → `ConfirmDialog tone="primary"` "ทิ้งข้อมูลที่แก้ไข?" / "ข้อมูลที่กรอกและไฟล์ที่อัปโหลดในหน้าต่างนี้จะไม่ถูกบันทึก" ปุ่ม "กลับไปแก้ไข" / "ทิ้งข้อมูล" · ไม่มีการแก้ = ปิดทันที (OQ25)
- กำลังบันทึก: `Button pending` · ปิดปุ่มยกเลิก/ลบไฟล์ · Esc/พื้นหลังไม่ปิด
- บันทึกไม่สำเร็จ (ฝั่งระบบ): `Alert variant="danger"` เหนือปุ่ม รับโฟกัส · ข้อมูลที่กรอกยังอยู่ · "บันทึกไม่สำเร็จ ข้อมูลที่กรอกยังอยู่ · ตรวจสอบการเชื่อมต่อแล้วกด "บันทึก" อีกครั้ง · ถ้ายังไม่ได้ ติดต่อผู้ดูแลระบบ"
- Validation (ทุก error ใช้ `FormField error`): กดบันทึกแล้วโฟกัสช่อง error แรก · "ชื่อใหม่ยังเหมือนชื่อปัจจุบัน · แก้อย่างน้อย 1 ส่วน" · "วันที่มีผลต้องไม่เกินวันนี้ (<วันนี้ พ.ศ.>)" · "วันที่มีผลต้องไม่ก่อน <วันที่ รายการก่อนหน้า>…" · "กรอกเหตุผลการเปลี่ยนชื่อ-สกุล" · error ไฟล์ข้างบน
- ข้อความ error ใน `FormField` เป็น string บรรทัดเดียว (`h-4`) และ hint ถูกซ่อนเมื่อมี error · error ต้องสั้นพอบรรทัดเดียว (ราว 70 ตัวอักษรที่ 12px ในช่อง Modal) · วิธีแก้ที่ยาวใช้ `Alert warning` เหนือช่อง (A4 ค, A5 ค) (N2 แก้แล้ว)
- Loading: `SkeletonLines` 3 แถว `role="status"` `aria-label="กำลังโหลดประวัติชื่อ-สกุล"` · Empty: "ยังไม่มีประวัติการเปลี่ยนชื่อ-สกุล" + ปุ่ม "เปลี่ยนชื่อ-สกุล" (เฉพาะผู้มีสิทธิ์)

## a11y
- Modal / ConfirmDialog: `role="dialog"` `aria-modal="true"` `aria-labelledby` หัวเรื่อง · โฟกัสเข้า dialog เมื่อเปิด · คืนโฟกัสปุ่มที่เปิดเมื่อปิด · Esc ปิด (ยกเว้นกำลังบันทึก)
- ปุ่มไอคอน (แก้/ลบ/ลบไฟล์/ย้อนกลับ): `aria-label` ไทยที่ระบุแถว เช่น "แก้ไขประวัติ 15/08/2568", "ลบประวัติ 15/08/2568", "แก้ไขเหตุผล/หลักฐาน ประวัติ 03/06/2566", "ลบไฟล์ <ชื่อไฟล์>" + `Tooltip`
- ช่องกรอกทุกช่องมี `<label>` ผูก `htmlFor`/`id` · `aria-required` ในช่องบังคับ · error: `aria-invalid="true"` + `aria-describedby` ชี้ id error (`${id}-error`) · hint ผูก `${id}-hint`
- ไอคอนตกแต่ง `aria-hidden="true"` · ป้ายสถานะ = ข้อความ + จุดสี (ไม่ใช้สีอย่างเดียว) · ตารางมี `<th>` ตามหัวคอลัมน์
- progress อัปโหลด `role="progressbar"` `aria-valuenow/min/max` `aria-label` + ข้อความ %
- Alert สำเร็จ `role="status"` · Alert error / ข้อมูลเปลี่ยน `role="alert"` · Alert บันทึกไม่สำเร็จรับโฟกัส (`tabIndex={-1}`) (ดูงาน OQ30)
- ช่องชื่อ/นามสกุล: `name` มีความหมาย + `autoComplete="off"` · วันที่ `inputMode="numeric"`
- ลำดับโฟกัส Modal: หัว → ชื่อปัจจุบัน (ข้อความ) → ชื่อใหม่ ตามลำดับในฟอร์ม → วันที่ → เหตุผล → ไฟล์ → ยกเลิก → บันทึก (ปุ่มบันทึกอยู่ท้ายสุด)

## งานที่ dev ต้องทำกับ DS (ผู้ใช้ตัดสินแล้ว · ไม่แก้ DS ใน คลังความรู้)
1. **Link variant ของ `Button` (OQ19):** เพิ่ม variant ลิงก์สี `--primary-solid` (#0e7490) ขีดเส้นใต้ `underline underline-offset-2` · ปัจจุบัน `link` = `text-primary` (#09c6dd ~2.1:1 ไม่ผ่าน AA) · ใช้ที่ลิงก์ใน Alert (A1), ลิงก์ไฟล์ (A1, A2 ค, A5, A8), ลิงก์ "กลับหน้านักเรียน"
2. **`EmptyCardBody` (OQ20 ก):** `text-fg-faint` → `text-fg-subtle` (`shared/schoolbright/empty-card-body.tsx` บรรทัด 9)
3. **เส้นโฟกัส `Input` (OQ20 ข):** `bg-primary` → `bg-primary-solid` (`shared/schoolbright/input.tsx` บรรทัด 191) · ครอบคลุมกล่องหลายบรรทัด (`CustomTextarea` `focus:border-[#09C6DD]` → `--primary-solid` 2px)
4. **`CustomTextarea` (OQ26):** เพิ่ม prop ความกว้างคอลัมน์ label (120px ใน Modal เหมือน `FormField labelWidth="compact"`) · ปัจจุบัน label `sm:w-[190px]` และ error `sm:pl-[198px]` คงที่
5. **Placeholder + ช่องหลายบรรทัด (OQ21):** `Input` placeholder `placeholder:text-fg-subtle` → `text-gray-400` ตาม DESIGN.md (ใช้เป็นตัวอย่างเท่านั้น ไม่แทน label/hint) · ช่องเหตุผลเป็นกล่อง (`CustomTextarea`) ไม่ใช่ `Input multiline`
6. **`Input` error:** DESIGN.md กำหนดเส้น error แต่ `Input` ไม่เปลี่ยนเส้นล่างเป็นแดง · artboard วาดตาม component (ข้อความ error ผ่าน `FormField error`) · ให้ทีม DS ตัดสิน
7. **ถ้อยคำ i18n ใหม่ (th/en):** `fields.middleName*`, "ประวัติชื่อ-สกุล", "เปลี่ยนชื่อ-สกุล", ข้อความ error/Alert/ConfirmDialog ข้างบน
8. **OQ30 (DS gap a11y · ตัดสินแล้ว 2026-11-27: dev ขยาย component ตอน build · ไม่แก้ DS ใน คลังความรู้):** (ก) `CustomTextarea` ผูก `<label htmlFor>`/`id`, error มี id + `role="alert"` + `aria-describedby`/`aria-invalid` (ข) `FileDrop` เส้นโฟกัส `focus-within` (`ring` สี `--primary-solid`) + ขอบแดงเมื่อ error (ค) `Alert` ที่ต้องเป็น `role="alert"`/`role="status"` หรือรับโฟกัส ห่อที่หน้าเรียกใช้ หรือเพิ่ม prop
## ข้อ "ต่ำ" จาก review (ยังไม่แก้ใน design)
- RV13 เลือกไฟล์แล้วซ่อน `FileDrop` แสดงแถวไฟล์ + "เปลี่ยนไฟล์" (แบบ A5)
- RV14 วางปุ่มบันทึก/ยกเลิกนอกส่วนที่เลื่อน (footer แยกแบบ `ModalImport`) ถ้าทำได้ · อย่างน้อยให้ Modal เลื่อนได้และโฟกัสเห็นปุ่ม
- RV15 ตารางประวัติไม่แสดงชื่อ (อื่นๆ) → เพิ่มบรรทัดรองเมื่อมีค่า (ถ้าทีมต้องการ)
- RV16 จอ < 640px: `DataTable mobileLayout="cards"` (ไม่มี artboard)
- RV17 ป้ายชื่อเดิมที่ยาว: อย่าให้ล้นคอลัมน์
- N5 ปุ่มปิด (X) ของ `Modal` ไม่ได้ระบุ (DS `aria-label="close"` เป็นอังกฤษ) · N7 ปุ่ม "ทิ้งข้อมูล" เป็น `tone="primary"` · (N4, N6, N9 แก้แล้วใน v11) · dev: ใช้ `4&nbsp;MB` ในข้อความจริงด้วย

## OQ ที่ยังเปิด
- OQ1 ระเบียบ ศธ. กำหนดให้หมายเหตุชื่อเดิมบน ปพ. หรือไม่ (ไม่ block)
- OQ7 พิมพ์ซ้ำเอกสารที่ออกก่อนเปลี่ยนชื่อใช้ชื่อใด (SB ยังไม่เก็บประวัติการออกเอกสาร) · dev: เอกสารที่ออกใหม่ใช้ชื่อปัจจุบันเท่านั้น
- OQ8 แสดงชื่อกลางบนใบรับรองสภาพนักเรียน/ปพ. ไหม (เอกสารอยู่ module students)
- (OQ30 ตัดสินแล้ว: dev ขยาย component ตอน build · ดูงาน dev ข้อ 8)

## สิ่งที่ยังไม่ได้ตรวจ
- ตรวจจาก HTML ของ artboard ไม่ได้ render ภาพจริง · ไม่ได้ตรวจ dark mode, จอมือถือ (< 640px), focus state นอก A3/A4, การใช้ screen reader, สีแต่ละค่าด้วยเครื่องมือวัด (คำนวณจากค่า) · ไม่มี `wcag-aa.md` ของทีม (ใช้ WCAG 2.1/2.2 AA) · ยังไม่มี brand ของโปรเจกต์ · ยังไม่ได้ตรวจ API/สิทธิ์ฝั่ง server (ฝั่ง dev)
