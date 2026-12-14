# PROGRESS.md — ScanDish task tracker

> **Single source of truth for task state.** Read this first. Update it immediately
> after every completed task. Never restart from the beginning; never repeat a task
> marked `done`.

Last updated: **2026-12-14**
Current phase: **Phase 8 — Live services, store & release (BLOCKED on credentials)**
Phase status: **blocked**
Tasks completed in this run: **40 / 40**
Next task: **Phase 8 — stop and request O1–O4 credentials/accounts (task cap reached)**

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

## 1. Active decisions and blockers

### Resolved by product owner (2026-12-04)

| ID | Decision | ADR |
| --- | --- | --- |
| B1 | Provisional 0–8 plan approved with revised ordering; credential work last | ADR-010 |
| B2 | Brand is **ScanDish**; rename CookLens and `recipe` everywhere | ADR-002 |
| B3 | No authentication in v1; anonymous device id + RevenueCat anonymous user | ADR-015 |
| B4 | Do not block on credentials; build against interfaces/mocks until Phase 8 | ADR-016 |
| B5 | Git push verified | — |

### Still open

| ID | Item | Impact | Handling |
| --- | --- | --- | --- |
| O1 | Release keystore and Play Console access | Blocks signed AAB and upload | Phase 8; stop and request exact files when needed |
| O2 | Cloudflare account, Gemini key, KV namespace | Blocks real AI deploy | Phase 8; Worker is built and locally tested in Phase 5 |
| O3 | RevenueCat / AdMob / Firebase project ids | Blocks live billing, ads, telemetry | Phase 8; adapters are built against interfaces in Phase 6 |
| O4 | Final pricing, free-tier limits, licensing sources | Affects paywall/catalogue | Resolve before Phase 3 (catalogue) and Phase 6 (paywall) |

Per `AGENTS.md` §11, stop only when a task genuinely cannot proceed. None of the open
items block Phase 1.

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

Analyzer infos: 60 × `withOpacity`, 2 × `activeColor`, 2 ×
`unnecessary_to_list_in_spreads`, plus 4 related deprecation reports. No errors or
warnings.

Pre-existing working-tree changes found before Phase 0 (preserved, ADR-012):
`analysis_options.yaml`, `pubspec.lock`, and generated Windows/macOS plugin
registrant files.

---

## 3. Phase 0 — Audit & Documentation — done

Goal: understand the repository, document the as-built system and the target, establish
the Git flow. **No application source changes, no UI redesign.**

| ID | Task | Status | Evidence / notes |
| --- | --- | --- | --- |
| P0-01 | Inspect repository, Git history, branches, remote, working tree | done | 23 Dart files, ~5,950 lines; `main` only; remote present |
| P0-02 | Verify Flutter/Dart toolchain and dependencies | done | Flutter 3.47.9, Dart 3.13.7; versions in `ARCHITECTURE.md` §3 |
| P0-03 | Audit architecture, navigation, state, services, data | done | `ARCHITECTURE.md` §§2–6; all services mock; 14 routes |
| P0-04 | Audit theme, typography, components, accessibility | done | `DESIGN.md`; light theme only |
| P0-05 | Establish test and analysis baseline | done | 0 errors / 0 warnings / 68 infos; 1 failing test with root cause |
| P0-06 | Write `AGENTS.md` | done | Created |
| P0-07 | Write `ARCHITECTURE.md`, `DECISIONS.md`, `PRODUCT.md`, `DESIGN.md` | done | Created; 19 ADRs after the v1 decisions |
| P0-08 | Commit docs, create `develop`, merge, push | done | `origin/develop` verified at `ec565de` |

Gate exception (AGENTS.md §4): Phase 0 is documentation-only; the pre-existing test
failure was recorded and scheduled as P1-01. No application source was modified.

---

## 4. Phase 1 — Foundation & Tooling — done

Goal: make the project buildable, testable, correctly branded, correctly identified,
and ready for feature work — without production credentials.

