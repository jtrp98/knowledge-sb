# ADR-bridge-tenant-001 — ประวัติและหลักฐานประกอบ

> เอกสารส่วนหนึ่งของ [ADR-bridge-tenant-001 Rev 9](./adr-bridge-tenant-001.md) ที่ผู้ใช้อนุมัติเมื่อ 2026-11-19

### Decisions รายข้อตามลำดับเวลา (ประวัติ)

> source: คำตอบผู้ใช้ส่งต่อโดยนายช่าง 2026-11-18 ถึง 2026-11-19 (สรุปจากคำพูดจริง) · คำพูดที่ยกมา: Bridge "ระบบใดๆ ก็ตามแต่ จะทำฟังก์ชั่น ตัวแปรเดียว และให้ port ไปลง db นั้นๆ เอง", องค์กร "สร้างหน้าผูกให้หน่อย และสร้าง SchoolBotOrganization จัดการที่นั้น มีระบบผูก", ข้อมูลเดิม "มันยังไม่ได้เริ่มใช้ school-bot เลย เพราะงั้น SchoolBotDB เคลียร์ได้ไม่มีปัญหา"

| # | การตัดสินใจ | กระทบส่วน |
|---|---|---|
| AD-1 | Bridge = **canonical model + port/adapter ใน backend** ไม่ใช่ MCP/JSON protocol | §3 |
| AD-2 (OQ-21) | ชื่อ entity องค์กร = **`SchoolBotOrganization`** (คอลัมน์ `OrgId`) | ทั้งเอกสาร |
| AD-3 (OQ-22) | ผู้ใช้ standalone: **ตารางเดียว + enum `Kind`** + **ตาราง credential แยก** + **ตาราง role** | §4.1 |
| AD-4 | **backend ออก token** ของ standalone, **gateway เป็นผู้ตรวจ** · **SUPERSEDED (ขยาย) → AD-56** (Rev 10 Accepted 2026-11-19) | §3.7 |
| AD-5 (OQ-19) | **หน้า login กลางหน้าเดียว เลือกองค์กรก่อน**: ผูก SB → login SchoolBright เหมือนเดิม; ไม่ผูก → บัญชี SchoolBot · **username unique ต่อองค์กร** · **SUPERSEDED บางส่วน → AD-54/AD-55** (คงการเลือกองค์กรก่อนและ username unique, Rev 10 Accepted 2026-11-19) | §3.7 |
| AD-6 (OQ-7) | **บังคับมีเทอม** ระบบสร้างเทอมเริ่มต้นให้ | §4.3 |
| AD-7 (OQ-24) | **ไม่สร้างองค์กรอัตโนมัติ**: หน้า TAdmin สร้าง/จัดการ `SchoolBotOrganization` และผูก/เลิกผูกโรงเรียน SB | §4.2 |
| AD-8 | principal string และ hash **อิง `OrgId`** | §4.5 |
| AD-9 (OQ-23) | ข้อมูลนักเรียนเท่ากันทั้ง 2 โหมด: รหัส, ชื่อ, นามสกุล + **เลขที่ (nullable)** | §3.4 |
| ~~AD-10~~ | ~~**ไม่ใช้ mTLS**: shared key จาก env (`ServiceSchoolBotKey`) ระหว่าง gateway กับ backend~~ · **SUPERSEDED → AD-62** (ยังไม่ใช้ mTLS แต่ไม่มี shared key, Rev 10 Accepted 2026-11-19) | §3.8 |
| ~~AD-11~~ | ~~แยก role ของ TAdmin ในเฟสแรก~~ — **ถูกแทนด้วย AD-25** | §4.6 |
| AD-12 (OQ-13) | standalone ทำได้ทุกอย่าง **รวม export คะแนน**; ขาดแค่ **ผูกวิชา** และ **ส่งเกรด/คะแนนเข้า SchoolBright** | §3.2 |
| AD-13 (OQ-25) | **admin ขององค์กร** รีเซ็ตรหัสผ่านผู้ใช้ในองค์กร | §3.7 |
| AD-14 (OQ-29) | กฎรายองค์กรเฟสแรก: **จำนวนบัญชีสูงสุด + สิทธิ์รายบัญชี**; กฎ username/password ยังไม่ทำ | §4.2 |
| **AD-15** | **School Bot ยังไม่เริ่มใช้งานจริง SchoolBotDB เคลียร์ได้** → ไม่มีข้อมูลเดิมที่ต้องรักษา ออกแบบ schema ใหม่ผูก `OrgId` ตั้งแต่ต้น (ตัดแผน expand/contract, adoption, rewrite/rehash ทั้งหมด) | §4.4, §5 |
| ~~AD-16~~ (OQ-B6) | ~~role TAdmin = content_author / content_approver / org_admin~~ — **ถูกแทนด้วย AD-25** | §4.6 |
| AD-17 (OQ-B3) | **TAdmin** (ทุกคน ตาม AD-25) **สร้าง admin คนแรกขององค์กร** และ **รีเซ็ตรหัสให้ admin องค์กร** | §3.7, §4.6 |
| AD-18 | องค์กรที่สร้างใหม่ **เริ่มแบบปิด** เปิดได้เมื่อมี **license active**; **ไม่ลบ** ใช้การปิดใช้งานแทน | §4.2 |
| AD-19 (OQ-B2) | **เลิกผูก SB → องค์กรถูกปิดใช้งาน** จนกว่าจะผูกใหม่ ข้อมูลยังอยู่ | §4.2 |
| AD-20 (OQ-B5, OQ-30 บางส่วน) | **โควตาบัญชีนับรวมทั้งองค์กร** (ไม่แยกครู/นักเรียน) และ **ใช้เฉพาะ standalone** | §4.2 |
| **AD-21** (OQ-B11) | **คงแนว PK-only** ตามมติเดิม 2026-10-26: **ไม่มี FK** ให้ `OrgId` — ตรวจในโค้ด (~~+ index บน `OrgId`~~ ตัดโดย AD-53) | §4.4 |
| **AD-22** (OQ-B9) | license หมดอายุ/ถูกยกเลิก: **องค์กรยังเปิดค้าง** แต่ทุกคำสั่งได้ `LICENSE_REQUIRED`; ต่อ license แล้ว **ใช้ต่อได้ทันที** | §4.2 |
| **AD-23** (OQ-B10) | ผูกใหม่กับโรงเรียน SB **คนละโรงได้ถ้าองค์กรยังไม่เคยใช้งาน** (เช่น ผูกผิด); **ถ้าเคยใช้งานแล้ว ต้องผูกโรงเรียนเดิมเท่านั้น** — นิยามตาม AD-26 | §4.2 |
| **AD-24** (OQ-B12) | **หลักสูตรกลางล้างทิ้งได้ ไม่ต้อง seed กลับ**; **ผู้ใช้จะล้าง DB เอง** และขอให้ arch เขียน SQL ให้ | §4.4 |
| **AD-25** | **ยกเลิกการแยก role ของ TAdmin**: ทุก username ใน TAdmin ทำได้ทุกอย่างเหมือนปัจจุบัน → ไม่มีตาราง `SchoolBotAdminRole`, ไม่ seed TAdmin | §4.6 |
| **AD-26** | "องค์กรเคยใช้งานแล้ว" = **มีข้อมูลการเรียนในองค์กรแล้ว** (attempt, คะแนน, project, CourseRun หรือการมอบหมาย) | §4.2 |
| **AD-27** (OQ-29 ส่วนสิทธิ์) | "สิทธิ์รายบัญชี" = **กำหนด role ให้บัญชีในองค์กร** (admin องค์กร / ครู / นักเรียน) **แต่ละ role มีสิทธิ์คงที่** ไม่มีการเปิด/ปิดรายฟีเจอร์ | §4.1 |
| **AD-28** (OQ-B13) | **ไม่มี UNIQUE เลย** คง PK-only ทั้งหมด → กฎไม่ซ้ำบังคับในโค้ดด้วย lock (ล็อกแถวองค์กรหรือ advisory lock ตอนสร้าง username/ออก token); R-14 เป็น risk ที่ยอมรับ | §4.1, §6 |
| **AD-29** (OQ-B15, OQ-46) | "เคยใช้งาน" **นับแบบกว้าง**: รวม `LessonMissionAccessEvent`, `LearnerLevel`, `RetakeGrant` และ **นับข้อมูลที่ยกเลิก/ลบไปแล้วด้วย** (soft delete ที่ยังอยู่ในตาราง) | §4.2 |
| **AD-30** (OQ-B14) | **บัญชีบุคลากรมีหลาย role ได้** (`teacher` + `org_admin`); **นักเรียนมีแค่ `student`** | §4.1 |
| **AD-31** (OQ-32) | **ครูแก้ Level ของนักเรียนด้วยมือได้ทั้ง 2 โหมด**; โหมด SB ค่าเริ่มต้นมาจากระดับชั้น ครู override ได้ | §4.3 |
| **AD-32** (OQ-B4) | **รหัสผ่านขั้นต่ำ 6 ตัว** คู่กับ **การล็อกเมื่อใส่ผิดหลายครั้ง** (arch เสนอ algorithm hash) | §3.7 |
| **AD-33** (OQ-B8) | เทอมเริ่มต้น = **ปีการศึกษาไทย 2 เทอม** เช่น `2569-1` (พ.ค.–ต.ค.) และ `2569-2` (พ.ย.–มี.ค.) **รูปแบบเดียวกับ SB**; admin แก้ได้ | §4.3 |
| **AD-34** (OQ-33) | map ระดับชั้นจาก **Master code ของ SchoolBright** (ผู้ใช้: "มันมี Master code อยู่ของ school bright") → ออกแบบให้ `SchoolBotLevel.MasterCode` = `TSubLevel.MasterCode` และตัดตาราง `SchoolBotLevelMapping` (รายละเอียดการออกแบบเป็นข้อเสนอของ arch) | §3.4, §4.3 |
| **AD-35** (OQ-30) | โควตา **นับเฉพาะบัญชีที่เปิดอยู่**; ลดโควตาต่ำกว่าจำนวนที่มี → **บัญชีเดิมใช้ต่อได้ แต่สร้างเพิ่มไม่ได้** | §4.2 |
| **AD-36** (OQ-9, OQ-11, ส่วนของ OQ-12) | หน่วยมอบหมาย = **"หลักสูตร"** หรือ **"บทเรียน" ภายในหลักสูตร** (ด่านตามบทเรียน **ไม่มอบรายด่าน**); มอบทั้งรายกลุ่มและรายคน → นักเรียนเห็น **รวมกัน (union)**; นักเรียน **เห็นเฉพาะบทเรียนที่ถูกมอบหมาย** บทเรียนที่ไม่ได้มอบหมายไม่แสดง | §4.3.1 |
| **AD-37** (OQ-B7) | export คะแนนเป็น **Excel (.xlsx)** | §3.3 |
| **AD-38** (OQ-49) | โหมด SB: Level ที่ครูแก้ **ใช้แค่ในเทอมนั้น** (ผูก `TermKey`); เทอม/ปีใหม่กลับไปใช้ค่าจากระดับชั้น SB ครูแก้ใหม่ได้ | §4.3 |
| **AD-39** (OQ-B16) | เฟสแรกรองรับ **แค่ ป.1–6 (master code 211–216)**; ระดับชั้นอื่นไม่มี Level อัตโนมัติ ครูกำหนดเองด้วยมือ ขยายภายหลัง (ค่าจริงยังต้องยืนยันจาก DB — TODO-11) | §4.3 |
| **AD-40** (OQ-B17) | วันเทอมเริ่มต้น: **เทอม 1 = 16 พ.ค.–31 ต.ค.**, **เทอม 2 = 1 พ.ย.–31 มี.ค.** | §4.3 |
| **AD-41** | ยืนยันล็อก **ผิด 5 ครั้ง ล็อก 15 นาที** (ตรง AD-32) และ **admin องค์กรปลดล็อกได้ทันที** | §3.7 |
| **AD-42** (OQ-B18) | **คง `AccessEvent`** (เปิด/ปิดรายด่าน) เป็นชั้นที่สองภายในบทเรียนที่มอบหมาย | §4.3.1 |
| **AD-43** (OQ-51) | Level ใช้ **ช่วยครูเลือก** (แนะนำหลักสูตรตาม Level, กรอง/จัดกลุ่มนักเรียน) และ **ในรายงาน** — **ไม่มอบหมายอัตโนมัติ** | §4.3 |
| **AD-44** (OQ-39) | ระบบ **สร้างปีการศึกษาถัดไปล่วงหน้าอัตโนมัติ**; ช่วง **1 เม.ย.–15 พ.ค.** ถือ **เทอมล่าสุดเป็นเทอมปัจจุบัน** นักเรียนยังเข้าได้ | §4.3 |
| **AD-45** (OQ-28) | **ไม่บังคับเปลี่ยนรหัส** หลังรีเซ็ต | §3.7 |
| **AD-46** (OQ-31) | `StudentCode` **ไม่ซ้ำในองค์กร** (ตรวจในโค้ด ไม่มี UNIQUE) และ **ใช้เป็น username เริ่มต้น**; admin เปลี่ยน username ได้ | §4.1 |
| **AD-47** (OQ-29) | จำนวนบัญชีสูงสุด **บังคับกรอกตอนสร้างองค์กร standalone** ไม่มีค่าเริ่มต้น **ไม่ผูกกับ license** | §4.2 |
| **AD-48** (OQ-16) | **โดเมน แบรนด์ และ Desktop build เดียวกัน** ทั้ง 2 โหมด | §3.7 |
| **AD-49** (OQ-12) | ยกเลิกการมอบหมายหลังเริ่มทำ: **ซ่อนจากนักเรียน** แต่ **เก็บผลในรายงานครูและ export**; **มอบหมายกลับแล้วทำต่อได้** | §4.3.1 |
| **AD-50** (OQ-35) | องค์กร standalone ที่ **เคยใช้งานแล้ว ห้ามผูก SB** ในเฟสแรก | §4.2 |
| **AD-51** (OQ-47) | **ห้ามเปลี่ยนประเภทบัญชี** staff↔student (สร้างบัญชีใหม่); **ห้ามถอน `org_admin` จาก admin คนสุดท้าย**ขององค์กร (TAdmin แก้ได้เสมอ) | §4.1 |
| **AD-52** (AC-5.5) | หลักสูตรถูก retire หลังมอบหมาย: นักเรียน **ทำต่อได้จนจบเทอมด้วย revision สุดท้าย** แต่ **มอบหมายใหม่ไม่ได้** | §4.3.1 |
| **AD-53** | ผู้ใช้สั่ง "sql ไม่เอา index only pk": SchoolBotDB เป็น **PK-only — ไม่มี FK / UNIQUE / index อื่นนอกจาก PRIMARY KEY**; การเพิ่ม index ภายหลังต้องวัดผลก่อนและ **ให้ผู้ใช้อนุมัติ** | §4.4, §6 R-18 |

