# PRODUCT.md — ScanDish

> Status: Phase 0 baseline. Derived from the existing frontend, README, and the
> engineering brief. Items marked **TBD** were not specified in this session and must
> be confirmed before the owning phase.

---

## 1. Product summary

**ScanDish** helps people decide what to cook with the ingredients they already have.
A user photographs their ingredients; ScanDish identifies them, suggests dishes, and
provides step-by-step recipes with chef guidance.

One-line pitch: *Point your camera at your kitchen. Get dinner.*

The product brand is **ScanDish**; the Play Store listing name is **"ScanDish: Fridge
Recipe Scanner"** and the launcher label is **ScanDish**. The Dart package is
`scandish` and the Android application id is `com.aamirdev.scandish`. The former
"CookLens" name was removed in P1-02 (see `DECISIONS.md` ADR-002).

---

## 2. Problem

- People waste food because they do not know what to make with what is left.
- Recipe apps require the user to already know what they want to cook.
- Generic AI chat gives recipes that ignore the user's actual pantry.
- Nutrition and calorie information is hard to interpret and often untrustworthy.

## 3. Solution

1. **Scan** — camera or gallery photo → ingredient detection.
2. **Match** — recipes ranked against detected ingredients; missing items shown.
3. **Cook** — clear steps, tools, timers, and a chef insight per recipe.
4. **Ask** — an AI chef for substitutions and technique questions.
5. **Save & share** — favorites, custom recipes, and a community feed.

---

## 4. Target users

| Persona | Need | Current support |
| --- | --- | --- |
| Busy home cook | "What can I make in 20 minutes?" | Mocked |
| Beginner | Confidence, clear steps, technique tips | Mocked |
| Waste-conscious household | Use what is already in the fridge | Mocked |
| Enthusiast | Save, upload, and share recipes | Mocked |
| Premium user | Unlimited scans, no ads, deeper guidance | Local flag only |

Geography, age, and platform priorities beyond Android-first are **TBD**.

---

## 5. Core user journeys

### J1 — First launch
Splash → onboarding (3 pages) → sign in / register / guest → home.
**Current:** works visually; splash always shows onboarding; no persisted session.

### J2 — Scan and cook
Home → Scan → camera view → detected ingredients (editable) → Find Recipes →
scan results → recipe detail → steps + timer.
**Current:** simulated camera image, fixed detection result, fixed recipe link.

### J3 — Ask the chef
Home → Chef AI → suggested prompt or typed question → response.
**Current:** canned keyword responses, no context of scanned ingredients.

### J4 — Discover and save
Home → Discover → search/filter → recipe detail → favorite.
**Current:** in-memory search and favorites; lost on restart.

### J5 — Upload a recipe
Profile → My Custom Recipes → form (title, description, time, difficulty,
calories, insight, ingredients, steps) → publish.
**Current:** validates and inserts into the in-memory list; cover photo is a placeholder.

### J6 — Upgrade
Profile → Upgrade to Premium → plan selection → purchase → Pro state.
**Current:** 2 s fake delay, sets a local boolean, shows a success dialog.

### J7 — Community
Home → Community → feed → like / follow / post.
**Current:** seeded posts, in-memory mutations.

### J8 — Settings
Profile → Settings → diet, allergies, notifications → save.
**Current:** local widget state only; nothing persists or affects recommendations.

---

## 6. Functional requirements

### 6.1 Onboarding and authentication
- FR-A1 Splash routes returning users to home and new users to onboarding.
- FR-A2 Onboarding is skippable and remembers completion.
- FR-A3 Email/password registration and login with real validation and errors.
- FR-A4 Google sign-in.
- FR-A5 Guest mode with a clear upgrade path.
- FR-A6 Password reset.
- FR-A7 Session persists across restarts; logout clears it.
- FR-A8 Auth provider is **TBD** (the brief names Firebase only for Analytics and
  Crashlytics). Do not assume Firebase Auth without an ADR.

### 6.2 Scanning and AI
- FR-S1 Capture from camera or gallery; handle permission denial gracefully.
- FR-S2 Upload the image to a Cloudflare Worker; never call Gemini from the app.
- FR-S3 Worker validates the request, authenticates the user, and enforces a daily
  scan quota in Cloudflare KV.
- FR-S4 Response includes detected ingredients with confidence, suggested dishes,
  missing ingredients, and estimated nutrition.
- FR-S5 User can add, edit, or remove detected ingredients before searching.
- FR-S6 Handle slow, failed, offline, and malformed responses.
- FR-S7 Free tier: N scans/day (**TBD**); premium: unlimited (fair-use).
- FR-S8 Nutrition values are labelled as estimates, never medical claims.

### 6.3 Recipes
- FR-R1 Bundled catalogue in JSON with verified licensing and attribution.
- FR-R2 Search by title, ingredient, tag, and cuisine; filter chips work.
- FR-R3 Recipe detail: image, tags, time, difficulty, estimated calories, tools,
  ingredients, numbered steps, chef insight.
- FR-R4 Favorites persist locally and sync when signed in (**TBD** sync scope).
- FR-R5 Custom recipe creation persists and appears in Discover/Profile.
- FR-R6 Cooking timer per step with pause/reset and completion feedback.
- FR-R7 Images are bundled or licensed; no hardcoded third-party URLs.

### 6.4 AI chef chat
- FR-C1 Chat sends the question plus recent scan context to the Worker.
- FR-C2 Streaming or progressive response is **TBD**.
- FR-C3 History persists locally; clear-chat works.
- FR-C4 Failure produces a retryable error, not a fake answer.
- FR-C5 Free tier has a message cap (**TBD**).

