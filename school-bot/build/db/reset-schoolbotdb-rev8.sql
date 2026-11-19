-- =============================================================================
-- reset-schoolbotdb-rev8.sql — ล้างและสร้าง SchoolBot DB ใหม่ตาม baseline Rev8 (tenant = OrgId)
--
-- !!! คำเตือน: ไฟล์นี้ทำลายข้อมูลทั้งหมดในตาราง SchoolBot* ของ DB ที่รัน (DROP TABLE) ย้อนกลับไม่ได้นอกจาก restore backup !!!
--     ข้อมูลที่หาย: license, binding เครื่อง Desktop, session, project, CourseRun, คะแนน, หลักสูตรกลาง, คลังข้อสอบ, release ทั้งหมด
--
-- ที่มา: ADR knowledge/school-bot/build/architecture/adr-bridge-tenant-001.md Rev 7 (AD-15, AD-21..AD-41, §4.1–4.4)
-- ฐานเดิม: knowledge/school-bot/build/db/schoolbot_db.sql Rev7 (32 ตาราง PK-only) + target INF/Migrations/002_lesson_import_source.sql
--          + 2 ตาราง Lesson Missions ที่มีในโค้ดแต่ไม่มีใน Rev7 (SchoolBotDbContext.cs:221-244, entity SchoolBotLessonMission*.cs)
-- เขียนโดย arch 2026-11-18 · สถานะ: ร่าง รอผู้ใช้/DBA review · arch ไม่ได้รันไฟล์นี้
--
-- ลำดับ env: dev → staging (ถ้ามี) → prod · ห้ามข้าม · รันทีละ env หลังผ่านขั้นก่อนหน้าครบ
-- ขั้นตอนต่อ env:
--   1. รัน reset-schoolbotdb-rev8-precheck.sql บันทึกผลลง runbook — ถ้าพบการใช้งานจริง ให้หยุดและถามผู้ใช้
--   2. สำรองข้อมูลก่อนเสมอ แม้ตกลงแล้วว่าล้างได้ (ห้ามพิมพ์รหัสผ่านใน command line — ใช้ ~/.pgpass หรือ PGPASSFILE):
--        pg_dump --host=<HOST> --port=<PORT> --username=<USER> --dbname=<SCHOOLBOT_DB> \
--                --schema=public --table='public."SchoolBot*"' \
--                --format=custom --file=schoolbot-before-rev8-<ENV>-<YYYYMMDD>.dump
--      ตรวจไฟล์ได้ด้วย: pg_restore --list schoolbot-before-rev8-<ENV>-<YYYYMMDD>.dump
--   3. รันไฟล์นี้ทั้งไฟล์ (psql -v ON_ERROR_STOP=1 -f reset-schoolbotdb-rev8.sql) — ส่วน DROP/CREATE อยู่ใน transaction เดียว
--   4. ดูผลส่วน VERIFY ท้ายไฟล์ (รันหลัง COMMIT) ทุกข้อต้องเป็น ok
--   5. deploy backend ที่ entity/DbContext/DatabaseSelfCheck ตรงกับ Rev8 แล้วรัน DatabaseSelfCheck
--   6. Desktop ที่เคย activate ใน env นั้นต้อง activate ใหม่ด้วย license ใหม่ขององค์กร (entitlement เก่าใช้ไม่ได้)
--   ไม่มี seed: หลักสูตรกลางล้างทิ้งไม่ต้องสร้างกลับ (AD-24); TAdmin ทุกคนมีสิทธิ์เต็มเหมือนเดิม ไม่มีตาราง role ของ TAdmin (AD-25)
--   หลังรัน TAdmin สร้างองค์กร/license/หลักสูตรผ่านหน้าจอ
--   แนะนำทดลองรันบน PostgreSQL ว่างในเครื่อง local ก่อน dev ครั้งแรก เพราะยังไม่มีใครรันสคริปต์นี้
--
-- กติกา schema (ผู้ใช้ตัดสิน):
--   - PRIMARY KEY อย่างเดียว ไม่มี FOREIGN KEY / UNIQUE / CHECK (คงแนวคำสั่งผู้ใช้ 2026-10-26 และ AD-21) — กฎไม่ซ้ำ/การอ้างอิงบังคับในโค้ด
--   - มี index ธรรมดา (non-unique) บน OrgId และคอลัมน์ค้นหาหลัก
--   - ไม่มีคอลัมน์ SchoolId ใน SchoolBot DB อีกต่อไป ทุกตาราง tenant ใช้ "OrgId"; เนื้อหากลาง/ระดับระบบใช้ "OrgId" NULL
--   - SchoolBrightId อยู่ที่ SchoolBotOrganization ที่เดียว
--   - คอลัมน์ audit (IsDelete, CreateBy, CreateDate, UpdateBy, UpdateDate) คงแบบ Rev7; ตาราง Lesson Missions คงรูปตามโค้ด (ไม่มี audit)
--   - ไม่สร้าง role และไม่กำหนดสิทธิ์ฐานข้อมูล (เหมือน Rev7)
--
-- TODO ที่ยังสรุปไม่ได้ (ไม่เดา — ต้องปิดก่อนรันใน prod):
--   TODO-1 SchoolBotLicense."SchoolName": คงไว้ตาม Rev7 แต่ซ้ำกับ SchoolBotOrganization."Name" — ตัดออกหรือคงเป็นชื่อที่พิมพ์บน license (build)
--   TODO-2 SchoolBotSession: คอลัมน์ใหม่ "IdentityProvider", "FamilyKey", "RotatedAt" เป็นข้อเสนอเพื่อ refresh rotation ของ standalone
--          (ADR §3.7) และค่า "ProfileKind" ของบัญชี standalone ('sb_student'/'sb_staff'?) — build ต้องยืนยัน
--   TODO-8 SchoolBotOrgBindingHistory."ActorAdminId": ความยาว/รูปแบบ AdminId ของ TAdmin (ใช้ varchar(64) ตาม SchoolBotSession."LegacyAdminId") (build)
--   TODO-9 "CreateBy"/"UpdateBy" เป็น integer ตาม Rev7 (sEmp/sId) — ใช้กับ SchoolBotUserId ของ standalone ได้ แต่เก็บ AdminId (string)
--          ของ TAdmin ไม่ได้ → การกระทำของ TAdmin บันทึกผ่าน SchoolBotAuditEvent."Actor" / "ActorAdminId" (varchar) แทน (build)
--   TODO-11 ค่า SchoolBotLevel."MasterCode" ที่ใช้จริง: เฟสแรกรองรับแค่ ป.1–6 = 211–216 (AD-39) ซึ่งอนุมานจากโค้ด SB
--           ต้องยืนยันด้วย SELECT DISTINCT "MasterCode","SubLevel" FROM "TSubLevel" บน DB SchoolBright จริงก่อน TAdmin สร้าง Level (ADR §4.3)
--
-- TODO ที่ปิดแล้วใน ADR Rev 6 (คงหมายเลขไว้เพื่ออ้างอิง):
--   TODO-3 ปิด (AD-34): ตัด SchoolBotLevelMapping — map ผ่าน SchoolBotLevel."MasterCode" = TSubLevel.MasterCode
--   TODO-5 ปิด (AD-31): ครูแก้ Level ด้วยมือได้ทั้ง 2 โหมด — SchoolBotLearnerLevel."Source" = manual ชนะค่าจาก provider
--   TODO-6 ปิด (AD-32): รหัสผ่านขั้นต่ำ 6 ตัว + ล็อกเมื่อผิดหลายครั้ง; hash เสนอ PBKDF2-HMAC-SHA256 (ADR §3.7)
--   TODO-7 ปิด (AD-28): ไม่มี UNIQUE เลย — กฎไม่ซ้ำบังคับในโค้ดด้วย lock (ADR §4.1); เป็น risk ที่ยอมรับ (R-14)
--   TODO-10 ปิด (AD-33, AD-40): เทอมใช้รูป SB — "AcademicYear" = ปี พ.ศ. (เช่น 2569), "TermCode" = '1' (16 พ.ค.–31 ต.ค.) / '2' (1 พ.ย.–31 มี.ค.)
--   TODO-4 ปิด (AD-36, ADR Rev 7): SchoolBotAssignment มอบหมายรายหลักสูตร/รายบทเรียน, union กลุ่ม+รายคน, เห็นเฉพาะที่มอบหมาย
-- =============================================================================

-- บรรทัดถัดไปเป็นคำสั่งของ psql (ให้หยุดทันทีเมื่อ error) — ถ้ารันผ่าน client อื่น (DBeaver/pgAdmin) ให้ลบบรรทัดนี้
-- และตรวจว่า client รันทั้งไฟล์เป็น script เดียวที่หยุดเมื่อ error
\set ON_ERROR_STOP on

BEGIN;

-- #############################################################################
-- PART A — DROP ตาราง SchoolBot ทั้งหมด (รายชื่อชัดเจน ไม่ใช้ pattern เพื่อไม่ลบตารางอื่นโดยไม่ตั้งใจ)
-- ทั้ง Rev7 (32), Lesson Missions (2) และตาราง Rev8 (เผื่อรันซ้ำ)
-- #############################################################################

DROP TABLE IF EXISTS
    public."SchoolBotLicense",
    public."SchoolBotLicenseBinding",
    public."SchoolBotRelease",
    public."SchoolBotIdempotency",
    public."SchoolBotAuditEvent",
    public."SchoolBotSession",
    public."SchoolBotStaffRole",
    public."SchoolBotProject",
    public."SchoolBotProjectRevision",
    public."SchoolBotLevel",
    public."SchoolBotLevelPromotionPolicy",
    public."SchoolBotCurriculum",
    public."SchoolBotLesson",
    public."SchoolBotMission",
    public."SchoolBotCriteria",
    public."SchoolBotActivity",
    public."SchoolBotQuestionBank",
    public."SchoolBotCourseRun",
    public."SchoolBotScoringPolicy",
    public."SchoolBotCourseRunActivity",
    public."SchoolBotSubmission",
    public."SchoolBotGradingJob",
    public."SchoolBotAssessment",
    public."SchoolBotAttempt",
    public."SchoolBotRetakeGrant",
    public."SchoolBotGradeSlot",
    public."SchoolBotScoreMapping",
    public."SchoolBotScorePreview",
    public."SchoolBotScorePreviewItem",
    public."SchoolBotScoreExport",
    public."SchoolBotScoreOutbox",
    public."SchoolBotLevelProposal",
    public."SchoolBotLessonMissionAccessEvent",
    public."SchoolBotLessonMissionAttempt",
    public."SchoolBotOrganization",
    public."SchoolBotOrgBindingHistory",
    public."SchoolBotOrgPolicy",
    public."SchoolBotUser",
    public."SchoolBotUserCredential",
    public."SchoolBotUserRole",
    public."SchoolBotTerm",
    public."SchoolBotGroup",
    public."SchoolBotGroupMember",
    public."SchoolBotGroupTeacher",
    public."SchoolBotLearnerLevel",
    public."SchoolBotAssignment";


