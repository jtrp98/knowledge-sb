-- =============================================================================
-- Rollback: schoolbot_db_rollback.sql — ย้อนกลับ schoolbot_db.sql (baseline 46 ตาราง PK-only, Rev8 + ADR Rev 10 §4.8)
-- แทน rollback ของ Rev7 (32 ตาราง) — ฉบับ Rev7 อยู่ในประวัติ git ของไฟล์นี้
-- ใช้เฉพาะ: ย้อนการสร้าง baseline ใหม่ด้วย schoolbot_db.sql บนฐานที่ "ยังไม่มีข้อมูล" (เช่น container ทดสอบ SL-P1-01c
--           หรือ env ที่เพิ่งสร้างแล้วพบปัญหาก่อนเปิด writer)
-- ห้ามใช้: กับฐานที่มีข้อมูล หรือเพื่อกลับไป Rev7 (Rev7 ใช้ SchoolId — การกลับไปโค้ดรุ่นเก่าให้ restore จาก backup
--          ที่ทำก่อน reset ตาม reset-schoolbotdb-rev8.sql ขั้นที่ 2 และ ADR §9)
-- DESTRUCTIVE: DROP โครงสร้าง SchoolBot ทั้ง 46 ตาราง — guard ด้านล่างหยุดทันทีเมื่อ
--   (ก) ตารางใดใน 46 ตารางไม่มีอยู่ (LOCK ล้ม) หรือ (ข) ตารางใดมีข้อมูลแม้แถวเดียว
--   ถ้า guard หยุด: คงตารางไว้ทั้งหมด แล้วใช้ pg_dump/restore ตามแผน DBA แทน
-- ทั้งไฟล์รันใน transaction เดียว ไม่ใช้ CASCADE ไม่แตะตารางที่ไม่ใช่ SchoolBot* (รายชื่อชัดเจน ไม่ใช้ pattern)
-- รัน: psql -v ON_ERROR_STOP=1 -f schoolbot_db_rollback.sql
-- สถานะ: ร่าง รอทดสอบใน SL-P1-01c · arch ไม่ได้รันไฟล์นี้
-- =============================================================================

\set ON_ERROR_STOP on

BEGIN;

SET LOCAL row_security = off;
DO $rollback_guard$
DECLARE
    target_name text;
    has_rows boolean;
BEGIN
    FOR target_name IN
        SELECT unnest(ARRAY[
        'SchoolBotActivity',
        'SchoolBotAssessment',
        'SchoolBotAssignment',
        'SchoolBotAttempt',
        'SchoolBotAuditEvent',
        'SchoolBotCourseRun',
        'SchoolBotCourseRunActivity',
        'SchoolBotCriteria',
        'SchoolBotCurriculum',
        'SchoolBotGradeSlot',
        'SchoolBotGradingJob',
        'SchoolBotGroup',
        'SchoolBotGroupMember',
        'SchoolBotGroupTeacher',
        'SchoolBotIdempotency',
        'SchoolBotLearnerLevel',
        'SchoolBotLesson',
        'SchoolBotLessonMissionAccessEvent',
        'SchoolBotLessonMissionAttempt',
        'SchoolBotLevel',
        'SchoolBotLevelPromotionPolicy',
        'SchoolBotLevelProposal',
        'SchoolBotLicense',
        'SchoolBotLicenseBinding',
        'SchoolBotLoginEvent',
        'SchoolBotMission',
        'SchoolBotOrgBindingHistory',
        'SchoolBotOrgPolicy',
        'SchoolBotOrganization',
        'SchoolBotProject',
        'SchoolBotProjectRevision',
        'SchoolBotQuestionBank',
        'SchoolBotRelease',
        'SchoolBotRetakeGrant',
        'SchoolBotScoreExport',
        'SchoolBotScoreMapping',
        'SchoolBotScoreOutbox',
        'SchoolBotScorePreview',
        'SchoolBotScorePreviewItem',
        'SchoolBotScoringPolicy',
        'SchoolBotSession',
        'SchoolBotSubmission',
        'SchoolBotTerm',
        'SchoolBotUser',
        'SchoolBotUserCredential',
        'SchoolBotUserRole'
        ]::text[]) ORDER BY 1
    LOOP
        -- ล็อกค้างถึง COMMIT: กัน writer แทรกหลังตรวจว่าง และถ้าตารางขาด LOCK จะ error ทำให้ abort ทั้งไฟล์
        EXECUTE format('LOCK TABLE public.%I IN ACCESS EXCLUSIVE MODE', target_name);
        EXECUTE format('SELECT EXISTS (SELECT 1 FROM public.%I)', target_name) INTO has_rows;
        IF has_rows THEN
            RAISE EXCEPTION 'หยุด rollback: ตาราง % มีข้อมูล; ต้องคงข้อมูลและใช้ backup/restore ตามแผน DBA', target_name;
        END IF;
    END LOOP;
