---
title: SARN Knowledge v3 Engineering & Authoring Standard
summary: กฎ 4 ถัง, โครงสร้างมาตรฐาน, Rolling Changelog, OQ Lifecycle, frontmatter และ anti-drift guardrails
status: approved
updated: 2026-12-30
---

# มาตรฐานการเขียนและดูแลคลังความรู้ (SARN Knowledge v3)

คลังความรู้ทุกองค์กรใช้รูปแบบเดียวกัน (**Pure Docs · `1 org = 1 Git repo`**) เพื่อให้ AI ค้นเจอข้อมูลที่แม่นยำด้วย token น้อยที่สุด และคนทำงานต่อกันได้ใน flow เดียว

## 1. กฎ 4 ถัง (What Goes Where)

| ถัง | หลักเกณฑ์ | ตัวอย่าง |
|---|---|---|
| **1. Commit ลง Git (Living SSOT)** | ความจริงปัจจุบันที่ AI และคนใช้ตัดสินใจ: สเปก, กฎธุรกิจ, ADR, Architecture/DB contract, UX Cases ที่เปิดอยู่, TOR mapping/source, Repo domain docs | `standards/**`, `products/*/context.md`, `brand.md`, `adr/**`, `modules/*/*.md`, `repos/*/domains/*.md` |
| **2. `.gitignore` (Generated / Local)** | ไฟล์ที่สร้างซ้ำได้ด้วย `sarn` CLI หรือไฟล์ชั่วคราวเฉพาะเครื่อง | `**/cases/dashboard.html`, `**/cases/changes.json`, `TOR-*.xlsx`, `**/rounds/*/*.xlsx`, `*.db`, `*.log`, `*.mp4`, `*.mov` |
| **3. ห้ามเก็บใน Repo (Delete)** | ใบงาน execution เก่า, สื่อดิบ/สำเนาตั๋วจาก Backlog, โค้ด `.js/.py/.ps1/.sql` ดิบ, โน้ตส่วนตัว, ซากเครื่องมือเก่า, AI config (`.claude/`, `.agents/`) | โฟลเดอร์ `backlog/BT/` (ใช้ Backlog MCP แทน), `build/plan/` ราย task, ไฟล์ซ้ำ/สำเนา |
| **4. อ่านย้อนหลังได้ (History)** | เก็บประวัติ **"วันไหน · ทำอะไร · เพราะอะไร"** อย่างเป็นระบบโดยไม่ทำให้ไฟล์ active บวม | `CHANGELOG.md` + `changelog/YYYY-MM.md`, `oq-decisions.md`, `adr/` (`status: superseded`), `defects/BUG-*.md`, `initiatives/tor/*/source/` และ Git Tag `archive/pre-v3-unify` |

## 2. โครงสร้างมาตรฐานของทุก Product

```text
products/<product>/
├── INDEX.md              # L0 entry (<= 150 บรรทัด) + <!-- cases:start/end -->
├── context.md            # ภาพรวม, target repos, Figma URL, roles
├── brand.md              # Design System & Brand Tokens (SSOT เดียว)
├── CHANGELOG.md          # Rolling Changelog (1–2 เดือนล่าสุด)
├── changelog/YYYY-MM.md  # ประวัติรายเดือน (ค้น FTS5 ได้ ไม่ exclude)
├── adr/                  # Architecture Decision Records (ADR-###)
├── architecture/         # System architecture, DB data-model & contracts, security controls
├── cases/                # Active UX/UI cases (`sarn case`)
└── modules/              # <module>/{INDEX.md, requirements*.md, design*.md, oq.md, oq-decisions.md}
```

## 3. Rolling Changelog & OQ Lifecycle Standard

- **Rolling Changelog (`CHANGELOG.md` + `changelog/YYYY-MM.md`):**
  - ใช้ 5 คอลัมน์มาตรฐาน: `วันที่ | Module / ID | เปลี่ยนอะไร | เหตุผล (Why) | กระทบ (Impact)` แบ่งหัวข้อด้วย `## YYYY-MM`
  - **กฎ 1 มติที่นิ่งแล้ว = 1 แถว:** หากระหว่างร่างมีการแก้กลับไปมาในวันเดียวกัน ให้ยุบเหลือมติสุดท้ายของวันนั้น (ไม่ต้องเก็บแถวที่ถูกยกเลิก)
  - เมื่อขึ้นเดือนใหม่หรือไฟล์เกิน ~100 บรรทัด ให้ย้ายเดือนเก่าลง `changelog/YYYY-MM.md` และเชื่อมลิงก์จาก `CHANGELOG.md` (ยัง index ใน `sarn knowledge search` เพื่อให้ AI ค้นเหตุผลย้อนหลังได้)
  - เปลี่ยนระดับสถาปัตยกรรม/DB/Security ที่มี Trade-off ลึก → เขียน `adr/ADR-###.md` แล้วลง 1 แถวใน `CHANGELOG.md` ชี้ไป `ADR-###`