| ID | Task | Status | Notes |
| --- | --- | --- | --- |
| P1-01 | Fix the failing widget test first (splash timer lifecycle) | done | `Timer` cancelled in `dispose`; 3 tests pass (`flutter test`: +3); commit `0a1ec42` |
| P1-02 | Rename brand and package: ScanDish, `package:scandish`, all UI/docs/metadata | done | 26 files; no `CookLens` remains in code; `flutter test` +3; analyze unchanged |
| P1-03 | Android identity + network: `com.aamirdev.scandish`, MainActivity package, label, `INTERNET` in main manifest | done | `flutter build apk --debug` → `√ Built app-debug.apk` (159 MB); commit `387f3e6` |
| P1-04 | Config/env layer (`--dart-define`), `.env`/keystore ignore rules, example config | done | `lib/core/config/app_config.dart`, `.env.example`, `.gitignore`; commit `257328e` + `1dce956` |
| P1-05 | Remove v1 auth flow; anonymous device id, session, entitlement interfaces + mocks | done | `SessionService`, `DeviceIdSource`, `EntitlementSource` + mocks; auth screens/routes removed; onboarding → home; 4 unit tests; commit `7819785` |
| P1-06 | Logging abstraction + global error handling (no PII, no `print`) | done | `AppLogger`, `CrashReporter`, `ErrorWidget.builder` wired in `main`; 2 tests; commits `ff2722e` + `cfd1cfe` |
| P1-07 | Dependency hygiene: remove `flutter_svg`/`cupertino_icons`; justify kept deps | done | Removed both (zero imports); `cached_network_image`/`shimmer` kept with recorded justification; commit `18409bb` |
| P1-08 | Deprecation cleanup: `withOpacity` → `withValues`, `activeColor` → `activeThumbColor` in one isolated commit | done | 54 replacements + ColorScheme fixes + 2 `toList`; analyzer now **0 issues**; commit `deab0af` |
| P1-09 | Verify analyze/test/APK build, update docs/changelog, merge and push | done | See "Phase 1 gate evidence" below |

Exit criteria: green `flutter test`; 0 analyzer errors/warnings; Android debug APK
builds; app opens as ScanDish with no login; docs updated; `develop` pushed.

### Phase 1 gate evidence (2026-12-05, Flutter 3.47.9)

| Command | Result |
| --- | --- |
| `flutter analyze` | **No issues found** (was 68 infos at baseline) |
| `flutter test` | **9 tests, all pass** (3 widget + 4 session + 2 logger) |
| `flutter build apk --debug` | **`√ Built build/app/outputs/flutter-apk/app-debug.apk`** (93 s, cached Gradle) |

- App flow is now splash → onboarding → home; no login/register/forgot screens.
- Brand: `scandish` package, `com.aamirdev.scandish` Android id, "ScanDish" label
  everywhere; zero `CookLens`/`com.example.recipe` references remain.
- Phase 1 commits on `feature/1-foundation`: `0a1ec42` (P1-01), `3f13959` (P1-02),
  `387f3e6` (P1-03), `1dce956` + `257328e` (P1-04), `7819785` (P1-05), `ff2722e`
  (P1-06), `18409bb` (P1-07), `cfd1cfe` + `deab0af` (P1-08), plus this docs commit.

---

## 4b. Phase 2 — UI System & Dark Mode — done

Goal: extract the design system, add dark mode, complete async and
accessibility states, without changing the approved visual identity.

