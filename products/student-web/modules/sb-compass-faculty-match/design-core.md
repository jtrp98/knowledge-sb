---
title: sb-compass-faculty-match — Design (Part 1)
summary: สถาปัตยกรรม, Data Model และ Design Contracts หลักของ sb-compass-faculty-match
status: approved
updated: 2026-12-30
---

# sb-compass-faculty-match — Design (Part 1)

## sb-compass-faculty-match — Modules

## Modules

### Module E: Shared Score Access
**ครอบคลุม**: ส่วนหนึ่งของ DES-005 · อยู่ใน **`ClassOnlineWeb`**
**เนื้องาน**: ย้าย `GetSubjectAveragesAsync` จาก `private` บน `CompassApiController` ขึ้นเป็น
`public static` บน `CompassScoreService` แล้วให้ caller เดิมเรียกตัวใหม่
**ตาราง/โมเดลที่แตะ**: ไม่มี — ไม่มี schema change
**Dependency**: ไม่มี **เริ่มได้ทันที · ต้องเสร็จก่อน Module H**
**สัญญาที่ต้องอ่าน**: `## Program Matching Rules` ข้อ 1
**ไม่ใช่ sensitive** — เป็นการย้ายเมธอดล้วน ไม่แตะสิทธิ์ ไม่รับ input ภายนอก
**ข้อควรระวัง**: `sb-compass` กำลัง implement อยู่และแตะไฟล์เดียวกัน → ต้องประสานลำดับกับ
`sb-compass` Phase 1 (DEP-F05)

### Module F: Curriculum Import Service (REQ-001, REQ-002, REQ-004) 🔒
**ครอบคลุม**: DES-001, DES-002, DES-004 · อยู่ใน **Curriculum Service (Python/FastAPI) — ของใหม่ทั้งหมด**
**เนื้องาน**: ตั้งโปรเจกต์ · migration ของตารางกลุ่มคลังหลักสูตร · รับอัปโหลด PDF · เก็บไฟล์ต้นฉบับ ·
markitdown · เรียก `glm-5.2` · validate · เขียน `public."TCompassProgramIntake"`
**ตาราง/โมเดลที่แตะ**: `public."TCompassUniversity"`, `public."TCompassInterestCluster"` (seed 11), `public."TCompassFacultyGroup"`
(seed 26), `public."TCompassClusterFacultyGroup"` (seed mapping), `public."TCompassRiasecDimension"` (seed 6),
`public."TCompassProgramSource"`, `public."TCompassProgramIntake"`
**Dependency**: 🔴 **คีย์ `glm-5.2` (RISK-F01)** · PRE-F01..F04 · **ไม่ติด `sb-compass` OQ-15**
**สัญญาที่ต้องอ่าน**: `## Import Rules`, `## Database Ownership Boundary`

**Sensitive concern: untrusted file input · การเรียกบริการภายนอก · API key · เอกสารของบุคคลที่สาม**

**Security Considerations**:
ขอบเขตความไว้วางใจคือ **ไฟล์ PDF ที่อัปโหลดเข้ามาเป็นข้อมูลที่เชื่อไม่ได้** แม้จะมาจากทีมงานภายใน —
PDF เป็น format ที่ฝัง JavaScript, external reference และ payload ที่ทำให้ parser พังได้ · failure
mode: (1) **parser ถูกโจมตี** — markitdown/ตัว PDF parser ประมวลผลไฟล์ที่จงใจทำให้พัง อาจ hang,
กิน memory จนล่ม, หรือแย่กว่านั้นคือ SSRF ผ่าน external reference ในไฟล์ → ต้องจำกัดขนาดไฟล์,
ตั้ง timeout, ตรวจ MIME/magic bytes ฝั่งเซิร์ฟเวอร์ (ไม่ใช่เชื่อนามสกุลไฟล์), และรันการแปลงใน
sandbox/process แยกที่ไม่มี network ออกนอก (2) **ไฟล์ต้นฉบับถูกเสิร์ฟกลับด้วย content-type ที่เดาเอง**
→ ต้องบังคับ `application/pdf` + `Content-Disposition: attachment` และห้ามให้ path ที่เก็บไฟล์
รันสคริปต์ได้ (3) **API key ของ `glm-5.2` รั่ว** → ~~ต้องอยู่ใน secret store ของ service **ห้าม
hardcode ห้ามใส่ `prod.config`**~~ *(v13 2026-09-16 — ผู้ใช้ตัดสินรวม config ที่เดียว = prod.config
และรับความเสี่ยง plaintext ไว้เอง — USER RISK ACCEPTANCE ดู RISK-F05)* แหล่งค่าเดียว =
`prod.config` คีย์ `ApiKey` → **v14 (2026-09-16): service แยกพาร์ส XML ของ `prod.config` เองโดยตรง
ไม่มีขั้น env-injection** (PRE-F01) · **พื้นผิวเข้าถึงไฟล์ที่รับไว้โดยเจตนา (accepted file-access
surface — ให้ `security` เห็นชัดใน audit ถัดไป)**: process Python ต้องอ่านไฟล์ .NET config ได้จากที่
deploy — ผู้ใช้ตัดสินรับข้อจำกัด operation นี้เอง (ถ้า deploy นอกเครื่อง `CURRICULUM_PROD_CONFIG_PATH`
ต้องชี้สำเนาไฟล์ที่ sync — RISK-F25) · **กติกาที่ยังอยู่ครบ**: ห้าม hardcode ในซอร์สทุกไฟล์ ·
secret ไม่ถูก log เด็ดขาด · `ClassOnlineWeb` ยังไม่มีโค้ดเรียก AI เด็ดขาด · `/readyz` รายงานแค่
"มี/ไม่มีค่า" ห้ามรายงานค่า
(4) **prompt injection จากเนื้อหาในเอกสาร** — เอกสารเป็นข้อความที่ควบคุมไม่ได้ ผลลัพธ์ของ AI จึงถือ
เป็นข้อมูลที่เชื่อไม่ได้เสมอ ต้องผ่าน validate ทุกฟิลด์ตาม `## Import Rules` ข้อ 5 **และผ่านคนอนุมัติ
เสมอ** — ซึ่ง REQ-003 บังคับไว้อยู่แล้วและเป็นการป้องกันชั้นสุดท้ายที่แท้จริงของข้อนี้
(5) **เอกสารเป็นของบุคคลที่สาม** — ส่งออกไปยังผู้ให้บริการภายนอกโดยยังไม่ได้ตรวจเงื่อนไขการใช้ → OQ-F02

### Module G: Review & Approval Console (REQ-003, REQ-004) 🔒
**ครอบคลุม**: DES-003, DES-004 · อยู่ใน **Curriculum Service**
**เนื้องาน**: SSO login · คิวตรวจ · หน้าจอแก้กลุ่มสาระ/น้ำหนัก/cluster/กลุ่มคณะเดิม/โปรไฟล์ RIASEC/
ข้อความบรรยาย · การตัดสิน `resolution` · การกดอนุมัติพร้อมเงื่อนไข 6 ข้อ
**ตาราง/โมเดลที่แตะ**: `public."TCompassProgram"`, `public."TCompassProgramSubjectWeight"`, `public."TCompassProgramCluster"`,
`public."TCompassProgramRiasecProfile"`, `public."TCompassProgramIntake"`
**Dependency**: รอ Module F · รอ SSO (OQ-F08) · **ไม่ติด `sb-compass` OQ-15**
**สัญญาที่ต้องอ่าน**: `## Admin & Review Rules`, `## Import Rules` ข้อ 8-10

**Sensitive concern: authorization — คนที่ล็อกอินเข้ามาได้คือคนที่ตัดสินว่าเด็กทั้งเครือข่ายจะเห็นอะไร**

**Security Considerations**:
ขอบเขตความไว้วางใจคือ **ทุกอย่างที่มาจาก HTTP request รวมถึงตัวตนผู้ใช้** — ต้องมาจาก session
ที่ SSO ออกให้เท่านั้น **ห้ามรับ user id / role จาก request body หรือ header ที่ client ตั้งเองได้** ·
สิ่งที่ปกป้องไม่ใช่ข้อมูลส่วนบุคคล (service นี้ไม่มีข้อมูลนักเรียนเลย) แต่คือ **ความถูกต้องของคำแนะนำ
เรื่องอนาคตที่เด็กทั้งเครือข่ายจะได้รับ** · failure mode: (1) **คนนอกกดอนุมัติได้** → ข้อมูลที่ AI
อ่านผิดถึงเด็กโดยไม่มีใครตรวจ ซึ่งเป็นความเสียหายที่ REQ-003 มีไว้กันโดยตรง และ **ตามแก้ทีหลังไม่ได้**
เพราะเด็กตัดสินใจเรื่องอนาคตไปแล้ว (2) **IDOR ที่ระดับ `program_id`** — ต้องตรวจสิทธิ์ทุก endpoint
ไม่ใช่แค่หน้า list (3) **ไม่มีการแยกผู้นำเข้ากับผู้อนุมัติ** (RISK-F13) → บันทึกทุกการกระทำลง
`reviewed_by`/`resolved_by` เป็นอย่างน้อย เพื่อให้ย้อนกลับไปหาได้ว่าใครอนุมัติอะไร
**การป้องกันที่กำหนดไว้**: SSO เท่านั้น · fail-closed เมื่อตรวจสิทธิ์ไม่ได้ · เงื่อนไขก่อนอนุมัติ 6 ข้อ
ต้องตรวจฝั่งเซิร์ฟเวอร์ **ไม่ใช่แค่ disable ปุ่มในหน้าจอ**

### Module I-a: RIASEC Content Authoring (REQ-007, REQ-008 ฝั่งคลังข้อมูล)
**ครอบคลุม**: ส่วนหนึ่งของ DES-012, DES-008 · อยู่ใน **Curriculum Service**
**เนื้องาน**: หน้าจอจัดการชุดคำถาม RIASEC (ชุดกลางชุดเดียว) และคลัง quest ระดับมิติ ~8-24 ชิ้น
**ตาราง/โมเดลที่แตะ**: `public."TCompassRiasecQuestion"`, `public."TCompassQuest"`
**Dependency**: รอ Module G (ใช้ SSO + โครงหน้าจอเดียวกัน) · **รอ `UX/UI` ตรวจ UI mockup ก่อน
seed เนื้อหาคำถามจริง** (ดู `## RIASEC Fit Rules` ข้อ 0)
**สัญญาที่ต้องอ่าน**: `## RIASEC Fit Rules` ข้อ 0, 1, 9 · `## Admin & Review Rules`
**ไม่ใช่ sensitive ในตัวเอง** — แต่อยู่หลัง SSO เดียวกับ Module G

### Module H: Program Matching & Top-10 (REQ-005, REQ-006, REQ-011) 🔒
**ครอบคลุม**: DES-005, DES-006 · อยู่ใน **`ClassOnlineWeb`**
**เนื้องาน**: endpoint ใหม่ที่อ่านคะแนนเด็กจาก Module E → กรองด้วยผลจัดอันดับ cluster จาก
**Module K** → อ่านสาขา `approved` จากตารางคลัง → คำนวณ % → คืน 10 อันดับ + คำแนะนำ · พร้อมหน้าจอ
**ตาราง/โมเดลที่แตะ**: อ่านอย่างเดียว — `public."TCompassProgram"`, `public."TCompassProgramSubjectWeight"`,
`public."TCompassProgramCluster"`, `public."TCompassUniversity"`
**Dependency**: **ต้องรอ Module E** · **ต้องรอ Module K** (คนละ dependency กันแล้วจาก 8-path
ของรอบที่ 1 ที่ผูกกับ `CompassPathCatalog` โดยตรง — ตอนนี้ต้องรอผลคำนวณ cluster จริง) · ต้องมีข้อมูล
`approved` จาก Module G จึงจะทดสอบได้จริง · 🔴 การกั้นสิทธิ์รอ Module J
**สัญญาที่ต้องอ่าน**: `## Program Matching Rules`, `## Database Ownership Boundary`

**Sensitive concern: personal data + premium gating**

**Security Considerations**:
ข้อมูลที่ปกป้องคือ **ผลวิเคราะห์เส้นทางอนาคตรายบุคคลของผู้เยาว์** ซึ่งอ่อนไหวกว่าคะแนนดิบ เพราะมัน
คือข้อสรุปเกี่ยวกับตัวเด็ก · ขอบเขตความไว้วางใจ: **`SID` จาก request body เชื่อไม่ได้** ต้องใช้
`UserData.UserID` เสมอ (กติกาเดียวกับ `sb-compass REQ-015` ที่ห้ามผ่อน) · failure mode:
(1) **IDOR** — ถ้าอ่าน `SID` จาก client เด็กแก้เลขแล้วดูผลของคนอื่นได้ทันที (2) **ข้อมูลรั่วผ่าน
payload ที่ประกอบก่อนตรวจสิทธิ์** — ต้องตรวจสิทธิ์ **ก่อน** ประกอบ response ไม่ใช่ประกอบแล้วค่อยกรอง
(3) **สาขาที่ยังไม่อนุมัติหลุดออกไป** — query ต้องมี `status = 'approved'` เป็นเงื่อนไขบังคับทุกครั้ง
ไม่ใช่กรองทีหลังในโค้ด
**การป้องกันที่กำหนดไว้**: raw SQL ต้องใช้ `NpgsqlParameter` เท่านั้น **ห้ามต่อ string** ·
ตารางคลังหลักสูตรเปิดให้ `ClassOnlineWeb` แบบ **read-only ที่ระดับ DB grant**

### Module K: Cluster Determination — T-Score + RIASEC (REQ-011, REQ-013) 🔒
**ครอบคลุม**: DES-011, DES-013, DES-015 (เฉพาะส่วนที่กระทบ flow การจับคู่) · อยู่ใน **`ClassOnlineWeb`**
**เนื้องาน**: คำนวณ T-Score ต่อกลุ่มสาระ (REQ-013) · คำนวณ `AcademicFit`/`InterestFit`/
`CombinedScore` ต่อ cluster (REQ-011) ตาม `## Cluster Determination Rules` · เขียน
`public."TCompassStudentClusterScore"`
**ตาราง/โมเดลที่แตะ**: อ่าน `public."TCompassLevelSubjectStat"` (ของ `sb-compass`, read-only) ·
`public."TCompassClusterSubjectWeight"`, `public."TCompassClusterRiasecWeight"`, `public."TCompassInterestCluster"` ·
**เขียน** `public."TCompassStudentClusterScore"`
**Dependency**: ✅ **OQ-F03/OQ-F06/OQ-F07 ปิดหมดแล้ว (2026-08-31) — สูตรและตารางน้ำหนัก confirmed**
· ✅ **กติกา fallback เมื่อ `"StddevScore"` เป็น `NULL`/`0` ปิดแล้วเช่นกัน** (`## Cluster Determination
Rules` ข้อ 2) → **เขียนโค้ดได้แล้ว ไม่ต้องรอ `sb-compass OQ-18`** · 🔴 **แต่รันจริงไม่ได้จนกว่า
DEP-F09 จะเสร็จ** (ตาราง `public."TCompassLevelSubjectStat"` พร้อมคอลัมน์ `"StddevScore"` ต้องมีอยู่จริง
ในฐานข้อมูล — ออกแบบครบแล้ว รอ implement ฝั่ง `sb-compass` Module C · **ไม่ต้อง migration** ตาม
`sb-compass/design.md` v8) · ต้องรอ Module E (ใช้คะแนนกลุ่มสาระเดียวกัน) · **Module H รอ Module K**
ไม่ใช่กลับกัน · 🔴 **v11 (2026-09-16) — เงื่อนไข "รันจริง" เป็น 4 ชิ้น (ISS-F03) · คำถามปิดหมดแล้ว
เหลือ implement**: (1) DEP-F09/PRE-F09 (`"StddevScore"`) (2) **`## DES-022` ข้อ 1a** — คอลัมน์
`"CreditMean"/"CreditSd"/"CompositeMean"/"CompositeSd"` (✅ OQ-F19 ปิด — ผู้ใช้เลือกทางเลือก A ·
เหลือรอบ amend + implement ฝั่ง `sb-compass`) (3) **seed น้ำหนัก §4a** — ค่ายืนยันแล้ว (✅ OQ-F18 ปิด)
เหลือ INSERT เป็น seed จริง (4) **PRE-F10** — connection ไป `SB_Compass` ยังไม่มีในโค้ด → อ่าน/เขียน
ตาราง Compass ทุกตัว รวม `public."TCompassLevelSubjectStat"` (อยู่ใน `SB_Compass` ตามคำชี้ขาด
2026-09-16) ไม่ได้จริง (RISK-F23) · ครบทั้ง 4 ชิ้นจึงจะได้ `ScoreBasis ≠ none`
**สัญญาที่ต้องอ่าน**: `## Cluster Determination Rules` ทั้งหมด

**Sensitive concern: ไม่ใช่ข้อมูลส่วนบุคคลที่รั่วออกนอกระบบ** — Module K อ่าน `public."TCompassLevelSubjectStat"`
(สถิติรวมระดับประเทศ ไม่ใช่รายคน) และเขียนผลตัวเองไว้ใน `public."TCompassStudentClusterScore"` ซึ่งมีกติกา
เจ้าของข้อมูลเดียวกับ Module H/I-b (ดู `## Database Ownership Boundary`) · ยังไม่ implement จนกว่า
DEP-F09 จะปิด แต่ไม่ใช่เพราะติดคำถามเปิดด้าน business rule อีกต่อไป