#### มติของ Rev 10 (Accepted 2026-11-19 — ผู้ใช้อนุมัติในแชท "อนุมัติ Rev 10")

> source: มติผู้ใช้ในแชท 2026-11-19 ส่งต่อโดยนายช่าง: "ทุกอย่างทำใน school-bot เลย แยกออกจาก SchoolBright จะได้ตรวจคน login ด้วย ไม่ยุ่งกับ SchoolBright เลย" และ "อย่าทับกับของเดิม ไม่อยากฟังใครโวยวายทีหลัง" พร้อมแนวทาง 7 ข้อที่ตกลงแล้ว รายละเอียดอยู่ที่ [§R10 ของหน้าหลัก](./adr-bridge-tenant-001.md)

| # | การตัดสินใจ (เสนอ) | แทน/แก้ | กระทบส่วน |
|---|---|---|---|
| AD-54 | **School Bot เป็นผู้ออก token/session เดียว** ของทุกองค์กรและทุกช่องทาง (web/desktop/admin) · ปรับ 2026-11-19 (OQ-R10-1): บัญชี SB ตรวจรหัสที่ SB ตรงจาก client ส่วน standalone ใช้ `auth/login` และผูก SB ใช้ `auth/exchange` | แทน AD-5 ส่วน flow | §3.9 |
| AD-55 | องค์กรผูก SB: ~~backend เรียก login เดิมของ SB แบบ client เพื่อตรวจรหัส + ส่งต่อ 2FA~~ **ปรับ 2026-11-19 (OQ-R10-1 "FE แยกทาง + แลก token")**: FE login ที่ SB ตรง (IP/ล็อก/2FA ของ SB ทำงานตามปกติ) แล้วแลก token ของ SB ที่ `auth/exchange` · backend ตรวจ token แบบ client โดยไม่แก้ SB (วิธีอยู่ใน SL-P3-SURVEY) · `SchoolBrightId` ต้องตรง `orgId` · ใช้ครั้งเดียว · ปฏิเสธ token ที่หมดอายุ · ทิ้ง token ทันที · รหัสผ่านของ SB ไม่ผ่าน School Bot | ไม่แก้ D4/AD-3 | §3.9–3.11 |
| AD-56 | School Bot **ออก token ES256 ของตัวเองทั้งสองโหมด** + session ของตัวเอง | ขยาย AD-4 | §3.9, §4.8 |
| AD-57 | **audit การ login ทุกครั้งที่ผ่าน School Bot** (`SchoolBotLoginEvent`: login ของ standalone, exchange, refresh, logout) **เก็บ 180 วัน** (OQ-R10-4 ปิด 2026-11-19 ยังผูก OQ-10) | ใหม่ | §4.8 |
| AD-58 | `/api/service-school-bot/**` ใช้ **`SchoolBotIdp` อย่างเดียว** โดยใช้ `x-org-id` จาก claim และไม่ใช้ `x-school-id`/JWT ของ SB · **ไม่มีข้อยกเว้น `admin/*`** (OQ-R10-3 ปิด: TAdmin exchange ใน P3) · **gateway ส่ง token ต่อและ backend ตรวจซ้ำ** (OQ-R10-6 ปิด) | แทน §3.7 bullet SB-linked | §3.9 |
| AD-59 | **กติกาถาวร "ห้ามแตะ auth ของ SchoolBright"** เป็น acceptance ทุกใบงาน ข้อยกเว้นเดียวคือถอดโค้ดของ School Bot เอง (`baeb3693`, `2910b33c`) | ใหม่ | §R10.1, §3.13 |
| AD-60 | **ย้ายการตรวจ entitlement ของ Desktop** เข้า login ของ School Bot แล้วถอดออกจาก `AuthService` ~~ในใบงานแยก SL-P5-REV~~ — **ปรับ 2026-11-19 ("อยากให้แยกเป็นเอกเทศกันเลย")**: ถอดก่อนแล้วเป็น SL-P0-03 (`f057dc07`, `done-local`, รอ push + PR) ส่วนที่เหลือคือ P3/P5 | ใหม่ | §3.12 |
| ~~AD-61~~ | ~~gateway start ได้เสมอแม้ไม่มี key แต่ fail closed เฉพาะ route School Bot ด้วย 503~~ — **ถอน** เพราะไม่มี service key แล้ว (AD-62) ส่วนกรณีไม่มี public key ของ `SchoolBotIdp` เหลือเป็น AC-R10-3 | - | §3.13 |
| AD-62 | **ยกเลิก shared key gateway↔backend** (`x-sb-service-key`, `ServiceSchoolBotKey`/`Next`) แล้วใช้ NetworkPolicy (ingress 8080 รับเฉพาะ pod gateway) + `x-caller` เดิมเหมือน `sb-service-*` อื่น — มติผู้ใช้ 2026-11-19 "ทำแบบที่เคยทำมา เพราะไม่อยากแก้อะไร gateway มากนัก" | **แทน AD-10** | §3.8 (ฉบับ Rev 10), R-27..R-29 |

