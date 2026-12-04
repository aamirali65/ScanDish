# PROGRESS.md — ScanDish task tracker

> **Single source of truth for task state.** Read this first. Update it immediately
> after every completed task. Never restart from the beginning; never repeat a task
> marked `done`.

Last updated: **2026-12-04**
Current phase: **Phase 0 — Audit & Documentation**
Phase status: **done**
Tasks completed in this run: **8 / 40**
Next task: **Phase 1, P1-01 — fix the failing widget test** (blocked by B1 until the
original roadmap is supplied or the provisional plan is approved)

---

## 0. Session start protocol

1. Read this file.
2. Find the first task not marked `done`.
3. Read `AGENTS.md` and the relevant docs/skills.
4. Inspect the code before editing.
5. Implement, verify, commit, update this file.
6. If a stop condition applies, record it and stop.

Status legend: `todo` · `in-progress` · `done` · `blocked` · `deferred`.

---

## 1. Active blockers

| ID | Blocker | Impact | Action required |
| --- | --- | --- | --- |
| B1 | The detailed nine-phase roadmap referenced by the brief is **not present in this session**. Only the stack, goals, and Phase 0–8 count were supplied. | Phase 1 scope cannot be confirmed without inventing acceptance criteria. | Supply the original roadmap text, or approve the provisional structure in §5. |
| B2 | Brand is unresolved: ScanDish vs CookLens vs package `recipe`. | Blocks store assets, app label, package id, legal docs. | Product owner decision (ADR-002). |
| B3 | Authentication provider unspecified. | Blocks Phase 5 implementation. | Confirm provider (ADR-015). |
| B4 | Cloudflare, Gemini, Firebase, RevenueCat, AdMob, Play Console accounts/credentials not available. | Blocks Phases 4–6 and release. | Provide credentials/accounts when those phases start. |
| B5 | ~~Git push credentials may be unavailable.~~ **Resolved.** | Phase 0 push requirement. | `develop` pushed and verified at `15af30c`. |

Per `AGENTS.md` §11, work stops at the first blocker that prevents a task from being
completed correctly. B1 blocks Phase 1, not Phase 0.

---

## 2. Baseline evidence (Phase 0)

Environment:

- Flutter 3.47.9 stable, Dart 3.13.7, Windows x64.
- Git remote: `origin https://github.com/aamirali65/ScanDish.git`.
- Branches at audit: `main` only. Latest commit `c8b93b4 Update README.md`.
- No tags, no `.github/`, no `CHANGELOG.md`, no `LICENSE` file.

Commands and actual results (2026-12-04):

| Command | Result |
| --- | --- |
| `flutter --version` | Flutter 3.47.9 / Dart 3.13.7 |
| `flutter analyze` | **0 errors, 0 warnings, 68 infos** (exit 1 because infos exist) |
| `flutter test` | **1 test, 1 failure** — `!timersPending` from SplashScreen |
| `flutter build apk` | not run in Phase 0 (no native changes) |

Analyzer infos: 66 × `deprecated_member_use` (`withOpacity`, `activeColor`),
2 × `unnecessary_to_list_in_spreads`. No errors or warnings.

Pre-existing working-tree changes found before Phase 0 (preserved, ADR-012):
`analysis_options.yaml`, `pubspec.lock`, and generated Windows/macOS plugin
registrant files.

---

## 3. Phase 0 — Audit & Documentation

Goal: understand the repository, document the as-built system and the target, establish
the Git flow. **No application source changes, no UI redesign.**