### Module I-b: RIASEC Test & Quest — ฝั่งนักเรียน (REQ-007, REQ-008, REQ-012, REQ-017) 🔒
**ครอบคลุม**: DES-012, DES-008, **DES-017 *(ใหม่ v7)*** · อยู่ใน **`ClassOnlineWeb`**
**เนื้องาน**: แสดงคำถาม · รับคำตอบ · คำนวณระดับมิติ RIASEC + % + จุดไม่เข้ากัน + คำแนะนำ · บันทึกผล ·
เสนอ quest · รับ reflection · **(ใหม่ v7) endpoint "ตั้งเป็นเป้าหมาย"** — เช็ค gate ตาม
`## Target Major Rules` ข้อ 2 แล้วเขียน/แทนที่แถวใน `public."TCompassTargetProgram"` ตามข้อ 3
**ตาราง/โมเดลที่แตะ**: อ่าน `public."TCompassRiasecQuestion"`, `public."TCompassRiasecDimension"`,
`public."TCompassProgramRiasecProfile"`, `public."TCompassQuest"`, `public."TCompassRiasecResult"`
*(อ่านเพิ่มเพื่อ gate check ของ REQ-017)* · **เขียน** `public."TCompassRiasecResult"`,
`public."TCompassQuestAttempt"`, **`public."TCompassTargetProgram"` *(ใหม่ v7)`**
**Dependency**: **ต้องรอ Module H** (ต้องมีสาขาก่อนจึงเทียบได้) และ **Module I-a** (ต้องมีคำถาม/quest) ·
**ไม่ต้องรอ Module K** — ผลลัพธ์ของ Module I-b (% ความเหมาะสมภายในสาขา) เป็นคนละกลไกกับ
`InterestFit`/`CombinedScore` ของ Module K (เลือก cluster) แม้จะใช้คำตอบ RIASEC ชุดเดียวกัน ·
**REQ-017 ไม่มี dependency เพิ่มจากเดิม** — ใช้ตาราง/gate ที่อยู่ในขอบเขตของ Module I-b เองทั้งหมด
🔴 การกั้นสิทธิ์รอ Module J
**สัญญาที่ต้องอ่าน**: `## RIASEC Fit Rules`, `## Target Major Rules` *(ใหม่ v7)*

**Sensitive concern: personal data**

**Security Considerations**:
คำตอบแบบทดสอบและ `reflection` เป็น **ข้อมูลเชิงจิตวิทยาและความคิดเห็นส่วนตัวของผู้เยาว์** —
อ่อนไหวกว่าคะแนนสอบ และเป็นข้อมูลที่เด็กให้มาโดยคาดหวังว่าไม่มีใครอื่นเห็น · failure mode:
(1) **IDOR ผ่าน `result_id` / `attempt_id`** — ทุกการอ่าน/เขียนต้องผูกกับ (`school_id`, `s_id`)
จาก JWT **ไม่ใช่แค่ตรวจว่า id มีอยู่จริง** (2) **ข้อมูลหลุดออกนอกระบบ** — `reflection` และคำตอบ
**ห้ามส่งให้ AI หรือบริการภายนอกใด ๆ** (REQ-010) และ Curriculum Service ก็ห้ามอ่าน
(3) **ผลลัพธ์กลายเป็นคำตัดสิน** — ถ้อยคำที่สื่อว่าเด็ก "ไม่เหมาะ" กับสาขาหนึ่งเป็นความเสียหายเชิง
จิตวิทยาที่ระบบไม่ควรสร้าง และผู้ใช้ห้ามไว้ชัดเจน → `## RIASEC Fit Rules` ข้อ 6
(4) *(ใหม่ v7 — endpoint "ตั้งเป็นเป้าหมาย")* **IDOR ผ่าน `program_id` ที่ส่งมาตั้งเป็นเป้าหมาย** —
ต้องเช็ค gate (`## Target Major Rules` ข้อ 2) ด้วย (`SchoolID`, `SID`) จาก JWT เท่านั้น เหมือนทุก
endpoint อื่นของโมดูลนี้ **ห้ามรับ `SchoolID`/`SID` จาก request body**

### Module J: Premium Entitlement & Identity Gating (REQ-009, REQ-010) 🔒
**ครอบคลุม**: DES-009, DES-010 · อยู่ใน **`ClassOnlineWeb`**
**เนื้องาน**: กั้นทุก endpoint ใหม่ของโมดูลนี้ด้วย `CheckEntitlement` + `compass_premium`
และบังคับให้ทุก endpoint ยึดตัวตนจาก JWT
**Dependency**: 🔴 **บล็อกที่ `sb-compass` OQ-15(a1)/(a2)** — ไม่ใช่สิ่งที่โมดูลนี้แก้ได้ (RISK-F04)
**สัญญาที่ต้องอ่าน**: `sb-compass/design.md` → `## Premium Entitlement Rules` (ห้ามเขียนกติกาใหม่
ที่นี่ — ใช้ของเดิมตัวเดียวกัน) · `## Identity & Scope Rules`

**Sensitive concern: broken access control**

**Security Considerations**:
ทุกข้อของ `sb-compass` Module B ใช้กับที่นี่เท่ากันทุกประการ · เพิ่มเติมเฉพาะของโมดูลนี้:
**fail-closed เมื่อตรวจสิทธิ์ไม่ได้ (403) ห้าม fail-open เด็ดขาด** และ **ห้ามคืน payload แล้วให้
หน้าจอซ่อน** (REQ-009 บังคับตรง ๆ) · endpoint ของโมดูลนี้ **ไม่มีตัวไหนที่เป็นฟีเจอร์ฟรี** จึงกั้น
ทั้ง endpoint ได้ทุกตัว ไม่มีกรณีพิเศษแบบ `analyst/{sID}` ของโมดูลเดิม

### การตัดสินใจเรื่องการแบ่ง module

**แก้ไข 2026-08-31 — เพิ่ม Module K** แบ่งเป็น **7 ก้อน ข้าม 2 codebase** เพราะมี dependency ที่
บังคับลำดับจริง (E → K → H → I-b · F → G → I-a) และเพราะ **เส้นแบ่ง codebase ทำให้บล็อกไม่เท่ากัน**:
F/G/I-a ไม่ติด `sb-compass` OQ-15 จึงเริ่มได้ทันทีที่มีคีย์ `glm-5.2` ส่วน H/I-b/J ติด และ **Module K
มีบล็อกคนละชุด** — เดิม (ตอนเสนอ) เป็นคำถามธุรกิจ/สูตร (OQ-F03/F06/F07) **ปิดหมดแล้ว (2026-08-31)**
เหลือเพียง DEP-F09 (การดำเนินการข้ามโมดูล ไม่ใช่คำถามธุรกิจ) — ถ้ารวมเป็นก้อนเดียวงานครึ่งที่เดินได้
จะถูกถ่วงโดยไม่จำเป็น

**ทั้ง 7 ยังอยู่ใน module folder เดียวกัน** (`_docs/module/sb-compass-faculty-match/`) — เป็นงาน
ที่มาจากบทสนทนาธุรกิจเดียวกัน มีขอบเขตเดียวกัน และ ship/ยกเลิกด้วยกัน ตาม
มาตรฐานคลังความรู้

**ผลกระทบต่อ `plan.md`**: การเปลี่ยนจาก 6 เป็น 7 modules และเปลี่ยน dependency chain (Module H
ตอนนี้รอทั้ง E และ K ไม่ใช่แค่ E) หมายความว่า **`Plan` ต้องมาแก้ไข `plan.md` ใหม่**
ให้ตรงกับ Module/Dependency ชุดนี้ — ไม่ใช่สิ่งที่เอกสารนี้แก้เอง (`plan.md` เป็นของ `Plan`)

### ✅ ปิดแล้ว — ไม่แยก Module K เป็น module folder ใหม่ (ผู้ใช้ยืนยัน 2026-08-31)

**สถานะ: ตัดสินแล้ว — `Module K` อยู่ใน `sb-compass-faculty-match` ต่อไป ไม่มีการย้ายไฟล์ ไม่มีการ
สร้าง module folder ใหม่** · ผู้ใช้ตั้งคำถามนี้เองระหว่างยืนยัน OQ-F03/F06/F07 (ถ้าการรวม Module K
เข้าโมดูลเดิมยุ่งยากเกินไป ให้ประเมินว่าควรแยกไหม) แล้ว **ยอมรับคำแนะนำ "ไม่แยก" ของ `Architecture`
ในวันเดียวกัน** — เหตุผลด้านล่างเก็บไว้เพื่อไม่ให้มีใครเปิดประเด็นนี้ใหม่โดยไม่มีข้อมูลใหม่
(ประเมินตามเกณฑ์ของ มาตรฐานคลังความรู้
"shippable/cancellable แยกจากกันได้")

**เหตุผลที่ไม่แยก:**

