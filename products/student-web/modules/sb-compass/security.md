---
title: sb-compass — Security
summary: การควบคุมความปลอดภัยและความเสี่ยงของโมดูล sb-compass
status: approved
updated: 2026-12-30
---

# sb-compass — Security

## sb-compass — Security Audit (DEV workspace, three-repo mode)

Workspace: `C:\src\sb-web-student` (`role: dev`) · Knowledge root (read-only):
`C:\src\schoolbright-knowledge` · Contract source:
`<knowledge>/_docs/module/sb-compass/design.md` (`## Premium Entitlement Rules`,
`## Identity & Scope Rules`, DES-005/DES-006, `### Module B … Security Considerations`)
+ `plan.md` Phase 2 + `requirement.md` REQ-013/014/015.

**Written here, not at the repo root**, per standards/engineering/README.md ("nothing is written at the repo
root") and matching the sibling `review.md` written by `qa-engineer` in this workspace.

**Scope of Round 1**: the uncommitted Phase 2 (Module B) work in the working tree —
`Helper/InternalNetworkAccessGuard.cs` (new), `Controllers/Api/CompassApiController.cs`
lines 290-314 and 640-755, `ClassOnlineWeb.csproj` line 331. Audited against the real
files on disk, not the implementer's report.

**Scope of Round 2 (re-audit, 2026-09-02)**: the claimed fixes for SEC-01 / SEC-02 /
SEC-03 and the "investigated, not fixed" conclusion on SEC-04. Both helper files are
**untracked**, so `git diff` shows nothing for them — read in full from disk
(`Helper/InternalNetworkAccessGuard.cs`, `Helper/CsrfHeaderGuard.cs`), together with the
real `git diff` of `CompassApiController.cs` / `ClassOnlineWeb.csproj`, `Web.config`,
`App_Start/WebApiConfig.cs`, `Global.asax.cs`, `packages.config` and
`Helper/ApiAuthenticateAttribute.cs`. The implementer's reasoning was treated as a
hypothesis and each of its three premises tested independently.

**Scope of Round 3 (re-audit, 2026-09-02)**: the claimed fix for **SEC-08** (trusted-peer
check + fallback correction) and the "left unfixed, no sink" position on **SEC-09**.
`Helper/InternalNetworkAccessGuard.cs` is now **staged** (`git status` → `AM`), so
`git diff -- ClassOnlineWeb/Helper/InternalNetworkAccessGuard.cs` does show the working-tree
edit; I read the whole file from disk anyway. This round adds a mechanical oracle the first
two rounds did not have, at two levels of confidence:

1. **The real project build.** `MSBuild.exe ClassOnlineWeb/ClassOnlineWeb.csproj -t:Build
   -p:Configuration=Debug` — the actual project, actual references, actual NuGet packages —
   **exits 1 with exactly one error** (`-clp:ErrorsOnly` reports a single line). That error
   is in this round's edit. Read-only: `-t:Build` compiles, and nothing was deployed,
   migrated or installed.
2. **Isolated compile + a control.** The file was also compiled alone against the real .NET
   Framework 4.8 reference assemblies with the same Roslyn `csc.exe` that MSBuild drives
   (`…/Microsoft Visual Studio/2022/Community/MSBuild/Current/Bin/Roslyn/csc.exe`), at
   `-langversion:7.3`, `9.0` and `latest` — the same error every time. The **Round-2 version
   of the same file**, extracted from the git index (`git show :ClassOnlineWeb/Helper/…`),
   compiles **clean** under identical flags. So the error is attributable to this round's
   edit and not to the harness, the framework version or the language version.

Also re-checked from the real code: `MatchesEntry`/`IsInRange` for divergence between the
allowlist and trusted-proxy paths, the `CompassApiController` verb/CSRF guards for
SEC-01/02/03 regression, `git diff --stat` for the true blast radius of this round, every
`.config` in the tree for both keys, every `X-Forwarded-For` / `UserHostAddress` reader in
the app, and (for SEC-09) every trace-listener and logging-framework hook in the tree.

**Prior-attempt note.** An earlier Round-3 pass was interrupted by a rate limit and left
this file partially amended — the Open Findings table and this Scope paragraph were
updated, but `## Summary`, `## Findings — Round 3`, `## Accepted Risks`, `## Verdict` and
`## Change Log` still carried Round-2 wording. This pass re-derived every Round-3
conclusion from the real code and build rather than trusting that partial text, and
completed the missing sections. No conclusion below rests on the interrupted pass.

**Scope of Round 4 (re-audit, 2026-09-02)**: the claimed fixes for **SEC-10** (the CS0165
compile error), **SEC-11** (fail-open when the trusted-proxy list is unconfigured but XFF
is present) and the **SEC-09 follow-up** (`settingKey` threaded through
`MatchesEntry`/`LogMalformedEntry`). `Helper/InternalNetworkAccessGuard.cs` is still
`AM` in `git status` — the **index holds the Round-2 version**, so
`git diff -- ClassOnlineWeb/Helper/InternalNetworkAccessGuard.cs` renders a
Round-2 → Round-4 diff, not Round-3 → Round-4. I read the whole file from disk as the
authority and used that diff only for blast radius. The mechanical oracle was **reproduced
independently rather than taken from the implementer's report**:

1. **`-t:Build -restore`** — `MSBuild.exe ClassOnlineWeb/ClassOnlineWeb.csproj -t:Build
   -restore -p:Configuration=Debug -clp:ErrorsOnly` → **exit 0, zero error lines**.
2. **`-t:Rebuild -restore`**, because a `Build` alone can be an incremental no-op that
   proves nothing about the current source → **exit 0, `0 Error(s)`, `129 Warning(s)`**,
   and the captured `csc.exe` command line contains `Helper\InternalNetworkAccessGuard.cs`
   at `/langversion:7.3` — i.e. the audited source really was compiled, at the same
   language version Round 3 failed under. `grep -c CS0165` over the full log: **0**.
   `ClassOnlineWeb/bin/ClassOnlineWeb.dll` was produced.
3. **Warning attribution** — no warning in the whole build originates in *any* `Helper/*.cs`
   file, so this round introduced none. The implementer reported 124 warnings and I measured
   129; the delta is `-t:Build` vs `-t:Rebuild -restore` (the extra lines are `NU19xx`
   restore advisories, see **SEC-P4**), not anything in the audited file.

Also re-checked from the real code this round: every reachable outcome of `GetClientIp`
enumerated as a truth table over (trusted-proxy list configured / peer trusted / XFF
present) rather than spot-checked; `MatchesEntry`/`IsInRange`/`NormalizeAddress`/
`AddressesEqual` for divergence introduced by the new `settingKey` parameter;
`CompassApiController.cs` and `Helper/CsrfHeaderGuard.cs` for SEC-03 regression (both
**unmodified** this round — worktree equals index); every `.config` in the tree for both
keys; every XFF/`UserHostAddress` reader in the app; and PRE-03 in the read-only Knowledge
`design.md` to see whether the documentation half of SEC-11 had landed.

---

## Open Findings

| id | Severity | Finding | Location | Owner | Status |
|---|---|---|---|---|---|
| SEC-12 | Minor | **The resolved "client IP" can still be a proxy's own address in three residual states, and the new deny-guard misses two of them because it counts *configured* trusted-proxy entries rather than *usable* ones.** `anyTrustedProxyConfigured` is `GetConfiguredTrustedProxies().Count > 0` — raw entry count. So: (a) trusted list non-empty but **every entry malformed** (`10.0.0.0/8x`, `10.0.0.0/33`, a typo) ⇒ `Count > 0` is true, the SEC-11 deny does not fire, no peer matches, and `GetClientIp` returns the **LB's own private address**; (b) trusted list well-formed but does **not cover the actual LB address** (exact IPs listed and the LB scales to a new ENI) ⇒ identical outcome; (c) peer **is** trusted but XFF is **absent** ⇒ `return directPeer` = the trusted proxy's own address. Exploitable only if `Compass_Recompute_AllowedIPs` also covers that proxy address — which the new code comment forbids but nothing enforces. Silent in all three: the malformed-entry warning has no listener (SEC-09). Cheap enforceable fix: count only entries that parse, and/or deny in `IsAllowed` when the resolved `clientAddress` itself `IsTrustedProxy`. | `Helper/InternalNetworkAccessGuard.cs:212, 217-222, 240` | backend-engineer (hardening) + devops (PRE-03 config discipline) | **Open (new, Round 4) — informational, non-blocking** |
| SEC-09 | Minor | **Half closed in Round 4.** The key-attribution half is **fixed and verified**: `MatchesEntry`/`LogMalformedEntry` now take `settingKey`, `IsAllowed` passes `AllowedIpsAppSettingKey` and `IsTrustedProxy` passes `TrustedProxyCidrsAppSettingKey`, so a malformed trusted-proxy entry is no longer misreported under the allowlist key. What remains is the original defect and it is **unchanged**: `Trace.TraceWarning` has no listener — no `.config` in the tree has a `<system.diagnostics>` section — so the warning goes to `OutputDebugString` and is invisible in production. SEC-02's diagnostic half is met nominally, not operationally, and that invisibility is what makes SEC-12(a) silent. | `Helper/InternalNetworkAccessGuard.cs:120-125`; `ClassOnlineWeb/Web.config`, `prod.config`, `dev.config` | **devops** (listener in config) — the backend half is done | **Open — informational, non-blocking** |
| SEC-04 | Minor | `[ApiAuthenticate]` is a class-level `AuthorizationFilterAttribute` and runs **before** the action body, so the BE-008 404 is not the first thing an unauthenticated prober sees: an unauthenticated request to `recompute/*` returns **401** while a genuinely non-existent route returns **404**. The DES-005 requirement "404/403 โดยไม่เปิดเผยว่ามี endpoint นี้อยู่" therefore does not hold for unauthenticated callers. | `Helper/ApiAuthenticateAttribute.cs:21-42` + `Controllers/Api/CompassApiController.cs:21` vs the in-action guards at `:303-304, 316-317` (post-fix line numbers) | Architecture (controller-wide 401/404/405 contract), then backend-engineer | **Open — confirmed accurate in Round 2; a 405 oracle was added by the verb narrowing** |
| SEC-05 | Minor | No audit log of who triggered `recompute`. `design.md` Module B names this explicitly as part of failure mode (3) ("ไม่มี audit log ว่าใครสั่ง"). `plan.md` assigns it to no task, so it is neither implemented nor tracked. | `Controllers/Api/CompassApiController.cs:292-302`; `Helper/CompassRankingService.cs:137-158` | Architecture (contract), then backend-engineer | **Open** |
| SEC-06 | Minor | **Widened in Round 4 — there are now TWO keys and PRE-03 names neither.** `Compass_Recompute_AllowedIPs` **and** `Compass_Recompute_TrustedProxyCIDRs` exist only inside C# constants; re-verified absent from every `.config` in the tree (`grep -rn Compass_Recompute --include=*.config .` → nothing), and PRE-03 in the read-only Knowledge `design.md:869` is **verbatim unchanged** — it still says only "ตั้งค่า IP/internal-network allowlist … ใน configuration" and names no key. After the SEC-11 fix the two keys are **hard-coupled**: setting only the allowlist means every request behind the LB carries XFF, no proxy is trusted, `GetClientIp` returns `null`, and `recompute/*` returns 404 to everyone — PRE-04 cannot be performed. `devops` cannot satisfy PRE-03 from the documents. | `Helper/InternalNetworkAccessGuard.cs:21, 29`; `ClassOnlineWeb/prod.config`; `<knowledge>/…/design.md:869` (PRE-03) | Architecture (PRE-03 must name both keys + the no-overlap rule) + devops | **Open — now the surviving documentation half of SEC-11** |
| SEC-07 | Minor (audit trail) | `PREMIUM` labels in code comments now sit directly above endpoints that have **zero** server-side entitlement check, while the client-side `localStorage['compass_premium']` gate is still the only "enforcement" in the tree. Nothing in this round is wrong, but the file now reads as if Premium is gated. Documentation/audit-trail concern only. | `Controllers/Api/CompassApiController.cs:645, 682, 739`; `assets/js/compass.js:59-61` | security (this record) / Architecture | **Recorded** |

**Closed by re-audit (Round 2)** — removed from the live table above, detail retained in
`## Findings — Phase 2` and summarised in `## Closed — re-audited against real code`:

| id | Was | Now | One-line reason |
|---|---|---|---|
| SEC-01 | **Critical** | **Fixed** | `GetClientIp` now takes the rightmost XFF entry; the premise is correct (AWS Classic ELB and ALB both **append**, and ALB's `routing.http.xff_header_processing.mode` defaults to `append`), so the Round-1 single-header spoof no longer works. Residual re-opened narrowly as SEC-08. |
| SEC-02 | **Important** | **Fixed** | CIDR + prefix-bitmask matching verified correct across boundary, byte-order, family-mixing and 12 malformed-entry cases; all malformed entries fail closed. `::1`/`::ffff:` normalisation now works. |
| SEC-03 | **Important** | **Fixed** | `[HttpPost]` only, plus a required `X-Requested-With` header. The "no CORS anywhere" premise is verified four independent ways, so `<img>`/form/cross-origin-XHR CSRF is genuinely blocked, not just narrowed. |

**Closed by re-audit (Round 4)** — removed from the live table above, detail retained in
`## Findings — Round 3` and `## Findings — Round 4`:

| id | Was | Now | One-line reason |
|---|---|---|---|
| SEC-10 | **Important** (blocking, mechanical) | **Fixed** | The `bool hasForwardedHeader` intermediate is gone; `TryGetValues(…, out forwardedValues)` is now the `if` condition itself, so C#'s "definitely assigned when true" state survives to the only read site. **I reproduced the build independently, twice**: `-t:Build -restore` → exit 0, zero error lines; forced `-t:Rebuild -restore` → exit 0, `0 Error(s)`, the file present in the `csc` command line at `/langversion:7.3`, `grep -c CS0165` = 0, `bin/ClassOnlineWeb.dll` produced. Not taken from the implementer's report. |
| SEC-08 | **Important** | **Fixed** | The trusted-peer logic Round 3 already verified as correct now (a) compiles and (b) no longer has its unconfigured default resolve to the proxy's address. Spoofed XFF from an untrusted peer still cannot influence resolution by any path; `IsTrustedProxy` still reuses the same `MatchesEntry`; the full truth table of `GetClientIp` was re-enumerated rather than spot-checked. Residual re-opened narrowly and at **Minor** as SEC-12. |
| SEC-11 | **Important** | **Fixed (code half); documentation half re-routed to SEC-06** | `GetClientIp` returns `null` when XFF is present and no trusted proxy is configured, which breaks the Round-3 chain at step 3: the unsafe-but-functional VPC-CIDR allowlist no longer *works*, because resolution fails before the allowlist is consulted. The operator now gets a loud fail-closed 404 instead of a silent allow-all — that removes the incentive which made this Important. "PRE-03 must name both keys, set together, non-overlapping" is real and **not done**; it now sits in SEC-06 at Minor as an operability finding, not an exploit path. |

**Blocking after Round 4**: **nothing.** Phase 2's `🔒 Security gate` is **CLOSED /
passable** on the security axis. Every finding that ever blocked it — SEC-01, SEC-02,
SEC-03 (Round 2), SEC-08, SEC-10, SEC-11 (Rounds 3-4) — is Fixed against the real code
plus, for the first time in this document, an independently reproduced clean build of the
real project.

**Not blocking this gate**: SEC-12 (Minor, new — informational), SEC-09 (Minor, half
closed — the listener is a `devops` item), SEC-04, SEC-05, SEC-06 (now carrying SEC-11's
documentation half), SEC-07, and the pre-existing SEC-P1/P2/P3/P4. The entitlement chain
(BE-004/005/006/007/012) remains blocked at OQ-15(a1)/(a2)/PRE-06 as a *plan* state, which
is not this gate's business — but it is why SEC-P1 stays Critical and why this IP guard is
still the **only** control on `recompute/*`.

**Closing this gate is not a deploy authorisation.** `## Verdict — Round 4` lists what is
out of this gate's scope and still real for a human to track — in particular SEC-P2 and
the PRE-03 two-key requirement.

Nothing pre-existing is claimed as fixed by either round. Two pre-existing Critical
exposures outside Phase 2's task list are recorded under `## Pre-existing — not this
round` so they are not mistaken for closed.

---

## Summary

### Round 4 (re-audit, 2026-09-02)

**Both Round-3 blockers are genuinely fixed, the project genuinely builds, and Phase 2's
`🔒 Security gate` is now closed.** After three rounds of rejecting claimed fixes I want to
be equally plain when a round holds up: this one does.

**SEC-10 — fixed, and I did not take the build on trust.** The pattern is exactly what the
Round-3 fix direction asked for: the `bool` intermediate is gone and
`request.Headers.TryGetValues("X-Forwarded-For", out forwardedValues)` is now the second
operand of the `if` condition itself, so the compiler's "definitely assigned when true"
state flows straight into the branch that reads it. I traced the definite-assignment
question rather than assuming symmetry with `directPeerAddress`: `forwardedValues` has
exactly **one** read (`:226`, `forwardedValues.LastOrDefault()`), and it sits inside
`if (peerIsTrustedProxy)` nested inside the `TryGetValues` true-branch — so every read is
dominated by the assignment, and no new `out` variable was introduced elsewhere. Then I
reproduced the oracle: `-t:Build -restore` exits 0 with zero error lines, and — because a
`Build` can be an incremental no-op that proves nothing — a forced `-t:Rebuild -restore`
also exits 0 with `0 Error(s)`, with `Helper\InternalNetworkAccessGuard.cs` visible in the
captured `csc.exe` command line at the same `/langversion:7.3` Round 3 failed under, zero
`CS0165` anywhere in the log, and `bin/ClassOnlineWeb.dll` written. No warning in the entire
build originates in any `Helper/*.cs` file. My warning count (129 on `Rebuild -restore`)
differs from the reported 124 purely by restore-time `NU19xx` advisories; nothing in the
audited file.

**SEC-11 — fixed, and the important thing is *why* it is fixed, not that a `return null`
appeared.** Round 3's finding was a chain, and the fix breaks it at step 3 rather than
patching step 5. With the allowlist set and the trusted-proxy key unset, every request
behind the real ALB carries XFF, so `anyTrustedProxyConfigured == false` now returns `null`
**before** the allowlist is consulted. That means the VPC-CIDR value which used to be "the
only value that makes PRE-04 work" no longer works either — there is now **no** allowlist
value that turns the misconfiguration into an allow. The operator's experience changes from
"silently allow every authenticated student" to "404 for everyone, immediately, at PRE-04",
which is the fail-closed, diagnosable outcome the finding asked for. The pressure that made
this Important is gone with it.

**The path this round was told to double-check did not break.** Trusted list empty **and
XFF absent** — the ordinary "no proxy in front, direct connection" case — still falls
through to `return directPeer` and resolves the real peer, because the deny is nested
*inside* the `TryGetValues` branch rather than sitting in front of it. I verified this as a
truth table over all three inputs rather than by reading the intent, and the deny fires on
exactly one combination: XFF present **and** no trusted proxy configured.

**SEC-01/02/03 — no regression, verified mechanically rather than assumed.**
`CompassApiController.cs` and `Helper/CsrfHeaderGuard.cs` are **untouched** this round
(worktree equals index for both), and the real file still shows `[HttpPost]` +
`Route("recompute/national-stats")` at `:295-296` with `IsAllowed` then `HasRequiredHeader`
at `:302-303`, and the same pair at `:315-316` for `recompute/status`. `IsInRange`,
`NormalizeAddress` and `AddressesEqual` do not appear in the diff at all; `MatchesEntry`
changed only by gaining the `settingKey` parameter and passing it to the two
`LogMalformedEntry` calls — no matching logic touched, so Round 2's hand-verified CIDR math
carries forward unchanged to both callers.

**SEC-09 follow-up — done and correct.** `IsAllowed` passes `AllowedIpsAppSettingKey`;
`IsTrustedProxy` passes `TrustedProxyCidrsAppSettingKey`; `LogMalformedEntry` formats
whichever it is given. A malformed trusted-proxy entry is no longer misreported under the
allowlist key. The message text still opens with "malformed allowlist entry" for both
paths, which is cosmetically loose, but the actionable part — the key name — is now right.
The listener is still missing, which is the original SEC-09 and stays with `devops`.

**One new Minor finding, and it is the same *shape* as the last three rounds rather than a
new class.** The Round-4 guard keys off `GetConfiguredTrustedProxies().Count > 0` — the
count of *configured* entries, not *usable* ones. So a trusted-proxy list containing only
malformed entries (a typo like `10.0.0.0/8x`) satisfies `Count > 0`, skips the new deny,
matches no peer, and lands back on `return directPeer` = the LB's own private address — the
exact outcome SEC-11 set out to remove, reached by a different door and silent because the
malformed-entry warning has no listener. The same landing spot is reachable two other ways
(a trusted list that does not cover the LB's actual address; a trusted peer that sends no
XFF). This is **SEC-12** and I am rating it **Minor**, consistently with how I scored the
earlier rounds: unlike Round-3's SEC-11 it needs **two** independent config mistakes
(a broken/incomplete trusted-proxy value **and** an `AllowedIPs` that covers the proxy),
and the documents now steer *away* from it — the file's own comment states the non-overlap
rule explicitly. It does not block the gate. It is worth ~3 lines of hardening whenever the
file is next opened: count only entries that parse, and/or deny in `IsAllowed` when the
resolved client address is itself a trusted proxy.

**What is still not done, and is not this gate's to hold:** PRE-03 in the Knowledge
`design.md:869` is **verbatim unchanged** — it still names no key, let alone both, and no
`.config` in the tree contains either key. I checked rather than assumed. That is now
SEC-06 at Minor: with the SEC-11 fix in place the two keys are hard-coupled, and setting
only the allowlist yields a total, silent-to-the-operator outage of `recompute/*` rather
than an exposure. Fail-closed, so not a gate blocker — but PRE-03 must not be attempted
until it names both.

---

> หมายเหตุ: รายละเอียดประวัติการตรวจย้อนหลัง Rounds 1–3 และข้อพบที่ปิดแล้ว (SEC-08, SEC-10, SEC-11) สามารถดูฉบับเต็มได้ที่ Git tag rchive/pre-v3-unify`n