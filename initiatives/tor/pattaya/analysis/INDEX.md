---
updated: 2026-12-29
---

# TOR พัทยา: ผลวิเคราะห์ซอร์สโค้ด (ข้อ 5.1–5.7)

เอกสารภายใน ห้ามส่งลูกค้าและห้ามวางใน [upload](../upload/INDEX.md) · **อ่านจากซอร์สโค้ด (25 repos) เท่านั้น ยังไม่ได้ลองบนเว็บจริง** จึงห้ามใช้เปลี่ยนสถานะใน [mapping](../mapping/mapping.md) เป็น "มีแล้ว"

## สรุปตัวเลขล่าสุด (ฐาน 263 จุด Dev · 0 UNKNOWN)

| สถานะ | จำนวนจุด | % | รหัสงาน | หมายเหตุ |
|---|---:|---:|---|---|
| **MAJOR GAP** | 35 | 13.31% | 14 รหัสใน `D01–D31` | สร้างโมดูล/พอร์ทัล/Connector ใหม่ |
| **MINOR GAP** | 62 | 23.57% | 20 รหัสใน `D01–D31` | เพิ่มฟิลด์/ตัวกรอง/รายงาน/สิทธิ์ Guard/Responsive |
| **REUSE** | 68 | 25.86% | `R01–R06` | ใช้หน้าเดิมหลายขั้น + ขอรับรองแบบพิมพ์ + ชี้แจง `R06` |
| **CONFIG** | 22 | 8.37% | `C01–C05` | ตั้งค่าในหน้าเดิม ไม่ต้องแก้โค้ด |
| **READY** | 76 | 28.90% | `Q01` | พบหลักฐานตรงในโค้ด ต้องสาธิตและรัน QA จริง |
| **รวม** | **263** | **100%** | **9 กลุ่มงาน · 216–381 คน-วัน Dev** | แยกข้ออื่นกระทบ Dev 27 จุด และ NON-DEV 205 จุดไว้ต่างหาก |

## เอกสารในชุดนี้

| อยากรู้ | ไฟล์ |
|---|---|
| ภาพรวมผู้บริหาร Coverage, Manday และความเสี่ยงหลัก | [tor-executive-summary](tor-executive-summary.md) |
| แผนจัดกลุ่มเคสงาน 9 กลุ่ม ครบทั้ง 263 จุด (แยก MAJOR/MINOR/REUSE/CONFIG/READY) | [tor-scope-grouping](tor-scope-grouping.md) |
| รายละเอียด Backlog `D01–D31`, `R01–R06`, `C01–C05`, `Q01` และประมาณการคน-วัน | [tor-development-backlog](tor-development-backlog.md) |
| ตารางตรวจรายข้อ 263 จุด (+27 ข้ออื่น +205 NON-DEV) เทียบซอร์สโค้ด | [tor-compliance-matrix](tor-compliance-matrix.md) |
| หลักฐานโค้ด รุ่น Git SHA และบันทึกการวิเคราะห์แต่ละรอบ | [tor-analysis](tor-analysis.md) |

## ไฟล์อ้างอิงเฉพาะชุดวิเคราะห์โค้ด (`ref/`)

- [ref/tor-original.md](../source/tor-original.md): TOR ฉบับอ้างอิงเลขบรรทัดของชุดวิเคราะห์โค้ดเท่านั้น (**ต้นฉบับจริงและฉบับก๊อปข้อความทางการให้ยึด [source/tor-original.pdf](../source/tor-original.pdf) และ [source/tor-original.md](../source/tor-original.md)**)
- [ref/tor-analysis-prompt.md](ref/tor-analysis-prompt.md): Prompt และเกณฑ์ที่ใช้รันวิเคราะห์ TOR เทียบซอร์สโค้ด

## ใช้งานต่อกับแผนและ Backlog

- เปิดเคส PY และตามงานพัฒนา: [dev-tracker](../mapping/dev-tracker.md)
- Mapping กลางทุกข้อ TOR: [mapping](../mapping/mapping.md) · แยกตามเมนู School Bright: [by-menu](../mapping/by-menu.md)