1. **Module K ไม่ผ่านเกณฑ์ "shippable/cancellable แยกอิสระ"** — REQ-005/006 ("เข้าสายก่อน แล้วเจาะ
   ลงสาขา") **ใช้ผลลัพธ์ของ Module K เป็นตัวกรองชั้นแรกโดยตรง** (`## Program Matching Rules` ข้อ 2)
   ถ้าไม่มี Module K, flow หลักของโมดูลนี้ทำงานไม่ได้เลย ไม่ใช่ฟีเจอร์เสริมที่ยกเลิกแล้วส่วนอื่นยังอยู่ได้
2. **ไม่มีบทสนทนาธุรกิจแยกต่างหาก** — REQ-011/REQ-013 (ที่มาของ Module K) เกิดจากสัมภาษณ์รอบเดียวกัน
   ในวันเดียวกันกับ REQ-012/014/015 ไม่ใช่ความต้องการทางธุรกิจใหม่ที่มีผู้ใช้ปลายทาง/ขอบเขตต่างจาก
   `sb-compass-faculty-match` เดิม
3. **ผู้ใช้เหมือนกันทุกประการ** — นักเรียนเจ้าของบัญชีคนเดียวกับที่ใช้ REQ-005/006/007/008
4. **มาตรฐานคลังความรู้
   size"** — ความซับซ้อนของ Module K (T-Score ใหม่, cross-module dependency กับ `sb-compass`) เป็น
   ความซับซ้อนเชิง**เนื้องาน** ไม่ใช่เชิง**ขนาดเอกสาร** และ `plan.md` ที่มีหลาย phase (ตาม Module) คือ
   เครื่องมือที่ถูกต้องสำหรับจัดการความซับซ้อนแบบนี้อยู่แล้ว ไม่ใช่การแยกโฟลเดอร์
5. **cross-module dependency กับ `sb-compass` (DEP-F09) ไม่ใช่เหตุผลให้แยก** — Module E ของโมดูลนี้
   เองก็มี cross-module dependency กับ `sb-compass` เช่นกัน (DEP-F05, แก้ไฟล์เดียวกัน) และไม่เคยถูก
   เสนอให้แยกโฟลเดอร์ด้วยเหตุผลนั้น รูปแบบ dependency แบบนี้มีมาก่อนแล้วในโมดูลนี้

**สิ่งที่อาจเปลี่ยนคำแนะนำนี้ในอนาคต (ไม่ใช่ตอนนี้)**: `sb-compass/requirement.md` amend เสร็จแล้ว
(2026-08-31, ปิด OQ-F04) โดยระบุว่า REQ-005/REQ-007 **ถูกแทนที่ทันทีและมีแผนถอดออก** — ยังไม่ใช่การ
ประกาศว่า `sb-compass` จะ**สร้าง flow ของตัวเองบน 11-cluster + RIASEC** · ถ้าวันหน้ามีการตัดสินใจ
แบบหลังจริง (โมดูล `sb-compass` มี flow ที่ใช้ cluster/RIASEC/T-Score ของตัวเองคู่ขนานกับโมดูลนี้)
เมื่อนั้น engine ชุดนี้จะกลายเป็นโครงสร้างพื้นฐาน
ที่ทั้งสองโมดูลใช้ร่วมกันจริง (ผ่านเกณฑ์ "shared by two independent business flows") — **นั่นคือ
จังหวะที่ควรกลับมาพิจารณาแยกเป็นโมดูลใหม่ (เช่น "sb-compass-taxonomy") ผ่านการสัมภาษณ์ของ
`Spec/PO` ตามปกติ ไม่ใช่ตอนนี้ที่มันยังใช้เฉพาะใน `sb-compass-faculty-match` เท่านั้น**

**ห้ามเปิดประเด็นนี้ใหม่โดยไม่มีข้อมูลใหม่** — ผู้ใช้ปิดแล้ว 2026-08-31 · เงื่อนไขเดียวที่ทำให้กลับมา
พิจารณาได้คือย่อหน้าด้านบน (`sb-compass` ย้ายมาใช้ cluster/RIASEC ชุดเดียวกันผ่าน OQ-F04) ซึ่ง
ยังไม่เกิดขึ้น

---

---

## sb-compass-faculty-match — Data Model

## Data Model

> **ไม่ใช่ Prisma โดยเจตนา** — ดูหมายเหตุเรื่อง stack ด้านบน
> **รอบที่ 2 (2026-08-31) — schema ของโมดูลนี้เองยังคง additive ล้วน** (ตารางใหม่ทั้งหมด ไม่มีข้อมูล
> จริงถูก implement มาก่อนตามที่ `status.md` ยืนยัน จึงไม่มีข้อมูลสูญหายแม้จะรื้อโครงจากรอบที่ 1) —
> **ข้อยกเว้นเดียว**: T-Score (REQ-013) ต้องเพิ่มคอลัมน์ `"StddevScore"` ที่ตาราง
> `public."TCompassLevelSubjectStat"` ของ **`sb-compass`** (additive/nullable แต่เป็นตารางที่โมดูลนี้
> ไม่ได้เป็นเจ้าของ) — **ยืนยันทิศทางแล้ว (OQ-F06 = ทางเลือก A) และ `sb-compass REQ-017` ลงใน
> `sb-compass/requirement.md` แล้ว (2026-08-31)** · ที่เหลือคือ design/implement ฝั่งนั้น ดู
> RISK-F14/DEP-F09 — **โมดูลนี้ยังคงอ่านคอลัมน์นั้นอย่างเดียว ไม่เขียน ไม่นิยาม DDL ของมันเอง**
> ตารางเดิมของ `sb-compass` (`public."TCompassLevelSubjectStat"`, `public."TCompassStudentLevelScore"`,
> `public."TCompassMbtiResult"` — **ชื่อใหม่ตาม `sb-compass/design.md` Contract Version 8**) และตาราง
> SB PLUS / ฐานข้อมูลเกรด **ไม่ถูกแตะเลยนอกจากข้อยกเว้นข้างบน** —
> ดูหัวข้อ `## Database Ownership Boundary` ว่าใครเขียนอะไรได้บ้าง

**ที่อยู่**: ~~ทุกตารางด้านล่างอยู่ใน **`PGGradeDB`** ที่เดียวกับตาราง `compass_*` เดิม เพื่อให้
`ClassOnlineWeb` อ่านได้ด้วย connection ที่มีอยู่แล้ว โดยไม่ต้องเพิ่ม connection string ใหม่~~

> 🔴 **v11 (2026-09-16) — ย่อหน้า "ที่อยู่" ถูก reconcile ตาม RISK-F22 (ผู้ใช้ยืนยัน 2026-09-14
> บันทึกในหัวไฟล์ bootstrap)** — ข้อสมมติเดิม "อ่านได้ด้วย connection ที่มีอยู่แล้ว ไม่ต้องเพิ่ม
> connection string" **ไม่จริงอีกต่อไป** ที่อยู่จริงแบ่งเป็นสองฐานข้อมูล:
>
> | กลุ่มตาราง | ฐานข้อมูล | การเชื่อมต่อ |
> |---|---|---|
> | **ตารางใหม่ 31 ตัวของโมดูลนี้** (กลุ่ม 1 คลังหลักสูตร + กลุ่ม 2 ผลนักเรียน — DDL/seed ตามสคริปต์ bootstrap) | **`SB_Compass`** — host `10.0.0.128:9499` · user `app_kindergarten` (`prod.config` `PGCompass_*` บรรทัด 141-145) | **`ClassOnlineWeb` ต้องเพิ่ม connection ใหม่ (PRE-F10)** — วันนี้ `configSource-prod.config` ไม่มี connection string ใดชี้ `SB_Compass` และไม่มีโค้ดอ่านคีย์ `PGCompass_*` เลย · Curriculum Service ใช้ slot `database_url` ของตัวเอง (`settings.py` — รอค่านี้อยู่) |
> | **ตารางทั้งหมดของโมดูล `sb-compass` เอง** (`public."TCompassLevelSubjectStat"` · `public."TCompassStudentLevelScore"` · `public."TCompassMbtiResult"` — **ไม่อยู่ในสคริปต์ bootstrap** · 🔴 ผู้ใช้ชี้ขาดที่อยู่ 2026-09-16: **อยู่ใน PGCompass (`SB_Compass`) ไม่ใช่ `PGGradeDB`**) | **`SB_Compass`** (ฐานเดียวกับตารางใหม่ 31 ตัว) | **Module C ของ `sb-compass` ต้องเปลี่ยน connection ก่อนสร้าง/คำนวณจริง** — โค้ดปัจจุบัน (`CompassRankingService.cs:33` `GradePrimary = "PGGradeDBEntities"`) ยังพาไปตก `PGGradeDB` ผิดฐาน · Module K อ่าน `public."TCompassLevelSubjectStat"` ด้วย connection ใหม่เช่นกัน |
> | ตารางเกรด (`"PGTGrade"`/`"PGTGradeDetail"` ฯลฯ — Module E อ่านคะแนน) + SB PLUS ~~+ legacy `compass_*`~~ *(v12 แก้: ตัด legacy ออก — `PGGradeDB` ไม่มีตาราง Compass ใดเลย ผู้ใช้ยืนยัน 2026-09-16 · ตาราง snake_case ยุคแรกไม่เคยถูกสร้างในฐานใดเลย ตาม v5/OQ-F10)* | **`PGGradeDB`** — host `10.0.0.136:9499` · user `app_academic` (`configSource-prod.config:10` `PGGradeDBEntities`) | **`PGGradeDBEntities` เหลือใช้เฉพาะกลุ่มนี้** — ~~legacy ไม่ย้าย (ผู้ใช้ยืนยัน 2026-09-14)~~ *(v12: กลุ่มนี้ไม่มีตาราง Compass ให้ย้ายตั้งแต่แรก — ตาราง Compass ทุกตัวอยู่ `SB_Compass`)* |
>
> **ผลที่ตามมาและห้ามผ่อน**:
> 1. **โค้ด faculty-match ปัจจุบันทุกไฟล์ยังใช้ `PGGradeDBEntities` กับตารางที่จะอยู่ใน `SB_Compass`**
>    (`CompassClusterService.cs:29` · `CompassRiasecService.cs:28` — ทั้งอ่านน้ำหนัก/เขียนผล
>    RIASEC/เขียนผล cluster) — **ต้องเปลี่ยน connection ของ read/write ตารางกลุ่ม 1-2 ไปทางใหม่**
>    · ครอบคลุม **ตารางของ `sb-compass` เองด้วย**: `public."TCompassLevelSubjectStat"` อ่านด้วย
>    connection ใหม่ ไม่ใช่ `PGGradeDBEntities` (ผู้ใช้ชี้ขาด 2026-09-16) · **`PGGradeDBEntities`
>    เหลือเฉพาะการอ่านตารางเกรดของ Module E** → **PRE-F10 + RISK-F23**
> 2. **ห้าม JOIN ข้ามสองฐานข้อมูลใน SQL เดียว** — PostgreSQL ข้าม cluster ไม่มี cross-database
>    JOIN · การรวมข้อมูลข้ามฐาน (เช่น ~~national stats จาก `PGGradeDB` × น้ำหนักจาก `SB_Compass`~~
>    — *v12 แก้ตัวอย่าง: national stats คือ `public."TCompassLevelSubjectStat"` เป็นตาราง Compass
>    จึงอยู่ `SB_Compass` แล้ว · ตัวอย่างที่ยังจริง: ข้อมูลเกรดจาก `PGGradeDB` × ตาราง Compass จาก
>    `SB_Compass`*) รวมที่ชั้น application เท่านั้น (pattern เดิมของ `CompassClusterService` อ่านแยกแล้ว join ใน
>    memory ตรงกับกติกานี้อยู่แล้ว)
> 3. **ความเป็นเจ้าของ/ผู้เขียน/ผู้อ่านไม่เปลี่ยนทุกช่อง** — ยังตามตารางของ `## DES-018`
>    (เปลี่ยนเฉพาะที่อยู่ ไม่ใช่สิทธิ์) · grant จริงเป็นของ PRE-F04 (อัปเดตแล้วใน `## DES-024`)
> 4. สคริปต์ bootstrap = **ground truth ของ DDL + seed ทั้งหมดใน `SB_Compass`** — รวมกลุ่ม 1 ที่
>    ปกติเป็นของ Curriculum Service (ข้อยกเว้น bootstrap ครั้งเดียวตามหัวไฟล์ + README;
>    เมื่อ service ถูกสร้างจริง ความเป็นเจ้าของ migration กลุ่ม 1 ย้ายกลับตาม DES-018)

> ✅ **v5 (2026-08-31) — OQ-F10 ปิดแล้วด้วยตัวเลือก B**: ชื่อตารางทั้งหมดด้านล่างถูกเปลี่ยนเป็น
> `public."T<PascalCase>"` + คอลัมน์ `"PascalCase"` + index `"IX_..."`/`"UX_..."` ตรงกับ naming
> convention จริงขององค์กรแล้ว (เดิม v1-v4 ร่างเป็น snake_case และรอ OQ-F10 ตัดสิน — ปิดแล้ว
> ดู `## Table Naming Convention`) — **`backend-engineer` สร้างตารางตามชื่อด้านล่างได้เลย**
>
> **หลักฐานที่ตรวจจาก repo จริง `C:\src\schoolbright-backend` (อ่านอย่างเดียว ไม่ใช่ Target ที่ config ไว้)**
> — ตาราง PostgreSQL **ทุกตัวที่สร้างใหม่** ในระบบหลังบ้านใช้รูปแบบเดียวกันหมด ไม่มีข้อยกเว้นเลย:
> `public."T<PascalCase>"` · คอลัมน์ `"PascalCase"` (quoted) · index `"IX_<Table>_<Cols>"`
> | ไฟล์อ้างอิง (path จริง) | ตัวอย่างที่พบ |
> |---|---|
> | `C:\src\schoolbright-backend\database-scripts\weekly-audit\migrations\01-create-tjobrunlog.sql:31` | `CREATE TABLE IF NOT EXISTS public."TJobRunLog" ("JobRunId" uuid, "JobKey" text, "StartedAt" timestamp, ...)` · index `"IX_TJobRunLog_JobKey_StartedAt"` |
> | `C:\src\schoolbright-backend\database-scripts\weekly-audit\migrations\03-create-tjobconfig.sql:48,58` | `public."TJobConfig"` · `public."TJobConfigHistory"` (`"HistoryId"`, `"FieldName"`, `"ChangedAt"`) |
> | `C:\src\schoolbright-backend\database-scripts\weekly-audit\migrations\04-create-tschoolfeatureflag.sql:16` | `public."TSchoolFeatureFlag"` (`"SchoolID"`, `"FeatureKey"`, `"IsEnabled"`) |
> | `C:\src\schoolbright-backend\database-scripts\weekly-audit\migrations\02-create-tauditdailyrollup.sql:43` | `public."TAuditDailyRollup"` (`"AuditDate"`, `"TopicKey"`, `"MetricKey"`) |
> | `C:\src\schoolbright-backend\jabjaiuniversity\docs\migration\004_create_TFCMSendRequestLog_and_TFCMDeliveryAck.sql:9,27` | `public."TFCMSendRequestLog"` · `public."TFCMDeliveryAck"` (`"ID" bigserial`, `"RequestId"`, `"CreatedDate"`) |
> | `C:\src\schoolbright-backend\database-scripts\TFCMSendLog_Create.sql:8` | `public."TFCMSendLog"` (`"ID" bigserial`, `"SendCorrelationID"`) |
> | `C:\src\schoolbright-backend\jabjaiuniversity\PostgreSQL\migration_add_offday_attendance_mode.sql:14` | `ALTER TABLE "TSystemSetting" ADD COLUMN "nOffDayAttendanceMode"` — **การเพิ่มคอลัมน์ในตารางเก่าใช้ prefix แบบ Hungarian ตามสไตล์ของตารางนั้นเอง ไม่ใช่ PascalCase ล้วน** |
>
> **ตาราง `compass_*` เดิม 3 ตัวเคยรันเป็น snake_case ไม่ quoted** — ยืนยันจากโค้ด Target ตอนที่
> ตรวจ (`Helper/CompassRankingService.cs:541,548` (`compass_level_subject_stat`,
> `compass_student_level_score`, index `ix_cslscore_level_avg`) และ `Helper/CompassMbtiStore.cs:94`
> (`compass_mbti_result`)) **แต่โค้ดนั้นยังไม่เคยถูก deploy จริง** (`sb-compass` ทุก phase เป็น
> `deployed ⬜`) และ **`sb-compass/design.md` Contract Version 8 เปลี่ยนชื่อทั้งสามตารางเป็น
> `public."TCompassLevelSubjectStat"` / `public."TCompassStudentLevelScore"` /
> `public."TCompassMbtiResult"` (PascalCase quoted) แล้ว โดยไม่ต้อง migration เพราะยังไม่เคยถูกสร้าง
> ในฐานข้อมูลใด ๆ เลย** — โค้ดที่อ้างชื่อ snake_case ข้างต้นเป็นสิ่งที่ `sb-compass` Module C ต้องแก้
> ไม่ใช่สภาพปัจจุบันของฐานข้อมูลอีกต่อไป
> ~~**ผลคือทุกตารางใน `PGGradeDB` ที่เกี่ยวข้องกับ Compass ตรงกับ convention องค์กรแล้วทั้งหมด**
> (`"PGTGrade"`, `"PGTGradeDetail"`, `"TPlane"`, `"TSubLevel"`, และตอนนี้รวมสามตารางของ `sb-compass`)~~
> *(v12 แก้: สามตารางของ `sb-compass` เป็นตาราง Compass จึงอยู่ `SB_Compass` ไม่ใช่ `PGGradeDB` —
> ผู้ใช้ยืนยัน 2026-09-16 · ที่ `PGGradeDB` เหลือเฉพาะตารางเกรด/SB PLUS ซึ่งไม่ใช่ตาราง Compass)*
>
> **ตาราง 27 ตัวใหม่ของโมดูลนี้เอง — เปลี่ยนเป็น `public."T<PascalCase>"` แล้ว (v5)**: ร่างแรกสืบทอด
> สไตล์ snake_case ของ 3 ตารางเดิมของ `sb-compass` มาโดยไม่ได้ตั้งใจ — ผู้ใช้ปิด OQ-F10 ด้วยตัวเลือก B
> (2026-08-31) จึงเปลี่ยนทั้งหมดให้ตรง convention องค์กร ดู DDL เต็มด้านล่างและ
> `## Table Naming Convention`

> 🟠 **v6 (2026-08-31) — เพิ่ม 3 ตาราง + 4 คอลัมน์ (additive ล้วน ไม่มี migration)**: จำนวนตาราง
> ใหม่ของโมดูลนี้เปลี่ยนจาก **27 เป็น 30** — `public."TCompassRiasecRankBlock"`,
> `public."TCompassRiasecRankOption"` (คำถามแบบเรียงลำดับ REQ-012 รอบที่ 3) และ
> `public."TCompassStudentClusterRun"` (หัวรอบของการคำนวณ cluster · ที่อยู่ของ `ClarityIndex`) ·
> เพิ่มคอลัมน์ `"RankAnswers"`, `"AnsweredCount"`, `"ActiveItemCount"` ที่
> `public."TCompassRiasecResult"` (สามตัวหลังคือฐานของ Confidence — `## Cluster Determination Rules`
> ข้อ 7.1) และ `"DisplayScore"` ที่ `public."TCompassStudentClusterScore"` (ค่าที่แสดงหลังปรับ —
> ข้อ 7.4 · **ค่าดิบ `"CombinedScore"` ยังห้ามเขียนทับ**) · **ทุกตัวใช้ convention เดียวกับ
> ที่ OQ-F10 ปิดไว้ (ตัวเลือก B) ไม่ใช่การเปิด OQ-F10 ใหม่** · ยังไม่มีตารางใดถูกสร้างจริงในฐานข้อมูล
> จึงยังไม่ต้อง migration เหมือนเดิม (ทุก phase ของโมดูลนี้ `implemented ⬜` ตาม `status.md`)
> · **แก้ข้อผิดพลาดที่พบระหว่างรอบนี้**: `public."TCompassStudentClusterScore"."AcademicFit"` เดิม
> เขียนเป็น `NOT NULL` ซึ่ง**ขัดกับ `## Cluster Determination Rules` ข้อ 2 กติกา 3** ที่กำหนดว่า
> `AcademicFit` เป็น `NULL` ได้ทุก cluster เมื่อกลุ่มสาระถูกตัดหมด → แก้เป็น nullable

> 🔴 **v9 (2026-09-15) — PK ของตาราง master 7 ตัวเปลี่ยนจาก text code เป็น int identity
> (breaking · ผู้ใช้ยืนยันแล้ว · ไม่มี migration เพราะฐานถูกสร้างใหม่ทั้งก้อน)**
> ผู้ใช้แก้สคริปต์ bootstrap จริงด้วยตัวเองที่
> `C:\src\sb-web-student\ClassOnlineWeb\DatabaseScripts\Compass\bootstrap-sb-compass-db.sql`
> (หัวไฟล์ลงวันที่ **2026-09-15** บันทึกทั้งคำสั่งและคำยืนยันไว้ในตัวไฟล์) — **ไฟล์นั้นคือ ground truth
> ของ schema ณ ตอนนี้ และ `## Data Model` ถูก reconcile ตามมัน** ไม่ใช่ทางกลับกันในรอบนี้
> - **PK ใหม่เป็น `serial "<Name>ID"` ทั้ง 7 ตาราง**: `TCompassUniversity` → `"UniversityID"` ·
>   `TCompassInterestCluster` → `"ClusterID"` · `TCompassFacultyGroup` → `"FacultyGroupID"`
>   (**ชื่อเดิม แต่ชนิดเปลี่ยนจาก `text` เป็น `integer`**) · `TCompassRiasecDimension` →
>   `"DimensionID"` · `TCompassEducationTrack` → `"TrackID"` · `TCompassStudyPlan` →
>   `"StudyPlanID"` (**ชื่อเดิม ชนิดเปลี่ยน**) · `TCompassCareer` → `"CareerID"` (**ชื่อเดิม ชนิดเปลี่ยน**)
> - **code เดิมไม่ถูกลบทิ้งสักตัว** — ยังเป็น `text NOT NULL UNIQUE` ทุกตาราง · ตัวที่ชื่อชนกับ PK ใหม่
>   ถูกเปลี่ยนชื่อเป็น `"FacultyGroupCode"` / `"StudyPlanCode"` / `"CareerCode"` · ที่เหลือคงชื่อเดิม
>   (`"UniversityCode"`, `"ClusterCode"`, `"DimensionCode"`, `"TrackCode"`) **แต่ไม่ใช่ PK อีกต่อไป**
> - **ทุก FK ที่เคยอ้าง code เปลี่ยนไปอ้าง Id (`integer`)** · PK ผสมและ index ที่มี code เป็นส่วนประกอบ
>   เปลี่ยนตามทั้งหมด (เช่น `PRIMARY KEY ("ProgramID", "ClusterID")` ·
>   `"IX_TCompassProgram_Status_UniversityID_CreatedAt"` · `"UX_TCompassRiasecRankOption_BlockID_DimensionID"`)
> - **ตารางที่ PK เป็น serial อยู่แล้วไม่ถูกแตะ**: `ProgramID` · `SourceID` · `QuestID` · `QuestionID` ·
>   `BlockID` · `OptionID` · `ResultID` · `AttemptID` · `TargetID` · `RunID` · `IntakeID`
> - **Migration/backfill: ไม่มี** — ผู้ใช้ยืนยันในไฟล์เดียวกัน (2026-09-15) ว่าฐานข้อมูลถูก `DROP ... CASCADE`
>   แล้วสร้างใหม่ทั้งก้อนเพราะยังไม่มีข้อมูลจริง · **แต่ Compatibility คือ `breaking`** สำหรับโค้ด/ร่าง
>   /seed ใด ๆ ที่เคยเขียน query โดยใช้ code เป็นคีย์ — รอบก่อนหน้าทุกรอบของเอกสารนี้เป็น additive
>   นี่เป็นรอบแรกที่ไม่ใช่
> - **กติกาที่ตามมาและห้ามผ่อน (code ยังเป็นคีย์ของมนุษย์ · Id เป็นคีย์ของฐานข้อมูล)**: ค่าที่ปรากฏใน
>   ไฟล์ seed · prompt/JSON ของ AI · ข้อความบนหน้าจอแอดมิน · เอกสารอ้างอิง ยังเป็น **code** เสมอ
>   (`'KMUTT'`, `'C1'`..`'C11'`, `'FG01'`..`'FG26'`, `'R'`/`'I'`/`'A'`/`'S'`/`'E'`/`'C'`,
>   `'upper_secondary'`, `'SP_UPPER_SCI_MATH'`, `'CR_SWE'`) · **การแปลง code → Id ทำที่ชั้น service
>   ตอน resolve เท่านั้น** (`JOIN ... ON "<Name>Code" = @code` แบบเดียวกับที่ seed ในสคริปต์ทำ) ·
>   **ห้ามส่ง Id ตัวเลขออกไปให้ AI · ห้ามใส่ Id ลงในไฟล์ seed · ห้าม hardcode Id ในโค้ด**
>   เพราะเป็นค่าที่ฐานข้อมูลกำหนดเอง ไม่เสถียรข้ามสภาพแวดล้อม → RISK-F21

> ⚠️ **drift ที่พบระหว่างรอบ v9 แต่ *ไม่ได้* แก้ในรอบนี้ — ต้องให้คนตัดสิน ห้ามให้ engineer เดาเอง**
> 1. **ความกว้างของ integer PK ของตารางที่ "ไม่ถูกแตะ"**: เอกสารนี้ระบุ `bigserial`/`bigint`
>    (`ProgramID`, `SourceID`, `IntakeID`, `QuestID`, `QuestionID`, `BlockID`, `OptionID`, `ResultID`,
>    `RunID`, `AttemptID`, `TargetID`) แต่สคริปต์ bootstrap สร้างจริงเป็น `serial`/`integer` (int4)
>    ทุกตัว — หัวไฟล์ระบุว่ากลุ่มนี้ "ไม่แตะ" แปลว่า**เป็น drift ที่มีมาก่อนรอบนี้** ไม่ใช่ผลของการ
>    เปลี่ยน PK · **`Architecture` ไม่เลือกข้างให้เอง** เพราะ int4 vs int8 เป็นการตัดสินความจุ/สัญญา
>    ไม่ใช่การสะกดชื่อ → **OQ-F17** · DDL ด้านล่างจึงยังคง `bigserial`/`bigint` ไว้ตามสัญญาเดิม
>    **และตรงนี้คือจุดที่เอกสารกับฐานข้อมูลจริงยังไม่ตรงกัน** — `backend-engineer`/`qa-engineer` ต้องรู้
>    · ✅ **v11 (2026-09-16) ปิดแล้ว** — ผู้ใช้ยืนยันยึด DDL จริง (`serial`/`integer`) · DDL ด้านล่าง
>    ถูกแก้เป็น `serial`/`integer` ครบทุกตารางแล้ว — เอกสารตรงกับฐานจริงสมบูรณ์
> 2. **ที่อยู่ของฐานข้อมูล**: ย่อหน้า **ที่อยู่** ด้านล่างยังระบุ `PGGradeDB` แต่สคริปต์ bootstrap
>    สร้างตารางทั้งหมดในฐานข้อมูล **ใหม่** ชื่อ `SB_Compass` (`prod.config` `PGCompass_*`) โดยหัวไฟล์
>    บันทึกว่า **ผู้ใช้ยืนยันแล้ว 2026-09-14** ~~และตาราง Compass เดิมใน `PGGradeDB` ไม่ย้าย~~
>    *(v12 แก้: `PGGradeDB` ไม่มีตาราง Compass ใดอยู่เลย — ผู้ใช้ยืนยัน 2026-09-16)* ·
>    **รอบนี้ไม่แก้** เพราะอยู่นอกขอบเขตการ reconcile PK ที่ได้รับมอบหมาย และการแก้ต้องไล่ทั้ง
>    `## DES-018` (ownership/grant) · PRE-F03/PRE-F04 · RISK-F10/RISK-F11 · `## DES-024` พร้อมกัน →
>    **เป็นรอบ amend ของตัวเอง ไม่ใช่การแก้คำเดียว** — ดู RISK-F22 · ✅ **v11 (2026-09-16)
>    reconcile แล้ว** — ย่อหน้า **ที่อยู่** + DES-018 + DES-024 + RISK-F10/F11 แก้ครบในรอบเดียวกัน
>    ตามที่ข้อนี้กำหนดไว้ · ความกว้าง PK (ข้อ 1 ด้านบน) ยังเปิดเป็น OQ-F17 ตามเดิม

**วิธีสร้าง**: **migration ของ Curriculum Service เท่านั้น** — **ห้ามรับมรดก pattern
`CREATE TABLE IF NOT EXISTS` ตอน runtime ของ `sb-compass`** · `ClassOnlineWeb` **ห้ามสร้าง
ห้ามแก้โครงตารางกลุ่มนี้เด็ดขาด** ไม่ว่ากรณีใด (`CompassRankingService.EnsureTables` /
`CompassMbtiStore.EnsureTable` เป็น pattern ของตารางเดิม ห้ามขยายมาครอบตารางใหม่)

**ขอบเขตรอบนี้ — สายสามัญ (ม.ปลาย) เท่านั้น**: ทุกตาราง L2/L3 ด้านล่างออกแบบให้ขยายรองรับสายอาชีพ
(ปวช./ปวส./ทหาร/ตำรวจ) ได้ในอนาคตโดยไม่ต้องรื้อ (คอลัมน์ enum-like เป็น `text` ธรรมดา ไม่ใช้
PostgreSQL `ENUM` ชนิดจริง เพื่อเพิ่มค่าใหม่ได้โดยไม่ต้อง `ALTER TYPE`) แต่ **ข้อมูลจริงที่ seed
รอบนี้มีเฉพาะแถว `upper_secondary`** (REQ-015)

```sql
-- ============================================================
--  กลุ่มที่ 1 — คลังหลักสูตร (Curriculum Service เป็นผู้เขียนแต่ผู้เดียว)
-- ============================================================

-- มหาวิทยาลัย — มีตารางแยกเพราะรอบหน้าจะมีหลายแห่ง ปล่อยเป็น free text แล้วจะเพี้ยน
CREATE TABLE IF NOT EXISTS public."TCompassUniversity" (
    "UniversityID"   serial      PRIMARY KEY,          -- **v9** int identity · คีย์ที่ FK ทุกตัวอ้าง
    "UniversityCode" text        NOT NULL UNIQUE,      -- 'KMUTT' · คีย์ที่มนุษย์/seed อ้าง (เดิมเป็น PK)
    "NameTh"         text        NOT NULL,
    "NameEn"         text,
    "IsActive"       boolean     NOT NULL DEFAULT true,
    "CreatedAt"      timestamptz NOT NULL
);

-- REQ-005/011/014 — L1: 11 Interest Cluster (Presentation/filter layer — ไม่ใช่ source of truth
-- ตามที่ education-pathway-taxonomy-design.md ระบุไว้ใน E.1 — แต่ยังต้องมี referential integrity
-- เพื่อให้ validate ผล AI และหน้าจอแอดมินใช้ได้) แทนที่ 8 path เดิมของ CompassPathCatalog ทั้งหมด
-- **ห้ามเพิ่ม/ลบแถวโดยไม่ amend เอกสารนี้ก่อน** — seed จาก education-pathway-taxonomy-design.md ส่วน C
CREATE TABLE IF NOT EXISTS public."TCompassInterestCluster" (
    "ClusterID"      serial      PRIMARY KEY,          -- **v9** int identity
    "ClusterCode"    text        NOT NULL UNIQUE,      -- 'C1'..'C11' (เดิมเป็น PK · ยังเป็นคีย์ของ seed/ผล AI)
    "NameTh"         text        NOT NULL,             -- ชื่อบน UI เช่น "สุขภาพและการรักษาคน"
    "OneLinerTh"     text        NOT NULL,
    "Icon"           text,
    "SortOrder"      integer     NOT NULL,
    "CreatedAt"      timestamptz NOT NULL
);

-- L4 — 26 กลุ่มคณะเดิม (REQ-015 บังคับเก็บไว้ ห้ามลบ) — master ใหม่ของโมดูลนี้
-- (26 กลุ่มเดิมไม่เคยมีตัวตนเป็นตาราง DB มาก่อนในทั้งสอง codebase ที่ตรวจแล้ว — เป็นเนื้อหาจาก
-- education-pathway-taxonomy-design.md ส่วน A.5/D ล้วน ไม่ใช่ของที่ยืนยันจากระบบเดิม)
CREATE TABLE IF NOT EXISTS public."TCompassFacultyGroup" (
    "FacultyGroupID"   serial      PRIMARY KEY,        -- **v9** int identity (เดิมคอลัมน์ชื่อนี้เป็น text code)
    "FacultyGroupCode" text        NOT NULL UNIQUE,    -- เช่น 'FG01'..'FG26' — **v9 เปลี่ยนชื่อมาจาก "FacultyGroupID" เดิม**
    "LegacyNameTh"     text        NOT NULL,
    "CreatedAt"        timestamptz NOT NULL
);

-- cluster ↔ faculty_group (M:N + is_primary) — seed จาก taxonomy ส่วน D ตรง ๆ (26/26 map ครบ)
-- (seed เขียนเป็น INSERT ... SELECT ที่ JOIN ด้วย "ClusterCode"/"FacultyGroupCode" แล้วแปลงเป็น Id —
--  ห้ามใส่เลข Id ลงในไฟล์ seed โดยตรง)
CREATE TABLE IF NOT EXISTS public."TCompassClusterFacultyGroup" (
    "ClusterID"      integer NOT NULL REFERENCES public."TCompassInterestCluster"("ClusterID"),
    "FacultyGroupID" integer NOT NULL REFERENCES public."TCompassFacultyGroup"("FacultyGroupID"),
    "IsPrimary"      boolean NOT NULL,
    PRIMARY KEY ("ClusterID", "FacultyGroupID")
);

-- REQ-012 — 6 มิติ RIASEC มาตรฐาน (แทนที่ compass_behavior_trait 8 แกนที่ระบบออกแบบเองในรอบที่ 1)
-- **ห้ามเพิ่ม/ลบแถวโดยไม่ amend เอกสารนี้ก่อน** — เป็นมาตรฐานภายนอก ไม่ใช่ของที่แก้ได้ตามใจ
CREATE TABLE IF NOT EXISTS public."TCompassRiasecDimension" (
    "DimensionID"   serial      PRIMARY KEY,           -- **v9** int identity
    "DimensionCode" text        NOT NULL UNIQUE,       -- 'R' | 'I' | 'A' | 'S' | 'E' | 'C' (เดิมเป็น PK)
    "NameTh"        text        NOT NULL,               -- เช่น 'Realistic (ลงมือทำ)'
    "Description"   text        NOT NULL,
    "DisplayOrder"  integer     NOT NULL,
    "CreatedAt"     timestamptz NOT NULL
);

-- REQ-001 — เอกสารต้นฉบับ + ข้อความที่แปลงแล้ว (เก็บทั้งคู่เพื่อตรวจย้อนหลังได้)
CREATE TABLE IF NOT EXISTS public."TCompassProgramSource" (
    "SourceID"          serial   PRIMARY KEY,
    "UniversityID"      integer     NOT NULL REFERENCES public."TCompassUniversity"("UniversityID"),  -- **v9** เดิมเป็น "UniversityCode" text
    "OriginalFileUrl"   text        NOT NULL,          -- object storage URL ของ PDF ต้นฉบับ
    "OriginalFileName"  text        NOT NULL,
    "OriginalSha256"    text        NOT NULL,          -- กันนำไฟล์เดิมเข้าซ้ำโดยไม่ตั้งใจ
    "MarkdownText"      text        NOT NULL,          -- ผลจาก markitdown ('' ได้ ถ้า conversion ไม่ ok)
    "MarkdownOrigin"    text        NOT NULL,          -- 'markitdown' | 'markitdown+ocr' | 'manual'
    "ConversionStatus"  text        NOT NULL,          -- 'ok' | 'empty' | 'failed'
    "ConversionNote"    text,                          -- ข้อความ error ตอนแปลงไม่สำเร็จ
    "ImportedBy"        text        NOT NULL,          -- subject จาก SSO ของ Curriculum Service
    "ImportedAt"        timestamptz NOT NULL
);
CREATE INDEX IF NOT EXISTS "IX_TCompassProgramSource_UniversityID_ImportedAt"
    ON public."TCompassProgramSource" ("UniversityID", "ImportedAt" DESC);
CREATE UNIQUE INDEX IF NOT EXISTS "UX_TCompassProgramSource_UniversityID_OriginalSha256"
    ON public."TCompassProgramSource" ("UniversityID", "OriginalSha256");

-- REQ-002/003/004 — สาขาที่ AI แกะได้จากเอกสาร "ก่อน" กลายเป็นของจริง
-- ตารางนี้คือคิวตรวจ · มีอยู่เพื่อไม่ให้การ dedup ข้ามมหาวิทยาลัยรวมสาขาเข้าด้วยกันเงียบ ๆ
-- **ลำดับในเอกสารนี้ไม่ใช่ลำดับที่รันได้**: "MatchedProgramID" มี FK ชี้ TCompassProgram ที่นิยามอยู่
-- ถัดไป — migration ต้องสร้าง TCompassProgram ก่อน (สคริปต์ bootstrap จริงสลับลำดับไว้แล้วด้วยเหตุนี้)
-- โครง DDL ของแต่ละตารางไม่เปลี่ยน เปลี่ยนแค่ลำดับการรัน
CREATE TABLE IF NOT EXISTS public."TCompassProgramIntake" (
    "IntakeID"          serial   PRIMARY KEY,
    "SourceID"          integer      NOT NULL REFERENCES public."TCompassProgramSource"("SourceID"),
    "RawProgramName"    text        NOT NULL,          -- ชื่อสาขาตามที่ปรากฏในเอกสาร
    "RawFacultyName"    text        NOT NULL DEFAULT '',
    "DedupKey"          text        NOT NULL,          -- ชื่อที่ normalize แล้ว (ดู ## Import Rules)
    "MatchedProgramID"  integer      REFERENCES public."TCompassProgram"("ProgramID"),  -- สาขาเดิมที่ระบบเดาว่าตรงกัน
    "Resolution"        text        NOT NULL,          -- 'pending' | 'new' | 'replace' | 'discard'
    "AiRawResponse"     text,                          -- คำตอบดิบของ AI (เก็บไว้แม้ validate ไม่ผ่าน)
    "AiError"           text,                          -- เหตุผลที่ validate ไม่ผ่าน / AI ล้มเหลว
    "ResolvedBy"        text,
    "ResolvedAt"        timestamptz,
    "CreatedAt"         timestamptz NOT NULL
);
CREATE INDEX IF NOT EXISTS "IX_TCompassProgramIntake_Resolution_CreatedAt"
    ON public."TCompassProgramIntake" ("Resolution", "CreatedAt");

-- REQ-002/003/004/014 — หนึ่งแถว = หนึ่ง "สาขา" ที่มีตัวตนจริงในคลัง (แทนที่แนวคิด L5 major สำหรับรอบนี้)
CREATE TABLE IF NOT EXISTS public."TCompassProgram" (
    "ProgramID"       serial   PRIMARY KEY,
    "UniversityID"    integer     NOT NULL REFERENCES public."TCompassUniversity"("UniversityID"),  -- **v9** เดิมเป็น "UniversityCode" text
    "SourceID"        integer      NOT NULL REFERENCES public."TCompassProgramSource"("SourceID"),
    "FacultyName"     text        NOT NULL DEFAULT '', -- NOT NULL เพราะ NULL ไม่ชนกันใน UNIQUE
    "FacultyGroupID"  integer     REFERENCES public."TCompassFacultyGroup"("FacultyGroupID"),  -- L4 (REQ-014/015) · AI เสนอ + คนแก้ได้ · nullable ระหว่างรอตรวจ · **v9: integer ไม่ใช่ text code แล้ว**
    "ProgramName"     text        NOT NULL,
    "ProgramCode"     text,                            -- รหัสหลักสูตร ถ้ามีในเอกสาร
    "DedupKey"        text        NOT NULL,
    "Status"          text        NOT NULL,            -- 'pending_review' | 'approved' | 'retired'
    "AnalysisStatus"  text        NOT NULL,            -- 'ai_ok' | 'ai_incomplete' | 'manual'
    "BehaviorProfile" text,                            -- ข้อความบรรยาย (REQ-002 ข้อ 2)
    "AiModel"         text,                            -- โมเดลที่ใช้จริง เช่น 'glm-5.2'
    "AiRawResponse"   text,                            -- คำตอบดิบที่ผลิตข้อมูลชุดปัจจุบัน
    "AiAnalyzedAt"    timestamptz,
    "ReviewedBy"      text,                            -- subject จาก SSO · NOT NULL เสมอเมื่อ approved
    "ReviewedAt"      timestamptz,
    "CreatedAt"       timestamptz NOT NULL,
    "UpdatedAt"       timestamptz NOT NULL,
    UNIQUE ("UniversityID", "DedupKey")
);
CREATE INDEX IF NOT EXISTS "IX_TCompassProgram_Status_UniversityID_CreatedAt"
    ON public."TCompassProgram" ("Status", "UniversityID", "CreatedAt");
CREATE INDEX IF NOT EXISTS "IX_TCompassProgram_FacultyGroupID" ON public."TCompassProgram" ("FacultyGroupID");

-- REQ-002 ข้อ 1 — น้ำหนักกลุ่มสาระที่สาขานั้นต้องการ
CREATE TABLE IF NOT EXISTS public."TCompassProgramSubjectWeight" (
    "ProgramID" integer  NOT NULL REFERENCES public."TCompassProgram"("ProgramID") ON DELETE CASCADE,
    "Subject"   text    NOT NULL,                      -- ต้องเป็น 1 ใน 8 ชื่อ canonical เป๊ะ ๆ
    "Weight"    integer NOT NULL,                      -- 3=มาก · 2=ปานกลาง · 1=น้อย (ค่าอื่นห้าม)
    "IsManual"  boolean NOT NULL DEFAULT false,        -- true = คนกรอก/แก้เอง (REQ-004)
    PRIMARY KEY ("ProgramID", "Subject")
);

-- REQ-005/011/014 — สาขา ↔ 11 cluster (many-to-many ตามแนวทางเดิมของ D3 — แทนที่ compass_program_path)
CREATE TABLE IF NOT EXISTS public."TCompassProgramCluster" (
    "ProgramID"  integer  NOT NULL REFERENCES public."TCompassProgram"("ProgramID") ON DELETE CASCADE,
    "ClusterID"  integer NOT NULL REFERENCES public."TCompassInterestCluster"("ClusterID"),  -- **v9** เดิมเป็น "ClusterCode" text
    "AssignedBy" text    NOT NULL,                      -- 'ai' | 'human'
    PRIMARY KEY ("ProgramID", "ClusterID")
);
CREATE INDEX IF NOT EXISTS "IX_TCompassProgramCluster_ClusterID" ON public."TCompassProgramCluster" ("ClusterID");

-- REQ-013 — น้ำหนัก cluster ↔ กลุ่มสาระ (11×8) ใช้คำนวณ academic-fit ของแต่ละ cluster
-- **P-F03 sign-off แล้ว (2026-08-31, OQ-F07 ปิด) — พร้อม seed ค่าที่ร่างจาก taxonomy ได้**
-- ยังคงมาร์กเป็นสมมติฐานไม่มีแหล่งอ้างอิงเชิงตัวเลขภายนอก (RISK-F15) ตาม policy — sign-off ไม่ได้
-- ยกเว้นการติดป้ายนี้ เพียงอนุญาตให้เริ่มใช้งานได้
CREATE TABLE IF NOT EXISTS public."TCompassClusterSubjectWeight" (
    "ClusterID" integer NOT NULL REFERENCES public."TCompassInterestCluster"("ClusterID"),  -- **v9** เดิมเป็น "ClusterCode" text
    "Subject"   text    NOT NULL,                       -- 1 ใน 8 ชื่อ canonical
    "Weight"    integer NOT NULL,                       -- 3=มาก · 2=ปานกลาง · 1=น้อย
    PRIMARY KEY ("ClusterID", "Subject")
);

-- REQ-012/013 — น้ำหนัก cluster ↔ มิติ RIASEC (11×6) ใช้คำนวณ interest-fit ของแต่ละ cluster
-- **P-F03 sign-off แล้ว (2026-08-31, OQ-F07 ปิด) — พร้อม seed ค่าที่ร่างจาก taxonomy ได้ (RISK-F15 ยังติดป้ายไว้)**
CREATE TABLE IF NOT EXISTS public."TCompassClusterRiasecWeight" (
    "ClusterID"   integer NOT NULL REFERENCES public."TCompassInterestCluster"("ClusterID"),   -- **v9** เดิมเป็น code
    "DimensionID" integer NOT NULL REFERENCES public."TCompassRiasecDimension"("DimensionID"), -- **v9** เดิมเป็น code
    "Weight"      integer NOT NULL,                     -- 3=มาก · 2=ปานกลาง · 1=น้อย
    PRIMARY KEY ("ClusterID", "DimensionID")
);

-- REQ-002 ข้อ 2 (ครึ่งที่คำนวณได้) — โปรไฟล์ RIASEC ที่สาขานั้นต้องการ (แทนที่ compass_program_behavior_trait)
CREATE TABLE IF NOT EXISTS public."TCompassProgramRiasecProfile" (
    "ProgramID"    integer  NOT NULL REFERENCES public."TCompassProgram"("ProgramID") ON DELETE CASCADE,
    "DimensionID"  integer NOT NULL REFERENCES public."TCompassRiasecDimension"("DimensionID"),  -- **v9** เดิมเป็น code
    "DesiredLevel" integer NOT NULL,                    -- 1-5 (ค่าอื่นห้าม)
    "IsManual"     boolean NOT NULL DEFAULT false,
    PRIMARY KEY ("ProgramID", "DimensionID")
);

-- REQ-012 — ชุดคำถาม RIASEC กลางชุดเดียว (แทนที่ compass_behavior_question)
-- **เนื้อหาคำถามจริงยังไม่ผ่านตรวจ (UI mockup ที่ requirement.md References อ้างถึง) — ห้าม seed
-- ข้อมูลจริงก่อน UX/UI ตรวจ**
CREATE TABLE IF NOT EXISTS public."TCompassRiasecQuestion" (
    "QuestionID"    serial   PRIMARY KEY,
    "DisplayOrder"  integer     NOT NULL,
    "Prompt"        text        NOT NULL,
    "DimensionID"   integer     NOT NULL REFERENCES public."TCompassRiasecDimension"("DimensionID"),  -- **v9** เดิมเป็น code
    "ReverseScored" boolean     NOT NULL DEFAULT false,
    "IsActive"      boolean     NOT NULL DEFAULT true,
    "CreatedAt"     timestamptz NOT NULL,
    "UpdatedAt"     timestamptz NOT NULL
);
CREATE INDEX IF NOT EXISTS "IX_TCompassRiasecQuestion_IsActive_DisplayOrder"
    ON public."TCompassRiasecQuestion" ("IsActive", "DisplayOrder");

-- REQ-012 (requirement.md รอบที่ 3, 2026-08-31) — คำถาม **แบบเรียงลำดับ** (forced choice)
-- อยู่คู่กับแบบ Likert ด้านบน **ไม่ใช่แทนที่กัน** · หนึ่ง block = หนึ่งชุดตัวเลือกที่ต้องจัดอันดับให้ครบ
-- **เนื้อหาจริงยังไม่ผ่านตรวจเช่นเดียวกับแบบ Likert — ห้าม seed ก่อน UX/UI ตรวจ**
CREATE TABLE IF NOT EXISTS public."TCompassRiasecRankBlock" (
    "BlockID"      serial   PRIMARY KEY,
    "DisplayOrder" integer     NOT NULL,
    "Prompt"       text        NOT NULL,
    "IsActive"     boolean     NOT NULL DEFAULT true,
    "CreatedAt"    timestamptz NOT NULL,
    "UpdatedAt"    timestamptz NOT NULL
);
CREATE INDEX IF NOT EXISTS "IX_TCompassRiasecRankBlock_IsActive_DisplayOrder"
    ON public."TCompassRiasecRankBlock" ("IsActive", "DisplayOrder");

-- ตัวเลือกภายใน block · จำนวนตัวเลือก active ต่อ block ต้องอยู่ระหว่าง 5-7 (บังคับที่ชั้น service
-- ตอน authoring และตอนรับคำตอบ — ดู `## RIASEC Fit Rules` ข้อ 1 · เช็คด้วย CHECK constraint ไม่ได้
-- เพราะเป็นเงื่อนไขข้ามแถว)
-- **ไม่มีคอลัมน์ "ReverseScored" โดยเจตนา** — ห้ามเพิ่ม ดูเหตุผลที่ `## RIASEC Fit Rules` ข้อ 3.3
CREATE TABLE IF NOT EXISTS public."TCompassRiasecRankOption" (
    "OptionID"      serial PRIMARY KEY,
    "BlockID"       integer    NOT NULL REFERENCES public."TCompassRiasecRankBlock"("BlockID") ON DELETE CASCADE,
    "DimensionID"   integer   NOT NULL REFERENCES public."TCompassRiasecDimension"("DimensionID"),  -- **v9** เดิมเป็น code
    "OptionText"    text      NOT NULL,
    "DisplayOrder"  integer   NOT NULL,
    "IsActive"      boolean   NOT NULL DEFAULT true
);
-- หนึ่งมิติปรากฏได้ไม่เกิน 1 ตัวเลือก active ต่อ block — กันไม่ให้มิติเดียวกันแย่งอันดับกันเองใน block เดียว
CREATE UNIQUE INDEX IF NOT EXISTS "UX_TCompassRiasecRankOption_BlockID_DimensionID"
    ON public."TCompassRiasecRankOption" ("BlockID", "DimensionID") WHERE "IsActive";
