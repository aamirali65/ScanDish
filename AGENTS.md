# AGENTS.md — ScanDish Engineering Rules

Permanent operating instructions for every agent and human working in this repository.
Read this file, `PROGRESS.md`, and the task-relevant documents before changing code.

---

## 1. Mission

Ship a stable, tested, production-ready Android-first Flutter application called
**ScanDish** (Dart package `scandish`, Android application id
`com.aamirdev.scandish`; see `DECISIONS.md` ADR-002 and ADR-014).

ScanDish turns a photo of available ingredients into recipe suggestions, using a
bundled recipe catalogue and a Gemini-backed AI service behind a Cloudflare Worker.

The goal is a working product, not a pile of generated files. Never claim a feature
works unless it has been run, tested, or verified.

---

## 2. Source of truth

| Document | Purpose |
| --- | --- |
| `PROGRESS.md` | Authoritative task tracker. Read first, update last. |
| `PRODUCT.md` | Product requirements, scope, non-goals, success metrics. |
| `ARCHITECTURE.md` | As-built architecture and known technical gaps. |
| `DECISIONS.md` | Accepted technical/product decisions and their reasons. |
| `DESIGN.md` | As-built visual design system and UI rules. |
| `AGENTS.md` | This file: process, standards, stop conditions. |
| `CHANGELOG.md` | User-visible changes, Keep a Changelog format. |

If documents disagree, `PROGRESS.md` wins for task state and `DECISIONS.md` wins for
technical rationale. Fix the inconsistency in the same change.

---

## 3. Mandatory task loop

At the beginning of **every** task:

1. Read `PROGRESS.md` and identify the exact next unfinished task.
2. Read the project instructions and any relevant skill for the task.
3. Inspect the existing implementation before editing. Do not assume.
4. Implement the smallest correct change that satisfies the task.
5. Run the checks required by the task (see §7).
6. Fix failures. Maximum **two retries** per task.
7. Commit the successful change with a Conventional Commit.
8. Update `PROGRESS.md` immediately (status, files, attempts, test results, next task).
9. Move to the next task.

Never repeat a task marked `done`. Never skip ahead. Never mark work `done` without
evidence. If a task is blocked, record the exact error, diagnosis, and attempts, then
**STOP** and report.

The 40-completed-task limit applies to the whole autonomous run. Count every task
recorded as `done` in `PROGRESS.md`.

---

## 4. Phase gates

Phases run 0 → 8. A phase may only be marked `done` when:

- every task in it is `done` or explicitly deferred with a recorded reason;
- `flutter analyze` reports **zero errors and zero warnings**;
- `flutter test` passes;
- the Android build compiles when the phase touches native/config code;
- `PROGRESS.md` and `CHANGELOG.md` are updated;
- the feature branch is merged into `develop` and pushed.

Do not merge `develop` into `main` except at an explicit release point.

**Phase 0 exception:** Phase 0 is documentation-only and must not modify application
source. It is exempt from the green-test gate, provided every pre-existing failure is
recorded in `PROGRESS.md` and scheduled as the first task of the next phase. All other
phases must satisfy the gate above.

---

## 5. Git rules

Branches:

- `main` — release-only, always installable.
- `develop` — integration branch.
- `feature/<phase>-<name>` — one per phase/task group, branched from `develop`.
- `fix/<short-name>` — bug fixes, branched from `develop`.

Commits: Conventional Commits (`feat:`, `fix:`, `docs:`, `test:`, `refactor:`,
`chore:`, `perf:`, `ci:`, `build:`). One logical change per commit. Imperative mood.

Rules:

- Commit after every successfully completed task.
- Never commit `.env`, keystores, `key.properties`, service-account JSON, API keys,
  tokens, or signing credentials.
- Never force-push shared branches.
- Never fabricate a push, merge, tag, or release. If a push fails, record the error.
- If no remote is configured, provide the exact `git remote add` command and stop.

---

## 6. Architecture and code rules

Target stack (do not change without an approved ADR):

- Flutter + Riverpod for state management.
- Hive for local persistence.
- Bundled recipe JSON with verified licensing.
- Gemini Flash accessed only through a Cloudflare Worker.
- Cloudflare KV for per-user daily scan limits.
- RevenueCat + Google Play Billing for subscriptions.
- AdMob for free users.
- Firebase Analytics and Crashlytics.
- GitHub Actions for CI.