- **OQ Lifecycle (`oq.md` vs `oq-decisions.md`):**
  - `oq.md` เก็บ **เฉพาะคำถามที่ยังเปิดอยู่ (`open`)** เพื่อให้คนและ AI เห็น blocker ทันทีโดยไม่เปลือง context
  - เมื่อคำถามได้รับคำตอบแล้ว: นำผลไปอัปเดตใน `requirements.md` / `design.md` แล้วเก็บประวัติ Q&A ที่มีเหตุผลไว้ใน `oq-decisions.md` (ค้นย้อนหลังผ่าน FTS5 ได้)

## 4. Token Budget & L0/L1/L2 Progressive Disclosure

- **L0 (`INDEX.md`):** ต้องไม่เกิน `150` บรรทัด ใช้เป็นสารบัญและลิงก์เข้าเนื้อหาเท่านั้น
- **L1 (`sarn knowledge search`):** ค้นหาผ่าน SQLite FTS5 + trigram (รองรับคำไทยติดกันและ exact ID)
- **L2 (Topic-Grouped Files):** โมดูลเล็ก–กลาง (`<= 50 KB`) รวมเป็น `requirements.md` + `design.md` + `oq.md` · โมดูลใหญ่แยก 2–3 ไฟล์ตามกลุ่มเรื่อง (ไฟล์ละ ~25–45 KB) พร้อม `## Heading` ชัดเจน ไม่หั่นเป็นไฟล์ย่อย 40–60 ไฟล์

## 5. Frontmatter, Pure-Docs & Anti-Drift Lint Gate (HARD)

```yaml
---
title: <ชื่อเอกสาร>
summary: <สรุป 1 บรรทัด>
status: draft # draft | proposed | approved | superseded
statusNote: <ข้อความขยายภาษาไทย (optional)>
updated: YYYY-MM-DD
---
```

- **Zero Secrets & Zero PII:** ห้ามเก็บ API key, token, password, เบอร์โทร, เลขบัตรประชาชน 13 หลัก หรือ raw production SQL dump
- **Anti-Drift Guardrails (`sarn knowledge lint`):** ระบบตรวจจับอัตโนมัติทั้ง `mojibake`, `broken_link`, `invalid_status`, `secret_leak`, `pii_*`, `legacy_slop` (ข้อความเครื่องมือเก่า) และ `file_too_large` (`> 2 MB` นอกโฟลเดอร์ `source/`)
- **PR-Only:** แตก branch ด้วย `sarn knowledge branch <topic>` → ตรวจด้วย `sarn knowledge lint` → เปิด PR ด้วย `sarn knowledge pr`

## 6. Multi-Person Sync, Truth Precedence & Anti-Drift

- **Zero Tool Lock-In:** เอกสารทั้งหมดเป็น Pure Markdown ธรรมดา เพื่อนร่วมทีมที่ไม่ได้ใช้ `sarn` สามารถอ่านและเปิด PR แก้ไขผ่าน GitHub Web หรือ IDE ใดก็ได้ทันที
- **Truth Precedence (กันเอกสารตามโค้ดไม่ทัน):**
  - **Code Repo + `sarn map`** ชนะเสมอเรื่อง *Current Code Reality* — ห้ามเก็บเลขบรรทัด, hash, หรือ dump schema ดิบที่เปลี่ยนรายวันไว้ใน knowledge
  - **Knowledge Repo** เป็น SSOT ของ *Why, Business Rules, ADRs, UX Cases, TOR และ Rolling Changelog* ซึ่งเปลี่ยนช้ากว่าโค้ดมาก
- **Verify-Before-Trust (`domains-stale`):** ก่อนเชื่อ `repos/<repo>/domains/*.md` หรือเอกสารเทคนิคเก่า ให้รัน `sarn map check` และเทียบกับโค้ดล่าสุดใน `git` เสมอ (เพราะเพื่อนร่วมทีมอาจ merge โค้ดใหม่โดยไม่ได้แก้ knowledge)
- **Opportunistic Healing:** ไม่ต้องเสียเวลาไล่ sync เอกสารทั้งบริษัททุกวัน — เมื่อเจอความต่างระหว่างโค้ดกับเอกสารในงานที่กำลังทำ ให้ยึดโค้ดจริงเป็นความจริงปัจจุบัน แจ้งผู้ใช้ และร่างอัปเดตเฉพาะจุดนั้นตอนปิดงาน
