# Changelog

All notable changes to ScanDish are documented here.
Format: [Keep a Changelog](https://keepachangelog.com/en/1.1.0/).
Versioning: [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Added
- Phase 0 project documentation: `AGENTS.md`, `PROGRESS.md`, `ARCHITECTURE.md`,
  `DECISIONS.md`, `PRODUCT.md`, and `DESIGN.md`.
- Documented as-built architecture, design system, technical debt register, and
  provisional Phase 0–8 roadmap.

### Changed
- Added analyzer excludes for generated/platform directories and refreshed the
  lockfile for the current Flutter SDK.

### Fixed
- Nothing yet. Known baseline issues are recorded in `PROGRESS.md` and
  `ARCHITECTURE.md` §10 (failing splash-timer widget test, missing Android
  `INTERNET` permission, no persistence, mock-only services).

### Security
- Documented the secret-handling policy: no API keys in Flutter source; Gemini is
  accessed only through a Cloudflare Worker.

## [1.0.0] - 2026-11-xx

### Added
- Initial Flutter frontend: splash, onboarding, mock auth, home dashboard, discover,
  community, profile, scanner, scan results, recipe details, recipe upload, AI chat,
  premium paywall, settings, and notifications.
- Light Material 3 theme with Playfair Display + Nunito and the Japandi palette.

> Note: the 1.0.0 entry describes the pre-existing frontend. No production backend,
> persistence, billing, analytics, or release pipeline exists yet.
