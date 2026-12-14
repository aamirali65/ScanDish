# DECISIONS.md — ScanDish decision log

Architecture Decision Records (ADRs). Newest decisions are appended. Never delete an
ADR; supersede it and link the replacement.

Status values: `accepted`, `proposed`, `superseded`, `rejected`.

---

## ADR-001 — Use Flutter, Riverpod, and go_router

- **Date:** pre-existing (observed 2026-12-04)
- **Status:** accepted
- **Context:** The app already ships a Flutter frontend using `flutter_riverpod`
  3.3.1 and `go_router` 17.2.3, with Material 3.
- **Decision:** Keep Flutter as the client framework, Riverpod for state, and
  go_router for navigation.
- **Consequences:** The team must follow Riverpod 3 notifier patterns and typed
  go_router routes. New state must not be added as ad-hoc singleton mutable state.
- **Alternatives rejected:** Provider/Bloc (rewrite cost, no benefit), Navigator 1.0
  (loses deep-link structure).

---

## ADR-002 — Brand is ScanDish; rename all CookLens and `recipe` references

- **Date:** 2026-12-04 (decided); supersedes the earlier "hold" proposal
- **Status:** accepted
- **Context:** The repository and brief say **ScanDish**; the UI, splash, copy, and
  package name said **CookLens** / `recipe`; the Android label was `recipe`.
- **Decision:** The product brand is **ScanDish**. The Play Store name is
  **"ScanDish: Fridge Recipe Scanner"**; the launcher label is **ScanDish**. Rename
  the Dart package to `scandish`, update all imports, UI strings, app titles, iOS and
  web metadata, and documentation. Android application id is
  `com.aamirdev.scandish`.
- **Consequences:** Package imports change from `package:recipe/` to
  `package:scandish/`. Any external integration keyed to the old package id must be
  recreated. No user data exists yet, so there is no migration cost.
- **Alternatives rejected:** Keeping CookLens (conflicts with the brief and repo).

---

## ADR-003 — Preserve the approved frontend; improve incrementally

- **Date:** 2026-12-04
- **Status:** accepted
- **Context:** The brief states the frontend is already built and considered good.
- **Decision:** No redesign. Document the existing system in `DESIGN.md`; make only
  scoped, justified changes (states, accessibility, dark mode, component extraction)
  that preserve layout, palette, typography, and navigation.
- **Consequences:** Agents must read `DESIGN.md` before UI work and must not "improve"
  unrelated screens. Visual regressions are treated as bugs.

---

## ADR-004 — Adopt the stated target stack, implemented incrementally

- **Date:** 2026-12-04
- **Status:** accepted (target), not yet implemented
- **Context:** The brief fixes the stack: Hive, bundled recipe JSON, Gemini Flash via
  Cloudflare Workers, Cloudflare KV daily limits, RevenueCat + Play Billing, AdMob,
  Firebase Analytics/Crashlytics, GitHub Actions.
- **Decision:** Treat this as the target architecture. Implement in phase order,
  behind existing provider boundaries, replacing mocks only when the real path is
  wired and tested.
- **Consequences:** No package substitution without an ADR. Any service that requires
  a paid plan or account creation is a stop condition until credentials are supplied.
- **Cost note:** Cloudflare Workers/KV and Firebase have free tiers, but enabling
  them requires accounts and billing configuration. RevenueCat and AdMob require
  store/app registration. These require user action before Phases 4–6.

---

## ADR-005 — Gemini is called only through the Cloudflare Worker

- **Date:** 2026-12-04
- **Status:** accepted
- **Context:** A Gemini API key embedded in a mobile app is extractable. The brief
  requires Worker-mediated access and KV-based daily limits.
- **Decision:** The Flutter app never holds a Gemini key. It sends authenticated,
  size-limited requests to the Worker. The Worker validates input, enforces quotas,
  calls Gemini Flash, validates the model output shape, and returns a stable JSON
  contract.
- **Consequences:** The app cannot ship AI features until the Worker exists. Worker
  tests must cover auth, validation, quota, timeouts, and malformed model output.

---

## ADR-006 — Keep mock services until each real replacement is verified

- **Date:** 2026-12-04
- **Status:** accepted
- **Context:** `AIService`, `AuthService`, `RecipeService`, `CommunityService`, and
  `StorageService` are in-memory mocks. Deleting them early would break the approved
  UI and remove the only working demo path.
