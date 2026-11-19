---
owner: arch
status: accepted
revision: 10
module: auth
affects: [curriculum, management, licenses, app-shell, quiz]
updated: 2026-11-19
---

# ADR-bridge-tenant-001: องค์กรเป็นแกน tenant + Bridge (canonical model + port/adapter) + login แบบ standalone

> **ฉบับปัจจุบัน: Rev 10 (Accepted 2026-11-19, ผู้อนุมัติ: ผู้ใช้, source: แชท "อนุมัติ Rev 10")** ดู §R10 และ [§12](#12-บันทึกการอนุมัติ)
> Rev 9 · แก้ล่าสุด 2026-11-19 · เขียนโดย arch · ขอโดย นายช่าง (ตามโจทย์ผู้ใช้ D1–D8 และคำตอบผู้ใช้ทุกชุด 2026-11-18 ถึง 2026-11-19 รวมชุด "ก่อนเริ่ม P0/P1" และคำสั่ง "sql ไม่เอา index only pk")
> สคริปต์ reset ที่ออกแบบตาม ADR นี้: [reset-schoolbotdb-rev8-precheck.sql](../db/reset-schoolbotdb-rev8-precheck.sql), [reset-schoolbotdb-rev8.sql](../db/reset-schoolbotdb-rev8.sql) (ร่าง ยังไม่มีใครรัน — ผู้ใช้จะรันเอง)
> สถานะ **Accepted** (Rev 10 ซึ่งแทนบางส่วนของ Rev 9 ตาม §R10.2) · ผู้ใช้อนุมัติ Rev 9 เมื่อ 2026-11-19 และยืนยัน Bridge เฟสแรกสองแหล่ง ได้แก่ SchoolBright และ School Bot (D56) ดู [§12 บันทึกการอนุมัติ](#12-บันทึกการอนุมัติ)
> ฐาน requirement: [ข้อกำหนด Standalone Login](../../modules/auth/shared/requirements.md) · [มติ D1–D56](../../modules/auth/shared/decisions.md) · [คำถามเปิด](../../modules/auth/shared/oq.md)
> แก้/แทนบางส่วนของ: มติ 010 (ใช้ Login/User เดิม), มติ 011 (ใช้ DB เดิม 4 ตัว) และ baseline [schoolbot_db.sql](../db/schoolbot_db.sql) Rev7 (ดู §4.4)

ตัวย่อ path: `BE` = `target/sb-web-school-robot/backend/src`, `INF` = `BE/ServiceSchoolBot.Infrastructure`, `APP` = `BE/ServiceSchoolBot.Application`, `API` = `BE/ServiceSchoolBot.API`, `ENT` = `INF/Entities/SchoolBotDb`, `SBE` = `INF/Entities/JabjaiSchoolSingleDB` (EF model ของ school DB SchoolBright), `GW` = `target/schoolbright-microservice/sb-api-gateway/src`, `DESK` = `target/sb-web-school-robot/app`, `FE` = `target/sb-web-school-robot/frontend`
หลักฐานที่ arch เปิดอ่านเองมีเครื่องหมาย ✔ ที่เหลือมาจาก subagent สำรวจ (read-only) ยังไม่ได้ตรวจซ้ำ ดู [§11](#11-ระดับความมั่นใจของหลักฐาน)

รายละเอียดของ Rev 9 อยู่ในเอกสารประกอบชุดเดียวกัน

- [ประวัติมติและหลักฐานก่อน P1](./adr-bridge-tenant-001-history.md) มีมติ AD แบบเรียงเวลา บริบท §0–1 และ changelog
- [Bridge และการเข้าสู่ระบบ](./adr-bridge-tenant-001-bridge.md) มี §3.1–3.8 รวม port, adapter, login และการยืนยัน Gateway ↔ backend
- [แบบข้อมูลและฐานข้อมูล](./adr-bridge-tenant-001-data-model.md) มี §4.1–4.7 รวมองค์กร การผูกโรงเรียน Level, baseline, principal และ scope ไฟล์

> [!IMPORTANT]
> **Rev 10 (Accepted 2026-11-19 — ผู้ใช้อนุมัติในแชท "อนุมัติ Rev 10")** อยู่ใน §R10 ด้านล่าง รายละเอียด flow อยู่ที่ §3.9–3.13 ของ[เอกสาร Bridge](./adr-bridge-tenant-001-bridge.md) และตารางใหม่อยู่ที่ §4.8 ของ[เอกสารแบบข้อมูล](./adr-bridge-tenant-001-data-model.md)
> เมื่อ Rev 10 ขัดกับข้อความของ Rev 9 ให้ยึด Rev 10 โดยรายการมติที่ถูกแทน/ยกเลิก (superseded) อยู่ใน §R10.2 · ส่วนอื่นของ Rev 9 ยังมีผลตามเดิม

## R10. Rev 10 (Accepted) — School Bot เป็นประตู login เดียว

> Rev 10 · 2026-11-19 · เขียนโดย arch · ขอโดย นายช่าง · สถานะ **Accepted** (2026-11-19, ผู้อนุมัติ: ผู้ใช้, source: แชท "อนุมัติ Rev 10")
> ที่มา: มติผู้ใช้ในแชท 2026-11-19 "ทุกอย่างทำใน school-bot เลย แยกออกจาก SchoolBright จะได้ตรวจคน login ด้วย ไม่ยุ่งกับ SchoolBright เลย" และ "อย่าทับกับของเดิม ไม่อยากฟังใครโวยวายทีหลัง" พร้อมแนวทาง 7 ข้อที่ตกลงกับผู้ใช้แล้ว (บันทึกเป็น AD-54..AD-60) และมติ "ทำแบบที่เคยทำมา เพราะไม่อยากแก้อะไร gateway มากนัก" (AD-62 ยกเลิก service key; AD-61 ถอน) เอกสารนี้วิเคราะห์ผลกระทบของแนวทางที่ตกลงแล้ว ไม่ได้เปิดถกแนวทางใหม่ ส่วน OQ ที่พบจากโค้ดจริงผู้ใช้ปิดครบแล้ว ดู §R10.7

### R10.0 ข้อเท็จจริงจากโค้ดที่เปลี่ยนภาพเดิม

ตรวจใน `GW` branch `dev/golf/school-bot` และ `DESK` (✔ = arch เปิดอ่านเอง)

1. **SchoolBright มีประตู login 2 ทางที่ School Bot ใช้อยู่แล้ว**
   - `POST /api/auth/web/login` = `WebAuthController` ✔ `GW/ApiGateway.API/Controllers/WebAuthController.cs:109-155` → `WebLoginService.LoginAsync` ✔ `GW/ApiGateway.Infrastructure/Authentication/WebLoginService.cs:55-135` รับ **เฉพาะบุคลากร** (`CType == '1'` ✔ :65) Teacher Web BFF ใช้ทางนี้ ✔ `FE/app/api/auth/web/login/route.ts:45-56`
   - `POST /api/auth/login` = `AuthController` ✔ `GW/ApiGateway.API/Controllers/AuthController.cs:10-12,35-40` → `AuthService.LoginAsync` ✔ `GW/ApiGateway.Application/Services/Implementations/AuthService.cs:102` รับทั้งนักเรียนและบุคลากร (`CType == "0"` = นักเรียน ✔ :220) **Desktop ใช้ทางนี้** ✔ `DESK/desktopservice.go:342-345`
2. **จุดตรวจ entitlement ของ Desktop อยู่ใน `/api/auth/login` ไม่ใช่ `/api/auth/web/login`**: ✔ `AuthService.cs:199-204` เรียก `DeviceEntitlementVerifier.VerifyAsync` เมื่อมี `deviceEntitlement` ถ้าผ่านจะออก token เต็ม (`AccessLevel '1'` ✔ :209) ถ้าไม่ผ่านจะออก `temporaryToken` (`'0'` ✔ :214) ฝั่ง Desktop รับเฉพาะ token ที่ `AccessLevel == "1"` ✔ `DESK/gatewaysession.go:43,66-67`
   - **แก้ข้อมูลที่ได้รับมา**: จาก git log (subagent ยังไม่ตรวจซ้ำ) จุดเรียกนี้ถูกเพิ่มโดย commit `baeb3693` (2026-11-11) ส่วน `2910b33c` (2026-11-12) เปลี่ยนเป็น `VerifyAsync` ผ่าน gRPC ของ School Bot และลบ `DeviceEntitlementOptions` แผนถอนจึงต้องครอบทั้งสอง commit
   - **สถานะ 2026-11-19 (SL-P0-03 ทำแล้ว)**: coordinator ตรวจเองว่า gateway `dev/golf/school-bot` มี commit `f057dc07` ที่ถอดจุดนี้ออก
     - `AuthService.cs`, `LoginRequest.cs`, `LoginRequestValidator.cs` และ `ApplicationServiceExtensions.cs` กลับเป็นแบบ `baeb3693^` ทุกบรรทัด
     - ลบ `DeviceEntitlementVerifier.cs`, `IDeviceEntitlementVerifier.cs` และ `DeviceEntitlementVerifierTests.cs`
     - file:line ของข้อ 2 ด้านบนเป็นสภาพก่อน `f057dc07`
     - `f057dc07` ยังไม่ push และยังไม่เข้า `release/development` ทั้งที่ `baeb3693`/`2910b33c` อยู่ใน `origin/release/development` แล้ว (แต่ไม่อยู่ใน `release/production`)
3. **รูป response ที่ใช้ map ผู้ใช้** (รายละเอียดใน §3.10 ของ[เอกสาร Bridge](./adr-bridge-tenant-001-bridge.md))
   - web สำเร็จได้ `results.{token, expiresAt, user{userId, schoolId, name, nameEn, schoolName}, trustedDeviceToken}` ✔ `WebAuthController.cs:313-320` โดย `userId = NSystemId ?? SId` ✔ `WebLoginService.cs:272` และ response ไม่มีชนิดผู้ใช้ เพราะทางนี้รับเฉพาะบุคลากร
   - desktop สำเร็จได้ `results.{id = TUser.SId, type = CType, value = NType, schoolId (ค่าที่ส่งเข้าไป), token | temporaryToken, forceResetPassword}` ✔ `AuthService.cs:310-336`
4. **SchoolBright มี 2FA ของเว็บ** ปิดด้วย kill switch โดยค่าเริ่มต้น ✔ `WebLoginService.cs:240-244` ถ้าเปิด login จะตอบ `next = two-factor | contact` พร้อม `challengeToken` ✔ `WebAuthController.cs:269-284` บัญชีที่ login ครั้งแรกจะตอบ `requirePasswordChange` + `changeToken` ✔ :321-326 ทางนี้จึงต้องมี flow ส่งต่อ ส่วน `/api/auth/login` ไม่มี 2FA · **หลัง OQ-R10-1 (exchange)** FE ทำ 2FA/contact/ตั้งรหัสครั้งแรกกับ SB เองก่อนได้ token แล้ว School Bot จึงไม่ต้องส่งต่อ challenge
5. **rate limit และการบล็อก IP ของ SchoolBright ผูกกับ IP ผู้เรียก**
   - `sensitive` = 10 ครั้งต่อนาทีต่อ IP ✔ `GW/ApiGateway.API/RateLimiting/SbRateLimitOptions.cs:58` (ใช้กับ `/api/auth/web/login`)
   - `by-ip` = 60 ครั้งต่อนาทีต่อ IP ✔ :49,62 (ใช้กับ `/api/auth/login`)
   - brute force ต่อ IP ใน `TB_IPBlockList` ✔ `WebLoginService.cs:22,61-62,84-85`
   - IP ที่ใช้มาจาก `RemoteIpAddress` หลัง `UseForwardedHeaders` ซึ่งเชื่อ `X-Forwarded-For` เฉพาะ proxy ใน allow-list ✔ `GW/ApiGateway.API/Hosting/GatewayHostingExtensions.cs:48-56,70`
   - ถ้า backend ของ School Bot เรียกเข้าไปตรง ๆ ทุกคนจะใช้ IP เดียวกัน → R-19 และ OQ-R10-1 (ทีม gateway เคยเจอปัญหานี้กับ BFF แล้ว ✔ `WebStaffAuthController.cs:29-30`)
   - **ปิดแล้ว 2026-11-19 (OQ-R10-1 = "FE แยกทาง + แลก token")**: client เรียก login ของ SB เองแล้วนำ token มาแลก backend จึงไม่เรียก login ของ SB อีก ส่วนเว็บและ Admin Console ผ่าน BFF ฝั่ง server จึงรวม IP อยู่ที่ BFF เหมือนวันนี้ (OQ-R10-7 ปิดแล้ว เลือกทาง (ก) และติดตามด้วย R-33)
6. **SL-P0-02 (shared key) ถูกหยุดตามมติผู้ใช้ 2026-11-19** ผู้ใช้สั่ง "ทำแบบที่เคยทำมา เพราะไม่อยากแก้อะไร gateway มากนัก"
   - ผล: BAAN run ถูก cancel และงานที่ยังไม่ commit ถูกเก็บใน git stash ของทั้งสอง repo (school-bot `dev/golf` เฉพาะ `backend/`, gateway `dev/golf/school-bot`) ตามที่ coordinator แจ้ง
   - gateway กลับเป็นสถานะ commit ล่าสุด ไม่มีการแก้
   - backend ของ School Bot ใช้แบบเดียวกับ `sb-service-*` อื่น คือ NetworkPolicy + `x-caller` (AD-62)
   - deploy ปัจจุบัน ✔:
     - base `NetworkPolicy service-school-bot-ingress` รับ 8080 จาก pod `app.kubernetes.io/name: api-gateway` เท่านั้น (`target/sb-web-school-robot/deploy/base/school-bot-grpc.yaml:185-200`)
     - overlay dev patch ให้รับจาก pod ที่มี `app.kubernetes.io/component: gateway` **ทุก namespace** และรับ 8081 จาก namespace `platform`/`monitoring` (`deploy/overlays/dev/kustomization.yaml:56-70`)

### R10.1 มติใหม่ (Accepted 2026-11-19)

| # | มติ | แทน/แก้ | รายละเอียด |
|---|---|---|---|
| **AD-54** | **School Bot เป็นผู้ออก token และ session เดียวของทุกองค์กรและทุกช่องทาง** (web, desktop, admin) แต่**การตรวจรหัสของบัญชี SB ทำที่ SB โดยตรงจาก client** (ปรับตาม OQ-R10-1 2026-11-19 "fe ก็ตรวจโรงเรียนก่อน แล้วค่อยเลือก login ง่าย ไม่ซับซ้อน") · FE เลือกองค์กรก่อน (คง AD-5 ส่วนนี้ รายชื่อมาจาก `SchoolBotOrganization`) แล้ว: **standalone** → `POST /api/service-school-bot/auth/login {orgId, username, password, channel}` · **ผูก SB** → FE login ที่ SB เองแล้ว `POST /api/service-school-bot/auth/exchange {sbToken, orgId, channel}` | แทน AD-5 ส่วน "ผูก SB → login SchoolBright เดิม" | [Bridge §3.9](./adr-bridge-tenant-001-bridge.md) |
| **AD-55** | **องค์กรที่ผูก SB (`SchoolBrightId != null`) ใช้การแลก token (exchange)** (ปรับตาม OQ-R10-1): **รหัสผ่านของ SB ไม่ผ่าน School Bot เลย** FE เรียก login เดิมของ SB ตรง (web `/api/auth/web/login`, desktop `/api/auth/login`, admin `/api/auth/web/staff/login`) ทำให้ IP, rate limit, การล็อก และ 2FA ของ SB ทำงานตามปกติ · backend ตรวจ token ของ SB **แบบ client ธรรมดาโดยไม่แก้โค้ด SB** (วิธีตรวจเป็นงานสำรวจใน P3 ถ้าไม่มีทางที่ไม่แตะ SB ให้กลับไปถามผู้ใช้) · `SchoolBrightId` จากผลตรวจต้องตรงกับ `orgId`, token ใช้แลกได้ครั้งเดียว และ token ที่หมดอายุจะถูกปฏิเสธ · map เป็นผู้ใช้ School Bot แบบไม่สร้างแถว `SchoolBotUser` (อ่านสดผ่าน `IPeoplePort`) แล้ว**ทิ้ง token ของ SB ทันที** | ไม่แก้ D4/AD-3 (บัญชี SB กับ standalone ยังแยกกัน) | [Bridge §3.9–3.11](./adr-bridge-tenant-001-bridge.md) |
| **AD-56** | **School Bot ออก token ของตัวเอง (ES256) ทั้งสองโหมด** + session ของ School Bot; องค์กร standalone ตรวจรหัสกับตาราง School Bot ตาม AD-32/AD-41 เดิม | ขยาย AD-4 (เดิมเฉพาะ standalone) | §3.9, [Data model §4.8](./adr-bridge-tenant-001-data-model.md) |
| **AD-57** | **บันทึก audit การ login ทุกครั้งที่ผ่าน School Bot** ได้แก่ login ของ standalone และ **exchange** (สำเร็จหรือล้ม) และ refresh/logout โดยเก็บว่าใคร (subject หรือ username ที่พิมพ์ของ standalone), องค์กร, ผลลัพธ์ + เหตุผลจริง, เวลา, ช่องทาง และ IP ในตาราง `SchoolBotLoginEvent` **เก็บ 180 วัน** (OQ-R10-4 ปิดแล้ว ยังผูก OQ-10 PDPA ก่อนเปิด production) · รหัสผิดและ 2FA ของบัญชี SB อยู่ใน log ของ SB (`TB_LoginAttempts`) ไม่อยู่ในตารางนี้ | ใหม่ | §4.8 |
| **AD-58** | **หลัง login ทุก route `/api/service-school-bot/**` ใช้ scheme `SchoolBotIdp` อย่างเดียว** ไม่รับ JWT ของ SchoolBright (HS256, `JabjaiWebKey-*`, staff Bearer) tenant มาจาก claim `org_id` → `x-org-id` เท่านั้น และไม่ใช้ `x-school-id` บน route School Bot อีก ยกเว้นเฉพาะ route anonymous ของ `auth/*` · **ไม่มีข้อยกเว้นให้ `admin/*`** (OQ-R10-3 ปิดแล้ว: TAdmin/Admin Console ย้ายมา login ที่ School Bot ใน P3 ด้วย exchange `channel=admin`) · **gateway ตรวจ token แล้วส่ง token ต่อ และ backend ตรวจ ES256 ซ้ำเอง** (OQ-R10-6 ปิดแล้ว ทำใน P3) | แทน §3.7 bullet SB-linked, ปรับ OrgResolver | §3.9, R10.2 |
| **AD-59** | **กติกาถาวร "ห้ามแตะ auth ของ SchoolBright"** — ห้ามแก้ `AuthService`/`/api/auth/login`, `WebAuthController`/`WebLoginService`/`/api/auth/web/*`, `WebStaffAuthController`/`StaffLoginService`, default JWT scheme (`JwtKeyRing`, การตั้ง auth ใน `ApiServiceExtensions`), middleware (`UseForwardedHeaders`, rate limiting, `GatewayCallMetadataInterceptor`) และตาราง login ของ SchoolBright ฝั่ง gateway แตะได้เฉพาะ School Bot slice (`SchoolBotRequestPreparation`, `SchoolBotRegistration`, `SchoolBotHttpPipeline`, controller ของ `/api/service-school-bot/**` และ scheme `SchoolBotIdp` ที่ลงทะเบียนเป็น named scheme โดยไม่เปลี่ยน default) และให้แตะน้อยที่สุดตามมติ "ไม่อยากแก้อะไร gateway มากนัก" **เป็น acceptance ของทุกใบงาน** (ตรวจด้วย diff ว่าไม่มีไฟล์ในรายการห้าม) **ข้อยกเว้นเดียว**: ถอดโค้ดที่ School Bot เคยใส่ไว้เอง (`baeb3693`, `2910b33c`) ตาม AD-60 ผ่านใบงานแยกที่เจ้าของ gateway review (ข้อยกเว้นชั่วคราวเรื่องแนบ key ใน `DeviceEntitlementVerifier` ถูกถอนพร้อม AD-62) · **สถานะ 2026-11-19**: ทำข้อยกเว้นนี้แล้วเป็น SL-P0-03 (`f057dc07`) **บน `dev/golf/school-bot` ไม่มีโค้ดของ School Bot ใน auth ของ SB แล้ว** แต่ `release/development` ยังมีอยู่จนกว่า Developer จะ push และ merge PR (R-30) | ใหม่ | R10.3 |
| **AD-60** | **ย้ายการตรวจสิทธิ์เครื่อง Desktop เข้า flow ของ School Bot**: `channel=desktop` ต้องแนบ `deviceEntitlement` + `deviceId` แล้ว backend ตรวจ entitlement ใน process (ใช้ logic เดียวกับ RPC `VerifyDeviceEntitlement` เดิม) **ก่อน**ตรวจรหัส · **ลำดับเปลี่ยน (มติผู้ใช้ 2026-11-19 "อยากให้แยกเป็นเอกเทศกันเลย")**: ถอดออกจาก auth ของ SB **ก่อน**แล้วเป็น SL-P0-03 (`f057dc07`, รอ push + PR) โดยไม่รอ Desktop รุ่นใหม่ ทำให้ Desktop login ใน dev ใช้ไม่ได้จนถึง P3+P5 (ผู้ใช้ยอมรับ R-25) ส่วนที่เหลือของ AD-60 คือย้ายการตรวจเครื่องเข้า login ของ School Bot (P3) และให้ Desktop ใช้ทางนี้ (P5) · ฝั่ง School Bot slice ของ gateway ยังคง `License.proto` RPC `VerifyDeviceEntitlement`, `LicenseGrpcRepository`, `ILicenseGrpcRepository` ไว้ | ใหม่ | §3.12 |
| ~~AD-61~~ | ~~gateway ต้อง start ได้เสมอแม้ไม่มี `ServiceSchoolBotKey`; fail closed เฉพาะ route School Bot ด้วย 503~~ — **ถอน** (2026-11-19) เพราะไม่มี service key แล้ว (AD-62) ส่วนที่ยังใช้คือกรณีไม่มี public key ของ `SchoolBotIdp` ซึ่งเป็นเกณฑ์ AC-R10-3 (gateway ยัง start ได้ ผลเฉพาะ route School Bot) ไม่ได้เป็นมติแยก | - | §3.13 |
| **AD-62** | **ไม่มี shared key ระหว่าง gateway กับ backend** (`x-sb-service-key`, `ServiceSchoolBotKey`/`ServiceSchoolBotKeyNext` ถูกยกเลิก) backend ของ School Bot ใช้แบบเดียวกับ `sb-service-*` อื่น คือ NetworkPolicy ให้ ingress 8080 รับเฉพาะ pod gateway และใช้ header `x-caller: api-gateway` เดิม ✔ `API/ConfiguredGatewayPeerVerifier.cs:8` ส่วน gateway ไม่ต้องแก้อะไรเพื่อเรื่องนี้ (มติผู้ใช้ 2026-11-19 "ทำแบบที่เคยทำมา เพราะไม่อยากแก้อะไร gateway มากนัก") มาตรการที่เหลือเป็นงานตรวจ (R-27..R-29) | **แทน AD-10** | §3.8 |

### R10.2 มติ Rev 9 ที่เปลี่ยนหรือยกเลิก (superseded โดย Rev 10)

> **SUPERSEDED (Accepted 2026-11-19)** ทุกแถวในตารางนี้ถูกแทนหรือยกเลิกแล้ว ข้อความเดิมใน Rev 9 (ตารางรวม, §2 P-6/P-7, §5 P0, §9, Bridge §3.7/§3.8, ประวัติ AD-4/AD-5/AD-10) ใช้อ้างอิงประวัติเท่านั้น:
> - **AD-4** ขยายเป็น AD-56
> - **AD-5** แก้บางส่วนตาม AD-54/AD-55
> - **AD-10** ยกเลิกแล้วใช้ AD-62 แทน
> - **§3.7** ยกเลิกแผนภาพ login กลางและ bullet `x-school-id`/OrgResolver ของ SB-linked
> - **§3.8** ยกเลิกทั้งตาราง
> - **AD-61** (ซึ่งเสนอระหว่างร่าง) ถอนแล้ว

| Rev 9 | สถานะใน Rev 10 | เหตุผล / สิ่งที่เหลือ |
|---|---|---|
| **AD-4** backend ออก token ของ standalone, gateway ตรวจ | **ขยาย** → AD-56 ใช้กับทุกองค์กร | คงข้อดีเดิม คือ key ลับอยู่ที่ backend และ gateway ถือแค่ public key |
| **AD-5** หน้า login กลางเลือกองค์กรก่อน: ผูก SB → login SchoolBright เดิม, ไม่ผูก → บัญชี SchoolBot · username unique ต่อองค์กร | **แก้บางส่วน** → AD-54/AD-55 | คง "เลือกองค์กรก่อน" และ "username unique ต่อองค์กร (standalone)" · องค์กรผูก SB ยังให้ FE เรียก login ของ SB ตรง (เหมือน AD-5 เดิม) แต่ใช้ token ของ SB **แค่ไปแลกที่ `auth/exchange` ครั้งเดียว** แล้วใช้ token ของ School Bot แทนทั้งหมด (OQ-R10-1) |
| **AD-10** shared key `ServiceSchoolBotKey` | **ยกเลิก** → AD-62 | ใช้ NetworkPolicy + `x-caller` เหมือน `sb-service-*` อื่น งาน SL-P0-02 ถูกหยุดแล้ว |
| AD-32/AD-41 ล็อก 5 ครั้ง/15 นาที | **คง เฉพาะ standalone** | องค์กรผูก SB ใช้การล็อกของ SchoolBright (5 ครั้ง ล็อก 10 นาที + บล็อก IP ✔ `WebLoginService.cs:22`) School Bot ไม่นับซ้ำ กันล็อกสองชั้นที่ขัดกัน |
| AD-48 โดเมน/แบรนด์/Desktop build เดียว | **คง** | Desktop รุ่นใหม่ใช้ login ของ School Bot ทุกโหมด (P5) |
| **§3.7 แผนภาพ login กลาง** (`SchoolBrightId != null → POST GW /api/auth/web/login`) | **ยกเลิก** → §3.9 | |
| **§3.7 "SB-linked: gateway ส่ง `x-school-id` → `OrgResolver` แปลง `SchoolBrightId → OrgId`"** | **ยกเลิก** | ทุกองค์กรส่ง `x-org-id` จาก claim `org_id` และ `OrgResolver` เปลี่ยนเป็น `OrgId → OrgContext(SchoolBrightId?, DirectorySource, IsSchoolBotEnabled, license)` ฝั่ง server ส่วน `SchoolBrightId` ใช้ภายใน backend (adapter และการเรียก login SB) ไม่รับจาก client |
| **§3.7 "standalone: `x-org-id` + `x-idp=schoolbot` ห้ามมี `x-school-id`"** | **ขยายเป็นทุกองค์กร** | backend ปฏิเสธคำขอบน School Bot ที่มี `x-school-id` หรือไม่มี `x-idp=schoolbot` (ยกเว้น route anonymous ของ `auth/*` และ TAdmin ตาม OQ-R10-3) |
| §3.7 Claims | **เพิ่ม** `src` (`standalone`/`schoolbright`/`tadmin`), `ch` (`web`/`desktop`/`admin`), `dev` (desktop) | `sub` ของ SB-linked = `sbr:{kind}:{ref}` ไม่มี `SchoolBrightId` ใน token แต่ resolve ฝั่ง server เพื่อไม่ให้ค่าการผูกในโทเค็นค้างเก่า |
| **§3.8 ทั้งตาราง** (ชื่อ/ที่เก็บ, ค่า, ส่ง, ตรวจ, ไม่ log, rotation ของ `ServiceSchoolBotKey`) | **ยกเลิก** → AD-62 | ไม่ใส่ key ทั้งที่ `SchoolBotRequestPreparation` และ `DeviceEntitlementVerifier` และไม่มี startup check ทั้งสองฝั่ง ส่วน `ConfiguredGatewayPeerVerifier` ใช้ `x-caller` เหมือนเดิม ดู §3.8 ฉบับ Rev 10 ใน[เอกสาร Bridge](./adr-bridge-tenant-001-bridge.md) |
| §4.5 principal | **คงรูปเดิม** | เปลี่ยนแค่แหล่งของ identity จาก JWT SchoolBright เป็น claim ของ token School Bot (`org:{OrgId}:{profileId}`, `org:{OrgId}:desktop:{type}:{id}`, `org:{OrgId}:sb:{kind}:{userId}`) |
| `GatewayPrincipalResolver` ทาง web employee และ desktop ที่อ่าน `x-school-id` | **แทน** | ใช้ resolver ของ `SchoolBotIdp` ตัวเดียว ส่วน `x-device-entitlement` ต่อ request สำหรับ license ยังคงไว้ |
| §4.4 baseline Rev8 45 ตาราง | **เพิ่ม 1 ตาราง** `SchoolBotLoginEvent` + คอลัมน์ใน `SchoolBotSession` | §4.8 (DB ยังเคลียร์ได้ตาม AD-15 จึงแก้ baseline ได้ไม่ต้อง migration) |

### R10.3 ผลกระทบต่อแผน P0–P6 และใบงาน

| Phase / ใบงาน | Rev 9 | ปรับใน Rev 10 |
|---|---|---|
| **SL-P0-01** BFF session (`8e05c80`, `done-local`) | BFF เรียก `/api/auth/web/login` แล้วเซ็น cookie `sb_auth` ห่อ credential ของ SchoolBright (`v1.gateway.<exp>.<jwt>.<hmac>`) และส่ง `JabjaiWebKey-{NCompany}-{user_id}`/Bearer ต่อ (subagent: `FE/lib/auth.ts:38-59,110-116`) | **คงงานเดิม** (ตรวจลายเซ็น, `SESSION_SECRET` fail closed, หมดอายุแล้วกลับไป login) **และใน P3 ปรับเป็นใบงานใหม่ SL-P3-BFF** ดังนี้ (ปรับตาม OQ-R10-1 = FE แยกทาง + แลก token): (1) LoginForm ค้น `SchoolBotOrganization` (`auth/orgs`) แทน `/api/auth/web/schools` แล้วแยกทางตามโหมด (2) standalone → `/api/service-school-bot/auth/login {orgId, username, password, channel:"web"}` (3) ผูก SB → login ของ SB ตรง (`/api/auth/web/login` ด้วย `schoolId` = `SchoolBrightId` ของ org) พร้อมหน้าจอ 2FA/contact/ตั้งรหัสครั้งแรกของ SB เหมือนที่ BFF ทำได้วันนี้ จากนั้น `auth/exchange {sbToken, orgId, channel:"web"}` แล้ว**ทิ้ง token ของ SB ทันที ไม่ใส่ cookie** โดยทั้ง login ของ SB และ exchange ทำใน route handler ฝั่ง server ของ BFF เหมือนวันนี้ token ของ SB จึงไม่ถึง browser และไม่แก้ CORS ของ gateway (OQ-R10-7 = ก, R-33) (4) cookie ห่อ access/refresh ของ School Bot ด้วย prefix ใหม่ `v2.schoolbot.` (cookie เก่าใช้ไม่ได้ ผู้ใช้ต้อง login ใหม่) (5) อ่าน `org_id`/`exp` แทน `NCompany`/`user_id` (6) ส่ง `Authorization: Bearer <School Bot access>` อย่างเดียว เลิกใช้ `JabjaiWebKey-*` (7) เพิ่ม route refresh/logout (8) `trustedDeviceToken` ของ SB เก็บแบบ httpOnly ที่ BFF เท่านั้น · **Admin Console** (OQ-R10-3 ปิดแล้ว) ให้ BFF ฝั่ง server ทำ staff login ของ SB (+OTP) แล้ว exchange `channel=admin` และเลิกส่ง staff Bearer ไป `/api/service-school-bot/admin/*` |
| **SL-P0-02** Gateway ↔ backend key | gateway แก้ `SchoolBotRequestPreparation.cs` + `DeviceEntitlementVerifier.cs` ส่วน config ขาดให้ fail closed ตอน startup | **หยุดตามมติผู้ใช้ 2026-11-19 (AD-62)** BAAN run ถูก cancel และงานที่ยังไม่ commit อยู่ใน git stash ของ school-bot (`dev/golf`, `backend/`) และ gateway (`dev/golf/school-bot`) ห้าม pop stash เข้า branch โดยไม่มีมติใหม่ · แทนด้วยงานตรวจ NetworkPolicy (R-27..R-29, AC-R10-9) ซึ่งไม่ใช่ใบงานโค้ด |
| **SL-P0-03** (ใหม่, เดิมวางเป็น SL-P5-REV) ถอด device entitlement ของ School Bot ออกจาก login ของ SB | - | **`done-local`** commit `f057dc07` บน gateway `dev/golf/school-bot` ("⬇️ ลบระบบ auth : ถอดการตรวจ device entitlement ของ School Bot ออกจาก login ของ SchoolBright (SL-P0-03)") **รอ Developer push และเปิด PR เข้า `release/development`** (agent ห้ามเปิด PR ตาม skill release ของ repo) · หลักฐาน (coordinator ตรวจ): `git diff baeb3693^ HEAD` ของ 4 ไฟล์ auth ว่าง; build ผ่าน 0 error; test School Bot + auth ที่ไม่ใช้ Docker ผ่าน 250/252 (อีก 2 ข้อของ `ControllerAuthorizationCoverageTests` ล้มอยู่แล้วบน HEAD ก่อนแก้); `WebLoginTests`/`WebTwoFactorTests` ไม่ได้รันเพราะ Docker ปิด; ทำโดย Claude Code ไม่ผ่าน verifier ของ BAAN · ผล: Desktop login ใน dev ใช้ไม่ได้จนถึง P3+P5 (R-25, ผู้ใช้ยอมรับ) |
| **สรุป P0** | | SL-P0-01 `done-local` (`8e05c80`) · SL-P0-02 หยุด · SL-P0-03 `done-local` (`f057dc07`, รอ push + PR) |
| **P1** (SL-P1-01..05) | `OrgResolver` แปลง `SchoolBrightId → OrgId`; baseline 45 ตาราง | SL-P1-01: เพิ่ม `SchoolBotLoginEvent` + คอลัมน์ session (§4.8) **ก่อนตรึง baseline** (46 ตาราง) · SL-P1-04: `OrgResolver.ResolveByOrgId` เป็นทางหลัก ส่วน `ResolveBySchoolBrightId` คงไว้ชั่วคราวให้ทาง JWT ของ SB ใช้ได้จนถึง P3 แล้วถอดออก · SL-P1-05: เพิ่มการวัด query ของ login audit (R-18) |
| **P2** Bridge | `IPeoplePort` อ่านคน | เพิ่ม method อ่านอย่างเดียวสำหรับการ map ตอน exchange (`ResolveSchoolBrightStaffAsync`, `ResolveSchoolBrightUserAsync` §3.10) และใช้ตรวจ active แบบ best-effort ตอน refresh ส่วน P3 ใช้ SB adapter ตัวนี้ จึงต้องเรียง P2 (ส่วน people) ก่อน P3 (ส่วน SB-linked) |
| **P3** Standalone identity + login กลาง | `StandaloneAuth` เฉพาะ standalone | **เปลี่ยนชื่อเป็น "School Bot login กลาง"** แบ่งเป็นสองส่วน: **(ก) งานสำรวจ SL-P3-SURVEY (ทำก่อน)** หาวิธีตรวจ token ของ SB ทั้ง 3 ชนิด (web legacy token, token จาก `/api/auth/login` รวม `temporaryToken`, staff accessToken) ด้วย endpoint ที่มีอยู่แล้วโดยไม่แก้ SB ถ้าไม่พบให้หยุดถามผู้ใช้ **(ข) โค้ด** gRPC `SchoolBotAuth` (`ListOrgs`, `Login` standalone, `Exchange`, `Refresh`, `Logout`), `SchoolBrightTokenVerifier` (§3.11), login audit, scheme `SchoolBotIdp` + ส่ง token ต่อให้ backend ตรวจซ้ำ (OQ-R10-6), route anonymous `auth/*` + rate limit ใน slice, SL-P3-BFF, **Admin Console ใช้ exchange `channel=admin`** (OQ-R10-3) และถอดทาง JWT/staff Bearer ของ SB บน route School Bot · AC: AC-R10-1..8, 10, 11 (§3.13) และงานตรวจ AC-R10-9 |
| **P4** | ไม่เปลี่ยน | - |
| **P5** Desktop standalone | Desktop อ่าน `org_id` เลือก flow ตามโหมด | **ขยายเป็น Desktop ใช้ token ของ School Bot ทุกโหมด**: standalone ใช้ `auth/login` ส่วนองค์กรผูก SB เรียก `/api/auth/login` ของ SB ตรง (ไม่ส่ง `imei`/`deviceEntitlement`) แล้ว `auth/exchange {sbToken, orgId (จาก entitlement), channel:"desktop", deviceEntitlement, deviceId}` และใช้ token ของ School Bot ส่วน `gatewayClaims` ที่ตรวจ `PostalCode`/`AccessLevel` ✔ `DESK/gatewaysession.go:13-47` ถูกแทน · ~~ใบงานใหม่ SL-P5-REV ถอด `baeb3693` + `2910b33c` จาก gateway หลัง Desktop รุ่นใหม่ release~~ **ทำแล้วก่อนเป็น SL-P0-03** P5 จึงเหลือแค่ฝั่ง Desktop |
| **P6** | ไม่เปลี่ยน | - |

ลำดับวิกฤตใหม่: P0 (SL-P0-01, SL-P0-03 + PR) ∥ P1 → P2 (people) → P3 → P5 (Desktop กลับมา login ได้) · P2 ส่วนอื่น ∥ P3 · P4 ∥ P5 · arch ใส่หมายเหตุสถานะ SL-P0-02 ใน[ใบงาน P0/P1](../plan/standalone-login-p0-p1-work-packages.md) แล้ว (ไม่ลบเนื้อหาเดิม) ส่วน `pm` ปรับ SL-P1-01 และ SL-P1-04 ตามตารางนี้ได้แล้ว เพราะ Rev 10 อนุมัติแล้ว 2026-11-19

### R10.4 Risk ใหม่

| # | Risk | ระดับ | มาตรการ |
|---|---|---|---|
| R-19 | **IP รวมเป็น IP เดียว**: ถ้า backend เรียก login ของ SB ทุกคนจะใช้โควตา `sensitive` 10 ครั้ง/นาทีร่วมกัน และ `TB_IPBlockList` จะบล็อก School Bot ทั้งระบบ | **ปิดสำหรับ Desktop** (OQ-R10-1: client เรียก SB ตรงด้วย IP จริง) · **เว็บและ Admin ผ่าน BFF ยังเท่ากับวันนี้** (IP ของ BFF ✔ `FE/app/api/auth/web/login/route.ts:45-56`, `WebStaffAuthController.cs:29-30`) → ยอมรับตาม OQ-R10-7 (ก) ติดตามด้วย R-33 | backend ไม่เรียก login ของ SB อีก · rate limit ของ School Bot บน `auth/login`/`auth/exchange` ต่อ IP จริงของคำขอที่เข้า School Bot |
| R-33 | **IP และโควตา `sensitive` 10 ครั้ง/นาทีของ SB รวมที่ IP ของ BFF** สำหรับ login เว็บและ Admin Console ของบัญชี SB (OQ-R10-7 = ก) **เท่ากับวันนี้ ไม่แย่ลง** แต่ถ้าครูหลายคน login พร้อมกันจะได้ 429 และ brute force ผ่าน BFF อาจทำให้ `TB_IPBlockList` บล็อก IP ของ BFF | กลาง (ยอมรับแล้ว 2026-11-19) | **trigger ให้กลับมาดู**: พบ 429 จาก SB ตอน login พร้อมกันจำนวนมาก (เช่นต้นคาบ) ใน dev หรือ pilot · **มาตรการสำรองที่ไม่ต้องรื้อแบบ**: ขอเจ้าของ gateway เพิ่ม IP ของ BFF ใน `TrustedProxyNetworks` (✔ `GatewayHostingExtensions.cs:48-56`, แก้ config ไม่ใช่โค้ด) แล้วให้ BFF ส่ง `X-Forwarded-For` ซึ่งต้องผ่านการอนุมัติของเจ้าของ gateway · ระหว่างนี้ BFF จำกัดอัตราต่อผู้ใช้เอง และ Desktop ยังเรียก SB ตรงด้วย IP จริง |
| R-20 | **SchoolBright ล่มหรือช้า** → องค์กรผูก SB login ใหม่ไม่ได้ (ล้มที่ SB เอง หรือที่การตรวจ token ตอน exchange) | กลาง | exchange ตอบ 503 `SB_AUTH_UNAVAILABLE` เฉพาะองค์กรผูก SB และ standalone ไม่กระทบ · **session ที่มีอยู่ใช้ได้จนหมดอายุ absolute 12 ชม.** เพราะ refresh ไม่เรียก SB (OQ-R10-5) · การตรวจ token เป็นคำขออ่านจึง retry ได้ 1 ครั้ง · ไม่มีทางสำรองด้วยการเก็บรหัส |
| ~~R-21~~ | ~~รหัสผ่านของ SB ผ่านเครือข่ายภายในของ School Bot~~ **ปิดแล้ว (OQ-R10-1)** เพราะรหัสผ่านของ SB ไม่ผ่าน School Bot แล้ว แทนด้วย R-31 | - | - |
| R-22 | **สัญญาของ SB ที่ School Bot พึ่งเปลี่ยน** ได้แก่ endpoint ที่ใช้ตรวจ token (จาก SL-P3-SURVEY) และรูป response ของ login ที่ FE อ่าน | กลาง | parser เข้มงวด fail closed (`SB_AUTH_CONTRACT`) + contract test ยิง gateway จริงใน dev + แจ้งทีม SB ว่า School Bot เป็น consumer ของ endpoint เหล่านี้ (ไม่ขอให้แก้) |
| R-23 | **session ของ School Bot อยู่นานกว่าสถานะบัญชีใน SB** (SB เปลี่ยนรหัส/ล็อก/ลาออกแล้ว session ยังใช้ได้) | กลาง | access 15 นาที + **absolute 12 ชม.** (OQ-R10-5 ปิดแล้ว) + ตอน refresh ตรวจ active ผ่าน `IPeoplePort` แบบ best-effort: ถ้าพบว่า inactive ให้ revoke ถ้าอ่านไม่ได้ให้ผ่านแต่ไม่เกิน 12 ชม. และ log ไว้ |
| R-24 | **ผลข้างเคียงใน SchoolBright**: login ของบัญชี SB ยังบันทึกใน `TB_LoginAttempts` และ activity "Login เข้าระบบ" ✔ `WebAuthController.cs:303-307` ตามปกติ เพราะ FE login ที่ SB จริง | ต่ำ | เป็นพฤติกรรมที่ถูกต้องอยู่แล้ว · Desktop ไม่ส่ง IMEI จึงไม่แตะ `TB_FCM` ✔ `AuthService.cs:181` |
| R-31 | **token ของ SB ถูกส่งมาที่ School Bot** ตอน exchange token นี้มีสิทธิ์เต็มใน SB (web token อายุ 12 ชม.) ถ้าหลุดจาก log หรือ memory ของ School Bot ผู้โจมตีจะใช้ SB แทนผู้ใช้ได้ | สูง | ไม่ log/เก็บ/ส่งต่อ token เก็บเฉพาะ SHA-256 เพื่อกันใช้ซ้ำ · ทิ้งทันทีหลังตรวจ · เว็บและ Admin Console ใช้ BFF ถือ token ฝั่ง server เท่านั้น ไม่ผ่าน JS ของ browser (OQ-R10-7 = ก) · test ค้น log (AC-R10-5) · ห้ามตรวจ token ด้วย secret ของ SB เอง (จะได้อำนาจออก token ของ SB) |
| R-32 | **ยังไม่รู้ว่ามีทางตรวจ token ของ SB โดยไม่แก้ SB หรือไม่** โดยเฉพาะ `temporaryToken` (`AccessLevel 0`) ของ Desktop หลัง SL-P0-03 และ staff accessToken | สูง (บล็อก P3 ส่วน SB-linked) | SL-P3-SURVEY ทำก่อน P3 โดยตัวเลือกแรกของ web คือ `POST /api/auth/parse-legacy-token` (AllowAnonymous "ตรวจสอบ token ของระบบเว็บเดิม" ✔ `AuthController.cs:42-57` ยังไม่ได้อ่าน service ข้างใน) ถ้าไม่พบให้หยุดและถามผู้ใช้ (ตามมติ) |
| R-25 | **รอยต่อ Desktop (เกิดแล้ว ผู้ใช้ยอมรับ 2026-11-19)**: ตั้งแต่ SL-P0-03 (`f057dc07`) Desktop ส่ง `deviceEntitlement` ไป `/api/auth/login` (`DESK/desktopservice.go:342`) แต่ SB ไม่ตรวจแล้ว จึงได้ `temporaryToken` → `verification_required` (`DESK/gatewaysession.go:66-67`) · **Desktop login ใน dev ใช้ไม่ได้จนกว่า P3 (login ของ School Bot) + P5 (Desktop ย้ายไปใช้)** · Desktop รุ่นเก่าจะใช้ทางนี้ไม่ได้ถาวร | กลาง (dev) · ไม่กระทบ production เพราะ School Bot ยังไม่เปิดใน production | ทดสอบ Desktop ใน dev ด้วย mock/fixture จนถึง P5 · เร่ง P3 ส่วน `channel=desktop` · ยืนยันด้วย precheck ว่าไม่มีผู้ใช้ Desktop จริง · ถ้าต้องใช้ Desktop จริงก่อน P5 ให้ revert `f057dc07` บน branch (rollback) |
| R-30 | **`release/development` ห้าม promote ขึ้น production ก่อน PR ของ `f057dc07` merge**: `baeb3693`/`2910b33c` อยู่ใน `origin/release/development` แล้ว (แต่ไม่อยู่ใน `release/production`) ถ้า promote ก่อน โค้ดของ School Bot จะเข้าไปอยู่ใน login ของ SB บน production (ขัด AD-59) และ login ของ SB จะเรียก School Bot ทุกครั้งที่มี `deviceEntitlement` | สูง (จนกว่า PR merge) | แจ้ง Developer/เจ้าของ gateway ให้ push + เปิด PR `f057dc07` เข้า `release/development` ก่อนตัดรอบ release ถัดไป · ตรวจก่อน promote ว่า `git diff baeb3693^ release/development -- <4 ไฟล์ auth>` ว่าง · agent ไม่เปิด PR เอง |
| R-26 | ~~ส่งต่อ 2FA: สลับ `challengeToken` ข้ามองค์กร~~ **เปลี่ยนเป็น: แลก token ข้ามองค์กรหรือแลกซ้ำ** (2FA ทำที่ SB ก่อนได้ token แล้ว School Bot จึงไม่ห่อ challenge อีก) | กลาง | `SchoolBrightId` จากผลตรวจ token ต้องตรงกับ `orgId` ไม่ตรงได้ `ORG_MISMATCH` · ใช้แลกได้ครั้งเดียว (`SourceTokenHash`) ซ้ำได้ `SB_TOKEN_REUSED` · หมดอายุได้ `SB_TOKEN_EXPIRED` และทุกกรณีมี audit (AC-R10-10) |
| R-27 | **NetworkPolicy มีผลจริงเฉพาะเมื่อ CNI ของ cluster บังคับใช้** (ยังไม่ได้ยืนยันทั้ง dev และ prod) ถ้า CNI ไม่บังคับ pod ใดใน cluster ก็เรียก gRPC 8080 ของ backend ได้ตรง | สูง จนกว่าจะยืนยัน | **งานตรวจ (ไม่ใช่ใบงานโค้ด)**: ยืนยันชนิด CNI และว่าบังคับ `NetworkPolicy` ได้ จากนั้นทดลองจาก pod ทดสอบใน namespace อื่นที่ไม่มี label gateway ว่าเรียก `service-school-bot:8080` ไม่ได้ และจาก pod gateway เรียกได้ บันทึกผลต่อ env (AC-R10-9) |
| R-28 | **overlay dev กว้างกว่า base**: รับ 8080 จาก pod ใดก็ได้ที่มี label `app.kubernetes.io/component: gateway` **ทุก namespace** (`deploy/overlays/dev/kustomization.yaml:56-67`) ใครสร้าง pod ที่มี label นี้ได้ก็ผ่าน | กลาง (dev) | **งานตรวจ**: list pod ที่มี label นี้ทุก namespace, ตรวจว่าใครมีสิทธิ์สร้าง pod/ตั้ง label (RBAC), และยืนยันว่า overlay prod ใช้รูป base (`app.kubernetes.io/name: api-gateway` ใน namespace เดียวกัน) ไม่ได้คัดลอก patch ของ dev |
| R-29 | **backend เชื่อ identity headers** (`x-org-id`, `x-user-*`, `x-session-id`, `x-device-entitlement`, `x-caller`) จาก caller ใดก็ได้ที่ผ่าน NetworkPolicy โดย `x-caller` เป็นค่าคงที่ปลอมได้ ถ้า pod gateway ถูกเจาะหรือ R-27/R-28 รั่ว ผู้โจมตีจะสวมตัวผู้ใช้ใดก็ได้ | **ต่ำ หลัง P3** (OQ-R10-6 ปิดแล้ว: backend ตรวจ ES256 ซ้ำและ header ต้องตรง claim) · สูงจนถึง P3 ถ้า R-27 ไม่ผ่าน | P3: gateway ส่ง access token ต่อ แล้ว backend ตรวจลายเซ็น/`exp`/`aud` เอง ถ้า identity header ไม่ตรง claim ให้ `Unauthenticated` · งานตรวจ R-27/R-28 ยังทำเป็นชั้นป้องกันเพิ่ม · ตรวจว่า gateway ลบ header `x-*` ที่ client ส่งมาเอง (allowlist ✔ `SchoolBotRequestPreparation.cs:26-42` ของ Rev 9) · route ที่ยังใช้ `x-device-entitlement` ตรวจลายเซ็นของ entitlement อยู่แล้ว |

R-9 (Desktop รุ่นเก่าไม่รู้จัก `org_id`) ถูกแทนด้วย R-25 · **R-1 (shared key) ถูกแทนด้วย R-27..R-29** ตาม AD-62 · R-3 ใช้กับ standalone เท่านั้น · R-21 ปิด (แทนด้วย R-31) · R-26 เปลี่ยนเรื่อง

### R10.5 Rollback (ปิด School Bot ต้องไม่กระทบ SchoolBright)

- **ปิด School Bot ทั้งระบบ**: ปิด slice School Bot ที่ gateway (`SchoolBotSliceGate` หรือเอา config transport ออก) แล้ว route `/api/service-school-bot/**` ตอบ 503 ส่วน `/api/auth/login`, `/api/auth/web/*`, JWT และ middleware ของ SchoolBright **ไม่ถูกแก้ใน Rev 10 จึงไม่มีอะไรต้องย้อน** (พิสูจน์ด้วย acceptance ของ AD-59 ทุกใบงาน)
- **ไม่มี public key ของ `SchoolBotIdp`**: gateway ยัง start ได้ ผลเฉพาะ route School Bot (AC-R10-3) · ไม่มี service key ต้องย้อนแล้ว (AD-62)
- **P3 มีปัญหา**: ย้อน deploy backend/BFF ของ School Bot รุ่นก่อน แต่จะกลับไปใช้ทาง `x-school-id` ของ Rev 9 ได้ก็ต่อเมื่อยังไม่ได้ถอด `ResolveBySchoolBrightId` (ถอดหลัง P3 เสถียร 1 รอบ release)
- **SL-P0-03 มีปัญหา (หรือต้องใช้ Desktop จริงก่อน P5)**: `git revert f057dc07` บน `dev/golf/school-bot` ซึ่งคืน `baeb3693` + `2910b33c` และทำให้ Desktop รุ่นปัจจุบัน login ได้อีกครั้ง ข้อนี้เป็นจุดเดียวที่กระทบโค้ดของ SchoolBright จึงต้องให้เจ้าของ gateway review ทั้งตอนถอดและตอนคืน · ถ้า PR merge เข้า `release/development` แล้วให้ revert ผ่าน PR
- **ข้อมูล**: `SchoolBotLoginEvent` และ session เป็นข้อมูลของ School Bot ล้วน ลบหรือทิ้งได้โดยไม่กระทบ SB

### R10.6 Decision Quality Gate (Rev 10)

1. **แก้ปัญหาอะไร**: School Bot ไม่รู้ว่าใคร login ระบบตัวเอง และ login ขององค์กรผูก SB ถูกฝังไว้ใน auth ของ SchoolBright (entitlement Desktop ใน `AuthService`, BFF ถือ JWT ของ SB) ทำให้ทุกการเปลี่ยนแปลงของ School Bot ไปแตะระบบของทีมอื่น
2. **ทำไมตอนนี้**: P0-02 ซึ่งกำลังจะแตะ gateway ถูกหยุดแล้ว (AD-62) ส่วน P3 ยังไม่เริ่ม และยังไม่มีผู้ใช้จริง (AD-15) นี่จึงเป็นจังหวะที่ถูกที่สุดในการย้ายขอบเขตก่อนจะมีโค้ดหรือข้อมูลผูกกับทางเดิมมากขึ้น
3. **มีทางที่ง่ายกว่าหรือไม่**: (ก) คง Rev 9 ไว้ ให้ SB-linked ใช้ JWT ของ SB ต่อไป ทางนี้ง่ายที่สุดแต่ไม่มี audit ของ School Bot และ route ของ School Bot ยังพึ่ง JWT ของ SB (ข) ให้ backend ส่งต่อรหัสผ่านไป SB (ร่างแรกของ Rev 10) ทางนี้ทำให้ IP รวม (R-19) และรหัสผ่านผ่าน School Bot (R-21) จึงถูกแทนด้วย exchange ตาม OQ-R10-1 (ค) เก็บ hash ของรหัส SB ไว้ใน School Bot ทางนี้ห้ามเด็ดขาด · **exchange ง่ายกว่า (ข)** เพราะไม่ต้องส่งต่อ 2FA/challenge และ login ของ SB ทำงานตามเดิมทุกอย่าง
4. **ทำไมแนวทางนี้เหมาะ**: login ของ SB ไม่ถูกแตะและยังทำงานครบ (รวม IP, ล็อก, 2FA) · รหัสผ่านของ SB ไม่ผ่าน School Bot · School Bot ยังได้ token, session และ audit ของตัวเองครบ · ปิด School Bot ได้โดยไม่ต้องย้อนอะไรใน SB · ใช้ seam เดิม (`IPeoplePort`, ES256 ของ AD-4) ไม่เพิ่ม service ใหม่
5. **สมมติฐานที่ยังไม่พิสูจน์**: เส้นทาง IP จริง (OQ-R10-1) · 2FA ของเว็บ SB เปิดใน production หรือไม่ (ค่าเริ่มต้นปิด) · `NSystemId` = `TEmployee.SEmp` ทุกโรงเรียน ✔ จากโค้ด `AuthService.cs:297-299` แต่ยังไม่ตรวจข้อมูล · response ของ `/api/auth/login` ใช้ชื่อ field camelCase ตามที่ Desktop parse ✔ `DESK/gatewaysession.go:51-58` · ~~`baeb3693`/`2910b33c` ยังไม่ merge เข้า release ของ SB~~ **ตรวจแล้ว**: อยู่ใน `release/development` แต่ไม่อยู่ใน `release/production` ส่วน `f057dc07` ยังรอ PR (R-30) · ไม่มีผู้ใช้ Desktop จริง (AD-15) · **CNI บังคับ NetworkPolicy จริง และ overlay prod ไม่กว้างเท่า dev (ยังไม่แน่ใจ R-27/R-28)** · **มี endpoint ของ SB ที่ตรวจ token ทั้ง 3 ชนิด (รวม `temporaryToken`) ได้โดยไม่แก้ SB (ยังไม่แน่ใจ R-32 → SL-P3-SURVEY)**
6. **ถ้าล่ม**: SB ล่ม → องค์กรผูก SB login ใหม่หรือ exchange ไม่ได้ (503 เฉพาะองค์กรผูก SB) แต่ session ที่มีอยู่ใช้ได้จนครบ 12 ชม. เพราะ refresh ไม่เรียก SB (R-20) · backend ของ School Bot ล่ม → School Bot ใช้ไม่ได้แต่ SB ปกติ · ไม่มี public key ของ `SchoolBotIdp` → ผลเฉพาะ route School Bot (AC-R10-3) · NetworkPolicy ไม่บังคับ → backend ถูกเรียกตรงได้ (R-27/R-29) ตรวจพบด้วย AC-R10-9 · audit เขียนไม่ได้ → ไม่ออก session เพราะ audit ของ login สำเร็จอยู่ใน transaction เดียวกับการสร้าง session ส่วน audit ของ login ล้มเหลวเขียนแบบ best-effort · signing key หลุด → หมุน `kid` + revoke session
7. **ทดสอบอย่างไร**: AC-R10-1..11 (§3.13) ได้แก่ test ของ diff ห้ามแตะ, contract test กับ endpoint ตรวจ token ของ SB, test exchange (ข้ามองค์กร/ซ้ำ/หมดอายุ), test backend ปฏิเสธ header ที่ไม่ตรง token, test log ไม่มีรหัสหรือ token ของ SB, test gateway start โดยไม่มี public key ของ `SchoolBotIdp`, งานตรวจ NetworkPolicy, regression `/api/auth/login` และ `/api/auth/web/login` ของ SB และ load test IP
8. **6 เดือนข้างหน้า**: login ทุกทางเข้าที่ `SchoolBotAuth` ที่เดียว ใช้ token รูปเดียว ส่วนรายชื่อสิ่งที่ห้ามแตะอยู่ใน AD-59 และการคุยกับ SB อยู่ใน `SchoolBrightTokenVerifier` ตัวเดียว (§3.11) ที่มี contract test กำกับ · จุดที่ต้องจำคือ token ของ SB ใช้แลกได้ครั้งเดียวแล้วต้องทิ้ง, session ของ SB-linked อายุ absolute 12 ชม. และ refresh ไม่เรียก SB

### R10.7 คำถามเปิดที่ผู้ใช้ต้องตัดสิน

> 2026-11-19 ผู้ใช้ปิด OQ-R10-1, 3, 4, 5, 6, 7 ในแชท และ OQ-R10-2 ปิดตามไปด้วยผลของ OQ-R10-1 **ตอนนี้ไม่มี OQ ของ Rev 10 ที่เปิดอยู่** เหลือเพียงงานสำรวจ SL-P3-SURVEY (R-32) ซึ่งถ้าไม่พบทางตรวจ token ที่ไม่แตะ SB จะกลับมาถามผู้ใช้ ตารางด้านล่างเก็บทางเลือกเดิมไว้เป็นประวัติ

| # | คำถาม | ทางเลือก (เดิม) | มติ / สถานะ |
|---|---|---|---|
| **OQ-R10-1** | **IP จริงตอน School Bot เรียก login ของ SB** (R-19) | (ก) เพิ่มช่วง IP ใน `TrustedProxyNetworks` (ข) gateway เรียกใน process (ค) ยอมรับ IP รวม | **ปิด 2026-11-19: "FE แยกทาง + แลก token"** (ผู้ใช้เสนอเอง "fe ก็ตรวจโรงเรียนก่อน แล้วค่อยเลือก login ง่าย ไม่ซับซ้อน") ให้ client login ที่ SB ตรงแล้ว `auth/exchange` → AD-54/AD-55, Bridge §3.9–3.11 |
| **OQ-R10-2** | **Desktop ขององค์กรผูก SB ตรวจรหัสทางไหน (หลัง P5)** | `/api/auth/web/login` รับแค่บุคลากร นักเรียนจึง login ไม่ได้ ส่วน `/api/auth/login` รับทุกคนแต่ School Bot จะไม่ส่ง entitlement จึงได้ `temporaryToken` (`AccessLevel 0`) ซึ่ง School Bot ถือว่า "รหัสถูก" เพราะตรวจเครื่องเองแล้วตาม AD-60 ระดับความปลอดภัยเท่าวันนี้ (วันนี้ entitlement ก็คือหลักฐานเครื่อง) และบุคลากรที่ใช้ Desktop จะไม่ผ่าน 2FA เว็บเหมือนวันนี้ · **รอยต่อตัดสินแล้ว**: ผู้ใช้ยอมรับว่า Desktop login ใน dev ใช้ไม่ได้ตั้งแต่ SL-P0-03 (`f057dc07`) จนถึง P3+P5 (R-25) จึงเหลือให้ตัดสินเฉพาะทางตรวจรหัสหลัง P5 | **ปิด 2026-11-19 (ผลของ OQ-R10-1)**: Desktop เรียก `/api/auth/login` ของ SB ตรง (ไม่ส่ง `imei`/`deviceEntitlement`) แล้วนำ token (`temporaryToken`) ไปแลก ส่วน School Bot ตรวจเครื่องเองจาก entitlement ตอน exchange (AD-60) และวิธีตรวจ `temporaryToken` อยู่ใน SL-P3-SURVEY (R-32) |
| **OQ-R10-3** | **TAdmin (Admin Console) ต้องย้ายมา login ที่ School Bot ด้วยหรือไม่** วันนี้ใช้ staff Bearer จาก `/api/auth/web/staff/login` (✔ `WebStaffAuthController.cs:20-31`) ซึ่ง AD-58 ห้ามบน `/api/service-school-bot/**` | (ก) ย้ายใน P3: `auth/admin/login` → backend เรียก `/api/auth/web/staff/login` แบบ client → token `src=tadmin` + audit (ข) ยกเว้น route `admin/*` ให้ใช้ staff Bearer ต่อจนถึงเฟสหลัง | **ปิด 2026-11-19: ย้ายใน P3 โดยไม่มีข้อยกเว้นของ AD-58** ตามแบบ exchange: Admin Console ทำ staff login ของ SB ตรง (+OTP) แล้ว `auth/exchange channel=admin` ได้ token `src=tadmin` และมี audit |
| **OQ-R10-4** | **ระยะเก็บ audit การ login และข้อมูลส่วนบุคคล** (username ที่พิมพ์, IP, device) | 90 / 180 / 365 วัน | **ปิด 2026-11-19: 180 วัน** ลบอัตโนมัติ และยังผูก OQ-10 (PDPA) ก่อนเปิด production |
| **OQ-R10-5** | **อายุ session ขององค์กรผูก SB และพฤติกรรมเมื่อ SB ล่ม** | absolute 12 ชม. หรือ 7 วัน · fail closed หรือผ่อนผัน | **ปิด 2026-11-19: absolute 12 ชม.** นับจาก exchange · refresh **ไม่เรียก SB** เพราะ token ของ SB ถูกทิ้งแล้ว และตรวจ active ผ่าน `IPeoplePort` แบบ best-effort · SB ล่ม = login ใหม่ไม่ได้ แต่ session ที่มีอยู่ใช้ได้จนหมดอายุ (แทนข้อเสนอเดิมที่ให้ refresh fail closed) |
| **OQ-R10-6** (เพิ่ม 2026-11-19 หลังยกเลิก service key) | **backend ควรตรวจ access token ES256 ของ School Bot ซ้ำเองหรือไม่** (R-29) | (ก) gateway ตรวจแล้วส่ง identity headers และ backend เชื่อ header แบบ `sb-service-*` อื่น ซึ่งไม่ต้องทำอะไรเพิ่ม แต่ความปลอดภัยฝากไว้ที่ NetworkPolicy ทั้งหมด (ข) gateway ตรวจแล้ว **ส่ง token ต่อ** ให้ backend ตรวจซ้ำด้วย public key ของตัวเอง ทางนี้แก้ gateway แค่ forward header ใน School Bot slice (P3 ต้องแตะ slice นี้อยู่แล้ว) ไม่ต้องใช้ key ร่วม และปลอม header ไม่ได้ (ค) gateway ไม่ตรวจเลย ส่งต่ออย่างเดียว แก้ gateway น้อยที่สุด แต่เสีย rate limit ต่อผู้ใช้ที่ gateway | **ปิด 2026-11-19: (ข) ทำใน P3** โดย gateway ส่ง token ต่อและ backend ตรวจซ้ำ (ปิด R-29) |
| **OQ-R10-7** | **คำขอ login ของ SB จากหน้าเว็บ (และ Admin Console) ควรวิ่งทางไหน** เพราะ OQ-R10-1 คาดว่าจะได้ "IP จริง" แต่ Teacher Web วันนี้เรียก SB ผ่าน BFF ฝั่ง server (✔ `FE/app/api/auth/web/login/route.ts:45-56`) SB จึงเห็น IP ของ BFF | (ก) **คง BFF** ให้ token ของ SB อยู่ฝั่ง server ไม่ถึง JS ของ browser และไม่ต้องแก้ gateway แต่ IP และโควตา `sensitive` 10/นาทีรวมที่ BFF **เท่ากับวันนี้** (ข) **browser เรียก gateway ตรง** ได้ IP จริง แต่ต้องเพิ่ม origin ของเว็บ School Bot ใน `Gateway:CorsAllowedOrigins` (config ✔ `GW/ApiGateway.API/Extensions/ApiServiceExtensions.cs:222-227`, ค่าใน appsettings ว่าง :449 ค่าใน env ยังไม่ตรวจ) และ token ของ SB จะผ่าน JS ของ browser ก่อนส่งไปแลก (R-31) | **ปิด 2026-11-19: (ก)** login เว็บและ Admin Console ของบัญชี SB วิ่งผ่าน BFF ฝั่ง server เหมือนวันนี้ (`FE/app/api/auth/web/login/route.ts`) แล้ว BFF ทำ exchange ต่อ · ไม่แก้ `Gateway:CorsAllowedOrigins` หรือ config อื่นของ gateway · token ของ SB อยู่ฝั่ง server เท่านั้น ไม่ผ่าน JS ของ browser · Desktop ยังเรียก SB ตรงด้วย IP จริง · IP/โควตารวมที่ BFF ติดตามด้วย R-33 |

### R10.8 หลักฐาน (Rev 10)

- arch เปิดอ่านเอง (✔): `GW/ApiGateway.API/Controllers/AuthController.cs:1-58`; `GW/ApiGateway.Application/Services/Implementations/AuthService.cs:95-371`; `GW/ApiGateway.API/Controllers/WebAuthController.cs:1-416`; `GW/ApiGateway.Infrastructure/Authentication/WebLoginService.cs:14-288`; `GW/ApiGateway.Application/Auth/WebLogin.cs:54,89-103` (grep); `GW/ApiGateway.API/Controllers/WebStaffAuthController.cs:1-80`; `GW/ApiGateway.API/RateLimiting/SbRateLimitOptions.cs:49-65` (grep); `GW/ApiGateway.API/Hosting/GatewayHostingExtensions.cs:40-74`; `DESK/desktopservice.go:315-366`; `DESK/gatewaysession.go:1-84`; `FE/app/api/auth/web/login/route.ts:35-84`; (OQ-R10-1/7) `GW/ApiGateway.API/Controllers/AuthController.cs:42-57` (`parse-legacy-token` เห็นแค่ controller ยังไม่ได้อ่าน `ILegacyWebTokenService`), `GW/ApiGateway.API/Extensions/ApiServiceExtensions.cs:21,222-227` + `appsettings.json:449` (CORS allow-list, grep); (AD-62, grep) `target/sb-web-school-robot/deploy/base/school-bot-grpc.yaml:185-200`, `deploy/overlays/dev/kustomization.yaml:56-70`
- มาจาก coordinator (ตรวจเอง, arch ไม่ได้ตรวจซ้ำ): commit `f057dc07` บน gateway `dev/golf/school-bot` (SL-P0-03) ซึ่ง `git diff baeb3693^ HEAD -- AuthService.cs LoginRequest.cs LoginRequestValidator.cs ApplicationServiceExtensions.cs` ว่าง และลบ verifier 3 ไฟล์ · `baeb3693`/`2910b33c` อยู่ใน `origin/release/development` แต่ไม่อยู่ใน `release/production` · build 0 error · test 250/252 (2 ข้อล้มอยู่แล้วบน HEAD เดิม) · gateway `deploy/platform/base/networkpolicy.yaml` ใช้รูป ingress ของ grpc-service จาก gateway แบบเดียวกัน · SL-P0-02 ถูก cancel และงานเก็บใน git stash ของทั้งสอง repo
- มาจาก subagent (git และไฟล์ที่ยังไม่ commit ณ เวลาที่ตรวจ ตอนนี้อยู่ใน stash, ยังไม่ตรวจซ้ำ): commit `baeb3693`, `2910b33c` (9 ไฟล์), `8e05c80` (21 ไฟล์); `GW/.../DeviceEntitlementVerifier.cs:15-41`; `GW/.../SchoolBotServiceKey.cs:5-28`; `GW/ApiGateway.API/SchoolBot/SchoolBotRegistration.cs:77-94,104`; `GW/ApiGateway.Application/Extensions/ApplicationServiceExtensions.cs:37`; `GW/.../LicenseGrpcRepository.cs:32-37`; `API/GrpcServices/LicenseGrpcService.cs:63-69`; `API/ConfiguredGatewayPeerVerifier.cs:8-10`; `API/GrpcServices/GatewayPrincipalResolver.cs:25,68`; `FE/lib/auth.ts:3-116`; `FE/lib/session-crypto.ts`; `FE/middleware.ts:5-60`; `FE/features/auth/components/LoginForm.tsx:40-151`; ใน backend ยังไม่มี `StandaloneAuth`/`SchoolBotIdp`/login audit (grep)
- ยังไม่มีใครตรวจ: วิธีตรวจ token ของ SB ทั้ง 3 ชนิดโดยไม่แก้ SB (R-32, SL-P3-SURVEY), CNI บังคับ NetworkPolicy หรือไม่ และ overlay ของ prod (R-27/R-28), route prefix `/api` ของ controller (อนุมานจาก Desktop/BFF ที่เรียก `/api/auth/...`), ค่า `TrustedProxyNetworks` ในแต่ละ env, สถานะ kill switch 2FA ใน production, `WebLoginTests`/`WebTwoFactorTests` หลัง `f057dc07` (ไม่ได้รันเพราะ Docker ปิด), `AccountLockedUntil` ถูกตั้งใน `/api/auth/login` หรือไม่ (เห็นแค่การนับ ✔ `AuthService.cs:168`)

## Decisions — ตารางรวม Rev 9

> ตารางเดียวที่ใช้อ้างอิงได้: รวม D1–D8 (spec) และ AD ที่ยังมีผลทั้งหมด จัดตามหัวข้อ · ตารางรายละเอียดตามลำดับเวลาอยู่ถัดไป (ประวัติ)
> AD ที่ถูกแทน: AD-11, AD-16 → AD-25 (ไม่แยก role TAdmin) · AD-20 ถูกขยายโดย AD-35/AD-47

| หัวข้อ | สิ่งที่ตัดสินแล้ว | อ้างอิง |
|---|---|---|
| **องค์กร** | entity `SchoolBotOrganization` (`OrgId`) เป็นแกน tenant ทั้ง 2 โหมด, `SchoolBrightId` nullable | D1, AD-2 |
| | TAdmin สร้าง/จัดการ/ผูก/เลิกผูกในหน้าเดียว ไม่สร้างอัตโนมัติ; เริ่มแบบปิด เปิดได้เมื่อมี license active; ไม่ลบ ใช้ปิดใช้งาน | AD-7, AD-18 |
| | เลิกผูก SB → ปิดใช้งาน ข้อมูลอยู่; ผูกโรงเรียนอื่นได้เฉพาะเมื่อยังไม่เคยใช้งาน (นับกว้าง รวมแถวที่ลบแล้ว); องค์กร standalone ที่เคยใช้งานแล้วห้ามผูก SB ในเฟสแรก | AD-19, AD-23, AD-26, AD-29, AD-50 |
| | license หมดอายุ/ยกเลิก → องค์กรเปิดค้าง แต่ได้ `LICENSE_REQUIRED` ต่อแล้วใช้ได้ทันที | D8, AD-22 |
| **TAdmin** | ทุกคนมีสิทธิ์เต็ม ไม่แยก role; สร้าง admin คนแรกขององค์กร และรีเซ็ตรหัส/ปลดล็อก admin องค์กร | D3, AD-25, AD-17 |
| **Bridge** | canonical model + port/adapter ใน backend (ไม่ใช่ MCP); ครอบทุกระบบ; ข้อยกเว้น: ผูกวิชาและส่งเกรดเข้า SB มีเฉพาะองค์กรที่ผูก SB | D6, AD-1, AD-12 |
| | เฟสแรกรองรับ SchoolBright และ School Bot สองแหล่ง เลื่อนการกำหนด custom mode ไปพิจารณาเมื่อมีกรณีใช้งาน | D56, OQ-26 |
| **ข้อมูลนักเรียน** | รหัสนักเรียน, ชื่อ, นามสกุล + เลขที่ (nullable) เท่ากันทั้ง 2 โหมด | D2, AD-9 |
| **บัญชี standalone** | ตาราง user เดียว (`Kind` = student/staff) + credential แยก + role แยก; บัญชี SB กับ standalone แยกกัน | D4, AD-3 |
| | role ต่อบัญชี: `org_admin` / `teacher` / `student` สิทธิ์คงที่; บุคลากรมีหลาย role ได้ นักเรียนมีแค่ student | AD-27, AD-30 |
| | ห้ามเปลี่ยน `Kind` staff↔student (สร้างบัญชีใหม่); ห้ามถอน `org_admin` จาก admin คนสุดท้ายขององค์กร (TAdmin แก้ได้เสมอ) | AD-51 |
| | `StudentCode` ไม่ซ้ำในองค์กร และเป็น username เริ่มต้น admin เปลี่ยน username ได้; username ไม่ซ้ำต่อองค์กร | AD-5, AD-46 |
| | โควตาบัญชี: บังคับกรอกตอนสร้างองค์กร standalone ไม่มีค่าเริ่มต้น ไม่ผูก license; นับรวมทั้งองค์กรเฉพาะบัญชีที่เปิด; ลดต่ำกว่าที่มี → ใช้ต่อได้ สร้างเพิ่มไม่ได้; ใช้เฉพาะ standalone | AD-14, AD-20, AD-35, AD-47 |
| **Login / ความปลอดภัย** | หน้า login กลางเลือกองค์กรก่อน: ผูก SB → SchoolBright เดิม, ไม่ผูก → บัญชี SchoolBot; โดเมน/แบรนด์/Desktop build เดียวกัน · **SUPERSEDED บางส่วนโดย Rev 10 (Accepted 2026-11-19)**: School Bot ออก token/session เดียว ส่วนองค์กรผูก SB ให้ FE login ที่ SB ตรงแล้วแลก token (AD-54, AD-55) | AD-5, AD-48 |
| | username + password, ลืมรหัสให้ admin องค์กรรีเซ็ต ไม่มีอีเมล; ไม่บังคับเปลี่ยนรหัสหลังรีเซ็ต | D7, AD-13, AD-45 |
| | รหัสผ่าน ≥ 6 ตัว; ผิด 5 ครั้งล็อก 15 นาที; admin องค์กรปลดล็อกได้ทันที | AD-32, AD-41 |
| | backend ออก token ES256, gateway ตรวจ; gateway↔backend ใช้ shared key `ServiceSchoolBotKey` (ไม่ใช้ mTLS) · **SUPERSEDED โดย Rev 10 (Accepted 2026-11-19)**: AD-4 ขยายเป็นออก token สำหรับทุกองค์กร (AD-56) · AD-10 ยกเลิกแล้วใช้ NetworkPolicy + `x-caller` เหมือน `sb-service-*` อื่นแทน (AD-62) | AD-4, AD-10 |
| **DB** | SchoolBotDB ยังไม่ใช้งานจริง เคลียร์ได้ ผู้ใช้ล้างเอง ไม่ seed หลักสูตรกลาง; schema ใหม่ใช้ `OrgId` ทุกตาราง | AD-15, AD-24 |
| | **PK-only เท่านั้น: ไม่มี FK / UNIQUE / index อื่น** — กฎบังคับในโค้ดด้วย lock; เพิ่ม index ภายหลังต้องให้ผู้ใช้อนุมัติ; principal/hash อิง `OrgId` | AD-21, AD-28, AD-53, AD-8 |
| **เทอม** | บังคับมีเทอม; ปีการศึกษาไทย 2 เทอม รูปแบบ SB (`2569-1` 16 พ.ค.–31 ต.ค., `2569-2` 1 พ.ย.–31 มี.ค.), admin แก้ได้ | AD-6, AD-33, AD-40 |
| | ระบบสร้างปีการศึกษาถัดไปล่วงหน้าอัตโนมัติ; 1 เม.ย.–15 พ.ค. ถือเทอมล่าสุดเป็นเทอมปัจจุบัน นักเรียนยังเข้าได้ | AD-44 |
| **Level** | Level = ชั้นปี; map จาก `TSubLevel.MasterCode`; เฟสแรกเฉพาะ ป.1–6 (211–216) ระดับอื่นครูกำหนดเอง | D5, AD-34, AD-39 |
| | ครูแก้ Level ได้ทั้ง 2 โหมด ผลเฉพาะเทอมนั้น เทอมใหม่กลับไปใช้ค่าจากระดับชั้น | AD-31, AD-38 |
| | Level ใช้ช่วยครู (แนะนำหลักสูตร, กรอง/จัดกลุ่มนักเรียน) และรายงาน **ไม่มอบหมายอัตโนมัติ** | AD-43 |
| **การมอบหมาย** | หน่วย = หลักสูตร หรือบทเรียนในหลักสูตร (ไม่มอบรายด่าน); กลุ่ม + รายคน = union; นักเรียนเห็นเฉพาะที่มอบหมาย | AD-36 |
| | เปิด/ปิดรายด่าน (`AccessEvent`) คงไว้เป็นชั้นที่สองภายในบทเรียนที่มอบหมาย | AD-42 |
| | ยกเลิกหลังเริ่มทำ: ซ่อนจากนักเรียน ผลอยู่ในรายงานครูและ export; มอบหมายกลับแล้วทำต่อได้ | AD-49 |
| | หลักสูตรถูก retire หลังมอบหมาย: ทำต่อได้จนจบเทอมด้วย revision สุดท้าย มอบหมายใหม่ไม่ได้ | AD-52 |
| **คะแนน** | export Excel (.xlsx) ทั้ง 2 โหมด; ส่งเข้าสมุดคะแนน SB เฉพาะ SB-linked | AD-12, AD-37 |

[มติ AD รายข้อและบริบท §0–1](./adr-bridge-tenant-001-history.md)

## 2. การตัดสินใจที่เสนอ (สรุปการออกแบบ)

| # | เรื่อง | ข้อเสนอ |
|---|---|---|
| P-1 | Bridge | canonical model + port + adapter ใน backend (AD-1) |
| P-2 | ขอบเขต | ทุก use case เรียก port; ข้อมูลของ School Bot ใช้ repository + `OrgId`; ข้อมูลของ SB มี adapter 2 ตัว |
| P-3 | เลือก adapter | `SchoolBotOrganization.DirectorySource` ตั้งจากการผูก/เลิกผูกในหน้า TAdmin |
| P-4 | tenant key | **ทุกตารางใน SchoolBotDB ใช้ `OrgId` แทน `SchoolId` ตั้งแต่ต้น** (ไม่มี `SchoolId` เหลือ); `SchoolBrightId` อยู่ที่ตารางองค์กรที่เดียว |
| P-5 | สร้าง schema | **baseline ใหม่ (Rev8) แทน Rev7 และเคลียร์ DB ทุก environment** (AD-15, AD-24, §4.4) — PK-only ไม่มี index อื่น (AD-21, AD-53); SQL อยู่ที่ `build/db/reset-schoolbotdb-rev8*.sql` |
| P-6 | token standalone | backend ออก ES256, gateway ตรวจ (AD-4) · **SUPERSEDED (Rev 10 Accepted)**: ขยายเป็นทุกองค์กร และ backend ตรวจซ้ำ (AD-56, AD-58) |
| P-7 | gateway↔backend | `ServiceSchoolBotKey` (AD-10) · **SUPERSEDED (Rev 10 Accepted 2026-11-19)**: ยกเลิกแล้วใช้ NetworkPolicy + `x-caller` แทน (AD-62) |
| P-8 | principal/hash | `org:{OrgId}:...` และ hash ที่มี `OrgId` ตั้งแต่ต้น (AD-8) |
| P-9 | คะแนน | export ไฟล์ทั้ง 2 โหมด; ส่งเข้าสมุดคะแนน SB เฉพาะ SB-linked |

## 3. Bridge

[รายละเอียด Bridge และการเข้าสู่ระบบ §3.1–3.8](./adr-bridge-tenant-001-bridge.md)

## 4. Data model

[รายละเอียดแบบข้อมูลและฐานข้อมูล §4.1–4.7](./adr-bridge-tenant-001-data-model.md)

งานส่วนผูกองค์กรใน SL-P1-03 ใช้กติกาที่ตกลงแล้วใน [data model §4.2](./adr-bridge-tenant-001-data-model.md)

## 5. Phase plan (ฉบับสุดท้าย)

| Phase | ส่งมอบ | เกณฑ์เสร็จ (AC) | ขึ้นกับ | ทำซ้อนได้กับ |
|---|---|---|---|---|
| **P0 Hardening** | FE: BFF verify signature, ปิด shared-password/fallback ใน non-dev, บังคับ `SESSION_SECRET`, token หมดอายุ → login ใหม่ · `ServiceSchoolBotKey` gateway↔backend (2 ค่าสำหรับ rotation) · **SUPERSEDED (Rev 10 Accepted 2026-11-19)**: ส่วน key ยกเลิก (AD-62) · P0 = SL-P0-01 + SL-P0-03 (`done-local`) · SL-P0-02 หยุด | AC-1.6, AC-1.7; ยิงตรงเข้า backend ไม่มี key = `Unauthenticated` | - | P1 (คนละไฟล์) |
| **P1 Org foundation** | ผู้ใช้รัน precheck + `reset-schoolbotdb-rev8.sql` (§4.4) · entity/DbContext/memory store/`DatabaseSelfCheck` ตรง 45 ตาราง · วัด performance query หลักบน PK-only (R-18) · `SchoolBotOrganization` + state machine + หน้า TAdmin (สร้าง [บังคับกรอกโควตาถ้า standalone], ผูก/ผูกใหม่ตาม `HasLearningData`/เลิกผูก, เปิดปิด, license ผูกองค์กร) · `OrgResolver` + principal/hash `org:{OrgId}` · entitlement `org_id` (+`school_id` สำหรับ SB) | AC-1.9, 2.2 (SB), 2.3, 2.4, 2.5, 2.7; regression SB ทั้งหมด | P0 (แนะนำ) | P0 |
| **P2 Bridge (SB adapters)** | canonical model + 6 ports + SchoolBright adapters; ทุก use case §3.2 เรียก port; conformance test; export .xlsx (ทำงานได้ทั้ง 2 โหมดเมื่อ P4 เสร็จ) | พฤติกรรมเดิมไม่เปลี่ยน, AC-7.3, AC-6.2 (SB) | P1 | P3 |
| **P3 Standalone identity + login กลาง** | `SchoolBotUser/Credential/UserRole` + กติกาบัญชี (AD-46, AD-51), `StandaloneAuth` gRPC, ES256 key, gateway scheme + login route, หน้า login เลือกองค์กร, refresh + ล็อก/ปลดล็อก, TAdmin สร้าง admin คนแรก, รีเซ็ตรหัส | AC-1.1, 1.2, 1.5, 1.5b | P1 | P2 |
| **P4 Standalone adapters + จัดการองค์กร** | เทอม (สร้างปีอัตโนมัติ + กฎ 1 เม.ย.–15 พ.ค.) / กลุ่ม / สมาชิก / ครู + standalone adapters ทุก port + หน้าจัดการผู้ใช้/กลุ่ม/เทอม + import CSV idempotent + โควตา + role | AC-3.1–3.4, 7.1, 6.1, 2.6 | P2, P3 | P5 |
| **P5 Desktop standalone** | Desktop อ่าน `org_id` เลือก flow ตามโหมด, Go verifier รับ token standalone, release installer (build เดียวกัน AD-48) | AC-1.3, 1.4, 2.2 (standalone) | P3 | P4 |
| **P6 Level + Assignment** | `ILevelPort` (master code ป.1–6 + override รายเทอม + ใช้แนะนำ/กรอง/รายงาน), `SchoolBotAssignment` (หลักสูตร/บทเรียน, union, ยกเลิก/มอบกลับ, retire), แผนที่ Lesson Missions จาก assignment + AccessEvent ชั้นที่สอง, หน้าครูมอบหมาย | AC-4.x, 5.x | P2 (โหมด SB), P4 (standalone), TODO-11 | - |
| ภายหลัง | กฎ username/password รายองค์กร, ระดับชั้นนอก ป.1–6, ยกเลิกข้อจำกัด 1 map ต่อ Level | AC-1.8 | AD-14, AD-39 | - |

ลำดับวิกฤต: P0/P1 → P2 ∥ P3 → P4 ∥ P5 → P6 · ตาราง Assignment/LearnerLevel และ `SchoolBotLevel.MasterCode` อยู่ใน baseline Rev8 ตั้งแต่ P1 จึงไม่ต้องมี migration ระหว่างทาง · ก่อนเปิดใช้ P4 บน production ต้องตอบ OQ-10 (PDPA)

## 6. Risk ที่ยังเหลือ

ทุกข้อด้านล่างยังเปิดอยู่และมีมาตรการแล้ว (R-14 ผู้ใช้ยอมรับแล้ว) · risk ที่เพิ่มใน Rev 8: R-16, R-17 · Rev 9: R-18

| # | Risk | ระดับ | มาตรการ |
|---|---|---|---|
| R-18 | **performance จาก PK-only ไม่มี index (AD-53):** ทุก query ที่กรองด้วย `OrgId`, `LearnerId`, `CourseRunId`, `TokenHash` (ทุก request ที่ตรวจ session), `KeyHash` (activate license), username ตอน login, assignment ของนักเรียนตอนเปิดแผนที่ เป็น sequential scan — ช้าลงตามจำนวนแถวรวมทุกองค์กร; lock ที่ถือระหว่าง scan (ตรวจซ้ำ username/โควตา) นานขึ้น | กลาง (ต่ำตอนข้อมูลน้อย, สูงขึ้นเมื่อมีหลายองค์กร) | **วัดใน P1**: เก็บ p95/p99 ของ query หลัก (session lookup, login, roster/attempt ต่อห้อง, แผนที่นักเรียน, `HasLearningData`) ด้วย `EXPLAIN (ANALYZE, BUFFERS)` บนข้อมูลจำลองขนาดเป้าหมาย และตั้งเกณฑ์ (เช่น session lookup < 50 ms) · เกินเกณฑ์ → arch เสนอ index ราย query พร้อมผลวัด **ให้ผู้ใช้อนุมัติก่อน** แล้วทำเป็น migration แยก (ไม่แก้ baseline) · ระหว่างนี้: cache session ที่ตรวจแล้วระยะสั้นใน backend, query ด้วย `LIMIT 1`/`EXISTS`, ไม่ query ใน loop |
| R-16 | สร้างปีการศึกษาอัตโนมัติ (AD-44): job ล้มหรือรันซ้ำ → ไม่มีเทอม/เทอมซ้ำ; ช่วง 1 เม.ย.–15 พ.ค. ถ้าคำนวณผิดนักเรียนเข้าไม่ได้ | กลาง | job idempotent ใต้ lock แถวองค์กร + สร้างแบบ lazy ตอนไม่พบเทอม; test วันขอบ (31 มี.ค., 1 เม.ย., 15/16 พ.ค., 31 ต.ค./1 พ.ย.) และเขตเวลา Asia/Bangkok |
| R-17 | ยกเลิก/มอบกลับ/retire (AD-49, AD-52): ความคืบหน้าต้องผูกกับนักเรียน + บทเรียน ไม่ใช่ assignment id มิฉะนั้นมอบกลับแล้วเริ่มใหม่ | ต่ำ | ออกแบบ attempt ของ Lesson Missions อ้าง `ActivityId`/บทเรียน (เป็นแบบนี้อยู่แล้วใน `SchoolBotLessonMissionAttempt`) + test มอบกลับ |
| R-1 | shared key ไม่เข้ารหัสใน cluster, replay ได้, อยู่ใน env ของ pod | กลาง | NetworkPolicy, rotation 2 ค่า, ไม่ log, HMAC ต่อ request ภายหลัง |
| R-2 | FE ไม่ verify signature, fallback/shared password, secret default (`FE/lib/auth.ts:9`) | สูง | P0 ก่อน P3 |
| R-3 | รหัสผ่าน standalone: brute force — ขั้นต่ำแค่ 6 ตัว (AD-32) และเฟสแรกไม่มีกฎรายองค์กร | สูง | ล็อก 5 ครั้ง/15 นาที + rate limit ต่อ IP ที่ gateway, PBKDF2-HMAC-SHA256 600k รอบ, credential ตารางแยก, error ไม่เปิดเผยเหตุผล |
| R-4 | tenant leak / แถวกำพร้า: query ลืม filter `OrgId` และไม่มี FK กันข้อมูลอ้างองค์กรที่ไม่มีจริง (AD-21) | สูง | conformance + isolation test (AC-2.1) ทุก endpoint, arch test ห้าม feature code ใช้ DbContext SB ตรง, EF global query filter `OrgId`, repository รับ `OrgId` จาก `OrgContext` เท่านั้น |
| R-5 | **สมมติฐาน "ยังไม่ใช้งาน" ผิดใน env ใด env หนึ่ง** (มี license/Desktop ของผู้ทดสอบหรือโรงเรียนนำร่อง) | กลาง | §4.4 ข้อ 1 นับแถวก่อนเคลียร์ทุก env + backup + human confirmation; พบข้อมูลจริง = หยุดและถามผู้ใช้ |
| R-6 | id namespace: `LearnerId/ClassroomId` ของ SB กับ standalone ชนเมื่อเปลี่ยนโหมด/ผูกคนละโรงเรียน | กลาง | ผูกครั้งแรกหรือผูกโรงเรียนอื่นได้เมื่อ `HasLearningData=false` ซึ่งนับหลักฐานข้อมูลการเรียนที่ถูกลบถาวรด้วย (AD-23, AD-26, D32) · principal ของ standalone มี namespace `sb` |
| R-7 | baseline ใหม่ไม่ตรงโค้ด | ต่ำ | กระทบยอดแล้ว (34 entity/484 property = Rev7 + 2 ตาราง Lesson Missions + `ImportSource`); `DatabaseSelfCheck` เป็นตัวตัดสินหลังแก้ entity |
| R-15 | AD-36 เปลี่ยนพฤติกรรม Lesson Missions ของทุกองค์กร: นักเรียนเห็นแผนที่ว่างจนกว่าครูมอบหมาย — ถ้าเปิดใช้กลางเทอมนักเรียนจะ "หายบทเรียน" | กลาง | สถานะว่างที่อธิบายชัด, ปุ่มมอบหมายทั้งหลักสูตรให้ทั้งห้องในคลิกเดียว, ประกาศครูก่อนเปิด P6 |
| R-14 | **(ยอมรับแล้ว AD-28)** กฎไม่ซ้ำด้านความปลอดภัย (`(OrgId, Username)`, `TokenHash`, `KeyHash`) ไม่มี UNIQUE ใน DB — โค้ดที่ลืมถือ lock หรือเขียนตรงเข้า DB อาจสร้างซ้ำ (username ซ้ำ = login ได้บัญชีผิดคน) | กลาง | ทุกเส้นทางเขียนผ่าน repository เดียวที่ถือ advisory lock/lock แถวองค์กร (§4.1), test ขนาน, ห้ามเขียนตรงเข้า DB; ตรวจเป็นระยะด้วย query `GROUP BY "OrgId", lower("Username") HAVING count(*) > 1` |
| R-8 | performance: SB adapters อ่าน school DB หลายครั้งต่อ request + `OrgResolver` | กลาง | cache org, batch, วัด p95 ก่อน/หลัง P2 |
| R-9 | Desktop รุ่นเก่าไม่รู้จัก `org_id`/token standalone (`gatewaysession.go:43,70`) | กลาง | P5 release; คง `school_id` ใน entitlement ของ SB-linked |
| R-10 | TAdmin ทุกคนมีอำนาจเต็ม (AD-25): ปิดองค์กร/เลิกผูก/รีเซ็ตรหัส admin องค์กรได้ทุกคน กดผิดกระทบทั้งโรงเรียน | กลาง | audit ทุกการกระทำ (`Actor = admin:{id}`), หน้าจอยืนยันก่อนปิด/เลิกผูก, เลิกผูกไม่ลบข้อมูล (AD-19) จึงย้อนได้ด้วยการผูกโรงเรียนเดิม |
| R-11 | `SchoolBotSliceGate` ปิด route ใน Production | ข้อมูล | ทีม gateway เปิดพร้อม P1/P3 |
| R-12 | PDPA: standalone เก็บข้อมูลเด็กเอง (OQ-10) | กลาง | จำกัด AD-9, audit, ตอบ OQ-10 ก่อน P4 production |
| R-13 | signing key ของ entitlement ใน Desktop เป็น dev key (`trusted_keys.go:10-25`) | กลาง | ใช้จังหวะเคลียร์ DB ออก production key ก่อนใช้งานจริง |

## 7. Learning notes

- **Canonical model / Port / Adapter**: ฟีเจอร์พูดภาษากลาง (`Student.FirstName`) adapter แปลไปคอลัมน์จริง (`TUser.SName` หรือ `SchoolBotUser.FirstName`) — มีต้นแบบแล้วคือ `IAssessmentAuthority` กับ `SchoolAssessmentAuthority`
- **Greenfield reset vs expand/contract**: expand/contract ใช้เมื่อมีข้อมูลจริงที่ต้องรักษาระหว่างเปลี่ยน; เมื่อยังไม่มีผู้ใช้ (AD-15) การสร้าง schema ใหม่ให้ถูกตั้งแต่ต้นถูกกว่าและเข้าใจง่ายกว่ามาก — แต่หลังเริ่มใช้งานจริง ทุกการเปลี่ยน schema ต้องกลับไปใช้ migration เพิ่มเท่านั้น
- **State machine ขององค์กร**: เขียนสถานะและเงื่อนไขเปลี่ยนสถานะให้ชัด (Disabled → Enabled ต้องมี license) ช่วยให้ test ครบทุกทาง
- **Shared key vs mTLS**: shared key พิสูจน์ว่าผู้เรียกรู้ความลับ แต่ไม่เข้ารหัสช่องทางและ replay ได้; mTLS พิสูจน์ตัวตนด้วย certificate และเข้ารหัสด้วย

## 8. Decision Quality Gate สำหรับ Rev 9

1. แก้ปัญหาอะไร: tenant/ข้อมูลองค์กรผูกกับ SchoolBright 100% ขายให้องค์กรที่ไม่มี SchoolBright ไม่ได้
2. ทำไมตอนนี้: ยังไม่มีผู้ใช้จริง (AD-15) — เป็นจังหวะที่เปลี่ยน tenant key ได้ถูกที่สุด หลังเปิดใช้จะต้องทำ expand/contract ที่แพงกว่ามาก
3. ทางที่ง่ายกว่า: คง `SchoolId` แล้วให้ standalone ใช้เลขติดลบ — ขัด D1 และเปราะ; คง Rev7 + migration ซ้อน — ได้ผลเท่ากันแต่อ่านยากกว่า
4. ทำไมแนวทางนี้เหมาะ: schema ถูกตั้งแต่ต้น, Bridge ใช้ seam เดิม, ไม่เพิ่ม service
5. สมมติฐานที่ยังไม่พิสูจน์: ทุก env ไม่มีข้อมูลจริง (ตรวจด้วย precheck); สคริปต์ Rev8 ยังไม่เคยรันจริง (ควรรันบน DB ว่างใน local ก่อน dev); ทีม gateway รับ scheme + service key; latency SB DB
6. ถ้าล่ม: SB DB ล่ม → `DIRECTORY_UNAVAILABLE`; deploy baseline ล้ม → transaction rollback ทั้งไฟล์ + restore จาก backup; key หลุด → rotation; signing key หลุด → หมุน kid + revoke session
7. ทดสอบ: `DatabaseSelfCheck`, conformance test, isolation test (AC-2.1), test state machine องค์กร, regression SB (AC-1.7), test ยิงตรงไม่มี key
8. 6 เดือนข้างหน้า: baseline เดียว + `OrgId` ทุกตาราง + principal รูปเดียว + mapping §3.4 + adapters ที่เดียว

## 9. Rollback plan

- P0 key: config ปิดการบังคับเฉพาะช่วง rollout (**SUPERSEDED (Rev 10 Accepted)**: ไม่มี key แล้ว AD-62)
- P1 (baseline): ก่อนเปิดให้ใช้งาน rollback = restore backup จาก §4.4 ข้อ 2 + deploy โค้ดรุ่นเดิม; หลังมีผู้ใช้จริงแล้วไม่มี rollback ด้วยการ reset อีก
- P2: DI กลับไปใช้ Authority เดิม (adapter ห่อของเดิมอยู่แล้ว)
- P3/P5: ถอด scheme `SchoolBotIdp` ที่ gateway = ปิด standalone ทันที บัญชี SB ไม่กระทบ (**SUPERSEDED (Rev 10 Accepted)**: การถอด scheme จะปิด School Bot ทุกองค์กร แต่ SchoolBright ไม่กระทบ ดู §R10.5)
- องค์กรใดมีปัญหา: ปิดใช้งาน (ไม่ลบ, AD-18)

## 10. คำถามที่เลื่อนไปทีหลังได้

P0 และงาน P1 ที่เป็นอิสระเตรียมส่งต่อได้ตามเกณฑ์ของแต่ละใบงาน งานผูกองค์กรใน SL-P1-03 ใช้ [กติกาที่ตกลงแล้ว](./adr-bridge-tenant-001-data-model.md)

มติที่ปิดแล้ว ได้แก่ Q1–Q14 ของ Rev 2, OQ-7, 9, 11, 12, 13, 15 (คงข้อจำกัดเฟสแรก), 16, 19, 21–25, 28, 29, 30, 31, 32, 33, 35 (เฟสแรก), 39, 46, 47, 49, 51, AC-5.5, OQ-B1..B18

| # | เรื่อง | เลื่อนได้ถึงเมื่อไร | ใครตัดสิน |
|---|---|---|---|
| OQ-10 | PDPA ข้อมูลเด็ก: ความยินยอมผู้ปกครอง, ผู้ควบคุมข้อมูล, ลบ/ส่งออกตามคำขอ, ระยะเวลาเก็บ | **ก่อนเปิด standalone (P4) บน production** | กฎหมาย/DPO |
| OQ-27 | โมเดลการคิดเงิน (ต่อองค์กร/เครื่อง/ที่นั่ง, trial, หมดอายุแล้วข้อมูลอ่านได้ไหม) | ก่อนขาย standalone เชิงพาณิชย์ (license ผูกองค์กรแล้ว โควตาไม่ผูก license ตาม AD-47 จึงไม่บล็อกการพัฒนา) | ฝ่ายธุรกิจ |
| OQ-26 | ขอบเขตเฟสแรกยืนยันแล้วตาม D56 ให้รองรับ SchoolBright และ School Bot | พิจารณา custom mode เมื่อมีกรณีใช้งานจริง (§3.6) | ผู้ใช้ |
| OQ-35 (หลังเฟสแรก) | ย้ายองค์กร standalone ที่เคยใช้งานแล้วไปผูก SB (จับคู่นักเรียน/ผลการเรียน) | หลัง P6 | ผู้ใช้ + arch |
| OQ-34 | ย้ายงาน/project ระหว่างบัญชี SB กับ standalone ของคนเดียวกัน | หลัง P6 | ผู้ใช้ |
| OQ-8 / OQ-20 | นักเรียนเห็น Level อื่น / ครูมอบหมายข้าม Level — AD-36 + AD-43 ทำให้ "เห็นตามที่มอบหมาย, ครูเลือกเสรี" เป็นพฤติกรรมตั้งต้น ทบทวนถ้าเจ้าของหลักสูตรต้องการจำกัด | หลัง P6 | เจ้าของหลักสูตร |
| OQ-14 | หลักสูตรขององค์กร/ครูสร้างเอง | หลัง P6 (schema รองรับแล้วด้วย `OrgId` ในตารางเนื้อหา) | เจ้าของผลิตภัณฑ์ |
| ระดับชั้นนอก ป.1–6 | เพิ่ม Level + master code อนุบาล/มัธยม | เมื่อมีหลักสูตร (AD-39) | เจ้าของหลักสูตร |
| กฎ username/password รายองค์กร | AD-14 | หลังเฟสแรก | ผู้ใช้ |

**งานตรวจที่ไม่ใช่คำถามผู้ใช้ (ต้องทำก่อน/ระหว่าง P1):** TODO-11 ยืนยันค่า master code 211–216 จาก DB จริง · รัน precheck ทุก env และลองรัน reset บน DB ว่างใน local · ตรวจว่า prod ใช้ dev signing key หรือไม่ (R-13) · งาน build/DBA: TODO-1 (`License.SchoolName`), TODO-2 (คอลัมน์ refresh ของ Session), TODO-8 (ความยาว AdminId), TODO-9 (`CreateBy` integer เก็บ AdminId ไม่ได้)

## 11. ระดับความมั่นใจของหลักฐาน

- arch เปิดอ่านเอง (✔): `GatewayIdentity.cs:1-41`; `GatewayPrincipalResolver.cs:60-159`; `InfrastructureServiceExtensions.cs:20-78`; `SchoolAssessmentAuthority.cs` ช่วงที่ระบุ; `PostgresGradeDestination.cs` (grep); `SBE/Tuser.cs`, `Temployee.cs`, `TsubLevel.cs`, `TtermSubLevel2.cs`, `Tterm.cs`, `TstudentClassroomHistory.cs` (grep); `ENT/SchoolBotAttempt.cs:1-45`; `ConfiguredGatewayPeerVerifier.cs:8` (grep); `GW/.../GatewayCallMetadataInterceptor.cs:1-80`; `GW/.../SchoolBotRequestPreparation.cs:20-44`; knowledge `build/db/schoolbot_db.sql` ทั้งไฟล์ (Rev7, ใช้เป็นฐานของ Rev8); `DatabaseSelfCheck/Program.cs:95-174`; `SchoolBotDbContext.cs:200-244`; entity `SchoolBotLessonMissionAccessEvent.cs`, `SchoolBotLessonMissionAttempt.cs`; (Rev 6) `SBE/TsubLevel.cs:1-45`, `SBE/Tlevel.cs:1-31`, `SBE/TmasterDatum.cs:1-21`, `SBE/Tyear.cs:1-25`, `SBE/Tterm.cs:1-33`, `JabjaiSchoolSingleDBPostgreSQLDBContext.cs:9649-9699`, `sb-service-student-affiar/.../EqRules.cs:1-40`, `.../ScoreWindowResolver.cs:94-115`, `sb-service-personal-information/.../ReportRepository.cs:548-577`
- ไม่ได้ตรวจ: ค่าจริงของ `TSubLevel.MasterCode` ใน DB (โค้ดบอกได้แค่ค่าที่ถูกอ้าง), legacy `VisitHomeLogic.cs`/`BehaviorHistory.cs` ที่ comment อ้างถึง
- ไม่พบคอลัมน์ `TUser.sStudentName` ตามตัวอย่างของผู้ใช้ ชื่ออยู่ที่ `TUser.SName` + `SLastname`
- มาจาก subagent (ยังไม่ตรวจซ้ำ): file:line อื่นใน §1, §4.7, §6 รวม entity 33 ตัว, `DeviceEntitlementVerifier.cs:25` (grep), gateway pipeline, Desktop, FE, `SchoolProfileRepository.cs:21`, `LessonMissionClassroomAuthority.cs`, `ProjectService.cs:168`, `LicenseAdminService.cs:78`, `DatabaseSelfCheck/Program.cs`
- ยังไม่มีใครตรวจ: จำนวนแถวจริงในแต่ละ env, การรันสคริปต์ Rev8 จริง (ไม่มีใครรัน), คอลัมน์ของ `TclassMember`/`TplanCourseTeacher`

## 12. บันทึกการอนุมัติ

ผู้ใช้อนุมัติ ADR Rev 9 เมื่อ 2026-11-19 ในแชท Codex

> อนุมัติ ADR Rev 9 ยืนยัน Bridge สองแหล่งในเฟสแรก แล้วให้ `pm` แตกใบงาน P0/P1

สองแหล่งที่อนุมัติคือ SchoolBright และ School Bot ส่วน custom mode เลื่อนไปพิจารณาเมื่อมีกรณีใช้งานจริง การดำเนินงาน P0/P1 ใช้เกณฑ์ §5 และการอนุมัติการ reset ตาม §4.4

| เกณฑ์ (role arch / LEARNING) | สถานะ |
|---|---|
| คำถามออกแบบก่อนส่งงาน | P0 เดินตามแผนได้ งานผูกองค์กรใน P1 ใช้กติกาตาม §10 |
| ทางเลือก + trade-off ของเรื่องหลัก (ตำแหน่ง Bridge, ผู้ออก token, ตาราง user, ชื่อ entity, Term, การ reset DB, Assignment) | ✔ §3, §4 |
| Decision Quality Gate 8 ข้อ | ✔ บันทึกไว้ใน §8 พร้อมสมมติฐานที่ต้องตรวจใน P1 |
| Rollback plan | ✔ §9 |
| Risk ที่เหลือมีมาตรการ | ✔ §6 |
| สัญญา DB ที่ส่งต่อ build ได้ | ✔ `reset-schoolbotdb-rev8.sql` (45 ตาราง PK-only ไม่มี index อื่น) — เหลือ TODO-11 + TODO งาน build; วัด performance ใน P1 (R-18) |
| หลักฐานโค้ด | ⚠ บาง file:line มาจาก subagent ยังไม่ตรวจซ้ำ (§11) — ให้ `check` ยืนยันตอนเขียนใบงาน P1 |

**งานหลังอนุมัติ**

1. DBA ยก PART B ของ `reset-schoolbotdb-rev8.sql` เป็น `schoolbot_db.sql` Rev8 (baseline ใหม่) และปรับ `schoolbot_db_rollback.sql`
2. ปรับสัญญา idempotency และตัวตน นิยาม `SchoolBotLevel` มติ 010/011 และจุดอ้างอิง Quiz กับ auth แล้ว ดู [สถานะงานเอกสาร](../../modules/auth/shared/follow-ups.md) สำหรับรายการที่ยังรอหลักฐานหรือการตรวจรับ
3. `pm` จัดทำ [ใบงาน P0/P1](../plan/standalone-login-p0-p1-work-packages.md) ตาม §5 แล้ว ใบงานรอตรวจขอบเขตและอนุมัติราย packet ก่อน dispatch

### 12.1 Rev 10 (Accepted 2026-11-19)

ผู้ใช้อนุมัติ ADR Rev 10 เมื่อ 2026-11-19 ในแชท (ส่งต่อโดยนายช่าง) โดย arch บันทึกการอนุมัติเท่านั้น ไม่ได้ตัดสินใจแทนผู้ใช้

> อนุมัติ Rev 10

**มติที่อนุมัติ** (รายละเอียดใน §R10.1)

| มติ | สรุป |
|---|---|
| AD-54 | School Bot เป็นผู้ออก token/session เดียวของทุกองค์กรและทุกช่องทาง |
| AD-55 | องค์กรผูก SB: FE login ที่ SB ตรงแล้วแลก token (`auth/exchange`) และรหัสผ่านของ SB ไม่ผ่าน School Bot |
| AD-56 | token ES256 ของ School Bot ทั้งสองโหมด (ขยาย AD-4) |
| AD-57 | audit การ login/exchange/refresh/logout ใน `SchoolBotLoginEvent` เก็บ 180 วัน |
| AD-58 | `/api/service-school-bot/**` ใช้ `SchoolBotIdp` อย่างเดียว รวม `admin/*` และ backend ตรวจ token ซ้ำ |
| AD-59 | กติกาถาวร "ห้ามแตะ auth ของ SchoolBright" ข้อยกเว้นเดียวคือถอดโค้ดของ School Bot เอง (ทำแล้วเป็น SL-P0-03 `f057dc07`) |
| AD-60 | ย้ายการตรวจ entitlement ของ Desktop เข้า flow ของ School Bot (ถอดจาก SB แล้ว ส่วนที่เหลืออยู่ P3/P5) |
| AD-62 | ไม่มี shared key gateway↔backend ใช้ NetworkPolicy + `x-caller` (แทน AD-10) |
| ~~AD-61~~ | ถอนระหว่างร่าง ไม่อยู่ในชุดที่อนุมัติ |

**OQ ที่ปิดแล้วทั้งหมด** (มติผู้ใช้ 2026-11-19 รายละเอียดใน §R10.7)
- OQ-R10-1 = FE แยกทาง + แลก token
- OQ-R10-2 = Desktop ใช้ `/api/auth/login` แล้ว exchange (ปิดตาม OQ-R10-1)
- OQ-R10-3 = TAdmin ย้ายมา exchange ใน P3
- OQ-R10-4 = เก็บ 180 วัน
- OQ-R10-5 = absolute 12 ชม. และ refresh ไม่เรียก SB
- OQ-R10-6 = backend ตรวจ token ซ้ำใน P3
- OQ-R10-7 = (ก) ผ่าน BFF ฝั่ง server

**มติ Rev 9 ที่ superseded**: AD-4 (ขยาย), AD-5 (บางส่วน), AD-10 → AD-62, Bridge §3.7 (แผนภาพ login กลาง + `x-school-id`/OrgResolver ของ SB-linked), Bridge §3.8 (ทั้งตาราง) ดู §R10.2

| เกณฑ์ (role arch / LEARNING) | สถานะ ณ วันอนุมัติ |
|---|---|
| ทางเลือก + trade-off | ✔ DQG ข้อ 3–4 (§R10.6) และ OQ table (§R10.7) |
| Decision Quality Gate 8 ข้อ | ✔ §R10.6 โดยสมมติฐานที่ยังไม่พิสูจน์ระบุไว้ในข้อ 5 |
| Rollback plan | ✔ §R10.5 |
| Risk ที่เหลือมีมาตรการ | ✔ §R10.4 (R-19..R-33) |
| OQ ที่ผู้ใช้ต้องตัดสิน | ✔ ปิดครบ (OQ-R10-1..7) |

**งานติดตามหลังอนุมัติ** (ไม่ใช่เงื่อนไขค้างของการอนุมัติ)
1. **SL-P3-SURVEY (R-32)**: หาวิธีตรวจ token ของ SB ทั้ง 3 ชนิดโดยไม่แก้ SB ก่อนเริ่มโค้ด P3 ส่วนองค์กรผูก SB ถ้าไม่พบทางให้กลับมาถามผู้ใช้
2. **ตรวจ file:line ซ้ำ**: รายการ "มาจาก subagent/coordinator" ใน §R10.8 (เช่น `SchoolBotRegistration.cs:77-94`, `DeviceEntitlementVerifier.cs`, `FE/lib/auth.ts`, `LicenseGrpcService.cs:63-69`) ให้ `check` ยืนยันตอนเขียนใบงาน P3/P5
3. **SL-P0-03**: Developer push + เปิด PR `f057dc07` เข้า `release/development` ก่อนตัดรอบ release ถัดไป (R-30) และรัน `WebLoginTests`/`WebTwoFactorTests` (ต้องมี Docker)
4. **งานตรวจ NetworkPolicy** AC-R10-9 (R-27/R-28)
5. **DBA/`pm`**: เพิ่ม `SchoolBotLoginEvent` และคอลัมน์ `SchoolBotSession` (§4.8) เข้า reset script/baseline ใน SL-P1-01 และปรับ SL-P1-04 ตาม §R10.3 (`pm` ทำในใบงาน)
6. **ติดตาม R-33**: ถ้าพบ 429 จาก SB ตอน login พร้อมกันใน dev/pilot ให้ขอเจ้าของ gateway พิจารณา `TrustedProxyNetworks`
7. **OQ-10 (PDPA)** ยังต้องตอบก่อนเปิด production (ผูกกับ audit 180 วัน)

## Changelog

- 2026-11-19 arch: **บันทึกการอนุมัติ Rev 10** (ผู้ใช้: "อนุมัติ Rev 10")
  - เปลี่ยนป้าย Rev 10 จาก Proposed เป็น Accepted ทุกจุด
  - frontmatter คง `status: accepted` และเพิ่ม `revision: 10` ส่วนหัวเอกสารระบุว่าฉบับปัจจุบันคือ Rev 10
  - ทำเครื่องหมาย SUPERSEDED ให้ AD-4/AD-5/AD-10, §2 P-6/P-7, §5 P0, §9, Bridge §3.7/§3.8 และ AD-61 (ถอน)
  - เพิ่ม §12.1 ซึ่งมีมติที่อนุมัติ, OQ ที่ปิด, เกณฑ์ และงานติดตาม
  - §R10.3 ปรับข้อความถึง `pm`

- 2026-11-19 arch: ปิด **OQ-R10-7 = (ก)** ตามมติผู้ใช้
  - login เว็บและ Admin Console ของบัญชี SB ผ่าน BFF ฝั่ง server เหมือนวันนี้แล้ว BFF ทำ exchange ต่อ
  - ไม่แก้ CORS หรือ config อื่นของ gateway และ token ของ SB ไม่ผ่าน JS ของ browser
  - เพิ่ม **R-33**: IP/โควตา `sensitive` รวมที่ BFF เท่ากับวันนี้ มี trigger คือ 429 ตอน login พร้อมกันใน dev/pilot และมาตรการสำรองคือขอเพิ่ม IP ของ BFF ใน `TrustedProxyNetworks` โดยเจ้าของ gateway อนุมัติ
  - ปรับ R-19, R-31, SL-P3-BFF, §R10.0 ข้อ 5, หลักฐาน และหมายเหตุของ OQ table
  - **ไม่มี OQ ของ Rev 10 เปิดอยู่แล้ว** เหลือแค่งานสำรวจ SL-P3-SURVEY (R-32)
  - สถานะ Rev 9/Rev 10 ไม่เปลี่ยน
- 2026-11-19 arch: ปิด OQ ตามมติผู้ใช้ในแชท
  - **OQ-R10-1 = "FE แยกทาง + แลก token"**
    - FE login ที่ SB ตรงแล้ว `auth/exchange` → แก้ AD-54/AD-55 และ BFF (SL-P3-BFF), P3 (+SL-P3-SURVEY), P5
    - R-19 ปิดสำหรับ Desktop, R-21 ปิด, R-26 เปลี่ยนเป็นเรื่องแลกข้ามองค์กร/ซ้ำ/หมดอายุ
    - เพิ่ม R-31 (token ของ SB มาที่ School Bot) และ R-32 (ยังไม่รู้วิธีตรวจ token โดยไม่แก้ SB)
  - **OQ-R10-2** ปิดตามไปด้วย
  - **OQ-R10-3** ย้าย TAdmin มา exchange `channel=admin` ใน P3 โดยไม่มีข้อยกเว้น AD-58
  - **OQ-R10-4** เก็บ 180 วัน (AD-57)
  - **OQ-R10-5** absolute 12 ชม. และ refresh ไม่เรียก SB ถ้า SB ล่มจะ login ใหม่ไม่ได้แต่ session เดิมใช้ต่อได้ (R-20, R-23)
  - **OQ-R10-6** gateway ส่ง token ต่อและ backend ตรวจซ้ำใน P3 (R-29 ลดเป็นต่ำหลัง P3)
  - **เพิ่ม OQ-R10-7** (ยังเปิด): ทางเดินของ login เว็บ คือคง BFF หรือให้ browser เรียกตรง
  - ปรับ DQG ข้อ 3–8 และหลักฐาน
  - สถานะ Rev 9/Rev 10 ไม่เปลี่ยน
- 2026-11-19 arch: ปรับร่าง Rev 10 ตามงานที่เสร็จแล้วและมติผู้ใช้ "อยากให้แยกเป็นเอกเทศกันเลย" / "ปรับ ADR เลย"
  - ขั้นถอดโค้ดของ School Bot ออกจาก auth ของ SB ทำแล้วเป็น **SL-P0-03** (`f057dc07`, `done-local`, รอ Developer push + PR) แทนแผน SL-P5-REV
  - AD-59 บันทึกสถานะว่าบน `dev/golf/school-bot` ไม่มีโค้ด School Bot ใน auth ของ SB แล้ว (`release/development` ยังมีจนกว่า PR merge)
  - AD-60 ขั้นที่เหลืออยู่ P3/P5
  - §R10.3 เพิ่มแถว SL-P0-03 และสรุป P0 แล้วแก้ P5 และลำดับวิกฤต
  - R-25 เปลี่ยนเป็น "เกิดแล้ว" (Desktop login ใน dev ใช้ไม่ได้จนถึง P3+P5 ผู้ใช้ยอมรับ)
  - เพิ่ม **R-30** ห้าม promote `release/development` ขึ้น production ก่อน PR merge
  - ปรับ rollback, DQG ข้อ 5, OQ-R10-2 และหลักฐาน
  - สถานะ Rev 9/Rev 10 ไม่เปลี่ยน
- 2026-11-19 arch: ปรับร่าง Rev 10 ตามมติผู้ใช้ "ทำแบบที่เคยทำมา เพราะไม่อยากแก้อะไร gateway มากนัก"
  - เพิ่ม **AD-62**: ยกเลิก shared key `x-sb-service-key`/`ServiceSchoolBotKey`/`Next` แล้วใช้ NetworkPolicy + `x-caller` เหมือน `sb-service-*` อื่น โดยแทน AD-10 และ §3.8 ทั้งตาราง
  - **ถอน AD-61** เหลือไว้เฉพาะ AC-R10-3 สำหรับกรณีไม่มี public key ของ `SchoolBotIdp`
  - **ถอนข้อยกเว้นชั่วคราว (2) ของ AD-59** ("ยึด ก ชั่วคราว") ทำให้ AD-59 เหลือข้อยกเว้นเดียวคือถอดโค้ดของ School Bot เอง
  - SL-P0-02 หยุดแล้ว งานอยู่ใน stash และ P0 เหลือ SL-P0-01
  - ปรับ R-21, R-25, OQ-R10-2, rollback และ DQG ข้อ 2, 5, 6, 7
  - เพิ่ม R-27 (CNI ยังไม่ยืนยัน), R-28 (overlay dev กว้างกว่า base), R-29 (backend เชื่อ identity headers) โดยมาตรการเป็นงานตรวจ
  - เพิ่ม OQ-R10-6 (backend ตรวจ token ซ้ำ) และหลักฐาน deploy
  - หมายเหตุในตารางรวม, P-7, §5 P0, §9
  - sync เอกสาร Bridge/history และใส่สถานะในใบงาน P0/P1
  - สถานะ Rev 9/Rev 10 ไม่เปลี่ยน
- 2026-11-19 arch: ปรับร่าง Rev 10 ตามมติผู้ใช้ "ยึด ก ชั่วคราว" (ถูกแทนด้วยรายการด้านบนในวันเดียวกัน) — เพิ่มข้อยกเว้นชั่วคราว (2) ของ AD-59: SL-P0-02 คงการแนบ `x-sb-service-key` ใน `DeviceEntitlementVerifier.cs` ผ่าน `SchoolBotServiceKey.cs` และห้าม throw ทุกกรณี (key ใช้ไม่ได้ให้คืน `false` โดยไม่เรียก backend) โดยไม่แตะ `AuthService` แล้วถอดพร้อม SL-P5-REV · แก้ §R10.0 ข้อ 6, AD-59, แถว §3.8 "ส่ง" ใน §R10.2, แถว SL-P0-02 ใน §R10.3 (เพิ่ม acceptance (จ)), R-25, DQG ข้อ 2 และ OQ-R10-2 (ตัดเรื่องยอมรับให้ Desktop ใช้ไม่ได้ช่วงรอยต่อ) · เอกสาร Bridge §3.8/§3.12 ยังเขียนตามร่างก่อนหน้า เพราะไฟล์นั้นถูกปักหมุดในรัน BAAN จึงยังไม่ได้แก้ ให้ถือ §R10 ของหน้านี้เป็นหลักจนกว่าจะ sync · สถานะ Rev 9/Rev 10 ไม่เปลี่ยน
- 2026-11-19 arch: **ร่าง Rev 10 (Proposed)** ตามมติผู้ใช้ "ทุกอย่างทำใน school-bot เลย" โดยเพิ่ม §R10 (ข้อเท็จจริงจากโค้ด, AD-54..AD-61, มติ Rev 9 ที่เปลี่ยน, ผลต่อ P0–P6/ใบงาน, R-19..R-26, rollback, DQG, OQ-R10-1..5, หลักฐาน) · เพิ่ม §3.9–3.13 ในเอกสาร Bridge และ §4.8 ในเอกสารแบบข้อมูล · บันทึกหมายเหตุ Rev 10 ในตารางรวมและ §9 · Rev 9 ยัง Accepted ไม่เปลี่ยนสถานะ
- 2026-11-19 จัดเอกสาร Rev 9 เป็นหน้าสรุปและเอกสารประกอบ เก็บข้อความการตัดสินใจและ [changelog เดิม](./adr-bridge-tenant-001-history.md) ไว้
