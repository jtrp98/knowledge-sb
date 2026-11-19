---
module: auth
owner: pm
status: draft
updated: 2026-11-19
---

# School Bot — ใบงาน Standalone Login P0/P1

ผู้ใช้อนุมัติ ADR Rev 9 เมื่อ 2026-11-19 (และอนุมัติ Rev 10 ในวันเดียวกัน ดูหมายเหตุด้านล่าง) และยืนยัน Bridge เฟสแรกสองแหล่ง ได้แก่ SchoolBright และ School Bot ตาม D56 ใบงานชุดนี้รอตรวจขอบเขตและอนุมัติราย packet ก่อน dispatch การ reset ฐานข้อมูลแต่ละ environment ต้องได้รับคำยืนยันแยกและให้ผู้ใช้เป็นผู้รัน [ADR §5 และ §12](../architecture/adr-bridge-tenant-001.md) · [Spec F1/F2/F8](../../modules/auth/shared/requirements-auth.md) · [มติ D56](../../modules/auth/shared/decisions.md)

> **อัปเดต Rev 10 (2026-11-19 pm)** ผู้ใช้อนุมัติ ADR Rev 10 แล้ว (แชท "อนุมัติ Rev 10") ใบงาน SL-P1-01..06 ด้านล่างปรับตาม [ADR §R10.3](../architecture/adr-bridge-tenant-001.md) โดยเก็บข้อความเดิมไว้เป็นประวัติ (ส่วนที่ถูกแทนขีดฆ่า ส่วนที่เพิ่มขึ้นต้นด้วย "Rev 10") · ดูหัวข้อ "AC กลางของ Rev 10" ซึ่งใช้กับทุกใบงาน และ "ลำดับ P1 / เริ่มได้ทันที / ต้องให้ผู้ใช้" ท้ายตารางลำดับงาน · **สถานะ packet: ยังไม่มี packet ที่ dispatch ได้** (เหตุผลที่หัวข้อ "Packet แรก")

Targets ที่ BAAN ลงทะเบียนคือ `school-bot` (`target/sb-web-school-robot`, `dev/golf`) และ `sb-api-gateway` (`target/schoolbright-microservice/sb-api-gateway`, `dev/golf/school-bot`) พาธและไฟล์ด้านล่างอ้างจาก ADR ให้ `check` ยืนยันพาธจริง, `owns`, target/branch, AC และ source, คำสั่ง build/test และ cwd ก่อนประกอบ packet พร้อมบันทึก acceptance ของ run นั้น `LESSONS-GATEWAY` เป็น run เดิมที่อ้างพาธเก่า ใช้เป็นประวัติได้

## ผลตรวจการทำงาน P1

| ใบงาน | หลักฐาน |
|---|---|
| SL-P1-01 | ผู้ใช้รายงาน VERIFY Rev 10 ผ่าน 17/17 ข้อ ผู้ใช้เป็นผู้รัน SQL และเลือกข้ามการซ้อมกู้คืน |
| SL-P1-02 | การย้ายข้อมูลไป OrgId อยู่ใน commit 395bf5f, a0f84ff และ 069d1ab. DatabaseSelfCheck ผ่าน 46 ตาราง 641 ฟิลด์ |
| SL-P1-03/04 | School Bot มี gRPC จัดการองค์กร หน้า TAdmin และกติกา license ที่ผูก OrgId. Backend ผ่าน 4,523 tests รวม 4 กรณีบน PostgreSQL ชั่วคราว. Gateway มี route TAdmin และ proto ตรงกับ School Bot |
| SL-P1-05 | Playwright กับ Gateway fixture ผ่าน 5 กรณี. Gateway School Bot, WebLoginTests และ WebTwoFactorTests รวมผ่าน 161 กรณีหลังเชื่อม route. Desktop license/project test และ vet ผ่าน. ผู้ใช้เลือกข้ามการวัด p95/p99 ด้วยข้อมูลจำลองขนาดใหญ่ เพราะปริมาณข้อมูลจริงต่ำกว่าขนาดที่ตั้งไว้ |
| SL-P1-06 | DBML Rev 10 ผ่าน parser v2 และชื่อคอลัมน์ตรง baseline 46 ตาราง 641 ฟิลด์ ปรับสัญญา identity, idempotency และรายการ PII ของ LoginEvent แล้ว |

## ลำดับงาน

| ใบงาน | เจ้าของที่เสนอ | รออะไร |
|---|---|---|
| SL-P0-01 BFF session | build · School Bot frontend | `done-local` · [หลักฐาน BUG-006](../../shared/defects/BUG-006.md) |
| SL-P0-02 Gateway ↔ backend | build · Gateway และ School Bot backend | **หยุด (2026-11-19)** ตามมติผู้ใช้ให้ยกเลิก service key · งานอยู่ใน git stash · ดูสถานะใต้หัวข้อ SL-P0-02 |
| SL-P0-03 ถอด device entitlement ของ School Bot ออกจาก login ของ SB | build · Gateway | `done-local` · commit `f057dc07` · **รอ Developer push + เปิด PR เข้า `release/development`** |
| SL-P1-01 DB baseline และ reset gate | DBA · Knowledge และผู้ใช้ดำเนินการตาม environment | ตรึง TODO ของ schema ก่อนตรวจฐานทดสอบ ใช้หลักฐานแยกก่อน reset ฐานร่วม · **Rev 10:** แก้ reset script เป็น 46 ตาราง (`SchoolBotLoginEvent` + คอลัมน์ session) และปิด TODO-1/2/8/9 **ก่อนตรึง baseline** · **สถานะ: P1-01a เริ่มได้ทันที** (ดู "ลำดับ P1") |
| SL-P1-02 Storage และ SelfCheck | build · School Bot backend | schema ที่ตรึงจาก P1-01 บน PostgreSQL ทดสอบ · **Rev 10:** 46 ตาราง · ตรวจโค้ดวันนี้พบว่า backend ไม่มี `OrgId` เลย (ยังเป็น `SchoolId` ทั้งหมด) จึงเสนอแตกเป็น 02a/02b |
| SL-P1-03 องค์กรและ TAdmin | build · School Bot backend/frontend | P1-02 และสัญญาเชื่อม P1-04 ส่วน bind ที่เอกสารขัดกันรอ arch/spec · **Rev 10:** ไม่เปลี่ยนขอบเขต (TAdmin login ย้ายไป P3) |
| SL-P1-04 Org context และ license | build · School Bot backend และ Gateway | P1-02 และสัญญาเชื่อม P1-03 เรียงกับ P0-02 ในส่วนที่ `owns` ซ้อน · **Rev 10:** P0-02 หยุดแล้ว ไม่มี `owns` ซ้อน · `ResolveByOrgId` เป็นทางหลัก |
| SL-P1-05 Integration และ performance | check · School Bot/Gateway | P0 และ P1-01–04 พร้อมสำหรับตรวจรวมบนชุดทดสอบ · **Rev 10:** เพิ่มวัด query ของ login audit (R-18) และ AC-R10-1/2 |
| SL-P1-06 Knowledge ตาม ADR | arch/spec · Knowledge | ADR accepted และข้อสรุปของเอกสารที่เกี่ยวข้อง · **Rev 10:** เพิ่ม dbml/data dictionary ของ `SchoolBotLoginEvent` |

