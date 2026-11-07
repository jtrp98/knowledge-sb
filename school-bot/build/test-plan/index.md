---
owner: check
status: active
---
# สารบัญแผนการทดสอบระบบ (Test Plan Hub)

> แก้ล่าสุด: 2026-11-07 · สถานะ: **ผ่านการทดสอบ 100% (4,447 Backend Tests / 68 Engine Tests)**

เอกสารแผนการทดสอบเชิงลึกระดับระบบ, กรณีทดสอบ TP001 ถึง TP082, และเมทริกซ์ความเชื่อมโยง:

| เอกสาร | ประเภท | รายละเอียด |
|---|---|---|
| [tp-001.md](./tp-001.md) / [tp-001.json](./tp-001.json) | แผนทดสอบหลัก | แผนทดสอบระบบฉบับรวม ครอบคลุมฟังก์ชันการทำงานทุกส่วน |
| [tp-001-strategy.md](./tp-001-strategy.md) | กลยุทธ์การทดสอบ | แนวทาง Unit, Integration, E2E และ Hardware Mocking |
| [traceability-001.md](./traceability-001.md) / [traceability-001.json](./traceability-001.json) | Traceability Matrix | ตารางความเชื่อมโยงระหว่าง 44 REQs สู่ 82 Test Cases |
| [tp-001-catalog.md](./tp-001-catalog.md) .. catalog-6 | แค็ตตาล็อกเคส | รายการแจกแจงกรณีทดสอบละเอียด |
| [tp-002-fixture-plan-001.md](./tp-002-fixture-plan-001.md) | Test Fixtures | ข้อมูลจำลองและสภาพแวดล้อมสำหรับการทดสอบ API/Bridge |
| [tp-003-grade-fixture-plan-001.md](./tp-003-grade-fixture-plan-001.md) | Grade Fixtures | ชุดทดสอบและหลักฐานการคำนวณและตัดเกรด |
