# ARCHITECTURE.md — ScanDish (as built)

> Status: Phase 0 audit — verified 2026-12-04 against commit `c8b93b4` + working tree.
> This document describes **what exists today**, not the target architecture.
> Target gaps are listed in §10 and tracked in `PROGRESS.md`.

---

## 1. Snapshot

| Item | Value |
| --- | --- |
| Product | ScanDish — "ScanDish: Fridge Recipe Scanner" |
| Dart package | `scandish` (rename from `recipe` lands in Phase 1) |
| Android application id | `com.aamirdev.scandish` (Phase 1) |
| Version | `1.0.0+1` |
| Flutter | 3.47.9 stable |
| Dart | 3.13.7 |
| SDK constraint | `^3.11.5` |
| Platforms configured | Android, iOS, Web, Windows, macOS |
| Primary target | Android (per product brief) |
| Dart files | 37 |
| Dart lines | ~8,220 |
| Tests | 69 unit/widget tests across 16 files |
| CI | GitHub Actions (`.github/workflows/ci.yml`) |
| Backend | `backend/` Cloudflare Worker (local; deploy in Phase 8) |

---

## 2. Repository layout

```
ScanDish/
├── android/                  # Android host project
├── ios/                      # iOS host project
├── macos/  web/  windows/    # Desktop/web hosts (not release targets yet)
├── lib/
│   ├── main.dart             # ProviderScope + MaterialApp.router
│   ├── core/
│   │   ├── config/
│   │   │   ├── app_router.dart   # go_router route table
│   │   │   └── app_theme.dart    # light ThemeData + palette constants
│   │   └── services/
│   │       ├── ai_service.dart        # mock scan + mock chat
│   │       ├── auth_service.dart      # mock auth
│   │       ├── community_service.dart # mock feed
│   │       ├── recipe_service.dart    # in-memory recipe catalogue
│   │       ├── storage_service.dart   # mock image upload
│   │       └── providers.dart         # Riverpod providers/notifiers
│   └── features/
│       ├── ai_chat/           ai_chat_screen.dart
│       ├── auth/              login, register, forgot_password
│       ├── home/              home_screen.dart (4 tabs, 1,220 lines)
│       ├── onboarding/        splash, onboarding
│       ├── premium/           premium_screen.dart
│       ├── recipes/           recipe_details, upload_recipe
│       ├── scanner/           scanner_screen, scan_result_screen
│       └── settings/          settings, notifications
├── test/widget_test.dart
├── pubspec.yaml / pubspec.lock
├── analysis_options.yaml
└── README.md
```

`assets/recipes/` (Phase 3) and `backend/` (Phase 5, local Worker) now exist.
`integration_test/` and `.github/` arrive in Phase 7.

---

## 3. Dependency reality

Direct dependencies (from `pubspec.lock`):

| Package | Version | Used? | Notes |
| --- | --- | --- | --- |
| `flutter_riverpod` | 3.3.1 | yes | Service access, tab state, chat, ingredients |
| `go_router` | 17.2.3 | yes | Static route table |
| `google_fonts` | 8.1.0 | yes | Playfair Display + Nunito fetched at runtime |
| `cached_network_image` | 3.4.1 | **no** | Declared, zero imports |
| `shimmer` | 3.0.0 | **no** | Declared, zero imports |
| `flutter_svg` | 2.3.0 | **no** | Declared, zero imports |
| `cupertino_icons` | 1.0.9 | **no** | Declared, zero imports |

Phase 3 added `hive` 2.2.3 and `hive_flutter` 1.1.0 (local persistence, no adapters:
only primitives, string lists and JSON strings are stored). Phase 4 added
`image_picker` 1.2.4, wrapped by `CaptureService` so the UI never imports it.

Target-stack packages **not present**: `firebase_core`,
`firebase_analytics`, `firebase_crashlytics`, `purchases_flutter` (RevenueCat),
`google_mobile_ads`, `camera`, `image_picker`, `http`/`dio`, `flutter_secure_storage`.

The README's "Roadmap" is aspirational; none of those features are implemented.

---

## 4. Application bootstrap and navigation

`lib/main.dart`:

```dart
WidgetsFlutterBinding.ensureInitialized();
runApp(const ProviderScope(child: ScanDishApp()));
```