CREATE INDEX IF NOT EXISTS "IX_TCompassRiasecRankOption_BlockID_DisplayOrder"
    ON public."TCompassRiasecRankOption" ("BlockID", "DisplayOrder");

-- REQ-008 — คลัง quest ระดับมิติ RIASEC (D6 — แทนที่ trait_code ด้วย dimension_code)
CREATE TABLE IF NOT EXISTS public."TCompassQuest" (
    "QuestID"       serial   PRIMARY KEY,
    "DimensionID"   integer     NOT NULL REFERENCES public."TCompassRiasecDimension"("DimensionID"),  -- **v9** เดิมเป็น code
    "ProgramID"     integer      REFERENCES public."TCompassProgram"("ProgramID"),  -- **รอบนี้ต้องเป็น NULL เสมอ**
    "Title"         text        NOT NULL,
    "Description"   text        NOT NULL,
    "Status"        text        NOT NULL,               -- 'pending_review' | 'approved' | 'retired'
    "CreatedBy"     text        NOT NULL,
    "CreatedAt"     timestamptz NOT NULL,
    "UpdatedAt"     timestamptz NOT NULL
);
CREATE INDEX IF NOT EXISTS "IX_TCompassQuest_DimensionID_Status" ON public."TCompassQuest" ("DimensionID", "Status");

