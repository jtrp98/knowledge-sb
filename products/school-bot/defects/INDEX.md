# 🐞 สารบัญประวัติข้อบกพร่อง (Defect History Index)

| รหัส | วันที่ | โมดูล | อาการ / ปัญหา | สาเหตุย่อ | สถานะ |
|---|---|---|---|---|---|
| [BUG-001](BUG-001.md) | 2026-11-09 | `_cross` | Admin Curricula/Question Banks ตอบ 500 สำหรับ Staff Token | EF Core TAdmin query mismatch + ขาด try-catch ครอบ identity resolution + BFF proxy fallback message ผิดบริบท GET | resolved |
| [BUG-002](BUG-002.md) | 2026-11-10 | quiz | เว็บครูโหลดแผนที่ด่านได้ 403 PROFILE_NOT_ALLOWED | MapsAsync รับเฉพาะ student บน desktop แต่ครูเรียก endpoint เดียวกัน | resolved |
| [BUG-003](BUG-003.md) | 2026-11-13 | block-lab | บทความชื้นในดิน ชิ้นส่วน 3D ซ้อนกัน (OLED ถูกบัง) | benchLayout กันชนแค่ระนาบ X/Z ไม่คิดความสูง | resolved (ค้าง: callout ทับ OLED) |
| [BUG-004](BUG-004.md) | 2026-11-17 | robot-control | ArmLab โปรไฟล์ RoboX ที่ 0° แขนไม่ตั้งตรง (S1/S2 เอียง) | ค่า 0° ของ S1/S2 ตั้งเป็น 1678/1944 แทน 1500 | resolved (ค้าง: ทดสอบหุ่นจริง) |
| [BUG-005](BUG-005.md) | 2026-11-17 | robot-control / ฮาร์ดแวร์ | สั่ง 0° (1500) แล้วแขน RoboX ไม่ตั้งตรงทั้งที่ servo อ่านได้ 1500 | servo S1–S3 มีค่าชดเชย (`PSCK+nnn`) ค้างในตัว ล้างด้วย `PSCK+000` แล้ว 1500 ตั้งตรง; engine ไม่ผิด | resolved บนหุ่นที่รายงาน (ค้าง: แอปยังล้างค่าเองไม่ได้) |
| [BUG-006](BUG-006.md) | 2026-11-19 | `_cross` | BFF ยังยืนยัน session ไม่ครบ | การตรวจ session และการบังคับตั้งค่า `SESSION_SECRET` ไม่ครบทั้ง middleware และ proxy | done-local |
| [BUG-007](BUG-007.md) | 2026-11-20 | `_cross` | ฟอร์มออก License หาองค์กร standalone ไม่เจอ จึงเปิดองค์กรไม่ได้ | `SearchSchoolsAsync` ค้นแค่โรงเรียน SchoolBright ไม่รวมองค์กร standalone | done-local (ค้าง: ตรวจบนฐานจริง) |
| [BUG-008](BUG-008.md) | 2026-11-21 | `sb-api-gateway/_cross` | Login Admin Console แล้วขึ้น "เซสชันหมดอายุ" ต้อง login ซ้ำ | `SchoolBotIdpPublicKeyCache` ตั้ง `_lastAttempt` ก่อนดึง key เสร็จ request ที่ยิงพร้อมกันตอนแคชว่างจึงได้ 401 แล้ว BFF ทิ้ง session | done-local (ค้าง: ทดสอบ login จริง) |
| [BUG-009](BUG-009.md) | 2026-12-08 | `_cross` | Admin Console บน sb-helper สร้าง/แก้ข้อมูลไม่ได้ 403 "แหล่งคำขอไม่ถูกต้อง" | ด่าน CSRF เทียบ Origin กับ `request.nextUrl.origin` ซึ่งหลัง reverse proxy เป็น `http://0.0.0.0:3000` | done-local (ค้าง: ตรวจหลัง deploy) |
| [BUG-010](BUG-010.md) | 2026-12-08 | robot-control / Zide | Arm Lab ข้ามท่าเมื่อเล่นต่อเนื่องผ่าน Serial | รอ echo 60 ms + engine ตัดรอที่ `}` เก่า → app ส่งเฟรมซ้ำชนบอร์ดที่รับได้ทีละข้อความ | in-progress (Phase 0 เสร็จในเครื่อง; ค้าง: ทดสอบบอร์ดจริง + ย้ายตัวคุมไป host) |
| [BUG-011](BUG-011.md) | 2026-12-09 | robot-control | Arm Lab ปลดล็อกข้อต่อแล้ว S0 ปรับไม่ได้และอ่านค่าไม่ได้ | S0 ต่อขา PWM (ไม่อยู่บน bus) เฟิร์มแวร์ไม่รับ $DJOF!; แอปปิดการปรับทุกข้อตอนปลดล็อก | resolved (ทดสอบหุ่นจริงผ่าน) |