| ID | Task | Status | Notes |
| --- | --- | --- | --- |
| P2-01 | Branch + shared components: extract repeated patterns (section header, pill chip, stat tile) into `lib/core/ui/` | done | `SectionHeader`, `PillChip`, `StatTile`; home/scan/settings/recipe screens refactored; analyze clean, 9 tests pass; commit `1ce4a94` |
| P2-02 | Dark theme: `AppTheme.darkTheme`, `themeMode` provider, settings toggle, contrast checks | done | `AppColors` ThemeExtension (light + warm charcoal dark); `context.appColors` used in all screens; `themeModeProvider` + Settings → Appearance segmented control; `test/dark_theme_test.dart` (5 tests) checks ≥4.5:1; analyze clean, 14 tests pass; commit `4442192` |
| P2-03 | Loading / empty / error / offline states on all async screens | done | `lib/core/ui/state_views.dart` (`LoadingState`, `EmptyState`, `ErrorState`, `AppImage`); wired into home trending/recommended/discover/community, scan result (try/catch + retry), AI chat; image fallbacks cover offline; analyze clean, 14 tests pass |
| P2-04 | Accessibility: semantic labels on icon-only controls, 48 dp targets, 12 px metadata floor, textScaler | done (textScaler partial) | 12 px metadata floor applied (21 sites); 19 tooltips on icon-only buttons; `Semantics` on bottom nav + scanner flash/shutter/gallery; 48 dp favourite targets; textScaler on scanner still uses absolute positions (recorded risk) |
| P2-05 | Impeccable skill audit on rendered screens; fix findings | done | Impeccable skill is **not installed** in this workspace (checked `.claude/`, `.agents/`, `.freebuff/`); audit done against `DESIGN.md` on rendered web screens at 412×915. Findings fixed: dark filled-button text/icon used `onPrimary` (was white on light teal), amber tag switched to `accentOrange` in dark, trending card height reduced, scroll padding added so the chat button does not cover the last row, `errorBuilder` on onboarding image. Home verified in light and dark; onboarding verified in light |
| P2-06 | Phase gate: analyze/test/APK, docs, merge `feature/2-ui-system` → `develop`, push | done | See "Phase 2 gate evidence" below |

---

## 4c. Phase 3 — Catalogue & Persistence — done

Goal: replace hardcoded, unlicensed content and lost-on-restart state with bundled
project-owned content and local storage.

| ID | Task | Status | Notes |
| --- | --- | --- | --- |
| P3-01 | Bundle recipe catalogue JSON + project-owned images | done | `assets/recipes/recipes.json` (6 recipes), `assets/images/recipes/*.jpg` plus scanner/placeholder images; `Recipe` gains `fromJson`/`toJson`/`copyWith`; `RecipeRepository` reads the bundle; ADR-020 records ownership. `test/recipe_service_test.dart` (5 tests) checks data, bundled images, search, favourites and custom recipes |
| P3-02 | Hive persistence: favourites, custom recipes, settings, theme, chat, onboarding flag, device id | done | `lib/core/storage/hive_store.dart` + `hive_keys.dart`; `StoredDeviceIdSource`; providers rebuild services from the store; `main` opens Hive with an in-memory fallback; `flutter pub add hive hive_flutter` (2.2.3 / 1.1.0). `test/persistence_test.dart` (3 tests) |
| P3-03 | Remove every unlicensed remote image URL | done | Recipe cards, recipe detail, onboarding, scanner stand-in, community post images, avatars and the upload cover now use bundled assets or local icons; `AppImage` serves asset and network paths; `grep` for `lh3.googleusercontent` returns nothing in `lib/` |
| P3-04 | Phase gate: analyze/test/APK, docs, merge `feature/3-catalogue-persistence` → `develop`, push | done | See "Phase 3 gate evidence" below |

### Phase 3 gate evidence (2026-12-09, Flutter 3.47.9)

| Command | Result |
| --- | --- |
| `flutter analyze` | **No issues found** |
| `flutter test` | **22 tests, all pass** (5 catalogue, 3 persistence, 5 theme, 3 widget, 4 session, 2 logger) |
| `flutter build apk --debug` | **built `app-debug.apk`** |
| `flutter build web --release` | **√ Built build/web** (used for the rendered check) |

- Rendered check at 412×915: onboarding shows the bundled fridge image; home shows
  the bundled avocado, ramen and Tuscan chicken photos; the icon avatar and the
  tooltip on the notifications button are visible.
- Not verified on a device: first-run onboarding flag across a real app restart
  (Hive boxes did open on web, and the memory store is covered by tests).
- Known issue: the chat button floats over the last row of the home list; content
  scrolls under it.

---

### Phase 2 gate evidence (2026-12-09, Flutter 3.47.9)

| Command | Result |
| --- | --- |
| `flutter analyze` | **No issues found** |
| `flutter test` | **14 tests, all pass** (5 dark-theme/contrast, 3 widget, 4 session, 2 logger) |
| `flutter build apk --debug` | **√ Built build/app/outputs/flutter-apk/app-debug.apk** (49 s) |
| `flutter build web --release` | **√ Built build/web** (used for the rendered audit) |