**หมายเหตุแก้ข้อมูล (Rev 10)**
- จุดเรียก `DeviceEntitlementVerifier` ที่ `AuthService.cs:202` อยู่ในเส้น `POST /api/auth/login` (mobile/Desktop) ✔ ไม่ใช่ `/api/auth/web/login`
- จาก git log ที่ subagent ตรวจ (ยังไม่ตรวจซ้ำ) จุดนี้ถูกเพิ่มโดย `baeb3693` (2026-11-11) ส่วน `2910b33c` (2026-11-12) เปลี่ยนเป็น `VerifyAsync` ผ่าน gRPC ของ School Bot
- ข้อ 8 ของ §1 ด้านล่าง ("ไม่มี shared key gateway→service") **ยังเป็นจริงและจะคงไว้** ตาม AD-62 งาน SL-P0-02 ที่เคยเพิ่ม `SchoolBotServiceKey.cs` ถูกหยุด และย้ายไปเก็บใน git stash แล้ว (ตามที่ coordinator แจ้ง)
- **SL-P0-03 (2026-11-19, coordinator ตรวจ)**:
  - gateway `dev/golf/school-bot` commit `f057dc07` คืน 4 ไฟล์ auth เป็นแบบ `baeb3693^` และลบ verifier 3 ไฟล์ (คง RPC/client ใน School Bot slice)
  - `baeb3693`/`2910b33c` อยู่ใน `origin/release/development` แต่ไม่อยู่ใน `release/production` ส่วน `f057dc07` รอ Developer push + PR
  - บน branch นี้ไม่มีโค้ดของ School Bot ใน auth ของ SB แล้ว (AD-59)
  - Desktop login ใน dev ใช้ไม่ได้จนถึง P3+P5 (ผู้ใช้ยอมรับ)