-- #############################################################################
-- PART B — Section 000: องค์กร (ใหม่ใน Rev8) — 3 ตาราง
-- ADR §4.2 · AD-2, AD-7, AD-18..AD-23, AD-26 · ไม่มีตาราง role ของ TAdmin (AD-25)
-- #############################################################################

-- SchoolBotOrganization — แกน tenant ของทุกตาราง · ไม่มีการลบ (AD-18) จึงไม่มี "IsDelete"
-- สถานะ: สร้างแล้ว IsSchoolBotEnabled=false; เปิดได้เมื่อมี license active (บังคับในโค้ด)
-- license หมดอายุ/ถูก revoke: องค์กรยังเปิดค้าง ทุกคำสั่งได้ LICENSE_REQUIRED จนกว่าจะต่อ license (AD-22)
-- ผูกโรงเรียน SB อื่นได้เฉพาะเมื่อยังไม่มีข้อมูลการเรียน — ตรวจด้วย query HasLearningData (ADR §4.2, AD-26, AD-29)
-- นับแบบกว้าง: รวมแถวที่ IsDelete=true / ยกเลิกแล้ว (ไม่กรอง IsDelete/Status/Lifecycle)
--   SELECT EXISTS (SELECT 1 FROM public."SchoolBotAttempt"                  WHERE "OrgId" = :org_id)
--       OR EXISTS (SELECT 1 FROM public."SchoolBotLessonMissionAttempt"     WHERE "OrgId" = :org_id)
--       OR EXISTS (SELECT 1 FROM public."SchoolBotLessonMissionAccessEvent" WHERE "OrgId" = :org_id)
--       OR EXISTS (SELECT 1 FROM public."SchoolBotSubmission"               WHERE "OrgId" = :org_id)
--       OR EXISTS (SELECT 1 FROM public."SchoolBotAssessment"               WHERE "OrgId" = :org_id)
--       OR EXISTS (SELECT 1 FROM public."SchoolBotScorePreview"             WHERE "OrgId" = :org_id)
--       OR EXISTS (SELECT 1 FROM public."SchoolBotRetakeGrant"              WHERE "OrgId" = :org_id)
--       OR EXISTS (SELECT 1 FROM public."SchoolBotLearnerLevel"             WHERE "OrgId" = :org_id)
--       OR EXISTS (SELECT 1 FROM public."SchoolBotProject"                  WHERE "OrgId" = :org_id)
--       OR EXISTS (SELECT 1 FROM public."SchoolBotCourseRun"                WHERE "OrgId" = :org_id)
--       OR EXISTS (SELECT 1 FROM public."SchoolBotAssignment"               WHERE "OrgId" = :org_id) AS "HasLearningData";
CREATE TABLE public."SchoolBotOrganization" (
    "OrgId" integer GENERATED ALWAYS AS IDENTITY (START WITH 1 INCREMENT BY 1 MINVALUE 1 MAXVALUE 2147483647 NO CYCLE) NOT NULL,
    "Name" varchar(200) NOT NULL,
    "OrgType" varchar(16) NOT NULL,                       -- school | company | other
    "SchoolBrightId" integer NULL,                         -- NCompany ของ SchoolBright; NULL = standalone
    "DirectorySource" varchar(16) NOT NULL,                -- schoolbright | standalone
    "IsSchoolBotEnabled" boolean NOT NULL DEFAULT false,
    "DisabledReason" varchar(32) NULL,                     -- manual | unbound | (อื่นๆ ตามโค้ด)
    "CreateBy" integer NULL DEFAULT NULL,
    "CreateDate" timestamptz NULL DEFAULT NULL,
    "UpdateBy" integer NULL DEFAULT NULL,
    "UpdateDate" timestamptz NULL DEFAULT NULL,
    CONSTRAINT "PK_SchoolBotOrganization" PRIMARY KEY ("OrgId")
);
CREATE INDEX "IX_SchoolBotOrganization_SchoolBrightId" ON public."SchoolBotOrganization" ("SchoolBrightId");
CREATE INDEX "IX_SchoolBotOrganization_IsSchoolBotEnabled_Name" ON public."SchoolBotOrganization" ("IsSchoolBotEnabled", "Name");

-- SchoolBotOrgBindingHistory — audit การผูก/เลิกผูกโรงเรียน SB (append-only)
CREATE TABLE public."SchoolBotOrgBindingHistory" (
    "SchoolBotOrgBindingHistoryId" integer GENERATED ALWAYS AS IDENTITY (START WITH 1 INCREMENT BY 1 MINVALUE 1 MAXVALUE 2147483647 NO CYCLE) NOT NULL,
    "OrgId" integer NOT NULL,
    "SchoolBrightId" integer NOT NULL,
    "Action" varchar(16) NOT NULL,                         -- bind | unbind
    "ActorAdminId" varchar(64) NOT NULL,
    "Reason" varchar(1000) NULL,
    "OccurredAt" timestamptz NOT NULL,
    "IsDelete" boolean NOT NULL DEFAULT false,
    "CreateBy" integer NULL DEFAULT NULL,
    "CreateDate" timestamptz NULL DEFAULT NULL,
    "UpdateBy" integer NULL DEFAULT NULL,
    "UpdateDate" timestamptz NULL DEFAULT NULL,
    CONSTRAINT "PK_SchoolBotOrgBindingHistory" PRIMARY KEY ("SchoolBotOrgBindingHistoryId")
);
CREATE INDEX "IX_SchoolBotOrgBindingHistory_OrgId" ON public."SchoolBotOrgBindingHistory" ("OrgId");
CREATE INDEX "IX_SchoolBotOrgBindingHistory_SchoolBrightId" ON public."SchoolBotOrgBindingHistory" ("SchoolBrightId");

-- SchoolBotOrgPolicy — กฎรายองค์กรเฟสแรก: โควตาบัญชีรวมทั้งองค์กร ใช้เฉพาะ standalone (AD-20)
-- กฎ username/password ยังไม่ทำ (AD-14) จะเพิ่มคอลัมน์ด้วย migration ภายหลัง
CREATE TABLE public."SchoolBotOrgPolicy" (
    "SchoolBotOrgPolicyId" integer GENERATED ALWAYS AS IDENTITY (START WITH 1 INCREMENT BY 1 MINVALUE 1 MAXVALUE 2147483647 NO CYCLE) NOT NULL,
    "OrgId" integer NOT NULL,
    "MaxAccounts" integer NULL,                            -- NULL = ไม่จำกัด · นับเฉพาะ SchoolBotUser ที่ Status=active และไม่ถูกลบ;
                                                           -- ลดต่ำกว่าที่มีอยู่: บัญชีเดิมใช้ต่อได้ แต่สร้าง/เปิดเพิ่มไม่ได้ (AD-35)
    "IsDelete" boolean NOT NULL DEFAULT false,
    "CreateBy" integer NULL DEFAULT NULL,
    "CreateDate" timestamptz NULL DEFAULT NULL,
    "UpdateBy" integer NULL DEFAULT NULL,
    "UpdateDate" timestamptz NULL DEFAULT NULL,
    CONSTRAINT "PK_SchoolBotOrgPolicy" PRIMARY KEY ("SchoolBotOrgPolicyId")
);
CREATE INDEX "IX_SchoolBotOrgPolicy_OrgId" ON public."SchoolBotOrgPolicy" ("OrgId");


-- #############################################################################
-- PART B — Section 001: Base, License, Release, Idempotency, Audit (5 ตาราง, จาก Rev7 Section 001)
-- เปลี่ยน: "SchoolId" → "OrgId"
-- #############################################################################

-- SchoolBotLicense — ผูกองค์กร (D8)
CREATE TABLE public."SchoolBotLicense" (
    "SchoolBotLicenseId" integer GENERATED ALWAYS AS IDENTITY (START WITH 1 INCREMENT BY 1 MINVALUE 1 MAXVALUE 2147483647 NO CYCLE) NOT NULL,
    "SchoolName" varchar(200) NOT NULL,                    -- TODO-1
    "KeyHash" varchar(64) NOT NULL,
    "KeyHint" varchar(32) NOT NULL,
    "ExpiresAt" timestamptz NOT NULL,
    "RevokedAt" timestamptz NULL,
    "CurrentBindingId" integer NULL,
    "BindingEpoch" integer NOT NULL,
    "AllowedNextJkt" varchar(64) NULL,
    "IsDelete" boolean NOT NULL DEFAULT false,
    "CreateBy" integer NULL DEFAULT NULL,
    "CreateDate" timestamptz NULL DEFAULT NULL,
    "UpdateBy" integer NULL DEFAULT NULL,
    "UpdateDate" timestamptz NULL DEFAULT NULL,
    "OrgId" integer NOT NULL,
    CONSTRAINT "PK_SchoolBotLicense" PRIMARY KEY ("SchoolBotLicenseId")
);
CREATE INDEX "IX_SchoolBotLicense_OrgId" ON public."SchoolBotLicense" ("OrgId");
CREATE INDEX "IX_SchoolBotLicense_KeyHash" ON public."SchoolBotLicense" ("KeyHash");   -- ไม่ซ้ำ: บังคับในโค้ด (AD-28)

CREATE TABLE public."SchoolBotLicenseBinding" (
    "SchoolBotLicenseBindingId" integer GENERATED ALWAYS AS IDENTITY (START WITH 1 INCREMENT BY 1 MINVALUE 1 MAXVALUE 2147483647 NO CYCLE) NOT NULL,
    "LicenseId" integer NOT NULL,
    "DeviceJkt" varchar(64) NOT NULL,
    "PublicJwk" jsonb NOT NULL,
    "Epoch" integer NOT NULL,
    "ActivatedAt" timestamptz NOT NULL,
    "DetachedAt" timestamptz NULL,
    "LastCheckedAt" timestamptz NOT NULL,
    "LastEntitlementExpiresAt" timestamptz NOT NULL,
    "IsDelete" boolean NOT NULL DEFAULT false,
    "CreateBy" integer NULL DEFAULT NULL,
    "CreateDate" timestamptz NULL DEFAULT NULL,
    "UpdateBy" integer NULL DEFAULT NULL,
    "UpdateDate" timestamptz NULL DEFAULT NULL,
    "OrgId" integer NOT NULL,
    CONSTRAINT "PK_SchoolBotLicenseBinding" PRIMARY KEY ("SchoolBotLicenseBindingId")
);
CREATE INDEX "IX_SchoolBotLicenseBinding_OrgId" ON public."SchoolBotLicenseBinding" ("OrgId");
CREATE INDEX "IX_SchoolBotLicenseBinding_LicenseId" ON public."SchoolBotLicenseBinding" ("LicenseId");

