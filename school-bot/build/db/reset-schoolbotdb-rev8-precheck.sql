-- =============================================================================
-- reset-schoolbotdb-rev8-precheck.sql — ตรวจก่อนล้าง SchoolBot DB (อ่านอย่างเดียว ไม่แก้ข้อมูล)
-- ใช้คู่กับ: reset-schoolbotdb-rev8.sql · ที่มา: ADR adr-bridge-tenant-001 Rev 5 §4.4 (AD-15)
-- เขียนโดย arch 2026-11-18 · สถานะ: ร่าง ยังไม่มีใครรัน · arch ไม่ได้รันไฟล์นี้
--
-- วิธีใช้: รันกับ env ที่จะล้าง (ลำดับ dev → staging → prod) แล้วบันทึกผลทุกตารางลง runbook
--   ถ้าพบแถวที่ดูเป็นการใช้งานจริง (โรงเรียนจริง, license/binding ที่ active, LastCheckedAt ล่าสุดใกล้ปัจจุบัน)
--   ให้ "หยุด" และกลับไปถามผู้ใช้ก่อนรัน reset (ADR R-5)
-- ไฟล์นี้ไม่มี BEGIN/COMMIT และไม่มีคำสั่งแก้ข้อมูล
-- ส่วนที่ 2–4 จะ error ถ้าตารางไม่มีอยู่ (เช่น DB ใหม่) — ข้ามส่วนนั้นได้
-- =============================================================================

-- 1) จำนวนแถวทุกตารางที่ขึ้นต้นด้วย SchoolBot ใน schema public
SELECT t.table_name,
       (xpath('/row/c/text()',
              query_to_xml(format('SELECT count(*) AS c FROM %I.%I', t.table_schema, t.table_name),
                           false, true, '')))[1]::text::bigint AS row_count
FROM information_schema.tables t
WHERE t.table_schema = 'public'
  AND t.table_type = 'BASE TABLE'
  AND t.table_name LIKE 'SchoolBot%'
ORDER BY t.table_name;

-- 2) License ที่ยัง active (ยังไม่หมดอายุ ไม่ถูก revoke ไม่ถูกลบ) แยกตาม SchoolId เดิม
SELECT "SchoolId",
       count(*)                AS active_licenses,
       min("ExpiresAt")        AS earliest_expiry,
       max("ExpiresAt")        AS latest_expiry
FROM public."SchoolBotLicense"
WHERE NOT "IsDelete" AND "RevokedAt" IS NULL AND "ExpiresAt" > now()
GROUP BY "SchoolId"
ORDER BY "SchoolId";

-- 3) Binding (เครื่อง Desktop) ที่ยังผูกอยู่ และการตรวจล่าสุด — ถ้า LastCheckedAt ใกล้ปัจจุบัน แปลว่ามีเครื่องใช้งานอยู่
SELECT "SchoolId",
       count(*)                       AS active_bindings,
       max("LastCheckedAt")           AS last_checked_at,
       max("LastEntitlementExpiresAt") AS last_entitlement_expires_at
FROM public."SchoolBotLicenseBinding"
WHERE NOT "IsDelete" AND "DetachedAt" IS NULL
GROUP BY "SchoolId"
ORDER BY "SchoolId";

-- 4) ร่องรอยการใช้งานแยกตาม SchoolId (session ที่ยังไม่หมดอายุ, งานนักเรียน, project)
SELECT 'SchoolBotSession (not expired)' AS source, "SchoolId", count(*) AS rows
FROM public."SchoolBotSession" WHERE "RevokedAt" IS NULL AND "ExpiresAt" > now() GROUP BY "SchoolId"
UNION ALL
SELECT 'SchoolBotProject', "SchoolId", count(*) FROM public."SchoolBotProject" GROUP BY "SchoolId"
UNION ALL
SELECT 'SchoolBotCourseRun', "SchoolId", count(*) FROM public."SchoolBotCourseRun" GROUP BY "SchoolId"
UNION ALL
SELECT 'SchoolBotAttempt', "SchoolId", count(*) FROM public."SchoolBotAttempt" GROUP BY "SchoolId"
UNION ALL
SELECT 'SchoolBotLessonMissionAttempt', "SchoolId", count(*) FROM public."SchoolBotLessonMissionAttempt" GROUP BY "SchoolId"
ORDER BY 1, 2;

-- 5) เนื้อหากลาง (จะถูกล้างด้วย — ผู้ใช้ยืนยันแล้วว่าไม่ต้อง seed กลับ, AD-24)
SELECT 'SchoolBotCurriculum' AS source, "Lifecycle", count(*) FROM public."SchoolBotCurriculum" GROUP BY "Lifecycle"
UNION ALL
SELECT 'SchoolBotQuestionBank', "Lifecycle", count(*) FROM public."SchoolBotQuestionBank" GROUP BY "Lifecycle"
UNION ALL
SELECT 'SchoolBotRelease', "Lifecycle", count(*) FROM public."SchoolBotRelease" GROUP BY "Lifecycle"
ORDER BY 1, 2;

-- 6) ตารางอื่นใน schema public ที่ไม่ใช่ SchoolBot (reset จะไม่แตะ แต่ให้รู้ว่ามีอะไรอยู่ร่วม)
SELECT table_name
FROM information_schema.tables
WHERE table_schema = 'public' AND table_type = 'BASE TABLE' AND table_name NOT LIKE 'SchoolBot%'
ORDER BY table_name;
