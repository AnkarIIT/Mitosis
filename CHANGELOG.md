# Changelog

All notable changes to NEET Mitos are documented here. The format follows
[Keep a Changelog](https://keepachangelog.com/en/1.1.0/); the project uses
semantic versioning where practical.

## [1.0.0+2] — controlled beta (2026-12-30)

Local-only beta. **No cloud sync, no remote AI, no store listing.** Guest/local
study is the reliable path.

### Added

- **Official NTA answer keys** for the 2021 and 2022 PYQ papers, matched to the
  bank papers' printed booklet codes (2021 = BOOK O1, 2022 = SET R6). 255 of the
  817 bank questions are now auto-gradable; the 2015–2018 rows stay review-only
  until official CBSE-era keys are available. Pipeline: `docs/PYQ_PIPELINE.md`,
  tooling: `tools/enrich_with_keys.py`.
- **Release signing pipeline.** `android/key.properties` (gitignored) feeds a
  hardened `android/app/build.gradle.kts` that *hard-fails* a release build when
  signing credentials are absent, so a release APK can never silently fall back
  to the public debug key. Setup and keystore handling: `docs/RELEASE.md`.

### Changed

- Version bumped to `1.0.0+2`.
- Package description corrected to the offline-first local-beta scope (it
  previously read "AI-Powered NEET Preparation App", which overstated the
  shipped feature set).

### Disabled by default (feature gates)

- `enableCloudSync = false` — user-data sync is reserved for an unreleased
  rollout.
- `enableAiProxy = false` — the rate-limited AI edge function is not deployed.
- `enableCloudAuth` — auto-enables only when Supabase credentials are supplied
  at build time; otherwise the app runs in guest/local mode.

See the feature-flag table in `ARCHITECTURE.md` §10.