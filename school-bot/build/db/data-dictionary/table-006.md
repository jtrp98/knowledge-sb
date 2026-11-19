# SchoolBotSession

[ตารางทั้งหมด](./index.md) · [ฐานข้อมูล](../schoolbot_db.sql) · [สัญญา Rev 10 §4.8](../../architecture/adr-bridge-tenant-001-data-model.md)

หนึ่งแถวเก็บ session ของ School Bot สำหรับช่องทางและตัวตนที่ยืนยันแล้ว ขอบเขตองค์กรใช้ `OrgId` และใช้ `NULL` สำหรับ TAdmin ตามสัญญาของช่องทาง admin การหมุน refresh token และการเพิกถอนอยู่ในขอบเขต P3.

| ฟิลด์ | ชนิด | รับ NULL | การใช้งาน |
|---|---|---|---|
| `SchoolBotSessionId` | `integer` | ไม่ได้ | Primary key แบบ integer identity |
| `Channel` | `varchar(16)` | ไม่ได้ | `web`, `desktop` หรือ `admin` ผู้เขียนส่งค่าเสมอ |
| `IdentityProvider` | `varchar(16)` | ไม่ได้ | `standalone`, `schoolbright` หรือ `tadmin` ตาม claim `src` |
| `AccountId` | `integer` | ได้ | รหัสบัญชีจากแหล่งตัวตน เมื่อมี |
| `TokenHash` | `varchar(64)` | ไม่ได้ | แฮชของ token สำหรับค้นหา session |
| `FamilyKey` | `uuid` | ได้ | รหัสกลุ่ม refresh token สำหรับตรวจ reuse |
| `RotatedAt` | `timestamptz` | ได้ | เวลา UTC ที่หมุน refresh token |
| `ProfileKind` | `varchar(16)` | ได้ | `student`, `staff` หรือ `tadmin` ตาม claim `kind` |
| `ProfileId` | `integer` | ได้ | รหัส profile ตาม claim `ref` |
| `LegacyAdminId` | `varchar(64)` | ได้ | รหัส TAdmin ที่ยืนยันแล้ว เมื่อมี |
| `DeviceJkt` | `varchar(64)` | ได้ | ลายนิ้วมือกุญแจอุปกรณ์ |
| `SourceTokenHash` | `varchar(64)` | ได้ | SHA-256 ของ token ต้นทางที่ใช้ exchange เมื่อมี |
| `ExpiresAt` | `timestamptz` | ไม่ได้ | เวลาหมดอายุของ session ปัจจุบัน |
| `AbsoluteExpiresAt` | `timestamptz` | ไม่ได้ | เวลาสิ้นสุดสูงสุดของ session ผู้เขียนส่งค่าเสมอ |
| `RevokedAt` | `timestamptz` | ได้ | เวลา UTC ที่เพิกถอน session |
| `RevokeReason` | `varchar(32)` | ได้ | เหตุผลการเพิกถอน เช่น `reuse` |
| `IsDelete` | `boolean` | ไม่ได้ | สถานะ soft delete ค่าเริ่มต้น false |
| `CreateBy` | `integer` | ได้ | รหัสผู้สร้างเมื่อมีค่า |
| `CreateDate` | `timestamptz` | ได้ | เวลา UTC ที่สร้าง |
| `UpdateBy` | `integer` | ได้ | รหัสผู้แก้เมื่อมีค่า |
| `UpdateDate` | `timestamptz` | ได้ | เวลา UTC ที่แก้ล่าสุด ใช้ตรวจความขัดแย้งของการเขียน |
| `OrgId` | `integer` | ได้ | องค์กรของ session รับ NULL สำหรับ TAdmin |

ฐานบังคับเฉพาะ PK ส่วนการตรวจตัวตน องค์กร เวลาหมดอายุ การหมุน และการเพิกถอนอยู่ใน application. `SourceTokenExpiresAt` เป็นคอลัมน์ของ schema ที่ให้บริการก่อน cutover.