`ScanDishApp` builds `MaterialApp.router` with:
- `theme: AppTheme.lightTheme`
- `routerConfig: AppRouter.router`
- **no `darkTheme`, no `themeMode`, no localization delegates, no global error widget**

`AppRouter` is a single static `GoRouter` with 14 top-level routes:
`/`, `/onboarding`, `/login`, `/register`, `/forgot-password`, `/home`, `/scanner`,
`/scanner/result`, `/recipe/:id`, `/upload-recipe`, `/ai-chat`, `/premium`,
`/settings`, `/notifications`.

Navigation facts:
- No `redirect` / auth guard. Any route is reachable directly.
- No `ShellRoute` / `StatefulShellRoute`. The bottom bar is hand-built inside
  `HomeScreen` and switches an in-memory `currentTabProvider`.
- `/scanner/result` takes no payload; `ScanResultScreen` re-runs the mock service.
- `/recipe/:id` falls back to `tuscan-creamy-chicken` for a missing id.
- The splash screen always navigates to onboarding after 2.8 s, even for returning users.

---

## 5. State management

Riverpod 3.x is present but used thinly:

| Provider | Type | Holds |
| --- | --- | --- |
| `authServiceProvider` | `Provider<AuthService>` | Mock auth singleton |
| `aiServiceProvider` | `Provider<AIService>` | Mock AI |
| `recipeServiceProvider` | `Provider<RecipeService>` | In-memory recipes |
| `communityServiceProvider` | `Provider<CommunityService>` | In-memory posts |
| `storageServiceProvider` | `Provider<StorageService>` | Mock upload |
| `detectedIngredientsProvider` | `NotifierProvider<List<String>>` | Scanner chips |
| `currentTabProvider` | `NotifierProvider<int>` | Home tab index |
| `chatProvider` | `AsyncNotifierProvider<List<ChatMessage>>` | Chat messages |

Everything else is `StatefulWidget` local state, often with a `FutureBuilder` calling
a service on every rebuild. There are no repositories, no DTO/mapper layer, no
domain models outside the service files, and no persistence.

Known state issues:
- `authServiceProvider` exposes a mutable singleton whose `currentUser` changes do not
  notify Riverpod watchers; the UI only updates because the provider is re-read.
- `FutureBuilder(future: service.call())` creates a new future on each build.
- `Recipe.isFavorited` and `CommunityPost.isLiked` are mutable model fields.
- The mock chat history is lost on app restart.

---

## 6. Data layer (current)

**Phase 3 update:** recipes come from `assets/recipes/recipes.json` (project-owned
content, ADR-020) through `RecipeRepository`; images are bundled assets. Favourites,
custom recipes, settings, chat history, theme mode, onboarding flag and the anonymous
device id live in two Hive boxes (`settings`, `data`). `AIService`, `CommunityService`
and uploads are still mocks.

Before Phase 3, all data was fabricated in memory:

- `RecipeService` seeds 5 recipes in its constructor. `getTrendingRecipes`,
  `getRecommendedRecipes`, `getRecipeById`, `searchRecipes` filter that list.
  `createRecipe` inserts into the list; `toggleFavorite` mutates a field.
- `AIService.scanIngredients()` waits 3 s and returns a fixed `ScanResult`
  (tomato/basil/garlic, three dishes, three sauces, 450 kcal).
- `AIService.getChefResponse()` waits 2 s and returns one of four canned replies
  based on keywords.
- `AuthService` accepts any email with `@` and a 6+ char password; Google and guest
  login fabricate a profile. No tokens, no persistence. **Phase 1 removes this**:
  v1 is anonymous-only (ADR-015), using a locally generated device id and RevenueCat's
  anonymous customer.
- `CommunityService` seeds 3 posts; likes/follows/posts mutate the list.
- `StorageService.uploadImage()` returns a fixed remote URL.

Remote images are Google-hosted `lh3.googleusercontent.com/aida-public/...` URLs
hardcoded across screens. They are not licensed assets and will break if the URLs
expire. `Image.network` is used without `errorBuilder` or a caching wrapper.

### AI Worker (Phase 5, local)

`backend/` is a plain-JavaScript Cloudflare Worker, not part of the Flutter build.

