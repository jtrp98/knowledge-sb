# Handoff: school-bot Standalone Login — หลัง ADR Rev 10 accepted, เริ่ม P1

> วันที่ 2026-11-19 · project `school-bot` · ผู้ใช้คุยภาษาไทย · ใช้ BAAN + Codex เป็น worker (`baan run --packet ... --agent codex`)
> ถ้าข้อมูลในไฟล์นี้ขัดกับ ADR หรือใบงาน ให้ยึด ADR/ใบงาน

## 1. เอกสารหลัก (อ่านก่อน)
| ไฟล์ | เนื้อหา |
|---|---|
| `knowledge/school-bot/build/architecture/adr-bridge-tenant-001.md` | **ADR Rev 10 Accepted** (§R10, §12.1 บันทึกอนุมัติ + งานติดตาม 7 ข้อ) |
| `.../adr-bridge-tenant-001-bridge.md` | flow login Rev 10 §3.9–3.13, AC-R10-* |
| `.../adr-bridge-tenant-001-data-model.md` | §4.8 `SchoolBotLoginEvent`, `SchoolBotSession` ใหม่ |
| `knowledge/school-bot/build/plan/standalone-login-p0-p1-work-packages.md` | ใบงาน P0/P1 (pm ปรับตาม Rev 10 แล้ว, แตก P1-01a..d, P1-02a/02b) |
| `knowledge/school-bot/build/db/reset-schoolbotdb-rev8.sql` (+ `schoolbot_db.sql` ถ้า arch สร้างแล้ว) | reset SQL — กำลังแก้เป็น 46 ตาราง |

## 2. มติสำคัญของผู้ใช้ (ห้ามเปิดถกใหม่)
- **School Bot แยกเอกเทศจาก SchoolBright**: ห้ามแก้ auth ของ SchoolBright (`AuthService`, `/api/auth/web/login`, default JWT scheme, middleware) — AD-59; ผู้ใช้ "ไม่อยากแก้ gateway มาก" และ "อย่าทับของเดิม"
- **Login (AD-54..58, OQ-R10-1/7)**: FE เลือกองค์กร → ผูก SB: เว็บ/Admin ผ่าน BFF เรียก login เดิมของ SB แล้ว `POST /api/service-school-bot/auth/exchange` แลกเป็น token ของ School Bot (Desktop เรียก SB ตรงแล้ว exchange) · standalone: `/api/service-school-bot/auth/login` · School Bot ออก token ES256 + session เอง · audit `SchoolBotLoginEvent` 180 วัน · session absolute 12 ชม. · TAdmin ย้ายมา login ที่ School Bot ใน P3 · backend ตรวจ token ซ้ำใน P3
- **ไม่มี service key gateway↔backend (AD-62)**: ใช้ NetworkPolicy + `x-caller` เหมือน sb-service-* อื่น
- **P1 (ผู้ใช้ตอบแล้ว)**: TODO-1 คง `SchoolBotLicense."SchoolName"` · reset DB แต่ละ env **พร้อม deploy โค้ด P1-02 เท่านั้น** (precheck dev รันล่วงหน้าได้; ผู้ใช้เป็นคนรัน reset เอง) · แตก P1-02 เป็น 02a (entity/DbContext/memory/DatabaseSelfCheck 46 ตาราง) + 02b (SchoolId→OrgId) · Docker Desktop เปิดแล้ว
- verifier ของงาน auth ใช้ `verifier_tier: "t1"`; worker `t2` สำหรับ risk high
- gateway repo: `AGENTS.md:25` กำหนดให้แก้โค้ดด้วย Claude CLI — Codex จะหยุด; ผู้ใช้เลือกให้ Claude ทำเองใน gateway · ผู้ใช้สั่ง "ข้ามเอกสารกลาง" (production-access.md / operating-standard.md ที่ไม่มีในเครื่อง)

## 3. สถานะงาน
| งาน | สถานะ |
|---|---|
| SL-P0-01 BFF session (sb-web-school-robot `dev/golf`) | commit `8e05c80` — **ยังไม่ push** |
| SL-P0-02 service key | **หยุด** — โค้ดอยู่ใน `git stash` ทั้ง 2 repo ("SL-P0-02 ... paused") ห้าม pop โดยไม่มีมติ |
| SL-P0-03 ถอด School Bot ออกจาก login SB (gateway `dev/golf/school-bot`) | commit `f057dc07` **push แล้ว** · รอ Developer เปิด PR เข้า `release/development` (agent ห้ามเปิด PR) · R-30: ห้าม promote release/development ขึ้น prod ก่อน PR merge |
| BAAN (`C:\src\AICode\baan` `dev/golf`) | commit `66811cc` (verifier_tier), `335e047` + `e57a406` + `3adb109` (external_paths) — **ยังไม่ push** · tests 318/318 |
| ADR Rev 10 | **Accepted** 2026-11-19 · OQ ปิดหมด · เหลืองานสำรวจ SL-P3-SURVEY (วิธีตรวจ token ของ SB โดยไม่แก้ SB) |
| ใบงาน P1 | pm ปรับแล้ว ไม่มีคำถามค้าง |