-- ============================================================
--  กลุ่มที่ 1b — Education Pathway Taxonomy (L2/L3/L3.5/L6) — เฉพาะฝั่งสายสามัญ (REQ-015)
--  schema พร้อมใช้ทันที · เนื้อหาจริง (ชื่อแผนการเรียน/เกณฑ์รับเข้า/อาชีพ) เป็นงานทยอยเติมภายหลัง
--  ไม่บล็อกการ ship Module F/G/H/I-a/I-b (เหมือน OQ-F01) — ดู DES-015 และ Feature-by-Feature
-- ============================================================

-- L2 — ประเภทเส้นทางการศึกษา (enum-like master, text ธรรมดาเพื่อขยายได้โดยไม่ ALTER TYPE)
-- รอบนี้ seed แค่ 1 แถว: 'upper_secondary' — ค่าอื่น (vocational_certificate ฯลฯ) เป็นเฟสถัดไป
CREATE TABLE IF NOT EXISTS public."TCompassEducationTrack" (
    "TrackID"   serial      PRIMARY KEY,   -- **v9** int identity
    "TrackCode" text        NOT NULL UNIQUE,   -- 'upper_secondary' (รอบนี้มีแถวเดียว · เดิมเป็น PK)
    "NameTh"    text        NOT NULL,
    "IsActive"  boolean     NOT NULL DEFAULT true,
    "CreatedAt" timestamptz NOT NULL
);

-- L3 — แผนการเรียน ม.ปลาย (canonical) + alias เพราะโรงเรียนตั้งชื่อเองไม่ตรงกัน (taxonomy H.8)
CREATE TABLE IF NOT EXISTS public."TCompassStudyPlan" (
    "StudyPlanID"   serial      PRIMARY KEY,           -- **v9** int identity (เดิมคอลัมน์ชื่อนี้เป็น text code)
    "StudyPlanCode" text        NOT NULL UNIQUE,       -- เช่น 'SP_UPPER_SCI_MATH' — **v9 เปลี่ยนชื่อมาจาก "StudyPlanID" เดิม**
    "TrackID"       integer     NOT NULL REFERENCES public."TCompassEducationTrack"("TrackID"),  -- **v9** เดิมเป็น "TrackCode" text
    "NameTh"        text        NOT NULL,               -- เช่น 'วิทย์-คณิต'
    "NotesTh"       text,
    "CreatedAt"     timestamptz NOT NULL
);
CREATE TABLE IF NOT EXISTS public."TCompassStudyPlanAlias" (
    "StudyPlanID" integer NOT NULL REFERENCES public."TCompassStudyPlan"("StudyPlanID") ON DELETE CASCADE,
    "AliasNameTh" text    NOT NULL,
    PRIMARY KEY ("StudyPlanID", "AliasNameTh")
);

-- cluster ↔ study_plan (M:N + strength ตาม taxonomy E.3)
CREATE TABLE IF NOT EXISTS public."TCompassClusterStudyPlan" (
    "ClusterID"      integer NOT NULL REFERENCES public."TCompassInterestCluster"("ClusterID"),  -- **v9** เดิมเป็น code
    "StudyPlanID"    integer NOT NULL REFERENCES public."TCompassStudyPlan"("StudyPlanID"),      -- **v9** integer ไม่ใช่ text code
    "Strength"       text NOT NULL,   -- 'highly_related'|'related'|'possible'|'depends_on_admission'|'not_eligible_typical'
    "ReasonTh"       text,
    "SourceRef"      text,
    "LastVerifiedAt" timestamptz,
    PRIMARY KEY ("ClusterID", "StudyPlanID")
);

-- study_plan ↔ subject (M:N) — วิชาที่สายนั้นสอน (taxonomy E.2: ตัวเชื่อมจริงคือ "วิชา" ไม่ใช่ชื่อสาย)
CREATE TABLE IF NOT EXISTS public."TCompassStudyPlanSubject" (
    "StudyPlanID" integer NOT NULL REFERENCES public."TCompassStudyPlan"("StudyPlanID") ON DELETE CASCADE,
    "Subject"     text    NOT NULL,   -- 1 ใน 8 ชื่อ canonical
    PRIMARY KEY ("StudyPlanID", "Subject")
);

-- study_plan ↔ faculty_group (M:N + strength) — **ควร derive จาก subject_requirement เมื่อมีข้อมูลพอ**
CREATE TABLE IF NOT EXISTS public."TCompassStudyPlanFacultyGroup" (
    "StudyPlanID"          integer NOT NULL REFERENCES public."TCompassStudyPlan"("StudyPlanID"),        -- **v9** integer
    "FacultyGroupID"       integer NOT NULL REFERENCES public."TCompassFacultyGroup"("FacultyGroupID"),  -- **v9** integer
    "Strength"             text NOT NULL,
    "ReasonTh"             text,
    "DerivedFromSubjects"  boolean NOT NULL DEFAULT false,
    "SourceRef"            text,
    "LastVerifiedAt"       timestamptz,
    PRIMARY KEY ("StudyPlanID", "FacultyGroupID")
);

-- L3.5 — เกณฑ์วิชาที่สาขา (TCompassProgram) ต้องการ (taxonomy E.2 — "สำคัญที่สุดและมักถูกลืม")
CREATE TABLE IF NOT EXISTS public."TCompassProgramSubjectRequirement" (
    "ProgramID"  integer  NOT NULL REFERENCES public."TCompassProgram"("ProgramID") ON DELETE CASCADE,
    "Subject"    text    NOT NULL,           -- 1 ใน 8 ชื่อ canonical
    "MinScore"   numeric,                    -- เกณฑ์คะแนนขั้นต่ำ ถ้าระบุในเอกสาร
    "MinCredit"  numeric,                    -- เกณฑ์หน่วยกิตขั้นต่ำ ถ้าระบุในเอกสาร
    "IsRequired" boolean NOT NULL DEFAULT true,
    "SourceRef"  text,
    PRIMARY KEY ("ProgramID", "Subject")
);

-- L6 — อาชีพ (master) + สาขา↔อาชีพ (M:N + strength)
-- **AI ต้องเพิ่ม output ก้อนใหม่ (รายการอาชีพที่เกี่ยวข้อง) เพื่อ populate ตารางนี้ — เป็นส่วนขยายของ
-- REQ-002 ที่ Architecture เสนอ ยังไม่เคยถูกถามในสัมภาษณ์ — ต้องยืนยันก่อน implement (ดู OQ-F07)**
CREATE TABLE IF NOT EXISTS public."TCompassCareer" (
    "CareerID"         serial      PRIMARY KEY,   -- **v9** int identity (เดิมคอลัมน์ชื่อนี้เป็น text code)
    "CareerCode"       text        NOT NULL UNIQUE,   -- เช่น 'CR_SWE' — **v9 เปลี่ยนชื่อมาจาก "CareerID" เดิม**
    "NameTh"           text        NOT NULL,
    "LicenseRequired"  boolean NOT NULL DEFAULT false,
    "CreatedAt"        timestamptz NOT NULL
);
CREATE TABLE IF NOT EXISTS public."TCompassProgramCareer" (
    "ProgramID" integer  NOT NULL REFERENCES public."TCompassProgram"("ProgramID") ON DELETE CASCADE,
    "CareerID"  integer NOT NULL REFERENCES public."TCompassCareer"("CareerID"),   -- **v9** integer ไม่ใช่ text code
    "Strength"  text   NOT NULL,   -- ตาม taxonomy E.3 5 ระดับ
    "IsManual"  boolean NOT NULL DEFAULT false,
    PRIMARY KEY ("ProgramID", "CareerID")
);

-- ============================================================
--  กลุ่มที่ 2 — ผลของนักเรียน (ClassOnlineWeb เป็นผู้เขียนแต่ผู้เดียว)
-- ============================================================

-- REQ-012 — ทำซ้ำได้หลายรอบ จึง "เก็บประวัติ" ไม่ upsert ทับ (แทนที่ compass_behavior_result)
-- (ตั้งใจให้ต่างจาก public."TCompassMbtiResult" ของเดิมที่ทับโดยเจตนา — REQ-007/REQ-012 บังคับให้ทำซ้ำได้)
CREATE TABLE IF NOT EXISTS public."TCompassRiasecResult" (
    "ResultID"     serial   PRIMARY KEY,
    "SchoolID"     integer     NOT NULL,
    "SID"          integer     NOT NULL,
    "ProgramID"    integer      REFERENCES public."TCompassProgram"("ProgramID"),  -- NULL = โหมดดูโปรไฟล์เฉย ๆ
    "Answers"      text        NOT NULL,                -- Likert: "<question_id>:<1-5>" คั่นด้วย comma
                                                        -- **v6: เป็นสตริงว่างได้** (ตอบเฉพาะแบบเรียงลำดับ)
    "RankAnswers"  text,                                -- **ใหม่ v6** แบบเรียงลำดับ: "<option_id>:<rank>"
                                                        -- คั่นด้วย comma · NULL = ไม่ได้ตอบส่วนเรียงลำดับเลย
                                                        -- **ห้ามว่างทั้งคู่** (`"Answers" = ''` และ
                                                        -- `"RankAnswers" IS NULL`) — บังคับที่ชั้น service
    "AnsweredCount"   integer NOT NULL,                 -- **ใหม่ v6** จำนวน "ข้อที่ตอบแล้ว" ณ เวลาส่ง
                                                        -- (Likert 1 ข้อ = 1 · block เรียงลำดับที่ตอบครบ = 1)
    "ActiveItemCount" integer NOT NULL,                 -- **ใหม่ v6** จำนวนข้อ active ทั้งหมด ณ เวลาส่ง
                                                        -- **ทั้งคู่บันทึกตอนส่งเท่านั้น ห้ามคำนวณย้อนหลัง
                                                        -- จากคลังคำถามปัจจุบัน** (`## RIASEC Fit Rules` ข้อ 7)
                                                        -- นิยาม + การใช้: `## Cluster Determination Rules` ข้อ 7.1
                                                        -- **v8 (2026-09-02): ไม่ใช่ input ของ Confidence
                                                        -- อีกต่อไป (re-scope OQ-F13) — เก็บไว้เป็น
                                                        -- diagnostic เท่านั้น ค่าเท่ากันเสมอเพราะบังคับ
                                                        -- ตอบครบ 100% จึงจะส่งได้ (OQ-F11 ข้อ (ง) ปฏิเสธ)
    "ConsistencyScore" numeric,                         -- **ใหม่ v8 (2026-09-02, re-scope OQ-F13)**
                                                        -- ความสอดคล้อง Likert vs ranking รายมิติ ∈ [0,1]
                                                        -- NULL = ประเมินไม่ได้ (R=0, ดูนิยามที่
                                                        -- `## Cluster Determination Rules` ข้อ 7.2)
                                                        -- บันทึกตอนส่งเท่านั้น ห้ามคำนวณย้อนหลัง (เหตุผล
                                                        -- เดียวกับ AnsweredCount/ActiveItemCount ด้านบน)
                                                        -- เป็น input ของ ConfidenceFactor แทน AnswerCoverage
    "MatchPercent" integer,                             -- NULL เมื่อ ProgramID เป็น NULL
    "Advice"       text,
    "CreatedAt"    timestamptz NOT NULL
);
CREATE INDEX IF NOT EXISTS "IX_TCompassRiasecResult_SchoolID_SID_CreatedAt"
    ON public."TCompassRiasecResult" ("SchoolID", "SID", "CreatedAt" DESC);