ADR แนะนำให้จบ P0 ก่อนตรวจรวม P1 งานเตรียม DB และงานคนละไฟล์เดินคู่กันได้เมื่อ `owns` ชัดและมีผู้เขียนทีละคนต่อ repo ให้ส่ง P2/P3 ต่อหลัง P1 ผ่านเกณฑ์ที่เกี่ยวข้องและบันทึกหลักฐานแล้ว [ADR §5](../architecture/adr-bridge-tenant-001.md)

## AC กลางของ Rev 10 (ใช้กับทุกใบงานที่แตะ gateway)

ที่มา [AD-59, AD-62 และ AC-R10-1](../architecture/adr-bridge-tenant-001.md) · ทุก packet ที่ `owns` อยู่ใน `sb-api-gateway` ต้องมี acceptance สามข้อนี้ทุกครั้ง และ `check` ตรวจด้วย diff ไม่ใช่การอ่านรายงานของ build

| รหัส | เกณฑ์ | วิธีตรวจ |
|---|---|---|
| AC-G1 (AD-59) | **ห้ามแตะ auth ของ SchoolBright** diff ของ PR ต้องไม่มีไฟล์ในรายการ: `AuthService`, `LoginRequest`/`LoginRequestValidator`, `ApplicationServiceExtensions`, `WebAuthController`, `WebLoginService`, `WebStaffAuthController`, `StaffLoginService`, default JWT scheme (`JwtKeyRing`, การตั้ง auth ใน `ApiServiceExtensions`), middleware (`UseForwardedHeaders`, rate limiting, `GatewayCallMetadataInterceptor`) และตาราง login ของ SchoolBright · แตะได้เฉพาะ School Bot slice (`SchoolBotRequestPreparation`, `SchoolBotRegistration`, `SchoolBotHttpPipeline`, controller ของ `/api/service-school-bot/**`, scheme `SchoolBotIdp` แบบ named scheme ไม่เปลี่ยน default) และต้องแตะน้อยที่สุดตามมติ "ไม่อยากแก้อะไร gateway มากนัก" | `git diff --name-only <base>..HEAD` เทียบรายการห้าม ต้องว่าง · ผ่านเป็นหลักฐานแนบ packet |
| AC-G2 (AD-62) | **ไม่มี service key** diff และ config ต้องไม่มี `x-sb-service-key`, `ServiceSchoolBotKey`, `ServiceSchoolBotKeyNext` และไม่มี startup check ของ key · backend ใช้ NetworkPolicy + `x-caller` เดิม · ห้าม pop git stash ของ SL-P0-02 | `git grep` สามคำนี้ต้องไม่พบใน diff ที่เพิ่มบรรทัด |
| AC-G3 (regression) | `/api/auth/login` และ `/api/auth/web/login` ของ SB ผ่านชุดทดสอบเดิม (AC-R10-2) และ gateway start ได้เมื่อไม่มี public key ของ `SchoolBotIdp` โดยกระทบเฉพาะ route School Bot (AC-R10-3) เมื่อ packet นั้นแตะ pipeline ที่เกี่ยวข้อง | test เดิม + test ใหม่ตามขอบเขต · ถ้า Docker ปิดให้บันทึกว่าไม่ได้รัน ห้ามนับเป็นผ่าน |

## ลำดับ P1 — เริ่มได้ทันที และต้องให้ผู้ใช้

ลำดับพึ่งพา: **P1-01a → P1-01b → (ผู้ใช้เปิด Docker) P1-01c → P1-02a → P1-02b → P1-04 ∥ P1-03 → P1-05** · P1-06 เดินขนานหลัง P1-01a · P0 ที่เหลือคือ PR ของ `f057dc07` (ผู้ใช้) · ไม่มีใบงาน P1 ที่ต้องรอ P0-02 อีกแล้ว

| ขั้น | งาน | เริ่มได้ทันที? | ผู้ทำ | หมายเหตุ |
|---|---|---|---|---|
| P1-01a | แก้ `build/db/reset-schoolbotdb-rev8.sql` ตาม Rev 10 §4.8 และปิด TODO (ดูใต้ SL-P1-01) | **ใช่ ไม่ต้องรอผู้ใช้** (TODO-1 ปิดแล้ว: ผู้ใช้เลือก "คงไว้" 2026-11-19) | arch/DBA (ไฟล์อยู่ `build/db/` ไม่ใช่ `build/architecture/`) | ไม่แตะ `target/` |
| P1-01b | ยกเฉพาะ PART B เป็น `schoolbot_db.sql` และปรับ `schoolbot_db_rollback.sql` เป็น 46 ตาราง | ใช่ หลัง P1-01a | arch/DBA | |
| P1-01c | ทดสอบ reset บน PostgreSQL ว่างแบบทิ้งได้ (VERIFY ทุกข้อ `ok` + ซ้อมกู้คืน) | **Docker Desktop ผู้ใช้เปิดแล้ว (2026-11-19)** จึงทำได้ทันทีที่ P1-01a/b เสร็จ | build รันบน container ทิ้งได้ | ห้ามแตะ DB จริง |
| P1-01d | precheck + backup + reset ต่อ environment (dev → staging → prod) | **ไม่ ผู้ใช้เป็นคนรันเอง** | ผู้ใช้ | **ผู้ใช้ตกลงแล้ว (2026-11-19):** ทำ **พร้อม deploy โค้ด P1-02** เท่านั้น เพราะโค้ดวันนี้ยังใช้ `SchoolId` ทั้งหมด reset ก่อนโค้ดพร้อมจะทำให้ backend เดิมใช้ฐานไม่ได้ · precheck (อ่านอย่างเดียว) รันล่วงหน้าได้เพื่อเก็บหลักฐาน |
| P1-02a/b | entity/DbContext/memory/SelfCheck 46 ตาราง แล้วตามด้วย `SchoolId→OrgId` ผ่านชั้น service/repository (**ผู้ใช้อนุมัติการแตก 02a/02b แล้ว 2026-11-19**) | ไม่ รอ P1-01a/b ตรึง และ P1-01c ผ่าน | build (Codex ผ่าน BAAN) | **ยังไม่มี packet** ดูหัวข้อ "Packet แรก" |
| P1-06 | dbml/data dictionary ของ `SchoolBotLoginEvent` และข้อความ Rev 10 | ใช่ หลัง P1-01a | arch/spec | |
| (ขนาน) SL-P3-SURVEY | สำรองวิธีตรวจ token ของ SB 3 ชนิดโดยไม่แก้ SB (R-32 ตัวกั้น P3 ส่วน SB-linked) | ใช่ งานอ่านอย่างเดียว | arch/survey | ไม่ใช่ P1 แต่อยู่บน critical path ของ P3 จึงเสนอให้เริ่มระหว่าง P1 |
| (ขนาน) งานตรวจ NetworkPolicy | R-27..R-29, AC-R10-9 ต่อ env | **ไม่ ต้องมีสิทธิ์เข้า cluster/ผู้ดูแล infra** | ผู้ใช้/เจ้าของ infra + check | ไม่ใช่ใบงานโค้ด |
| (ผู้ใช้) PR `f057dc07` | push + เปิด PR เข้า `release/development` และรัน `WebLoginTests`/`WebTwoFactorTests` ด้วย Docker ก่อน merge | ไม่ ผู้ใช้/Developer | ผู้ใช้ | R-30 ห้าม promote ก่อน merge |
| (ผู้ใช้) อนุมัติ packet | `acceptance_approved` ราย packet | - | ผู้ใช้ | |

