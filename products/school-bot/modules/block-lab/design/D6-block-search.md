---
module: block-lab
design: D6
covers: [R23, R11, R19]
canvas: C1
updated: 2026-12-11
---

# D6 ค้นหาบล็อกทุกหมวด (R23 · BT-37)

ทำตาม **โค้ดจริงที่ dev ทำแล้ว** (`sb-web-school-robot/app/frontend/src/modes/block-programming/search/` + `components/shared/LabTopBar.tsx`) + DS · ผู้ใช้สั่งข้ามสถานะ `approved` (module เพิ่งกลับเป็น `draft` เพราะแก้ R11/R19/R23 (4) ให้ตรงโค้ด 2026-12-11 · ไม่ใช่ req ใหม่) · ภาพแนวคิด `mockup/BT-37-block-search.html` ใช้อ้างอิงเท่านั้น

## Canvas

- C1 https://claude.ai/artifact/YYgSHL2aCtVbkDTgBQBzTV (shared ในองค์กร · ผู้ใช้อนุญาต publish ต่อ 2026-10-26)
- **publish แล้ว C1 v419** (id 1796983466-f957 · 2026-12-11 · ตาม OQ236/OQ237: v418 ดึง DS ใหม่ · v419 `WindowBarA2` + `BlockSearchA2`) · ก่อนหน้า C1 v417 (id 1796982940-c7ff) · ขั้น: v415 (1796982644-abcf) คัดลอกไฟล์ DS · v416 (1796982936-d8c9) artboard + แถบบน + เมนู · v417 ใส่ลิงก์ CSS ของ DS ใน `Main-A2`
- **ยังไม่ได้ render ตรวจ** (ไม่ได้เปิดดูภาพจริง)

| Artboard | เปลี่ยน |
|---|---|
| `BlockSearchA2.dc.html` (ใหม่ · หน้า Ver.1 · x −292 y 12200 · 1440×3800) | สถานะครบ 10 ข้อ (ด้านล่าง) · ภาพนิ่ง |
| `WindowBarA2.dc.html` | ช่องยืดกลาง (`.mt-gap`) = ช่องค้นหา `sb-search` · **ตัด tab บล็อก/โค้ด + เส้นคั่นหน้า tab + popover กลับโหมดบล็อก** (R19 ยกเลิก) · prop ใหม่ `search` (idle / typing / narrow) + `query` · prop `mode` คงไว้ไม่ใช้ (Main-A2 ยังส่งมา) |
| `ContextMenuA2.dc.html` | ตัดรายการ "ค้นหาบล็อก" ออกจากเมนูพื้นที่ว่าง (R21 (3) · OQ232) · Tweak `search` ไม่เปิดแถบค้นหาแล้ว (markup แถบเดิมยังอยู่แต่เข้าไม่ถึง) |
| `Main-A2.dc.html` | เพิ่ม `<link>` tokens.css + bundle.css ของ DS ใน head เท่านั้น (ให้แถบที่ import มีสไตล์ช่องค้นหา) |
| `ds/school-bot-studio/` (ใหม่) | คัดลอกจาก DS ฝั่งเซิร์ฟเวอร์: `tokens.json` `tokens.css` `components/bundle.css` + record ใน `canvas.json` `designSystems` · มาสคอต #4 (แว่นขยาย) คัดลอกเป็น asset `/_blob/10684574c229e53275b85a8c0d2915f2` |

ลำดับแถบบนบน C1 หลังแก้: บ้าน │ ☰ │ โลโก้ (+ชิปคลาวด์) · **ช่องค้นหา (ยืด)** · ชื่องาน+สถานะบันทึก │ สถานะอุปกรณ์ + (i) + เปลี่ยนอุปกรณ์ │ ปุ่มหน้าต่าง · ยังขาด ชิปทีม/เครือข่าย และ `UpdatePill` ตาม R11 ใหม่ (นอกขอบเขต · OQ238)

## สถานะใน `BlockSearchA2` (BT-37-pending §3)