- **Decision:** Introduce real implementations behind the same providers, feature by
  feature. A mock is removed only when the replacement is wired end-to-end and has
  tests.
- **Consequences:** The app remains demoable throughout. Temporary duplication is
  acceptable; unbounded mock growth is not.

---

## ADR-007 — Ship light theme first; add dark mode in Phase 2

- **Date:** 2026-12-04
- **Status:** accepted (temporary)
- **Context:** Only `AppTheme.lightTheme` exists; `MaterialApp` sets no `darkTheme`
  or `themeMode`, despite the README claiming dark mode.
- **Decision:** Phase 0 documents this as a gap. Dark mode is implemented in the
  design-system phase with tested contrast, not by mechanical color inversion.
- **Consequences:** The dark-mode requirement is unmet until Phase 2. No screen may
  hardcode a color that cannot be tokenized later.

---

## ADR-008 — Recipe content must be bundled and licensed

- **Date:** 2026-12-04
- **Status:** accepted
- **Context:** Recipes and images are currently hardcoded in Dart with remote
  Google-hosted image URLs of unknown license.
- **Decision:** Move the catalogue to bundled JSON with explicit license and
  attribution fields. Replace remote URLs with bundled or verifiably licensed assets.
- **Consequences:** No scraping. No unlicensed food photography. Store review and
  legal review are easier. Catalogue updates require an app release unless a remote
  manifest is added later.

---

## ADR-009 — Git flow and commit convention

- **Date:** 2026-12-04
- **Status:** accepted
- **Context:** Only `main` existed; no `develop`, feature branches, tags, or CI.
- **Decision:** Use `main` (release), `develop` (integration), and
  `feature/<phase>-<name>` branches. Conventional Commits. Merge features into
  `develop` after phase checks; merge `develop` into `main` only at release points.
- **Consequences:** Every task is traceable to a commit. Pushes must be real; failed
  pushes are reported, never fabricated.

---

## ADR-010 — Provisional roadmap approved with revised ordering

- **Date:** 2026-12-04 (approved); supersedes the earlier blocker
- **Status:** accepted
- **Context:** The original nine-phase specification was not present in the session.
  The product owner has approved the provisional 0–8 structure with changes.
- **Decision:** Adopt the revised plan in `PROGRESS.md` §5 and `PRODUCT.md` §12:
  1. P1-01 test fix first.
  2. Android `INTERNET` permission in the release manifest in Phase 1.
  3. Real application id `com.aamirdev.scandish` in Phase 1.
  4. `withOpacity`/`activeColor` deprecations fixed in one isolated commit.
  5. Dark mode implemented in the UI phase (Phase 2).
  6. Credential-dependent work (Worker deploy, RevenueCat activation, AdMob,
     Firebase) is last. Everything before it is built against interfaces and mocks.
- **Consequences:** Phases 1–7 must be completable without production credentials.
  Phase 8 is the credentialed integration and launch phase.

---

## ADR-011 — Do not fix application source during Phase 0

- **Date:** 2026-12-04
- **Status:** accepted
- **Context:** Phase 0 explicitly forbids modifying application source or redesigning
  the UI. The baseline test fails and the analyzer reports 68 infos.
- **Decision:** Record both as baseline evidence. Do not touch `lib/`, `test/`, or
  platform source in Phase 0. The failing test is the first task of Phase 1.
- **Consequences:** Phase 0 ends with a known red test; this is documented, not
  hidden. Phase 0's Git gate is satisfied by documentation and branch setup.

---

## ADR-012 — Preserve and commit pre-existing workspace changes

- **Date:** 2026-12-04
- **Status:** accepted
- **Context:** Before Phase 0, the working tree already had modifications:
  `analysis_options.yaml` (analyzer excludes) and `pubspec.lock` (transitive test/meta
  updates). They are not Phase 0 work and must not be discarded.
- **Decision:** Commit them as a separate `chore:` commit on the Phase 0 feature
  branch so the baseline is clean and reproducible. No source behavior changes.
- **Consequences:** History shows the config baseline separately from the docs.

---

## ADR-013 — Nutrition and calorie values are estimates

- **Date:** 2026-12-04
- **Status:** accepted
- **Context:** The app displays calories (e.g. "450 kcal") and the AI returns
  nutrition-like data.