## Packet แรก (สถานะ 2026-11-19)

**ยังไม่มี packet ที่ dispatch ได้ จึงไม่ได้เขียน `.baan/sl-p1-*.packet.json`** เหตุผล

1. SL-P1-01 เป็นงาน SQL/เอกสารใน `knowledge/` ไม่ใช่โค้ดใน `target/` จึงไม่ใช่งานสำหรับ Codex ใน `sb-web-school-robot/backend`
2. SL-P1-02 ต้องการ schema 46 ตารางที่ตรึงแล้ว (P1-01a/b) และผ่านการทดสอบบน PostgreSQL ว่าง (P1-01c ต้องมี Docker) ก่อน มิฉะนั้น acceptance ที่ว่า "mapping ตรง baseline" ไม่มีอะไรให้เทียบ
3. สภาพโค้ดวันนี้ (grep 2026-11-19): `OrgId`, `OrgContext`, `OrgResolver` และ `SchoolBotLoginEvent` **ไม่มีเลย** ใน `backend/src` ส่วน `SchoolBotSession` ยังมี `SourceTokenExpiresAt` ตาม Rev 8 งาน P1-02 จึงใหญ่ (45 ตารางเปลี่ยนจาก `SchoolId` เป็น `OrgId` ทั่วชั้น entity/repository/memory/gRPC) ไม่ควรใส่ packet เดียว
4. ส่วนที่ไม่ต้องรอ schema (เช่น interface `OrgResolver`) พึ่ง entity `SchoolBotOrganization` ที่ P1-02 ต้องสร้าง จึงไม่ใช่ packet อิสระ

**ร่าง packet แรกที่จะเขียนเมื่อ P1-01c ผ่าน (ยังไม่อนุมัติ ยังไม่ใช่ไฟล์ packet)** SL-P1-02a · `kind: code` · `risk: high` · target `school-bot` (`C:\src\schoolbright\target\sb-web-school-robot`, `dev/golf`) · `owns` เสนอแคบสุด: `backend/src/ServiceSchoolBot.Infrastructure/Entities/SchoolBotDb/**`, `backend/src/ServiceSchoolBot.Infrastructure/Common/Databases/SchoolBotDbContext.cs`, `backend/tools/ServiceSchoolBot.DatabaseSelfCheck/**`, ชุดทดสอบ storage ที่ตรงส่วนใน `backend/tests/ServiceSchoolBot.Tests/` (ให้ `check` ยืนยันพาธจริงก่อน) · `external_paths: ["frontend/**"]` (ไฟล์ block-tutorial ที่เครื่องมืออื่นแก้อยู่) · commands: `dotnet build backend/ServiceSchoolBot.slnx`, `dotnet test backend/ServiceSchoolBot.slnx` · `worker_tier` t2 (Codex) · `verifier_tier` ต่างผู้ทำ (เสนอ t1 เพราะ high-risk schema) · acceptance ต้องอ้าง source เป็น `reset-schoolbotdb-rev8.sql` (PART B ที่ตรึงแล้ว) และ [data model §4.8](../architecture/adr-bridge-tenant-001-data-model.md) · ห้ามแตะ `Application/**` และ gRPC (เป็น 02b)

## P0 — Hardening

### SL-P0-01 — ตรวจ session ที่ BFF

ผู้ใช้อนุมัติแผน 2026-11-19 งานผ่าน unit test, production build และ Playwright ในเครื่องด้วย Gateway จำลอง [BUG-006](../../shared/defects/BUG-006.md)

- **ชนิดและขอบเขต** `bugfix` · high · School Bot frontend พาธตั้งต้นคือ `middleware.ts`, `lib/auth.ts`, BFF login/proxy routes และชุดทดสอบตรงส่วน
- **ก่อนแตะโค้ด** ให้ `build` ใช้ `baan survey --eval` ยืนยันสังกัดและ `owns` แล้วเสนอแผนแก้บั๊กพร้อมสมมติฐานต้นเหตุและ AC-BUG ภายใต้กระบวนการ BAAN วัดผล Red/Green ด้วยการทดสอบเงื่อนไข config และสัญญาการตรวจ session ในชุดทดสอบภายใน พร้อมบันทึก defect ที่ `shared/defects/` ของโครงการ
- **ส่งมอบ** ตรวจลายเซ็นก่อนเชื่อ session ใช้ `SESSION_SECRET` ที่กำหนดไว้ ปิด shared-password/fallback ใน non-dev และปฏิเสธแบบ fail closed เมื่อ session ใช้ไม่ได้
- **เกณฑ์และหลักฐาน** บันทึกผลทดสอบควบคุมว่า session ที่ตรวจสอบแล้วใช้งานได้, session ที่ไม่ผ่านการตรวจถูกปฏิเสธ, token หมดอายุพากลับ login ตาม AC-1.6 และ SchoolBright login เดิมผ่านตาม AC-1.7 ตรวจผลเมื่อ config ขาดและเมื่อบริการต้นทางไม่พร้อมตามพฤติกรรมที่อนุมัติ [ADR §5](../architecture/adr-bridge-tenant-001.md) · [Spec F1](../../modules/auth/shared/requirements-auth.md)

### SL-P0-02 — ยืนยันบริการ Gateway ↔ backend และหมุน key

> **สถานะ: หยุด (2026-11-19)**
> - ผู้ใช้สั่ง "ทำแบบที่เคยทำมา เพราะไม่อยากแก้อะไร gateway มากนัก" จึงยกเลิก `x-sb-service-key`/`ServiceSchoolBotKey`/`ServiceSchoolBotKeyNext`
> - BAAN run ถูก cancel และงานที่ยังไม่ commit ถูกเก็บใน git stash ของ school-bot (`dev/golf`, เฉพาะ `backend/`) และ gateway (`dev/golf/school-bot`) gateway กลับเป็น commit ล่าสุด
> - ห้าม pop stash เข้า branch โดยไม่มีมติใหม่
> - backend ใช้ NetworkPolicy + `x-caller` เหมือน `sb-service-*` อื่น ตาม ADR Rev 10 (Proposed) AD-62 ส่วนมาตรการที่เหลือเป็นงานตรวจ ไม่ใช่ใบงานโค้ด (R-27..R-29, AC-R10-9 ใน [ADR §R10](../architecture/adr-bridge-tenant-001.md))
> - **P0 ที่เหลือ**: SL-P0-01 (`done-local`, commit `8e05c80`) และ SL-P0-03 (`done-local`, commit `f057dc07`)
> - เนื้อหาใบงานด้านล่างเก็บไว้เป็นประวัติ