- ระหว่างทางมีมติ "ยึด ก ชั่วคราว" (ให้คงการแนบ key ใน `DeviceEntitlementVerifier` แบบไม่ throw เป็นข้อยกเว้นชั่วคราวของ AD-59) แต่ถูกถอนในวันเดียวกันพร้อม AD-62 ดังนั้น AD-59 จึงมีข้อยกเว้นเดียวคือถอดโค้ดของ School Bot เอง

## 0. ความหมายของ Bridge (คำแก้จากผู้ใช้)

> "ไม่ได้บอกว่าให้ทำ MCP นะ ... ระบบใดๆ ก็ตามแต่ จะทำฟังก์ชั่น ตัวแปรเดียว และให้ port ไปลง db นั้นๆ เอง เช่น User Student Name: standalone ใช้ SchoolBot.Name สมมุติ, schoolbright ใช้ TUser.sStudentName เราก็จะส่งผ่านกลางคือ StudentName แล้วก็ map ไปยังส่วนต่างๆ เหมือนสะพาน ... ทุกระบบเลยนะ เก็บคะแนน บลาๆ แต่แค่ ส่งออกไม่ได้"

- Bridge = canonical domain model + port + adapter ใน process: ฟีเจอร์ใช้ field กลาง adapter ของแต่ละแหล่ง map ไปคอลัมน์จริงทั้งอ่านและเขียน
- ครอบทุกระบบ (เก็บคะแนน, CourseRun, Lesson Missions, การมอบหมาย, project ฯลฯ)
- ข้อยกเว้น (AD-12): ผูกวิชาและส่งเกรดเข้า SchoolBright มีเฉพาะองค์กรที่ผูก SB; export คะแนนเป็นไฟล์ใช้ได้ทั้ง 2 โหมด

