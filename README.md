# ScanDish

ScanDish turns a photo of what is in your kitchen into recipe suggestions. Take or
pick a photo, review and edit the detected ingredients, and get dishes from a bundled
catalogue with cooking steps and a chef chat that knows what you scanned.

Android-first Flutter app (package `scandish`, application id
`com.aamirdev.scandish`). Gemini-backed AI runs behind a Cloudflare Worker; the app
never holds an API key.

---

## Features

- Photo scan with camera or gallery, ingredient review and correction
- Dish suggestions from a bundled, licensed recipe catalogue
- Recipe detail with ingredients, steps and estimated nutrition
- Chef chat with the scanned ingredients as context
- Favourites, custom recipes, theme and onboarding persisted on the device
- Anonymous device profile — no account, no email
- Free plan with a daily scan allowance; Pro plan paywall with restore
- Light and dark themes, large-text layouts, labelled async states

---

## Tech stack

| Layer | Choice |
| --- | --- |
| App | Flutter, Riverpod, go_router |
| Storage | Hive |
| AI proxy | Cloudflare Worker (`backend/`) with a Gemini Flash binding |
| Quota | Cloudflare KV, per-device per UTC day |
| Billing / ads / telemetry | Interfaces with local mocks; live RevenueCat, AdMob and Firebase are Phase 8 |

---

## Project structure

```
lib/
├── core/            # config, logging, storage, services, theme, shared UI
├── features/        # onboarding, home, scanner, results, recipes, chat, profile, premium
├── models/          # immutable models with fromJson/toJson
└── main.dart
assets/              # recipes, images, bundled OFL fonts
backend/             # Cloudflare Worker, its tests and smoke script
test/                # unit and widget tests
docs/RELEASE.md      # CI, signing and release checklist
```

---

## Getting started

```bash
git clone https://github.com/aamirali65/ScanDish.git
cd ScanDish
flutter pub get
flutter run
```

Checks:

```bash
dart format --output=none --set-exit-if-changed lib test
flutter analyze
flutter test
flutter build apk --debug
```

The Worker (optional for app work):

```bash
cd backend
npm ci
npm test
npm run dev    # http://127.0.0.1:8787, stub model by default
npm run smoke  # 26 end-to-end checks against a running dev server
```

---

## Documentation

| Document | Contents |
| --- | --- |
| `PRODUCT.md` | scope, users, success metrics |
| `ARCHITECTURE.md` | as-built architecture and known gaps |
| `DECISIONS.md` | accepted ADRs |
| `DESIGN.md` | colour, type, spacing and component rules |
| `PROGRESS.md` | phase and task tracker with evidence |
| `docs/RELEASE.md` | CI, signing, build outputs, release checklist |
| `AGENTS.md` | working rules for agents and humans |

---

## Status

Phases 0–7 are complete: foundation, UI system, catalogue and persistence, the scanned
recipe loop with a fake AI, the validated Worker running locally, local monetization
and telemetry adapters, and CI plus release engineering. Phase 8 activates the live
services (Worker deploy, RevenueCat, AdMob, Firebase, signed store build) and needs
the credentials and accounts listed in `docs/RELEASE.md`.

No real payment, ad request or analytics upload happens in the current build.

---

## License

MIT.
