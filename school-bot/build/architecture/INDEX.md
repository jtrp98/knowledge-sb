---
owner: arch
status: active
---
# สารบัญสถาปัตยกรรมระบบโค้ด (Architecture Index)

> แก้ล่าสุด: 2026-11-07 · สถานะ: **สถาปัตยกรรมระดับระบบ (System Architecture)**

เอกสารสถาปัตยกรรมทางเทคนิคระดับโปรเจกต์ SchoolBot ทั้งหมด:

| เอกสาร | หัวข้อ | รายละเอียด |
|---|---|---|
| [modules.md](./modules.md) | ตำแหน่งโค้ดและการแบ่งโมดูล | แผนผังซอร์สโค้ดจริงใน target และการจับคู่กับโมดูลความรู้ |
| [service-runtime-001.md](./service-runtime-001.md) | Runtime & Configuration | การรันระบบ, Environment Variables, พอร์ตเครือข่าย, Process Isolation |
| [quality-attributes.md](./quality-attributes.md) | คุณลักษณะเชิงคุณภาพ | ประสิทธิภาพ, ความเสถียร, การตอบสนอง และ Latency constraints |
| [idempotency-001.md](./idempotency-001.md) | นโยบาย Idempotency | มาตรฐานคำสั่งที่ไม่เกิดผลข้างเคียงซ้ำซ้อน |
| [risks.md](./risks.md) / [risks-technical.md](./risks-technical.md) | การบริหารความเสี่ยงทางเทคนิค | รายการความเสี่ยงและมาตรการป้องกันความเสียหาย |
| [index-requirements.md](./index-requirements.md) | แผนผังข้อกำหนดทางสถาปัตยกรรม | การเชื่อมโยงข้อกำหนดเชิงเทคนิค |
| [adr-bridge-tenant-001.md](./adr-bridge-tenant-001.md) | ADR (Proposed): องค์กรเป็นแกน tenant + Bridge + standalone login | canonical model + port/adapter, field mapping SB↔SchoolBot, auth flow, migration SchoolId→OrgId, phase plan |
| [source-review-001.md](./source-review-001.md)..005 | การทบทวนซอร์สโค้ด | บันทึกการตรวจสอบโค้ดฐานเดิมและการประเมินทางเทคนิค |
