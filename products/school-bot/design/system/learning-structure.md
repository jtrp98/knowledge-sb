---
updated: 2026-11-26
status: draft
statusNote: "สรุปโครง (ผู้ใช้ตอบ 2026-11-26) · ยังไม่ลง requirement"
source: เอกสาร IA ภายนอก "Learning Platform — System Structure (Phase 1–2)" (ผลตรวจเดิม: learning-platform-ia-review.md)
---

# โครงสร้าง Learning Platform (สรุปที่ผู้ใช้ยืนยัน)

ใช้โครงจากเอกสาร IA ภายนอก โดยมีข้อแก้และข้อตัดสินจากผู้ใช้ดังนี้ · ยังไม่ได้แก้ R# ของ module ใด

## โครงหลัก

```text
Curriculum Template (admin บริษัท)
└── Level 1–6
    └── Lesson (กลุ่มเนื้อหา · มีหลาย Session · ไม่ผูกเวลา)
        ├── ไฟล์แนบ phase 1: แผนการสอน (1 ฉบับ/Lesson) · ใบงาน · สไลด์
        └── Session (1 คาบ · แต่ละ Activity ใน Session = 1 จุดบน Learning Map)
            ├── Learning Activity: Quiz · Exercise   (ไม่มี Game)
            └── Learning Resource: Tutorial · Video · Document · Guide

Curriculum Plan (admin บริษัท จัด) → ปีการศึกษา → เทอม 1/2 → Session

Game Library (phase 1 · เล่นอิสระ ไม่ผูก Session · มี Play Records)
Assignment (phase 1 · ครูสร้างบนเว็บครู)
Assessment & Grade (phase 1 ยังไม่มี)
```

## ข้อตัดสิน (2026-11-26)

| # | เรื่อง | ตัดสิน |
|---|---|---|
| 1 | จำนวนคาบ | 40 คาบ/ปี (~20/เทอม) · curriculum-source ที่เขียน 40 คาบ/เทอม ต้องแก้ |
| 2 | ชั้นกลาง | **ไม่มี Unit** · ใช้ Lesson ตามนิยามเอกสาร IA (กลุ่มเนื้อหา มีหลาย Session ไม่เท่ากับ 1 คาบ) |
| 3 | Activity | เหลือ Quiz + Exercise · **ตัด Game ออก** · Challenge เป็นคุณสมบัติโจทย์ ไม่ใช่ประเภท |
| 4 | ลักษณะ Activity | ส่วนใหญ่เป็นตัวอย่าง/ฝึกให้เข้าใจเนื้อหาของบทเรียน · บางข้อจำลองหน้าโปรแกรม (simulator): ต้องออกแบบให้รู้ว่าเป็นการจำลอง แต่เหมือนของจริง เพื่อไม่งงตอนใช้จริง · งานที่ต้องส่งไฟล์และครูตรวจ → ใช้ Assignment |
| 5 | ผล Quiz / Exercise | Quiz: ดาวคู่คะแนน · **Exercise: ไม่เก็บคะแนน ไม่มีดาว** (แก้ 2026-11-26 · admin-crm OQ48) |
| 6 | จุดบนแผนที่ / ปลดจุด | **1 กิจกรรม = 1 จุด** (แก้ 2026-11-26 · admin-crm OQ53) · Session ไม่มีกิจกรรม = 0 จุด · ปลดจุดถัดไปเมื่อทำจุดก่อนหน้าจบ ไม่ดูคะแนน · **ไม่มีจุดเสริม ทุกจุดต้องผ่าน** · ทำครบทุกจุดใน Level → ระบบเสนอ ครูยืนยันเลื่อน Level (admin-crm OQ59) |
| 7 | Learning Map | ทั้งปี + ตัวบอกเทอม |
| 8 | ด่านบอส | **ไม่มีด่านบอส** (ผู้ใช้ตัดสิน 2026-11-26) |
| 9 | Curriculum Plan | มีเทอม แต่**ไม่ทำใน admin-crm** (แก้ 2026-11-26 · OQ47) · ผู้แบ่งเทอม: ยังไม่ระบุ |
| 10 | แก้ Template หลังใช้งาน | ล็อกรุ่นทั้งปีการศึกษา (ตาม OQ23 ของ admin-crm) |
| 11 | Game Library | phase 1 · แยกจากหลักสูตร เล่นอิสระ · ไม่เข้าคะแนนหลักสูตร |
| 12 | Assignment | phase 1 · เว็บครู · รูปแบบงานครบตามเอกสาร IA (ปรนัย, สั้น/ยาว, อัปไฟล์/รูป/วิดีโอ, ผสม) · ลิงก์ Level/Lesson/Session ได้แบบไม่บังคับ · ขยายขอบเขตเว็บ phase 1 จากที่ตกลง 2026-11-23 |
| 13 | Assessment Category / น้ำหนักเกรดหลักสูตร | ยังไม่มีใน phase 1 |
| 14 | แผนการสอน | 1 ฉบับ = 1 Lesson · หัวข้อ 6 (ขั้นตอนรายคาบ) เป็นตัวหลักของจำนวน Session (admin-crm OQ56) |
| 15 | ใบงาน + สไลด์ | phase 1: ไฟล์แนบใน Lesson · phase 2: นักเรียนเปิดทำใบงานในเว็บ/โปรแกรมได้ |
| 16 | Course Plan CSV | 1 แถว = 1 Lesson · สร้าง Session ตามคอลัมน์ F (จำนวนคาบ) ชื่อ "คาบ n" · คอลัมน์ L = ลิงก์เอกสาร Lesson Plan (แก้ 2026-11-26 ตาม admin-crm OQ51) |

## ผลกระทบเมื่อจะลง requirement (ยังไม่ทำ)

- **admin-crm R1–R7:** ลงแล้ว 2026-11-26 (draft)
- **quiz:** แผนที่/ด่าน ต้องปรับตาม 1 กิจกรรม = 1 จุด · ไม่มีด่านบอส
- **school-bot-web:** module Assignment ใหม่ · Game Library ใหม่
- **curriculum-source.md:** แก้ 40 คาบ/เทอม → 40 คาบ/ปี

## คำถามที่ยังเปิด

