# Repo Map: school-bot

- **Project / Target:** `school-bot` → `C:/src/schoolbright/target/sb-web-school-robot` (branch: `dev/golf`)
- **Platform / OS:** `desktop` (`windows`, `mac`) + Web (`frontend`)

## 1. Tech Stacks & Entrypoints

| ส่วน | Tech Stack | Entrypoint / Config หลัก |
|---|---|---|
| **Desktop Host** | Go `1.25.0` + Wails v3 (`v3.0.0-beta.30`) | `app/main.go`, `app/go.mod`, `app/internal/engine/manager.go`, `app/internal/engine/routes.go` |
| **Desktop UI** | React `19.3.1` + TypeScript `7.0.2` + Vite `8.3.4` + Tailwind CSS `4.3.3` + Blockly + Phaser | `app/frontend/package.json`, `app/frontend/src/core/client.ts` |
| **Web Teacher & Admin** | Next.js `14.2.35` + React `18.3.1` + TypeScript `5.5.0` + Zustand + React Query + Three.js | `frontend/package.json`, `frontend/app/(teacher)/`, `frontend/app/(admin)/`, `frontend/lib/api/learning-api.ts` |
| **Backend API** | .NET / C# (Clean Architecture + 6 gRPC Services) | `backend/ServiceSchoolBot.slnx` (`Domain`, `Application`, `Infrastructure`, `API`, `ServiceSchoolBot.Tests`) |
| **External Engines** | Mixly (`sb-app-mixly`), Zide (`sb-app-zide`), Demo DSL (`app/internal/engine/demo.go`) | — |

## 2. Architecture & Data Flow

```text
Desktop UI (Wails) ──▶ app/frontend/src/core/client.ts ──▶ Go Host (DesktopService / engine.Manager)
Web (Teacher/Admin) ─▶ frontend/lib/api/learning-api.ts ──▶ HTTP Gateway (sb-api-gateway) ──▶ gRPC ServiceSchoolBot
```

- **โมดูลที่มีอยู่ (`modules/`):** `app-shell`, `arm-lab`, `auth`, `block-lab`, `code-lab`, `game-library`, `my-work`, `quiz` (และโมดูลฝั่งเว็บ `schoolbright-web/modules/school-bot`)
- **Protobuf Contracts:** `backend/src/ServiceSchoolBot.Infrastructure/Protos/ServiceSchoolBot`

## 3. Verified Commands

| ส่วน | Build | Targeted / Full Test | Lint / Typecheck |
|---|---|---|---|
| **Desktop UI (`app/frontend`)** | `npm --prefix app/frontend run build` | `npm --prefix app/frontend run test:i18n` | `npm --prefix app/frontend run typecheck` |
| **Web (`frontend`)** | `npm --prefix frontend run build` | `npm --prefix frontend test` (Vitest) · `npm --prefix frontend run test:e2e` (Playwright) | `npm --prefix frontend run lint` |
| **Backend (`backend`)** | `dotnet build backend/ServiceSchoolBot.slnx` | `dotnet test backend/ServiceSchoolBot.slnx --logger "console;verbosity=normal"` | — |