- **ชนิดและขอบเขต** `code` · high · แยก packet ต่อ target ฝั่ง Gateway เริ่มที่ `SchoolBotRequestPreparation.cs` และ `DeviceEntitlementVerifier.cs` ฝั่ง School Bot เริ่มที่ `ConfiguredGatewayPeerVerifier.cs` และ `SchoolBotGrpcRunner.cs` รวม config references และชุดทดสอบตรงส่วน หากเสนอใช้ Common interceptor ให้ Light review ตาม ADR
- **ส่งมอบ** ใช้ `ServiceSchoolBotKey` และ `ServiceSchoolBotKeyNext` ตามสัญญา rotation ให้บริการ fail closed ตอนเริ่มหาก config ขาดตามข้อยกเว้น dev/memory ใน ADR เก็บค่าในแหล่ง secret และตรวจการปกปิดใน log/trace
- **เกณฑ์และหลักฐาน** บันทึก contract test ว่าการเรียกที่ได้รับอนุญาตและเส้นทาง SchoolBright เดิมผ่าน ฝั่ง backend ตอบ `Unauthenticated` เมื่อขาด key หรือ key ไม่ผ่านการตรวจ ช่วงหมุน key ยอมรับทั้งสองค่าและเมื่อถอนแล้วรับเฉพาะค่าปัจจุบัน เอกสาร rollout ระบุเงื่อนไข fallback ที่คนอนุมัติตาม ADR §9 [ADR §3.8, §5 และ §9](../architecture/adr-bridge-tenant-001.md)

### SL-P0-03 — ถอด device entitlement ของ School Bot ออกจาก login ของ SchoolBright

> **สถานะ: `done-local` (2026-11-19)**
> - commit `f057dc07` บน gateway `sb-api-gateway` branch `dev/golf/school-bot` ("⬇️ ลบระบบ auth : ถอดการตรวจ device entitlement ของ School Bot ออกจาก login ของ SchoolBright (SL-P0-03)")
> - **ยังไม่ push และยังไม่เข้า `release/development`** Developer ต้องเป็นผู้เปิด PR (agent ห้ามเปิด PR ตาม skill release ของ repo)
> - **P0 รวม**: SL-P0-01 `done-local` (`8e05c80`) · SL-P0-02 หยุด · SL-P0-03 `done-local` (`f057dc07`)

- **ที่มา** มติผู้ใช้ 2026-11-19 "อยากให้แยกเป็นเอกเทศกันเลย" ทำข้อยกเว้นเดียวของ ADR Rev 10 (Proposed) AD-59 ก่อนกำหนดเดิม (เดิมวางเป็น SL-P5-REV) [ADR §R10 และ Bridge §3.12](../architecture/adr-bridge-tenant-001.md)
- **ขอบเขตที่ทำ**
  - คืน `AuthService.cs`, `LoginRequest.cs`, `LoginRequestValidator.cs`, `ApplicationServiceExtensions.cs` เป็นเหมือน `baeb3693^` ทุกบรรทัด
  - ลบ `DeviceEntitlementVerifier.cs`, `IDeviceEntitlementVerifier.cs`, `DeviceEntitlementVerifierTests.cs`
  - คง `License.proto` RPC `VerifyDeviceEntitlement`, `LicenseGrpcRepository`, `ILicenseGrpcRepository` ใน School Bot slice
- **หลักฐาน (coordinator ตรวจ)**
  - `git diff baeb3693^ HEAD -- <4 ไฟล์>` ว่าง
  - build ผ่าน 0 error
  - test School Bot + auth ที่ไม่ใช้ Docker ผ่าน 250/252 อีก 2 ข้อของ `ControllerAuthorizationCoverageTests` (`NewControllers_MustCheckMenuPermission`, `Baselines_OnlyShrink`) ล้มอยู่แล้วบน HEAD ก่อนแก้ ยืนยันด้วยการรันซ้ำบนโค้ดเดิม
  - `WebLoginTests`/`WebTwoFactorTests` **ยังไม่ได้รัน** เพราะ Docker ปิด ควรรันก่อน PR merge
  - ทำโดย Claude Code ไม่ผ่าน verifier ของ BAAN
- **ผลกระทบที่ผู้ใช้ยอมรับ** Desktop (`app/desktopservice.go:342`) ส่ง `deviceEntitlement` ไป `/api/auth/login` แล้วได้ `temporaryToken` → `verification_required` (`app/gatewaysession.go`) Desktop login ใน dev จึงใช้ไม่ได้จนกว่า P3 + P5 ส่วน production ไม่กระทบเพราะ School Bot ยังไม่เปิด (ADR R-25)
- **เงื่อนไข release** `baeb3693`/`2910b33c` อยู่ใน `origin/release/development` แล้วแต่ไม่อยู่ใน `release/production` จึง**ห้าม promote `release/development` ขึ้น production ก่อน PR ของ `f057dc07` merge** (ADR R-30)

## P1 — Organization foundation

### SL-P1-01 — Baseline Rev8 และหลักฐานก่อน reset

