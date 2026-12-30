---
title: Shared UX/UI Standards (SARN Knowledge v3)
summary: แหล่งความจริงเดียวของมาตรฐาน UX/UI และสัญญาเคสที่แชร์ข้ามทุกองค์กร
status: approved
updated: 2026-12-30
---

# มาตรฐานกลาง UX/UI (`standards/ux/`)

แหล่งความจริงเดียว (SSOT) ของมาตรฐาน UX/UI และสัญญาเคส (`shared: true`) — แก้ที่เดียวมีผลกับทุกองค์กร, `ux-ui-designer` skill และ `sarn knowledge search`

## ลำดับความสำคัญเมื่อกฎขัดกัน (Precedence)

1. **ความปลอดภัย / ข้อห้ามผู้ใช้เด็ก / WCAG 2.2 AA** ([wcag-aa.md](wcag-aa.md), `UI57–UI58`, `UD4–UD5`)
2. **Design System ของผลิตภัณฑ์ + `products/<product>/brand.md` + โครงหน้าเดิมของระบบ**
3. **มาตรฐานการออกแบบกลาง** ([design-fundamentals.md](design-fundamentals.md), [ui-patterns.md](ui-patterns.md), [usability-heuristics.md](usability-heuristics.md), [universal-design.md](universal-design.md), [ui-design-58-rules.md](ui-design-58-rules.md) ระดับ A/B)
4. **มาตรฐาน Platform / Web** ([hig.md](hig.md), [hig-foundations.md](hig-foundations.md), [hig-macos-bars.md](hig-macos-bars.md), Web Interface Guidelines)

## สารบัญไฟล์

| ไฟล์ | ใช้ในโหมด | สรุป |
|---|---|---|
| [design-fundamentals.md](design-fundamentals.md) | Craft, Review | Phase 0 คิดก่อนวาด 5 ข้อ · พื้นฐาน UX/UI (`DF1–DF24`) · 6-Axis Self-Critique · Severity Rubric |
| [ui-patterns.md](ui-patterns.md) | Intake, Craft, Review | มาตรฐาน Forms, Tables, Buttons, Modal/Drawer/Page Matrix, Feedback, ต่อยอดของเดิม (`PT1–PT18`) |
| [wcag-aa.md](wcag-aa.md) | Craft, Review | เกณฑ์ Accessibility กลาง WCAG 2.2 AA (`A11Y1–A11Y12`) + สูตร Contrast |
| [usability-heuristics.md](usability-heuristics.md) | Craft, Review | Nielsen 10 Heuristics (`H1–H10`) |
| [universal-design.md](universal-design.md) | Craft, Review | 7 หลักการ Universal Design (`UD1–UD7`) |
| [ui-design-58-rules.md](ui-design-58-rules.md) | Craft, Review | 58 กฎ UI (`UI1–UI58`) ระดับหลักฐาน A/B/C และข้อห้ามเมื่อผู้ใช้เป็นเด็ก (`UI53, UI57, UI58`) |
| [hig.md](hig.md) | Craft, Review (Mac/Apple) | สารบัญ Apple HIG ([hig-macos-bars.md](hig-macos-bars.md) `HM1–HM30`, [hig-foundations.md](hig-foundations.md) `HF1–HF16`) |
| [case-contract.md](case-contract.md) | PO/PE Case Workflow | สัญญากลางของเคส `CS##`, `state.json`, คำสั่ง `sarn case` และ Review Board |

## Reading Map ตามโหมด (`ux-ui-designer` skill)

- **Mode 1 — Intake & Discovery:** `ui-patterns.md` + `products/<product>/context.md` + `sarn map search`
- **Mode 2 — Wireframe & Full-Frame Craft:** `design-fundamentals.md` → `ui-patterns.md` → `wcag-aa.md` → `usability-heuristics.md` / `universal-design.md` / `ui-design-58-rules.md` (+ `hig.md` เฉพาะ Mac) + `products/<product>/brand.md`
- **Mode 3 — Independent Design Review:** ชุดเดียวกับ Mode 2 + `case-contract.md` (ตรวจด้วย read-only subagent อิสระ)
- **Mode 4 — Dev, Figma & Artifact Handoff:** `case-contract.md` + `sarn case figma-target` + `sarn case sync`

> ค่า token และ component จริงเก็บที่ `products/<product>/brand.md` ของแต่ละ product (ไม่เก็บซ้ำใน `standards/ux/`) · มาตรฐานการเขียนและดูแลคลังความรู้ดูที่ [standards/engineering/README.md](../engineering/README.md)