### 6.5 Community
- FR-M1 Feed with posts, images, likes, follows, and comments.
- FR-M2 Create a post with optional image.
- FR-M3 Moderation/reporting and blocked-user handling.
- FR-M4 Backend choice for social data is **TBD**; it is out of the critical path
  for first release and may ship read-only or be deferred.

### 6.6 Premium and ads
- FR-P1 Two plans: monthly and annual (current placeholder: $4.99/mo, $35.99/yr).
- FR-P2 Purchase through Google Play Billing via RevenueCat.
- FR-P3 Restore purchases.
- FR-P4 Entitlement gates: unlimited scans, premium chat, ad-free.
- FR-P5 Free users see AdMob banners/interstitials at non-disruptive points.
- FR-P6 Prices come from the store, not hardcoded strings.
- FR-P7 Terms and privacy links open real documents.

### 6.7 Settings and account
- FR-T1 Diet preference and allergies persist and influence suggestions.
- FR-T2 Notification toggles persist; push delivery is **TBD**.
- FR-T3 Account deletion path (store requirement).
- FR-T4 Theme follows system, with manual override.

### 6.8 Observability
- FR-O1 Analytics events for onboarding, scan, recipe view, favorite, purchase.
- FR-O2 Crashlytics captures fatal and non-fatal errors with no PII.
- FR-O3 Consent handling for analytics where required.

---

## 7. Non-functional requirements

| Area | Requirement |
| --- | --- |
| Performance | Cold start < 3 s on a mid-range Android device; scan feedback < 500 ms before network result; 60 fps scrolling |
| Reliability | No crash on offline launch; every network call has timeout + retry policy |
| Accessibility | 48 dp targets, 4.5:1 body contrast, screen-reader labels, large-text support |
| Privacy | No PII in logs; privacy policy; data deletion; minimal permissions |
| Security | No secrets in the app; Worker-validated requests; quota enforcement server-side |
| Compatibility | Android 8.0+ (**TBD** exact minSdk); phones and tablets; light/dark |
| Localization | English first; architecture must not block localization |
| Offline | Catalogue, favorites, settings, and saved recipes readable offline |

---

## 8. Monetization

- Freemium subscription: free tier with daily scan cap and ads; Pro tier unlimited
  scans, premium chat, ad-free.
- Placeholder pricing in the UI is **not** approved pricing. Final price points,
  trial length, and paywall copy are **TBD** and require store configuration.
- Ads must never cover the scanner viewfinder or a cooking step.
- No ads for Pro users.

---

## 9. Success metrics (proposed — TBD)

| Metric | Why |
| --- | --- |
| Scan → recipe-open rate | Core loop is useful |
| D1 / D7 retention | Habit formation |
| Free → Pro conversion | Revenue viability |
| Scans per active user per week | Engagement |
| Crash-free sessions | Quality |
| AI error rate / p95 latency | Reliability |

Targets are not set. Set them with the product owner before Phase 8.

---

## 10. Non-goals (current scope)

- Medical, diagnostic, or therapeutic nutrition advice.
- Barcode scanning and packaged-food databases (not in the stated stack).
- Meal planning, grocery delivery, and pantry inventory (README roadmap only).
- Social features beyond the existing feed concept.
- iOS/Web/desktop release.
- Multi-language UI in the first release.

---

## 11. Content and legal requirements

- Every recipe and image must have a recorded license and attribution.
- AI-generated content must be identifiable and validated.
- Nutrition estimates need a visible disclaimer.
- Privacy policy, terms of service, and account deletion are required for Play.
- Play Store data-safety declarations must match actual collection.

---

## 12. Phase roadmap

The detailed nine-phase specification referenced by the brief was **not present in
this session**. The phase structure below preserves Phase 0–8 and assigns the scope
implied by the supplied stack and requirements. It is **provisional** until the
original roadmap text is supplied; see `PROGRESS.md` §"Input gap".

| Phase | Theme | Primary outcome |
| --- | --- | --- |
| 0 | Audit & documentation | This document set, baseline verified, Git flow established |
| 1 | Foundation & tooling | Config/env, error handling, test harness fixed, Android manifest, unused deps, brand decision |
| 2 | Design system & UX polish | Tokens, dark mode, shared components, loading/empty/error/offline, accessibility |
| 3 | Catalogue & persistence | Bundled licensed recipe JSON, Hive storage, favorites/settings/chat persistence |
| 4 | Scan & AI backend | Camera/gallery, Cloudflare Worker + Gemini, KV quota, scan result integration |
| 5 | Auth & premium | Real authentication, session, RevenueCat + Play Billing, entitlement gates |
| 6 | Monetization & observability | AdMob for free users, Analytics, Crashlytics, consent |
| 7 | Testing, CI & release engineering | Test pyramid, GitHub Actions, signing, AAB, versioning |
| 8 | Store readiness & launch | Store listing, privacy/legal, data safety, staged rollout |

---

## 13. Open product questions

1. ~~Final brand: ScanDish or CookLens?~~ **Resolved:** ScanDish.
2. Which authentication provider? (blocking Phase 5)
3. Free-tier scan and chat limits?
4. Final subscription pricing and trial?
5. Is the community feed in v1, or deferred?
6. Which Android versions must be supported?
7. Which recipe/image sources are licensed for use?
8. Analytics consent model and target markets?
