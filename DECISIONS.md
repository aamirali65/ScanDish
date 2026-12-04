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

## ADR-002 — Do not rename the brand during Phase 0

- **Date:** 2026-12-04
- **Status:** proposed (needs product owner decision)
- **Context:** The repository and brief say **ScanDish**; the UI, splash, copy, and
  package name say **CookLens** / `recipe`; the Android label is `recipe`.
- **Decision:** Phase 0 preserves the current UI strings and identifiers. No rename
  is performed until the product owner confirms the final brand. Record the mismatch
  in `ARCHITECTURE.md` (G16) and `PRODUCT.md` §1.
- **Consequences:** Store assets, package id, and legal docs are blocked until this
  is resolved. A later rename touches app label, iOS display name, package id,
  splash, auth copy, premium copy, community copy, and tests.
- **Recommendation:** Ship as **ScanDish** (matches repo, brief, and domain intent);
  keep "CookLens" only if it is the registered trademark.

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

## ADR-010 — Treat the missing nine-phase specification as a blocker after Phase 0

- **Date:** 2026-12-04
- **Status:** accepted
- **Context:** The brief instructs the agent to use "the complete phase roadmap
  already supplied in this conversation". No such roadmap text exists in the session;
  only the stack, goals, and the Phase 0–8 count were supplied.
- **Decision:** Complete Phase 0 fully. Record a provisional 0–8 phase structure
  derived from the supplied stack (in `PRODUCT.md` §12 and `PROGRESS.md`), clearly
  labelled provisional. **Do not start Phase 1** until the original roadmap text or
  explicit approval of the provisional structure is received.
- **Consequences:** Avoids inventing acceptance criteria or doing the wrong work.
  Phase 1 is blocked on product input, not on engineering.
- **Supersedes:** none.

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

## ADR-014 — Keep Flutter default Android SDK levels until product decides

- **Date:** 2026-12-04
- **Status:** proposed
- **Context:** `minSdk`/`targetSdk` inherit Flutter defaults; no supported-OS
  requirement was supplied.
- **Decision:** Do not pin SDK levels in Phase 0. Decide `minSdk` with the product
  owner before Phase 7, based on camera/billing/analytics requirements.
- **Consequences:** Store compatibility and device coverage remain open questions.

---

## ADR-015 — Authentication provider is not assumed

- **Date:** 2026-12-04
- **Status:** proposed
- **Context:** The brief names Firebase only for Analytics and Crashlytics. It does
  not name an auth provider.
- **Decision:** Do not add Firebase Auth, Supabase, or any auth SDK until the provider
  is confirmed. Phase 5 is blocked on this decision.
- **Consequences:** The mock auth remains in place. Adding an auth SDK later is a
  stack addition requiring this ADR to be superseded.

---

## ADR-016 — Use the Impeccable skill for UI work only

- **Date:** 2026-12-04
- **Status:** accepted
- **Context:** The Impeccable skill is installed and available. Loading every skill
  for every task wastes context and encourages unrelated changes.
- **Decision:** Load Impeccable when a task changes or audits UI/UX. Do not load it
  for backend, persistence, or CI-only tasks. Verify its instructions at load time;
  never claim it was used when it was not.
- **Consequences:** UI phases get a design-quality gate; backend phases stay focused.

---

## ADR-017 — Documentation is part of the definition of done

- **Date:** 2026-12-04
- **Status:** accepted
- **Context:** The project needs continuity across sessions and agents.
- **Decision:** A task is not done until `PROGRESS.md` reflects it and any changed
  architecture/decision is recorded. User-visible changes update `CHANGELOG.md`.
- **Consequences:** Slightly higher per-task overhead, dramatically better continuity.
