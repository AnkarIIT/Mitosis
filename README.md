# NEET Mitos

A free, offline-first NEET preparation beta for Android and web, built with
Flutter. The current public-safe scope is local study: quizzes, DPPs, CBT
practice, flashcards, review, and user-imported study PDFs.

NEET Mitos helps you practice for the NEET-UG exam with Daily Practice Papers (DPPs), topic-wise mock tests, full-length CBT mocks, flashcards, an experimental (local-only) AI tutor, and a personalized daily study plan across Biology, Chemistry, and Physics.

## Features

- **Offline-first**: quizzes, DPPs, exams, and flashcards work 100% offline using a local Drift (SQLite) database.
- **Full-length NEET-style practice mocks**: 180-question / 180-minute simulations with per-section timing, optional Section-B, and checkpoint/resume.
- **Daily Practice Papers**: difficulty-normalized, weak-topic-biased sampling with deterministic daily seeding.
- **Adaptive quiz engine**: option shuffling, visited/flagged palette, hint system, and short-answer AI evaluation.
- **Spaced repetition**: SM-2 based flashcards and error-book review.
- **AI tutor (experimental)**: local explanations are available where content
  exists; the remote proxy is disabled until its staging deployment and rate
  limits are verified.
- **Cloud sign-in (beta)**: Supabase email/password is
  configuration-dependent; guest/local study remains the reliable path.
- **Biometric lock**: optional device-biometric app lock with device-credential fallback.

## Getting Started

Prerequisites: [Flutter SDK](https://docs.flutter.dev/get-started/install) (stable, 3.x), Android SDK.

```bash
# Install dependencies
flutter pub get

# Run the app (choose a device)
flutter run

# Run the app on a connected Android phone
flutter run -d <device-id>
```

### Configuration

The Flutter app does **not** load `.env` at runtime. The ignored local file
`.dart-defines.local.json` supplies the public Supabase URL, anon/publishable key,
at compile time:

```bash
flutter run --dart-define-from-file=.dart-defines.local.json
```

You can instead pass `SUPABASE_URL` and `SUPABASE_ANON_KEY` with individual
`--dart-define` flags. These client values are public by design. Never pass a
Supabase `service_role` key, Gemini key, or other server secret into a Flutter
build. Authentication uses email and password; Google OAuth has been removed.
Cloud sync and remote AI remain disabled until their backend contracts are
deployed and reviewed.

NCERT textbook PDFs are not bundled in the app (they download once from
NCERT and are cached on-device; see `NcertBookDownloadService`). Extracted
NCERT chapter text used for grounded chat answers is bundled (~1 MB).
NCERT terms prohibit redistribution inside software without written permission.
The app can open user-imported PDFs.

## Builds

```bash
# Debug APK
flutter build apk --debug --dart-define-from-file=.dart-defines.local.json

# Release APK (split by ABI)
flutter build apk --release --split-per-abi --dart-define-from-file=.dart-defines.local.json

# Web PWA shell
flutter build web --dart-define-from-file=.dart-defines.local.json
```

Release APK builds require release signing credentials in `android/key.properties`
(gitignored); the build **fails fast** if they are absent rather than silently
falling back to the public debug key. See [docs/RELEASE.md](docs/RELEASE.md).
For the local beta the `--dart-define-from-file` cloud/AI defines are optional —
with none supplied the app builds in guest/local mode.

## Testing & Quality

```bash
dart analyze lib test      # application/test sources
flutter test               # full unit + widget suite, all passing
dart format --set-exit-if-changed .
```

## Repository

- GitHub: [AnkarIIT/Mitosis](https://github.com/AnkarIIT/Mitosis)
- Package name: `com.neetmitos.app`

## Release status

This repository is in controlled-beta hardening, not a production launch.
Before public release, complete the account-deletion deployment, native OAuth
configuration, migration upgrade tests, full real-device exam-resume tests,
content QA, and cloud-sync rollout. Do not advertise cross-device sync or
remote AI as generally available until those gates pass.

## License

ISC