-- REQ-013 — ผลคำนวณ T-Score + คะแนนรวมต่อ cluster ล่าสุดของนักเรียน (คำนวณสด ไม่ upsert
-- เพื่อไม่ให้ conflict กับ TCompassRiasecResult ที่ทำซ้ำได้หลายรอบ — ดู `## Cluster Determination Rules`)
-- **สูตรและ dependency ยืนยันแล้ว (2026-08-31, OQ-F03/OQ-F06/OQ-F07 ปิด) — implement ได้
-- ยกเว้นต้องรอ DEP-F09 (`"StddevScore"`: `sb-compass REQ-017` ลง requirement แล้ว แต่คอลัมน์จริง
-- ยังไม่มีในฐานข้อมูล — ไม่ต้อง migration ตาม `sb-compass/design.md` v8)**
-- **ใหม่ v6 (2026-08-31)** — หัวรอบของการคำนวณ cluster หนึ่งครั้ง
-- เหตุผลที่ต้องมีตารางหัวรอบ: `ClarityIndex` และค่าประกอบของมันเป็นสมบัติของ **ชุดคะแนนทั้ง 11 cluster
-- ในรอบเดียวกัน** ไม่ใช่ของ cluster ใด cluster หนึ่ง — ถ้าเก็บซ้ำ 11 แถวจะเกิดสองความจริงได้ทันที
-- และขัดกับ `## Cluster Determination Rules` ข้อ 2 กติกา 4 (ฐานการคำนวณต้องเหมือนกันทั้ง 11 cluster)
CREATE TABLE IF NOT EXISTS public."TCompassStudentClusterRun" (
    "RunID"            serial   PRIMARY KEY,
    "SchoolID"         integer     NOT NULL,
    "SID"              integer     NOT NULL,
    "RiasecResultID"   integer      REFERENCES public."TCompassRiasecResult"("ResultID"),  -- NULL = ยังไม่ทำ RIASEC
    "ScoreBasis"       text        NOT NULL,   -- 'combined' | 'academic_only' | 'interest_only'
    "ClusterCount"     integer     NOT NULL,   -- n ของ `## Cluster Determination Rules` ข้อ 6.2
    "MeanOwn"          numeric,                -- ค่าเฉลี่ยของชุดคะแนนในรอบนี้ (ค่าอ้างอิงของตัวนักเรียนเอง)
    "SdOwn"            numeric,
    "GapTop"           numeric,
    "ClarityIndex"     numeric,                -- 0-100 · NULL = ประเมินความชัดเจนไม่ได้ (n < 3)
    "ClarityBand"      text,                   -- 'clear' | 'moderate' | 'unclear' · NULL คู่กับ ClarityIndex
    "ExcludedSubjects" text,                   -- กลุ่มสาระที่ถูกตัดตามข้อ 2 (คั่นด้วย comma) — ไว้วินิจฉัย ไม่ใช่ค่าที่แสดง
    "CreatedAt"        timestamptz NOT NULL
);
CREATE INDEX IF NOT EXISTS "IX_TCompassStudentClusterRun_SchoolID_SID_CreatedAt"
    ON public."TCompassStudentClusterRun" ("SchoolID", "SID", "CreatedAt" DESC);

CREATE TABLE IF NOT EXISTS public."TCompassStudentClusterScore" (
    "ResultID"       serial   PRIMARY KEY,
    "RunID"          integer      NOT NULL REFERENCES public."TCompassStudentClusterRun"("RunID") ON DELETE CASCADE,
    "SchoolID"       integer     NOT NULL,
    "SID"            integer     NOT NULL,
    "ClusterID"      integer     NOT NULL REFERENCES public."TCompassInterestCluster"("ClusterID"),  -- **v9** เดิมเป็น "ClusterCode" text
    "AcademicFit"    numeric,                -- 0-100 จาก T-Score ถ่วงน้ำหนัก · **v6: NULL ได้** เมื่อกลุ่มสาระ
                                             -- ถูกตัดหมดตามข้อ 2 กติกา 3 (v5 เขียน NOT NULL ไว้ ซึ่งขัดกับกติกานั้น)
    "InterestFit"    numeric,                -- 0-100 จาก RIASEC ถ่วงน้ำหนัก · NULL ถ้ายังไม่ทำ RIASEC
    "CombinedScore"  numeric,                -- NULL ถ้าฝั่งใดฝั่งหนึ่งเป็น NULL (ยังรวมไม่ได้)
                                             -- **ค่าดิบเสมอ ห้ามเขียนทับด้วยค่าที่ผ่าน shrinkage/clarity แล้ว**
                                             -- (`## Cluster Determination Rules` ข้อ 7)
    "DisplayScore"   numeric,                -- **ใหม่ v6** ค่าที่แสดงต่อนักเรียนหลังผ่านชั้นปรับร่วม
                                             -- (clarity × confidence) ของ `## Cluster Determination Rules`
                                             -- ข้อ 7.5 (เดิมข้อ 7.4) · **ห้ามใช้จัดอันดับ** (อันดับใช้
                                             -- `"CombinedScore"` เสมอ) · **v8: OQ-F12 ปิดแล้ว (ClarityFactor
                                             -- ใช้ได้เต็มแล้ว) — ยังเหลือ NULL จนกว่า OQ-F16 จะปิด**
                                             -- (threshold ของ ConsistencyScore, เดิมรอ OQ-F13 ซึ่ง
                                             -- ปิดแบบ re-scope ไปแล้ว) — RISK-F19
    "CreatedAt"      timestamptz NOT NULL
    -- **v6: `"RiasecResultID"` ย้ายไปอยู่ที่ตารางหัวรอบ** — เดิมอยู่ที่นี่ ทำให้ 11 แถวเก็บค่าเดียวกันซ้ำ
);
CREATE INDEX IF NOT EXISTS "IX_TCompassStudentClusterScore_SchoolID_SID_CreatedAt"
    ON public."TCompassStudentClusterScore" ("SchoolID", "SID", "CreatedAt" DESC);
CREATE INDEX IF NOT EXISTS "IX_TCompassStudentClusterScore_RunID"
    ON public."TCompassStudentClusterScore" ("RunID");

-- REQ-008 — เด็กลองทำ quest จริง (FK ชี้ TCompassRiasecResult แทน compass_behavior_result)
CREATE TABLE IF NOT EXISTS public."TCompassQuestAttempt" (
    "AttemptID"  serial   PRIMARY KEY,
    "SchoolID"   integer     NOT NULL,
    "SID"        integer     NOT NULL,
    "QuestID"    integer      NOT NULL REFERENCES public."TCompassQuest"("QuestID"),
    "ResultID"   integer      REFERENCES public."TCompassRiasecResult"("ResultID"),  -- รอบทดสอบที่ทำให้เสนอ quest นี้
    "Status"     text        NOT NULL,                   -- 'suggested' | 'accepted' | 'done'
    "Reflection" text,                                   -- "ลองแล้วเป็นยังไง" — เด็กกรอกเอง
    "CreatedAt"  timestamptz NOT NULL,
    "UpdatedAt"  timestamptz NOT NULL
);
CREATE INDEX IF NOT EXISTS "IX_TCompassQuestAttempt_SchoolID_SID_CreatedAt" ON public."TCompassQuestAttempt" ("SchoolID", "SID", "CreatedAt" DESC);

-- REQ-017 (ใหม่ v7, 2026-09-02) — "ตั้งเป็นเป้าหมาย" (target major) · append-only เหมือน
-- TCompassRiasecResult/TCompassQuestAttempt (ไม่ UPDATE ทับ) — แต่ละแถวคือ 1 การกระทำ ('active' ตอน
-- ตั้ง · 'superseded' ตอนถูกแทนที่) ไม่ใช่สถานะปัจจุบันที่ query แล้วได้ตรง ๆ
-- ดูตรรกะเต็มที่ `## Target Major Rules`
CREATE TABLE IF NOT EXISTS public."TCompassTargetProgram" (
    "TargetID"       serial   PRIMARY KEY,
    "SchoolID"       integer     NOT NULL,
    "SID"            integer     NOT NULL,
    "ProgramID"      integer      NOT NULL REFERENCES public."TCompassProgram"("ProgramID"),
    "RiasecResultID" integer      NOT NULL REFERENCES public."TCompassRiasecResult"("ResultID"),
                                             -- รอบทดสอบ REQ-007 ของสาขานี้ที่ผ่าน gate ตอนกดตั้งเป้าหมาย
                                             -- (snapshot เพื่อ audit — "ผ่าน gate ด้วยอะไร" ไม่ใช่ตัวกำหนด gate เอง)
    "Status"         text        NOT NULL,   -- 'active' | 'superseded' — ดูข้อ 3 ของ `## Target Major Rules`
    "SetAt"          timestamptz NOT NULL,
    "SupersededAt"   timestamptz             -- NULL ขณะยังเป็น 'active'
);
CREATE INDEX IF NOT EXISTS "IX_TCompassTargetProgram_SchoolID_SID_ProgramID_SetAt"
    ON public."TCompassTargetProgram" ("SchoolID", "SID", "ProgramID", "SetAt" DESC);
-- OQ-F14 ปิด 2026-09-15: นักเรียน 1 คนมีเป้าหมาย active ได้สูงสุด 1 รายการ (AC-017.4)
CREATE UNIQUE INDEX IF NOT EXISTS "UX_TCompassTargetProgram_Active_Student"
    ON public."TCompassTargetProgram" ("SchoolID", "SID")
    WHERE "Status" = 'active';
```

### ข้อมูลตั้งต้นที่ migration ต้อง seed

> **v9 (2026-09-15) — กติกาการเขียน seed หลังเปลี่ยน PK เป็น int identity**: ทุกตาราง master ด้านล่าง
> **ห้ามระบุค่า PK เอง** (เป็น `serial` ฐานข้อมูลออกให้) · ทุก seed ที่เป็นตารางเชื่อม
> (`TCompassClusterFacultyGroup`, `TCompassClusterStudyPlan`, `TCompassStudyPlanFacultyGroup`,
> `TCompassClusterSubjectWeight`, `TCompassClusterRiasecWeight`, ...) ต้องเขียนเป็น
> `INSERT ... SELECT ... JOIN` ที่แปลง **code → Id** ตอนรัน (เช่น
> `JOIN public."TCompassInterestCluster" c ON c."ClusterCode" = v.cluster_code`) — ตรงกับที่สคริปต์
> bootstrap จริงทำอยู่ · `ON CONFLICT` ของตาราง master ใช้คอลัมน์ **code** (`"ClusterCode"`,
> `"FacultyGroupCode"`, `"DimensionCode"`, `"TrackCode"`, `"UniversityCode"`, ...) ไม่ใช่ Id

- **`public."TCompassInterestCluster"`** — 11 แถว (C1-C11) ตาม `education-pathway-taxonomy-design.md` ส่วน C ตรง ๆ
- **`public."TCompassFacultyGroup"`** — 26 แถว ตามส่วน A.5/D ของเอกสารเดียวกัน
- **`public."TCompassClusterFacultyGroup"`** — mapping ตามตาราง Section D ของเอกสารเดียวกัน (26/26 ครบ ตามที่เอกสารยืนยัน Validation ไว้แล้ว)
- **`public."TCompassRiasecDimension"`** — 6 แถวคงที่: `R` (Realistic) · `I` (Investigative) · `A` (Artistic) ·
  `S` (Social) · `E` (Enterprising) · `C` (Conventional) — เป็นมาตรฐาน Holland Code ทั่วไป ไม่ใช่ของที่ระบบคิดเอง
- **`public."TCompassEducationTrack"`** — 1 แถว: `upper_secondary`
- **`public."TCompassClusterSubjectWeight"` (11×8), `public."TCompassClusterRiasecWeight"` (11×6)** — **sign-off
  แล้ว (2026-08-31, OQ-F07 ปิด) — seed ค่าที่ร่างจาก `education-pathway-taxonomy-design.md` ส่วน C
  ได้ทันที** (ยังมาร์กเป็นสมมติฐานไม่มีแหล่งอ้างอิงภายนอกต่อ ตาม RISK-F15) ·
  🔴 **v11 (2026-09-16): แต่ "ค่าที่ร่างไว้" ไม่เคยถูกบันทึกลงไฟล์ใดเลย** — เอกสารนี้เขียนไว้แค่
  ตัวอย่างราย cluster, เอกสาร taxonomy ไม่มีตารางตัวเลข 3/2/1 (ตรวจไฟล์จริงแล้ว), และสคริปต์ bootstrap
  **ปฏิเสธเดาค่าเองโดยเจตนา** (บรรทัด 579-585) → สองตารางนี้จึงยังว่าง · ค่าฉบับที่ยืนยันแล้ว
  (engineering default ตามการมอบสิทธิ์ — OQ-F18 ปิด 2026-09-16) อยู่ที่ `## DES-022` §4a —
  **INSERT seed ได้แล้ว**
- **`public."TCompassRiasecQuestion"`, `public."TCompassRiasecRankBlock"`, `public."TCompassRiasecRankOption"`**
  — **ห้าม seed ในรอบ migration** เป็นเนื้อหาที่ต้องผ่าน `UX/UI` ก่อนทั้งสองรูปแบบ
  (`## RIASEC Fit Rules` ข้อ 0) · ระบบต้องทำงานได้ปกติเมื่อตารางเหล่านี้ยังว่าง (ไม่มีมิติใดมีค่า
  → `InterestFit` เป็น `NULL` ทุก cluster ตามข้อ 3 ไม่ใช่ error)
- **`public."TCompassStudyPlan"*`, `public."TCompassProgramSubjectRequirement"`, `public."TCompassCareer"`,
  `public."TCompassProgramCareer"`** — **ยังไม่ seed** จนกว่าจะมีคนไปหาเนื้อหาจริงมา (ตารางเนื้อหา
  L2/L3/L3.5/L6 — ไม่บล็อกรอบนี้ตาม DES-015 เพราะไม่มีตัวไหนที่ Module F/G/H/I-a/I-b ต้องใช้)

> **สถานะของการเปลี่ยนแปลงรอบ v9 (2026-09-15) — บันทึกไว้เป็นร้อยแก้วโดยเจตนา ไม่ใช่ claim block**
> `## Data Model` เป็นหัวข้อมาตรฐานของ schema เอกสาร **ไม่ใช่ contract section ที่มี `DES-NNN`** จึง
> **ไม่ผูก `Contract:`/`DEC-`/`Evidence` เข้ากับหัวข้อนี้** ตามแบบแผนเดียวกับทุกโมดูล — หมวดสัญญาที่ต้อง
> ใช้บริบทของ Data Model อ้างถึงมันเป็นร้อยแก้วแทน (`## DES-018` เป็นเจ้าของกติกาความเป็นเจ้าของ/DDL)
> - **Compatibility: breaking** — ร่าง/โค้ด/seed ใด ๆ ที่เคยใช้ text code เป็นคีย์ต้องถูกแก้ ไม่ใช่รันคู่ขนาน
> - **Migration/backfill: none** — ผู้ใช้ยืนยัน 2026-09-15 ในไฟล์ DDL เองว่าฐานข้อมูลถูก `DROP ... CASCADE`
>   แล้วสร้างใหม่ทั้งก้อนเพราะยังไม่มีข้อมูลจริง (ทุก phase `implemented ⬜` ตาม `status.md`) —
>   **ห้ามตีความว่า "ไม่มี migration" แปลว่า "ไม่ breaking"**
> - **Security: none** — การเปลี่ยน PK ไม่แตะเส้นแบ่งข้อมูลนักเรียน/AI ของ `## DES-018` และไม่เปลี่ยน grant ของใคร
> - **Fallback** — code ที่ resolve เป็น Id ไม่ได้ (cluster/dimension/faculty group/study plan/career/
>   university) → validate ไม่ผ่าน เก็บ `ai_raw_response` ตั้ง `analysis_status = 'ai_incomplete'`
>   ให้คนกรอกต่อ ตาม `## DES-019` ข้อ 5 — **ห้ามสร้างแถว master ใหม่อัตโนมัติ ห้ามเขียน Id ที่เดาเอง
>   ห้าม error ถึงมือเด็ก**
> - **Material ambiguity: none** *(อัปเดต v11 2026-09-16 — ปิดครบทั้งสองจุด)*: ที่อยู่ฐานข้อมูล
>   `PGGradeDB` vs `SB_Compass` reconcile แล้ว (RISK-F22 ปิด) · ความกว้าง PK ปิดแล้วโดยผู้ใช้ยืนยัน
>   ยึด DDL จริง (`serial`/`integer`) — DDL ด้านล่างแก้ตรงกันทุกตัว (OQ-F17 ปิด)
> - **หลักฐานของรอบนี้** — `ClassOnlineWeb/DatabaseScripts/Compass/bootstrap-sb-compass-db.sql`
>   (หัวไฟล์บรรทัด 20 บันทึกการเปลี่ยน PK + คำยืนยันของผู้ใช้ · DDL ตาราง master เริ่มบรรทัด 76 ·
>   seed แบบ code → Id JOIN บรรทัด 542) — **อ่านไฟล์จริงในเซสชันที่ไม่มี shell** จึงยืนยัน
>   path/บรรทัด/เนื้อหาได้ แต่คำนวณ `revision`/`hash` ไม่ได้ · งานที่ต้องใช้สัญญาแบบอ้างอิงได้ให้ผูกกับ
>   **`DES-018` / `DEC-018` / `Contract:DatabaseOwnershipBoundary.v1`** ซึ่งเป็นเจ้าของกติกา DDL อยู่แล้ว

---

---

## sb-compass-faculty-match — Risks & Dependencies

## Risks & Dependencies