-- SchoolBotRelease — ระดับระบบ "OrgId" NULL
CREATE TABLE public."SchoolBotRelease" (
    "SchoolBotReleaseId" integer GENERATED ALWAYS AS IDENTITY (START WITH 1 INCREMENT BY 1 MINVALUE 1 MAXVALUE 2147483647 NO CYCLE) NOT NULL,
    "VersionText" varchar(32) NOT NULL,
    "Channel" varchar(16) NOT NULL,
    "Platform" varchar(32) NOT NULL,
    "Manifest" varchar(16384) NOT NULL,
    "ArtifactHash" varchar(64) NOT NULL,
    "Lifecycle" varchar(16) NOT NULL,
    "PublishedAt" timestamptz NULL,
    "WithdrawnAt" timestamptz NULL,
    "IsDelete" boolean NOT NULL DEFAULT false,
    "CreateBy" integer NULL DEFAULT NULL,
    "CreateDate" timestamptz NULL DEFAULT NULL,
    "UpdateBy" integer NULL DEFAULT NULL,
    "UpdateDate" timestamptz NULL DEFAULT NULL,
    "OrgId" integer NULL,
    CONSTRAINT "PK_SchoolBotRelease" PRIMARY KEY ("SchoolBotReleaseId")
);
CREATE INDEX "IX_SchoolBotRelease_Channel_Platform_Lifecycle" ON public."SchoolBotRelease" ("Channel", "Platform", "Lifecycle");

-- SchoolBotIdempotency — tuple (OrgId, Principal, Operation, RequestKey); OrgId NULL = ส่วนกลาง (ADR §4.5)
CREATE TABLE public."SchoolBotIdempotency" (
    "SchoolBotIdempotencyId" integer GENERATED ALWAYS AS IDENTITY (START WITH 1 INCREMENT BY 1 MINVALUE 1 MAXVALUE 2147483647 NO CYCLE) NOT NULL,
    "Principal" varchar(512) NOT NULL,
    "Operation" varchar(200) NOT NULL,
    "RequestKey" uuid NOT NULL,
    "RequestHash" varchar(64) NOT NULL,
    "NonceHash" varchar(64) NULL,
    "HttpStatus" integer NOT NULL,
    "ResultCipher" bytea NULL,
    "ResultKeyId" varchar(128) NULL,
    "ResourceId" integer NULL,
    "CompletedAt" timestamptz NOT NULL,
    "ReplayUntil" timestamptz NOT NULL,
    "IsDelete" boolean NOT NULL DEFAULT false,
    "CreateBy" integer NULL DEFAULT NULL,
    "CreateDate" timestamptz NULL DEFAULT NULL,
    "UpdateBy" integer NULL DEFAULT NULL,
    "UpdateDate" timestamptz NULL DEFAULT NULL,
    "OrgId" integer NULL,
    CONSTRAINT "PK_SchoolBotIdempotency" PRIMARY KEY ("SchoolBotIdempotencyId")
);
CREATE INDEX "IX_SchoolBotIdempotency_OrgId_Principal_Operation_RequestKey" ON public."SchoolBotIdempotency" ("OrgId", "Principal", "Operation", "RequestKey");

CREATE TABLE public."SchoolBotAuditEvent" (
    "SchoolBotAuditEventId" integer GENERATED ALWAYS AS IDENTITY (START WITH 1 INCREMENT BY 1 MINVALUE 1 MAXVALUE 2147483647 NO CYCLE) NOT NULL,
    "Actor" varchar(512) NOT NULL,
    "Event" varchar(64) NOT NULL,
    "EntityType" varchar(64) NOT NULL,
    "EntityId" integer NOT NULL,
    "RequestId" uuid NOT NULL,
    "Reason" varchar(1000) NOT NULL,
    "IsDelete" boolean NOT NULL DEFAULT false,
    "CreateBy" integer NULL DEFAULT NULL,
    "CreateDate" timestamptz NULL DEFAULT NULL,
    "UpdateBy" integer NULL DEFAULT NULL,
    "UpdateDate" timestamptz NULL DEFAULT NULL,
    "OrgId" integer NULL,
    CONSTRAINT "PK_SchoolBotAuditEvent" PRIMARY KEY ("SchoolBotAuditEventId")
);
CREATE INDEX "IX_SchoolBotAuditEvent_OrgId_EntityType_EntityId" ON public."SchoolBotAuditEvent" ("OrgId", "EntityType", "EntityId");


-- #############################################################################
-- PART B — Section 002: Session, Projects (3 ตาราง, จาก Rev7 Section 002) — ตัด SchoolBotStaffRole
-- #############################################################################

-- SchoolBotSession — ใช้ทั้ง session เดิมและ refresh token ของ standalone (ADR §3.7) · TODO-2
CREATE TABLE public."SchoolBotSession" (
    "SchoolBotSessionId" integer GENERATED ALWAYS AS IDENTITY (START WITH 1 INCREMENT BY 1 MINVALUE 1 MAXVALUE 2147483647 NO CYCLE) NOT NULL,
    "Channel" varchar(16) NOT NULL DEFAULT 'desktop',
    "IdentityProvider" varchar(16) NOT NULL,               -- TODO-2: schoolbright | schoolbot | tadmin
    "AccountId" integer NULL,
    "TokenHash" varchar(64) NOT NULL,
    "FamilyKey" uuid NULL,                                 -- TODO-2: กลุ่ม refresh token สำหรับตรวจ reuse
    "RotatedAt" timestamptz NULL,                          -- TODO-2
    "ProfileKind" varchar(16) NULL,
    "ProfileId" integer NULL,
    "LegacyAdminId" varchar(64) NULL,
    "DeviceJkt" varchar(64) NULL,
    "SourceTokenExpiresAt" timestamptz NULL,
    "ExpiresAt" timestamptz NOT NULL,
    "RevokedAt" timestamptz NULL,
    "IsDelete" boolean NOT NULL DEFAULT false,
    "CreateBy" integer NULL DEFAULT NULL,
    "CreateDate" timestamptz NULL DEFAULT NULL,
    "UpdateBy" integer NULL DEFAULT NULL,
    "UpdateDate" timestamptz NULL DEFAULT NULL,
    "OrgId" integer NULL,                                  -- NULL เฉพาะ session ของ TAdmin (ไม่สังกัดองค์กร)
    CONSTRAINT "PK_SchoolBotSession" PRIMARY KEY ("SchoolBotSessionId")
);
CREATE INDEX "IX_SchoolBotSession_TokenHash" ON public."SchoolBotSession" ("TokenHash");   -- ไม่ซ้ำ: token สุ่ม 256 bit + ตรวจในโค้ด (AD-28)
CREATE INDEX "IX_SchoolBotSession_OrgId_ProfileKind_ProfileId" ON public."SchoolBotSession" ("OrgId", "ProfileKind", "ProfileId");
CREATE INDEX "IX_SchoolBotSession_FamilyKey" ON public."SchoolBotSession" ("FamilyKey");

CREATE TABLE public."SchoolBotProject" (
    "SchoolBotProjectId" integer GENERATED ALWAYS AS IDENTITY (START WITH 1 INCREMENT BY 1 MINVALUE 1 MAXVALUE 2147483647 NO CYCLE) NOT NULL,
    "OwnerKind" varchar(16) NOT NULL,
    "OwnerId" integer NOT NULL,
    "Mode" varchar(16) NOT NULL,
    "Name" varchar(200) NOT NULL,
    "CurrentRevision" integer NOT NULL,
    "IsDelete" boolean NOT NULL DEFAULT false,
    "CreateBy" integer NULL DEFAULT NULL,
    "CreateDate" timestamptz NULL DEFAULT NULL,
    "UpdateBy" integer NULL DEFAULT NULL,
    "UpdateDate" timestamptz NULL DEFAULT NULL,
    "OrgId" integer NOT NULL,
    CONSTRAINT "PK_SchoolBotProject" PRIMARY KEY ("SchoolBotProjectId")
);
CREATE INDEX "IX_SchoolBotProject_OrgId_OwnerKind_OwnerId" ON public."SchoolBotProject" ("OrgId", "OwnerKind", "OwnerId");

CREATE TABLE public."SchoolBotProjectRevision" (
    "SchoolBotProjectRevisionId" integer GENERATED ALWAYS AS IDENTITY (START WITH 1 INCREMENT BY 1 MINVALUE 1 MAXVALUE 2147483647 NO CYCLE) NOT NULL,
    "ProjectId" integer NOT NULL,
    "Revision" integer NOT NULL,
    "Content" jsonb NOT NULL,
    "ContentHash" varchar(64) NOT NULL,
    "IsDelete" boolean NOT NULL DEFAULT false,
    "CreateBy" integer NULL DEFAULT NULL,
    "CreateDate" timestamptz NULL DEFAULT NULL,
    "UpdateBy" integer NULL DEFAULT NULL,
    "UpdateDate" timestamptz NULL DEFAULT NULL,
    "OrgId" integer NOT NULL,
    CONSTRAINT "PK_SchoolBotProjectRevision" PRIMARY KEY ("SchoolBotProjectRevisionId")
);
CREATE INDEX "IX_SchoolBotProjectRevision_OrgId_ProjectId_Revision" ON public."SchoolBotProjectRevision" ("OrgId", "ProjectId", "Revision");


-- #############################################################################
-- PART B — Section 003: เนื้อหากลางและคลังข้อสอบ (8 ตาราง, จาก Rev7 Section 003) — "OrgId" NULL = กลาง
-- SchoolBotLesson เพิ่ม "ImportSource" jsonb จาก INF/Migrations/002_lesson_import_source.sql (รวมเข้า baseline)
-- #############################################################################

-- SchoolBotLevel — Level = ชั้นปี (D5) · "MasterCode" ใหม่ใน Rev8 = รหัสกลางระดับชั้นของ SchoolBright (TSubLevel.MasterCode)
-- ใช้ map ระดับชั้นของโรงเรียน SB → Level โดยตรง ไม่ต้องมีตาราง mapping (AD-34); NULL = Level ที่ไม่ผูกระดับชั้น SB · TODO-11
CREATE TABLE public."SchoolBotLevel" (
    "SchoolBotLevelId" integer GENERATED ALWAYS AS IDENTITY (START WITH 1 INCREMENT BY 1 MINVALUE 1 MAXVALUE 2147483647 NO CYCLE) NOT NULL,
    "LevelKey" uuid NOT NULL,
    "Code" varchar(64) NOT NULL,
    "MasterCode" varchar(20) NULL,                         -- ความยาวเท่า TSubLevel.MasterCode (HasMaxLength(20)); ไม่ซ้ำต่อ Level ที่ใช้งาน (บังคับในโค้ด)
    "Ordinal" integer NOT NULL,
    "Title" jsonb NOT NULL,
    "IsDelete" boolean NOT NULL DEFAULT false,
    "CreateBy" integer NULL DEFAULT NULL,
    "CreateDate" timestamptz NULL DEFAULT NULL,
    "UpdateBy" integer NULL DEFAULT NULL,
    "UpdateDate" timestamptz NULL DEFAULT NULL,
    "OrgId" integer NULL,
    CONSTRAINT "PK_SchoolBotLevel" PRIMARY KEY ("SchoolBotLevelId")
);
CREATE INDEX "IX_SchoolBotLevel_OrgId_Ordinal" ON public."SchoolBotLevel" ("OrgId", "Ordinal");
CREATE INDEX "IX_SchoolBotLevel_MasterCode" ON public."SchoolBotLevel" ("MasterCode");

