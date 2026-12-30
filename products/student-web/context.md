---
title: Context — Student Web
summary: ภาพรวมผลิตภัณฑ์ Student Web และระบบแนะแนว SB Compass
status: approved
updated: 2026-12-30
---

# Context: Student Web

## 1. ภาพรวม
Student Web เป็นเว็บแอปพลิเคชันฝั่งนักเรียนของ SchoolBright โดยมีระบบหลักคือ **SB Compass** (วิเคราะห์ผลการเรียน, จุดแข็ง-จุดอ่อน, แนะนำสายการเรียน) และ **SB Compass Faculty Match** (จับคู่คณะ/สาขาด้วย 11 กลุ่มความสนใจ, Holland Code RIASEC, T-Score และหลักสูตรที่ผ่านการอนุมัติ)

## 2. กฎสำคัญระดับผลิตภัณฑ์
- **ความเป็นส่วนตัวของนักเรียน:** ข้อมูลผลการเรียนเข้าถึงได้เฉพาะเจ้าของบัญชี (Server-side auth) และห้ามส่งข้อมูลส่วนบุคคลของนักเรียนออกไปยัง third-party AI
- สเปกรายโมดูลอยู่ที่ `modules/sb-compass/` และ `modules/sb-compass-faculty-match/`
