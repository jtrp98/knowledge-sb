-- =============================================================================
-- reset-schoolbotdb-rev8.sql — ล้างและสร้าง SchoolBot DB ใหม่ตาม baseline Rev8 (tenant = OrgId) · ปรับตาม ADR Rev 10 (§4.8) = 46 ตาราง
--
-- !!! คำเตือน: ไฟล์นี้ทำลายข้อมูลทั้งหมดในตาราง SchoolBot* ของ DB ที่รัน (DROP TABLE) ย้อนกลับไม่ได้นอกจาก restore backup !!!
--     ข้อมูลที่หาย: license, binding เครื่อง Desktop, session, project, CourseRun, คะแนน, หลักสูตรกลาง, คลังข้อสอบ, release ทั้งหมด
--
-- ที่มา: ADR knowledge/school-bot/build/architecture/adr-bridge-tenant-001.md Rev 9 + Rev 10 (AD-15, AD-21..AD-53, §4.1–4.4;
--        Rev 10 AD-55/AD-57 และ data-model §4.8: SchoolBotLoginEvent + คอลัมน์ SchoolBotSession) · ใบงาน SL-P1-01a/b
-- DDL ส่วน PART B ของไฟล์นี้ยกเป็น baseline knowledge/school-bot/build/db/schoolbot_db.sql (SL-P1-01b) — แก้ DDL ต้องแก้ทั้งสองไฟล์ให้ตรงกัน
-- ฐานเดิม: knowledge/school-bot/build/db/schoolbot_db.sql Rev7 (32 ตาราง PK-only) + target INF/Migrations/002_lesson_import_source.sql
--          + 2 ตาราง Lesson Missions ที่มีในโค้ดแต่ไม่มีใน Rev7 (SchoolBotDbContext.cs:221-244, entity SchoolBotLessonMission*.cs)
-- เขียนโดย arch 2026-11-18 · ปรับ Rev 10 2026-11-19 · สถานะ: ร่าง รอทดสอบบน PostgreSQL ว่าง (SL-P1-01c) · arch ไม่ได้รันไฟล์นี้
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
--   5. deploy backend ที่ entity/DbContext/DatabaseSelfCheck ตรงกับ baseline 46 ตาราง (SL-P1-02) แล้วรัน DatabaseSelfCheck
--      ผู้ใช้ตกลง 2026-11-19: reset แต่ละ env ทำ "พร้อม deploy โค้ด P1-02" เท่านั้น (โค้ดวันนี้ยังใช้ SchoolId) — precheck รันล่วงหน้าได้
--   6. Desktop ที่เคย activate ใน env นั้นต้อง activate ใหม่ด้วย license ใหม่ขององค์กร (entitlement เก่าใช้ไม่ได้)
--   ไม่มี seed: หลักสูตรกลางล้างทิ้งไม่ต้องสร้างกลับ (AD-24); TAdmin ทุกคนมีสิทธิ์เต็มเหมือนเดิม ไม่มีตาราง role ของ TAdmin (AD-25)
--   หลังรัน TAdmin สร้างองค์กร/license/หลักสูตรผ่านหน้าจอ
--   แนะนำทดลองรันบน PostgreSQL ว่างในเครื่อง local ก่อน dev ครั้งแรก เพราะยังไม่มีใครรันสคริปต์นี้
--
-- กติกา schema (ผู้ใช้ตัดสิน):
--   - PRIMARY KEY อย่างเดียว ไม่มี FOREIGN KEY / UNIQUE / CHECK (คงแนวคำสั่งผู้ใช้ 2026-10-26 และ AD-21) — กฎไม่ซ้ำ/การอ้างอิงบังคับในโค้ด
--   - ไม่มี index อื่นนอกจาก PRIMARY KEY (ผู้ใช้สั่ง 2026-11-19 "sql ไม่เอา index only pk" — AD-53)
--     การเพิ่ม index ภายหลังต้องให้ผู้ใช้อนุมัติ และทำเป็น migration แยก (ADR R-18)
--   - ไม่มีคอลัมน์ SchoolId ใน SchoolBot DB อีกต่อไป ทุกตาราง tenant ใช้ "OrgId"; เนื้อหากลาง/ระดับระบบใช้ "OrgId" NULL
--   - SchoolBrightId อยู่ที่ SchoolBotOrganization ที่เดียว
--   - คอลัมน์ audit (IsDelete, CreateBy, CreateDate, UpdateBy, UpdateDate) คงแบบ Rev7; ตาราง Lesson Missions คงรูปตามโค้ด (ไม่มี audit)
--   - ไม่สร้าง role และไม่กำหนดสิทธิ์ฐานข้อมูล (เหมือน Rev7)
--
-- TODO ที่ยังเปิด (ไม่บล็อก baseline):
--   TODO-11 ค่า SchoolBotLevel."MasterCode" ที่ใช้จริง: เฟสแรกรองรับแค่ ป.1–6 = 211–216 (AD-39) ซึ่งอนุมานจากโค้ด SB
--           ต้องยืนยันด้วย SELECT DISTINCT "MasterCode","SubLevel" FROM "TSubLevel" บน DB SchoolBright จริงก่อน TAdmin สร้าง Level (ADR §4.3)
--           เป็น dependency ของ P6 ไม่ใช่ของ P1-01
--   (ไม่ใช่ TODO ของ schema) ค่า "AbsoluteExpiresAt" ของ session standalone ADR ยังไม่กำหนด — คอลัมน์ NOT NULL ไม่มี default โค้ดเป็นผู้ใส่ค่า ตัดสินใน P3
--
-- TODO ที่ปิดใน SL-P1-01a (2026-11-19, ADR Rev 10 + ใบงาน SL-P1-01):
--   TODO-1 ปิด (ผู้ใช้เลือก "คงไว้" 2026-11-19): คง SchoolBotLicense."SchoolName" เป็นชื่อที่พิมพ์บน license
--          (ใช้อยู่ใน backend license/proto/FE — ตัดออกเกินขอบเขต P1)
--   TODO-2 ปิด (ADR Rev 10 §4.8): SchoolBotSession."IdentityProvider" = standalone | schoolbright | tadmin (ตรง claim "src")
--          "ProfileKind" = student | staff | tadmin (ตรง claim "kind" — ไม่ใช้ 'sb_student'/'sb_staff')
--          คง "FamilyKey"/"RotatedAt" เพื่อตรวจ reuse ของ refresh token ทุกองค์กร (AD-54, "RevokeReason" = reuse)
--   TODO-8 ปิด: SchoolBotOrgBindingHistory."ActorAdminId" = varchar(64) เท่า SchoolBotSession."LegacyAdminId" (SchoolBotDbContext HasMaxLength(64))
--   TODO-9 ปิด: "CreateBy"/"UpdateBy" คง integer ตาม Rev7; การกระทำของ TAdmin บันทึกผ่าน SchoolBotAuditEvent."Actor" (varchar)
--          และ SchoolBotOrgBindingHistory."ActorAdminId" (varchar) แทน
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
-- ทั้ง Rev7 (32), Lesson Missions (2) และตาราง Rev8/Rev 10 (เผื่อรันซ้ำ)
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
    public."SchoolBotAssignment",
    public."SchoolBotLoginEvent";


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