CREATE TABLE public."SchoolBotLevelPromotionPolicy" (
    "SchoolBotLevelPromotionPolicyId" integer GENERATED ALWAYS AS IDENTITY (START WITH 1 INCREMENT BY 1 MINVALUE 1 MAXVALUE 2147483647 NO CYCLE) NOT NULL,
    "LevelId" integer NOT NULL,
    "Revision" integer NOT NULL,
    "Threshold" numeric(9,6) NOT NULL,
    "Reason" varchar(1000) NOT NULL,
    "IsDelete" boolean NOT NULL DEFAULT false,
    "CreateBy" integer NULL DEFAULT NULL,
    "CreateDate" timestamptz NULL DEFAULT NULL,
    "UpdateBy" integer NULL DEFAULT NULL,
    "UpdateDate" timestamptz NULL DEFAULT NULL,
    "OrgId" integer NULL,
    CONSTRAINT "PK_SchoolBotLevelPromotionPolicy" PRIMARY KEY ("SchoolBotLevelPromotionPolicyId")
);
CREATE INDEX "IX_SchoolBotLevelPromotionPolicy_LevelId" ON public."SchoolBotLevelPromotionPolicy" ("LevelId");

CREATE TABLE public."SchoolBotCurriculum" (
    "SchoolBotCurriculumId" integer GENERATED ALWAYS AS IDENTITY (START WITH 1 INCREMENT BY 1 MINVALUE 1 MAXVALUE 2147483647 NO CYCLE) NOT NULL,
    "CurriculumKey" uuid NOT NULL,
    "Revision" integer NOT NULL,
    "LevelId" integer NOT NULL,
    "Title" jsonb NOT NULL,
    "RecommendedGrades" jsonb NOT NULL,
    "Subjects" jsonb NOT NULL,
    "SourceRef" varchar(2048) NOT NULL,
    "Lifecycle" varchar(16) NOT NULL,
    "PublishedAt" timestamptz NULL,
    "IsDelete" boolean NOT NULL DEFAULT false,
    "CreateBy" integer NULL DEFAULT NULL,
    "CreateDate" timestamptz NULL DEFAULT NULL,
    "UpdateBy" integer NULL DEFAULT NULL,
    "UpdateDate" timestamptz NULL DEFAULT NULL,
    "OrgId" integer NULL,
    CONSTRAINT "PK_SchoolBotCurriculum" PRIMARY KEY ("SchoolBotCurriculumId")
);
CREATE INDEX "IX_SchoolBotCurriculum_OrgId_CurriculumKey_Revision" ON public."SchoolBotCurriculum" ("OrgId", "CurriculumKey", "Revision");
CREATE INDEX "IX_SchoolBotCurriculum_LevelId_Lifecycle" ON public."SchoolBotCurriculum" ("LevelId", "Lifecycle");

CREATE TABLE public."SchoolBotLesson" (
    "SchoolBotLessonId" integer GENERATED ALWAYS AS IDENTITY (START WITH 1 INCREMENT BY 1 MINVALUE 1 MAXVALUE 2147483647 NO CYCLE) NOT NULL,
    "CurriculumId" integer NOT NULL,
    "LessonKey" uuid NOT NULL,
    "Ordinal" integer NOT NULL,
    "Title" jsonb NOT NULL,
    "Objective" jsonb NOT NULL,
    "Instructions" jsonb NOT NULL,
    "ImportSource" jsonb NULL,
    "IsDelete" boolean NOT NULL DEFAULT false,
    "CreateBy" integer NULL DEFAULT NULL,
    "CreateDate" timestamptz NULL DEFAULT NULL,
    "UpdateBy" integer NULL DEFAULT NULL,
    "UpdateDate" timestamptz NULL DEFAULT NULL,
    "OrgId" integer NULL,
    CONSTRAINT "PK_SchoolBotLesson" PRIMARY KEY ("SchoolBotLessonId")
);
CREATE INDEX "IX_SchoolBotLesson_CurriculumId" ON public."SchoolBotLesson" ("CurriculumId");

CREATE TABLE public."SchoolBotMission" (
    "SchoolBotMissionId" integer GENERATED ALWAYS AS IDENTITY (START WITH 1 INCREMENT BY 1 MINVALUE 1 MAXVALUE 2147483647 NO CYCLE) NOT NULL,
    "LessonId" integer NOT NULL,
    "MissionKey" uuid NOT NULL,
    "Ordinal" integer NOT NULL,
    "Title" jsonb NOT NULL,
    "Instructions" jsonb NOT NULL,
    "Method" varchar(16) NOT NULL,
    "IsDelete" boolean NOT NULL DEFAULT false,
    "CreateBy" integer NULL DEFAULT NULL,
    "CreateDate" timestamptz NULL DEFAULT NULL,
    "UpdateBy" integer NULL DEFAULT NULL,
    "UpdateDate" timestamptz NULL DEFAULT NULL,
    "OrgId" integer NULL,
    CONSTRAINT "PK_SchoolBotMission" PRIMARY KEY ("SchoolBotMissionId")
);
CREATE INDEX "IX_SchoolBotMission_LessonId" ON public."SchoolBotMission" ("LessonId");

CREATE TABLE public."SchoolBotCriteria" (
    "SchoolBotCriteriaId" integer GENERATED ALWAYS AS IDENTITY (START WITH 1 INCREMENT BY 1 MINVALUE 1 MAXVALUE 2147483647 NO CYCLE) NOT NULL,
    "MissionId" integer NOT NULL,
    "Revision" integer NOT NULL,
    "Rules" jsonb NOT NULL,
    "SourceRef" varchar(2048) NOT NULL,
    "ApprovedBy" varchar(512) NULL,
    "ApprovedAt" timestamptz NULL,
    "IsDelete" boolean NOT NULL DEFAULT false,
    "CreateBy" integer NULL DEFAULT NULL,
    "CreateDate" timestamptz NULL DEFAULT NULL,
    "UpdateBy" integer NULL DEFAULT NULL,
    "UpdateDate" timestamptz NULL DEFAULT NULL,
    "OrgId" integer NULL,
    CONSTRAINT "PK_SchoolBotCriteria" PRIMARY KEY ("SchoolBotCriteriaId")
);
CREATE INDEX "IX_SchoolBotCriteria_MissionId_Revision" ON public."SchoolBotCriteria" ("MissionId", "Revision");

CREATE TABLE public."SchoolBotActivity" (
    "SchoolBotActivityId" integer GENERATED ALWAYS AS IDENTITY (START WITH 1 INCREMENT BY 1 MINVALUE 1 MAXVALUE 2147483647 NO CYCLE) NOT NULL,
    "LessonId" integer NOT NULL,
    "ActivityKey" uuid NOT NULL,
    "Ordinal" integer NOT NULL,
    "Title" jsonb NOT NULL,
    "Type" varchar(16) NOT NULL,
    "Mode" varchar(16) NULL,
    "Indicators" jsonb NOT NULL,
    "Config" jsonb NOT NULL,
    "IsDelete" boolean NOT NULL DEFAULT false,
    "CreateBy" integer NULL DEFAULT NULL,
    "CreateDate" timestamptz NULL DEFAULT NULL,
    "UpdateBy" integer NULL DEFAULT NULL,
    "UpdateDate" timestamptz NULL DEFAULT NULL,
    "OrgId" integer NULL,
    CONSTRAINT "PK_SchoolBotActivity" PRIMARY KEY ("SchoolBotActivityId")
);
CREATE INDEX "IX_SchoolBotActivity_LessonId" ON public."SchoolBotActivity" ("LessonId");

CREATE TABLE public."SchoolBotQuestionBank" (
    "SchoolBotQuestionBankId" integer GENERATED ALWAYS AS IDENTITY (START WITH 1 INCREMENT BY 1 MINVALUE 1 MAXVALUE 2147483647 NO CYCLE) NOT NULL,
    "BankKey" uuid NOT NULL,
    "Revision" integer NOT NULL,
    "Title" jsonb NOT NULL,
    "Questions" jsonb NOT NULL,
    "SourceRef" varchar(2048) NOT NULL,
    "Lifecycle" varchar(16) NOT NULL,
    "PublishedAt" timestamptz NULL,
    "IsDelete" boolean NOT NULL DEFAULT false,
    "CreateBy" integer NULL DEFAULT NULL,
    "CreateDate" timestamptz NULL DEFAULT NULL,
    "UpdateBy" integer NULL DEFAULT NULL,
    "UpdateDate" timestamptz NULL DEFAULT NULL,
    "OrgId" integer NULL,
    CONSTRAINT "PK_SchoolBotQuestionBank" PRIMARY KEY ("SchoolBotQuestionBankId")
);
CREATE INDEX "IX_SchoolBotQuestionBank_OrgId_BankKey_Revision" ON public."SchoolBotQuestionBank" ("OrgId", "BankKey", "Revision");


-- #############################################################################
-- PART B — Section 004: CourseRun, Policy, Attempt, Submission, Grading (8 ตาราง, จาก Rev7 Section 004) — "OrgId" NOT NULL
-- CourseRun ของ standalone: "PlanCourseIds" = '{}' เสมอ (ไม่ผูกวิชา AD-12); "ClassroomId" = SchoolBotGroupId; "NYear"/"NTerm" = SchoolBotTerm
-- #############################################################################

CREATE TABLE public."SchoolBotCourseRun" (
    "SchoolBotCourseRunId" integer GENERATED ALWAYS AS IDENTITY (START WITH 1 INCREMENT BY 1 MINVALUE 1 MAXVALUE 2147483647 NO CYCLE) NOT NULL,
    "CurriculumId" integer NOT NULL,
    "ClassroomId" integer NOT NULL,
    "NYear" integer NOT NULL,
    "NTerm" varchar(64) NOT NULL,
    "PlanCourseIds" integer[] NOT NULL,
    "CurrentPolicyId" integer NULL,
    "PreviousRunId" integer NULL,
    "EffectiveAt" timestamptz NOT NULL,
    "Lifecycle" varchar(16) NOT NULL,
    "IsDelete" boolean NOT NULL DEFAULT false,
    "CreateBy" integer NULL DEFAULT NULL,
    "CreateDate" timestamptz NULL DEFAULT NULL,
    "UpdateBy" integer NULL DEFAULT NULL,
    "UpdateDate" timestamptz NULL DEFAULT NULL,
    "OrgId" integer NOT NULL,
    CONSTRAINT "PK_SchoolBotCourseRun" PRIMARY KEY ("SchoolBotCourseRunId")
);
CREATE INDEX "IX_SchoolBotCourseRun_OrgId_ClassroomId_NYear_NTerm" ON public."SchoolBotCourseRun" ("OrgId", "ClassroomId", "NYear", "NTerm");

CREATE TABLE public."SchoolBotScoringPolicy" (
    "SchoolBotScoringPolicyId" integer GENERATED ALWAYS AS IDENTITY (START WITH 1 INCREMENT BY 1 MINVALUE 1 MAXVALUE 2147483647 NO CYCLE) NOT NULL,
    "CourseRunId" integer NOT NULL,
    "Revision" integer NOT NULL,
    "Policy" jsonb NOT NULL,
    "IsDelete" boolean NOT NULL DEFAULT false,
    "CreateBy" integer NULL DEFAULT NULL,
    "CreateDate" timestamptz NULL DEFAULT NULL,
    "UpdateBy" integer NULL DEFAULT NULL,
    "UpdateDate" timestamptz NULL DEFAULT NULL,
    "OrgId" integer NOT NULL,
    CONSTRAINT "PK_SchoolBotScoringPolicy" PRIMARY KEY ("SchoolBotScoringPolicyId")
);
CREATE INDEX "IX_SchoolBotScoringPolicy_OrgId_CourseRunId" ON public."SchoolBotScoringPolicy" ("OrgId", "CourseRunId");

