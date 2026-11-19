# SchoolBotLevel

[ตารางทั้งหมด](./index.md) · [คู่มือภาพรวม](../data-model.md) · [ตารางเดิม](../data-legacy-001.md)

**หน้าที่:** เก็บ Level ที่หมายถึงชั้นปีและใช้จัดหลักสูตรกลางตาม [ADR Rev 9 §4.3](../../architecture/adr-bridge-tenant-001-data-model.md) และ [ข้อกำหนด F4–F5](../../../modules/auth/shared/requirements-learning.md)

**หนึ่งแถว:** หนึ่งชั้นปี เช่น Level 4 = ป.4

**ใช้ตอนไหน/ใครใช้:** ส่วนกลางจัดระดับให้หลักสูตร ครูใช้ Level ช่วยเลือกหรือกรองบทเรียนและใช้ในรายงาน นักเรียนเห็นบทเรียนตามการมอบหมาย

**ตัวอย่าง:** นักเรียน ป.4 ที่ผูก SchoolBright ได้ Level จาก `TSubLevel.MasterCode` ครูแก้ได้รายเทอมตามกติกา P6 รหัส 211–216 สำหรับ ป.1–6 ยังต้องยืนยันกับข้อมูลต้นทางตาม TODO-11

**ขอบเขต:** ข้อมูลระดับกลางใช้ `OrgId = NULL` ใน Rev8 แบบ Rev7 ใช้ `SchoolId = NULL`

## ทุกฟิลด์ในตาราง

ฟิลด์ด้านล่างอ้างจาก [สคริปต์ Rev8](../reset-schoolbotdb-rev8.sql) ค่าที่รับ NULL ยังต้องผ่านกฎใน [สัญญาข้อมูล](../data-contract-rules.md)

| ฟิลด์ | ชนิดจริงใน SQL | ว่างได้ | เก็บอะไร / ใช้ทำอะไร |
|---|---|---|---|
| `SchoolBotLevelId` | `integer` | ไม่ได้ | รหัสแถวของ SchoolBotLevel (PK); ฐานข้อมูลสร้างให้ ไม่รับรหัสจาก client; เป็น Primary Key ของตารางนี้; สร้างอัตโนมัติแบบ identity |
| `LevelKey` | `uuid` | ไม่ได้ | UUID ถาวรของระดับ ใช้อ้างตัวตนเชิงเนื้อหาแยกจาก PK |
| `Code` | `varchar(64)` | ไม่ได้ | รหัสระดับสำหรับสื่อสารและค้นหา เช่นรหัสสำหรับ ป.4 |
| `MasterCode` | `varchar(20)` | ได้ | รหัสชั้นปีจาก `TSubLevel.MasterCode` ฝั่ง SchoolBright ค่าของ Level ที่ใช้งานตรวจซ้ำใน application |
| `Ordinal` | `integer` | ไม่ได้ | ลำดับสำหรับเรียง Level คอลัมน์ที่ใช้ map ชั้นปีจาก SchoolBright คือ `MasterCode` |
| `Title` | `jsonb` | ไม่ได้ | JSON ชื่อระดับหลายภาษาแบบ Text มี default_locale และข้อความ th/en/zh; ภาษาหลักต้องมีข้อความ |
| `IsDelete` | `boolean` | ไม่ได้ | ระบุว่าแถวถูกลบแบบเก็บประวัติหรือไม่; false = ยังใช้, true = ซ่อนจากการอ่านตามปกติ ไม่ใช่การลบข้อมูลถาวร; ค่าเริ่มต้นใน SQL = false |
| `CreateBy` | `integer` | ได้ | รหัสนักเรียน sId หรือบุคลากร sEmp ผู้สร้างรายการ; NULL = ระบบ/ผู้ทำที่ไม่มีรหัส profile นี้ เลขอย่างเดียวไม่บอกชนิดคน ให้ดู Actor ใน AuditEvent ประกอบ; ค่าเริ่มต้นใน DB = NULL |
| `CreateDate` | `timestamptz` | ได้ | วันเวลาสร้างรายการตามเวลา UTC จาก server; ค่าเริ่มต้นใน DB = NULL |
| `UpdateBy` | `integer` | ได้ | รหัสนักเรียน sId หรือบุคลากร sEmp ผู้แก้ล่าสุด; NULL = ระบบ/ผู้ทำที่ไม่มีรหัส profile นี้ ใช้กฎเดียวกับ CreateBy; ค่าเริ่มต้นใน DB = NULL |
| `UpdateDate` | `timestamptz` | ได้ | วันเวลาแก้ล่าสุด UTC จาก server; ใช้ตรวจว่ามีคนแก้แทรกก่อนบันทึกผ่าน ETag/If-Match แทนคอลัมน์ Version; ค่าเริ่มต้นใน DB = NULL |
| `OrgId` | `integer` | ได้ | ขอบเขตองค์กร ค่า `NULL` คือ Level กลางตาม ADR |

## ความสัมพันธ์เชิงตรรกะ (ไม่มี SQL FK)

ฐาน Rev8 มีเฉพาะ PRIMARY KEY ความสัมพันธ์กับองค์กรและข้อมูลต้นทางตรวจใน application

**ตารางที่อ้างกลับมา:** [SchoolBotLevelPromotionPolicy](./table-011.md) (LevelId), [SchoolBotCurriculum](./table-012.md) (LevelId)

การอ้างฐานเดิมข้าม DB ดู [แผนที่ legacy](../data-legacy-001.md)

## ฟิลด์ JSON

JSON เป็นข้อมูลหลายฟิลด์ซ้อนกัน ต้องตรวจตามโครงสร้างที่กำหนด:

- `Title`: Text; JSON ชื่อระดับหลายภาษาแบบ Text มี default_locale และข้อความ th/en/zh; ภาษาหลักต้องมีข้อความ

อ่าน [คำอธิบาย JSON พร้อมตัวอย่าง](../data-json-001.md) แล้วดูรูปแบบฟิลด์ย่อยและ enum ที่ [สัญญาชนิดข้อมูล/JSON](./contract-index.md)

## หลักฐาน

[schoolbot_db.sql](../schoolbot_db.sql:214) — ตารางและฟิลด์จริงในร่าง SQL; [สัญญาเดิม](./contract-index.md) และแบบ DES ที่สารบัญ [design](../../../design/INDEX.md) ระบุ