> **Rev 10 (2026-11-19) — ปรับก่อนตรึง baseline: 45 → 46 ตาราง** ที่มา [Data model §4.8](../architecture/adr-bridge-tenant-001-data-model.md) และ [ADR §R10.3](../architecture/adr-bridge-tenant-001.md) (AD-57, AD-55, OQ-R10-1/4/5) · แตกเป็นขั้นย่อย P1-01a..d ตาม "ลำดับ P1" ด้านบน · `owns`: `knowledge/school-bot/build/db/` เท่านั้น (ไม่แตะ `target/` และไม่แตะ `build/architecture/`)
>
> **P1-01a — แก้ `reset-schoolbotdb-rev8.sql` (DBA)**
> 1. เพิ่มตารางที่ 46 `SchoolBotLoginEvent` ใน PART B ตาม DDL §4.8 (PK `PK_SchoolBotLoginEvent` PK-only ไม่มี FK/UNIQUE/CHECK/index อื่น, `OrgId` nullable, `OrgIdRequested`, ไม่มีรหัสผ่าน/token) · คอลัมน์ identity เป็น `bigint` ให้ปรับรูปแบบ `GENERATED ALWAYS AS IDENTITY` ให้สอดคล้องกับตารางอื่น (ค่า MAXVALUE ของ bigint ไม่ใช่ 2147483647)
> 2. `SchoolBotSession` (✔ `reset-schoolbotdb-rev8.sql:296-318`): **เพิ่ม** `AbsoluteExpiresAt timestamptz NOT NULL`, `RevokeReason varchar(32) NULL`, `SourceTokenHash varchar(64) NULL` · **ตัด** `SourceTokenExpiresAt` · `Channel` **ตัดค่าเริ่มต้น `'desktop'`** (NOT NULL บังคับใส่) · `IdentityProvider` เปลี่ยนค่าที่อนุญาตเป็น `standalone | schoolbright | tadmin` (แก้คอมเมนต์ `schoolbot` → `standalone`) · `ProfileKind`/`ProfileId` = `kind`/`ref` ของ subject
> 3. VERIFY (PART C): `table count = 45` → **46**, แก้หัวคอมเมนต์ "45 = 33 + 12" เป็น "46 = 33 + 13" (เพิ่ม `LoginEvent`), เพิ่มข้อตรวจคอลัมน์ใหม่ของ session (`AbsoluteExpiresAt`, `RevokeReason`, `SourceTokenHash` มี และ `SourceTokenExpiresAt` ไม่มี, `Channel` ไม่มี default) และตรวจว่า `SchoolBotLoginEvent` มี PK เดียว · ข้อตรวจเดิม (ไม่มี FK/UNIQUE/index อื่น, ทุกตารางมี `OrgId`) ต้องยังผ่านกับตารางใหม่ · แก้หัวไฟล์ "Rev 9" → "Rev 9 + Rev 10 (§4.8)"
> 4. **precheck** (`reset-schoolbotdb-rev8-precheck.sql`) ตรวจฐานเดิมที่ยังมี `SchoolId` จึง**ไม่ต้องแก้** ให้ยืนยันด้วยการอ่านและบันทึกไว้
>
> **สถานะ TODO ที่ต้องปิดก่อนตรึง** (✔ `reset-schoolbotdb-rev8.sql:37-45`)
>
> | TODO | แนวทางปิด | ผู้ตัดสิน |
> |---|---|---|
> | **TODO-1** `SchoolBotLicense."SchoolName"` ซ้ำกับ `SchoolBotOrganization."Name"` | **เสนอ "คง" เป็นชื่อที่พิมพ์บน license** หลักฐาน: `SchoolName` ถูกใช้ใน backend ฝั่ง license (grep 2026-11-19: `LicenseAdminService`, `ILicenseAdminService`, `LicenseGrpcService`, `SchoolBotLicenseRecord`, entity `SchoolBotLicense`, `LicenseRepository.Mapping`, `SchoolBotDbContext.cs:284` และ test 4 ไฟล์) กับ `License.proto` และ FE `frontend/features/licenses/**` (grep พบ 15 ไฟล์ใน frontend/proto รวมกัน) การตัดออกต้องแก้ proto และ FE เกินขอบเขต P1 · ใช้ค่านี้ไปก่อน | ~~ต้องถามผู้ใช้~~ **ปิดแล้ว 2026-11-19: ผู้ใช้เลือก "คงไว้"** (คง `SchoolName` ตามเดิม) |
> | **TODO-2** `SchoolBotSession` `IdentityProvider`/`FamilyKey`/`RotatedAt`/ค่า `ProfileKind` | **ปิดด้วย Rev 10 §4.8:** `IdentityProvider` = `standalone\|schoolbright\|tadmin` (ตรง claim `src`), `ProfileKind` = claim `kind` = `student\|staff\|tadmin` (✔ Bridge §3.9 claims) จึงไม่ใช้ `sb_student`/`sb_staff` · `FamilyKey`/`RotatedAt` **คง** เพราะ `RevokeReason=reuse` ต้องตรวจ reuse ของ refresh token ทุกองค์กรแล้ว (AD-54) | DBA ปิดโดยหลักฐาน ไม่ต้องถามผู้ใช้ (ให้ `check` ยืนยันว่า §3.9 ใช้ `FamilyKey` จริงก่อนตรึง) |
> | **TODO-8** `SchoolBotOrgBindingHistory."ActorAdminId"` ความยาว | **ปิด:** คง `varchar(64)` เท่า `SchoolBotSession."LegacyAdminId"` (✔ `SchoolBotDbContext.cs:424` `HasMaxLength(64)`) ซึ่งครอบคลุมกรณี AdminId เป็นตัวเลข (โค้ดวันนี้ parse เป็น int ✔ `PrincipalResolvers.cs:45`, `ReleaseGrpcService.cs:127`) และสตริง | DBA/build ปิดโดยหลักฐาน ไม่ต้องถามผู้ใช้ |
> | **TODO-9** `CreateBy`/`UpdateBy` เป็น `integer` เก็บ AdminId (string) ของ TAdmin ไม่ได้ | **ปิดตามที่เขียนในสคริปต์:** คง `integer` ตาม Rev7 และบันทึกการกระทำของ TAdmin ผ่าน `SchoolBotAuditEvent."Actor"`/`"ActorAdminId"` (varchar) · ไม่เปลี่ยนใน Rev 10 เพราะ TAdmin เปลี่ยนแค่ทาง login ไม่เปลี่ยนชนิดตัวตน | DBA ปิดโดยหลักฐาน ไม่ต้องถามผู้ใช้ |
>
> **ยังเปิดอยู่ (ไม่ใช่ P1-01):** TODO-11 (ค่า `MasterCode` ต้องอ่านจาก DB จริง เป็น dependency ของ P6) · ค่าเริ่มต้นของ `AbsoluteExpiresAt` สำหรับ standalone (ADR ยังไม่กำหนด) ไม่บล็อก baseline เพราะคอลัมน์ `NOT NULL` ไม่มี default และโค้ดเป็นผู้ใส่ค่า ให้ตัดสินใน P3

- **ชนิดและขอบเขต** `code` · high · DBA ดูแล `build/db/schoolbot_db.sql`, `schoolbot_db_rollback.sql` และหลักฐานจากสคริปต์ Rev8 ให้ตรวจ TODO-1/2/8/9 จากโค้ดหรือข้อมูล schema ที่ได้รับอนุญาตก่อนตรึง baseline และยกเฉพาะ PART B เป็น baseline
- **เกณฑ์บน PostgreSQL ทดสอบแบบทิ้งได้** ตรวจ schema ~~45~~ **46 (Rev 10)** ตาราง, PK และ index สำหรับ PK เท่านั้น, ไม่มี FK/UNIQUE/CHECK เพิ่มเติมหรือข้อมูล seed, ใช้ `OrgId` ในตารางที่เดิมผูก tenant และยอมรับ `OrgId` ว่างสำหรับเนื้อหากลาง หลักฐานรวม schema diff และผล VERIFY ทุกข้อเป็น `ok` พร้อมผลซ้อมกู้คืน
- **ประตูแยกต่อ environment** ผู้ใช้ยืนยัน environment กับ DBA ตรวจผล precheck ว่าปลอดข้อมูลใช้งานจริงและหลักฐาน backup/restore ก่อนยืนยัน reset ให้ผู้ใช้รันและเก็บผล VERIFY หากพบการใช้งานจริง ข้อมูลนับไม่ชัด หรือ VERIFY ไม่ผ่าน ให้หยุดงานใน environment นั้น ก่อนเปิดใช้งานจริง การกู้คืนใช้ backup และโค้ดรุ่นก่อนตาม §9 หลังเริ่มมีผู้ใช้จริงให้ใช้กระบวนการกู้คืนตามแผนของ DBA บันทึกผลกระทบต่อ license/binding และการ activate ใหม่ที่ได้รับอนุมัติ [ADR §4.4 และ §9](../architecture/adr-bridge-tenant-001.md) · [Precheck](../db/reset-schoolbotdb-rev8-precheck.sql) · [Reset Rev8](../db/reset-schoolbotdb-rev8.sql)