- Rendered inspection: home screen at 412×915 in light and dark theme; onboarding in
  light theme. Dark theme, appearance control, shared state views and the fixed
  button contrast are visible in those renders.
- Not verified interactively: Settings → Appearance segment tap and the scanner
  control semantics (Flutter web canvas does not expose them to the a11y tree here).
  They are covered by analyzer plus code review only.
- Phase 2 commits: `1ce4a94` (P2-01), `4442192` (P2-02), `fd87035` (P2-03 + P2-04),
  plus the audit-fix and docs commits.

## 4d. Phase 4 — Core product with mocks — done

Goal: a demoable scan → edit ingredients → results → recipe loop and a chef chat,
all against the fake AI. No credentials.

| ID | Task | Status | Notes |
| --- | --- | --- | --- |
| P4-01 | Capture service (camera/gallery) with permission states; wire the scan flow to the fake AI | done | `CaptureService` + `ImagePickerCaptureService` + `FakeCaptureService` (`image_picker` 1.2.4); `CaptureResult` maps denied/unavailable/cancelled/failed; scanner shows progress, dialogs and retry; captured photo is stored in `capturedScanProvider` and shown on the result screen; AI is now the `AiService` interface with `FakeAiService`; dishes map to real catalogue ids; 11 new tests; iOS usage strings added |
| P4-02 | Chef chat uses the scanned ingredients as context | done | `AiService.getChefResponse` takes `ingredients`; `FakeAiService` starts the answer with "I can see X, Y and Z from your scan." and omits it when the list is empty; `ChatNotifier` passes `detectedIngredientsProvider` and stores the trimmed answer; `test/chat_context_test.dart` (5 tests) covers the text and the notifier wiring |
| P4-03 | Offline and retry polish for the scan loop | done | Scan result: honest sample-scan banner with a "Take photo" action, retry on error, empty state for no detected ingredients; scanner: retry action on a failed capture, "Use gallery" fallback when no camera, stale "analyzing" label cleared; 4 new widget tests (`test/scan_result_states_test.dart`) |
| P4-04 | Phase gate: analyze/test/APK, docs, merge, push | done | See "P4 gate evidence" below |

## 4e. Phase 5 — AI Worker (local) — done

Goal: the real AI proxy, validated and quota-limited, running only on this machine.
No deploy, no account and no key until Phase 8.

| ID | Task | Status | Notes |
| --- | --- | --- | --- |
| P5-01 | Worker skeleton with request validation | done | `backend/` Worker, `/health` + `/v1/scan` + `/v1/chat`, device header, body/image/type checks, model-output validation, error shape, 18 tests, ADR-022 |
| P5-02 | Mocked Gemini binding, prompt and exact output schema | done | `src/prompt.js` (system instruction, scan/chat prompt, JSON response schemas), `src/mock_gemini.js` (deterministic stub, same text as the app fake), `AI_MODE=mock` default in `wrangler.toml`, health reports `aiMode`; 11 new tests; live local scan/chat return 200 and spend quota |
| P5-03 | Quota hardening | done | UTC-day rollover by key (no cleanup job), per-device isolation, 48 h KV TTL on writes and refunds, fail-closed on a corrupt count, `resetsAt` in every quota response, `Retry-After` on 429, chat refund test; 7 new tests (`test/quota.test.js`); live 5-then-429 run |
| P5-04 | `wrangler dev --local` end-to-end smoke with the stub model | done | `backend/scripts/smoke.js` (`npm run smoke`): 26 HTTP checks covering health, scan, chat, 401/415/400/405/404 and the 429 with `Retry-After`; fresh device ids per run; exit 1 on failure; ran twice green, and exit 1 against a dead port |
| P5-05 | Phase gate: tests, dry-run, docs, merge, push | done | See "P5 gate evidence" below; zero app-code change, backend 36/36 and 26/26 smoke, dry-run 15.70 KiB |

### P5 gate evidence (2026-12-14, Flutter 3.47.9, Node 24.19.0, wrangler 4.172.1)