- `src/index.js` maps `env` bindings to `createHandler({kv, gemini, dailyLimit})`.
  The dependencies are injected, so tests run with a memory KV and a fake model.
- Routes: `GET /health`, `POST /v1/scan`, `POST /v1/chat`. Every request needs an
  `x-device-id` header.
- `src/validate.js` owns the limits and checks both the request and the model answer.
  The image type comes from the bytes, not from the declared header alone.
- Quota: KV key `quota:<device>:<UTC day>`, `DAILY_SCAN_LIMIT` per day (5). Validation
  failures are free; a failed model call is refunded. ADR-022 fixes this contract.
- Phase 5 runs only with `wrangler dev --local` and a placeholder KV id. `env.GEMINI`
  is absent, so the Worker answers 503 instead of calling a model.

---

## 7. Theming and UI composition

- One `AppTheme.lightTheme` (Material 3, `useMaterial3: true`).
- Palette, type scale, radii, and component styling are documented in `DESIGN.md`.
- Google Fonts (`Playfair Display`, `Nunito`) are resolved at runtime; first launch
  and offline launches fall back to platform fonts.
- 23 screens/widgets are mostly bespoke `Container` compositions rather than shared
  components. Repeated patterns: recipe card, section heading, pill chip, stat tile.
- No shared spacing/token class; magic numbers are repeated (20 px page padding,
  28/24/20/16/12 radii).
- `withOpacity()` is used throughout (68 analyzer infos, deprecated in current Flutter).
- Dark mode is claimed in the README but **not implemented**.

---

## 8. Testing and analysis baseline

Verified 2026-12-04 on Flutter 3.47.9:

| Check | Command | Result |
| --- | --- | --- |
| Static analysis | `flutter analyze` | **0 errors, 0 warnings, 68 infos** |
| Unit/widget tests | `flutter test` | **1 test, 1 failure** |
| Android debug build | not run in Phase 0 | unknown |

Failure detail (baseline, before P1-01):

```
test/widget_test.dart: app boots into the splash screen
Failed assertion: line 2543 pos 12: '!timersPending'
```

Cause: `SplashScreen.initState` scheduled a 2.8 s `Future.delayed` that could not be
cancelled, and the test ended before it fired. **Fixed in P1-01**: the delay is now a
`Timer` cancelled in `dispose`, and the suite has three tests (splash boot, timer
cancellation, route-table smoke test). `flutter test` passes (+3).

Analyzer infos are all `deprecated_member_use` (`withOpacity`, `activeColor`) plus two
`unnecessary_to_list_in_spreads`. None are errors. Phase 1 clears them in one isolated
commit (owner decision B1(4)).

---

## 9. Platform configuration

### Android
- `namespace` and `applicationId`: `com.aamirdev.scandish` (Phase 1; was
  `com.example.recipe`).
- App label: `ScanDish` (Phase 1; was `recipe`).
- `compileSdk`, `minSdk`, `targetSdk`, `ndkVersion` inherit Flutter defaults.
- Java/Kotlin target: 17.
- Release build signs with the **debug keystore** (`signingConfig = debug`) until a
  release keystore is supplied in Phase 7/8.
- `android/app/src/main/AndroidManifest.xml` gains `INTERNET` in Phase 1. Currently
  only the debug manifest declares it, so release builds cannot use the network.
- No camera, storage, notification, or billing permissions declared yet.
- No `key.properties`, no ProGuard/R8 rules, no AAB configuration.

### iOS
- Display name will be `ScanDish` and bundle id `com.aamirdev.scandish` (Phase 1).
- No privacy usage descriptions (camera, photo library) yet.
- Not a release target for the current roadmap.

### Web / Windows / macOS
- Generated host projects only. Not release targets. `analysis_options.yaml` excludes
  these directories from analysis.

### Secrets
- No secrets are committed today. No `.env` pattern in `.gitignore`, so one could be
  committed accidentally. Add ignore rules before introducing configuration.

---

## 10. Technical gaps (prioritized)