END;
$rollback_guard$;


-- ไม่มี FK จึง DROP ลำดับใดก็ได้ — เรียงย้อน section ของ schoolbot_db.sql (011 → 000) เพื่ออ่านง่าย

-- Section 011: audit การ login (Rev 10)
DROP TABLE public."SchoolBotLoginEvent";

-- Section 010: Level ของนักเรียนและการมอบหมาย
DROP TABLE public."SchoolBotAssignment";
DROP TABLE public."SchoolBotLearnerLevel";

-- Section 009: เทอมและกลุ่มของ standalone
DROP TABLE public."SchoolBotGroupTeacher";
DROP TABLE public."SchoolBotGroupMember";
DROP TABLE public."SchoolBotGroup";
DROP TABLE public."SchoolBotTerm";

-- Section 008: ผู้ใช้ standalone
DROP TABLE public."SchoolBotUserRole";
DROP TABLE public."SchoolBotUserCredential";
DROP TABLE public."SchoolBotUser";

-- Section 007: Lesson Missions
DROP TABLE public."SchoolBotLessonMissionAttempt";
DROP TABLE public."SchoolBotLessonMissionAccessEvent";

-- Section 006: Level Proposal
DROP TABLE public."SchoolBotLevelProposal";

-- Section 005: GradeSlot, ScoreMapping, ScorePreview, Export, Outbox
DROP TABLE public."SchoolBotScoreOutbox";
DROP TABLE public."SchoolBotScoreExport";
DROP TABLE public."SchoolBotScorePreviewItem";
DROP TABLE public."SchoolBotScorePreview";
DROP TABLE public."SchoolBotScoreMapping";
DROP TABLE public."SchoolBotGradeSlot";

-- Section 004: CourseRun, Policy, Attempt, Submission, Grading
DROP TABLE public."SchoolBotRetakeGrant";
DROP TABLE public."SchoolBotAttempt";
DROP TABLE public."SchoolBotAssessment";
DROP TABLE public."SchoolBotGradingJob";
DROP TABLE public."SchoolBotSubmission";
DROP TABLE public."SchoolBotCourseRunActivity";
DROP TABLE public."SchoolBotScoringPolicy";
DROP TABLE public."SchoolBotCourseRun";

-- Section 003: เนื้อหากลางและคลังข้อสอบ
DROP TABLE public."SchoolBotQuestionBank";
DROP TABLE public."SchoolBotActivity";
DROP TABLE public."SchoolBotCriteria";
DROP TABLE public."SchoolBotMission";
DROP TABLE public."SchoolBotLesson";
DROP TABLE public."SchoolBotCurriculum";
DROP TABLE public."SchoolBotLevelPromotionPolicy";
DROP TABLE public."SchoolBotLevel";

-- Section 002: Session, Projects
DROP TABLE public."SchoolBotProjectRevision";
DROP TABLE public."SchoolBotProject";
DROP TABLE public."SchoolBotSession";

-- Section 001: License, Release, Idempotency, Audit
DROP TABLE public."SchoolBotAuditEvent";
DROP TABLE public."SchoolBotIdempotency";
DROP TABLE public."SchoolBotRelease";
DROP TABLE public."SchoolBotLicenseBinding";
DROP TABLE public."SchoolBotLicense";

-- Section 000: องค์กร
DROP TABLE public."SchoolBotOrgPolicy";
DROP TABLE public."SchoolBotOrgBindingHistory";
DROP TABLE public."SchoolBotOrganization";

COMMIT;


-- VERIFY (อ่านอย่างเดียว รันหลัง COMMIT): ต้องได้ ok
SELECT 'rollback: no SchoolBot table left' AS check_name,
       CASE WHEN count(*) = 0 THEN 'ok' ELSE 'FAIL: ' || string_agg(table_name, ', ') END AS result
FROM information_schema.tables
WHERE table_schema = 'public' AND table_type = 'BASE TABLE' AND table_name LIKE 'SchoolBot%';

-- =============================================================================
-- Change Log
-- 2026-11-19 arch — SL-P1-01b: เปลี่ยนเป็น rollback ของ baseline 46 ตาราง (Rev8 + ADR Rev 10 §4.8, รวม SchoolBotLoginEvent)
--   คง guard แบบ ใบงาน094 (LOCK + ตรวจว่างครบทุกตารางก่อน DROP) · DROP ไม่ใช้ IF EXISTS เพื่อให้ตารางขาดทำให้ล้มทั้งไฟล์
--   เพิ่ม VERIFY หลัง COMMIT · ไม่ใช้กลับไป Rev7 (ใช้ backup แทน)
-- 2026-10-29 — ใบงาน094: เพิ่ม lock+ตรวจว่างครบ 32 ก่อน DROP (Rev7, ดูประวัติ git)
-- =============================================================================