| Command | Result |
| --- | --- |
| `cd backend && npm test` | **36 tests, all pass** |
| `cd backend && npx wrangler deploy --dry-run` | bundle **15.70 KiB** (gzip 4.49 KiB); bindings `SCAN_QUOTA`, `DAILY_SCAN_LIMIT`, `AI_MODE="mock"`; no deploy |
| `flutter analyze` | **No issues found** (42 s) |
| `flutter test` | **42 tests, all pass** |
| `git merge feature/5-smoke` | fast-forward-free merge into `develop` |

- Phase 5 changed only `backend/`; the Flutter app is untouched and still green.
- The Worker remains local: no account, no deploy, no key. G21 (non-atomic KV quota)
  stays open and is accepted until abuse appears; it is the only Phase 5 debt item.

### P5-04 evidence (2026-12-09, Node 24.19.0, wrangler 4.172.1)

| Command | Result |
| --- | --- |
| `npm run dev` + `npm run smoke` | **26/26 checks passed** |
| `npm run smoke` again | **26/26 checks passed** — repeatable with fresh device ids |
| `SMOKE_BASE_URL=http://127.0.0.1:8799 npm run smoke` | **exit 1**, "Smoke test could not finish: fetch failed" |

- Check groups: health (4), scan (8), chat (4), validation (6), quota (4).
- Leftover `workerd.exe` processes from the local runs were stopped afterwards; port
  8787 now refuses connections.

### P5-03 evidence (2026-12-09, Node 24.19.0, wrangler 4.172.1)

| Command | Result |
| --- | --- |
| `cd backend && npm test` | **36 tests, all pass** (7 new quota tests) |
| live `POST /v1/scan` ×6 (`quota-check-01`) | `200` five times with `remaining` 4→0, then **429** `QUOTA_EXCEEDED` |
| live second device (`quota-check-02`) | `200`, `remaining` 4 — devices are isolated |
| 429 headers | `HTTP/1.1 429`, `Retry-After: 42970` (seconds to UTC midnight) |
| quota JSON | `{"limit":5,"remaining":N,"resetsAt":"2026-12-10T00:00:00.000Z"}` |

- Not atomic: the KV read-modify-write lets a parallel burst exceed the limit by a few
  calls. Logged as **G21**; accepted until abuse appears.

### P5-02 evidence (2026-12-09, Node 24.19.0, wrangler 4.172.1)

| Command | Result |
| --- | --- |
| `cd backend && npm test` | **29 tests, all pass** (11 new prompt/mock tests) |
| `npx wrangler dev --local` | `AI_MODE ("mock")` loaded; `/health` → `aiConfigured:true, aiMode:"mock"` |
| live `POST /v1/scan` ×2 | `200`, same 3 ingredients, quota `remaining` 4 then 3 |
| live `POST /v1/chat` | `200`, reply names "Roma Tomato, Garlic" and says the values are estimates, quota `remaining` 2 |

- The live run shows the full loop without a key: stub model → validation → quota.
- Scan and chat share one daily budget; this is now written in ADR-022 and the README.

### P5-01 evidence (2026-12-09, Node 24.19.0, wrangler 4.172.1)

| Command | Result |
| --- | --- |
| `cd backend && npm test` | **18 tests, all pass** |
| `npx wrangler deploy --dry-run` | bundle **13.39 KiB**, bindings `SCAN_QUOTA`, `DAILY_SCAN_LIMIT` — no deploy |
| `npx wrangler dev --local` | **Ready on 127.0.0.1:8787**; `/health` → `{ok:true,...,aiConfigured:false}` |
| `curl` smoke | valid scan → `503 AI_UNAVAILABLE`; no device header → `401`; broken JSON → `400`; `GET /v1/scan` → `405` |

- The quota is covered by unit tests (6th call 429, refund after a model failure). The
  live local server cannot show it, because the missing model binding answers 503
  before a scan is counted.
- `npm install` first failed with a network error; a retry succeeded. npm 11 blocked
  the `esbuild`/`workerd` postinstall scripts, but wrangler still bundles and serves.
- Nothing was deployed and no key was created.

## 4f. Phase 6 — Monetization & telemetry (interfaces) — done

Goal: a working paywall, free-tier limit and ad slot against local mocks, plus a
telemetry boundary. No RevenueCat, AdMob or Firebase account.