## 1. บริบท (as-built)

1. tenant ปัจจุบันคือ `SchoolId` ของ SchoolBright: **34 entity ในโค้ดมี `SchoolId`** (23 `int`, 11 `int?` NULL = เนื้อหากลาง); baseline ใน knowledge [schoolbot_db.sql](../db/schoolbot_db.sql) Rev7 มี **32 ตาราง PRIMARY KEY อย่างเดียว** (ผู้ใช้สั่งถอน UNIQUE/FK/CHECK 2026-10-26 ✔ บรรทัด 2,8) → โค้ดกับ baseline ต่างกัน 2 ตาราง (ต้องกระทบยอดตอนทำ baseline ใหม่); schema ในโค้ดเป็น scaffold ไม่มี EF migration มีแค่ `INF/Migrations/002_lesson_import_source.sql`
2. DB เดียวทุกโรงเรียน แยก tenant ด้วย `Where(SchoolId == ...)` เขียนมือ ไม่มี global query filter
3. backend ไม่ตรวจ JWT เชื่อ header จาก gateway ✔ `API/GrpcServices/GatewayIdentity.cs:8-15,24-40`; peer เชื่อ `x-caller: api-gateway` อย่างเดียว ✔ `API/ConfiguredGatewayPeerVerifier.cs:8`
4. `GatewayPrincipalResolver` ✔ `API/GrpcServices/GatewayPrincipalResolver.cs:76-115`: TAdmin ได้ทุก role (79-81) → `Tcompanies` active (83) → desktop entitlement + Tusers/Temployees (85-100) → web employee + license (103-114); principal ฝัง `SchoolId` (98, 112)
5. entitlement Desktop: ES256 JWS claim `school_id` ✔ ตรวจที่ `GatewayPrincipalResolver.cs:138,150,157`; ออกที่ `APP/.../Licensing/LicenseDeviceService.cs:354`; lease 3 วัน (`DESK/internal/license/types.go:35`); Desktop ใช้ `school_id` จาก entitlement เป็น schoolId ตอน login gateway (`DESK/internal/license/host_token.go:27-43`) และตรวจ `PostalCode == schoolId` (`DESK/gatewaysession.go:43,70`)
6. การอ่าน SchoolBright อยู่หลัง interface อยู่แล้ว ✔ DI `INF/Extensions/InfrastructureServiceExtensions.cs:32-39,44`
7. gateway: Bearer issuer เดียว HS256 (`GW/.../JwtKeyRing.cs:40-46`); metadata School Bot จาก allowlist ✔ `GW/ApiGateway.Application/Services/Implementations/SchoolBotRequestPreparation.cs:26-42`; route ปิดใน Production (`GW/ApiGateway.API/SchoolBot/SchoolBotRegistration.cs:33-37`)
8. ไม่มี shared key gateway→service ✔ — มีแค่ค่าคงที่ `x-caller` (`GW/ApiGateway.Infrastructure/Common/Grpc/GatewayCallMetadataInterceptor.cs:25,68`, `SchoolBotRequestPreparation.cs:29`, `GW/.../DeviceEntitlementVerifier.cs:25`); `ApiKeyStore` เป็น key ขาเข้าของ partner