CREATE TABLE public."SchoolBotCourseRunActivity" (
    "SchoolBotCourseRunActivityId" integer GENERATED ALWAYS AS IDENTITY (START WITH 1 INCREMENT BY 1 MINVALUE 1 MAXVALUE 2147483647 NO CYCLE) NOT NULL,
    "CourseRunId" integer NOT NULL,
    "ActivityId" integer NOT NULL,
    "OpensAt" timestamptz NULL,
    "ClosesAt" timestamptz NULL,
    "PolicyOverride" jsonb NULL,
    "IsDelete" boolean NOT NULL DEFAULT false,
    "CreateBy" integer NULL DEFAULT NULL,
    "CreateDate" timestamptz NULL DEFAULT NULL,
    "UpdateBy" integer NULL DEFAULT NULL,
    "UpdateDate" timestamptz NULL DEFAULT NULL,
    "OrgId" integer NOT NULL,
    CONSTRAINT "PK_SchoolBotCourseRunActivity" PRIMARY KEY ("SchoolBotCourseRunActivityId")
);
CREATE INDEX "IX_SchoolBotCourseRunActivity_OrgId_CourseRunId" ON public."SchoolBotCourseRunActivity" ("OrgId", "CourseRunId");

CREATE TABLE public."SchoolBotSubmission" (
    "SchoolBotSubmissionId" integer GENERATED ALWAYS AS IDENTITY (START WITH 1 INCREMENT BY 1 MINVALUE 1 MAXVALUE 2147483647 NO CYCLE) NOT NULL,
    "LearnerId" integer NOT NULL,
    "MissionId" integer NOT NULL,
    "CriteriaId" integer NOT NULL,
    "ProjectRevisionId" integer NOT NULL,
    "SubmittedAt" timestamptz NOT NULL,
    "State" varchar(24) NOT NULL,
    "CurrentAssessmentId" integer NULL,
    "Evidence" jsonb NULL,
    "IsDelete" boolean NOT NULL DEFAULT false,
    "CreateBy" integer NULL DEFAULT NULL,
    "CreateDate" timestamptz NULL DEFAULT NULL,
    "UpdateBy" integer NULL DEFAULT NULL,
    "UpdateDate" timestamptz NULL DEFAULT NULL,
    "OrgId" integer NOT NULL,
    CONSTRAINT "PK_SchoolBotSubmission" PRIMARY KEY ("SchoolBotSubmissionId")
);
CREATE INDEX "IX_SchoolBotSubmission_OrgId_LearnerId" ON public."SchoolBotSubmission" ("OrgId", "LearnerId");

CREATE TABLE public."SchoolBotGradingJob" (
    "SchoolBotGradingJobId" integer GENERATED ALWAYS AS IDENTITY (START WITH 1 INCREMENT BY 1 MINVALUE 1 MAXVALUE 2147483647 NO CYCLE) NOT NULL,
    "SubmissionId" integer NOT NULL,
    "State" varchar(16) NOT NULL,
    "Attempts" integer NOT NULL,
    "LeaseOwner" varchar(128) NULL,
    "LeaseUntil" timestamptz NULL,
    "NextAttemptAt" timestamptz NOT NULL,
    "LastErrorCode" varchar(64) NULL,
    "IsDelete" boolean NOT NULL DEFAULT false,
    "CreateBy" integer NULL DEFAULT NULL,
    "CreateDate" timestamptz NULL DEFAULT NULL,
    "UpdateBy" integer NULL DEFAULT NULL,
    "UpdateDate" timestamptz NULL DEFAULT NULL,
    "OrgId" integer NOT NULL,
    CONSTRAINT "PK_SchoolBotGradingJob" PRIMARY KEY ("SchoolBotGradingJobId")
);
CREATE INDEX "IX_SchoolBotGradingJob_State_NextAttemptAt" ON public."SchoolBotGradingJob" ("State", "NextAttemptAt");
CREATE INDEX "IX_SchoolBotGradingJob_OrgId_SubmissionId" ON public."SchoolBotGradingJob" ("OrgId", "SubmissionId");

CREATE TABLE public."SchoolBotAssessment" (
    "SchoolBotAssessmentId" integer GENERATED ALWAYS AS IDENTITY (START WITH 1 INCREMENT BY 1 MINVALUE 1 MAXVALUE 2147483647 NO CYCLE) NOT NULL,
    "SubmissionId" integer NOT NULL,
    "Sequence" integer NOT NULL,
    "Method" varchar(16) NOT NULL,
    "Outcome" varchar(16) NOT NULL,
    "EarnedScore" numeric(18,6) NULL,
    "MaxScore" numeric(18,6) NULL,
    "RuleResults" jsonb NOT NULL,
    "Feedback" varchar(4000) NOT NULL,
    "GraderVersion" varchar(128) NULL,
    "AssessorId" integer NULL,
    "SupersedesId" integer NULL,
    "IsDelete" boolean NOT NULL DEFAULT false,
    "CreateBy" integer NULL DEFAULT NULL,
    "CreateDate" timestamptz NULL DEFAULT NULL,
    "UpdateBy" integer NULL DEFAULT NULL,
    "UpdateDate" timestamptz NULL DEFAULT NULL,
    "OrgId" integer NOT NULL,
    CONSTRAINT "PK_SchoolBotAssessment" PRIMARY KEY ("SchoolBotAssessmentId")
);
CREATE INDEX "IX_SchoolBotAssessment_OrgId_SubmissionId" ON public."SchoolBotAssessment" ("OrgId", "SubmissionId");

CREATE TABLE public."SchoolBotAttempt" (
    "SchoolBotAttemptId" integer GENERATED ALWAYS AS IDENTITY (START WITH 1 INCREMENT BY 1 MINVALUE 1 MAXVALUE 2147483647 NO CYCLE) NOT NULL,
    "CourseRunId" integer NOT NULL,
    "ActivityId" integer NOT NULL,
    "LearnerId" integer NOT NULL,
    "Sequence" integer NOT NULL,
    "State" varchar(16) NOT NULL,
    "StartedAt" timestamptz NOT NULL,
    "DeadlineAt" timestamptz NULL,
    "SubmittedAt" timestamptz NULL,
    "Snapshot" jsonb NOT NULL,
    "Answers" jsonb NOT NULL,
    "EarnedScore" numeric(18,6) NULL,
    "MaxScore" numeric(18,6) NOT NULL,
    "IsDelete" boolean NOT NULL DEFAULT false,
    "CreateBy" integer NULL DEFAULT NULL,
    "CreateDate" timestamptz NULL DEFAULT NULL,
    "UpdateBy" integer NULL DEFAULT NULL,
    "UpdateDate" timestamptz NULL DEFAULT NULL,
    "OrgId" integer NOT NULL,
    CONSTRAINT "PK_SchoolBotAttempt" PRIMARY KEY ("SchoolBotAttemptId")
);
CREATE INDEX "IX_SchoolBotAttempt_OrgId_CourseRunId_LearnerId" ON public."SchoolBotAttempt" ("OrgId", "CourseRunId", "LearnerId");

CREATE TABLE public."SchoolBotRetakeGrant" (
    "SchoolBotRetakeGrantId" integer GENERATED ALWAYS AS IDENTITY (START WITH 1 INCREMENT BY 1 MINVALUE 1 MAXVALUE 2147483647 NO CYCLE) NOT NULL,
    "CourseRunId" integer NOT NULL,
    "ActivityId" integer NOT NULL,
    "LearnerId" integer NOT NULL,
    "Reason" varchar(1000) NOT NULL,
    "ConsumedAttemptId" integer NULL,
    "IsDelete" boolean NOT NULL DEFAULT false,
    "CreateBy" integer NULL DEFAULT NULL,
    "CreateDate" timestamptz NULL DEFAULT NULL,
    "UpdateBy" integer NULL DEFAULT NULL,
    "UpdateDate" timestamptz NULL DEFAULT NULL,
    "OrgId" integer NOT NULL,
    CONSTRAINT "PK_SchoolBotRetakeGrant" PRIMARY KEY ("SchoolBotRetakeGrantId")
);
CREATE INDEX "IX_SchoolBotRetakeGrant_OrgId_CourseRunId_LearnerId" ON public."SchoolBotRetakeGrant" ("OrgId", "CourseRunId", "LearnerId");


-- #############################################################################
-- PART B — Section 005: GradeSlot, ScoreMapping, ScorePreview, Export, Outbox (6 ตาราง, จาก Rev7 Section 005)
-- GradeSlot/ScoreMapping/ScoreExport/ScoreOutbox = ส่งเกรดเข้า SchoolBright → ใช้เฉพาะองค์กรที่ผูก SB (AD-12)
-- ScorePreview/Item ใช้ทั้ง 2 โหมด
-- #############################################################################

CREATE TABLE public."SchoolBotGradeSlot" (
    "SchoolBotGradeSlotId" integer GENERATED ALWAYS AS IDENTITY (START WITH 1 INCREMENT BY 1 MINVALUE 1 MAXVALUE 2147483647 NO CYCLE) NOT NULL,
    "CourseRunId" integer NOT NULL,
    "PlanCourseId" integer NOT NULL,
    "CourseId" integer NOT NULL,
    "NGradeId" integer NOT NULL,
    "AssessmentId" integer NOT NULL,
    "ScoreIdentifier" varchar(128) NOT NULL,
    "Category" varchar(32) NOT NULL,
    "TargetSnapshot" jsonb NOT NULL,
    "OwnershipReason" varchar(1000) NOT NULL,
    "RetiredAt" timestamptz NULL,
    "IsDelete" boolean NOT NULL DEFAULT false,
    "CreateBy" integer NULL DEFAULT NULL,
    "CreateDate" timestamptz NULL DEFAULT NULL,
    "UpdateBy" integer NULL DEFAULT NULL,
    "UpdateDate" timestamptz NULL DEFAULT NULL,
    "OrgId" integer NOT NULL,
    CONSTRAINT "PK_SchoolBotGradeSlot" PRIMARY KEY ("SchoolBotGradeSlotId")
);
CREATE INDEX "IX_SchoolBotGradeSlot_OrgId_CourseRunId" ON public."SchoolBotGradeSlot" ("OrgId", "CourseRunId");

CREATE TABLE public."SchoolBotScoreMapping" (
    "SchoolBotScoreMappingId" integer GENERATED ALWAYS AS IDENTITY (START WITH 1 INCREMENT BY 1 MINVALUE 1 MAXVALUE 2147483647 NO CYCLE) NOT NULL,
    "CourseRunId" integer NOT NULL,
    "GradeSlotId" integer NOT NULL,
    "Sources" jsonb NOT NULL,
    "RetiredAt" timestamptz NULL,
    "IsDelete" boolean NOT NULL DEFAULT false,
    "CreateBy" integer NULL DEFAULT NULL,
    "CreateDate" timestamptz NULL DEFAULT NULL,
    "UpdateBy" integer NULL DEFAULT NULL,
    "UpdateDate" timestamptz NULL DEFAULT NULL,
    "OrgId" integer NOT NULL,
    CONSTRAINT "PK_SchoolBotScoreMapping" PRIMARY KEY ("SchoolBotScoreMappingId")
);
CREATE INDEX "IX_SchoolBotScoreMapping_OrgId_CourseRunId" ON public."SchoolBotScoreMapping" ("OrgId", "CourseRunId");