| ID | Task | Status | Notes |
| --- | --- | --- | --- |
| P6-01 | Entitlement + paywall + scan quota + ad slot + telemetry | done | `EntitlementService`/`MockEntitlementService` persists Pro in Hive; paywall rewritten (real plan ids, restore, subscription sheet, no fake delay text, no emoji); free tier 3 scans/UTC day enforced before the AI call in `scan_result_screen`; `ScanLimitView` instead of results at the cap; `AdBannerSlot` on home/results; `Telemetry` + `LoggingTelemetry` events for scan/chat/paywall; profile stats now real; ADR-023 |
| P6-02 | Phase gate: analyze/test/build, docs, merge, push | done | See "P6 gate evidence" below |

### P6 gate evidence (2026-12-14, Flutter 3.47.9)

| Command | Result |
| --- | --- |
| `flutter analyze` | **No issues found** |
| `flutter test` | **69 tests, all pass** (27 new: 8 entitlement, 8 quota, 3 telemetry, 2 limit view, 3 scan gate, 3 large-text) |
| `flutter build web --release` | **built `build/web`** (used for the rendered check) |
| `flutter build apk --debug` | **built `app-debug.apk`** (assets: 10 font files) |

- Paywall flow: free → purchase (mock, ~0.9 s) → Pro persisted in Hive → unlimited
  scans, ad slot hidden, profile badge; restore reads the stored flag; a returning
  install starts Pro.
- Gating is before the AI call: a capped free user never spends a Worker call, and a
  failed scan is not counted. Premium bypasses the check entirely.
- The free limit is **3/UTC day**, advisory; the Worker's 5/day quota remains the
  backstop (ADR-023). Changing the number is one constant.
- Ads are a labelled placeholder only: no AdMob dependency, no network request, and
  the slot is absent for Pro and never on the scanner or a cooking step.
- Rendered inspection (goldens at 412×915, kept in the workspace docs, not the repo):
  paywall in free and Pro states, and the scan-limit view. The check found and fixed
  a 31 px overflow in the annual plan card (price moved under the title, badge
  scales down); a 2× text-scale pass uses the same flex constraints.
- Fonts were fetched from Google Fonts at runtime, which broke offline first paint
  and blocked golden tests. They are now bundled (ADR-024), weights 400–800, with
  their OFL licence files. `test/premium_large_text_test.dart` pumps the paywall,
  limit view and ad slot at 2× text and asserts no layout exception.
- The font bundle adds ~1.3 MB to the app; no network font request remains for the
  weights the app uses.

## 4g. Phase 7 — Testing, CI & release engineering — done

Goal: a CI pipeline that gates every merge, a signing setup that keeps secrets out of
Git, and a validated bundle. No store upload.

| ID | Task | Status | Notes |
| --- | --- | --- | --- |
| P7-01 | GitHub Actions CI, release signing config, AAB dry run | done | `.github/workflows/ci.yml` with two jobs (app: format/analyze/test/debug APK; worker: tests/dry-run); `android/app/build.gradle.kts` reads `key.properties` when present and falls back to debug signing; `docs/RELEASE.md` documents keystore creation, secrets and the checklist; no secret committed |
| P7-02 | Phase gate: format, analyze, test, builds, docs, merge, push | done | See "P7 gate evidence" below |

### P7 gate evidence (2026-12-14, Flutter 3.47.9)

| Command | Result |
| --- | --- |
| `dart format --set-exit-if-changed lib test` | **clean** (48 files formatted first, then no diff) |
| `flutter analyze` | **No issues found** |
| `flutter test` | **69 tests, all pass** |
| `flutter build apk --debug` | **built `app-debug.apk`** (Phase 6 gate) |
| `flutter build appbundle --debug` | **built `app-debug.aab`** |
| `flutter build appbundle --release` | **built `app-release.aab` (52.7 MB)**, debug-signed fallback (no `key.properties`) |

- CI is not yet observed on GitHub: the workflow is committed but no push has run it.
  The exact same commands pass locally on Flutter 3.47.9.
- Signing stays opt-in: without `android/key.properties` the release build uses the
  debug key, which is fine for local checks and rejected by Play. Phase 8 supplies the
  keystore; the documented CI secrets add signed builds without committing anything.