## Changelog
- 2026-11-19 arch: บันทึกการอนุมัติ Rev 10 (ผู้ใช้: "อนุมัติ Rev 10") · หัวตารางมติ Rev 10 เปลี่ยนเป็น Accepted · AD-4/AD-5/AD-10 ทำเครื่องหมาย SUPERSEDED (→ AD-56, AD-54/55, AD-62) · AD-61 คงสถานะถอน
- 2026-11-19 arch: บันทึกมติผู้ใช้ปิด OQ-R10-7 = (ก): login เว็บ/Admin Console ของบัญชี SB ผ่าน BFF ฝั่ง server แล้ว exchange ต่อ, ไม่แก้ config ของ gateway, token ของ SB อยู่ฝั่ง server เท่านั้น · เพิ่ม R-33 ในหน้าหลัก · ไม่มี OQ ของ Rev 10 เปิดอยู่แล้ว (เหลือ SL-P3-SURVEY/R-32) · สถานะ Rev 9/Rev 10 ไม่เปลี่ยน
- 2026-11-19 arch: บันทึกมติผู้ใช้ที่ปิด OQ-R10-1 ("FE แยกทาง + แลก token"), 3 (TAdmin ย้ายใน P3), 4 (180 วัน), 5 (absolute 12 ชม. refresh ไม่เรียก SB), 6 (backend ตรวจ token ซ้ำ) โดยแก้แถว AD-54, AD-55, AD-57, AD-58 · OQ-R10-2 ปิดตาม · เพิ่ม OQ-R10-7 (ยังเปิด) ในหน้าหลัก · สถานะ Rev 9/Rev 10 ไม่เปลี่ยน
- 2026-11-19 arch: บันทึก SL-P0-03 (`f057dc07`) ที่ถอดโค้ดของ School Bot ออกจาก auth ของ SB ก่อน P5 ตามมติ "อยากให้แยกเป็นเอกเทศกันเลย" · แก้แถว AD-60 + หมายเหตุสถานะ · สถานะ Rev 9/Rev 10 ไม่เปลี่ยน
- 2026-11-19 arch: ปรับร่าง Rev 10 ตามมติผู้ใช้ "ทำแบบที่เคยทำมา เพราะไม่อยากแก้อะไร gateway มากนัก"
  - เพิ่ม AD-62 (ยกเลิก service key ใช้ NetworkPolicy + `x-caller`, แทน AD-10)
  - ถอน AD-61
  - บันทึกมติ "ยึด ก ชั่วคราว" ที่ถูกถอนในวันเดียวกัน
  - แก้หมายเหตุข้อ 8 ของ §1
  - สถานะ Rev 9/Rev 10 ไม่เปลี่ยน