CREATE TABLE public."SchoolBotScorePreview" (
    "SchoolBotScorePreviewId" integer GENERATED ALWAYS AS IDENTITY (START WITH 1 INCREMENT BY 1 MINVALUE 1 MAXVALUE 2147483647 NO CYCLE) NOT NULL,
    "CourseRunId" integer NOT NULL,
    "Principal" varchar(512) NOT NULL,
    "SnapshotHash" varchar(64) NOT NULL,
    "ExpiresAt" timestamptz NOT NULL,
    "State" varchar(16) NOT NULL,
    "SupersedesId" integer NULL,
    "Context" jsonb NOT NULL,
    "IsDelete" boolean NOT NULL DEFAULT false,
    "CreateBy" integer NULL DEFAULT NULL,
    "CreateDate" timestamptz NULL DEFAULT NULL,
    "UpdateBy" integer NULL DEFAULT NULL,
    "UpdateDate" timestamptz NULL DEFAULT NULL,
    "OrgId" integer NOT NULL,
    CONSTRAINT "PK_SchoolBotScorePreview" PRIMARY KEY ("SchoolBotScorePreviewId")
);
CREATE INDEX "IX_SchoolBotScorePreview_OrgId_CourseRunId" ON public."SchoolBotScorePreview" ("OrgId", "CourseRunId");

CREATE TABLE public."SchoolBotScorePreviewItem" (
    "SchoolBotScorePreviewItemId" integer GENERATED ALWAYS AS IDENTITY (START WITH 1 INCREMENT BY 1 MINVALUE 1 MAXVALUE 2147483647 NO CYCLE) NOT NULL,
    "ScorePreviewId" integer NOT NULL,
    "LearnerId" integer NOT NULL,
    "State" varchar(16) NOT NULL,
    "ReasonCodes" jsonb NOT NULL,
    "Snapshot" jsonb NOT NULL,
    "IsDelete" boolean NOT NULL DEFAULT false,
    "CreateBy" integer NULL DEFAULT NULL,
    "CreateDate" timestamptz NULL DEFAULT NULL,
    "UpdateBy" integer NULL DEFAULT NULL,
    "UpdateDate" timestamptz NULL DEFAULT NULL,
    "OrgId" integer NOT NULL,
    CONSTRAINT "PK_SchoolBotScorePreviewItem" PRIMARY KEY ("SchoolBotScorePreviewItemId")
);
CREATE INDEX "IX_SchoolBotScorePreviewItem_OrgId_ScorePreviewId" ON public."SchoolBotScorePreviewItem" ("OrgId", "ScorePreviewId");

CREATE TABLE public."SchoolBotScoreExport" (
    "SchoolBotScoreExportId" integer GENERATED ALWAYS AS IDENTITY (START WITH 1 INCREMENT BY 1 MINVALUE 1 MAXVALUE 2147483647 NO CYCLE) NOT NULL,
    "ScorePreviewId" integer NOT NULL,
    "ConfirmedBy" varchar(512) NOT NULL,
    "ConfirmedAt" timestamptz NOT NULL,
    "State" varchar(32) NOT NULL,
    "IsDelete" boolean NOT NULL DEFAULT false,
    "CreateBy" integer NULL DEFAULT NULL,
    "CreateDate" timestamptz NULL DEFAULT NULL,
    "UpdateBy" integer NULL DEFAULT NULL,
    "UpdateDate" timestamptz NULL DEFAULT NULL,
    "OrgId" integer NOT NULL,
    CONSTRAINT "PK_SchoolBotScoreExport" PRIMARY KEY ("SchoolBotScoreExportId")
);
CREATE INDEX "IX_SchoolBotScoreExport_OrgId_ScorePreviewId" ON public."SchoolBotScoreExport" ("OrgId", "ScorePreviewId");

CREATE TABLE public."SchoolBotScoreOutbox" (
    "SchoolBotScoreOutboxId" integer GENERATED ALWAYS AS IDENTITY (START WITH 1 INCREMENT BY 1 MINVALUE 1 MAXVALUE 2147483647 NO CYCLE) NOT NULL,
    "ScoreExportId" integer NOT NULL,
    "ScorePreviewItemId" integer NOT NULL,
    "OperationKey" uuid NOT NULL,
    "PayloadHash" varchar(64) NOT NULL,
    "State" varchar(16) NOT NULL,
    "Attempts" integer NOT NULL,
    "LeaseOwner" varchar(128) NULL,
    "LeaseUntil" timestamptz NULL,
    "NextAttemptAt" timestamptz NOT NULL,
    "ReceiptId" bigint NULL,
    "ReceiptHash" varchar(64) NULL,
    "LastErrorCode" varchar(64) NULL,
    "IsDelete" boolean NOT NULL DEFAULT false,
    "CreateBy" integer NULL DEFAULT NULL,
    "CreateDate" timestamptz NULL DEFAULT NULL,
    "UpdateBy" integer NULL DEFAULT NULL,
    "UpdateDate" timestamptz NULL DEFAULT NULL,
    "OrgId" integer NOT NULL,
    CONSTRAINT "PK_SchoolBotScoreOutbox" PRIMARY KEY ("SchoolBotScoreOutboxId")
);
CREATE INDEX "IX_SchoolBotScoreOutbox_State_NextAttemptAt" ON public."SchoolBotScoreOutbox" ("State", "NextAttemptAt");
CREATE INDEX "IX_SchoolBotScoreOutbox_OrgId_ScoreExportId" ON public."SchoolBotScoreOutbox" ("OrgId", "ScoreExportId");


-- #############################################################################
-- PART B — Section 006: Level Proposal (1 ตาราง, จาก Rev7 Section 006)
-- #############################################################################

CREATE TABLE public."SchoolBotLevelProposal" (
    "SchoolBotLevelProposalId" integer GENERATED ALWAYS AS IDENTITY (START WITH 1 INCREMENT BY 1 MINVALUE 1 MAXVALUE 2147483647 NO CYCLE) NOT NULL,
    "CourseRunId" integer NOT NULL,
    "TargetCurriculumId" integer NOT NULL,
    "SnapshotHash" varchar(64) NOT NULL,
    "Snapshot" jsonb NOT NULL,
    "State" varchar(16) NOT NULL,
    "DecisionBy" varchar(512) NULL,
    "DecisionAt" timestamptz NULL,
    "Reason" varchar(1000) NULL,
    "SuccessorRunId" integer NULL,
    "IsDelete" boolean NOT NULL DEFAULT false,
    "CreateBy" integer NULL DEFAULT NULL,
    "CreateDate" timestamptz NULL DEFAULT NULL,
    "UpdateBy" integer NULL DEFAULT NULL,
    "UpdateDate" timestamptz NULL DEFAULT NULL,
    "OrgId" integer NOT NULL,
    CONSTRAINT "PK_SchoolBotLevelProposal" PRIMARY KEY ("SchoolBotLevelProposalId")
);
CREATE INDEX "IX_SchoolBotLevelProposal_OrgId_CourseRunId" ON public."SchoolBotLevelProposal" ("OrgId", "CourseRunId");


-- #############################################################################
-- PART B — Section 007: Lesson Missions (2 ตาราง — มีในโค้ด ไม่มีใน Rev7)
-- รูปตาม SchoolBotDbContext.cs:221-244 และ entity SchoolBotLessonMissionAccessEvent.cs / SchoolBotLessonMissionAttempt.cs
-- ไม่มีคอลัมน์ audit ตามโค้ดปัจจุบัน · "ClassroomId" = TTermSubLevel2 (SB) หรือ SchoolBotGroupId (standalone)
-- #############################################################################

CREATE TABLE public."SchoolBotLessonMissionAccessEvent" (
    "SchoolBotLessonMissionAccessEventId" integer GENERATED ALWAYS AS IDENTITY (START WITH 1 INCREMENT BY 1 MINVALUE 1 MAXVALUE 2147483647 NO CYCLE) NOT NULL,
    "OrgId" integer NOT NULL,
    "Origin" varchar(16) NOT NULL,
    "EventKey" uuid NOT NULL,
    "ClassroomId" integer NOT NULL,
    "LevelNo" smallint NOT NULL,
    "TermNo" smallint NOT NULL,
    "StageKey" uuid NULL,
    "IsOpen" boolean NOT NULL,
    "OccurredAt" timestamptz NOT NULL,
    "Actor" varchar(512) NOT NULL,
    "RequestHash" varchar(64) NOT NULL,
    "ReopenedByAttemptKey" uuid NULL,
    CONSTRAINT "PK_SchoolBotLessonMissionAccessEvent" PRIMARY KEY ("SchoolBotLessonMissionAccessEventId")
);
CREATE INDEX "IX_SchoolBotLessonMissionAccessEvent_OrgId_ClassroomId_TermNo_LevelNo" ON public."SchoolBotLessonMissionAccessEvent" ("OrgId", "ClassroomId", "TermNo", "LevelNo");
CREATE INDEX "IX_SchoolBotLessonMissionAccessEvent_EventKey" ON public."SchoolBotLessonMissionAccessEvent" ("EventKey");

CREATE TABLE public."SchoolBotLessonMissionAttempt" (
    "SchoolBotLessonMissionAttemptId" integer GENERATED ALWAYS AS IDENTITY (START WITH 1 INCREMENT BY 1 MINVALUE 1 MAXVALUE 2147483647 NO CYCLE) NOT NULL,
    "OrgId" integer NOT NULL,
    "AttemptKey" uuid NOT NULL,
    "LearnerId" integer NOT NULL,
    "ClassroomId" integer NOT NULL,
    "ActivityId" integer NOT NULL,
    "StartStatus" varchar(16) NOT NULL,
    "ProgressState" varchar(16) NOT NULL,
    "StartReceivedAt" timestamptz NOT NULL,
    "StartedAtLowerBound" timestamptz NULL,
    "StartedAtUpperBound" timestamptz NULL,
    "StartEvidence" jsonb NULL,
    "StartRequestHash" varchar(64) NOT NULL,
    "FinishReceivedAt" timestamptz NULL,
    "FinishRequestHash" varchar(64) NULL,
    "CompletionEvidence" jsonb NULL,
    "SubmissionId" integer NULL,
    "EarnedScore" numeric(18,6) NULL,
    "MaxScore" numeric(18,6) NULL,
    "Stars" smallint NULL,
    CONSTRAINT "PK_SchoolBotLessonMissionAttempt" PRIMARY KEY ("SchoolBotLessonMissionAttemptId")
);
CREATE INDEX "IX_SchoolBotLessonMissionAttempt_OrgId_LearnerId_ActivityId" ON public."SchoolBotLessonMissionAttempt" ("OrgId", "LearnerId", "ActivityId");
CREATE INDEX "IX_SchoolBotLessonMissionAttempt_AttemptKey" ON public."SchoolBotLessonMissionAttempt" ("AttemptKey");