### SL-P1-02 — Storage และ DatabaseSelfCheck ให้ตรง baseline

> **ผลตรวจ SL-P1-02a (2026-11-19)** มี EF model สำหรับฐานเป้าหมาย 46 ตารางและ session snapshot ที่แยก `SchoolId` ออกจาก `OrgId` แล้ว `DatabaseSelfCheck` พบ 641 คอลัมน์และตรวจ PK ผ่านแบบไม่เปิด connection ชุดทดสอบ backend ผ่าน 4,514 รายการ บริการยังใช้ context ของฐานเดิมระหว่างเตรียม SL-P1-02b รอผลซ้อม PostgreSQL ของ SL-P1-01c เพื่อตรวจรับ persistence บนฐานทดสอบ

> คู่มือผู้รัน SQL อยู่ใน repo School Bot ที่ `docs/deployment/schoolbot-db-reset-rehearsal.md`

> **Rev 10 (2026-11-19)** ตรึงที่ **46 ตาราง** เพิ่ม entity/mapping `SchoolBotLoginEvent` และคอลัมน์ `SchoolBotSession` (`AbsoluteExpiresAt`, `RevokeReason`, `SourceTokenHash`, ตัด `SourceTokenExpiresAt`, `Channel` ไม่มี default) ทั้ง PostgreSQL และ memory mode · `DatabaseSelfCheck` ตรวจ 46 ตาราง · **ข้อค้นพบ (grep 2026-11-19):** `backend/src` ไม่มี `OrgId`/`OrgContext`/`OrgResolver` เลย (ยังเป็น `SchoolId` ตาม Rev7/8) งานนี้จึงใหญ่ **แตกแล้ว** (ผู้ใช้อนุมัติ 2026-11-19): **02a** entity + `SchoolBotDbContext` + `DatabaseSelfCheck` + memory snapshots ให้ตรง 46 ตาราง (ชั้น Infrastructure/tools เท่านั้น) · **02b** เปลี่ยน `SchoolId→OrgId` ผ่านชั้น repository/service/gRPC ตาม tenant key (ชนกับ P1-04 จึงเรียง 02b ก่อน 04) · เริ่ม 02a ได้หลัง P1-01c ผ่านเท่านั้น · ไม่มีค่าเริ่มต้นของ standalone `AbsoluteExpiresAt` ในใบงานนี้ (ตัดสินใน P3)

- **ชนิดและขอบเขต** `code` · high · School Bot backend กลุ่ม entity, `SchoolBotDbContext`, memory repositories/snapshots และ `DatabaseSelfCheck` รวมชุดตรวจ storage ให้ตกลงขอบเขตไฟล์ persistence ที่ P1-03/04 ต้องใช้
- **เกณฑ์และหลักฐาน** ตรวจ mapping ให้ตรง baseline ทั้ง ~~45~~ **46 (Rev 10)** ตารางและพฤติกรรมเทียบเท่าระหว่าง PostgreSQL ทดสอบกับ memory mode เก็บผล SelfCheck และชุดทดสอบ integration ข้อมูล fixture ใช้เฉพาะการทดสอบ เริ่มได้หลังตรึง schema บนฐานทดสอบ ส่วน cutover รอผลตรวจและโค้ดที่ตรง baseline [ADR §4.4, §4.7 และ §5](../architecture/adr-bridge-tenant-001.md)

### SL-P1-03 — วงจรชีวิตองค์กรใน TAdmin

> **Rev 10 (2026-11-19)** ขอบเขตไม่เปลี่ยน · TAdmin เปลี่ยนแค่ทาง login (SB staff login + `auth/exchange channel=admin` ใน P3, ไม่มีข้อยกเว้นของ AD-58) ส่วน principal `admin:{id}` และ role gate ในใบงานนี้ยังคงเดิม · ทดสอบ role gate ใน P1 ด้วย principal/fixture ของ School Bot เอง ห้ามพึ่ง staff Bearer ของ SB · ถ้า endpoint ใหม่ต้องมี controller ฝั่ง gateway ให้แยก packet ต่อ target `sb-api-gateway` พร้อม **AC-G1/G2/G3 (AD-59, AD-62)** ใน "AC กลางของ Rev 10" · ไม่มี service key · ไม่เพิ่มงานโค้ดฝั่ง BFF/login ใน P1 (SL-P3-BFF)

- **ชนิดและขอบเขต** `code` · high · School Bot endpoints, services, role gate, หน้าจอ TAdmin และชุดทดสอบตรงส่วน ให้ยืนยัน UX sign-off ตามขั้นตอนของโครงการก่อนลงมือส่วน UI และตรึงสัญญา license/resolver ร่วมกับ P1-04
- **เกณฑ์และหลักฐาน** สร้างองค์กรในสถานะปิดและได้องค์กรเดียวเมื่อส่งคำขอเดิมซ้ำ เมื่อสององค์กรขอผูก `SchoolBrightId` เดียวกันพร้อมกันให้สำเร็จเพียงองค์กรเดียว เปิดได้เมื่อมี license active ปิดหรือเลิกผูกโดยรักษาข้อมูล บันทึก audit จำกัด operations ให้ TAdmin และไม่มี operation ลบองค์กร โควตาบังคับเฉพาะการสร้างองค์กร standalone โดยไม่มีค่าเริ่มต้นหรือการผูกกับ license ตาม AC-8.1–8.6 (รวม 8.4b/8.5b), 8.9–8.17 และ AC-2.9c ส่วน AC-1.9/2.7 ตรวจรวมใน P1-05 งานสร้าง admin คนแรกและรีเซ็ตรหัสให้ admin องค์กรอยู่ P3 (AC-8.7/8.8) การบังคับโควตาเมื่อสร้างหรือเปิดบัญชีกลับอยู่ P4 (AC-2.6/2.12/2.13)
- **ข้อสรุปส่วน bind** ผูกครั้งแรกได้แม้มีบัญชีหรือกลุ่มแล้วเมื่อยังไม่เคยเรียนและ TAdmin ยืนยันคำเตือน เก็บบัญชีเดิมไว้ การลบข้อมูลการเรียนถาวรยังนับว่าเคยใช้งานผ่านหลักฐานใน `SchoolBotAuditEvent` ทดสอบการลบถาวรและการผูกพร้อมการเขียนข้อมูลการเรียนตาม AC-8.4b/8.11/8.16 [ADR §4.2](../architecture/adr-bridge-tenant-001-data-model.md)

### SL-P1-04 — Org context, principal และ license entitlement