- **Decision:** Every calorie/nutrition surface must label values as estimates and
  must not make medical or dietary guarantees. No health claims in store copy.
- **Consequences:** UI copy and store listing need disclaimers before release.

---

## ADR-014 — Android identity: `com.aamirdev.scandish`

- **Date:** 2026-12-04
- **Status:** accepted
- **Context:** The app used the placeholder `com.example.recipe` and label `recipe`.
  The product owner supplied the production identity.
- **Decision:** Use application id and namespace `com.aamirdev.scandish`; move
  `MainActivity` to the matching Kotlin package. Launcher label `ScanDish`. Keep the
  Flutter default `minSdk`/`targetSdk` until Phase 7, when store requirements and
  plugin minimums are known.
- **Consequences:** The id is permanent once published. Release signing remains a
  Phase 7/8 concern; debug signing is used until a keystore is supplied.

---

## ADR-015 — No authentication in v1

- **Date:** 2026-12-04 (decided); supersedes the "provider TBD" proposal
- **Status:** accepted
- **Context:** The brief did not specify an auth provider, and v1 does not need
  accounts to deliver the core scan-to-recipe loop.
- **Decision:** Ship v1 with **no login, registration, or password reset**. Use an
  anonymous device identity for scan limits and RevenueCat's anonymous app user id.
  Remove the mock login/register/forgot-password screens and `AuthService` from the
  v1 flow. The app opens directly into onboarding, then home.
- **Consequences:**
  - Scan quota is keyed by a stable anonymous device id, generated once and persisted
    locally (Hive in Phase 3; in-memory mock until then).
  - Premium entitlement is read from RevenueCat's anonymous customer info; no account
    linking or cross-device restore in v1.
  - Settings/profile show a local anonymous profile, not an email.
  - Adding accounts later is a new ADR and a migration.
- **Alternatives rejected:** Firebase Auth / Supabase (unnecessary scope, adds
  credentials and account-deletion obligations for v1).

---

## ADR-016 — Credential-independent delivery; credentials only in Phase 8

- **Date:** 2026-12-04
- **Status:** accepted
- **Context:** Cloudflare, Gemini, Firebase, RevenueCat, AdMob, and Play Console
  accounts are not available to the agent. The product owner directed the team not to
  block on them.
- **Decision:** Build and test Phases 1–7 against interfaces, fakes, and local
  emulators:
  - AI: `AiService` interface + deterministic fake; Worker code tested with
    `wrangler dev` and a mocked Gemini binding.
  - Billing: `EntitlementService` interface + mock free/pro implementation;
    RevenueCat adapter behind it.
  - Ads: `AdService` interface + no-op test implementation; AdMob test ids only.
  - Analytics/Crashlytics: `Telemetry` interface + console/no-op implementation.
  - Config: compile-time `--dart-define` values with safe empty defaults.
  Phase 8 is the only phase that requires real credentials, deployment, and store
  activation. At that point, stop and state exactly what to create and where to put it.
- **Consequences:** The full product is demoable and testable before any paid account
  exists. No secret is ever committed. A missing credential cannot break Phases 1–7.

---

## ADR-017 — Configuration via `--dart-define`, never secrets in source

- **Date:** 2026-12-04
- **Status:** accepted
- **Context:** The app needs environment-specific endpoints (Worker URL, ad unit ids,
  RevenueCat public SDK key) without committing secrets.
- **Decision:** Read configuration through a typed `AppConfig` built from
  `String.fromEnvironment`, supplied at build time via `--dart-define` or a local
  `.env`-style script that is git-ignored. Public client keys (RevenueCat SDK key,
  AdMob unit ids) may be compiled in; server secrets (Gemini key, Worker signing
  secret) never enter the Flutter build.
- **Consequences:** Builds without defines use safe mock/no-op defaults and show a
  clear "not configured" state for networked features.

---

## ADR-018 — Use the Impeccable skill for UI work only

- **Date:** 2026-12-04
- **Status:** accepted
- **Context:** The Impeccable skill is installed and available. Loading every skill
  for every task wastes context and encourages unrelated changes.
- **Decision:** Load Impeccable when a task changes or audits UI/UX. Do not load it
  for backend, persistence, or CI-only tasks. Verify its instructions at load time;
  never claim it was used when it was not.