| ID | Task | Status | Evidence / notes |
| --- | --- | --- | --- |
| P0-01 | Inspect repository, Git history, branches, remote, working tree | done | 23 Dart files, ~5,950 lines; `main` only; remote present; 6 pre-existing modified files |
| P0-02 | Verify Flutter/Dart toolchain and direct/transitive dependencies | done | Flutter 3.47.9, Dart 3.13.7; versions recorded in `ARCHITECTURE.md` §3 |
| P0-03 | Audit architecture, navigation, state, services, data sources | done | `ARCHITECTURE.md` §§2–6; all services are mocks; 14 routes; no auth guard |
| P0-04 | Audit theme, typography, components, screens, accessibility | done | `DESIGN.md`; light theme only; palette/type/radii documented |
| P0-05 | Establish test and analysis baseline | done | 0 errors/0 warnings/68 infos; 1 failing widget test with root cause |
| P0-06 | Write `AGENTS.md` (permanent engineering rules) | done | Created |
| P0-07 | Write `ARCHITECTURE.md`, `DECISIONS.md`, `PRODUCT.md`, `DESIGN.md` | done | Created; 17 ADRs |
| P0-08 | Commit docs, create `develop` + feature branch, merge, push | done | 3 commits; merge `15af30c`; `origin/develop` verified equal to local |

Attempts: all Phase 0 tasks completed on the first attempt. P0-08 push emitted
PowerShell `NativeCommandError` noise on the remote's stderr banner, but the push
succeeded and was verified with `git ls-remote`.

Files created in Phase 0:

- `AGENTS.md`
- `PROGRESS.md`
- `ARCHITECTURE.md`
- `DECISIONS.md`
- `PRODUCT.md`
- `DESIGN.md`
- `CHANGELOG.md`

Files intentionally **not** modified: everything under `lib/`, `test/`, `android/`,
`ios/`, `web/`, `windows/`, `macos/`, and `pubspec.yaml`.

---

## 4. Phase 0 exit checklist

- [x] Repository inspected end to end.
- [x] Toolchain and dependency versions verified from `pubspec.lock`.
- [x] Existing architecture, navigation, state, and data documented.
- [x] Existing design system documented without redesign.
- [x] Baseline test/analyze results recorded, including the failure.
- [x] Permanent agent instructions written.
- [x] Decisions and reasons recorded.
- [x] Product requirements and open questions recorded.
- [x] Provisional 0–8 roadmap recorded.
- [x] Documentation committed with Conventional Commits.
- [x] `develop` branch created from `main`.
- [x] Feature branch merged into `develop` and pushed.

Phase 0 is **done**.

**Gate exception (AGENTS.md §4):** Phase 0 is documentation-only. The single
pre-existing widget-test failure is recorded in §2 and scheduled as P1-01; no
application source was modified. `flutter analyze` remains 0 errors / 0 warnings.

---

## 5. Provisional phase plan (Phase 1–8)

> **Provisional.** The original nine-phase specification was not included in this
> session (B1). This plan is derived from the supplied stack and requirements. Do not
> start Phase 1 until it is confirmed or the original roadmap is supplied.

| Phase | Status | Theme | Exit criteria (provisional) |
| --- | --- | --- | --- |
| 0 | done | Audit & docs | Docs committed, branches pushed, baseline recorded |
| 1 | blocked (B1) | Foundation & tooling | Green `flutter test`; secrets/env config; INTERNET permission; unused deps resolved; error/logging layer; auth state notifier; brand decision applied |
| 2 | todo | Design system & UX polish | Tokens extracted; dark theme; shared components; loading/empty/error/offline states; accessibility fixes; Impeccable audit |
| 3 | todo | Catalogue & persistence | Licensed bundled recipe JSON; Hive initialized; favorites/settings/chat/custom recipes persist; image assets bundled |
| 4 | todo | Scan & AI backend | Camera/gallery; Cloudflare Worker + Gemini Flash; KV daily quota; real scan results; Worker tests |
| 5 | todo | Auth & premium | Real auth + session (provider TBD); RevenueCat + Play Billing; entitlement gates; restore purchases |
| 6 | todo | Monetization & observability | AdMob for free users; Analytics events; Crashlytics; consent |
| 7 | todo | Testing, CI & release engineering | Test pyramid; GitHub Actions; signing; AAB; versioning; 0 analyzer issues |
| 8 | todo | Store readiness & launch | Store listing; privacy policy; data safety; account deletion; staged rollout |