-- #############################################################################
-- PART B — Section 008: ผู้ใช้ standalone (3 ตาราง, ใหม่ใน Rev8) — ADR §4.1, AD-3, AD-5, AD-9, AD-27
-- ใช้เฉพาะองค์กร DirectorySource=standalone; กฎไม่ซ้ำบังคับในโค้ด (AD-28):
--   สร้าง/แก้ username และ StudentCode ทำใน transaction ที่ถือ pg_advisory_xact_lock ของคีย์ (OrgId, lower(Username))
--   หรือ SELECT ... FOR UPDATE แถว SchoolBotOrganization ก่อนตรวจซ้ำแล้วค่อย INSERT (ADR §4.1)
-- #############################################################################

-- SchoolBotUser — ข้อมูลส่วนตัวนักเรียนตาม D2/AD-9 เท่านั้น (เลขที่อยู่ที่ SchoolBotGroupMember)
CREATE TABLE public."SchoolBotUser" (
    "SchoolBotUserId" integer GENERATED ALWAYS AS IDENTITY (START WITH 1 INCREMENT BY 1 MINVALUE 1 MAXVALUE 2147483647 NO CYCLE) NOT NULL,
    "OrgId" integer NOT NULL,
    "Kind" varchar(16) NOT NULL,                           -- student | staff (สิทธิ์จริงอยู่ที่ SchoolBotUserRole)
    "StudentCode" varchar(64) NULL,                        -- เฉพาะ student; ไม่ซ้ำต่อองค์กร (บังคับในโค้ด, OQ-31)
    "FirstName" varchar(200) NOT NULL,
    "LastName" varchar(200) NOT NULL,
    "Status" varchar(16) NOT NULL,                         -- active | disabled
    "IsDelete" boolean NOT NULL DEFAULT false,
    "CreateBy" integer NULL DEFAULT NULL,
    "CreateDate" timestamptz NULL DEFAULT NULL,
    "UpdateBy" integer NULL DEFAULT NULL,
    "UpdateDate" timestamptz NULL DEFAULT NULL,
    CONSTRAINT "PK_SchoolBotUser" PRIMARY KEY ("SchoolBotUserId")
);
CREATE INDEX "IX_SchoolBotUser_OrgId_Kind_Status" ON public."SchoolBotUser" ("OrgId", "Kind", "Status");
CREATE INDEX "IX_SchoolBotUser_OrgId_StudentCode" ON public."SchoolBotUser" ("OrgId", "StudentCode");

-- SchoolBotUserCredential — แยกจาก SchoolBotUser เพื่อให้ query รายชื่อไม่แตะ hash
-- รหัสผ่านขั้นต่ำ 6 ตัว + ล็อกเมื่อผิดหลายครั้ง (AD-32) · "PasswordHash" เก็บรูป PHC เช่น $pbkdf2-sha256$i=600000$<salt>$<hash>
-- "HashAlgo" = 'pbkdf2-sha256-v1' (เปลี่ยน algorithm ได้ภายหลังโดย rehash ตอน login สำเร็จ)
CREATE TABLE public."SchoolBotUserCredential" (
    "SchoolBotUserCredentialId" integer GENERATED ALWAYS AS IDENTITY (START WITH 1 INCREMENT BY 1 MINVALUE 1 MAXVALUE 2147483647 NO CYCLE) NOT NULL,
    "OrgId" integer NOT NULL,
    "UserId" integer NOT NULL,                             -- 1:1 กับ SchoolBotUser (บังคับในโค้ด)
    "Username" varchar(64) NOT NULL,                       -- ไม่ซ้ำต่อองค์กร (AD-5, บังคับในโค้ดด้วย lock — AD-28)
    "PasswordHash" varchar(512) NOT NULL,
    "HashAlgo" varchar(32) NOT NULL,
    "PasswordChangedAt" timestamptz NOT NULL,
    "MustChangePassword" boolean NOT NULL DEFAULT false,   -- OQ-28
    "FailedCount" integer NOT NULL DEFAULT 0,
    "LockedUntil" timestamptz NULL,
    "IsDelete" boolean NOT NULL DEFAULT false,
    "CreateBy" integer NULL DEFAULT NULL,
    "CreateDate" timestamptz NULL DEFAULT NULL,
    "UpdateBy" integer NULL DEFAULT NULL,
    "UpdateDate" timestamptz NULL DEFAULT NULL,
    CONSTRAINT "PK_SchoolBotUserCredential" PRIMARY KEY ("SchoolBotUserCredentialId")
);
CREATE INDEX "IX_SchoolBotUserCredential_OrgId_Username" ON public."SchoolBotUserCredential" ("OrgId", "Username");
CREATE INDEX "IX_SchoolBotUserCredential_UserId" ON public."SchoolBotUserCredential" ("UserId");

-- SchoolBotUserRole — สิทธิ์รายบัญชี = role ที่กำหนดให้บัญชี แต่ละ role มีสิทธิ์คงที่ในโค้ด ไม่มีเปิด/ปิดรายฟีเจอร์ (AD-27)
-- บุคลากร (Kind=staff) มีได้หลาย role: teacher และ/หรือ org_admin; นักเรียน (Kind=student) มีได้แค่ student (AD-30, บังคับในโค้ด)
CREATE TABLE public."SchoolBotUserRole" (
    "SchoolBotUserRoleId" integer GENERATED ALWAYS AS IDENTITY (START WITH 1 INCREMENT BY 1 MINVALUE 1 MAXVALUE 2147483647 NO CYCLE) NOT NULL,
    "OrgId" integer NOT NULL,
    "UserId" integer NOT NULL,
    "Role" varchar(16) NOT NULL,                           -- org_admin | teacher | student
    "GrantedBy" varchar(512) NOT NULL,
    "IsDelete" boolean NOT NULL DEFAULT false,
    "CreateBy" integer NULL DEFAULT NULL,
    "CreateDate" timestamptz NULL DEFAULT NULL,
    "UpdateBy" integer NULL DEFAULT NULL,
    "UpdateDate" timestamptz NULL DEFAULT NULL,
    CONSTRAINT "PK_SchoolBotUserRole" PRIMARY KEY ("SchoolBotUserRoleId")
);
CREATE INDEX "IX_SchoolBotUserRole_OrgId_UserId" ON public."SchoolBotUserRole" ("OrgId", "UserId");


-- #############################################################################
-- PART B — Section 009: เทอมและกลุ่มของ standalone (4 ตาราง, ใหม่ใน Rev8) — ADR §4.3, AD-6
-- #############################################################################

CREATE TABLE public."SchoolBotTerm" (
    "SchoolBotTermId" integer GENERATED ALWAYS AS IDENTITY (START WITH 1 INCREMENT BY 1 MINVALUE 1 MAXVALUE 2147483647 NO CYCLE) NOT NULL,
    "OrgId" integer NOT NULL,
    "AcademicYear" integer NOT NULL,                       -- ปี พ.ศ. เช่น 2569 (เทียบ TYear.NumberYear) → CourseRun."NYear" ของ standalone
    "TermCode" varchar(64) NOT NULL,                       -- '1' (พ.ค.–ต.ค.) | '2' (พ.ย.–มี.ค.) (เทียบ TTerm.NumberTerm) → CourseRun."NTerm" · AD-33
    "Name" varchar(200) NOT NULL,
    "StartsOn" timestamptz NOT NULL,
    "EndsOn" timestamptz NOT NULL,
    "IsCurrent" boolean NOT NULL DEFAULT false,            -- current ได้หนึ่งเดียวต่อองค์กร (บังคับในโค้ด)
    "IsDelete" boolean NOT NULL DEFAULT false,
    "CreateBy" integer NULL DEFAULT NULL,
    "CreateDate" timestamptz NULL DEFAULT NULL,
    "UpdateBy" integer NULL DEFAULT NULL,
    "UpdateDate" timestamptz NULL DEFAULT NULL,
    CONSTRAINT "PK_SchoolBotTerm" PRIMARY KEY ("SchoolBotTermId")
);
CREATE INDEX "IX_SchoolBotTerm_OrgId_AcademicYear_TermCode" ON public."SchoolBotTerm" ("OrgId", "AcademicYear", "TermCode");
CREATE INDEX "IX_SchoolBotTerm_OrgId_IsCurrent" ON public."SchoolBotTerm" ("OrgId", "IsCurrent");

CREATE TABLE public."SchoolBotGroup" (
    "SchoolBotGroupId" integer GENERATED ALWAYS AS IDENTITY (START WITH 1 INCREMENT BY 1 MINVALUE 1 MAXVALUE 2147483647 NO CYCLE) NOT NULL,
    "OrgId" integer NOT NULL,
    "TermId" integer NOT NULL,
    "Name" varchar(200) NOT NULL,
    "LevelId" integer NULL,
    "Kind" varchar(16) NOT NULL,                           -- classroom | custom
    "IsActive" boolean NOT NULL DEFAULT true,
    "IsDelete" boolean NOT NULL DEFAULT false,
    "CreateBy" integer NULL DEFAULT NULL,
    "CreateDate" timestamptz NULL DEFAULT NULL,
    "UpdateBy" integer NULL DEFAULT NULL,
    "UpdateDate" timestamptz NULL DEFAULT NULL,
    CONSTRAINT "PK_SchoolBotGroup" PRIMARY KEY ("SchoolBotGroupId")
);
CREATE INDEX "IX_SchoolBotGroup_OrgId_TermId" ON public."SchoolBotGroup" ("OrgId", "TermId");

CREATE TABLE public."SchoolBotGroupMember" (
    "SchoolBotGroupMemberId" integer GENERATED ALWAYS AS IDENTITY (START WITH 1 INCREMENT BY 1 MINVALUE 1 MAXVALUE 2147483647 NO CYCLE) NOT NULL,
    "OrgId" integer NOT NULL,
    "GroupId" integer NOT NULL,
    "UserId" integer NOT NULL,
    "NumberInClass" integer NULL,                          -- เลขที่ (AD-9)
    "JoinedAt" timestamptz NOT NULL,
    "LeftAt" timestamptz NULL,
    "IsDelete" boolean NOT NULL DEFAULT false,
    "CreateBy" integer NULL DEFAULT NULL,
    "CreateDate" timestamptz NULL DEFAULT NULL,
    "UpdateBy" integer NULL DEFAULT NULL,
    "UpdateDate" timestamptz NULL DEFAULT NULL,
    CONSTRAINT "PK_SchoolBotGroupMember" PRIMARY KEY ("SchoolBotGroupMemberId")
);
CREATE INDEX "IX_SchoolBotGroupMember_OrgId_GroupId" ON public."SchoolBotGroupMember" ("OrgId", "GroupId");
CREATE INDEX "IX_SchoolBotGroupMember_OrgId_UserId" ON public."SchoolBotGroupMember" ("OrgId", "UserId");