| # | Gap | Impact | Target phase |
| --- | --- | --- | --- |
| G1 | Failing widget test (pending timers) | CI cannot gate merges | 1 |
| G2 | ~~No persistence~~ | Closed in P3-02: Hive stores favourites, custom recipes, settings, chat, theme, onboarding flag, device id | 3 |
| G3 | Services are mocks behind interfaces | `AiService` + `FakeAiService` done (P4-01/02); the Worker exists locally with a stub model (P5-01/02); the app still uses the fake. A `WorkerAiService` client is the Phase 8 wiring task | 8 (live) |
| G4 | ~~No camera / image picker~~ | Closed in P4-01: `CaptureService` with permission states | 4 |
| G5 | ~~No Cloudflare Worker / Gemini proxy~~ | Worker built and tested locally in P5-01–03 (no deploy, no key); real Gemini and deployment in Phase 8 | 8 (deploy) |
| G6 | No account system | Intentional: v1 is anonymous-only (ADR-015) | resolved by design |
| G7 | No billing / RevenueCat | Phase 6 adapter built: `MockEntitlementService` persists the Pro flag and the paywall/restore/gating work. Live revenue needs RevenueCat | 8 (live) |
| G8 | No AdMob, Analytics, Crashlytics | Phase 6 adapters built: labelled ad slot (`AdService`), logged telemetry (`Telemetry`), no network SDKs. Live AdMob/Firebase deferred | 8 (live) |
| G9 | Android release manifest lacks INTERNET | Release build cannot reach network | 1 |
| G10 | Signing | applicationId/label fixed in P1; `build.gradle.kts` reads `key.properties` and `docs/RELEASE.md` documents the keystore. A production keystore is still needed | 8 (keystore) |
| G11 | Light theme only | Dark-mode requirement unmet | 2 |
| G12 | 68 analyzer infos / deprecated APIs | Debt, future breakage | 1 (isolated commit) |
| G13 | ~~Remote unlicensed image URLs~~ | Closed in P3-03: bundled project-owned images only | 3 |
| G14 | ~~No CI/CD or release pipeline~~ | Closed in P7-01: `.github/workflows/ci.yml` gates format/analyze/test/debug APK and Worker tests/dry-run; release builds documented | 7 |
| G15 | No privacy policy / store assets / data deletion | Store rejection risk | 8 |
| G16 | Brand mismatch: ScanDish vs CookLens vs package `recipe` | Confusing identity | **closed in P1-02** |
| G17 | Unused dependencies (`cached_network_image`, `shimmer`, `flutter_svg`, `cupertino_icons`) | Bloat | 1 |
| G18 | No error/empty/offline states on most async screens | Poor resilience | 2 |
| G19 | Hardcoded layout numbers, no responsive breakpoints beyond one `>600` check | Tablet/landscape issues | 2 |
| G20 | No localization setup | English-only | post-MVP |
| G21 | Worker quota uses a KV read-modify-write | Not atomic: parallel bursts can exceed the daily limit by a few calls. Accepted for now; move to a Durable Object per device if abuse appears | 8 (only if abused) |

---

## 11. Architectural direction (target, not yet built)

```
UI (features/)  →  Riverpod notifiers  →  repositories  →  data sources
                                                   ├── Hive (local cache, favorites, settings, device id)
                                                   ├── bundled assets/recipes.json (catalogue)
                                                   ├── Cloudflare Worker → Gemini Flash (scan, chat)
                                                   ├── Cloudflare KV (anonymous device daily quota)
                                                   ├── RevenueCat / Play Billing (anonymous entitlement)
                                                   └── Telemetry adapter (console → Firebase in Phase 8)
```

Identity: no accounts in v1. A generated device id identifies the install for quota
purposes; RevenueCat uses its own anonymous app user id. There is no login screen,
session token, or account-deletion flow in v1 (ADR-015).

Rules for the migration:
- Keep the approved visual identity and route names.
- Introduce one feature at a time behind the existing screen contracts.
- Never call Gemini directly from Flutter.
- Make every new service injectable and fakeable for tests.
- Delete a mock only when its replacement is wired and tested end-to-end.

---

## 12. How to run

```bash
flutter pub get
flutter run                     # requires a connected device/emulator
flutter analyze
flutter test
flutter build apk --debug
```

The app currently needs network access for fonts and images; first launch offline
shows fallback fonts and broken image placeholders.
