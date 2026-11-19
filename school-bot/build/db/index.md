---
owner: arch
status: active
---
# สารบัญแบบจำลองฐานข้อมูล (Database Hub)

[DBML Rev 10](./schoolbot.dbml) แสดง schema 46 ตารางและ 641 ฟิลด์ ส่วน [ภาพการเชื่อมกับ SchoolBright](./schoolbot-integration.dbml) แสดงฟิลด์ที่ใช้เชื่อมและใช้ OrgId เป็นรหัสองค์กร School Bot

> แก้ล่าสุด: 2026-11-07 · สถานะ: **ฐานข้อมูลระบบ SchoolBotDB (PostgreSQL 15.19)**

เอกสารสคีมาฐานข้อมูล, ดาต้าคอนแทร็กต์, กฎการไหลของข้อมูล และหลักฐานการตรวจสอบ:

[ADR Rev 9](../architecture/adr-bridge-tenant-001.md) กำหนดแบบเป้าหมาย Rev8 เอกสาร Rev7 ในสารบัญนี้ยังใช้อ้างอิงพฤติกรรมและโครงสร้างเดิมระหว่างเตรียม P1

| เอกสาร | ประเภท | รายละเอียด |
|---|---|---|
| [schoolbot_db.sql](./schoolbot_db.sql) · [rollback](./schoolbot_db_rollback.sql) | baseline Rev8 + ADR Rev 10 (SL-P1-01b, 2026-11-19) | **46 ตาราง** PK-only ใช้ `OrgId` ยกจาก PART B ของสคริปต์ reset แบบคำต่อคำ สำหรับสร้างบนฐานที่ยังไม่มีตาราง SchoolBot · rollback ได้เฉพาะเมื่อทั้ง 46 ตารางว่าง · ฉบับ Rev7 (32 ตาราง `SchoolId`) อยู่ในประวัติ git · เอกสารอื่นที่อ้างเลขบรรทัดของ Rev7 (`data-dictionary/table-0xx.md`, `dba-095-*`, `audit-evidence-*`) ยังไม่ได้ปรับ ซึ่งเป็นงาน P1-06 |
| [Reset Rev8](./reset-schoolbotdb-rev8.sql) · [Precheck](./reset-schoolbotdb-rev8-precheck.sql) | งาน P1 ตาม ADR Rev 9 + Rev 10 | **46 ตาราง**แบบ PK-only (เพิ่ม `SchoolBotLoginEvent` และคอลัมน์ session ตาม data-model §4.8) และใช้ `OrgId` เป็น tenant key ผล VERIFY ที่ผู้ใช้ส่งมาผ่าน 17/17 ข้อ และข้ามการซ้อมกู้คืนตามมติ การ reset แต่ละ environment ทำพร้อม deploy P1-02 และต้องให้ผู้ใช้ยืนยัน precheck ใช้กับฐานเดิมที่ยังมี `SchoolId` โดยไม่ต้องแก้ |
| [data-model.md](./data-model.md) | Data Model | รายละเอียด Entity-Relationship, ตาราง, และฟิลด์สำคัญ |
| [data-contract-rules.md](./data-contract-rules.md) | Data Contracts | กฎสัญญาข้อมูลกลางของระบบ |
| [data-contract-rules-grades.md](./data-contract-rules-grades.md) | Grade Contracts | สัญญาการจัดการคะแนนและการตัดเกรด |
| [data-contract-rules-identity.md](./data-contract-rules-identity.md) | Identity Contracts | ข้อมูลผู้ใช้, สิทธิ์การใช้งาน, บัญชีนักเรียนและครู |
| [data-contract-rules-learning.md](./data-contract-rules-learning.md) | Learning Contracts | การจัดเก็บความคืบหน้าการเรียนและผลการสอบ |
| [data-contract-rules-cross-database.md](./data-contract-rules-cross-database.md) | Cross-DB Rules | กฎการเชื่อมโยงข้ามฐานข้อมูลกับระบบหลัก SchoolBright |
| [data-contract-rules-transactions.md](./data-contract-rules-transactions.md) | Transaction Rules | การจัดการธุรกรรมและความสอดคล้องของข้อมูล |
| [data-relations-001.md](./data-relations-001.md) | Relations | แผนภาพความสัมพันธ์เชิงตรรกะ |
| [audit-evidence-storage-001.md](./audit-evidence-storage-001.md) | Audit Evidence | หลักฐานการตรวจรับการจัดเก็บข้อมูลและการสำรองข้อมูล |