- 2026-11-19 arch: **ร่าง Rev 10 (Proposed)** ตามมติผู้ใช้ "ทุกอย่างทำใน school-bot เลย … ไม่ยุ่งกับ SchoolBright เลย" ดังนี้
  - เสนอ AD-54..AD-61: School Bot เป็นประตู login เดียว, ตรวจรหัส SB แบบ client, ใช้ token ES256 ของ School Bot ทุกโหมด, audit การ login, ใช้ `SchoolBotIdp` อย่างเดียว, ห้ามแตะ auth ของ SB, ย้าย entitlement ของ Desktop และให้ gateway start ได้แม้ไม่มี key
  - ทำตารางมติ Rev 9 ที่เปลี่ยน ได้แก่ AD-4 (ขยาย), AD-5 (แก้บางส่วน), §3.7 แผนภาพและ `x-school-id`/OrgResolver (ยกเลิก), §3.8 แถว "ส่ง"/"ตรวจ" (แก้)
  - บันทึกผลต่อ SL-P0-01 (ปรับเป็น SL-P3-BFF), SL-P0-02 (ตัด `DeviceEntitlementVerifier`, เลิก throw ตอน startup), P1-01/P1-04, P2 people, P3 (`SchoolBotAuth`), P5 (Desktop ทุกโหมด + SL-P5-REV)
  - เพิ่ม R-19..R-26, rollback, DQG, OQ-R10-1..5 และ AC-R10-1..8
  - เพิ่ม `SchoolBotLoginEvent` (ตารางที่ 46) และการปรับคอลัมน์ `SchoolBotSession` (§4.8) โดยยังไม่แก้ SQL
  - แก้ข้อมูลที่มาของจุดเรียก `DeviceEntitlementVerifier` (`baeb3693` แทน `2910b33c`)
  - Rev 9 ยัง Accepted ไม่เปลี่ยนสถานะ
