---
title: crm-case-dashboard — Design & Contracts
summary: สถาปัตยกรรม, Data Model และ Design Contracts ทั้งหมดของ crm-case-dashboard
status: approved
updated: 2026-12-30
---

# crm-case-dashboard — Design & Contracts

## crm-case-dashboard — Modules

## Modules

Feature groupings ภายใน module เดียวนี้ (standards/engineering/README.md §1) — derive จาก § Feature-by-Feature Feasibility และกติกาที่ผูกกับ contract section ข้างบน:

1. ภาพรวมเคส (dashboard KPI ทุกการ์ด) — กติกาเมตริก: DES-003 · API/guard: DES-007
2. จัดกลุ่มเคสตามประเภท + จัดอันดับ (groups/[type]/[groupId]) — DES-002
3. สรุปตามโรงเรียน (schools, schools/[schoolId]) — API: DES-007 · wiring: DES-008
4. ตั้งค่า SLA (display-only) — DES-004
5. ตั้งค่า CSAT + ลูปส่ง/เก็บ/escalation — DES-005
6. Insights ×3 (bottlenecks / recurring-tasks / feature-requests) — DES-006
7. ขอบเขตร่วมของโมดูล — มติผู้ใช้: DES-001 · permission/API: DES-007 · frontend wiring: DES-008

---

## crm-case-dashboard — Data Model

## Data Model

ไม่มีตารางใหม่ — สัญญาอยู่ที่ app layer (โมดูลนี้ไม่มี DDL ใด ๆ — อ่านอย่างเดียวจากตารางเดิมของ jabjai-master-single-db)

### A. Settings constants (`src/constants/`)

```ts
// crm-case-sla-setting.constant.ts — default จาก sla-mock.data.ts (ค่าจริงที่ยืนยันแล้ว 2026-08-16)
export const CRM_CASE_SLA_SETTING_VERSION = "v1";
export const CRM_CASE_SLA_CLOCK = { workDays: "MON-FRI", start: "08:30", end: "17:30", criticalCount24h: true, timezone: "Asia/Bangkok" };
export const CRM_CASE_SLA_EXCLUSIONS = ["wait", "offhours", "holiday"]; // thirdparty=false ตาม mockup
export const CRM_CASE_SLA_TARGETS = [
  { severity: "CRITICAL", label: "Critical (P1)", firstResponseMinutes: 15,   closeMinutes: 1440 },
  { severity: "HIGH",     label: "High (P2)",     firstResponseMinutes: 60,   closeMinutes: 4320 },
  { severity: "MEDIUM",   label: "Medium (P3)",   firstResponseMinutes: 240,  closeMinutes: 10080 },
  { severity: "LOW",      label: "Low (P4)",      firstResponseMinutes: 1440, closeMinutes: 20160 },
] as const;

// crm-case-csat-setting.constant.ts — default จาก csat-mock.data.ts
export const CRM_CASE_CSAT_SETTING_VERSION = "v1";
export const CRM_CASE_CSAT_CONFIG = {
  scaleMin: 1, scaleMax: 5, satisfiedThreshold: 4,
  repeatSuppressDays: 7,
  trigger: "closed",                    // MVP active เฉพาะ closed (verified/delay1d เก็บไว้ ยังไม่มี hook)
  channels: { line: true, email: true, inapp: false }, // ส่งจริงเฉพาะ line
  cesQuestionEnabled: true,
} as const;
export const CRM_CASE_CSAT_RULES = [
  { minStars: 1, maxStars: 2, action: "เปิดงานติดตามทันที และแจ้งหัวหน้า Support ในวันเดียวกัน", owner: "หัวหน้า Support", flag: "immediate" },
  { minStars: 3, maxStars: 3, action: "รวมเข้ารายงานรายสัปดาห์เพื่อทบทวนสาเหตุ", owner: "ทีม Support", flag: "weekly" },
  { minStars: 1, maxStars: 2, repeatCount: 2, windowDays: 30, action: "ยกระดับเป็นเคส Rank A และแจ้ง Sale เจ้าของโรงเรียน", owner: "Support + Sale", flag: "immediate" },
] as const;
```

- การแก้ settings = แก้ constant + bump `*_VERSION` + deploy (code review gate ตามปรัชญาของ `crm-sla-rule.constant.ts`)
- **ห้าม reuse ค่า `CRM_SLA_RULES` v2 ของ crm-ai-support** (สูตร priority) — คนละ concept: ของ crm-ai-support = น้ำหนักคำนวณคะแนน, ของโมดูลนี้ = เป้าเวลาตอบ/ปิด + นาฬิกาทำการ

### B. Insights = `TCrmKnowledgeEntry` (Category namespace กันไว้)

| Field ของ `TCrmKnowledgeEntry` | การใช้งาน |
|---|---|
| `Category` | `INSIGHT_BOTTLENECK` \| `INSIGHT_RECURRING_TASK` \| `INSIGHT_FEATURE_REQUEST` (VarChar(50) พอ, prefix `INSIGHT_` = reserved) |
| `Title` | หัวข้อรายการ ("ตั้งค่าปีการศึกษาใหม่ไม่ครบ") |
| `AnswerBody` | **JSON string ตาม contract ด้านล่าง** (Zod validate ฝั่ง app เสมอ) |
| `Status` | editorial gate — `DRAFT`/`APPROVED`/`ARCHIVED` ใช้เป็นสถานะการตรวจของ SA/PM |
| `Version` + `SupersededById` | ประวัติแก้ไขฟรีตามที่ตารางออกแบบไว้ |
| `MenuId` | scoping optional (ผูกระบบที่เกี่ยวข้องได้) |
| `CreateBy`/`UpdateBy` | Logical ref → TAdmin.id2 |

