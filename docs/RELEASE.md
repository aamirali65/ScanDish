# Release engineering

How ScanDish is built, checked and signed. Everything here works without a store
account; the store upload itself needs the Phase 8 credentials listed at the end.

---

## Continuous integration

`.github/workflows/ci.yml` runs on every push and pull request to `develop` and `main`:

| Job | Steps |
| --- | --- |
| App | `flutter pub get` → `dart format --set-exit-if-changed` → `flutter analyze` → `flutter test` → `flutter build apk --debug` → upload the APK artifact |
| Worker | `npm ci` → `npm test` → `npx wrangler deploy --dry-run` |

Both jobs must be green before a phase merge. The workflows need no secrets: no
service is deployed and no signed build is produced in CI.

Replicate CI locally before pushing:

```bash
dart format --output=none --set-exit-if-changed lib test
flutter analyze
flutter test
flutter build apk --debug
cd backend && npm ci && npm test && npx wrangler deploy --dry-run
```

---

## Versioning

`pubspec.yaml` holds `version: <name>+<code>`. The Android build reads
`flutter.versionCode` and `flutter.versionName`, so one edit covers both stores.
Play rejects a repeated `versionCode`; bump it for every upload.

---

## Release signing

The release build is signed from `android/key.properties` when that file exists.
Both the properties file and the keystore are gitignored (`.gitignore` and
`android/.gitignore`), so no secret is ever committed.

**Create the keystore once** (keep the file and its passwords in a password manager;
losing it blocks every future update of the listing):

```bash
keytool -genkeypair -v \
  -keystore scandish-release.jks \
  -alias scandish \
  -keyalg RSA -keysize 2048 -validity 10000
```

**Create `android/key.properties`** next to the keystore:

```properties
storePassword=<keystore password>
keyPassword=<key password>
keyAlias=scandish
storeFile=<absolute path to scandish-release.jks>
```

Then build:

```bash
flutter build appbundle --release   # build/app/outputs/bundle/release/app-release.aab
flutter build apk --release         # build/app/outputs/flutter-apk/app-release.apk
```

Without `key.properties`, a release build falls back to debug signing so the command
still works locally. Play rejects debug-signed uploads — that is the Phase 8 gate.

### CI signing (later)

When the keystore exists, add it as base64 in a repository secret
`ANDROID_KEYSTORE_BASE64` plus `ANDROID_KEYSTORE_PASSWORD`,
`ANDROID_KEY_PASSWORD` and `ANDROID_KEY_ALIAS`, decode it into a temporary file in
the workflow, and write `android/key.properties` there. Never echo the secrets.

---

## Build outputs and checks

| Command | Output | Used for |
| --- | --- | --- |
| `flutter build apk --debug` | `build/app/outputs/flutter-apk/app-debug.apk` | device testing, CI artifact |
| `flutter build appbundle --debug` | `build/app/outputs/bundle/debug/app-debug.aab` | bundle valid without keys |
| `flutter build web --release` | `build/web` | rendered inspection in a browser |
| `flutter build appbundle --release` | `build/app/outputs/bundle/release/app-release.aab` | Play upload (needs signing) |

---

## Pre-release checklist

- [ ] `dart format` clean, `flutter analyze` zero issues, `flutter test` green
- [ ] Worker tests and `wrangler deploy --dry-run` green
- [ ] `version` bumped in `pubspec.yaml`
- [ ] Debug APK installed on a device: onboarding → scan → results → recipe → chat → paywall
- [ ] Free limit and paywall copy still match `PRODUCT.md`
- [ ] Privacy policy URL live and linked from the app before store submission
- [ ] No secret, keystore or `.env` file in `git status`

---

## Phase 8 inputs (not in the repository)

| Input | Needed for |
| --- | --- |
| Cloudflare account, KV namespace, Gemini API key | deploying the Worker and real scans |
| RevenueCat project + Play service account JSON | live subscriptions and restore |
| AdMob app id and banner unit ids | real ads for free users |
| Firebase project (`google-services.json`, `GoogleService-Info.plist`) | Analytics and Crashlytics |
| Release keystore + Play Console access | signed AAB and upload |
| Final price points and free-tier limit | store listing and paywall copy |