### P4 gate evidence (2026-12-09, Flutter 3.47.9)

| Command | Result |
| --- | --- |
| `flutter analyze` | **No issues found** |
| `flutter test` | **42 tests, all pass** (4 new scan-result state tests) |
| `flutter build apk --debug` | **built `app-debug.apk`** |
| `flutter build web --release` | **√ Built build/web** |

- The scan loop now covers: capture success, cancel, denied permission, no camera,
  read failure, AI failure with retry, empty AI result, and sample content without a
  photo. All of these except the real OS permission dialog have a test.
- The browser preview refused two attempts in this session, so the new sample banner
  and empty state were **not** viewed in a render. They are covered by widget tests
  that pump the real screen and assert the visible text and the retry behaviour.
- Phase 4 closes **G4 (capture)**. Phase 5 keeps the Worker local; the real key and
  deploy stay in Phase 8.

### P4-02 evidence (2026-12-09)

| Command | Result |
| --- | --- |
| `flutter analyze` | **No issues found** |
| `flutter test` | **38 tests, all pass** (5 new chat-context tests) |

- The chat answer now reads back the detected list, for example: "I can see Roma
  Tomato, Fresh Basil and Garlic from your scan. ...".
- Verified by unit tests and a `ProviderContainer` wiring test. I did not type into
  the chat UI, because Flutter web canvas input is not scriptable here.

### P4-01 evidence (2026-12-09)

| Command | Result |
| --- | --- |
| `flutter analyze` | **No issues found** |
| `flutter test` | **33 tests, all pass** (8 capture, 3 scan flow, 5 catalogue, 3 persistence, 5 theme, 3 widget, 4 session, 2 logger) |
| `flutter build apk --debug` | **built `app-debug.apk`** |
| `flutter build web --release` | **√ Built build/web** |

- Rendered check at 412×915: scanner shows the bundled kitchen photo, white title on
  the top scrim, capture controls and the detected chips; the result screen shows the
  three mapped dishes (Tuscan chicken, tomato soup, basil pasta) and match badges.
- Found and fixed during the check: the bottom navigation overflowed after the 12 px
  label change, so items are now `Expanded` and nav labels are back to the documented
  11 px.
- Not verified: a real camera/gallery pick and the OS permission dialogs. There is no
  device or emulator here; the mapping and error paths are covered by unit tests.

---

## 5. Phase plan (approved 2026-12-04)

Credential-dependent activation is deliberately last. Phases 1–7 must be completable
with interfaces, fakes, and local tooling.

| Phase | Status | Theme | Exit criteria |
| --- | --- | --- | --- |
| 0 | done | Audit & docs | Documentation committed, branches pushed, baseline recorded |
| 1 | done | Foundation & tooling | Green tests; ScanDish identity; Android network/id; config; anonymous session; logging; clean deps |
| 2 | done | UI system & dark mode | Tokens/components; dark theme; loading/empty/error/offline; accessibility; design audit |
| 3 | done | Catalogue & persistence | Bundled project-owned recipe JSON; Hive; favorites/settings/custom recipes; persisted device id; bundled images |
| 4 | done | Core product with mocks | Capture, permission states, scan → match → recipe, chat with scan context, retry and empty states |
| 5 | done | AI Worker (local) | Skeleton, validation, prompt/schema, stub model, hardened quota, green smoke matrix and the gate |
| 6 | done | Monetization & telemetry (interfaces) | Entitlement/paywall via persisted mock; free-tier scan cap; labelled ad slot; telemetry boundary; no live accounts |
| 7 | done | Testing, CI & release engineering | 69 tests; GitHub Actions CI; signing config (no secret committed); debug and release AAB built |
| 8 | blocked | Credentialed integration & launch | Needs O1–O4: keystore/Play access, Cloudflare + Gemini key, RevenueCat/AdMob/Firebase, final prices and limits |

### Phase 2 preview

- Extract design tokens/components from repeated patterns (recipe card, section
  header, pill chip, stat tile).