**Contract ของ `AnswerBody` ต่อ Category (Zod schema ฝั่ง app):**

```jsonc
// INSIGHT_BOTTLENECK
{ "cause": "...", "fix": "...", "ownerText": "CS / Onboarding", "caseCount": 214, "reportMonth": "2026-08" }

// INSIGHT_RECURNING_TASK  (sopStatus derive จาก Status ของ entry เอง: ไม่มี=none · DRAFT=drafting · APPROVED=ready)
{ "moduleLabel": "บัญชี/การเงิน · ตั้งค่า", "taskCount": 26, "seasonPeriodText": "มี.ค.–เม.ย. (ปิดปีการศึกษา)" }

// INSIGHT_FEATURE_REQUEST  (requestCount/schoolCount ห้ามเก็บ — derive จริง, dealCount derive จาก TCrmCustomerPromise)
{ "issueId": 123, "productFeatureId": 45 }   // identity link อย่างน้อย 1 ค่า — ใช้ join หาเคส FEATURE ที่ IssueId นี้
```

- **Feature Request**: จำนวน request = นับเคส `AiCategory=FEATURE` ที่ `IssueId` ตรง · จำนวนโรงเรียน = distinct non-null `SchoolId` ของเคสชุดนั้น · จำนวนดีล = นับ `TCrmCustomerPromise` ที่ `PromiseType=FEATURE` และ `ProductFeatureId`/`MenuId` ตรงกับที่ link · trend % = เทียบเคส 30 วันล่าสุด vs 30 วันก่อนหน้า (คำนวณสด ไม่เก็บ)
- **Recurring Task SOP**: "มี SOP แล้ว" = entry `APPROVED` (หรือมี `SupersededById` chain ถึง approved) — ไม่ต้องมี field แยก

---

## crm-case-dashboard — Risks & Dependencies

## Risks & Dependencies