### Provisional Phase 1 task list (do not start until B1 clears)

| ID | Task | Status |
| --- | --- | --- |
| P1-01 | Fix the failing widget test (settle/inject the splash timer) and add a router smoke test | todo |
| P1-02 | Add `.env`/keystore ignore rules and a typed app-config layer; add `INTERNET` permission to the main manifest | todo |
| P1-03 | Remove or justify unused dependencies (`cached_network_image`, `shimmer`, `flutter_svg`, `cupertino_icons`) | todo |
| P1-04 | Add a logging/error-reporting abstraction and a global error widget | todo |
| P1-05 | Replace mutable `AuthService` singleton reads with a Riverpod `Notifier`/`AsyncNotifier` auth state | todo |
| P1-06 | Add route-guard scaffolding and persisted onboarding/session flags | todo |
| P1-07 | Apply the brand decision (app label, iOS display name, copy) | blocked (B2) |
| P1-08 | Set a real Android application id and remove debug signing from release | blocked (B2/B4) |

---

## 6. Technical debt register

Tracked in `ARCHITECTURE.md` §10 (G1–G20). Highest priority:

1. G1 failing test → Phase 1.
2. G9 missing INTERNET permission → Phase 1.
3. G2 no persistence → Phase 3.
4. G3/G4/G5 mock AI and no camera/Worker → Phase 4.
5. G6/G7 no real auth or billing → Phase 5.
6. G10 placeholder Android identity/signing → Phase 7.
7. G11/G12/G18 dark mode, deprecations, state coverage → Phase 2.
8. G13 unlicensed remote images → Phase 3.

---

## 7. Git log for this run

Branch plan: `main` → `develop` → `feature/0-project-bootstrap`.

| Step | Command | Result |
| --- | --- | --- |
| Inspect | `git status`, `git branch -a`, `git log`, `git remote -v` | `main` only; remote present; 6 pre-existing modified files |
| Branch | `git checkout -b develop` then `git checkout -b feature/0-project-bootstrap` | Branches created from `main` |
| Chore commit | `git commit -m "chore: refresh analyzer excludes and lockfile for Flutter 3.47"` | `bdd7956` |
| Docs commit | `git commit -m "docs: establish ScanDish engineering and product baseline"` | `861792a` |
| Merge | `git merge --no-ff feature/0-project-bootstrap` | `15af30c` (no conflicts) |
| Push | `git push -u origin develop` | New branch pushed; tracking set |
| Verify | `git ls-remote --heads origin develop` | `15af30c…` = local `develop` |

Commit log for this run:

```
e88ed9c docs: clarify phase 0 test-gate exception
57ff81b docs: record phase 0 completion and git evidence
15af30c merge: phase 0 project bootstrap
861792a docs: establish ScanDish engineering and product baseline
bdd7956 chore: refresh analyzer excludes and lockfile for Flutter 3.47
c8b93b4 Update README.md
bc67b40 frontend done
```

(Tracker-only commits made after this log are not listed; `git log` is authoritative.)

Branches: `main` (unchanged), `develop` (pushed), `feature/0-project-bootstrap`
(local, merged). No tags. `main` was intentionally not merged or pushed.

---

## 8. Phase report template

```
Phase N — <name> — <done|blocked>
Completed: ...
Files: ...
Tests: <command> → <actual result>
Git: <branch/commits/merge/push>
Issues: ...
Next: Phase N+1, task <ID>
```

---

## 9. Resume notes

- Phase 0 is complete and pushed. `develop` is the working integration branch.
- **Do not start Phase 1** until B1 is resolved: the original nine-phase roadmap was
  not present in this session. Approve the provisional plan in §5 or supply the text.
- Do not modify app source until Phase 1 is approved.
- The baseline test failure is expected and documented; do not "fix" it silently.
- The brand and auth-provider questions are product decisions, not engineering guesses.