- Add `darkTheme` + `themeMode` with tested contrast.
- Add missing loading/empty/error/offline states.
- Accessibility: semantic labels, 48 dp targets, 12 px metadata floor, large text.
- Load the Impeccable skill and run its audit on rendered screens.

### Phase 3 preview

- Bundle `assets/recipes/recipes.json` + licensed images with attribution.
- Add Hive and persist favorites, settings, custom recipes, chat, onboarding flag,
  and the anonymous device id.
- Replace hardcoded remote image URLs.

### Phase 4 preview

- Add camera/gallery capture behind a `CaptureService` interface.
- Complete scan → edit ingredients → results → recipe with the fake AI.
- Add offline/error/retry states; make the loop demoable without network.

### Phase 5 preview

- Build `backend/` Cloudflare Worker: request validation, auth-free device quota,
  KV daily limit, Gemini binding, JSON schema validation, tests.
- Local `wrangler dev` only; no deploy or real key.

### Phase 6 preview

- `EntitlementService` (mock free/pro), paywall gating, restore flow.
- `AdService` (no-op + AdMob test ids), `Telemetry` (no-op/console).
- No RevenueCat/Firebase/AdMob accounts required yet.

### Phase 7 preview

- Unit/widget/integration tests for the core loop; golden tests for key screens.
- GitHub Actions: format, analyze, test, build debug APK.
- Release signing via CI secrets (documented, never committed); AAB dry run.

### Phase 8 preview

- Stop and request: Cloudflare account + KV namespace, Gemini API key, RevenueCat
  project + Play service account, AdMob app/unit ids, Firebase project files,
  keystore + Play Console access, final pricing/limits.
- Deploy, activate, verify sandbox purchases, store listing, staged rollout.

---

## 6. Technical debt register

Tracked in `ARCHITECTURE.md` §10. Phase 1 closes: G1 (test), G9 (INTERNET),
G10 (application id/label), G12 (deprecations), G16 (brand), G17 (unused deps).
Phase 2 closes: G11 (dark mode), G18 (states). G19 (responsive) is **partly closed**:
image fallbacks, cards and lists adapt, but the scanner still uses absolute positions.
Phase 3 closes: **G2 (persistence), G13 (images)**. Phase 4 closes **G4 (capture)**.
Phase 5 closes the Worker half of G3/G5–G7 locally and leaves G21 open. Phase 6
closes G7/G8 at the adapter level (mock billing, labelled ad slot, logged telemetry)
and leaves the live SDKs to Phase 8. Phase 7 closes G14, the signing half of G10 and
the rest of G19. Phase 8 closes G15 and activates the live services.

---

## 7. Git log

Branch plan: `main` → `develop` → `feature/1-foundation`.

```
deab0af refactor: replace deprecated withOpacity/activeColor and clean analyzer infos
cfd1cfe refactor: resolve lints in logging abstraction
18409bb chore: remove unused flutter_svg and cupertino_icons dependencies
ff2722e feat: add logging abstraction and global error handling
7819785 feat: replace mock auth with anonymous device-id session and entitlement interface
387f3e6 build: set ScanDish Android identity, add INTERNET permission, update bundle ids
257328e feat: add app config layer and environment example
1dce956 chore: update gitignore for environment secrets and gradle caches
3f13959 refactor: rename brand and package to ScanDish/scandish
0a1ec42 fix: cancel splash navigation timer and repair widget test
<phase 0 baseline>
ec565de docs: sync phase 0 commit log
```

`main` remains untouched since `c8b93b4`. No tags. `develop` is updated by the
phase-1 merge.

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

- Phase 7 is complete. The run stopped at the 40-task cap before Phase 8.
- Phase 8 is blocked on credentials, not on code. Supply O1–O4 (see §1) and resume
  with the Phase 8 checklist in `docs/RELEASE.md`.
- Premium, quota and ads are local mocks behind interfaces; wiring them to live
  services is Phase 8 work and needs credentials.
- Brand is ScanDish; package id is `com.aamirdev.scandish`; no auth in v1.
- Build against interfaces/mocks. Phase 8 is the only place credentials are needed.
- The approved frontend design is preserved; dark mode is Phase 2.
- P1-09 gate evidence is recorded in §4: analyze clean, 9 tests green, APK builds.
