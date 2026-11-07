---
owner: ui
status: active
---
# สารบัญการออกแบบ UX/UI ส่วนกลาง (Cross-Cutting Design Hub)

> แก้ล่าสุด: 2026-11-07 · สถานะ: **มาตรฐานระบบ UI / Design System**

หน้านี้เป็นศูนย์รวมการออกแบบ UX/UI, Design System, Brand Identity, และลิงก์เชื่อมต่อไปยังหน้าจอ (Screens) ของแต่ละโมดูลย่อย

---

## 1. ระบบดีไซน์และอัตลักษณ์แบรนด์ (Design System & CI)

| เอกสาร | หัวข้อ | รายละเอียด |
|---|---|---|
| [design-taste.md](./design-taste.md) | Taste & Aesthetics | แนวทางการออกแบบ, ทิศทางอารมณ์ความรู้สึก (Playful & Futuristic Tech) |
| [system/brief.md](./system/brief.md) | Design System Brief | สรุปภาพรวมและข้อกำหนดของ Design System |
| [archive/ci-audit.md](./archive/ci-audit.md) | CI Brand Audit | การตรวจสอบ CI โทนสีหลัก, สีรอง, และการจัดวางโลโก้ SchoolBright |
| [system/ds-build.md](./system/ds-build.md) | Design Tokens & Specs | สเปก Tokens: typography, spacing, elevations, button states |
| [assets/](./assets/) | Design Assets | โฟลเดอร์เก็บรูปภาพ, ไอคอน, โลโก้ และฟอนต์ทางการ |

---

## 2. หน้าจอแยกตามโมดูล (Module Screens Directory)

เอกสารการออกแบบหน้าจอเชิงลึก (UI Mockups, Wireframes, Screen States) ถูกจัดเก็บไว้ในโฟลเดอร์ `design/screens/` ของแต่ละโมดูล:

- 🖥️ **App Shell:** [modules/app-shell/design/](../modules/app-shell/design/) — หน้าต่างหลัก, Desktop Frame, Login Cloud/Guest, ตัวตรวจอัปเดต
- 🦾 **Arm Lab:** [modules/arm-lab/design/](../modules/arm-lab/design/) — หน้าจอ 3D Viewport, Joint Sliders, Timeline คุมท่าหุ่น, จอฉุกเฉิน E-Stop
- 🧱 **Block Lab:** [modules/block-lab/design/](../modules/block-lab/design/) — Canvas บล็อก Blockly, แถบเครื่องมือคำสั่ง, ตัวจำลองผล
- 💻 **Code Lab:** [modules/code-lab/design/](../modules/code-lab/design/) — Python Editor, Interactive Terminal, Game Stage
- 📁 **My Work:** [modules/my-work/design/](../modules/my-work/design/) — หน้าคลังโครงงาน (Project Gallery), ถังขยะ, ป๊อปอัปย้ายงาน Guest
- 📝 **Quiz:** [modules/quiz/design/](../modules/quiz/design/) — จอบทเรียน, หน้าทำแบบทดสอบจับเวลา, สรุปผลคะแนนและดาว
- 🌐 **Web SchoolBot:** [schoolbright-web/modules/school-bot/design/](../../schoolbright-web/modules/school-bot/design/) — หน้าเว็บครู จัดการหลักสูตรและส่งคะแนน

---

## 3. หลักฐานการตรวจรับหน้าจอเดิม (Legacy UX Evidence)

- 📂 [legacy-ux/index.md](./legacy-ux/index.md) — บันทึกผลการตรวจรับและภาพหน้าจอเดิมที่ผ่านการ Sign-off ก่อนการปรับโครงสร้าง