> **Rev 10 (2026-11-19) — ปรับตาม ADR §R10.3**
> - **`OrgResolver.ResolveByOrgId` เป็นทางหลัก:** `OrgId → OrgContext(SchoolBrightId?, DirectorySource, IsSchoolBotEnabled, license)` resolve ฝั่ง server ทุกองค์กร (`x-org-id` จาก claim `org_id` ซึ่งทำใน P3) · `ResolveBySchoolBrightId` **คงไว้ชั่วคราว** ให้ทาง JWT/`x-school-id` ของ SB ใช้ได้จนถึง P3 แล้วถอดหลัง P3 เสถียร 1 รอบ release (ADR R10.5) · ปฏิเสธโรงเรียนที่ยังไม่ผูกตามเดิม · ✔ ปัจจุบันยังไม่มี `OrgResolver` ใน code (grep) งานนี้สร้างใหม่บน entity ที่ P1-02a/b สร้าง
> - **หน้าที่ฝั่ง gateway ลดลง:** การย้ายไปรับ claim `org_id`/`SchoolBotIdp` ทำใน P3 ไม่ใช่ P1-04 · ส่วน gateway ของ P1-04 จำกัดที่ School Bot slice (proto/สัญญา license ที่มี `org_id` ใน entitlement) และต้องผ่าน AC-G1..G3 · **ไม่มี service key (AD-62)** backend ใช้ NetworkPolicy + `x-caller` เดิม ✔ `ConfiguredGatewayPeerVerifier.cs:8`
> - **ไม่ต้องเรียงตาม SL-P0-02 อีก:** P0-02 หยุดแล้ว (งานที่แตะ `SchoolBotRequestPreparation`/`ConfiguredGatewayPeerVerifier` อยู่ใน stash ไม่อยู่ใน branch และ `DeviceEntitlementVerifier` ถูกลบแล้วใน SL-P0-03) จึงไม่มี `owns` ซ้อนในตอนนี้ · ห้าม pop stash โดยไม่มีมติใหม่
> - **ห้ามแตะ auth ของ SchoolBright (AD-59):** ใส่ AC-G1 เป็น acceptance ของ packet ฝั่ง gateway ทุกตัวของใบงานนี้ (ตรวจด้วย diff ว่าไม่มีไฟล์ในรายการห้าม ไม่ใช่ตามคำบอกของผู้ทำ)
> - **ผูกกับ session ใหม่:** principal `org:{OrgId}:…` และ `org:{OrgId}:sb:{kind}:{userId}` คงรูปเดิม (§4.5) แหล่ง identity เปลี่ยนเป็น claim ของ School Bot ใน P3

- **ชนิดและขอบเขต** `code` · high · School Bot backend และ Gateway แยก `owns` ตาม target เริ่มจาก `OrgResolver`, principal/gRPC metadata, session/idempotency/license repositories, proto และชุดทดสอบตรงส่วน ถ้าแตะ trust/metadata จุดเดียวกับ P0-02 ให้เรียงงานต่อกัน ตรวจสัญญาสองฝั่งเมื่อรวมงาน
- **ส่งมอบ** resolve `OrgContext` ฝั่ง server จากโรงเรียนที่เชื่อถือได้ ใช้ principal ฝั่งผู้ใช้แบบ `org:{OrgId}:…` คง `admin:{id}` สำหรับ TAdmin และใช้ `OrgId` เป็น input ของ hash และ idempotency ตาม §4.5 ผูก license กับ `OrgId` และบรรจุ `org_id` ใน entitlement ที่ลงลายเซ็น โดยคง `school_id` สำหรับ SB-linked
- **เกณฑ์และหลักฐาน** ตรวจการแยกข้อมูลสององค์กร (AC-2.1), การออก license/activate SB (AC-2.2 เฉพาะ SB), resolve องค์กรที่ผูกได้ถูกและปฏิเสธโรงเรียนที่ยังไม่ผูก (AC-2.4/2.5 เฉพาะ resolver), ถอน/หมดอายุแล้ว API ที่ต้องใช้ license ให้ `LICENSE_REQUIRED` โดยองค์กรยังเปิด และต่อแล้วใช้ได้ในคำขอถัดไป (AC-2.3/2.11 เฉพาะ SB) ยืนยัน SB ไม่ถูกบังคับโควตา (AC-2.10) และ Desktop รุ่นเดิม/Web ใช้งาน SB ได้ หน้าเลือกองค์กรที่เหลือของ AC-2.5 อยู่ P3 และ Desktop standalone ของ AC-2.2 อยู่ P5 ส่วน AC ข้ามสองโหมดตรวจครบหลังฟังก์ชันของแต่ละโหมดพร้อม
- **ประเด็น release** ตรวจเฉพาะ signing `kid` หรือ metadata จากช่องทางที่ได้รับอนุญาตตาม R-13 หาก production ใช้ dev key ให้แยกการตัดสินใจก่อน release [ADR §4.4–4.7, §5 และ §6](../architecture/adr-bridge-tenant-001.md) · [Spec F2](../../modules/auth/shared/requirements-auth.md)

### SL-P1-05 — ตรวจรับรวมและวัด R-18

> **Rev 10 (2026-11-19)** เพิ่มเกณฑ์ตรวจ: (1) **AC-R10-1/AC-G1** รัน diff ทุก PR ของทุก target กับรายการห้ามของ AD-59 (ยกเว้น SL-P0-03 ที่ diff ต้องตรงกับการ revert เป็น `baeb3693^`) และ **AC-G2** ไม่มี service key (2) **AC-R10-2** regression `/api/auth/login` และ `/api/auth/web/login` ของ SB (ต้องมี Docker รัน `WebLoginTests`/`WebTwoFactorTests` ที่ยังไม่เคยรันหลัง `f057dc07`) (3) **R-18 ของ login audit:** วัด p95/p99 และ `EXPLAIN (ANALYZE, BUFFERS)` ของ query ตัวแทน "login ของ username X ในองค์กร Y 30 วันล่าสุด" บน `SchoolBotLoginEvent` (PK-only จึง sequential scan) พร้อมสมมติฐานปริมาณข้อมูล และถ้าเกินเกณฑ์ให้ arch เสนอ index `(OrgId, OccurredAt)` ให้ผู้ใช้อนุมัติแยกตาม AD-53 · rate limit ของ login **ห้ามนับจากตารางนี้** ให้ตรวจว่าใช้ตัวนับในหน่วยความจำ/Redis (4) VERIFY ทั้ง 46 ตารางและ SelfCheck · AC-R10-9 (NetworkPolicy) เป็นงานตรวจแยก ไม่ใช่ส่วนของ suite นี้

- **ชนิดและขอบเขต** `code` · high · `check` ตรวจแยกจากผู้แก้ เจ้าของชุดทดสอบแต่ละ target ดูแลเฉพาะ regression, isolation, concurrency และเครื่องมือวัดแบบอ่านข้อมูลบนชุดทดสอบ บันทึก commit, suite/command, environment และ evidence path
- **เกณฑ์และหลักฐาน** ตรวจ P0, ผล VERIFY/SelfCheck, SB Web/Desktop regression, tenant isolation, lifecycle/การเปิดกลับและ license gates (AC-1.9/2.7), การส่งพร้อมกันและ idempotency ตามสัญญา P1-03/04 เก็บ p95/p99 และ `EXPLAIN (ANALYZE, BUFFERS)` จากข้อมูลจำลองขนาดที่ตกลงสำหรับ session lookup, login, roster/attempt, lesson map และ `HasLearningData` สำหรับ flow ที่อยู่เฟสหลังใช้ query ตัวแทนบน fixture และระบุข้อจำกัดของหลักฐาน
- **เกณฑ์ performance** ตรึง workload, ปริมาณข้อมูล และ threshold ก่อนวัด ค่า session lookup ใน R-18 เป็นตัวอย่าง หากเกินเกณฑ์ ให้ arch เสนอหลักฐานราย query และขออนุมัติ migration แยกก่อนเพิ่ม index ส่วน TODO-11 เก็บหลักฐาน master code แบบอ่านอย่างเดียวเมื่อได้รับอนุญาต เป็น dependency ของ P6 [ADR §5, §6 R-18 และ §10](../architecture/adr-bridge-tenant-001.md)