- 2026-11-19 นายช่างบันทึกการอนุมัติ Rev 9 ของผู้ใช้และขอบเขต Bridge เฟสแรกตาม D56
- 2026-11-18 arch: Rev 1 สร้าง ADR draft (Proposed) จาก D1–D8 และการสำรวจโค้ด read-only
- 2026-11-18 arch: Rev 2 Bridge = canonical model + port/adapter ใน process; ตัด JSON contract/MCP และ Custom provider; ขยายเป็นทุกระบบ; ตาราง field mapping
- 2026-11-18 arch: Rev 3 บันทึก AD-1..AD-14; หน้า TAdmin ผูก/เลิกผูก + adoption; rewrite/rehash; `ServiceSchoolBotKey`; แยก role TAdmin; export ทั้ง 2 โหมด
- 2026-11-18 arch: Rev 4 บันทึก AD-15..AD-20 · **AD-15 SchoolBotDB เคลียร์ได้** → ตัด expand/contract, dual-write, legacy columns, adoption job, rewrite/rehash, reconcile, cutover gate และ risk R-5/R-6 ของ Rev 3 · เพิ่ม §4.4 baseline Rev8 (`OrgId` ทุกตาราง, เสนอแทน baseline เดิม) + ขั้นตอนเคลียร์ต่อ env + การจัดการ license/entitlement ที่ออกไปแล้ว + `DatabaseSelfCheck` · principal/hash อิง `OrgId` ตั้งแต่ต้น · role TAdmin = content_author/content_approver/org_admin (ไม่มี license_admin) · TAdmin org_admin สร้าง/รีเซ็ต admin องค์กร · state machine องค์กร (เริ่มปิด, เปิดเมื่อมี license, ไม่ลบ, เลิกผูก = ปิด) · โควตารวมทั้งองค์กรเฉพาะ standalone · phase เหลือ P0–P6 · เพิ่ม OQ-B9..B12 (B11: FK ขัดกับคำสั่ง PK-only 2026-10-26)
- 2026-11-18 arch: Rev 5 บันทึก AD-21..AD-27 · PK-only ไม่มี FK + index บน `OrgId` (AD-21) · license หมดอายุ = องค์กรเปิดค้างแต่ `LICENSE_REQUIRED` (AD-22) · ผูกโรงเรียน SB อื่นได้ถ้าไม่มีข้อมูลการเรียน + นิยามและ query `HasLearningData` (AD-23, AD-26; ตัดคอลัมน์ `FirstUsedAt`) · ไม่ seed หลักสูตรกลาง ผู้ใช้ล้าง DB เอง (AD-24) · **ยกเลิกแยก role TAdmin** — ตัด `SchoolBotAdminRole`/seed, AD-11/AD-16 ถูกแทน, R-10 เปลี่ยนเป็นความเสี่ยงอำนาจเต็มของ TAdmin (AD-25) · สิทธิ์รายบัญชี = role คงที่ org_admin/teacher/student ใน `SchoolBotUserRole`, `SchoolBotUser.Kind` = student|staff (AD-27) · `LearnerLevel`/`Assignment` ใช้ `TermKey` แทน `TermId` · กระทบยอดโค้ดกับ Rev7 แล้ว · เพิ่มสคริปต์ `build/db/reset-schoolbotdb-rev8-precheck.sql` และ `build/db/reset-schoolbotdb-rev8.sql` (46 ตาราง, ยังไม่มีใครรัน) · เพิ่ม R-14, OQ-B13..B15
- 2026-11-19 arch: Rev 6 บันทึก AD-28..AD-35 · ไม่มี UNIQUE เลย กฎไม่ซ้ำใช้ advisory lock/lock แถวองค์กร, R-14 ยอมรับ (AD-28) · "เคยใช้งาน" นับแบบกว้างรวม AccessEvent/LearnerLevel/RetakeGrant และแถวที่ลบ/ยกเลิกแล้ว (AD-29) · บุคลากรหลาย role ได้ (AD-30) · ครูแก้ Level ได้ทั้ง 2 โหมด (AD-31) · รหัสผ่าน ≥ 6 + ล็อก 5 ครั้ง/15 นาที + PBKDF2-HMAC-SHA256 600k (AD-32) · เทอมเริ่มต้นปีการศึกษาไทย 2 เทอมรูปแบบ SB (AD-33) · map Level ผ่าน `TSubLevel.MasterCode` (พบที่ `SBE/TsubLevel.cs:40`) เพิ่ม `SchoolBotLevel.MasterCode` และตัด `SchoolBotLevelMapping` (AD-34) · โควตานับเฉพาะบัญชีที่เปิด (AD-35) · SQL: เหลือ 45 ตาราง, ปิด TODO-3/5/6/7/10, เพิ่ม TODO-11 · เพิ่ม OQ-B16 (ยืนยันความหมาย master code), OQ-B17 (วันที่เทอมเริ่มต้น)
- 2026-11-19 arch: Rev 7 บันทึก AD-36..AD-41 · ออกแบบ `SchoolBotAssignment` จบ (§4.3.1): หน่วย = หลักสูตร (`LessonKey` NULL) หรือบทเรียน, อ้างด้วย `CurriculumKey`/`LessonKey` ข้าม revision, union กลุ่ม+รายคน, เห็นเฉพาะที่มอบหมาย, ยกเลิก = `Status=cancelled` · ระบุผลกระทบต่อ Lesson Missions (เลิกเห็นครบ 6 Level, AccessEvent เป็นชั้นที่สอง) + R-15 · export = .xlsx (AD-37) · override Level รายเทอม (AD-38) · เฟสแรก ป.1–6 = 211–216 (AD-39) · วันเทอมยืนยัน (AD-40) · admin องค์กรปลดล็อกได้ทันที (AD-41) · SQL: ปิด TODO-4 (ตาราง Assignment ใหม่), เหลือ TODO-11 · OQ ที่เหลือ: OQ-12 ส่วนที่เหลือ, OQ-B18 + รายการจาก spec
- 2026-11-19 arch: Rev 8 (พร้อมเสนอ Accept) บันทึก AD-42..AD-52 · เพิ่ม "Decisions — ตารางรวม" ตารางเดียวจัดตามหัวข้อ (ตารางตามลำดับเวลาเก็บเป็นประวัติ) · AccessEvent ชั้นที่สอง (AD-42) · Level ช่วยครู/รายงาน ไม่มอบหมายอัตโนมัติ (AD-43) · สร้างปีการศึกษาถัดไปอัตโนมัติ + กฎ 1 เม.ย.–15 พ.ค. (AD-44) · ไม่บังคับเปลี่ยนรหัส (AD-45) · StudentCode ไม่ซ้ำ + เป็น username เริ่มต้น (AD-46) · โควตาบังคับกรอก ไม่ผูก license (AD-47) · โดเมน/แบรนด์/Desktop เดียวกัน (AD-48) · ยกเลิกหลังเริ่มทำ = ซ่อน เก็บผล มอบกลับได้ (AD-49) · standalone ที่เคยใช้งานห้ามผูก SB (AD-50) · ห้ามเปลี่ยน Kind และห้ามถอน admin คนสุดท้าย (AD-51) · หลักสูตร retire ทำต่อได้จนจบเทอม (AD-52) · phase plan ฉบับสุดท้าย (P0–P6 + ทางขนาน) · risk เพิ่ม R-16, R-17 · §10 เปลี่ยนเป็นรายการที่เลื่อนได้ · เพิ่ม §12 ความพร้อมเสนอ Accept · SQL: `SchoolBotOrgPolicy.MaxAccounts` เป็น NOT NULL
- 2026-11-19 arch: Rev 9 ตามคำสั่งผู้ใช้ "sql ไม่เอา index only pk" · เพิ่ม AD-53 (PK-only: ไม่มี FK/UNIQUE/index อื่น, เพิ่ม index ภายหลังต้องให้ผู้ใช้อนุมัติ) · แก้ทุกจุดที่อ้าง "index บน `OrgId`" (ตารางรวม, AD-21, P-5, §4.1, §4.2 `HasLearningData` เป็น sequential scan, §4.3, §4.3.1, §4.4) · เพิ่ม R-18 performance + มาตรการวัดใน P1 · SQL: ลบ `CREATE INDEX` ทั้งหมด 63 รายการ, VERIFY เปลี่ยนเป็นตรวจ "ไม่มี index อื่นนอกจาก PK" + "ทุกตารางมี PK หนึ่งตัว", แก้หัวไฟล์
