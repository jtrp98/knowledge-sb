---
owner: arch
status: active
---
# สารบัญแบบจำลองฐานข้อมูล (Database Hub)

> แก้ล่าสุด: 2026-11-07 · สถานะ: **ฐานข้อมูลระบบ SchoolBotDB (PostgreSQL 15.19)**

เอกสารสคีมาฐานข้อมูล, ดาต้าคอนแทร็กต์, กฎการไหลของข้อมูล และหลักฐานการตรวจสอบ:

| เอกสาร | ประเภท | รายละเอียด |
|---|---|---|
| [schoolbot_db.sql](./schoolbot_db.sql) | DDL Script | สคริปต์สร้างตารางฐานข้อมูล `SchoolBotDB` ทั้ง 32 ตารางพร้อมดัชนี |
| [data-model.md](./data-model.md) | Data Model | รายละเอียด Entity-Relationship, ตาราง, และฟิลด์สำคัญ |
| [data-contract-rules.md](./data-contract-rules.md) | Data Contracts | กฎสัญญาข้อมูลกลางของระบบ |
| [data-contract-rules-grades.md](./data-contract-rules-grades.md) | Grade Contracts | สัญญาการจัดการคะแนนและการตัดเกรด |
| [data-contract-rules-identity.md](./data-contract-rules-identity.md) | Identity Contracts | ข้อมูลผู้ใช้, สิทธิ์การใช้งาน, บัญชีนักเรียนและครู |
| [data-contract-rules-learning.md](./data-contract-rules-learning.md) | Learning Contracts | การจัดเก็บความคืบหน้าการเรียนและผลการสอบ |
| [data-contract-rules-cross-database.md](./data-contract-rules-cross-database.md) | Cross-DB Rules | กฎการเชื่อมโยงข้ามฐานข้อมูลกับระบบหลัก SchoolBright |
| [data-contract-rules-transactions.md](./data-contract-rules-transactions.md) | Transaction Rules | การจัดการธุรกรรมและความสอดคล้องของข้อมูล |
| [data-relations-001.md](./data-relations-001.md) | Relations | แผนภาพความสัมพันธ์เชิงตรรกะ |
| [audit-evidence-storage-001.md](./audit-evidence-storage-001.md) | Audit Evidence | หลักฐานการตรวจรับการจัดเก็บข้อมูลและการสำรองข้อมูล |
