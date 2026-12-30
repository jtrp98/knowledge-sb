---
title: Repo Entrypoints — sb-web-school-robot
summary: Tech stack, architecture flow, module mapping และคำสั่ง build/test ที่ยืนยันแล้วของ sb-web-school-robot
status: approved
updated: 2026-12-30
---

# Repo Map: `sb-web-school-robot`

- **Product:** [products/school-bot](../../products/school-bot/INDEX.md)
- **Platform / OS:** Desktop (`windows`, `mac`) + Web (`frontend`) + Backend (`.NET`)
- **Domain Flow Maps:** [desktop-arm-lab.md](domains/desktop-arm-lab.md) · [desktop-project-cards.md](domains/desktop-project-cards.md)

## 1. Tech Stacks & Entrypoints

| ส่วน | Tech Stack | Entrypoint / Config หลัก |
|---|---|---|
| **Desktop Host** | Go `1.25.0` + Wails v3 | `app/main.go`, `app/go.mod`, `app/internal/engine/manager.go`, `app/internal/engine/routes.go` |
| **Desktop UI** | React `19` + TypeScript + Vite + Tailwind CSS + Blockly + Phaser | `app/frontend/package.json`, `app/frontend/src/core/client.ts` |
| **Web Teacher & Admin** | Next.js `14` + React `18` + TypeScript + Zustand + React Query + Three.js | `frontend/package.json`, `frontend/app/(teacher)/`, `frontend/app/(admin)/`, `frontend/lib/api/learning-api.ts` |
| **Backend API** | .NET / C# (Clean Architecture + 12 gRPC Services) | `backend/ServiceSchoolBot.slnx` (`Domain`, `Application`, `Infrastructure`, `API`, `ServiceSchoolBot.Tests`) |
| **External Engines** | Zide (`sb-app-zide`) → `robot-control`, Mixly (`sb-app-mixly`) → `block-programming` | `app/internal/engine/routes.go` |
| **Desktop Updater** | ES256 manifest + `mandatory` flag + MSI handoff | `app/internal/updater/`, `app/frontend/src/app/useAppUpdater.ts`, `UpdateDialog.tsx` |

## 2. Architecture & Data Flow

```text
Desktop UI (Wails) ──▶ app/frontend/src/core/client.ts ──▶ Go Host (DesktopService / engine.Manager)
Web (Teacher/Admin) ─▶ frontend/lib/api/learning-api.ts ──▶ HTTP Gateway (sb-api-gateway) ──▶ gRPC ServiceSchoolBot
```

- **Desktop modes (`app/frontend/src/modes/`):** `block-programming` (Block Lab), `robot-control` (Arm Lab), `lesson-missions`, `coding-adventure` *(Code Lab ถูกถอดออกแล้วที่ `92c309c`)*
- **Protobuf Contracts:** `backend/src/ServiceSchoolBot.Infrastructure/Protos/ServiceSchoolBot`

## 3. Verified Commands

| ส่วน | Build | Targeted / Full Test | Lint / Typecheck |
|---|---|---|---|
| **Desktop UI (`app/frontend`)** | `npm --prefix app/frontend run build` | `npm --prefix app/frontend run test:i18n` | `npm --prefix app/frontend run typecheck` |
| **Web (`frontend`)** | `npm --prefix frontend run build` | `npm --prefix frontend test` (Vitest) · `npm --prefix frontend run test:e2e` (Playwright) | `npm --prefix frontend run lint` |
| **Backend (`backend`)** | `dotnet build backend/ServiceSchoolBot.slnx` | `dotnet test backend/ServiceSchoolBot.slnx --logger "console;verbosity=normal"` | — |
