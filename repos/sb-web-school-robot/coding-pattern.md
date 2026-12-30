---
title: Coding Pattern — sb-web-school-robot
summary: Layering, security boundaries, concurrency, idempotency และ testing patterns ของ sb-web-school-robot
status: approved
updated: 2026-12-30
---

# Coding Pattern: `sb-web-school-robot`

เอกสารกลางอ้างอิงจากโค้ดจริงใน repo `sb-web-school-robot` (ใช้คู่กับ [INDEX.md](INDEX.md) และ `sarn map search`)

## 1. Layering & Security Boundaries

| Layer | Do (ต้องทำ) | Don't (ห้ามทำ) | Canonical Reference |
|---|---|---|---|
| **Desktop UI (`app/frontend`)** | เรียก Go Host ผ่าน typed client (`native()` / `Call.ByName`) และแยก preview mode (`simulatorEnabled`) ออกจาก production bridge | ห้ามให้ frontend เลือก executable path, เข้าถึง DB/shell ตรง หรือซ่อน error ของ native bridge ด้วย fallback เงียบ | `app/frontend/src/core/client.ts` |
| **Go Host (`app/internal`)** | ใช้ trusted `engineSpec` registry (`locateEngine` เทียบจาก directory ของ running executable เท่านั้น) + serialize robot lifecycle | ห้าม resolve executable จาก working directory หรือเชื่อ path ดิบจาก frontend | `app/internal/engine/manager.go` |
| **Web API Client (`frontend/lib/api`)** | ส่งผ่าน BFF `/api/service-school-bot`, แนบ `If-Match` (ETag) และ `Idempotency-Key`, และแปลง error เป็น `GatewayApiError` พร้อม `messageTh` และ `requestId` | ห้ามกลืน HTTP error หรือยิง service ตรงข้าม BFF | `frontend/lib/api/learning-api.ts` |
| **.NET Backend (`backend/src`)** | แยก `Domain` → `Application` → `Infrastructure` → `API`, ตรวจ identity/school/ownership จาก auth context | ห้ามให้ `Application`/`Domain` พึ่ง `Infrastructure` หรือแก้ Academic generated entities | `backend/ServiceSchoolBot.slnx` |

## 2. Error Handling, Concurrency & Idempotency

- **Optimistic Concurrency:** ส่ง `If-Match` / `ETag` ผ่าน `learningRequest` เพื่อป้องกันการเขียนทับข้อมูลที่ถูกแก้พร้อมกัน
- **Idempotency:** ส่ง `Idempotency-Key` header สำหรับคำสั่ง mutating requests เพื่อป้องกันการส่งซ้ำจาก retry
- **Process Safety (Go):** จำกัด output buffer (`maxOutputBytes`), ใช้ context timeout (`requestTimeout`) และ wait delay เมื่อหยุดโปรเซสลูก

## 3. Testing Pattern

- **Web Unit/Component Tests:** Vitest (`frontend/package.json` → `vitest run --config vitest.config.ts`) + `@testing-library/react`
- **Web E2E:** Playwright (`npm --prefix frontend run test:e2e`)
- **.NET Backend Tests:** ใช้ `--logger "console;verbosity=normal"` (`dotnet test backend/ServiceSchoolBot.slnx --logger "console;verbosity=normal"`) เพื่อให้รายงานชื่อ test รายข้อชัดเจนใน `sarn gate run`
- **Desktop i18n Check:** `node --test tests/i18n.test.mjs` ใต้ `app/frontend`