CREATE TABLE public."SchoolBotGroupTeacher" (
    "SchoolBotGroupTeacherId" integer GENERATED ALWAYS AS IDENTITY (START WITH 1 INCREMENT BY 1 MINVALUE 1 MAXVALUE 2147483647 NO CYCLE) NOT NULL,
    "OrgId" integer NOT NULL,
    "GroupId" integer NOT NULL,
    "UserId" integer NOT NULL,
    "Role" varchar(16) NOT NULL,                           -- homeroom | teacher
    "IsDelete" boolean NOT NULL DEFAULT false,
    "CreateBy" integer NULL DEFAULT NULL,
    "CreateDate" timestamptz NULL DEFAULT NULL,
    "UpdateBy" integer NULL DEFAULT NULL,
    "UpdateDate" timestamptz NULL DEFAULT NULL,
    CONSTRAINT "PK_SchoolBotGroupTeacher" PRIMARY KEY ("SchoolBotGroupTeacherId")
);
CREATE INDEX "IX_SchoolBotGroupTeacher_OrgId_GroupId" ON public."SchoolBotGroupTeacher" ("OrgId", "GroupId");
CREATE INDEX "IX_SchoolBotGroupTeacher_OrgId_UserId" ON public."SchoolBotGroupTeacher" ("OrgId", "UserId");


-- #############################################################################
-- PART B — Section 010: Level ของนักเรียนและการมอบหมาย (2 ตาราง, ใหม่ใน Rev8) — ADR §4.3, D5, F4, F5
-- ใช้ทั้ง 2 โหมด
-- #############################################################################

CREATE TABLE public."SchoolBotLearnerLevel" (
    "SchoolBotLearnerLevelId" integer GENERATED ALWAYS AS IDENTITY (START WITH 1 INCREMENT BY 1 MINVALUE 1 MAXVALUE 2147483647 NO CYCLE) NOT NULL,
    "OrgId" integer NOT NULL,
    "LearnerId" integer NOT NULL,                          -- TUser.SId (SB) หรือ SchoolBotUserId (standalone)
    "TermKey" varchar(80) NOT NULL,                        -- "{NYear}-{NTerm}" ให้ใช้ได้ทั้ง 2 โหมด
    "LevelId" integer NOT NULL,
    "Source" varchar(16) NOT NULL,                         -- provider | manual — ครูแก้ด้วยมือได้ทั้ง 2 โหมด; manual ชนะ provider (AD-31)
                                                           -- manual มีผลเฉพาะ "TermKey" นั้น เทอม/ปีใหม่กลับไปใช้ค่าจากระดับชั้น (AD-38)
    "SetBy" varchar(512) NULL,
    "IsDelete" boolean NOT NULL DEFAULT false,
    "CreateBy" integer NULL DEFAULT NULL,
    "CreateDate" timestamptz NULL DEFAULT NULL,
    "UpdateBy" integer NULL DEFAULT NULL,
    "UpdateDate" timestamptz NULL DEFAULT NULL,
    CONSTRAINT "PK_SchoolBotLearnerLevel" PRIMARY KEY ("SchoolBotLearnerLevelId")
);
CREATE INDEX "IX_SchoolBotLearnerLevel_OrgId_LearnerId_TermKey" ON public."SchoolBotLearnerLevel" ("OrgId", "LearnerId", "TermKey");

-- SchoolBotAssignment — มอบหมายรายกลุ่ม/รายคน (AD-36, ADR §4.3.1)
--   หน่วย: ทั้งหลักสูตร ("LessonKey" NULL) หรือบทเรียนเดียวในหลักสูตร ("LessonKey" มีค่า) — ไม่มอบรายด่าน (ด่านตามบทเรียน)
--   อ้างหลักสูตรด้วย "CurriculumKey" (คงที่ข้าม revision) และบทเรียนด้วย "LessonKey" — ใช้ revision ที่เผยแพร่ล่าสุดตอนนักเรียนเปิด
--   สิ่งที่นักเรียนเห็น = union ของ assignment ที่ active ของ (ตัวเอง) ∪ (ทุกกลุ่มที่ตนเป็นสมาชิกในเทอมนั้น); ไม่มี assignment = ไม่เห็นบทเรียน
--   ห้ามซ้ำ (OrgId, TermKey, TargetKind, TargetRef, CurriculumKey, LessonKey) ที่ Status=active — บังคับในโค้ดด้วย lock + idempotency ledger (AD-28)
CREATE TABLE public."SchoolBotAssignment" (
    "SchoolBotAssignmentId" integer GENERATED ALWAYS AS IDENTITY (START WITH 1 INCREMENT BY 1 MINVALUE 1 MAXVALUE 2147483647 NO CYCLE) NOT NULL,
    "OrgId" integer NOT NULL,
    "TermKey" varchar(80) NOT NULL,                        -- "{NYear}-{NTerm}" ใช้ได้ทั้ง 2 โหมด
    "TargetKind" varchar(16) NOT NULL,                     -- group | learner
    "TargetRef" integer NOT NULL,                          -- group: ClassroomId (SB) / SchoolBotGroupId · learner: TUser.SId (SB) / SchoolBotUserId
    "CurriculumKey" uuid NOT NULL,                         -- SchoolBotCurriculum."CurriculumKey"
    "LessonKey" uuid NULL,                                 -- SchoolBotLesson."LessonKey"; NULL = ทั้งหลักสูตร
    "Status" varchar(16) NOT NULL,                         -- active | cancelled
    "AssignedBy" varchar(512) NOT NULL,                    -- principal ของครู เช่น org:{OrgId}:...
    "AssignedAt" timestamptz NOT NULL,
    "CancelledBy" varchar(512) NULL,
    "CancelledAt" timestamptz NULL,
    "IsDelete" boolean NOT NULL DEFAULT false,
    "CreateBy" integer NULL DEFAULT NULL,
    "CreateDate" timestamptz NULL DEFAULT NULL,
    "UpdateBy" integer NULL DEFAULT NULL,
    "UpdateDate" timestamptz NULL DEFAULT NULL,
    CONSTRAINT "PK_SchoolBotAssignment" PRIMARY KEY ("SchoolBotAssignmentId")
);
CREATE INDEX "IX_SchoolBotAssignment_OrgId_TermKey_TargetKind_TargetRef" ON public."SchoolBotAssignment" ("OrgId", "TermKey", "TargetKind", "TargetRef");
CREATE INDEX "IX_SchoolBotAssignment_OrgId_CurriculumKey_LessonKey" ON public."SchoolBotAssignment" ("OrgId", "CurriculumKey", "LessonKey");


-- ไม่มีส่วน SEED: หลักสูตรกลางไม่ต้องสร้างกลับ (AD-24) และไม่มีตาราง role ของ TAdmin (AD-25)

COMMIT;


-- #############################################################################
-- PART C — VERIFY (อ่านอย่างเดียว รันหลัง COMMIT) — ทุกแถวต้องได้ result = 'ok'
-- จำนวนตารางที่คาด: 45 = 33 (Rev7 32 − StaffRole + Lesson Missions 2) + 12 ตารางใหม่
--   ใหม่: Organization, OrgBindingHistory, OrgPolicy, User, UserCredential, UserRole,
--         Term, Group, GroupMember, GroupTeacher, LearnerLevel, Assignment
-- #############################################################################

SELECT 'table count = 45' AS check_name,
       CASE WHEN count(*) = 45 THEN 'ok' ELSE 'FAIL: ' || count(*) END AS result
FROM information_schema.tables
WHERE table_schema = 'public' AND table_type = 'BASE TABLE' AND table_name LIKE 'SchoolBot%'
UNION ALL
SELECT 'no SchoolId column left',
       CASE WHEN count(*) = 0 THEN 'ok' ELSE 'FAIL: ' || string_agg(table_name, ', ') END
FROM information_schema.columns
WHERE table_schema = 'public' AND table_name LIKE 'SchoolBot%' AND column_name = 'SchoolId'
UNION ALL
SELECT 'SchoolBotStaffRole removed',
       CASE WHEN count(*) = 0 THEN 'ok' ELSE 'FAIL' END
FROM information_schema.tables
WHERE table_schema = 'public' AND table_name = 'SchoolBotStaffRole'
UNION ALL
SELECT 'SchoolBotAdminRole / SchoolBotLevelMapping not created (AD-25, AD-34)',
       CASE WHEN count(*) = 0 THEN 'ok' ELSE 'FAIL: ' || string_agg(table_name, ', ') END
FROM information_schema.tables
WHERE table_schema = 'public' AND table_name IN ('SchoolBotAdminRole', 'SchoolBotLevelMapping')
UNION ALL
SELECT 'SchoolBotLevel has MasterCode',
       CASE WHEN count(*) = 1 THEN 'ok' ELSE 'FAIL' END
FROM information_schema.columns
WHERE table_schema = 'public' AND table_name = 'SchoolBotLevel' AND column_name = 'MasterCode'
UNION ALL
SELECT 'every SchoolBot table has OrgId column',
       CASE WHEN count(*) = 0 THEN 'ok' ELSE 'FAIL: ' || string_agg(t.table_name, ', ') END
FROM information_schema.tables t
WHERE t.table_schema = 'public' AND t.table_type = 'BASE TABLE' AND t.table_name LIKE 'SchoolBot%'
  AND NOT EXISTS (SELECT 1 FROM information_schema.columns c
                  WHERE c.table_schema = t.table_schema AND c.table_name = t.table_name AND c.column_name = 'OrgId')
UNION ALL
SELECT 'PK-only: no FOREIGN KEY / UNIQUE constraints',
       CASE WHEN count(*) = 0 THEN 'ok' ELSE 'FAIL: ' || string_agg(tc.table_name || '.' || tc.constraint_name, ', ') END
FROM information_schema.table_constraints tc
WHERE tc.table_schema = 'public' AND tc.table_name LIKE 'SchoolBot%'
  AND tc.constraint_type IN ('FOREIGN KEY', 'UNIQUE')
UNION ALL
SELECT 'every tenant table has an OrgId index',
       CASE WHEN count(*) = 0 THEN 'ok' ELSE 'FAIL: ' || string_agg(t.table_name, ', ') END
FROM information_schema.tables t
WHERE t.table_schema = 'public' AND t.table_type = 'BASE TABLE' AND t.table_name LIKE 'SchoolBot%'
  AND t.table_name NOT IN ('SchoolBotOrganization', 'SchoolBotRelease',
                           'SchoolBotLevelPromotionPolicy', 'SchoolBotLesson', 'SchoolBotMission',
                           'SchoolBotCriteria', 'SchoolBotActivity')   -- ตารางกลาง/ระดับระบบ index ตาม parent แทน
  AND NOT EXISTS (SELECT 1 FROM pg_indexes i
                  WHERE i.schemaname = 'public' AND i.tablename = t.table_name AND i.indexdef LIKE '%("OrgId"%')
UNION ALL
SELECT 'all SchoolBot tables empty after reset',
       CASE WHEN (SELECT count(*) FROM public."SchoolBotOrganization") = 0
             AND (SELECT count(*) FROM public."SchoolBotLicense") = 0
             AND (SELECT count(*) FROM public."SchoolBotCurriculum") = 0
             AND (SELECT count(*) FROM public."SchoolBotUser") = 0 THEN 'ok' ELSE 'FAIL' END;
