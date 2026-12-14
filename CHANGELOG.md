# Changelog

All notable changes to ScanDish are documented here.
Format: [Keep a Changelog](https://keepachangelog.com/en/1.1.0/).
Versioning: [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Added
- **Phase 7 CI and release engineering:**
  - GitHub Actions workflow with two jobs: app (format, analyze, test, debug APK
    artifact) and Worker (tests, `wrangler deploy --dry-run`). No secrets required.
  - Release signing reads `android/key.properties` when it exists and falls back to
    the debug key for local checks; the keystore and properties stay gitignored.
  - `docs/RELEASE.md` covers versioning, keystore creation, CI signing secrets,
    build outputs and the pre-release checklist.
  - `README.md` rewritten to match the shipped app, its structure and its docs.
- **Phase 6 monetization and telemetry (local adapters):**
  - A working paywall: monthly/annual plan selection, a mock purchase that persists
    the Pro flag on the device, restore, and a subscription-details sheet. No payment
    is taken and no RevenueCat key is needed yet.
  - Free plan limited to 3 AI scans per UTC day, enforced before the AI call; Pro is
    unlimited. A clear "limit reached" screen offers the upgrade or a restore.
  - A labelled ad slot for free users on home and scan results; it makes no ad
    request, and Pro users and the scanner never show it.
  - Coarse telemetry events (scan, chat, paywall, purchase) behind a `Telemetry`
    interface that logs in debug and is silent in release.
  - Profile stats now show real saved/uploaded/scan counts instead of fixed numbers.
- **Bundled brand fonts:** Nunito and Playfair Display now ship in `assets/fonts/`
  under the OFL, so text renders offline and from the first frame instead of being
  downloaded from Google Fonts.
- Phase 0 project documentation: `AGENTS.md`, `PROGRESS.md`, `ARCHITECTURE.md`,
  `DECISIONS.md`, `PRODUCT.md`, and `DESIGN.md`.
- Documented as-built architecture, design system, technical debt register, and
  provisional Phase 0–8 roadmap.
- **Phase 1 foundation:**
  - Anonymous device-id session (no accounts in v1, ADR-015). The app now opens
    straight into onboarding → home; the profile shows an anonymous device label.
  - `AppConfig` compile-time configuration layer (`--dart-define`) with safe mock
    defaults; no secrets in source (ADR-017).
  - `AppLogger` / `CrashReporter` abstractions with global error handling wired at
    app start; no-op release sinks ready for Firebase in Phase 8.
  - Android identity: application id `com.aamirdev.scandish`, `INTERNET` permission
    in the release manifest (ADR-014).
- **Phase 4 capture and scan flow:**
  - Camera and gallery capture behind a `CaptureService` interface, with clear
    states for cancel, denied permission, no camera and read failure.
  - The scanner shows capture progress, an explanatory dialog with retry when
    access is off, and the captured photo as the scanner background.
  - The result screen shows the captured photo, passes it to the AI boundary and
    opens the matching bundled recipe for each suggested dish.
  - The AI is now a `AiService` interface with a deterministic `FakeAiService`, so
    the whole loop works offline and is ready for the Phase 5 Worker.
  - Chef chat answers now mention the ingredients from your last scan.
  - Scan results say clearly when they show sample data, offer a retry when the
    scan fails, and explain what to do when no ingredients are found.
    - A failed capture offers a retry, and a device without a camera offers the
    gallery instead.
- **Phase 5 AI Worker (local only):**
  - `backend/` Cloudflare Worker with `/health`, `/v1/scan` and `/v1/chat`.
  - Request validation: device header, JSON body, size limits, base64 and real
    image-type check, plus validation of the model answer.
  - Per-device daily quota in KV, shared by scans and chat; invalid requests and
    failed model calls do not spend a call.
  - The quota resets at UTC midnight, stays separate per device, expires from KV by
    itself, returns `resetsAt`, and answers 429 with `Retry-After`.
  - A deterministic stub model (`AI_MODE=mock`) plus the Gemini prompt and JSON
    response schema, so the whole scan and chat loop runs locally without a key.
  - 36 backend tests, a local `wrangler dev` run, and `npm run smoke` — 26 live
    HTTP checks over health, scan, chat, validation and the 429 quota answer. No
    deploy and no key yet.
- **Phase 3 catalogue and persistence:**
  - Bundled recipe catalogue (`assets/recipes/recipes.json`, 6 project-owned
    recipes) with generated food images; every image is now a bundled asset.
  - Hive persistence for favourites, custom recipes, diet/allergy/notification
    settings, chat history, the theme choice, the onboarding flag and the anonymous
    device id.
  - Splash skips onboarding for returning users.
  - Local icon avatars replace the unlicensed remote profile and community images.
- **Phase 2 UI system:**
  - Dark theme with a warm charcoal palette, wired through an `AppColors` theme
    extension, plus a Settings → Appearance control (System / Light / Dark).
  - Shared components: `SectionHeader`, `PillChip`, `StatTile`.
  - Shared async states: `LoadingState`, `EmptyState`, `ErrorState` (with retry) and
    `AppImage` (placeholder while loading, neutral fallback on failure).
  - Empty, error and retry states on home, discover, community, scan results and the
    AI chat.
  - Accessibility: 12 px metadata floor, tooltips and semantic labels on icon-only
    controls, button roles for bottom navigation and scanner controls, 48 dp
    favourite targets.

### Changed
- Home, discover, community, scan results and chat now render explicit loading,
  empty and error states instead of a spinner that never ends.
- Trending card height and content padding were tightened so cards no longer carry
  empty space and the chat button does not cover the last list row.
- **Rebranded to ScanDish** (ADR-002): Dart package `recipe` → `scandish`, app
  label and store name "ScanDish", all UI copy, and platform metadata updated.
- Replaced the mock login/register/forgot-password flow with the anonymous session.
  The login/register/forgot routes now render the home screen for deep-link safety.
- Replaced deprecated `Color.withOpacity` with `Color.withValues` and
  `SwitchListTile.activeColor` with `activeThumbColor`; analyzer reports zero
  issues.
- Fixed the failing widget test: the splash navigation timer is now cancellable and
  the suite has three widget tests plus a route-table smoke test.
- Bottom navigation items now share the available width, so all five stay visible
  with larger system text.
- Recipe cards, details, onboarding, scanner, community and avatars now load bundled
  assets instead of third-party URLs; `AppImage` handles both asset and network paths
  with loading and error fallbacks.
- Settings now saves real values and restores them on the next visit; the theme mode
  is restored on start-up.
- Removed unused dependencies `flutter_svg` and `cupertino_icons`; kept
  `cached_network_image` and `shimmer` for the upcoming image and skeleton work.
- Added analyzer excludes for generated/platform directories and refreshed the
  lockfile for the current Flutter SDK.

### Fixed
- Widget test no longer fails on the splash screen's pending timer.
- Android release builds can now use the network (manifest permission added).
- Known baseline issues are recorded in `PROGRESS.md` and `ARCHITECTURE.md` §10
  (no persistence, mock-only services, remote image URLs, no CI).

### Removed
- Mock authentication screens and service (v1 is anonymous-only, ADR-015).

### Security
- Documented the secret-handling policy: no API keys in Flutter source; Gemini is
  accessed only through a Cloudflare Worker.
- Added `.gitignore` rules for `.env`, keystores, and platform credential files.

## [1.0.0] - 2026-11-xx

### Added
- Initial Flutter frontend: splash, onboarding, mock auth, home dashboard, discover,
  community, profile, scanner, scan results, recipe details, recipe upload, AI chat,
  premium paywall, settings, and notifications.
- Light Material 3 theme with Playfair Display + Nunito and the Japandi palette.

> Note: the 1.0.0 entry describes the pre-existing frontend. No production backend,
> persistence, billing, analytics, or release pipeline exists yet.
