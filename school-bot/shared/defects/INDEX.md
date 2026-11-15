# 🐞 สารบัญประวัติข้อบกพร่อง (Defect History Index)

| รหัส | วันที่ | โมดูล | อาการ / ปัญหา | สาเหตุย่อ | สถานะ |
|---|---|---|---|---|---|
| [BUG-001](BUG-001.md) | 2026-11-09 | `_cross` | Admin Curricula/Question Banks ตอบ 500 สำหรับ Staff Token | EF Core TAdmin query mismatch + ขาด try-catch ครอบ identity resolution + BFF proxy fallback message ผิดบริบท GET | resolved |
| [BUG-002](BUG-002.md) | 2026-11-10 | quiz | เว็บครูโหลดแผนที่ด่านได้ 403 PROFILE_NOT_ALLOWED | MapsAsync รับเฉพาะ student บน desktop แต่ครูเรียก endpoint เดียวกัน | resolved |
| [BUG-003](BUG-003.md) | 2026-11-13 | block-lab | บทความชื้นในดิน ชิ้นส่วน 3D ซ้อนกัน (OLED ถูกบัง) | benchLayout กันชนแค่ระนาบ X/Z ไม่คิดความสูง | resolved (ค้าง: callout ทับ OLED) |
