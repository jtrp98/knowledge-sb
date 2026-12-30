---
title: UX Case Contract (SARN v3 — Pure Go `sarn case`)
summary: สัญญากลางของเคสออกแบบ CS##, state.json, designTarget, คำสั่ง sarn case และ Review Board
status: approved
updated: 2026-12-30
---

# สัญญากลางของเคสออกแบบ (`sarn case`)

กติกาจริงอยู่ในโค้ด Go (`internal/uxcase/`) — ไฟล์นี้สรุปโครงสร้างและ workflow เพื่อให้ทั้งคนและ AI ทำงานตรงกัน 100%

## 1. โฟลเดอร์และผู้รับผิดชอบ

- **PO Cases (Knowledge Repo):** `products/<product>/cases/CS##/` (แม่แบบ `.md` อยู่ที่ `_templates/cases/_case-template/`)
- **PE Ticket Wireframes (Ephemeral):** `state/wireframes/<org>/<KEY>/` (อยู่นอก knowledge repo · เลื่อนขั้นเป็น PO Case ได้ด้วย `sarn case promote`)

| ไฟล์ใน `cases/CS##/` | เนื้อหา | เครื่องมือ / ผู้เขียน |
|---|---|---|
| `state.json` | สถานะ, `designTarget`, `stage`, `rev`, `ds`, `figmaUrl`, `reviews[]` | `sarn case` และ Review Board เท่านั้น (ห้ามแก้ด้วยมือ) |
| `brief.md` | โจทย์, ขอบเขต และข้อความเต็มของข้อที่เปลี่ยน (`## R#`, `## N#`) | `ux-ui-designer` (Mode 1) |
| `oq.md` | คำถามเปิด (`## OQ<n>`) | `ux-ui-designer` (Mode 1) |
| `wireframe.html`, `fullframe.html` | งานออกแบบ single-file HTML ที่อ้างอิง DS tokens | `ux-ui-designer` (Mode 2) |
| `review.md`, `delivery.md` | ผลตรวจอิสระแต่ละรอบ, Dev Spec ส่งมอบ | Independent Reviewer / `ux-ui-designer` (Mode 3–4) |
| `history/` | snapshot ฉบับก่อนตีกลับ (`r<rev>-*`) และฉบับส่งตรวจ (`submitted-*`) | `sarn case` อัตโนมัติ (excluded จาก FTS) |
| `cases/INDEX.md` + บล็อกใน `products/<product>/INDEX.md` | ตารางสรุปเคสอัตโนมัติระหว่าง `<!-- cases:start/end -->` | `sarn case sync` |
| `cases/dashboard.html` | แดชบอร์ดดูเคสแบบไฟล์เดียว (**`.gitignore`** — ห้าม commit) | `sarn case dashboard` |

## 2. โครงสร้าง `state.json` และ `designTarget`

| ฟิลด์ | ค่าที่ใช้ได้ |
|---|---|
| `id` | `CS` ตามด้วยเลขอย่างน้อย 2 หลัก ตรงกับชื่อโฟลเดอร์ |
| `title`, `module` | ชื่อเคสไม่ว่าง · ชื่อโฟลเดอร์ module ใต้ `products/<product>/modules/` |
| `designTarget` | `wireframe` (จบหลัง wireframe) · `full_frame` (ข้าม wireframe) · `both` (wireframe → full_frame) |
| `stage` | `intake` → `wireframe` → `full_frame` → `delivery` → `merge` → `delivered` |
| `status` | `building` · `waiting_answer` · `review` · `rejected` · `paused` · `cancelled` · `passed` |
| `rev` | เลขรอบเริ่มต้นที่ `1` (เพิ่มเมื่อตีกลับ/เปิดใหม่/ทำต่อหลังพัก) |
| `ds` | `mode` (`artifact` / `artifact+code` / `code`), `version`, `snapshotDate` |
| `figmaUrl`, `artifactUrl` | ลิงก์ Figma (`https://www.figma.com/...`) หรือ Design Artifact (resolve 3 ชั้นผ่าน `sarn case figma-target`: `case → module INDEX.md → product context.md`) |

## 3. การเปลี่ยนด่านและ Human-Only Guardrail

| จากด่าน | ผ่านไปที่ | ตีกลับไปได้ |
|---|---|---|
| `intake` | `wireframe` (`both`/`wireframe`) หรือ `full_frame` (`full_frame`) | `intake` |
| `wireframe` | `full_frame` (`both`) หรือ `delivery` (`wireframe`) | `wireframe`, `intake` |
| `full_frame` | `delivery` | `full_frame`, `wireframe`, `intake` |
| `delivery` | `merge` | `delivery`, `full_frame`, `intake` |
| `merge` | `delivered` | — |

- **Human-Only Approval (HARD):** AI ห้ามกดผ่าน (`approve`) หรือตีกลับ (`reject`) แทนมนุษย์เด็ดขาด ต้องให้มนุษย์ตัดสินผ่าน `sarn case board` หรือคำสั่งชัดเจนในแชทเท่านั้น
- ระหว่าง `status = review` ห้ามแก้ไฟล์งาน หากต้องแก้ให้เปลี่ยนสถานะก่อน

## 4. คำสั่งหลัก (`sarn case` — Pure Go)

```powershell
sarn case create --product <product> --module <module> --title "<title>" --target wireframe|full_frame|both
sarn case create --wireframe --ticket <KEY> --title "<title>"       # PE wireframe ใน state/wireframes/
sarn case promote <KEY> --product <product> --module <module>       # เลื่อน PE wireframe เป็น PO CS##
sarn case set --product <product> <CS##> --figma-url "<url>" --artifact-url "<url>"
sarn case figma-target --product <product> <CS##>                   # หา Figma target 3 ชั้น
sarn case submit --product <product> <CS##>                         # ส่งตรวจด่านปัจจุบัน
sarn case sync --scope <org>                                        # อัปเดต cases/INDEX.md และ product INDEX.md
sarn case dashboard --product <product>                             # สร้าง cases/dashboard.html (gitignored)
sarn case board --port 8780                                         # เปิด Review Board UI ในเบราว์เซอร์
```
