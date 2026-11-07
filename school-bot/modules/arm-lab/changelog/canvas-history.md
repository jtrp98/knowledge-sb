# Arm Lab — ประวัติงานออกแบบเดิม

## งานออกแบบเดิม (frame จากระบบเก่า · ยังไม่ลงทะเบียนเป็น D#)

| FRM | ชื่อ / ไฟล์ | สถานะในระบบเก่า | หมายเหตุ |
|---|---|---|---|
| FRM-02 | 6A · Arm Lab MainV6A.dc.html (327 KB) + component MainV6ATopBar, MainV6AStage → MainV6ABar, MainV6AJoints, MainV6ASeq | **Done** (ผู้ใช้อนุมัติ 2026-10-21 หลัง CR-05 + EDIT-07) · EDIT-09 แถบหน้าต่าง + เวที 768 รอตรวจบน canvas | ฐาน frame (อนุมัติแล้ว DEC-08) · แก้ผ่านใบสั่งแก้เท่านั้น · ST-21 ใช้ modal หลุด/ต่อกลับของ R16 ใหม่ (D4) · ST-48 ถอดแล้ว (2026-11-04) |
| FRM-04 | login ครู TeacherLoginV1.dc.html (dialog) | **Done** (ผู้ใช้อนุมัติ 2026-10-21) · EDIT-09 รอตรวจ | Tweaks: ok/wrong/student/otherSchool/offKnown/offNew · ข้อมูลตัวอย่าง: โรงเรียนตัวอย่างวิทยา · ครูสมใจ (somjai.k) · น้องมายด์ |
| FRM-06 | เชื่อมต่อหุ่น ConnectV3.dc.html (73 KB) + wrapper Many/Connected/Fail2 | **Draft** · Auditor ตีกลับ (RETURN) · EDIT-10 รอผู้ใช้ตรวจ | ข้อมูลตัวอย่าง: หุ่นกลุ่ม 3 COM7 · หุ่นกลุ่ม 5 COM9 · Bluetooth COM3 · 115200/9600 bps · รหัส E-NOREPLY, E-BUSY · ต้องแก้ตาม CR-10, CR-11, AUD-F07/F08/F09 |
| FRM-08 | เมนูครู 5A TeacherV5A.dc.html (ฐาน SCR-15) | Draft (ฐานเดิม · Assume) · EDIT-03 เปิดที่หน้าเข้าแล้ว + ปุ่มออกจากโหมดครู | หน้า PIN ใน Tweaks ล้าสมัย ต้องลบ · ยังมี emoji เดิม · ทำได้ทุกเมื่อ (ไม่ขึ้นกับ DEV-Q) |
| FRM-07 | กู้คืนงานสำรอง (SCR-10) | ยังไม่สร้าง | module `my-work` |

ข้อควรรู้เมื่อแตะ frame: MainV6A มี logic/state ทั้งหมด (dialog กู้คืน/นำท่าจากงานอื่น/ออก/เริ่มใหม่, ลิ้นชักประวัติ, เมนูซ้อน) ส่ง `vals6` ให้ component ลูก · CSS `.sc-host` = display:contents · ตรวจ emoji ด้วย `tools/check_emoji.py` ของ skill schoolbot-design (ไม่อยู่ใน repo นี้) · แยก component เกิน ~150 KB (ดู `../../context.md` บทเรียน canvas)