| ID | ความเสี่ยง | ผลกระทบ | การจัดการ |
|---|---|---|---|
| **RISK-F01** 🔴 | **คีย์ `glm-5.2` ยังไม่มีอยู่จริง** — ยืนยันจากไฟล์: `Web.config:14` ชี้ `prod.config` และในนั้นไม่มีคีย์ AI/LLM เลยสักตัว | **บล็อกการ implement Module F ทั้งก้อน** ไม่ใช่แค่บล็อก deploy | PRE-F01 · ~~**หลัง D1 คีย์นี้ย้ายไปอยู่ที่ secret store ของ Curriculum Service** — เป็นผลพลอยได้ที่ดี~~ *(v13 2026-09-16 — ผู้ใช้ตัดสินทับ: คีย์มีที่อยู่แล้วใน `prod.config` `ApiKey`/`Endpoint`/`Model` — ค่าว่างรอผู้ใช้เติม ดู RISK-F05)* |
| **RISK-F02** 🔴 | **คุณภาพ markitdown กับ PDF หลักสูตรจริงยังไม่เคยทดสอบ** — `Architecture` ทดสอบเองไม่ได้ในเซสชันนี้ (ไม่มี Bash และไม่มีไฟล์ตัวอย่าง) · **ที่หลายมหาวิทยาลัยจะเจอ PDF สแกนแน่นอน ซึ่งแปลงไม่ออกถ้าไม่มี OCR** | สูง · REQ-004 (ให้คนกรอกมือ) รับความเสี่ยงนี้ไว้แล้ว **แต่ถ้าแปลงได้แย่เป็นวงกว้าง "กรอกมือ" จะกลายเป็นค่า default และคุณค่าของ AI หายไปทั้งหมด** — จะกลายเป็นระบบกรอกข้อมูลด้วยมือที่มีค่า AI ติดมาเปล่า ๆ | **PRE-F08 — ทดสอบจริง 3 ฉบับก่อนเริ่ม implement** · `conversion_status = 'empty'` กันความล้มเหลวแบบเงียบ (`## Import Rules` ข้อ 2) · `markdown_origin` รองรับ `'markitdown+ocr'` ไว้แล้ว |
| **RISK-F03** ✅ | REQ-002 กับ REQ-007 ขัดกันจนคำนวณไม่ได้ | — | **ปิดแล้ว** — บันทึกเต็มย้ายไป ประวัติ Git (`archive/pre-v3-unify`) (2026-09-21) |
| **RISK-F04** 🔴 | **REQ-009 บล็อกที่ `sb-compass` OQ-15(a1)/(a2)** — `CheckEntitlement` ยังเขียนไม่ได้เพราะ `TFeatureSBPlus` ไม่มีคอลัมน์ feature key แบบ string · ในโค้ดจริงยังเป็น `TODO(BE-007)` (`CompassApiController.cs:302,320`) | สูง · **บล็อก Module J ทั้งก้อน และบล็อกการเปิดให้เด็กใช้ Module H/I-b จริง** (ฟีเจอร์ทำงานได้แต่กั้นสิทธิ์ไม่ได้ = ปล่อยขึ้น production ไม่ได้) | **ไม่ใช่สิ่งที่โมดูลนี้แก้ได้** — ต้องรอ `sb-compass` ปิด OQ-15 · **สิ่งที่โมดูลนี้ทำได้และทำแล้วคือ ย้ายครึ่งหลังบ้าน (F/G/I-a) ออกจากบล็อกนี้ด้วยการตัดสิน D2** |
| **RISK-F05** 🟠 | **`prod.config` เก็บ secret จริงเป็น plaintext ทั้งไฟล์** (รหัส DB ทุกตัว · `token_secret` · LINE `ChannelAccessToken` · Azure `AccountKey`) และ **`Helper/AzureUploadFile.cs:18-21` hardcode Huawei OBS AK/SK ในซอร์สโค้ด** | สูง แต่**เป็นของเดิม ไม่ใช่ของที่โมดูลนี้สร้าง** · ความเสี่ยงที่โมดูลนี้เพิ่มคือ **ถ้าเอา API key ของ `glm-5.2` ไปวางที่เดิม จะขยายพื้นผิวที่เปิดอยู่แล้ว** | **การตัดสิน D1 ลดข้อนี้ไปบางส่วนโดยบังเอิญ** — ~~คีย์อยู่ใน Curriculum Service ไม่ต้องเข้า `prod.config` (PRE-F01)~~ · PRE-F06 ห้ามใช้ `AzureUploadFile` · **ของเดิมยังไม่ถูกแก้ → `security` ต้องเห็นข้อนี้ ไม่ใช่ขอบเขตที่ `Architecture` ปิดได้** · **v13 (2026-09-16) — USER RISK ACCEPTANCE (รูปแบบเดียวกับ OQ-F02 — ไม่ใช่การรับรองของ `Architecture`)**: ผู้ใช้ทราบ warning นี้แล้ว (`prod.config` เป็น plaintext + มีรหัส DB ทุกตัว/`token_secret`/LINE token/Azure `AccountKey` อยู่ก่อน) และตัดสินให้ config ของ Curriculum Service ทั้งหมด — รวม API key `ApiKey` + `Curriculum_DatabaseUrl` — ไปรวมอยู่ `prod.config` เช่นกัน **พื้นผิว plaintext จึงขยายขึ้นตามการตัดสินของผู้ใช้เอง** · `security` ยังมีสิทธิ์ยกขึ้นใหม่ใน audit ครั้งถัดไปถ้าเห็นเหตุผลเฉพาะเจาะจง · hardcode AK/SK ของ `AzureUploadFile.cs:18-21` ยังเป็นของเดิมนอกขอบเขตเช่นเดิม · **v14 (2026-09-16)**: การให้ service แยกพาร์ส `prod.config` เอง (แทน env-injection ของ v13) **ไม่เพิ่มพื้นผิว secret ใหม่** — ไฟล์เดิม · plaintext เดิม · USER RISK ACCEPTANCE ข้างบนครอบครองเหมือนเดิม แต่**เพิ่มความเชื่อมโยงด้าน path ของไฟล์** → RISK-F25 (Minor · ผู้ใช้ตัดสินรับ 2026-09-16) |
| **RISK-F06** 🟡 **ผู้ใช้รับความเสี่ยงเองแล้ว** *(OQ-F02 ปิด 2026-09-02)* | ลิขสิทธิ์/เงื่อนไขการใช้เอกสารหลักสูตร — ผู้ใช้ตัดสินรับความเสี่ยงเอง · บันทึกการตัดสินเต็มย้ายไป ประวัติ Git (`archive/pre-v3-unify`) | — | 🟡 รับความเสี่ยงแล้ว |
| **RISK-F07** 🟡 | เอกสารหลักสูตรยาวเกิน context ของ `glm-5.2` | กลาง · ผลอาจไม่ครบโดยไม่มีอะไรฟ้อง | กติกาแยกเอกสารต่อสาขา + ตัดที่ขอบหัวข้อ + **บังคับ `ai_incomplete` ทุกครั้งที่ต้องตัด** (`## Import Rules` ข้อ 3) |
| **RISK-F08** 🟡→🟠 | **`MapCanonicalSubject` เป็น keyword heuristic ที่มี `TODO` คาอยู่** (`CompassScoreService.cs:290-314`) · 8 ชื่อกลุ่มสาระเป็น**คีย์เชื่อมเดียว**ระหว่างผล AI กับคะแนนเด็ก — AI คืนชื่อนอกชุดนี้แม้แต่ตัวอักษรเดียว กลุ่มนั้นจะหายไป **เงียบ ๆ** · **แย่ลงเมื่อหลายมหาวิทยาลัย** เพราะแต่ละที่เรียกวิชาไม่เหมือนกัน | กลาง-สูง · % ของสาขาจะเพี้ยนโดยไม่มี error และคนตรวจอาจไม่สังเกตเพราะหน้าจอดูปกติ | validate แบบ exact match + **บังคับเก็บ `ai_raw_response` ไว้เสมอแม้ validate ล้ม** เพื่อให้คนแก้ได้เร็ว (`## Import Rules` ข้อ 5) · เงื่อนไขก่อนอนุมัติบังคับให้ทุก `subject` ถูกต้อง |
| **RISK-F09** 🟠 | **Curriculum Service เป็นพื้นผิว operation ใหม่ทั้งหมด** — deploy · monitor · secret · patch · backup | กลาง-สูง · ทีมยังไม่เคยดูแลบริการ Python มาก่อนในสายงานนี้ (ทั้ง Target เป็น .NET ล้วน) | PRE-F02 · เป็นราคาที่ผู้ใช้ยอมจ่ายโดยรู้ตัวเพื่อแลกกับการไม่ผูกงานใหม่เข้ากับ 4.8 ที่กำลังจะถูก migrate |
| **RISK-F10** 🟠 | **สอง codebase ใช้ตารางชุดเดียวกัน** — ถ้าไม่บังคับว่าใครเขียนได้บ้าง จะกลายเป็น schema drift ที่ `check-schema-contract.js` ตรวจยาก เพราะ Data Model เดียวครอบสอง codebase ที่ไม่ได้อยู่ใน repo เดียวกัน | สูง · drift แบบนี้ค้นพบตอน runtime ไม่ใช่ตอน review | `## Database Ownership Boundary` เป็น contract section เต็มรูป · **บังคับที่ระดับ DB grant (PRE-F04) ไม่ใช่พึ่งวินัยของโค้ด** · `qa-engineer` ต้องตรวจทั้งสองฝั่ง · **v11**: ตารางชุดเดียวกันถูกกระจายสองฐาน (`SB_Compass` + `PGGradeDB` read-only) แล้ว — grant ของ PRE-F04/PRE-F10 จึงบังคับทั้งที่อยู่และสิทธิ์พร้อมกัน · **v12 แก้คำของ v11**: ไม่ใช่ "ตารางชุดเดียวกระจายสองฐาน" — `SB_Compass` ครอบตาราง Compass ทุกตัว (31 ตัวใหม่ + 3 ตัวเดิมของ `sb-compass` ที่ runtime-created) ส่วน `PGGradeDB` เหลือเฉพาะตารางเกรด/SB PLUS ที่ไม่ใช่ Compass (ผู้ใช้ยืนยัน 2026-09-16) — grant จึงยังบังคับทั้งที่อยู่และสิทธิ์พร้อมกัน |
| **RISK-F11** 🟡 | **DB credential ของ `PGGradeDB` ไปอยู่เพิ่มอีกที่หนึ่ง** (secret store ของ service ใหม่) | กลาง | PRE-F03/F04 — user แยกที่มีสิทธิ์แคบที่สุดเท่าที่งานต้องใช้ ไม่ใช่ใช้ `root` ร่วมกับของเดิม · **v11**: credential ชุดใหม่ของ `SB_Compass` (`app_kindergarten`) เพิ่มเข้ามาอีกหนึ่งชุด — `PGCompass_Password` วันนี้ยังว่างใน `prod.config` ต้องไม่คงสภาพว่างนี้ไป deploy · **v13 (2026-09-16)**: แหล่งค่า credential ฝั่ง service = คีย์ `Curriculum_DatabaseUrl` ใน `prod.config` (มติรวม config ที่เดียว — ทับคำ "secret store ของ service") · `PGCompass_Password` ผู้ใช้จัดหาแล้ว (ไม่ว่าง) และ `PGCompass_UserID` = `app_academic` — การต่อ connection ยังเปิด (PRE-F10/ISS-F05 — `devops`) |
| **RISK-F12** 🟡 | **`TARGET_SCORE = 75` ไม่มีที่มาเชิงวิชาการ** — เป็นค่าที่เอกสารนี้กำหนดเอง เช่นเดียวกับที่ `sb-compass` มี target/weight ของ 8 สายที่ไม่มีเอกสารอ้างอิงเกณฑ์รับเข้าคณะใด | ต่ำ-กลาง · % ที่เด็กเห็นเป็นตัวเลขที่อธิบายที่มาไม่ได้ถ้ามีคนถาม · ผลลัพธ์ยัง**เรียงลำดับถูก**เสมอเพราะทุกสาขาใช้ค่าเดียวกัน | บันทึกเป็นสมมติฐานอย่างเปิดเผย · เก็บเป็นค่าคงที่ที่มีชื่อ แก้ที่เดียวได้ · ถ้าวันหน้ามีเกณฑ์จริงให้ amend |
| **RISK-F13** 🟡 | **ไม่มีการแยกบทบาทผู้นำเข้ากับผู้อนุมัติ** — คนเดียวอัปโหลดแล้วกดอนุมัติเองได้ ทำให้ REQ-003 เหลือการตรวจชั้นเดียว | กลาง · REQ-003 มีไว้กันไม่ให้ผล AI ถึงเด็กโดยไม่มีใครดู ซึ่งยังบรรลุ แต่กันคนที่ตั้งใจข้ามขั้นไม่ได้ | รอบนี้ยอมรับโดยเจตนา (ทีมงานภายในกลุ่มเล็ก) · บันทึก `imported_by`/`reviewed_by` ทุกแถวเพื่อย้อนกลับได้ · **ถ้าจะเปิดให้คนนอกทีมนำเข้าได้ ต้องกลับมา amend ก่อน** |
| **RISK-F14** 🟡 | **T-Score (REQ-013) ต้องการ `"StddevScore"` ต่อ (ระดับชั้น × กลุ่มสาระ)** — ต้องรอ `sb-compass` implement คอลัมน์นี้ (RISK-F14 เดิม 🔴 ลดเพราะ `sb-compass` ออกแบบครบแล้ว · บันทึกเต็มย้ายไป ประวัติ Git (`archive/pre-v3-unify`)) | — | ติดตามที่ DEP-F09 |
| **RISK-F17** 🟢 **จัดการแล้วด้วย WORD-F01** | ฐานที่ใช้คำนวณ T-Score ไม่ใช่ "นักเรียนทั้งประเทศ" — จัดการด้วยข้อกำหนดถ้อยคำด้านล่าง (WORD-F01) · บันทึกเต็มย้ายไป ประวัติ Git (`archive/pre-v3-unify`) | — | 🟢 จัดการแล้ว |
| **RISK-F15** 🟠 | **ตารางน้ำหนัก `public."TCompassClusterSubjectWeight"` (11×8) และ `public."TCompassClusterRiasecWeight"` (11×6) เป็นข้อเสนอของ `Architecture` เอง ไม่มีแหล่งอ้างอิงเชิงตัวเลขภายนอก** (P-F03) — ต่างจาก 8 ชื่อกลุ่มสาระ/26 กลุ่มคณะที่ยืนยันจากโค้ด/เอกสาร taxonomy ที่ยืนยันแล้ว | กลาง-สูง · ถ้าน้ำหนักผิดสัดส่วน เด็กอาจถูกแนะนำ cluster ที่ไม่ตรงกับความถนัด/ความสนใจจริงอย่างเป็นระบบ (systematic bias) ไม่ใช่แค่รายคน | **OQ-F07 ปิดแล้ว (sign-off 2026-08-31)** — เก็บเป็นตารางแก้ไขได้ (ไม่ hardcode ในโค้ด) เพื่อแก้ทีหลังได้โดยไม่ redeploy · **สถานะ "สมมติฐานไม่มีแหล่งอ้างอิงภายนอก" ยังคงอยู่ต่อไปตาม policy แม้ sign-off แล้ว** — ไม่ใช่ risk ที่ปิดสนิท เพียงได้รับอนุญาตให้ดำเนินการ |
| **RISK-F16** 🟡 🆕 | **`education-pathway-taxonomy-design.md` เป็นเอกสารที่ Claude ช่วยร่างให้ผู้ใช้ ไม่ผ่านสัมภาษณ์ทางการมาก่อน และตัวเลข/เกณฑ์ภายในยังไม่มีการตรวจสอบแหล่งอ้างอิงภายนอกใด ๆ** (ยืนยันจากหัวข้อ I.4 ของเอกสารเอง) — ใช้เป็นฐานสำหรับ 11 cluster, 26 faculty group mapping, และ L2/L3/L3.5/L6 ทั้งหมด | กลาง · ความเสี่ยงกระจายไปทั้ง schema เพราะเป็นฐานเดียวของทุกตารางใหม่ | ผู้ใช้ยืนยันตรง ๆ ว่าต้องการใช้เอกสารนี้เป็น requirement จริงแล้ว (2026-08-31) — **ยอมรับความเสี่ยงนี้ไว้แล้วในระดับนโยบาย** ไม่ใช่สิ่งที่ต้องปิดก่อน implement แต่ `qa-engineer`/`Spec/PO` ควรทราบไว้เป็นบริบทเมื่อพบข้อมูลที่ดูผิดปกติ |
| **RISK-F18** 🟢 **จัดการแล้ว** *(v6 · ปิด v8, 2026-09-02)* | คะแนนจากสองรูปแบบเทียบกันไม่ได้โดยธรรมชาติ — ปิดด้วยการ re-scope ตาม v8 · บันทึกเต็มย้ายไป ประวัติ Git (`archive/pre-v3-unify`) · กติกาที่ใช้อยู่ที่ `## DES-025 — RIASEC Fit Rules` ข้อ 3 | — | 🟢 ปิด |
| **RISK-F19** 🟡 **ลดลงบางส่วน** *(v6 · แก้ไข v8, 2026-09-02)* | schema ของข้อ 6-7 พร้อมแล้ว — ส่วนที่เหลือเป็นงาน implement · บันทึกเต็มย้ายไป ประวัติ Git (`archive/pre-v3-unify`) · สัญญาปัจจุบันที่ `## DES-025` ข้อ 6-7 | — | 🟡 เหลือ implement |
| **RISK-F20** 🟠 🆕 *(v7, 2026-09-02)* | **gate ของ REQ-017 (`## Target Major Rules` ข้อ 2) ผิดง่ายถ้า engineer ลอกนิยาม "ผลล่าสุด" ของ `## RIASEC Fit Rules` ข้อ 7 มาใช้ตรง ๆ** — นิยามนั้นคีย์แค่ (`SchoolID`, `SID`) ไม่รวม `ProgramID` (ถูกของมันเองสำหรับ "ดูผลล่าสุด") แต่ gate ของ REQ-017 ต้องเป็นคนละคำถาม ("เคยทำของสาขานี้ครบหรือยัง") ถ้าเขียนผิดจะกลายเป็น **เช็คว่า "เคยทำ REQ-007 ของสาขาไหนก็ได้" แทนที่จะเช็คสาขาที่กำลังจะตั้งเป็นเป้าหมาย** | สูง · เด็กจะกดตั้งเป้าหมายสาขาที่ยังไม่เคยทำ REQ-007 ของสาขานั้นได้เลย ซึ่งขัด REQ-017 ตรง ๆ และ**ไม่มีอะไรฟ้อง** เพราะระบบไม่ error แค่ปล่อยผ่าน gate ที่ไม่ควรผ่าน | เขียน gate query ของตัวเองตามที่ `## Target Major Rules` ข้อ 2 ระบุ (`WHERE "SchoolID"=@ AND "SID"=@ AND "ProgramID"=@`) **ห้ามเรียกใช้/ลอก query "ผลล่าสุด" ของ RIASEC Fit Rules** · `qa-engineer` ต้องทดสอบเคส "ทำ REQ-007 ของสาขา A แล้ว แต่ยังไม่ได้ตั้ง B เป็นเป้าหมาย" ว่ากด "ตั้ง B" ไม่ได้จริง |
| **RISK-F21** 🟠 🆕 *(v9, 2026-09-15)* | **PK ของตาราง master เป็น int identity แล้ว แต่ทุกอย่างที่มนุษย์/AI/ไฟล์ seed อ้างถึงยังเป็น text code** (`'C1'`, `'FG01'`, `'R'`, `'KMUTT'`, `'SP_UPPER_SCI_MATH'`, `'CR_SWE'`) — มีชั้นแปลง code → Id เกิดขึ้นใหม่ที่ไม่เคยมีในดีไซน์เดิม · **จุดที่พลาดง่ายที่สุดคือ `"FacultyGroupID"` ซึ่ง *ชื่อเดิม* แต่ *ชนิดเปลี่ยน* จาก text code เป็น integer** — โค้ด/prompt/seed ที่ยังใส่ `'FG01'` ลงคอลัมน์นี้จะพังหรือ (แย่กว่า) ถูก cast เงียบ ๆ ในบางเส้นทาง | กลาง-สูง · ถ้า engineer เอา Id ไปใส่ในไฟล์ seed หรือ prompt ของ AI จะผูกกับเลขที่ฐานข้อมูลออกให้ในสภาพแวดล้อมหนึ่ง **แล้วชี้ผิดแถวเงียบ ๆ ในอีกสภาพแวดล้อม** (dev/prod ได้เลขไม่เหมือนกัน) — ไม่มี error ให้เห็น | **กติกาบังคับที่ `## Data Model` v9 note**: code เป็นคีย์ของมนุษย์/seed/AI · Id เป็นคีย์ของฐานข้อมูลเท่านั้น · seed ทุกชุดเขียนเป็น `INSERT ... SELECT ... JOIN` บนคอลัมน์ code · **ห้ามส่ง Id ให้ AI ห้าม hardcode Id ในโค้ด ห้ามใส่ Id ในไฟล์ seed** · `DES-019` ข้อ 5 เปลี่ยนชื่อฟิลด์สัญญา AI เป็น `faculty_group_code` ให้ตรงความจริง · `qa-engineer` ตรวจตรง ๆ ได้ว่ามีเลข Id โผล่ใน seed/prompt/โค้ดหรือไม่ |
| **RISK-F22** ✅ **ปิดแล้ว (v11, 2026-09-16)** | ~~drift เรื่องที่อยู่ฐานข้อมูล~~ — reconcile แล้ว · บันทึกเต็มย้ายไป ประวัติ Git (`archive/pre-v3-unify`) · กติกาปัจจุบันที่ `## DES-018 — Database Ownership Boundary` | — | ✅ ปิด |
| **RISK-F23** 🟠 🆕 *(v11, 2026-09-16)* | **โค้ด Compass ทุกจุดยังใช้ `PGGradeDBEntities` กับตารางที่อยู่ใน `SB_Compass`** (`CompassClusterService.cs:29` · `CompassRiasecService.cs:28` · และ **`CompassRankingService.cs:33` ฝั่ง `sb-compass` ที่จะสร้าง `TCompassLevelSubjectStat` ผิดฐาน** — ยืนยันจากไฟล์จริง) — ถ้าตารางถูกสร้าง/seed ใน `SB_Compass` ตาม bootstrap แต่โค้ดยังเขียน/อ่านสวนไป `PGGradeDB` จะเกิด **split-brain: ตารางว่างใน `SB_Compass` ขณะที่ข้อมูลผู้ใช้ทดสอบไปกองใน `PGGradeDB`** โดยไม่มี error ให้เห็น | กลาง-สูง · ทิศทางผิดแบบเงียบทั้งรอบทดสอบ | PRE-F10 — เปลี่ยน connection ของโค้ดตาราง Compass ทั้งสองโมดูลก่อน implement ถัดจากนี้ · `qa-engineer` ตรวจได้ตรง ๆ ว่า read/write ตาราง `TCompass*` ชี้ `SB_Compass` และ `PGGradeDBEntities` ถูกใช้เฉพาะตารางเกรด |
| **RISK-F24** 🔴 🆕 *(v11, 2026-09-16 — design gap ของ ISS-F03 · คำถามปิดหมดแล้ว เหลือ implement)* | **Module K ผลิตคะแนนไม่ได้จนกว่า 4 เงื่อนไขจะครบ**: โค้ดจริงกันไว้แล้วว่า `TryGetCreditPercentile` คืน `false` เสมอ + `CompositeMean`/`CompositeSd` ไม่มีแหล่งเก็บ → `AcademicFit` เป็น `NULL` ทุกกลุ่มสาระ · สองตารางน้ำหนักยังว่าง (ค่าที่ sign-off เดิม 2026-08-31 ไม่เคยถูกบันทึกไว้ที่ใด) → `InterestFit` เป็น `NULL` ทุก cluster · รวมกันทุกรอบคำนวณลง `ScoreBasis = 'none'` | สูง · ฟีเจอร์หลักของ REQ-011/REQ-013 ยังไม่มีทางให้ผลจริงแก่นักเรียน | **คำถามปิดครบแล้ว (2026-09-16 — ผู้ใช้มอบสิทธิ์ค่าน้ำหนัก OQ-F18 + เลือกทางเลือก A ขยายตาราง OQ-F19)** · เหลือ **implement 4 ชิ้น**: PRE-F09 (`"StddevScore"`) · PRE-F10 (connection) · seed §4a (ค่าพร้อม) · รอบ amend + batch คอลัมน์ credit/composite ฝั่ง `sb-compass` ตาม §1a (ทิศทางอนุมัติแล้ว) · **ห้าม engineer เดาค่าน้ำหนักหรือเขียน credit distribution เองทุกกรณี** — ค่าและสูตรมีครบในเอกสารแล้ว |
| **RISK-F25** 🟡 Minor 🆕 *(v14, 2026-09-16 — accepted by user decision ผู้ใช้ตัดสินรับเอง)* | **file-path coupling ของ `prod.config`** — v14 ให้ Curriculum Service แยกพาร์ส `ClassOnlineWeb/prod.config` เอง จึงต้องเข้าถึงไฟล์นั้นได้จากที่ deploy · ที่ deploy ของ service (PRE-F02) ยังเปิด — ถ้า deploy นอกเครื่องที่ repo `ClassOnlineWeb` อยู่ ต้องมีสำเนาไฟล์ที่ sync และชี้ด้วย `CURRICULUM_PROD_CONFIG_PATH` ไม่งั้น service บูตแบบไม่มีค่า config ทั้งชุด (degrade แบบมี warning — ไม่ล้ม แต่ Module F เรียก AI/ต่อฐานไม่ได้จนไฟล์กลับมา) | ต่ำ · service บูตได้เสมอแม้ไฟล์หาย (ฟิลด์ว่าง = `/readyz` รายงานไม่ครบ ไม่มีการเดาค่า) · ผู้ใช้ตัดสินรับข้อจำกัด operation นี้เอง 2026-09-16 | mitigation = **`CURRICULUM_PROD_CONFIG_PATH`** (env override สำหรับกรณี path default resolve ไม่ได้) · พื้นผิว secret **ไม่เพิ่ม**จาก v13 — ไฟล์เดิม plaintext เดิม (RISK-F05 ครอบครอง) · `devops` ยืนยัน path resolve ได้จริงก่อน deploy (ส่วนหนึ่งของ PRE-F01/PRE-F02) · **หมายเหตุเลข**: F23 ถูกใช้แล้วตั้งแต่ v11 (split-brain connection) จึงเลขข้ามมาที่ F25 |
| **DEP-F01** | Module E ต้องเสร็จก่อน Module H **และก่อน Module K** | — | `## Modules` |
| **DEP-F02** | Module F → G → I-a ตามลำดับ | — | `## Modules` |
| **DEP-F03** | Module H ต้องเสร็จก่อน I-b · I-a ต้องเสร็จก่อน I-b · **Module K ต้องเสร็จก่อน Module H** (เปลี่ยนจากรอบที่ 1 ที่ Module H ผูกกับ `CompassPathCatalog` ตรง ๆ ไม่ต้องรอโมดูลคำนวณแยก) | — | `## Modules` |
| **DEP-F04** | Module H และ I-b เปิดใช้จริงไม่ได้จนกว่า Module J เสร็จ ซึ่งรอ `sb-compass` OQ-15 | — | RISK-F04 |
| **DEP-F05** | **Module E แตะไฟล์เดียวกับที่ `sb-compass` Phase 1 กำลัง implement อยู่** (`CompassScoreService.cs`, `CompassApiController.cs`) | — | ต้องประสานลำดับกับ `sb-compass` · `Plan` ต้องเห็นข้อนี้ตอนวางแผน |
| **DEP-F06** | ไม่ต้องรัน `setup` agent กับ `ClassOnlineWeb` (ระบบมีอยู่แล้ว) **แต่ Curriculum Service เป็นโปรเจกต์ใหม่จริง ๆ** ที่ต้องตั้งจากศูนย์ | — | PRE-F02 · `setup` agent รู้จักแต่ stack Next.js/Prisma จึงใช้กับ service Python นี้ไม่ได้ตรง ๆ |
| **DEP-F07** | **Module K ขึ้นกับการ implement ข้ามโมดูลที่ยังไม่เสร็จ** (RISK-F14 — การตัดสินใจและงานออกแบบปิดหมดแล้วทั้งสองฝั่ง เหลือแค่การสร้างคอลัมน์ + คำนวณจริงที่ `sb-compass` Module C) — เป็น dependency ด้านลำดับงาน ไม่ใช่ technical blocker ภายในโมดูลนี้เอง | — | RISK-F14, DEP-F09, PRE-F09 · `Plan` ควรวาง Module K เป็น phase ที่แยกอิสระจาก F/G/H/I-a/I-b ไม่ให้ถ่วงงานที่เดินได้ · **และต้องประสานลำดับกับ `plan.md` ของ `sb-compass` (Module C) ข้ามโมดูล** |
| **DEP-F08** ✅ | ~~`sb-compass REQ-005`/`REQ-007` ยังไม่ถูกแก้ให้สอดคล้องกับ 11 cluster~~ — ปิดแล้ว (ถอดตาม trigger ของ `sb-compass` REQ-018) · บันทึกเต็มย้ายไป ประวัติ Git (`archive/pre-v3-unify`) | — | ✅ ปิด |
| **DEP-F09** 🟢 **ออกแบบครบ + คำถามเปิดปิดหมด เหลือ implement** | **ตาราง `public."TCompassLevelSubjectStat"` (พร้อมคอลัมน์ `"StddevScore"`) ยังไม่เคยถูกสร้างในฐานข้อมูลใด ๆ เลย แต่งานออกแบบปิดครบทั้งสองฝั่งแล้ว (2026-08-31)**: ✅ `sb-compass REQ-017` (requirement) · ✅ `sb-compass/design.md` **Contract Version 8** — DDL + `## National Stats Batch Rules` § `"StddevScore"` (สูตร population · กติกา `NULL` vs `0` · กับดัก `EnsureTables` · **ไม่ต้อง migration**) · ✅ กติกา fallback ฝั่งผู้บริโภคเขียนครบใน `## Cluster Determination Rules` ข้อ 2 ของเอกสารนี้แล้ว · ✅ **`sb-compass OQ-18` ปิดแล้ว** — population stddev · `MIN_N_FOR_STDDEV = 30` · ⬜ เหลืออย่างเดียว: **implement จริง** (แก้ `EnsureTables` ให้สร้างตารางด้วยชื่อ/DDL ใหม่ + batch + recompute `?limit=0`) ที่ `sb-compass` Module C | — | RISK-F14, PRE-F09 · **ไม่มีคำถามเปิดค้างแล้วทั้งสองฝั่ง** · **สิ่งที่ยังบล็อกคือตารางต้องถูกสร้างจริงก่อน Module K จะรันได้** (เขียนโค้ดได้แล้ว) |