### SL-P1-06 — ปรับ Knowledge ให้ตรง ADR ที่ accepted

อัปเดต Knowledge วันที่ 2026-11-19 แล้ว ดู [สถานะเอกสารรายหัวข้อ](../../modules/auth/shared/follow-ups.md) หลักฐาน as-built ที่ต้องยืนยันใหม่และ UX ของ P6 ยังติดตามในใบงานที่เกี่ยวข้อง

> **Rev 10 (2026-11-19)** เพิ่ม: `schoolbot.dbml`/`schoolbot-integration.dbml`/data dictionary (ตาราง `SchoolBotLoginEvent` และคอลัมน์ session ที่เปลี่ยน, 46 ตาราง) · `pii-inventory-001*` (username, `ClientIp`, `UserAgent`, `DeviceJkt` ใน audit เก็บ 180 วัน ผูก OQ-10 PDPA ก่อนเปิด production) · requirements/มติ auth ให้ตรง AD-54..AD-62 (School Bot เจ้าของ login/token/session ทั้งหมด) และ spec ของ SB-linked ไม่มี `SchoolBotUser` · เริ่มได้หลัง P1-01a

- **ชนิดและขอบเขต** `docs` · medium · arch/spec ดูแล `idempotency-001.md` §1, `data-contract-rules-identity.md`, `table-010.md`, มติ 010/011 และ `modules/auth/INDEX.md` กับ requirements/OQ ตาม §8 โดยรักษา D56 และที่มาของมติ บันทึกความคลาดเคลื่อนของ CourseRun และ Teacher Web ใน knowledge gaps หลังยืนยันหลักฐานใหม่
- **เกณฑ์และหลักฐาน** ลิงก์ถึงเอกสารจริงและผ่าน knowledge lint ที่ใช้กับ packet ยืนยันสัญญาที่อ้างยังตรงกัน งาน baseline/rollback อยู่ P1-01 ส่วน Quiz R12 และเอกสาร UX เรื่องการมอบหมายให้ spec/survey/ui รับต่อใน P6 ตาม §8 [ADR §12](../architecture/adr-bridge-tenant-001.md) · [Spec §8](../../modules/auth/shared/follow-ups.md)

## Changelog

- 2026-11-19 pm: บันทึกคำตอบผู้ใช้ต่อคำถาม P1 (ปิดทั้ง 4 ข้อ)
  - TODO-1: **คง** `SchoolBotLicense."SchoolName"`
  - ลำดับ reset: ตกลง reset แต่ละ env พร้อม deploy โค้ด P1-02 เท่านั้น · precheck แบบอ่านอย่างเดียวของ dev รันล่วงหน้าได้
  - อนุมัติแตก P1-02 เป็น 02a (entity/DbContext/memory/DatabaseSelfCheck 46 ตาราง) และ 02b (`SchoolId→OrgId` ผ่าน repository/service/gRPC)
  - Docker Desktop เปิดแล้ว → P1-01c ทำได้เมื่อ P1-01a/b เสร็จ (arch ทำ P1-01a/b ต่อ pm ไม่แตะ `build/db/`)
  - สถานะ packet ไม่เปลี่ยน: ยังไม่มี packet ที่ dispatch ได้ จนกว่า P1-01a/b/c เสร็จ
- 2026-11-19 pm: ปรับใบงาน SL-P1-01..06 ตาม ADR Rev 10 §R10.3 (ผู้ใช้อนุมัติ Rev 10) โดยไม่ลบเนื้อหาเดิม (ส่วนที่ถูกแทนขีดฆ่า ส่วนใหม่ขึ้นต้น "Rev 10")
  - **P1-01:** baseline 45 → 46 ตาราง เพิ่ม `SchoolBotLoginEvent` (PK-only) และคอลัมน์ `SchoolBotSession` (`AbsoluteExpiresAt`, `RevokeReason`, `SourceTokenHash`, ตัด `SourceTokenExpiresAt`, `Channel` ไม่มี default) เป็นงาน DBA แก้ reset script ก่อนตรึง baseline · แตกเป็น P1-01a..d · สรุปสถานะ TODO-1/2/8/9 (ต้องถามผู้ใช้เฉพาะ TODO-1; TODO-2/8/9 ปิดโดยหลักฐานจาก ADR §4.8 และโค้ด)
  - **P1-02:** 46 ตาราง · บันทึกข้อค้นพบว่าโค้ดไม่มี `OrgId` เลยและเสนอแตก 02a/02b
  - **P1-03:** หมายเหตุว่า TAdmin login ย้ายไป P3 ขอบเขตไม่เปลี่ยน
  - **P1-04:** `ResolveByOrgId` ทางหลัก, `ResolveBySchoolBrightId` คงชั่วคราวถึง P3, หน้าที่ gateway ลดลง, ไม่ต้องเรียงตาม P0-02, ไม่มี service key
  - **P1-05:** เพิ่ม AC-R10-1/2 และวัด R-18 ของ login audit
  - **P1-06:** เพิ่ม dbml/dictionary/PII ของ `SchoolBotLoginEvent` และข้อความ Rev 10
  - เพิ่มหัวข้อ "AC กลางของ Rev 10" (AC-G1 ห้ามแตะ auth ของ SchoolBright AD-59, AC-G2 ไม่มี service key AD-62, AC-G3 regression) ใช้กับทุกใบงานที่แตะ gateway
  - เพิ่มหัวข้อ "ลำดับ P1 — เริ่มได้ทันที และต้องให้ผู้ใช้" และ "Packet แรก" (**ยังไม่มี packet ที่ dispatch ได้** เพราะ schema ยังไม่ตรึงและต้องใช้ Docker ทดสอบ reset บน PostgreSQL ว่าง)
- 2026-11-19 arch: เพิ่มใบงาน SL-P0-03 (`done-local`, `f057dc07`, รอ Developer push + PR) พร้อมหลักฐาน ผลต่อ Desktop และเงื่อนไขห้าม promote ก่อน PR merge · สรุป P0 = SL-P0-01 `done-local`, SL-P0-02 หยุด, SL-P0-03 `done-local`
- 2026-11-19 arch: ใส่สถานะ "หยุด" ให้ SL-P0-02 ในตารางลำดับงานและใต้หัวข้อใบงาน (มติผู้ใช้ยกเลิก service key, งานอยู่ใน git stash, P0 เหลือ SL-P0-01) โดยไม่ลบเนื้อหาใบงานเดิม · การปรับ SL-P1-01/SL-P1-04 ตาม ADR Rev 10 รอผู้ใช้อนุมัติ Rev 10 แล้ว `pm` จะปรับต่อ