1. ปกติ Windows (ป้าย `Ctrl` `K`) · 2. ปกติ Mac (`⌘` `K`) · 3. แบบแคบ = `sb-ibtn` ไอคอน search + tooltip "ค้นหาบล็อก (Ctrl+K)" · 4. พิมพ์ "ทำซ้ำ" + รายการใต้ช่อง (3 บล็อกหมวดควบคุม · แถวแรกถูกเลือก + ป้าย Enter) · 5. ไม่พบ (มาสคอต #4 + `sb-empty-title`/`sb-empty-body`) · 6. หมวดว่าง = แถวนำทาง "ไปที่หมวด <ชื่อ> · ยังไม่มีบล็อก" · 7. Ctrl/⌘+K มีผล "ตั้ง" (ตัวแปร 1 · Display 1 · ชิปกรอง ทั้งหมด/หมวด) · 8. Ctrl/⌘+K กรองหมวด Display · 9. Ctrl/⌘+K เพิ่งเปิด (คำว่าง · ไม่มีรายการ/ชิป) · 10. หลังเลือก: คงคำในช่อง + toast "เพิ่มบล็อกแล้ว" [เลิกทำ] (หมวดเปิด/แผงที่ซ่อนแสดงขึ้น/เลื่อนให้เห็นบล็อก ระบุเป็นคำบรรยาย ไม่ได้วาดพื้นที่ต่อบล็อก)
- **ไม่ทำ:** สถานะโหมดโค้ด (ช่องปิดใช้) · ยกเลิกแล้ว (R23 (4) แก้ 2026-12-11 · ช่องและ Ctrl+K ใช้ได้ตลอด)
- บล็อกในแถวผล = `BlockA2` ชุดจริงจาก `BlocksPaneA2` (หมวด 2: ทำซ้ำ [10] ครั้ง · ทำซ้ำตลอด · ทำซ้ำจนกว่า () · หมวด 6: ตั้ง [ตัวแปร] เป็น [0] · หมวด 13: ตั้งความสว่าง {อุปกรณ์} เป็น [128]) · อุปกรณ์เป็น dropdown ชื่อ (R16 · แก้ X62) · ชื่อ "ไฟ LED 1" เป็นชื่อตัวอย่าง
- ตำแหน่งรายการใต้ช่อง (`left` 364px) เป็นค่าวางภาพให้ชิดซ้ายช่องที่ 1440 เท่านั้น (ของจริง = `sb-search-pop` left 0 ของช่อง)

## DS ที่ใช้ (School Bot Studio DS · Artifact DgwzCEnx… version 1796981882-21cf · คัดลอก 2026-12-11)

| ส่วน | ชื่อ token / component ของ DS (+ ค่า) |
|---|---|
| ช่องค้นหา | `SearchField` `sb-search`: สูง `control-sm` 44 · `radius-md` · ขอบ `border-default` `border-strong` · พื้น `background` · ไอคอน `search` `icon-md` **20** · คำใบ้ 16/500 `text-secondary` · เปิดอยู่ `is-open` = `surface` + ขอบ `action-primary` + `focus-halo` 3px · กว้าง = เต็มช่องยืด |
| ป้ายคีย์ลัด | `sb-kbd` / `sb-kbds` 12/700 · `radius-sm` · คำ "Ctrl"+"K" / "⌘"+"K" · ซ่อนเมื่อเปิด/มีคำ |
| ปุ่ม x / แบบแคบ | `sb-ibtn` (`control-sm` 44) ไอคอน `x` / `search` |
| รายการใต้ช่อง | `sb-pop sb-search-pop` กว้าง `search-pop-width` 560 · ห่าง `space-2` · ไม่มี scrim/ชิป |
| กล่อง Ctrl/⌘+K | `sb-search-dialog` กว้าง `search-dialog-width` 760 · บน `search-dialog-top` 88 · `z-search` 80 · `sb-search-scrim` (`scrim`) คลุมแถบบน + ปุ่มหยุด (OQ235) · หัว `sb-search-head` `control-lg` 56 ช่องพิมพ์ **16**/600 |
| ชิปกรอง | `FilterChip` `sb-chips` + `sb-chip` สูง `control-sm` **44** · เลือก = `aria-pressed` + `sb-chip-check` · ชิปสีหมวด `sb-catrail-chip sb-cat-<หมวด>` |
| หัวกลุ่ม / แถว | `sb-search-ghead` 14/700 + `sb-search-n` · `sb-search-row` ≥ `control-lg` 56 · เลือก = `action-primary-subtle` + focus ใน `focus-width` · `sb-search-go` "ไปที่หมวด <ชื่อ>" + `sb-kbd` Enter (แถวที่เลือก) |
| ท้ายรายการ | `sb-search-foot` 12 · ไอคอน `chevron-up`/`chevron-down` เลือก · Enter เพิ่มบล็อก · Esc ปิด |
| ไม่พบ | `sb-search-empty` + `sb-empty-title` 24/700 + `sb-empty-body` 16 · มาสคอต pose04 (แว่นขยาย) ≤ 150 |
| หลังเลือก | `Toast` `sb-toast` + `sb-toast-undo` "เลิกทำ" |
| บล็อก | `Block` (บน canvas = `BlockA2` ของ C1) |

## ต้องแจ้ง dev ปรับให้ตรง DS (ผู้ใช้ตัดสิน 2026-12-11)

- ชิปกรองหมวด **36 → 44** (`sb-chip` / `control-sm`) · ข้อความชิป 14 → 16/600 ตาม `sb-chip`
- ไอคอนแว่นขยาย **22 → 20** (`icon-md`) ทั้งในช่องและหัวกล่อง
- ช่องพิมพ์หัวกล่อง Ctrl+K **17 → 16**/600
- ใช้คลาส/ค่าของ `SearchField` + `SearchResults` แทนค่า Tailwind ลอย ๆ (`h-[44px]` `rounded-[12px]` `w-[560px]` `top-[88px]` `z-[80]` ฯลฯ)
- 360/300/180, หลอดไฟ และไม่มี "ไปที่หมวด" ในแถวบล็อก = ตรง DS แล้ว (OQ236/OQ237) · ยังต่างจาก DS: `BlockPill` แทน `Block` · Esc ในหัวกล่อง · ขนาดข้อความ/มาสคอตตอนไม่พบ (D6 ยึด DS)

## DS gap

ไม่มี DS gap (2 ข้อเดิมปิดแล้ว 2026-12-11 · DS version 1796983400-40ee · คัดลอกเข้า C1 v418):
- OQ236 answered (ตามโค้ด): ช่องอยู่ใน `sb-search-wrap` กว้างไม่เกิน `search-field-max` 360 · แคบกว่า `search-field-hint-min` 300 ซ่อนป้ายคีย์ · แคบกว่า `search-field-min` 180 เหลือ `sb-ibtn sb-search-btn` (container query) → `WindowBarA2` แก้แล้ว C1 v419
- OQ237 answered (ตามโค้ด): แถวบล็อก = `sb-search-tip` (`sensor-tip-size` 30 · ไอคอน `lightbulb` ของ DS เฉพาะบล็อกเซนเซอร์ · บล็อกอื่นเว้นที่เท่ากัน · ภาพจริงรอ BT-100) + `Block` · **ไม่มี "ไปที่หมวด"** (มีเฉพาะแถวทางเข้าหมวด/กลุ่ม) → `BlockSearchA2` แก้แล้ว C1 v419 · ตัวอย่างบน canvas ไม่มีบล็อกเซนเซอร์ จึงเห็นเฉพาะที่เว้นว่าง
- ข้อความ "ไม่พบ" (คำแนะนำ) และชื่อหมวดว่างตัวอย่าง ใช้ placeholder ในวงเล็บ รอข้อความ i18n ในโค้ด (ไม่ใช่ DS gap · OQ238)

## Heuristics / HIG / UD

H1 (ป้ายคีย์ลัด · `aria-live` "พบ N บล็อก ใน M หมวด" · toast) · H3 (Esc ปิด/ล้าง · เลิกทำ) · H4 (หน้าตาเดียวกันทั้ง 2 ทางเข้า · ใช้ component DS) · H5 (เลือกแล้วเพิ่มให้ ไม่ต้องลาก · ไม่ไฮไลต์แต่เลื่อนให้เห็น) · H6 (เห็นภาพบล็อกจริง ไม่ต้องจำชื่อ) · H7 (Ctrl/⌘+K) · H8 (ป้ายคีย์ลัดซ่อนเมื่อเปิด) · H9 (ไม่พบ = มาสคอต + คำแนะนำ) · UD: ใช้ได้ทั้งเมาส์ คีย์บอร์ด สัมผัส (แถว ≥ 56 · ชิป/ปุ่ม 44)

## WCAG AA (จากค่า DS · ไม่ได้วัดบนภาพจริง)

- เป้าแตะ: ช่อง 44 · ปุ่ม x / แบบแคบ 44 · ชิป 44 · แถว ≥ 56 (ผ่าน ≥ 44)
- คอนทราสต์: ตามที่ DS README ระบุ (`text-secondary` บน `background`/`surface`/`action-primary-subtle` ผ่าน AA · `action-primary` บน `action-primary-subtle` ผ่าน AA) · ไม่ได้คำนวณซ้ำ
- โฟกัส: แถวเลือก = focus ใน `focus-width` + พื้น (ไม่ใช้สีอย่างเดียว · มีป้าย Enter) · ช่อง `:focus-visible` วง `focus-width` offset 2
- ARIA: `input role=combobox` `aria-expanded` `aria-controls` `aria-activedescendant` · `listbox`/`option`/`group aria-labelledby` · กล่อง `role=dialog aria-modal` · ชิป `aria-pressed` · ป้ายคีย์ลัด `aria-hidden` (ชื่อจาก `aria-label`) · มาสคอตเป็นภาพตกแต่ง `alt=""`

## ข้อเสนอแนะ

- dev ปรับ 4 จุดในหัวข้อ "ต้องแจ้ง dev" ก่อน handoff
- ตัดสิน OQ236–OQ238 · วัดความกว้างจริง 3 ภาษา (OQ233 · R12) ยังไม่ได้ทำ
- Review ควร render ตรวจ `BlockSearchA2` และ `Main-A2` (แถบใหม่) โดยเฉพาะว่า CSS ของ DS ที่ใส่เพิ่มไม่ชนคลาสเดิมของ A2 (คลาส DS ขึ้นต้น `sb-` ทั้งหมด · tokens.css ตั้งตัวแปร `:root`)