### Table Naming Convention — ปิดแล้ว ตัวเลือก B (OQ-F10, ปิดแล้ว 2026-08-31 v5)

> **ข้อเท็จจริงเปรียบเทียบ + ตัวเลือก A/B/C ที่เคยพิจารณาและเหตุผลเต็มของการปิด ย้ายไปเก็บที่
> ประวัติ Git (`archive/pre-v3-unify`) แล้ว** ตาม มาตรฐานคลังความรู้

**ผลการปิด**: **27 ตารางใหม่ของโมดูลนี้ → `public."TCompassXxx"` + คอลัมน์ `"PascalCase"` +
index `"IX_..."`/`"UX_..."`** ทั้งหมด (ตรงกับ 3 ตารางเดิมของ `sb-compass` ที่เปลี่ยนไปก่อนหน้านี้แล้ว
ใน Contract Version 8 — ไม่มีตาราง snake_case เหลืออยู่ใน `PGGradeDB` อีกต่อไป) · DDL เต็มอยู่ที่
`## Data Model` · กฎ "ทุก query ต้อง quote ชื่อตาราง/คอลัมน์เสมอ" อยู่ที่ `## Database Ownership
Boundary` § กฎการ quote identifier · `backend-engineer` สร้างตารางตามชื่อใหม่ได้ทันที

---

### WORD-F01 — ข้อกำหนดถ้อยคำของ T-Score ที่แสดงต่อนักเรียน (ผู้ใช้ยืนยัน 2026-08-31)

**สถานะ: เป็นข้อกำหนด ไม่ใช่คำแนะนำ** — เกิดจากการที่ผู้ใช้ปิด RISK-F17/`sb-compass` RISK-09 ด้วย
ทางเลือก **"ปรับคำพูดให้ตรงความจริง"** · เป็นคู่แฝดของ **`sb-compass/design.md` → WORD-01**
(ข้อกำหนดเดียวกัน เขียนไว้ทั้งสองโมดูลเพราะทั้งสองฝั่งมีหน้าจอที่แสดงค่าจากฐานข้อมูลชุดนี้)

| | รายละเอียด |
|---|---|
| **ห้ามใช้** | ถ้อยคำที่สื่อว่าเทียบกับ**นักเรียนทั้งประเทศ** — "เทียบกับทั้งประเทศ" · "ระดับประเทศ" · "ทั่วประเทศ" · "อันดับของประเทศ" หรือคำที่ให้ความหมายเดียวกัน · **รวมถึงคำอธิบาย T-Score ใน REQ-013 ที่ `requirement.md` เขียนว่า "เทียบระดับประเทศ"** |
| **ให้ใช้แทน** | ถ้อยคำที่สื่อว่าเทียบกับ **ฐานข้อมูลนักเรียนในระบบ SchoolBright** · **ถ้อยคำสุดท้ายเป็นของ `UX/UI`** — เอกสารนี้กำหนดเฉพาะ *ความหมายที่ต้องสื่อ* ไม่ได้เขียน copy ให้ |
| **ครอบจุดไหนในโมดูลนี้** | ทุกที่ที่ T-Score หรือผลที่ได้จากมันปรากฏต่อนักเรียน — หน้าผลจัดอันดับ 11 cluster (Module K/H) · ข้อความอธิบายว่าคะแนนนี้คืออะไร · tooltip/คำอธิบายประกอบ |
| **ใครทำ** | `UX/UI` (copy) + `frontend-engineer` (นำไปใช้) · `Spec/PO` ตรวจว่าไม่อ้างเกินฐานข้อมูลจริง |
| **ไม่ใช่งานของใคร** | **ไม่ใช่ `backend-engineer`** — ไม่เปลี่ยนสูตร ชื่อคอลัมน์ หรือ payload · เป็นชั้นแสดงผลล้วน ๆ |

**ผลต่อ `requirement.md` ของโมดูลนี้**: REQ-013 ใช้คำว่า "เทียบระดับประเทศ" อยู่ —
**เอกสารนี้ไม่แก้ `requirement.md` เอง** (ไม่ใช่ไฟล์ของ `Architecture`) · บันทึกไว้ให้
`Spec/PO` ปรับถ้อยคำใน REQ-013 ให้ตรงกับข้อกำหนดนี้ในรอบถัดไป —
**เป็นการแก้ถ้อยคำให้ตรงความจริง ไม่ใช่การเปลี่ยนกติกาทางธุรกิจ**

---

---

## DES-001 — **needs new service**

- **Traces:** REQ-001
- **Rule:** **DES-001** | REQ-001 | **needs new service**

---

## DES-002 — **needs new dependency (external AI) · feasible-with-risk**

- **Traces:** REQ-002
- **Rule:** **DES-002** | REQ-002 | **needs new dependency (external AI) · feasible-with-risk**

---

## DES-003 — **straightforward (ใน service ใหม่)**

- **Traces:** REQ-003
- **Rule:** **DES-003** | REQ-003 | **straightforward (ใน service ใหม่)**

---

## DES-004 — **straightforward**

- **Traces:** REQ-004
- **Rule:** **DES-004** | REQ-004 | **straightforward**

---

## DES-005 — **straightforward**

- **Traces:** REQ-005
- **Rule:** **DES-005** | REQ-005 (แก้ไข 2026-08-31 โดย REQ-011) | **straightforward**

---

## DES-006 — **straightforward — ไม่เปลี่ยนจากรอบที่ 1**

- **Traces:** REQ-006
- **Rule:** **DES-006** | REQ-006 | **straightforward — ไม่เปลี่ยนจากรอบที่ 1**

---

## DES-007 — **straightforward — เปลี่ยนกลไกจากแกนพฤติกรรมที่ออกแบบเอง (8 แกน) เป็น RIASEC มาตรฐาน (6 มิติ)**

- **Traces:** REQ-007
- **Rule:** **DES-007** | REQ-007 (แทนที่ทั้งหมด 2026-08-31 โดย REQ-012) | **straightforward — เปลี่ยนกลไกจากแกนพฤติกรรมที่ออกแบบเอง (8 แกน) เป็น RIASEC มาตรฐาน (6 มิติ)**

---

## DES-008 — **straightforward — ไม่เปลี่ยนจากรอบที่ 1 ยกเว้นชื่อคอลัมน์อ้างอิง**

- **Traces:** REQ-008
- **Rule:** **DES-008** | REQ-008 | **straightforward — ไม่เปลี่ยนจากรอบที่ 1 ยกเว้นชื่อคอลัมน์อ้างอิง**

---

## DES-009 — 🔴 **blocked — ไม่เปลี่ยนจากรอบที่ 1**

- **Traces:** REQ-009
- **Rule:** **DES-009** | REQ-009 | 🔴 **blocked — ไม่เปลี่ยนจากรอบที่ 1**

---

## DES-010 — **straightforward — ไม่เปลี่ยนจากรอบที่ 1**

- **Traces:** REQ-010
- **Rule:** **DES-010** | REQ-010 | **straightforward — ไม่เปลี่ยนจากรอบที่ 1**

---

## DES-011 — **straightforward — schema ล้วน ไม่กระทบ backend logic อื่น**

- **Traces:** REQ-011
- **Rule:** **DES-011** | REQ-011 | **straightforward — schema ล้วน ไม่กระทบ backend logic อื่น**

