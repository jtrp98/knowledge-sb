---
updated: 2026-12-29
scope: เกณฑ์ Accessibility กลางของทีม (WCAG 2.1 AA + 2.2 Target Size · SSOT)
used_by: ux-ui-designer, fe-engineer, qa-engineer, session หลัก
---

# เกณฑ์ Accessibility: WCAG 2.1 AA (A11Y1–A11Y12)

เกณฑ์มาตรฐานกลางของทีมทุกโปรเจกต์ · อ้างเป็นเลขข้อ เช่น `A11Y1`, `A11Y6` · บน macOS ตรวจร่วมกับ `hig-foundations.md`

| ข้อ | หมวด | เกณฑ์วัดได้ (WCAG) | ความรุนแรงเมื่อไม่ผ่าน |
|---|---|---|---|
| A11Y1 | Text Contrast | ข้อความปกติ ≥ **4.5:1** · ข้อความใหญ่ (≥ 18pt / 24px หรือ ≥ 14pt / 18.67px ตัวหนา) ≥ **3:1** (WCAG 1.4.3) · ต้องคำนวณจากค่าสีจริงใน DS ไม่กะด้วยตา | สูง |
| A11Y2 | Non-Text Contrast | ขอบ input, ปุ่ม outline, focus ring, ไอคอนสื่อความหมาย และกราฟิกที่จำเป็น ≥ **3:1** กับพื้นหลังข้างเคียง (WCAG 1.4.11) | สูง (ถ้ามองไม่เห็นควบคุม) / กลาง |
| A11Y3 | Non-Color Cue | ห้ามใช้สีอย่างเดียวสื่อสถานะ ข้อผิดพลาด หรือลิงก์ — ต้องมีข้อความ ไอคอน หรือเส้นใต้คู่เสมอ (WCAG 1.4.1) | สูง |
| A11Y4 | Target Size | เว็บ/สัมผัสแนะนำ **≥ 44×44px** · ขั้นต่ำ WCAG 2.2 AA (2.5.8) = **24×24 CSS px** (หรือมีระยะเว้นรอบเป้าเพียงพอ) · macOS ดู `hig-foundations.md` (ปริยาย 28pt ต่ำสุด 20pt) | สูง (กดไม่ได้/ชนกัน) / กลาง |
| A11Y5 | Keyboard Operability | ทุกการทำงาน (นำทาง, เปิด/ปิดเมนู, เลือกตัวเลือก, ส่งฟอร์ม) ทำได้ด้วยคีย์บอร์ดล้วน (Tab, Shift+Tab, Enter, Space, Esc, Arrow · WCAG 2.1.1) | สูง |
| A11Y6 | Visible Focus | ทุก interactive element มี `:focus-visible` ชัด ≥ 3:1 · ห้าม `outline: none` โดยไม่มีตัวแทน · sticky header/footer ต้องไม่บัง element ที่โฟกัส (WCAG 2.4.7, 2.4.11) | สูง |
| A11Y7 | Modal & Overlay Focus | เปิด Modal/Drawer แล้ว focus ย้ายเข้าข้างใน, กด Esc ปิดได้, ปิดแล้ว focus กลับไปที่ปุ่มที่เปิด (WCAG 2.1.2, 2.4.3) | กลาง |
| A11Y8 | Semantic HTML & Headings | `<button>` สำหรับ action, `<a>` สำหรับลิงก์, `<label for>` คู่ทุกช่องกรอก, `<table>` มี `<th>` สำหรับตารางข้อมูล, `<h1>–<h6>` เรียงลำดับไม่ข้ามมั่ว (WCAG 1.3.1, 4.1.2) | กลาง |
| A11Y9 | Names, Alt & Live Regions | ปุ่มไอคอนล้วนมี `aria-label` · ภาพสื่อความหมายมี `alt` · ไอคอน/ภาพตกแต่งใส่ `aria-hidden="true"` / `alt=""` · toast/validation แบบ async ใช้ `aria-live="polite"` หรือ `role="alert"` | กลาง |
| A11Y10 | Disabled with Reason | ปุ่มที่ปิดใช้งานและผู้ใช้ต้องรู้สาเหตุ ให้ใช้ `aria-disabled="true"` คู่คำอธิบายที่โฟกัส/อ่านได้ ไม่ปิดเงียบจนเดาไม่ได้ | กลาง |
| A11Y11 | Zoom, Reflow & Text Spacing | ห้าม `user-scalable=no` หรือ `maximum-scale=1` · ไม่พังเมื่อขยาย 200% หรือปรับระยะข้อความตาม WCAG 1.4.12 (`line-height` 1.5×, ย่อหน้า 2×, letter 0.12×, word 0.16×) | สูง (ปิด zoom) / กลาง |
| A11Y12 | Reduced Motion | รองรับ `@media (prefers-reduced-motion: reduce)` ลด/แทนการเคลื่อนที่ด้วย fade สั้น ๆ แต่คง indicator สถานะและ focus ไว้ | กลาง |

## สูตรคำนวณ Contrast (ใช้ทวนซ้ำใน `/ux-delivery`)

แปลง sRGB (`R, G, B` ใน `[0, 1]`) เป็น linear: `c <= 0.04045 ? c/12.92 : ((c+0.055)/1.055)^2.4` → Relative Luminance `L = 0.2126R + 0.7152G + 0.0722B` → Contrast Ratio = `(L1 + 0.05) / (L2 + 0.05)` โดย `L1 ≥ L2`