## 4. งานที่กำลังรันตอน handoff (session เดิม — session ใหม่จะไม่ได้รับผล ให้ตรวจเอง)
1. **เสร็จแล้ว (arch รายงาน 2026-11-19, ยังไม่ commit ใน knowledge, ยังไม่เคยรัน SQL)**: `build/db/reset-schoolbotdb-rev8.sql` = 46 ตาราง + VERIFY ใหม่; `build/db/schoolbot_db.sql` เขียนทับ Rev7 ด้วย PART B (Rev7 อยู่ใน git history ของไฟล์ — ใช้ `git -C knowledge show HEAD:school-bot/build/db/schoolbot_db.sql` ดึงมาจำลองฐานเดิม ก่อน commit); `build/db/schoolbot_db_rollback.sql` ใหม่ (ตรวจว่างก่อน DROP 46 ตาราง); precheck ไม่แก้ · **P1-01c ขั้นทดสอบ**: ชุด A = สร้างฐาน Rev7 จาก git → precheck → `pg_dump` backup → reset → VERIFY `ok` ทุกแถว → reset ซ้ำ → `pg_restore` ได้ 32 ตาราง; ชุด B = `schoolbot_db.sql` บนฐานว่าง → VERIFY → รันซ้ำต้องล้มทั้ง transaction → ใส่ 1 แถวแล้ว rollback ต้องหยุด → ลบแถวแล้ว rollback ต้อง `ok` · ใช้ `postgres:15` (DBA อ้าง 15.19 ยังไม่ยืนยัน) บน port 55432 แล้วลบ container · ข้อสังเกต: `AbsoluteExpiresAt` NOT NULL ไม่มี default → โค้ดเดิมจะ insert session ไม่ได้จน P1-02 (ตรงมติ reset พร้อม deploy); `SchoolBotSession."AccountId"` ความหมายใต้ Rev 10 ให้ P1-02a ตรวจ; เอกสาร db ที่อ้างเลขบรรทัด Rev7 ให้เพิ่มเข้า P1-06 · (เดิม) **arch แก้ P1-01a/01b**: `reset-schoolbotdb-rev8.sql` → baseline 46 ตาราง PK-only (เพิ่ม `SchoolBotLoginEvent`; `SchoolBotSession` +`AbsoluteExpiresAt` +`RevokeReason` +`SourceTokenHash` −`SourceTokenExpiresAt`, ตัด default `'desktop'` ของ `Channel`; ปิด TODO-1/2/8/9; VERIFY 46 ตาราง) และยก PART B เป็น `schoolbot_db.sql` → **ตรวจ**: `git -C knowledge status`, ดู Changelog ใน `build/db/*`; ถ้ายังไม่ครบให้สั่ง arch ทำต่อ
2. ~~test login เดิมของ gateway~~ **เสร็จแล้ว: `WebLoginTests` + `WebTwoFactorTests` บน `f057dc07` ผ่าน 29/29** (Docker, 2026-11-19) — งานติดตาม "รัน WebLoginTests/WebTwoFactorTests" ใน ADR §12.1 ปิดได้ (หมายเหตุ: 2 test ใน `ControllerAuthorizationCoverageTests` ล้มอยู่แล้วบน HEAD เดิม ไม่เกี่ยว)

## 5. ขั้นถัดไป
1. ตรวจผล §4 ทั้งสองข้อ
2. **P1-01c**: ทดสอบ reset SQL บน PostgreSQL container ทิ้งได้ (`docker run --rm -d postgres:16` แล้ว psql รันสคริปต์ + VERIFY) — **ห้ามแตะ DB จริง**; ลบ container หลังทดสอบ
3. ถ้าผ่าน: เขียน packet `C:\src\schoolbright\.baan\sl-p1-02a.packet.json` จากร่างในใบงาน (target `sb-web-school-robot`, `external_paths: ["frontend/**"]` เพราะเครื่องมืออื่นแก้ frontend block-tutorial อยู่, commands `dotnet build/test backend/ServiceSchoolBot.slnx`, risk high, worker t2, verifier t1, `acceptance_approved: false`) → dry-run → **ขออนุมัติผู้ใช้** → `baan decide --approve` → `baan run --resume`
4. P1-06 (เอกสาร) และ SL-P3-SURVEY (อ่านอย่างเดียว) เริ่มขนานได้
5. งานติดตามอื่นดู ADR §12.1

## 6. ข้อควรรู้เรื่องเครื่องมือ
- `baan` ที่ติดตั้งเป็น junction ไป `C:\src\AICode\baan\framework` — แก้ source แล้วมีผลทันที
- packet ใหม่ใช้ฟิลด์ `verifier_tier` และ `external_paths` ได้; dry-run แสดง `verifier_route` ราย package
- คำสั่ง test ที่มี `|` ใน `--filter` ต้องครอบด้วย `"..."` (cmd ตีเป็น pipe)
- `baan status` ยัง error เพราะ run เก่า 2026-11-06 อ้าง path `target/sb-api-gateway` เดิม → ใช้ `baan target check` / ดู `.baan/runs/<id>/status.md` แทน
- หลัง `decide --approve` อาจต้อง `decide --gate <id>` ซ้ำ (approve รีเซ็ต gate) และถ้าเอกสาร pinned เปลี่ยนระหว่างรัน run จะเป็น `stale`