- **Consequences:** UI phases get a design-quality gate; backend phases stay focused.

---

## ADR-019 — Documentation is part of the definition of done

- **Date:** 2026-12-04
- **Status:** accepted
- **Context:** The project needs continuity across sessions and agents.
- **Decision:** A task is not done until `PROGRESS.md` reflects it and any changed
  architecture/decision is recorded. User-visible changes update `CHANGELOG.md`.
- **Consequences:** Slightly higher per-task overhead, dramatically better continuity.

---

## ADR-020 — Bundled catalogue is project-owned content

- **Date:** 2026-12-09
- **Status:** accepted
- **Context:** ADR-008 requires a recorded license for every recipe and image. No
  third-party licensed source was supplied (open product question 7, `PROGRESS.md` O4).
  The remote Google-hosted image URLs already in the app have no recorded license.
- **Decision:** The bundled catalogue in `assets/recipes/recipes.json` is
  **project-owned content**. The recipe text was written for ScanDish, and the food
  images were generated for ScanDish. No third-party recipe text, photography or
  scraped content is bundled. The catalogue file records this in its `license` field,
  and `DESIGN.md` documents the image style.
- **Consequences:** ScanDish can ship the catalogue without a per-image license file.
  If third-party recipes or photos are added later, they need their own recorded
  license and attribution before release, and this ADR must be superseded.
- **Alternatives rejected:** Shipping with the unlicensed remote URLs (legal risk,
  breaks offline); blocking Phase 3 until a source is supplied (product owner said
  continue).

---

## ADR-021 — Capture uses image_picker behind a service interface

- **Date:** 2026-12-09
- **Status:** accepted
- **Context:** The scan flow needs a real camera and gallery pick, but the UI must
  stay testable and the build must work on web for design checks. Declaring the
  `CAMERA` permission in the manifest would make the plugin's camera intent depend on
  a runtime grant that the plugin does not request itself.
- **Decision:** Use `image_picker` 1.2.4 behind `CaptureService`
  (`ImagePickerCaptureService`, plus `FakeCaptureService` for tests). Return photo
  bytes so the preview works on every platform with `Image.memory`. Do **not** declare
  `CAMERA` in the Android manifest; the picker uses the system camera app. Add iOS
  camera and photo-library usage strings. Map plugin error codes to user-facing
  states (denied, unavailable, failed) in one place.
- **Consequences:** No second permission package is needed for v1. If ScanDish later
  needs an in-app camera preview, that needs `camera` plus a runtime permission
  request, an ADR, and a manifest change.

---

## ADR-022 — Worker request contract, limits and quota policy

- **Date:** 2026-12-09
- **Status:** accepted
- **Context:** Phase 5 builds the AI proxy before any account, key or deployment exists.
  The Flutter client needs one stable contract, and the Worker must protect the free
  Gemini quota from abuse and from oversized or malformed images.
- **Decision:**
  - Two POST routes, `/v1/scan` (`{image:{mimeType,data}}`) and `/v1/chat`
    (`{message,ingredients?}`), plus `GET /health`. Every request needs an
    `x-device-id` header of 8–64 letters, digits or dashes.
  - The Worker sniffs the image bytes and rejects a declared type that does not match.
    Limits: 6 MB body, 4 MB image, 30 ingredients, 1000-character chat message.
  - The per-device daily quota lives in KV (`quota:<device>:<UTC day>`, 5 calls per
    day by default, `DAILY_SCAN_LIMIT` variable). Validation failures cost nothing;
    a failed model call is refunded. Scan and chat share the same daily budget, so
    5 total AI calls is the free allowance. Ask the product owner before changing
    that split.
  - Model output is untrusted: the Worker validates and normalises it, and answers
    `502 AI_INVALID_OUTPUT` instead of passing partial data to the app.
  - Quota state: key `quota:<device>:<UTC day>` with a 48 h TTL, so the counter resets
    by key and needs no cleanup job. A corrupt stored value fails closed (429).
    Success responses carry `{limit, remaining, resetsAt}`; a 429 also sends
    `Retry-After` with the seconds until UTC midnight. KV read-modify-write is not
    atomic, so a parallel burst can exceed the limit by a few calls (debt G21).
  - Every error uses `{error:{code,message}}`, so the client switches on `code`.
  - Dependencies are injected (`createHandler({kv, gemini, dailyLimit})`), so tests
    use a memory KV and a fake model, and the Worker runs with `wrangler dev --local`.