-- SchoolBotOrgPolicy — กฎรายองค์กรเฟสแรก: โควตาบัญชีรวมทั้งองค์กร ใช้เฉพาะ standalone (AD-20)
-- กฎ username/password ยังไม่ทำ (AD-14) จะเพิ่มคอลัมน์ด้วย migration ภายหลัง
CREATE TABLE public."SchoolBotOrgPolicy" (
    "SchoolBotOrgPolicyId" integer GENERATED ALWAYS AS IDENTITY (START WITH 1 INCREMENT BY 1 MINVALUE 1 MAXVALUE 2147483647 NO CYCLE) NOT NULL,
    "OrgId" integer NOT NULL,
    "MaxAccounts" integer NOT NULL,                        -- บังคับกรอกตอนสร้างองค์กร standalone ไม่มีค่าเริ่มต้น ไม่ผูก license (AD-47)
                                                           -- นับเฉพาะ SchoolBotUser ที่ Status=active และไม่ถูกลบ;
                                                           -- ลดต่ำกว่าที่มีอยู่: บัญชีเดิมใช้ต่อได้ แต่สร้าง/เปิดเพิ่มไม่ได้ (AD-35)
    "IsDelete" boolean NOT NULL DEFAULT false,
    "CreateBy" integer NULL DEFAULT NULL,
    "CreateDate" timestamptz NULL DEFAULT NULL,
    "UpdateBy" integer NULL DEFAULT NULL,
    "UpdateDate" timestamptz NULL DEFAULT NULL,
    CONSTRAINT "PK_SchoolBotOrgPolicy" PRIMARY KEY ("SchoolBotOrgPolicyId")
);