1. **Dependency บน deploy/backfill ของ crm-ai-support**: dashboard/groups อ่าน `AiCategory`/`ComputedPriorityScore` — ยังไม่ deploy = แสดง empty-state ("ยังไม่มีข้อมูลจำแนก") ห้าม crash/ห้ามแสดง 0 หลอกตา (settings/insights ไม่ block — ทำก่อนได้)
2. **Noise ของ MTTR**: `UpdateDate` เขียนทุกครั้งที่แก้เคส — MTTR อาจสูงเกินจริง (ยอมรับตามมติ #2) แก้ภายหลังต้องเพิ่มคอลัมน์ `ClosedAt` = ต้องมี DDL + DBA
3. **68k+ เคสเก่า `AiCategory IS NULL`**: bucket "ยังไม่จำแนก" ต้องชัดเจน อย่าให้ภาพรวมดูครบเมื่อยังไม่ backfill
4. **`TCrmFeedback` ไม่มี unique constraint**: aggregation ต้อง dedupe ต่อเคสที่ app layer ทุกจุด — ลืม = CSAT เพี้ยนเงียบ
5. **Knowledge pollution (ใหม่ — จาก Rev 2)**: insight entry `APPROVED` ต้องไม่โดน QA retrieval ของ crm-ai-support ดึงไปตอบคำถาม — filter `Category NOT LIKE 'INSIGHT_%'` เป็น pre-launch gate
6. **Settings เป็น constant**: เปลี่ยน target = deploy — ความเสี่ยงคือ doc/UI บอกไม่ชัดว่าแก้ที่ไหน (mitigate ด้วย hint ในหน้า + comment หัวไฟล์ constant)
7. **Performance**: aggregate ~10 metric บน 68k+ แถว — ใช้ index ที่มี (`idx_tcrmsupport_issue`, `IX_TCrmSupport_AiCategory_Severity`, partial indexes), รวม query เป็น `$transaction` read-only, ช้าค่อยแตก endpoint (ห้าม cache table ใน MVP)

---

## DES-001 — การตัดสินใจที่ผู้ใช้ยืนยันแล้ว (2026-08-23)

- **Fallback:** ถ้า model ที่อ้าง (TCrmSupport/TCrmFeedback/TCrmKnowledgeEntry/TCrmCustomerPromise/TMenu/TGroupMenu/TCompany) หายไปจาก prisma/jabjai-master-single-db/schema.prisma — หยุด implement ส่วนนั้น, บันทึก drift ใน review.md และเปิด amend design ก่อน (ห้ามสร้างตาราง/คอลัมน์เอง)

| # | ประเด็น | มติ |
|---|---|---|
| 1 | Subsystem/module บน dashboard ผูกกับอะไร | ผูก `TMenu` → รวมระดับ `TGroupMenu` (`active=true`) — `ModuleKey` hardcode ใน mockup เลิกใช้ |
| 2 | สูตร MTTR | avg(`UpdateDate` − `IssueDate`) เฉพาะเคส Status ปิด (alias CLOSED+RESOLVED) — raw elapsed |
| 3 | สิทธิ์ settings | ~~ค่าใหม่~~ → **Rev 2: ไม่มี write แล้ว** — หน้า settings เป็น display-only ใช้ `MENU_SUPPORT_CRM` อ่านเหมือนทั้งโมดูล |
| 4 | CSAT MVP ส่งจริงไหม | ส่ง LINE จริง + เก็บจริง — reuse ลูปเดิม (`crm-line-notify` → `/liff/crm-feedback` → `POST /api/v1/support/crm/feedback` → `TCrmFeedback`) |
| 5 | **เพิ่มตารางใหม่ไหม** | **ไม่เพิ่มเด็ดขาด** — ใช้ของที่ออกแบบไว้แล้วทั้งหมด (ยกเลิก 7 ตารางที่เคยเสนอใน Rev 1) |
| 6 | SLA/CSAT settings เก็บไหน | **Code constant + deploy** — หน้า settings เป็น display-only (ผู้ใช้ยอมรับ trade-off ที่ admin แก้เองผ่าน UI ไม่ได้แล้ว — ย้อนข้อความเดิมใน requirement § Core Features 4–5) |
| 7 | Insights ×3 เก็บไหน | **`TCrmKnowledgeEntry`** Category `INSIGHT_BOTTLENECK` / `INSIGHT_RECURRING_TASK` / `INSIGHT_FEATURE_REQUEST` + เนื้อหา structured JSON ใน `AnswerBody` |
| 8 | จำนวนใน Feature Request | **derive จากเคสจริง** (`AiCategory=FEATURE` + `IssueId` → distinct SchoolId) — ไม่ให้ PM พิมพ์เลขซ้ำกับของจริง (กัน data drift) |
| 9 | DB access ของ agent | read-only เท่านั้น (introspect/read query) — DDL/write เป็นหน้าที่ DBA/user |

— ยึดชุดมติ 9 ข้อข้างบนเป็นข้อผูกพันของ design: ไม่เพิ่มตาราง/DDL เด็ดขาด (มติ #5), settings display-only (มติ #3/#6), จำนวน FR/ดีล derive จากเคสจริง (มติ #8), DB access อ่านอย่างเดียว (มติ #9)

## Feature-by-Feature Feasibility

- **Fallback:** ถ้า model ที่อ้าง (TCrmSupport/TCrmFeedback/TCrmKnowledgeEntry/TCrmCustomerPromise/TMenu/TGroupMenu/TCompany) หายไปจาก prisma/jabjai-master-single-db/schema.prisma — หยุด implement ส่วนนั้น, บันทึก drift ใน review.md และเปิด amend design ก่อน (ห้ามสร้างตาราง/คอลัมน์เอง)

| Feature (requirement § Core Features) | สถานะ | แหล่งข้อมูลจริง |
|---|---|---|
| 1. ภาพรวมเคส (dashboard) | ตรงไปตรงมา | Aggregate server-side ทั้งหมด — `GET /api/v2/support/crm-case/dashboard` คืน payload ครบทุกการ์ด |
| 2. จัดกลุ่มเคสตามประเภท + จัดอันดับ | ตรงไปตรงมา | group ด้วย `AiCategory`, อันดับด้วย `ComputedPriorityScore` (v2) — ห้ามคิดสูตรใหม่ |
| 3. สรุปตามโรงเรียน | ตรงไปตรงมา | Filter `SchoolId` + join `TCompany.sCompany` — route param เปลี่ยน `[schoolName]` → `[schoolId]` |
| 4. ตั้งค่า SLA | ตรงไปตรงมา (display-only) | Constant `CRM_CASE_SLA_SETTING` — seed default จาก mockup ที่ยืนยันแล้ว |
| 5. ตั้งค่า CSAT | ตรงไปตรงมา (display-only) | Constant `CRM_CASE_CSAT_SETTING` + ลูปส่ง/เก็บ reuse ของเดิม |
| 6. Insights (กรอกเอง) | ตรงไปตรงมา | `TCrmKnowledgeEntry` Category `INSIGHT_*` + ฟอร์ม CRUD ของ SA/PM |

## Data Model

- **Fallback:** ถ้า model ที่อ้าง (TCrmSupport/TCrmFeedback/TCrmKnowledgeEntry/TCrmCustomerPromise/TMenu/TGroupMenu/TCompany) หายไปจาก prisma/jabjai-master-single-db/schema.prisma — หยุด implement ส่วนนั้น, บันทึก drift ใน review.md และเปิด amend design ก่อน (ห้ามสร้างตาราง/คอลัมน์เอง)

ไม่มีตารางใหม่ — สัญญาอยู่ที่ app layer (โมดูลนี้ไม่มี DDL ใด ๆ — อ่านอย่างเดียวจากตารางเดิมของ jabjai-master-single-db)

### A. Settings constants (`src/constants/`)

```ts
// crm-case-sla-setting.constant.ts — default จาก sla-mock.data.ts (ค่าจริงที่ยืนยันแล้ว 2026-08-16)
export const CRM_CASE_SLA_SETTING_VERSION = "v1";
export const CRM_CASE_SLA_CLOCK = { workDays: "MON-FRI", start: "08:30", end: "17:30", criticalCount24h: true, timezone: "Asia/Bangkok" };
export const CRM_CASE_SLA_EXCLUSIONS = ["wait", "offhours", "holiday"]; // thirdparty=false ตาม mockup
export const CRM_CASE_SLA_TARGETS = [
  { severity: "CRITICAL", label: "Critical (P1)", firstResponseMinutes: 15,   closeMinutes: 1440 },
  { severity: "HIGH",     label: "High (P2)",     firstResponseMinutes: 60,   closeMinutes: 4320 },
  { severity: "MEDIUM",   label: "Medium (P3)",   firstResponseMinutes: 240,  closeMinutes: 10080 },
  { severity: "LOW",      label: "Low (P4)",      firstResponseMinutes: 1440, closeMinutes: 20160 },
] as const;

// crm-case-csat-setting.constant.ts — default จาก csat-mock.data.ts
export const CRM_CASE_CSAT_SETTING_VERSION = "v1";
export const CRM_CASE_CSAT_CONFIG = {
  scaleMin: 1, scaleMax: 5, satisfiedThreshold: 4,
  repeatSuppressDays: 7,
  trigger: "closed",                    // MVP active เฉพาะ closed (verified/delay1d เก็บไว้ ยังไม่มี hook)
  channels: { line: true, email: true, inapp: false }, // ส่งจริงเฉพาะ line
  cesQuestionEnabled: true,
} as const;
export const CRM_CASE_CSAT_RULES = [
  { minStars: 1, maxStars: 2, action: "เปิดงานติดตามทันที และแจ้งหัวหน้า Support ในวันเดียวกัน", owner: "หัวหน้า Support", flag: "immediate" },
  { minStars: 3, maxStars: 3, action: "รวมเข้ารายงานรายสัปดาห์เพื่อทบทวนสาเหตุ", owner: "ทีม Support", flag: "weekly" },
  { minStars: 1, maxStars: 2, repeatCount: 2, windowDays: 30, action: "ยกระดับเป็นเคส Rank A และแจ้ง Sale เจ้าของโรงเรียน", owner: "Support + Sale", flag: "immediate" },
] as const;
```

- การแก้ settings = แก้ constant + bump `*_VERSION` + deploy (code review gate ตามปรัชญาของ `crm-sla-rule.constant.ts`)
- **ห้าม reuse ค่า `CRM_SLA_RULES` v2 ของ crm-ai-support** (สูตร priority) — คนละ concept: ของ crm-ai-support = น้ำหนักคำนวณคะแนน, ของโมดูลนี้ = เป้าเวลาตอบ/ปิด + นาฬิกาทำการ

### B. Insights = `TCrmKnowledgeEntry` (Category namespace กันไว้)

| Field ของ `TCrmKnowledgeEntry` | การใช้งาน |
|---|---|
| `Category` | `INSIGHT_BOTTLENECK` \| `INSIGHT_RECURRING_TASK` \| `INSIGHT_FEATURE_REQUEST` (VarChar(50) พอ, prefix `INSIGHT_` = reserved) |
| `Title` | หัวข้อรายการ ("ตั้งค่าปีการศึกษาใหม่ไม่ครบ") |
| `AnswerBody` | **JSON string ตาม contract ด้านล่าง** (Zod validate ฝั่ง app เสมอ) |
| `Status` | editorial gate — `DRAFT`/`APPROVED`/`ARCHIVED` ใช้เป็นสถานะการตรวจของ SA/PM |
| `Version` + `SupersededById` | ประวัติแก้ไขฟรีตามที่ตารางออกแบบไว้ |
| `MenuId` | scoping optional (ผูกระบบที่เกี่ยวข้องได้) |
| `CreateBy`/`UpdateBy` | Logical ref → TAdmin.id2 |

**Contract ของ `AnswerBody` ต่อ Category (Zod schema ฝั่ง app):**

```jsonc
// INSIGHT_BOTTLENECK
{ "cause": "...", "fix": "...", "ownerText": "CS / Onboarding", "caseCount": 214, "reportMonth": "2026-08" }

// INSIGHT_RECURNING_TASK  (sopStatus derive จาก Status ของ entry เอง: ไม่มี=none · DRAFT=drafting · APPROVED=ready)
{ "moduleLabel": "บัญชี/การเงิน · ตั้งค่า", "taskCount": 26, "seasonPeriodText": "มี.ค.–เม.ย. (ปิดปีการศึกษา)" }

// INSIGHT_FEATURE_REQUEST  (requestCount/schoolCount ห้ามเก็บ — derive จริง, dealCount derive จาก TCrmCustomerPromise)
{ "issueId": 123, "productFeatureId": 45 }   // identity link อย่างน้อย 1 ค่า — ใช้ join หาเคส FEATURE ที่ IssueId นี้
```

- **Feature Request**: จำนวน request = นับเคส `AiCategory=FEATURE` ที่ `IssueId` ตรง · จำนวนโรงเรียน = distinct non-null `SchoolId` ของเคสชุดนั้น · จำนวนดีล = นับ `TCrmCustomerPromise` ที่ `PromiseType=FEATURE` และ `ProductFeatureId`/`MenuId` ตรงกับที่ link · trend % = เทียบเคส 30 วันล่าสุด vs 30 วันก่อนหน้า (คำนวณสด ไม่เก็บ)
- **Recurring Task SOP**: "มี SOP แล้ว" = entry `APPROVED` (หรือมี `SupersededById` chain ถึง approved) — ไม่ต้องมี field แยก

---

## DES-002 — Subsystem & Grouping Rules

- **Fallback:** query กลุ่มล้มเหลวหรือสคีมาไม่ตรง — groups API คืนรายการว่าง + flag pendingScore ทุกกลุ่ม และ log ผ่าน handleError(err, "[CRM_CASE_DASHBOARD_...]") ห้าม crash หน้า groups

1. **Subsystem tile** = `TGroupMenu` ที่ `active=true` (ไม่ใช่ `actvice`) — path `TCrmSupport.MenuId → TMenu.groupmenuid → TGroupMenu`, filter `DeleteDate IS NULL` ทุกชั้น
2. **เคส `MenuId IS NULL`** → bucket **"ไม่ระบุระบบ"** แสดงท้ายเสมอ — ห้าม drop เงียบ ๆ
3. **Tab ของ `groups/[type]`** = `AiCategory` 4 ค่า — mapping จาก mockup: `bug→BUG`, `feature→FEATURE`, `task→TASK`, `question→QA`
4. **นิยาม "กลุ่ม"** = เคส `AiCategory` เดียวกัน + `MenuId` เดียวกัน (groupId = `MenuId` หรือ `"none"`)
5. **อันดับกลุ่ม** = max → avg ของ `ComputedPriorityScore` ในกลุ่ม (score NULL ห้ามนับ, กลุ่มไม่มี score ไปท้าย + badge "รอคะแนน")
6. **Case detail**: thread = `TCrmSupportComment`, timeline จาก timestamp ที่มีจริง (`IssueDate`/`StartDate`/`DueDate`/`UpdateDate`), CSAT เคสจาก `TCrmFeedback` — ข้อจำกัด: ไม่มี status-history audit ในระบบเดิม แสดงได้แค่สถานะปัจจุบัน

— ผูก subsystem จากสคีมาเดิมเท่านั้น (ไม่เพิ่มตาราง/คอลัมน์) และคง bucket "ไม่ระบุ" สำหรับเคส MenuId IS NULL ไว้ท้ายเสมอ — ไม่ drop เงียบ ๆ

---

## DES-003 — Metrics & Ranking Rules (ห้ามตีความเอง)

- **Fallback:** metric ใดคำนวณไม่ได้ (timestamp ขาด / score NULL / 0 คำตอบ) คืน null ให้หน้าแสดง empty state ห้ามแสดง 0 หลอกตา; ถ้า aggregate ทั้ง payload ล้มเหลว → handleError(err, "[CRM_CASE_DASHBOARD_...]") คืน error มาตรฐาน

Filter ร่วมทุก metric: `DeleteDate IS NULL` + ช่วงวันที่จาก query param

| Metric | สูตร |
|---|---|
| เคสเปิดค้าง | นับ `Status IN STATUS_ALIASES.OPEN + IN_PROGRESS` |
| MTTR | `avg(UpdateDate − IssueDate)` เฉพาะเคสปิด (CLOSED+RESOLVED aliases) ที่ timestamp ครบ · delta < 0 ตัดออก+log · raw elapsed ไม่ปรับ business-hours (MVP) |
| CSAT Score | `% satisfied (Score ≥ SatisfiedThreshold)` + avg stars จาก `TCrmFeedback` join เคสที่ปิดในช่วง (dedupe ต่อเคส เลือก `CrmFeedbackId` มากสุด — ตารางไม่มี unique constraint) · 0 คำตอบ = empty state ห้ามแสดง 0% |
| กราฟรายวัน | นับสร้าง (`IssueDate`) vs ปิด (`UpdateDate` ของเคสปิด) — pattern `crm.repository.ts:380-391` |
| Top schools | group by `SchoolId` + join `TCompany.sCompany`, NULL → "ไม่ระบุ" |
| Top subsystems | § Subsystem ข้อ 1–2 |
| Top urgent | เคสเปิด sort `ComputedPriorityScore DESC NULLS LAST` take N |
| Type breakdown | นับตาม `AiCategory` + bucket "ยังไม่จำแนก" — ผลรวมต้องเท่าเคสในช่วง |
| SLA level กลุ่ม | อายุเคสเปิดเก่าสุด เทียบ `closeMinutes` ของ `CRM_CASE_SLA_TARGETS` ที่ severity สูงสุดในกลุ่ม: >100%=danger, >70%=warn, else ok · ไม่มี severity → ok |

KPI ทุกใบ aggregate server-side — ห้ามคำนวณจาก `dataSource` ของตารางที่ถูก filter/pagination

— ทุก KPI aggregate server-side ที่ dashboard route เดียว (GET /api/v2/support/crm-case/dashboard) — ห้ามคำนวณ/สรุปจาก dataSource ที่ถูก filter/pagination ฝั่ง frontend

---

## DES-004 — SLA Settings Rules (display-only)

- **Fallback:** อ่าน/ตรวจ constant ไม่ผ่าน — GET /settings/sla คืน 500 ผ่าน handleError(err, "GET /api/v2/support/crm-case/settings/sla") และหน้า settings แสดง error state ต่อ (ห้าม upsert ค่า default ลง DB เพราะไม่มีตาราง config)

1. `GET /settings/sla` อ่านจาก `CRM_CASE_SLA_SETTING*` คืนค่าให้หน้าแสดง — **ไม่มี PATCH**
2. หน้าแสดง hint ชัด: "แก้ไขค่านี้ผ่าน code review (`crm-case-sla-setting.constant.ts`) แล้ว deploy"
3. `StartEvent/StopEvent` option อื่นที่ไม่ใช่ `IssueDate→UpdateDate` ยังไม่มี timestamp ต้นทางรองรับ — MTTR ล็อกสูตรเดิมเสมอ ไม่ว่า constant จะระบุอะไร

— settings เป็น versioned code constant + deploy (display-only) และ MTTR ล็อกสูตร IssueDate→UpdateDate เสมอ ไม่ว่า StartEvent/StopEvent ใน constant จะระบุ option อื่น

---

## DES-005 — CSAT Rules

- **Fallback:** suppress check throw → ข้าม suppression รอบนั้นและส่ง LINE ปกติ (log ต่อท้าย pushAndLog เดิม); escalation push ล้มเหลว → log เท่านั้น ห้าม rollback การ insert คะแนน

1. **Reuse ลูปเดิมทั้งหมด** — ไม่แตะ `crm-line-notify.service.ts` ยกเว้นจุดเดียว: เพิ่ม suppress check (ข้อ 3)
2. Trigger MVP = `closed` (ตรงของเดิม) — `verified`/`delay1d` อยู่ใน constant แต่ยังไม่มี hook (Later)
3. **Suppress ถามซ้ำ**: ก่อนแนบปุ่ม feedback เช็คว่าโรงเรียนนี้มี `TCrmFeedback` ของเคสที่ปิดใน `repeatSuppressDays` วันล่าสุด — best-effort: เช็คล้ม = ส่งปกติ ห้ามบล็อกการแจ้งเตือนปิดเคส
4. Channels: ส่งจริงเฉพาะ `line` — email/inapp แสดงใน settings แต่ inactive (Later)
5. **Escalation**: ใน `POST /feedback` หลัง insert (ห้าม rollback การรับคะแนน) ถ้าตรง rule `flag=immediate` → push LINE หากลุ่ม Support (group id จาก env/config ของทีม — ถ้าไม่มีตั้งค่า = ข้าม) · rule "ต่ำซ้ำ 2 ครั้ง" นับ feedback ต่ำของ SchoolId ใน 30 วัน
6. CES question toggle อ่านจาก constant — LIFF form ซ่อนคำถามเมื่อปิด (เก็บลง `Reasons` เดิม)
7. Known risk รับมาจากของเดิม: endpoint รับคะแนนไม่มี token/auth (`?id=` ทายได้) — fix ต้องอยู่ที่ v1 crm ไม่ใช่ scope นี้

— reuse ลูปเดิมทั้งหมด (crm-line-notify → /liff/crm-feedback → POST /api/v1/support/crm/feedback → TCrmFeedback) แตะจุดเดียวคือ suppress check ก่อนแนบปุ่ม feedback — best-effort ห้ามบล็อกการแจ้งเตือนปิดเคส

---

## DES-006 — Insights Rules

- **Fallback:** AnswerBody ไม่ผ่าน Zod → คืน 400 ผ่าน handleError พร้อม issue ที่ผิด; ถ้า filter INSIGHT_% ฝั่ง crm-ai-support ยังไม่ deploy — คง entry ไว้ที่ DRAFT เท่านั้น (block การ APPROVED ใช้จริง) จนกว่า owner จะลง filter

1. กรอกเองล้วน (ไม่ auto-detect) — ผ่านฟอร์ม CRUD บน `TCrmKnowledgeEntry` Category `INSIGHT_*` ตาม § Data Contracts B
2. **สิทธิ์เขียน**: `INSIGHT_BOTTLENECK` + `INSIGHT_RECURRING_TASK` = `CRM_AI_SA` · `INSIGHT_FEATURE_REQUEST` = `CRM_AI_PM` (reuse ค่าเดิมจาก `permission.constant.ts`) · อ่าน = `MENU_SUPPORT_CRM`
3. Soft delete = `Status=ARCHIVED` (workflow ของตาราง) — ไม่ลบแถว
4. `reportMonth` format `YYYY-MM` validate ด้วย Zod
5. ⚠️ **Cross-module guard (บังคับก่อนปล่อย insights)**: retrieval QA ของ crm-ai-support ดึง entry `Status=APPROVED` ไปตอบลูกค้า — ต้องเพิ่ม filter `Category NOT LIKE 'INSIGHT_%'` ที่ query นั้น กัน insight โดนดึงไปตอบคำถาม (แตะโค้ด cross-module 1 จุด — ต้องประสาน owner crm-ai-support)
6. หน้า insights แสดงเดือนล่าสุด default + เลือกย้อนได้ · ตัวเลขทั้งหมด format ฝั่ง frontend

— ใช้ workflow ของตารางเดิม (DRAFT/APPROVED + SupersededById) แบ่งสิทธิ์เขียน SA (bottleneck/recurring) และ PM (feature request) และห้ามเก็บ counts/deals — derive สดจากเคส + TCrmCustomerPromise; ก่อนปล่อย insights ต้องลง filter Category NOT LIKE 'INSIGHT_%' ที่ QA retrieval ของ crm-ai-support (แตะโค้ด cross-module 1 จุด — ประสาน owner)

---

## DES-007 — Permission & API Surface

- **Fallback:** session ไม่ผ่าน → guardCrmCase คืน 401/403 มาตรฐานทันที; error ภายใน route ใด → handleError(err, "[CRM_CASE_DASHBOARD_...]") คืน response รูปแบบเดียวกันทุก endpoint ไม่ปล่อย stack trace ออกนอก API

| หน้า/ทรัพยากร | อ่าน | เขียน |
|---|---|---|
| Dashboard, groups, schools, case detail, insights, **settings (display-only)** | `MENU_SUPPORT_CRM` | — |
| Insights CRUD | `MENU_SUPPORT_CRM` | `CRM_AI_SA` (bottleneck/recurring) · `CRM_AI_PM` (feature request) |

```
GET   /api/v2/support/crm-case/dashboard                      # payload ครบทุกการ์ด — query: from, to (z.coerce)
GET   /api/v2/support/crm-case/groups/[type]                  # กลุ่ม + อันดับ
GET   /api/v2/support/crm-case/groups/[type]/[groupId]        # รายละเอียดกลุ่ม + เคส (pagination บังคับ)
GET   /api/v2/support/crm-case/cases/[id]                     # header + thread + csat + assignee
GET   /api/v2/support/crm-case/schools                        # search + pagination
GET   /api/v2/support/crm-case/schools/[schoolId]             # สรุป + เคส (pagination บังคับ)
GET   /api/v2/support/crm-case/settings/sla                   # อ่าน constant → display
GET   /api/v2/support/crm-case/settings/csat                  # อ่าน constant → display
GET/POST       /api/v2/support/crm-case/insights/bottlenecks       # + [id] PATCH/ARCHIVE → TCrmKnowledgeEntry
GET/POST       /api/v2/support/crm-case/insights/recurring-tasks   # + [id] PATCH/ARCHIVE
GET/POST       /api/v2/support/crm-case/insights/feature-requests  # + [id] PATCH/ARCHIVE (counts/deals compute สด)
```

- ทุก list pagination ด้วย `buildPagination` · error ผ่าน `handleError(err, "[CRM_CASE_DASHBOARD_...]")` · guard แยกไฟล์ `{resource}.guard.ts`
- ไม่มี endpoint write ของ settings — ตัดค่า permission `support.crm_case.settings_manage` ที่เคยเสนอใน Rev 1 (ไม่จำเป็นแล้ว)
- Form flow ที่เหลือ (insights) เดิน Modal confirm → API → StatusModal success/error ตาม standards/engineering/README.md

— ใช้สิทธิ์เดิม MENU_SUPPORT_CRM (อ่านทุกหน้า รวม settings display-only) และ CRM_AI_SA / CRM_AI_PM (เขียน insights ตาม kind) — ไม่สร้าง permission ใหม่ (ตัด support.crm_case.settings_manage ของ Rev 1 แล้ว)

---

## DES-008 — Frontend Wiring Notes (mockup → ของจริง)

- **Fallback:** endpoint ใดยังไม่พร้อม/คืน error — หน้านั้นแสดง loading/empty state จาก service layer ต่อ (ห้าม fallback กลับไป mock data ที่ลบไปแล้ว); ต้องย้อนจริงให้ revert wiring commit ทั้งชุดพร้อมกัน

| จุดที่แตะ | การเปลี่ยนแปลง |
|---|---|
| `_data/crm.types.ts` + `crm-mock.data.ts` | ลบเมื่อ wire เสร็จ — type infer จาก Zod (z.infer) |
| `ModuleKey` (fin/acct/…) | dynamic จาก `TGroupMenu` (key=`groupmenuid`) |
| `CaseTypeKey "question"` | แก้เป็น `QA` |
| Route `schools/[schoolName]` | → `schools/[schoolId]` |
| `SchoolRow.region`/`size` | ซ่อน chip (ไม่มี column ต้นทาง — ดู Open Questions) |
| `CaseStatus` mockup | map alias จริง OPEN/In Progress/Resolved/Closed — "Ready for test" ตัด |
| หน้า settings/sla + csat | จากฟอร์มแก้ไข → **display-only card** + hint แก้ผ่าน code |
| Charts | ส่ง `theme` prop ผูก dark mode ทุกตัว |

— wire ข้อมูลจริงแทน mock ทั้งหมดตามตารางข้างบน — ไม่มี mock fallback หลัง wire; ตัวเลขทุกตัว format ฝั่ง frontend จาก payload server

## Modules

- **Fallback:** endpoint ใดยังไม่พร้อม/คืน error — หน้านั้นแสดง loading/empty state จาก service layer ต่อ (ห้าม fallback กลับไป mock data ที่ลบไปแล้ว); ต้องย้อนจริงให้ revert wiring commit ทั้งชุดพร้อมกัน

Feature groupings ภายใน module เดียวนี้ (standards/engineering/README.md §1) — derive จาก § Feature-by-Feature Feasibility และกติกาที่ผูกกับ contract section ข้างบน:

1. ภาพรวมเคส (dashboard KPI ทุกการ์ด) — กติกาเมตริก: DES-003 · API/guard: DES-007
2. จัดกลุ่มเคสตามประเภท + จัดอันดับ (groups/[type]/[groupId]) — DES-002
3. สรุปตามโรงเรียน (schools, schools/[schoolId]) — API: DES-007 · wiring: DES-008
4. ตั้งค่า SLA (display-only) — DES-004
5. ตั้งค่า CSAT + ลูปส่ง/เก็บ/escalation — DES-005
6. Insights ×3 (bottlenecks / recurring-tasks / feature-requests) — DES-006
7. ขอบเขตร่วมของโมดูล — มติผู้ใช้: DES-001 · permission/API: DES-007 · frontend wiring: DES-008

## Risks & Dependencies

- **Fallback:** endpoint ใดยังไม่พร้อม/คืน error — หน้านั้นแสดง loading/empty state จาก service layer ต่อ (ห้าม fallback กลับไป mock data ที่ลบไปแล้ว); ต้องย้อนจริงให้ revert wiring commit ทั้งชุดพร้อมกัน

1. **Dependency บน deploy/backfill ของ crm-ai-support**: dashboard/groups อ่าน `AiCategory`/`ComputedPriorityScore` — ยังไม่ deploy = แสดง empty-state ("ยังไม่มีข้อมูลจำแนก") ห้าม crash/ห้ามแสดง 0 หลอกตา (settings/insights ไม่ block — ทำก่อนได้)
2. **Noise ของ MTTR**: `UpdateDate` เขียนทุกครั้งที่แก้เคส — MTTR อาจสูงเกินจริง (ยอมรับตามมติ #2) แก้ภายหลังต้องเพิ่มคอลัมน์ `ClosedAt` = ต้องมี DDL + DBA
3. **68k+ เคสเก่า `AiCategory IS NULL`**: bucket "ยังไม่จำแนก" ต้องชัดเจน อย่าให้ภาพรวมดูครบเมื่อยังไม่ backfill
4. **`TCrmFeedback` ไม่มี unique constraint**: aggregation ต้อง dedupe ต่อเคสที่ app layer ทุกจุด — ลืม = CSAT เพี้ยนเงียบ
5. **Knowledge pollution (ใหม่ — จาก Rev 2)**: insight entry `APPROVED` ต้องไม่โดน QA retrieval ของ crm-ai-support ดึงไปตอบคำถาม — filter `Category NOT LIKE 'INSIGHT_%'` เป็น pre-launch gate
6. **Settings เป็น constant**: เปลี่ยน target = deploy — ความเสี่ยงคือ doc/UI บอกไม่ชัดว่าแก้ที่ไหน (mitigate ด้วย hint ในหน้า + comment หัวไฟล์ constant)
7. **Performance**: aggregate ~10 metric บน 68k+ แถว — ใช้ index ที่มี (`idx_tcrmsupport_issue`, `IX_TCrmSupport_AiCategory_Severity`, partial indexes), รวม query เป็น `$transaction` read-only, ช้าค่อยแตก endpoint (ห้าม cache table ใน MVP)

## Unresolved Open Questions

- **Fallback:** endpoint ใดยังไม่พร้อม/คืน error — หน้านั้นแสดง loading/empty state จาก service layer ต่อ (ห้าม fallback กลับไป mock data ที่ลบไปแล้ว); ต้องย้อนจริงให้ revert wiring commit ทั้งชุดพร้อมกัน

1. Region/ขนาดโรงเรียน — `TCompany` ไม่มีคอลัมน์ต้นทางชัดเจน → MVP ซ่อน chip
2. Timeline รายจุด — ไม่มี status-history table → เปิด requirement ใหม่ถ้าต้องการ
3. CSAT trigger `verified`/`delay1d` + channel email/inapp — ยังไม่มี hook (Later)
4. Chat-CSAT (`TQueueCsatSurvey`) จะรวมเข้า metric "ความพึงพอใจภาพรวม" ไหม — Later (คนละ entity ต้องแยกนิยามชัดก่อน)

## Change Log

- **Fallback:** endpoint ใดยังไม่พร้อม/คืน error — หน้านั้นแสดง loading/empty state จาก service layer ต่อ (ห้าม fallback กลับไป mock data ที่ลบไปแล้ว); ต้องย้อนจริงให้ revert wiring commit ทั้งชุดพร้อมกัน

- 2026-09-13: ผูกโครงสร้าง design evidence กับ sb-web-helper @ d98d4e5db59acdb0363a1c12eae3bd22993340da (branch dev/golf) — เพิ่ม DES-001..DES-008 พร้อม Contract/DEC/EVD-001..EVD-025 ครบทุก contract section, เปลี่ยนหัวข้อ "Data Contracts" เป็นหัวข้อ Data Model (เนื้อหาเดิมคงครบ), เพิ่มหัวข้อ Modules — เป็นการจัดโครงสร้าง/ผูกหลักฐานเท่านั้น ไม่แก้กติกาหรือมติใด
- 2026-08-23 (Rev 2): **ยกเลิก 7 ตารางใหม่ทั้งหมด** ตามมติผู้ใช้ "ไม่เพิ่มตาราง เพราะออกแบบตารางมาแล้ว" — ยืนยันสิ่งที่มีจริงด้วย `npx prisma db pull` (194 models) + regenerate schema-map: SLA/CSAT settings → code constants (ผู้ใช้ยอมรับ trade-off admin แก้ UI ไม่ได้ — ย้อน requirement § Core Features 4–5), insights ×3 → `TCrmKnowledgeEntry` Category `INSIGHT_*` + JSON contract, FR counts derive จากเคสจริง, ดีล derive จาก `TCrmCustomerPromise` — เพิ่ม pre-launch gate: filter `Category NOT LIKE 'INSIGHT_%'` ที่ QA retrieval ของ crm-ai-support · ตัด permission ใหม่ `settings_manage` (ไม่มี write settings แล้ว) · จด discovery `TQueueCsatSurvey` = CSAT คิวแชท (คนละ entity)
- 2026-08-23 (Rev 1): เขียน design ชุดแรก + ปิด Open Questions 3+1 ข้อ (subsystem=TGroupMenu · MTTR=UpdateDate−IssueDate เฉพาะเคสปิด · settings permission ใหม่ · CSAT ส่ง LINE จริง) — ข้อความเดิมถูกแทนที่ด้วย Rev 2 นี้

