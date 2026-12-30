---
module: admission
updated: 2026-12-29
---

# admission: Flow เดิม Flow ใหม่ และ API (ให้ dev)

ผู้ใช้สั่งให้แนบรายละเอียดระดับ SA เมื่อ 2026-12-29 · **[โค้ด]** = อ่านจากโค้ดจริง ยังไม่ได้ลองระบบ · **[เสนอ]** = ร่างให้พี่ดีนตรวจ เปลี่ยนชื่อและรูปแบบได้

โค้ดที่อ่าน: เว็บ `release/development` 2026-12-29 10:53 (15 commit ที่เพิ่มจากชุดก่อนไม่แตะหน้ารับสมัคร) · [sb-service-admission `6e8004f92`](https://github.com/Jabjai-Corporation/sb-service-admission/tree/6e8004f92) · [sb-api-gateway `7c3cc3a9b`](https://github.com/Jabjai-Corporation/sb-api-gateway/tree/7c3cc3a9b)

## 1. Flow เดิม [โค้ด]
1. เปิดลิงก์ของโรงเรียน `/apply/{slug}` (1 ลิงก์ต่อโรงเรียนและปีรับสมัคร)
2. กรอกเลขบัตรและวันเกิด ระบบออก token `applicant:apply` อายุ 30 นาที ต่ออายุได้ เก็บใน cookie ที่ JavaScript อ่านไม่ได้ ([AdmissionApplicantAuthentication.cs](https://github.com/Jabjai-Corporation/sb-api-gateway/blob/7c3cc3a9b/src/ApiGateway.API/Controllers/Admission/Public/AdmissionApplicantAuthentication.cs))
3. แผนการเรียน → ข้อมูลหมวด 1–8 → เอกสาร → ตรวจทาน บันทึกลงร่างฝั่ง server อายุ 24 ชม. ([PublicFormRules.cs:87](https://github.com/Jabjai-Corporation/sb-service-admission/blob/6e8004f92/src/ServiceAdmission.Application/Services/Implementations/PublicFormRules.cs#L87))
4. ส่งใบสมัคร ได้ token `applicant:view` 15 นาทีสำหรับหน้าพิมพ์
5. ดูผลภายหลังด้วยเลขบัตรและวันเกิด · แก้เอกสารผ่านลิงก์ในอีเมล `/apply/fix` อายุ 14 วัน

ข้อจำกัด: ไม่มีบัญชี ไม่มี OTP · กรอกเลขบัตรเดิมซ้ำ = ทิ้งร่างเดิม ([PublicApplicationService.cs:154](https://github.com/Jabjai-Corporation/sb-service-admission/blob/6e8004f92/src/ServiceAdmission.Application/Services/Implementations/PublicApplicationService.cs#L154))

## 2. Flow ใหม่
1. **[ผู้ใช้]** สร้างบัญชีครั้งเดียว ใช้ได้ทั้ง 11 โรงเรียน: อีเมล + รหัสผ่าน → OTP ทางอีเมล
2. หน้าแรกบัญชี: ใบสมัครของทุกโรงเรียน และโรงเรียนที่เปิดรับ
3. เลือกโรงเรียน → หน้าระเบียบการเดิม (`intro-step`) → **[ผู้ใช้]** กด "กรอกใบสมัคร" → **[ผู้ใช้]** ยืนยันตัวตนใหม่ทุกครั้ง → **[เสนอ รอยืนยัน OQ13]** OTP ทางอีเมล แล้วเลขบัตรและวันเกิดเด็ก
4. ฟอร์มเดิม ขั้น 3–4 · ร่างผูกกับบัญชี เปิดเครื่องอื่นก็กรอกต่อได้
5. กลับมาดูสถานะ ส่งเอกสารเพิ่ม และพิมพ์จากหน้าแรกบัญชี

| เรื่อง | เดิม | ใหม่ |
|---|---|---|
| เข้าระบบ | เลขบัตร + วันเกิด | บัญชีอีเมล + รหัสผ่าน |
| ร่าง | 24 ชม. เบราว์เซอร์เดิม | ผูกบัญชี อายุตาม OQ19 |
| หลายโรงเรียน | แยกลิงก์ ไม่เห็นรวมกัน | บัญชีเดียวเห็นทุกโรงเรียน |
| ดูสถานะ | กรอกเลขบัตรทุกครั้ง | เห็นในหน้าแรกบัญชี |
| ส่งเอกสารเพิ่ม | ลิงก์ในอีเมล | ในบัญชี และลิงก์เดิมยังใช้ได้ |

## 3. API เดิมที่ใช้ต่อ [โค้ด]
เว็บเรียก BFF `/api/admission-public/*` แล้วไป gateway `admission/public/*`

| ใช้ทำ | Gateway | gRPC (Applicant.proto) |
|---|---|---|
| โหลดฟอร์ม | `GET {slug}/form` | GetPublicForm |
| ที่อยู่ | `GET {slug}/addresses` | GetPublicAddressOptions |
| เริ่มสมัคร | `POST {slug}/applications` | StartApplication |
| อ่าน/บันทึกร่าง | `GET` `PUT applications/draft` | GetApplicationDraft, SaveApplicationDraft |
| แนบ/ลบไฟล์ (≤ 2 MB) | `POST applications/draft/files` · `DELETE …/{vfiId}` | UploadApplicationDraftFile, DeleteApplicationDraftFile |
| ส่งใบสมัคร | `POST applications/draft/submit` | SubmitApplication |
| ข้อมูลหน้าพิมพ์ | `GET applications/current` · `GET {slug}/print-template` | GetPublicApplication, GetActivePrintTemplate |
| ส่งเอกสารเพิ่ม | `POST corrections/verify` · `GET` `PUT corrections/current` | VerifyCorrectionAccess, GetCorrectionForm, SubmitCorrection |
| เจ้าหน้าที่ขอเอกสาร | `POST admission/applicants/{id}/correction-requests` | CreateCorrectionRequest |
| ย้ายเข้าห้อง | - | MoveToClassroom |

## 4. API ใหม่ [เสนอ]

| ใช้ทำ | Path | รับ → คืน |
|---|---|---|
| สมัครบัญชี | `POST admission/account/register` | email, password → challengeToken, อีเมลปิดบางส่วน, resendAfterSeconds |
| ยืนยัน OTP | `POST admission/account/otp/verify` | challengeToken, code → session |
| ส่ง OTP ซ้ำ | `POST admission/account/otp/resend` | challengeToken → resendAfterSeconds |
| เข้า/ออกระบบ | `POST admission/account/login` · `logout` | email, password → session |
| ลืมรหัสผ่าน | `POST admission/account/password/start` · `verify` · `reset` | ลำดับเดียวกับของบุคลากร |
| ใบสมัครของฉัน | `GET admission/account/applications` | รายการทุกโรงเรียน: โรงเรียน, ปี, ชั้น, สถานะ, ขอเอกสารอะไร |
| โรงเรียนที่เปิดรับ | `GET admission/account/schools` | โรงเรียนในกลุ่มพัทยา, slug, วันเปิด-ปิด |
| ยืนยันก่อนสมัคร | `POST admission/account/schools/{slug}/verify/start` · `verify` | code → สิทธิ์เริ่มสมัครโรงเรียนนั้น |
| เปลี่ยนสถานะ | `PUT admission/applicants/status` | ids, status, reason, version → ผลรายคน |
| ประวัติสถานะ | `GET admission/applicants/{id}/status-history` | จาก, เป็น, ใคร, เมื่อไร, เหตุผล |
| มอบตัว/ยกเลิก | `POST` `DELETE admission/applicants/{id}/enrolment` | วันที่, หมายเหตุ / เหตุผล |
| ผู้รับแจ้งเตือน | `GET` `PUT admission/notification-recipients` | รายชื่อบุคลากร |
| สถิติ | `GET admission/reports/summary` | ปี, รอบ, ชั้น → ยอดแต่ละกลุ่ม |

API เดิมที่ต้องแก้: `StartApplication` รับบัญชีด้วยและไม่ทิ้งร่างของบัญชีเดียวกัน · form-settings รับระดับชั้นและค่าซ่อนช่อง · intakes เพิ่มชื่อรอบและวันประกาศ

## 5. ของเดิมที่ยืมแบบได้ [โค้ด]
- OTP ของบุคลากร: 6 หลัก อายุ 5 นาที ส่งซ้ำได้หลัง 60 วินาที ส่งได้ 3 ครั้งและผิดได้ 5 ครั้งต่อรอบ ([WebTwoFactor.cs:39](https://github.com/Jabjai-Corporation/sb-api-gateway/blob/7c3cc3a9b/src/ApiGateway.Application/Auth/WebTwoFactor.cs#L39)) · ค่าบน server จริงอาจตั้งต่างไป
- ลืมรหัสผ่าน: `password/start` → `resend` → `verify` → `reset` token ตั้งรหัสใหม่ 10 นาที และไม่บอกว่ามีบัญชีหรือไม่ ([WebAccountRecoveryService.cs](https://github.com/Jabjai-Corporation/sb-api-gateway/blob/7c3cc3a9b/src/ApiGateway.Infrastructure/Authentication/WebAccountRecoveryService.cs)) · ใช้กฎรหัสผ่านตามไม่ได้ทันที เพราะของบุคลากรบังคับตัวเลขล้วน 8–20 หลัก (OQ4)
- ส่งอีเมล: `MessagingService.SendEmail` ของ sb-service-notification ใส่ `purpose` ใหม่สำหรับรับสมัคร
- หน้าจอ: `OtpStep`, `OtpInput` และ `login/help/forgot-password`

## 6. ข้อมูลที่ต้องเก็บเพิ่ม [เสนอ]

| ข้อมูล | ช่องหลัก |
|---|---|
| บัญชีผู้สมัคร (ส่วนกลาง ไม่ผูกโรงเรียน) | อีเมล (ไม่ซ้ำ), รหัสผ่านแบบ hash, วันยืนยันอีเมล, จำนวนครั้งที่ผิด, ล็อกถึง |
| ร่างและใบสมัคร | รหัสบัญชี, รหัสรอบ |
| สถานะใบสมัคร | ค่าปัจจุบัน และตารางประวัติ (จาก, เป็น, ใคร, เมื่อไร, เหตุผล) |
| มอบตัว | วันที่, ผู้รับ, หมายเหตุ, ยกเลิกเมื่อไร เพราะอะไร |
| ค่าฟอร์มรายชั้น | โรงเรียน, ชั้น, ช่อง, แสดง, บังคับ |
| ผู้รับแจ้งเตือน | โรงเรียน, บุคลากร |
| กลุ่มโรงเรียนพัทยา | รายชื่อโรงเรียนที่ใช้บัญชีร่วมกัน |

## 7. พี่ดีนต้องยืนยัน
1. บัญชีข้ามโรงเรียนเก็บที่ฐานไหน เพราะใบสมัครเก็บแยกตาม `SchoolID` และ token ผู้สมัครเดิมผูกกับโรงเรียนเดียว
2. `registerStatus` ใน `TPreRegister` ใบใหม่เป็น 0 เสมอ ระบบเดิมยังใช้อยู่ไหม ก่อนนำมาเก็บสถานะ (OQ22)
3. กฎเลขบัตรซ้ำกันใบที่ไม่ผ่านด้วย ([PublicApplicationRepository.cs:243](https://github.com/Jabjai-Corporation/sb-service-admission/blob/6e8004f92/src/ServiceAdmission.Infrastructure/Repositories/Databases/PublicApplicationRepository.cs#L243)) ต้องยกเว้นใบไม่ผ่าน
4. งานที่ Tom และ Light แก้ในโค้ดรับสมัครช่วงปลายเดือน ซ้อนกับชุดนี้ไหม