- **Consequences:** Phase 6 can build the client against this contract with a fake
  HTTP layer. Phase 8 adds the real KV id and Gemini binding; no key is needed now.
  The quota is per device, so a reinstalled app gets a new allowance until accounts
  exist (ADR-015).

---

## ADR-023 — Provisional free-tier limits and local monetization adapters

- **Date:** 2026-12-14
- **Status:** accepted (provisional)
- **Context:** PRODUCT.md leaves the free-tier limits open (FR-S7 "TBD", open item O4)
  and Phase 6 must make the paywall demoable without RevenueCat, AdMob or Firebase.
- **Decision:**
  - Free plan: **3 AI scans per UTC day**. The client counts them locally and blocks
    the AI call when the allowance is gone; the Worker's 5-call daily quota (ADR-022)
    stays the authoritative backstop. Pro removes the client cap.
  - `EntitlementService` is a mock that persists a `premiumActive` flag in Hive and
    flips the same session premium flag a real purchase would. No money moves, no
    network call, no RevenueCat key. Restore reads the persisted flag.
  - Free users get a clearly labelled ad placeholder (`AdBannerSlot`). It sends no ad
    request and never covers the scanner or a cooking step. `AdService` exposes the
    Google test unit ids from `AppConfig` for Phase 8.
  - `Telemetry` logs coarse events through `AppLogger`; release builds are silent.
    Properties are limited to counts, plan ids and outcomes, never device ids, user
    text or image data.
  - Prices stay UI placeholders until the Play Console price points exist (FR-P6).
- **Consequences:** Phase 8 must replace `MockEntitlementService` with RevenueCat,
  `TestAdService` with a real AdMob banner, and `LoggingTelemetry` with Firebase.
  The final free limit (3 vs 5 vs another number) is still a product decision (O4);
  changing it is a one-line change in `ScanQuotaService.freeDailyLimit`.


---

## ADR-024 — Bundle the OFL brand fonts instead of fetching at runtime

- **Date:** 2026-12-14
- **Status:** accepted
- **Context:** `google_fonts` downloads Nunito and Playfair Display from
  `fonts.gstatic.com` on first use. That made the first paint depend on a third-party
  request, broke text rendering offline, and made widget goldens impossible (the test
  binding blocks HTTP and `allowRuntimeFetching = false` throws when no asset exists).
- **Decision:** Bundle static instances of the required weights under `assets/fonts/`:
  Nunito 400/500/600/700/800 and Playfair Display 400/600/700/800. The files are
  generated from the upstream variable fonts with `fonttools varLib.instancer` and
  keep their OFL licences (`Nunito-OFL.txt`, `PlayfairDisplay-OFL.txt`). `google_fonts`
  finds assets by filename before any network request, so call sites stay unchanged.
- **Consequences:** The app renders brand type offline and from the first frame. The
  binary grows by about 1.3 MB. A new weight needs its TTF added; otherwise
  `google_fonts` falls back to the network in debug and to the default family in
  tests. No font may be added without its licence file.


---

## ADR-025 — CI gates merges; release signing stays local until Phase 8

- **Date:** 2026-12-14
- **Status:** accepted
- **Context:** Phase 7 needs merge protection and a repeatable release build, but no
  Play Console account or keystore exists yet. Committing a keystore or its passwords
  is forbidden (AGENTS.md §5).
- **Decision:**
  - `.github/workflows/ci.yml` has two jobs: the app (format with
    `--set-exit-if-changed`, analyze, test, debug APK + artifact) and the Worker
    (`npm ci`, tests, `wrangler deploy --dry-run`). Both run with `permissions:
    contents: read` and no secrets.
  - `android/app/build.gradle.kts` loads `android/key.properties` only when the file
    exists. A missing file selects the debug signing config so `--release` builds run
    locally; Play rejects those uploads, which is intentional.
  - `docs/RELEASE.md` is the single source for keystore creation, the properties
    template, CI secret names and the release checklist.
- **Consequences:** Merges are verified by CI once the workflow runs on GitHub. The
  first signed build, and any upload, waits for the Phase 8 keystore and Play access.
  CI signing will need the base64 keystore secrets listed in `docs/RELEASE.md`.