-- #############################################################################
-- PART B — Section 001: Base, License, Release, Idempotency, Audit (5 ตาราง, จาก Rev7 Section 001)
-- เปลี่ยน: "SchoolId" → "OrgId"
-- #############################################################################

-- SchoolBotLicense — ผูกองค์กร (D8)
CREATE TABLE public."SchoolBotLicense" (
    "SchoolBotLicenseId" integer GENERATED ALWAYS AS IDENTITY (START WITH 1 INCREMENT BY 1 MINVALUE 1 MAXVALUE 2147483647 NO CYCLE) NOT NULL,
    "SchoolName" varchar(200) NOT NULL,                    -- ชื่อที่พิมพ์บน license (TODO-1 ปิด: คงไว้ ผู้ใช้ 2026-11-19)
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


-- #############################################################################
-- PART B — Section 002: Session, Projects (3 ตาราง, จาก Rev7 Section 002) — ตัด SchoolBotStaffRole
-- #############################################################################

-- SchoolBotSession — session/refresh token ของ School Bot ทุกโหมด (ADR Rev 10 AD-54/AD-56, §3.9, data-model §4.8)
--   SB-linked/TAdmin ได้ session จาก exchange (ไม่เก็บ token ของ SchoolBright — เก็บเฉพาะ SHA-256 ใน "SourceTokenHash" เพื่อกันแลกซ้ำ)
--   กติกาไม่ซ้ำของ "TokenHash"/"SourceTokenHash" บังคับในโค้ดใต้ advisory lock (AD-28) ไม่มี UNIQUE/index (AD-53, R-18)
CREATE TABLE public."SchoolBotSession" (
    "SchoolBotSessionId" integer GENERATED ALWAYS AS IDENTITY (START WITH 1 INCREMENT BY 1 MINVALUE 1 MAXVALUE 2147483647 NO CYCLE) NOT NULL,
    "Channel" varchar(16) NOT NULL,                        -- web | desktop | admin (ไม่มีค่าเริ่มต้น — Rev 10 บังคับใส่)
    "IdentityProvider" varchar(16) NOT NULL,               -- standalone | schoolbright | tadmin (= claim "src", TODO-2 ปิด)
    "AccountId" integer NULL,
    "TokenHash" varchar(64) NOT NULL,
    "FamilyKey" uuid NULL,                                 -- กลุ่ม refresh token สำหรับตรวจ reuse (TODO-2 ปิด: คง)
    "RotatedAt" timestamptz NULL,                          -- (TODO-2 ปิด: คง)
    "ProfileKind" varchar(16) NULL,                        -- student | staff | tadmin (= claim "kind")
    "ProfileId" integer NULL,                              -- ref ของ subject: TUser.SId / TEmployee.SEmp (SB-linked), SchoolBotUserId (standalone)
    "LegacyAdminId" varchar(64) NULL,
    "DeviceJkt" varchar(64) NULL,                          -- desktop: hash ของ deviceId (claim "dev")
    "SourceTokenHash" varchar(64) NULL,                    -- Rev 10: SHA-256 (hex) ของ token SchoolBright ที่ใช้ exchange — ไม่เก็บตัว token
    "ExpiresAt" timestamptz NOT NULL,
    "AbsoluteExpiresAt" timestamptz NOT NULL,              -- Rev 10: อายุสูงสุดของ session family (SB-linked/TAdmin = exchange + 12 ชม., OQ-R10-5)
    "RevokedAt" timestamptz NULL,
    "RevokeReason" varchar(32) NULL,                       -- Rev 10: logout | reuse | password_reset | org_disabled | account_inactive | admin
    "IsDelete" boolean NOT NULL DEFAULT false,
    "CreateBy" integer NULL DEFAULT NULL,
    "CreateDate" timestamptz NULL DEFAULT NULL,
    "UpdateBy" integer NULL DEFAULT NULL,
    "UpdateDate" timestamptz NULL DEFAULT NULL,
    "OrgId" integer NULL,                                  -- NULL เฉพาะ session ของ TAdmin (ไม่สังกัดองค์กร)
    CONSTRAINT "PK_SchoolBotSession" PRIMARY KEY ("SchoolBotSessionId")
);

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


-- #############################################################################
-- PART B — Section 011: audit การ login (1 ตาราง, ใหม่ใน Rev 10) — ADR Rev 10 AD-57, data-model §4.8
-- #############################################################################

-- SchoolBotLoginEvent — audit ทุก login (standalone), exchange (SB-linked/TAdmin), refresh, logout · append-only
--   ไม่มีคอลัมน์ audit (IsDelete/CreateBy/...) เพราะไม่แก้ไขแถว และลบด้วย job รายวันเมื่อเกิน 180 วัน (OQ-R10-4)
--   ห้ามเก็บรหัสผ่าน, token ของ SB/School Bot, trustedDeviceToken, OTP และ body ของ response จาก SB
--   รหัสผิด/ล็อก/2FA ของบัญชี SB อยู่ใน TB_LoginAttempts ของ SB ไม่อยู่ที่นี่
--   "OrgId" NULL ได้เมื่อ orgId ที่ส่งมาไม่มีจริง (ค่าที่ส่งมาเก็บใน "OrgIdRequested") หรือเป็น TAdmin
--   ตารางนี้โตเร็ว — ค้นตาม OrgId/Username เป็น sequential scan (PK-only) วัดใน SL-P1-05 (R-18) ก่อนเสนอ index ให้ผู้ใช้อนุมัติ
CREATE TABLE public."SchoolBotLoginEvent" (
    "SchoolBotLoginEventId" bigint GENERATED ALWAYS AS IDENTITY (START WITH 1 INCREMENT BY 1 MINVALUE 1 MAXVALUE 9223372036854775807 NO CYCLE) NOT NULL,
    "OccurredAt" timestamptz NOT NULL,
    "OrgId" integer NULL,
    "OrgIdRequested" integer NULL,
    "Source" varchar(16) NOT NULL,                         -- standalone | schoolbright | tadmin
    "Channel" varchar(16) NOT NULL,                        -- web | desktop | admin
    "Step" varchar(24) NOT NULL,                           -- password | exchange | refresh | logout
    "Username" varchar(100) NULL,                          -- standalone: lower(trim) ของที่พิมพ์ · exchange: NULL
    "ProfileKind" varchar(16) NULL,                        -- รู้เมื่อ map สำเร็จ
    "ProfileId" integer NULL,
    "SessionId" integer NULL,                              -- logical ref → SchoolBotSession (ไม่มี FK)
    "Result" varchar(32) NOT NULL,                         -- success | invalid_credentials | account_locked | account_inactive | org_unavailable | org_mismatch
                                                           -- | use_schoolbright_login | license_required | device_not_entitled | rate_limited | sb_token_invalid
                                                           -- | sb_token_expired | sb_token_reused | sb_unavailable | sb_contract | session_revoked
    "Reason" varchar(200) NULL,                            -- เหตุผลจริงสำหรับคนตรวจ ห้ามมีค่าลับ
    "UpstreamStatus" integer NULL,                         -- HTTP status จาก SB (เฉพาะ exchange)
    "ClientIp" varchar(45) NULL,
    "DeviceJkt" varchar(64) NULL,
    "UserAgent" varchar(256) NULL,
    "RequestId" uuid NOT NULL,
    "LatencyMs" integer NULL,
    CONSTRAINT "PK_SchoolBotLoginEvent" PRIMARY KEY ("SchoolBotLoginEventId")
);


-- ไม่มีส่วน SEED: หลักสูตรกลางไม่ต้องสร้างกลับ (AD-24) และไม่มีตาราง role ของ TAdmin (AD-25)

COMMIT;


-- #############################################################################
-- PART C — VERIFY (อ่านอย่างเดียว รันหลัง COMMIT) — ทุกแถวต้องได้ result = 'ok'
-- จำนวนตารางที่คาด: 46 = 33 (Rev7 32 − StaffRole + Lesson Missions 2) + 13 ตารางใหม่
--   ใหม่ (Rev8): Organization, OrgBindingHistory, OrgPolicy, User, UserCredential, UserRole,
--                Term, Group, GroupMember, GroupTeacher, LearnerLevel, Assignment
--   ใหม่ (Rev 10): LoginEvent
-- #############################################################################

SELECT 'table count = 46' AS check_name,
       CASE WHEN count(*) = 46 THEN 'ok' ELSE 'FAIL: ' || count(*) END AS result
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
SELECT 'PK-only (pg_constraint): no FOREIGN KEY / UNIQUE / CHECK / EXCLUDE constraint',
       CASE WHEN count(*) = 0 THEN 'ok' ELSE 'FAIL: ' || string_agg(rel.relname || '.' || con.conname || '(' || con.contype::text || ')', ', ') END
FROM pg_constraint con
JOIN pg_class rel ON rel.oid = con.conrelid
JOIN pg_namespace nsp ON nsp.oid = rel.relnamespace
WHERE nsp.nspname = 'public' AND rel.relname LIKE 'SchoolBot%'
  AND con.contype NOT IN ('p', 'n')                       -- 'n' = NOT NULL constraint (PostgreSQL 18+) ไม่นับ
UNION ALL
SELECT 'PK-only: no index other than the primary key (AD-53)',
       CASE WHEN count(*) = 0 THEN 'ok' ELSE 'FAIL: ' || string_agg(i.tablename || '.' || i.indexname, ', ') END
FROM pg_indexes i
WHERE i.schemaname = 'public' AND i.tablename LIKE 'SchoolBot%'
  AND i.indexname <> 'PK_' || i.tablename
UNION ALL
SELECT 'every SchoolBot table has exactly one primary key',
       CASE WHEN count(*) = 0 THEN 'ok' ELSE 'FAIL: ' || string_agg(t.table_name, ', ') END
FROM information_schema.tables t
WHERE t.table_schema = 'public' AND t.table_type = 'BASE TABLE' AND t.table_name LIKE 'SchoolBot%'
  AND (SELECT count(*) FROM information_schema.table_constraints tc
       WHERE tc.table_schema = t.table_schema AND tc.table_name = t.table_name
         AND tc.constraint_type = 'PRIMARY KEY') <> 1
UNION ALL
SELECT 'Rev 10: SchoolBotLoginEvent exists with PK_SchoolBotLoginEvent',
       CASE WHEN count(*) = 1 THEN 'ok' ELSE 'FAIL' END
FROM information_schema.table_constraints
WHERE table_schema = 'public' AND table_name = 'SchoolBotLoginEvent'
  AND constraint_type = 'PRIMARY KEY' AND constraint_name = 'PK_SchoolBotLoginEvent'
UNION ALL
SELECT 'Rev 10: SchoolBotLoginEvent has no password/token column',
       CASE WHEN count(*) = 0 THEN 'ok' ELSE 'FAIL: ' || string_agg(column_name, ', ') END
FROM information_schema.columns
WHERE table_schema = 'public' AND table_name = 'SchoolBotLoginEvent'
  AND (column_name ILIKE '%password%' OR column_name ILIKE '%token%')
UNION ALL
SELECT 'Rev 10: SchoolBotSession new columns (AbsoluteExpiresAt NOT NULL, RevokeReason, SourceTokenHash)',
       CASE WHEN count(*) = 3 THEN 'ok' ELSE 'FAIL: found ' || count(*) || ' of 3' END
FROM information_schema.columns
WHERE table_schema = 'public' AND table_name = 'SchoolBotSession'
  AND ((column_name = 'AbsoluteExpiresAt' AND is_nullable = 'NO' AND data_type = 'timestamp with time zone')
    OR (column_name = 'RevokeReason' AND is_nullable = 'YES' AND character_maximum_length = 32)
    OR (column_name = 'SourceTokenHash' AND is_nullable = 'YES' AND character_maximum_length = 64))
UNION ALL
SELECT 'Rev 10: SchoolBotSession.SourceTokenExpiresAt removed',
       CASE WHEN count(*) = 0 THEN 'ok' ELSE 'FAIL' END
FROM information_schema.columns
WHERE table_schema = 'public' AND table_name = 'SchoolBotSession' AND column_name = 'SourceTokenExpiresAt'
UNION ALL
SELECT 'Rev 10: SchoolBotSession.Channel NOT NULL without default',
       CASE WHEN count(*) = 1 THEN 'ok' ELSE 'FAIL' END
FROM information_schema.columns
WHERE table_schema = 'public' AND table_name = 'SchoolBotSession' AND column_name = 'Channel'
  AND is_nullable = 'NO' AND column_default IS NULL
UNION ALL
SELECT 'TODO-1: SchoolBotLicense.SchoolName kept',
       CASE WHEN count(*) = 1 THEN 'ok' ELSE 'FAIL' END
FROM information_schema.columns
WHERE table_schema = 'public' AND table_name = 'SchoolBotLicense' AND column_name = 'SchoolName'
UNION ALL
SELECT 'all SchoolBot tables empty after reset',
       CASE WHEN (SELECT count(*) FROM public."SchoolBotOrganization") = 0
             AND (SELECT count(*) FROM public."SchoolBotLicense") = 0
             AND (SELECT count(*) FROM public."SchoolBotCurriculum") = 0
             AND (SELECT count(*) FROM public."SchoolBotUser") = 0
             AND (SELECT count(*) FROM public."SchoolBotSession") = 0
             AND (SELECT count(*) FROM public."SchoolBotLoginEvent") = 0 THEN 'ok' ELSE 'FAIL' END;

-- =============================================================================
-- Change Log
-- 2026-11-19 arch — SL-P1-01a (ADR Rev 10, data-model §4.8): baseline 45 → 46 ตาราง
--   + SchoolBotLoginEvent (bigint identity, PK-only) ใน Section 011 และในรายการ DROP ของ PART A
--   SchoolBotSession: + "AbsoluteExpiresAt" NOT NULL, + "RevokeReason", + "SourceTokenHash"; − "SourceTokenExpiresAt"; "Channel" ไม่มี default
--   ปิด TODO-1 (คง SchoolName), TODO-2, TODO-8, TODO-9; TODO-11 ยังเปิด
--   VERIFY: นับ 46, ตรวจ pg_constraint ว่าไม่มี FK/UNIQUE/CHECK/EXCLUDE, ตรวจคอลัมน์ Rev 10, ตรวจ LoginEvent ไม่มีคอลัมน์ password/token
--   ไม่เพิ่ม index · ยังเป็น transaction เดียว · arch ไม่ได้รันไฟล์นี้ (ทดสอบใน SL-P1-01c)
-- 2026-11-19 arch — Rev 9 (AD-53): ลบ CREATE INDEX ทั้งหมด, VERIFY ตรวจ PK-only
-- 2026-11-18 arch — สร้างร่างแรก (ADR Rev 4–8)
-- =============================================================================
