# SchoolBotLoginEvent

[ตารางทั้งหมด](./index.md) · [ฐานข้อมูล](../schoolbot_db.sql) · [สัญญา Rev 10 §4.8](../../architecture/adr-bridge-tenant-001-data-model.md)

หนึ่งแถวเก็บผลของขั้นตอน login, exchange หรือการจัดการ session ตามสัญญา Rev 10. ระบบเก็บเหตุการณ์ 180 วัน ฟิลด์ Username, ClientIp, DeviceJkt และ UserAgent ต้องอยู่ภายใต้ข้อกำหนด PII ก่อนเปิด production. เก็บเฉพาะเหตุการณ์และรหัสติดตามคำขอ โดยข้อมูลลับอยู่ภายใต้สัญญาของ session.

| ฟิลด์ | ชนิด | รับ NULL | การใช้งาน |
|---|---|---|---|
| `SchoolBotLoginEventId` | `bigint` | ไม่ได้ | Primary key แบบ bigint identity |
| `OccurredAt` | `timestamptz` | ไม่ได้ | เวลา UTC ของเหตุการณ์ |
| `OrgId` | `integer` | ได้ | องค์กรที่ตรวจพบแล้ว |
| `OrgIdRequested` | `integer` | ได้ | รหัสองค์กรที่ส่งมาในคำขอ |
| `Source` | `varchar(16)` | ไม่ได้ | แหล่งตัวตน |
| `Channel` | `varchar(16)` | ไม่ได้ | ช่องทางเข้าใช้ |
| `Step` | `varchar(24)` | ไม่ได้ | ขั้นตอนของกระบวนการ login |
| `Username` | `varchar(100)` | ได้ | ชื่อบัญชีที่ใช้ในคำขอ |
| `ProfileKind` | `varchar(16)` | ได้ | ชนิดผู้ใช้ |
| `ProfileId` | `integer` | ได้ | รหัสผู้ใช้ในแหล่งตัวตน |
| `SessionId` | `integer` | ได้ | รหัส SchoolBotSession เมื่อสร้าง session สำเร็จ |
| `Result` | `varchar(32)` | ไม่ได้ | ผลลัพธ์ที่บันทึกได้ |
| `Reason` | `varchar(200)` | ได้ | เหตุผลตามรหัสของระบบ |
| `UpstreamStatus` | `integer` | ได้ | รหัสสถานะที่ได้รับจากระบบต้นทาง |
| `ClientIp` | `varchar(45)` | ได้ | IP ของ client ที่ระบบยืนยันได้ |
| `DeviceJkt` | `varchar(64)` | ได้ | ลายนิ้วมือกุญแจอุปกรณ์ |
| `UserAgent` | `varchar(256)` | ได้ | ข้อมูล user agent ที่จำกัดความยาวแล้ว |
| `RequestId` | `uuid` | ไม่ได้ | รหัสติดตามคำขอ |
| `LatencyMs` | `integer` | ได้ | เวลาที่ใช้ หน่วยมิลลิวินาที |

ฐานบังคับเฉพาะ PK. `OrgId` ว่างได้เมื่อยังหาองค์กรไม่ได้หรือเหตุการณ์เป็นของ TAdmin. วันหมดอายุของ audit อ้าง `OccurredAt` และตัวนับ rate limit ใช้กลไกของระบบ login.
