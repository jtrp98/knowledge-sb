# กฎสิทธิ์ ตัวตน และโครงงาน

> แก้ล่าสุด 2026-11-02 · แก้โดย arch · ขอโดย ผู้ใช้ (เรียบเรียงตามกติกาเอกสารใหม่ ความหมายไม่เปลี่ยน)

[กลับเอกสารหลัก](./data-contract-rules.md)

## สัญญา P1 ตาม ADR Rev 10

P1 ใช้ `SchoolBotOrganization.OrgId` เป็น tenant key ใน SchoolBotDB ส่วน `SchoolBrightId` เป็นตัวเชื่อมกับโรงเรียนเดิมและเป็น null สำหรับ standalone ตาม [ADR Rev 10](../architecture/adr-bridge-tenant-001.md) และ [สคริปต์ Rev8](./reset-schoolbotdb-rev8.sql)

| กลุ่ม | สัญญาที่อนุมัติ |
|---|---|
| License และ Binding | ผูกกับองค์กร ตรวจความสอดคล้องของ license และ binding ในองค์กรเดียวกันและรักษากฎไม่ซ้ำภายใต้ transaction lock ใส่ `org_id` ใน entitlement และคง `school_id` สำหรับองค์กรที่ผูก SchoolBright |
| Identity และ Session | session ของผู้ใช้อ้าง `OrgId` แยกแหล่ง SchoolBright, School Bot และ TAdmin ตามแบบใหม่ ตรวจความไม่ซ้ำของ `TokenHash` ใน repository Rev 10 เพิ่ม AbsoluteExpiresAt, RevokeReason และ SourceTokenHash พร้อมตัด SourceTokenExpiresAt. School Bot เป็นเจ้าของ token และ session ส่วนการเชื่อม login และ exchange อยู่ P3. บัญชี SB-linked ใช้ตัวตน SchoolBright โดยตรง |
| Role | ตัด `SchoolBotStaffRole` จาก baseline บทบาท `org_admin`, `teacher`, `student` ของบัญชี standalone อยู่ที่ `SchoolBotUserRole` ส่วน TAdmin มีสิทธิ์เต็มทุกคนและใช้ principal `admin:{id}` |
| Project | ตรวจเจ้าของและขอบเขตด้วย `(OrgId, OwnerKind, OwnerId)` ตาม ADR §4.5 |

## กฎ Rev7 สำหรับเทียบพฤติกรรมเดิม

กฎในตารางเป็น invariants ที่ application ต้องรักษา ร่าง SQL คงเฉพาะ PRIMARY KEY และไม่มี UNIQUE/FK/CHECK การบังคับด้วย repository locks ยังไม่มี runtime evidence อ่าน [กฎการล็อกและ commit](./data-contract-rules-transactions.md) ร่วมด้วย

