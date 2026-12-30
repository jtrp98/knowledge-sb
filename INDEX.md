---
title: Jabjai Knowledge Hub (SARN Knowledge v3)
summary: Pure-docs Single Source of Truth for standards, products, TOR initiatives, and repos
status: approved
updated: 2026-12-30
---

# Jabjai Knowledge Hub (SARN v3)

คลังความรู้กลางแบบ **Pure Docs** (`1 องค์กร = 1 Repo`) สำหรับทั้งคนและ AI — ไม่มีสคริปต์, ไฟล์สื่อหนัก, หรือ AI config ปนใน repo ค้นหาและซิงก์ผ่าน `sarn` CLI

## สารบัญหลัก (L0)

| หมวด | รายละเอียด | ทางเข้า |
|---|---|---|
| **Standards** (`shared: true`) | มาตรฐาน UX/UI (`DF`, `PT`, `A11Y`, `H`, `UD`, `UI`, `HIG`, Case Contract) และกฎการเขียน Knowledge v3 — แชร์ข้ามทุกองค์กร | [standards/ux/README.md](standards/ux/README.md) · [standards/engineering/README.md](standards/engineering/README.md) |
| **Products** | เอกสาร Product รูปทรงเดียว (`school-bright`, `school-bot`, `sb-helper`, `student-web`) | [products/INDEX.md](products/INDEX.md) |
| **Initiatives (TOR)** | งานบริหารโครงการ TOR ทั้งหมด (`bangkok`, `pattaya`, `samui`, `shared`) | [initiatives/tor/alerts.md](initiatives/tor/alerts.md) |
| **Repos** | Entrypoint, Coding Pattern และ Domain Maps ของ code repo (ตรวจความสดด้วย `sarn map`) | `repos/` |
| **Templates** | `[excluded จาก FTS]` แม่แบบสร้าง Product / Module / Case / ADR ใหม่ | `_templates/` |

## กฎ 4 ถัง (Knowledge Governance)

1. **เอาขึ้น Git (Living SSOT):** สเปกปัจจุบัน, กฎธุรกิจ, ADR, Architecture/DB contract, UX Cases ที่เปิดอยู่, TOR mapping/source, Repo domain docs
2. **`.gitignore` (Generated / Local):** `cases/dashboard.html`, `TOR-*.xlsx`, `rounds/*/*.xlsx`, `*.db`, `*.log`, `*.mp4/*.mov`, lockfiles
3. **ห้ามเก็บใน Repo:** ใบงาน execution เก่า, สื่อดิบ/สำเนา Backlog (ดูสดผ่าน Backlog MCP), โค้ด `.js/.py/.ps1`, โน้ตส่วนตัว, ข้อมูล PII/Secrets
4. **การอ่านย้อนหลัง (History):** ใช้ `adr/` (`status: superseded`), `CHANGELOG.md`, `defects/` และ Git Tag `archive/pre-v3-unify` (`git show archive/pre-v3-unify:<path>`)

## กฎการแก้ไข (PR-Only)

- แตก branch ด้วย `sarn knowledge branch <topic> --scope jabjai`
- ตรวจคุณภาพก่อนเปิด PR ด้วย `sarn knowledge lint --scope jabjai` และ `sarn mojibake check`
- เปิด PR เข้า `main` ด้วย `sarn knowledge pr --scope jabjai --title "docs: ..."`
