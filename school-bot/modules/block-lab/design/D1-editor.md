---
module: block-lab
design: D1
status: published
updated: 2026-11-04
---

# Block Lab: D1 Editor Design Specs

> **หมายเหตุ:** ประวัติการออกแบบและการแก้ไข Canvas ทุกเวอร์ชัน (v1 ถึง v385) ถูกย้ายไปเก็บที่ [archive/D1-editor-history.md](./archive/D1-editor-history.md)

## 1. ภาพรวมการออกแบบพื้นที่ต่อบล็อก (Block Editor)

- **Canvas Artboard:** `Main-A2` และ `BlocksPaneA2`
- **ความละเอียดหน้าจอ:** 1920×1080 (Responsive Minimum: 1280×800)
- **แถบเครื่องมือ:** 16 หมวดบล็อกตามมาตรฐาน SchoolBot (ตรงกับ Mixly และ mBlock)
- **พื้นที่เขียนโค้ด:** Dual-mode (โหมดต่อบล็อก Blockly / โหมดดูโค้ด Arduino C++ อ่านอย่างเดียว)
- **สถานะ:** ตรวจสอบผ่านตามเกณฑ์ R1..R3, R10..R12, R14, R16..R18, R21..R22