| กลุ่ม | กฎ |
|---|---|
| License | `KeyHash` unique ทั้งระบบ (`RULE_UNIQUE_SchoolBotLicense_KeyHash`); `CurrentBindingId` ต้องเป็น binding ของ License/School เดียวกันและ `DetachedAt=null` (`LOGICAL_SchoolBotLicense_CurrentBinding` ในเชิงตรรกะ (ไม่มี FK ใน SQL)); มี current ได้หนึ่งเดียว; **ทั้งช่อง `desktop` และช่อง `school_web` ต้องตรวจว่าโรงเรียนมี `SchoolBotLicense` ที่ active (ไม่หมดอายุและ `RevokedAt=null`)** โดยช่อง `school_web` ไม่ต้องมี device binding ([มติ 025 ( auth ข้ามระบบ, admin โรงเรียน, publish, สอบซ่อม และ Desktop)](../../shared/decisions/decisions-025.md) และ [มติ 026 (อนุมัติแบบข้อมูลที่ปรับใหม่)](../../shared/decisions/decisions-026.md)) |
| Binding | unique `(LicenseId,Epoch)` (`RULE_UNIQUE_SchoolBotLicenseBinding_LicenseId_Epoch`); active binding (`DetachedAt=null, IsDelete=false`) มีได้ไม่เกินหนึ่งต่อ License (กฎ active binding ผ่าน transaction lock บน `LicenseId`); epoch เพิ่มเมื่อเปลี่ยน binding; `LastEntitlementExpiresAt` ≤ `License.ExpiresAt` และ ≤ `LastCheckedAt+259200` วินาที |
| Identity/Session | `TokenHash` unique (`RULE_UNIQUE_SchoolBotSession_TokenHash`); `Channel` ∈ `desktop\|school_web\|staff_admin` (ค่าเริ่ม `'desktop'`); `Channel=desktop` ⇔ `DeviceJkt` not null และ `AccountId` not null; `Channel IN ('school_web','staff_admin')` ⇒ `DeviceJkt=null`; `ProfileKind/ProfileId` null พร้อมกันก่อน bind (หรือกรณี legacy admin ที่ไม่มี employee row); **Desktop (`Channel=desktop`) bind ได้ทั้ง `student` และ `employee` (ใช้เรียน/ลองเท่านั้น ไม่มีเมนูครู/ส่งคะแนนใน Desktop ตาม [มติ 025 (auth ข้ามระบบ การเผยแพร่ สอบซ่อม และ Desktop)](../../shared/decisions/decisions-025.md) และ decisions-026)**; expiry/revocation ตาม [DES-004 (ตัวตนและสิทธิ์การใช้งาน SchoolBot)](../../modules/app-shell/build/contracts/des-004.md) และ [DES-012 (Auth ข้ามระบบสำหรับเว็บโรงเรียน, admin และ Desktop)](../../../schoolbright-web/modules/school-bot/build/contracts/des-012.md) |
| StaffRole | live unique `(SchoolId,EmployeeId,Role)` เมื่อ `IsDelete=false` (กฎ live role ผ่าน transaction lock บน `(SchoolId,EmployeeId,Role)`); `ValidUntil>ValidFrom` เมื่อมีค่า; `SchoolId` คือโรงเรียนต้นสังกัดของบัญชีพนักงาน |
| TeacherGrant | (ทางสำรองตาม DES-004 — ยังไม่ได้ตัดสินให้สร้างใน `../db/schoolbot_db.sql` ตาม [มติ 026 (อนุมัติแบบข้อมูลที่ปรับใหม่)](../../shared/decisions/decisions-026.md) ตามผลตรวจที่ระบุท้ายไฟล์) หากเปิดใช้ในอนาคต: live unique `(SchoolId,TeacherId,LearnerId,Mode)` เมื่อ `IsDelete=false`; `CanAssess` ต้อง `CanView`; ผู้ให้/ผู้รับอยู่โรงเรียนเดียวกัน; `ValidUntil>ValidFrom` |
| Project | เจ้าของ (`student` หรือ `employee`)/`Mode` เปลี่ยนไม่ได้; unique `(ProjectId,Revision)` (`RULE_UNIQUE_SchoolBotProjectRevision_ProjectId_Revision`); `CurrentRevision` ชี้ `(ProjectId,Revision)` จริงใน `SchoolId` เดียวกัน (`LOGICAL_SchoolBotProject_CurrentRevision` ในเชิงตรรกะ (ไม่มี FK ใน SQL)); revision immutable; การสร้างหรือบันทึกงาน (`CommitProjectAsync` ตาม [มติ 051 (บันทึก Project และ Revision เป็นหน่วยเดียว)](../../shared/decisions/decisions-051.md)) ต้อง commit `SchoolBotProject` และ `SchoolBotProjectRevision` เป็นหน่วยเดียวกัน ห้ามเผยแพร่ Project หรือเลื่อน `CurrentRevision` ก่อน Revision commit สำเร็จ และห้ามใช้ compensation write แทนการ commit ร่วม |

## หลักฐาน

- db/review-005.md (memory): ขอบเขต 32 ตาราง ไม่รวม TeacherGrant
