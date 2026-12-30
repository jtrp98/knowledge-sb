---
updated: 2026-12-25
---

# โฟลเดอร์ขึ้น Drive: พัทยา

จัดตาม ISO/IEC 29110 · ที่มา: TOR 3.11 [บรรทัด 92–95](../source/tor-original.txt#L92) ([หน้า 3](../source/pages/page-03.jpg))

โฟลเดอร์โครงการใน Drive: [เปิด](https://drive.google.com/drive/folders/1cLbOLssN6ArgmmTffLlIdoNE0Wy9dith)

- อัปโหลดเองทั้งโฟลเดอร์ได้ Claude ไม่อัปแทนจนกว่าจะอนุมัติ
- ต้นฉบับที่ยังแก้ได้อยู่ใน `1-PM` และ `2-SI` · PDF ที่เซ็นแล้วอยู่ใน `3-ส่งมอบตามงวด`
- **ห้ามวาง** ไฟล์จาก `tor-vocab`, `tor-mapping`, `tor-alert` ที่นี่ เพราะเป็นข้อสงสัยภายใน
- ไฟล์ในโฟลเดอร์นี้ไม่ถูกเก็บใน git (ยกเว้นหน้านี้) ให้ใช้ Drive เป็นตัวสำรอง

## 1-PM: บริหารโครงการ

| โฟลเดอร์ | ใส่อะไร |
|---|---|
| 001 Statement of Work | ขอบเขตงาน: TOR, สัญญา, ข้อเสนอ |
| 002 Project Plan | แผนโครงการ แผนการทำงาน แผนอบรม |
| 003 Progress Status Record | รายงานความก้าวหน้า |
| 004 Meeting Record | บันทึกประชุมทุกครั้งที่คุยกับลูกค้า |
| 005 Change Request | คำขอเปลี่ยน (CR) และผลตัดสินของพี่นรินทร์ |
| 006 Correction Register | รายการแก้ตามกรรมการ และวันที่แก้เสร็จ |
| 007 Acceptance Record | หนังสือตรวจรับและใบรับของ |
| 008 Project Repository | รายการที่เก็บไฟล์และโค้ดของโครงการ |
| 009 Project Repository Backup | หลักฐานการสำรองข้อมูล |
| 010-PM การเบิกสินค้า-บริการ | ใบเบิกและใบเสร็จค่าปริ้น ค่าส่ง |

## 2-SI: สร้างระบบ

| โฟลเดอร์ | ใส่อะไร |
|---|---|
| 010-SI Requirements Specification | ผลวิเคราะห์ความต้องการ |
| 011 Traceability Record | ตารางเทียบ TOR กับฟังก์ชันและผลทดสอบ |
| 012 Software Design | Use Case, Workflow, ERD, Table Description, Data Dictionary, Prototype |
| 013 Components | รายการส่วนประกอบและใบสิทธิ์ซอฟต์แวร์ |
| 014 Test Cases and Test Procedures | รายการที่ต้องเทสและวิธีเทส |
| 015 Test Report | ผลเทส รวม pentest และโหลด |
| 016 Verification Results | ผลที่ทีมเราตรวจเอง |
| 017 Validation Results | ผลที่ลูกค้าตรวจ (UAT) |
| 018 Software | source code ตามขอบเขตที่เคาะแล้ว |
| 019 Software Configuration | รายงานติดตั้งระบบและ Cloud |
| 020 Software User Documentation | คู่มือผู้ใช้และสื่อการสอน |
| 021 Product Operation Guide | คู่มือผู้ดูแลระบบ |
| 022 Maintenance Documentation | แผนบำรุงรักษาและวิธีแก้ปัญหา |

เลข 010 มีสองโฟลเดอร์ในชุดเดิมของ กทม. จึงเติม `-PM` และ `-SI` ให้แยกกัน · 018 ไม่มีในชุดเดิม เติมเพื่อให้มีที่เก็บ source code

## 3-ส่งมอบตามงวด

| งวด | ครบกำหนด |
|---|---|
| งวด 1 | 31 ต.ค. 2569 |
| งวด 2 | 29 ม.ค. 2570 |
| งวด 3 | 28 ก.พ. 2570 |
| งวด 4 | 30 มี.ค. 2570 |

ทุกงวดมี 4 โฟลเดอร์: `01-หนังสือส่งมอบ` `02-เล่มที่เซ็นแล้ว` `03-ไฟล์ลง flash drive` `04-หลักฐานรับและตรวจรับ`