Code rules:

- Feature-first structure under `lib/features/<feature>/`; shared code under `lib/core/`.
- Keep widgets free of business logic; put logic in services/notifiers.
- Use `AsyncValue` for async UI states; never leave a bare `FutureBuilder` in new code.
- Dispose controllers, timers, subscriptions, and animation controllers.
- Prefer immutable models with `copyWith` and explicit `fromJson`/`toJson`.
- No `print` in production paths; use a logging abstraction.
- No hardcoded remote image URLs in production features; use bundled assets or the
  licensed image pipeline.
- Do not add a dependency unless it is necessary, maintained, and verified on pub.dev.
  Never invent a package name or version; inspect `pubspec.lock` and official docs.
- Do not change the stack if it changes costs or requires a new paid service without
  an ADR and explicit user approval.

---

## 7. Verification commands

Run from the repository root:

```bash
flutter pub get
flutter analyze          # must be 0 errors, 0 warnings
flutter test             # must pass
flutter build apk --debug   # when native/config changes are involved
```

Backend (once the Worker exists):

```bash
cd backend && npm test
npx wrangler deploy --dry-run
```

UI work additionally requires a rendered inspection (emulator, browser, or widget
test with golden/screenshot evidence) and an accessibility check: touch targets
≥ 48×48 dp, contrast ≥ 4.5:1 for body text, semantic labels on icon-only controls.

Do not rebuild large Android artifacts repeatedly. Do not delete working features to
make tests pass. Do not weaken assertions to hide a real failure.

---

## 8. Security and privacy

- Secrets live only in local `.env` files, CI secrets, or Cloudflare/Firebase secret
  stores. Never in Dart source, assets, or Git history.
- The Flutter app must never hold a Gemini API key. All Gemini calls go through the
  Worker, which authenticates the user and enforces the daily quota.
- Validate and sanitize every Worker request: method, content type, payload size,
  image type, and user identity.
- Apply rate limiting and per-user daily quotas in Cloudflare KV.
- Do not log tokens, emails, image bytes, or precise user data.
- Collect only the analytics/crash data described in the privacy policy.
- Add a privacy policy and data-deletion path before store submission.
- Treat all model output as untrusted: validate JSON shape before rendering.

---

## 9. Design rules

The existing frontend is **approved**. Preserve its functionality, visual identity,
and navigation. Do not redesign everything.

- Read `DESIGN.md` before any UI change.
- Use the Impeccable skill for genuine UI work (critique, polish, accessibility,
  visual consistency). Do not load it for backend-only tasks.
- Use only the documented palette, type scale, radii, and spacing tokens.
- Every screen must support light and dark themes once dark mode lands.
- Every async surface needs loading, empty, error, and offline states.
- Use professional icons (Material/Cupertino/custom SVG), never emoji as UI icons.
- No generic AI aesthetics: no purple gradients, no random colors, no glassmorphism
  without a documented reason, no cards inside cards, no unnecessary animation.
- Respect `MediaQuery.textScaler`; layouts must survive large text.
- All interactive targets ≥ 48×48 dp with visible focus/pressed feedback.

---

## 10. Content and claims

- Never make medical, diagnostic, or guaranteed nutritional claims.
- Calorie and nutrition values are estimates. Label them as estimates in the UI.
- Recipe and image content must have verified licensing before shipping.
- Do not present AI-generated recipes as professionally tested unless they are.

---

## 11. Stop conditions

Stop immediately and report when:

- a task fails after two retries;
- the same error occurs twice consecutively;
- a secret, account, API key, payment method, or store credential is required;
- a paid service or stack change needs approval;
- an API, package, or version cannot be verified;
- a phase ends with failing tests;
- a Git remote is missing or a required push fails;
- 40 tasks have been completed.

Do not silently bypass a stop condition. Do not invent a workaround that hides it.

---

## 12. Reporting

After each phase report, concisely:

1. What was completed.
2. Files created or changed.
3. Tests executed and actual results.
4. Git commits, branches, merges, and tags.
5. Remaining issues and risks.
6. Exact next phase and task.

Keep reports factual. Distinguish "implemented", "verified", and "planned".
