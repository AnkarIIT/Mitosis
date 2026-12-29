# Local Beta Fix Plan

**Date:** 2026-12-29
**Scope decision (owner, 2026-12-29):** ship a **local-only controlled beta**.
Cloud work (Supabase staging, OAuth, sync, remote AI) is deferred, not deleted —
see the re-entry ledger in §8. `RELEASE_ROADMAP.md` remains the cloud re-entry
plan; this document governs the next release.

---

## 1. Scope

### In scope (local / offline)

| Area | State at plan time |
|---|---|
| Quiz engine (topic-wise MCQ practice) | Built; resume bug fix in flight |
| DPP engine (daily practice papers) | Built; duplicate-question bug fix in flight |
| CBT exam engine (180Q/180min, +4/−1, Section-B, checkpoints) | Built; real-device validation pending |
| Flashcards — manual + SM-2 | Built |
| Flashcards — AI generation | Works via **user's own Gemini key** (`gemini.isConfigured` path); disabled Supabase proxy stays off |
| NCERT PDF viewer | Built (download-once + cache, no bundling) |
| Study plan, topic browser, mark booster, error book, review | Built |
| Local auth (email/password PBKDF2), biometric lock, guest mode | Built |
| PYQ content bank | 817 questions, **answer keys missing** (grading disabled) |
| Release packaging | Signed APK + web PWA shell |

### Out of scope (deferred — see §8)

- Supabase staging apply + migrations (no token yet)
- Google/Microsoft OAuth (branch audit in Phase 1; recommendation: archive)
- Cloud sync, remote AI proxy, cloud account deletion
- Public web SEO/landing pages, Sentry/ops tooling, controlled rollout

---

## 2. Current state (evidence)

- **Repo:** 802 commits on `main`; README claims 477 tests passing; analyzer clean.
- **Working tree:** uncommitted Week 4B work — quiz resume snapshot fix
  (`quiz_providers.dart` preserves randomized option order across restart),
  DPP dedup fix (`dpp_engine.dart` picked-IDs set), `content_providers.dart`
  tweak, updated `dpp_engine_test.dart` + `quiz_scoring_test.dart`, and a new
  untracked `flashcard_provider_mapping_test.dart`.
- **Toolchain:** Flutter SDK **missing** from this machine (was
  `/tmp/opencode/flutter-sdk` v3.50.3 — ephemeral, now gone). Android SDK,
  JDK17 (`~/android-toolchain`), Node 22, and the pub cache are intact.
  Reinstall of 3.50.3 stable is underway.
- **Branches:** all four remote branches have **unrelated histories** with
  `main` (no merge base; e.g. oauth branch tree differs by 515 files).
  The repo was re-split at some point (`backup-before-split`, 52 ahead /
  105 behind). Git merge is not viable; salvage = audit + cherry-pick/port.
- **Staging Supabase:** 0 of 20 tables applied (`PGRST205`) — deferred.
- **Release signing:** no keystore; `build.gradle.kts` hard-fails without one
  (owner action — see Phase 4).
- **Leaked credential:** a Google API key remains in git history (commit
  `e825f34`, redacted in docs but still in history). **Rotation is required
  regardless of local-only scope** (owner action).
- **Content:** PYQ bank of 817 questions (2015–2018, 2021–22) all have
  `correctAnswer: null`; 2019/2020/2023/24 excluded (solutions book / scanned
  images needing OCR).

---

## 3. Phase 0 — Toolchain + land the WIP  *(today; agent)*

**Goal:** close the Week 4B exit gate ("engine scores and analytics remain
correct after reload and interruption") with a green, committed tree.

1. Finish Flutter 3.50.3 install → `~/flutter/bin/flutter`.
2. `flutter pub get` (pub cache should make this fast).
3. `dart analyze lib test` → must be clean.
4. `flutter test` → all tests green (baseline: 477 + new WIP tests).
5. Review the WIP diff line by line; confirm the quiz-resume and DPP-dedup
   fixes match their tests' intent.
6. `dart format --set-exit-if-changed .`
7. Commit: engine fixes + tests in one focused commit (or two: fix / test).
8. Push to `main` (owner's remote).

**Exit gate:** clean analyze, green suite, WIP committed.

---

## 4. Phase 1 — Branch audit + repo hygiene  *(audit ✅ done 2026-12-29; deletions pending owner)*

**Goal:** eliminate branch confusion; decide the OAuth question with facts.
**Full verdicts: [`docs/BRANCH_AUDIT.md`](docs/BRANCH_AUDIT.md).**

1. ✅ **OAuth branch audited:** only standalone value is tip commit `aec4e93`
   (5 files, +738/−244); main's login screen diverged heavily, so a cloud
   beta would *re-apply* the OAuth logic (~1 day), not merge. Verdict:
   **archive; port later if cloud beta resumes.**
2. ✅ **All three `fix/*` branches superseded** by main's re-committed
   history (`830748f`, `64482e0`/`e9145d9`); residual diffs are
   formatting/evolution only. Verdict: **archive.**
3. ✅ **`backup-before-split` verified** as an auto-sync duplicate snapshot
   (52 `chore: update` commits, no unique content). Verdict: **tag, then
   delete (owner confirms).**
4. ⏳ Delete or archive dead remote branches after owner confirms
   (irreversible — owner action).
5. ⏳ **Owner action:** rotate the leaked Google API key in Google Cloud
   (history commit `e825f34`). Redaction ≠ revocation.

**Exit gate:** one live branch (`main`), audit verdict documented ✅, key rotated.

---

## 5. Phase 2 — Engine correctness completion  *(agent)*

**Goal:** walk the `RELEASE_ROADMAP.md` must-pass matrix against existing
tests; close gaps. Local-only scope means this is pure code + test work.

| Matrix scenario | Test coverage today | Action |
|---|---|---|
| Snapshot on start | exam engine tests | verify |
| Insufficient pool warning | — | check, add if missing |
| Answer replacement | quiz scoring tests (WIP) | verify |
| Negative marking | engine tests | verify |
| App kill during exam | `cbt_restart_resume_test`, checkpoint tests | verify |
| Checkpoint failure/retry | `exam_checkpoint_retry_test` | verify |
| Timer expiry → single submit | lifecycle tests | verify |
| Duplicate submit idempotency | lifecycle tests | verify |
| Background/foreground timer | lifecycle tests | verify |
| Section transition | engine tests | verify |
| Result reload consistency | — | check, add if missing |
| User switch isolation | local-only: guest/account switch | check |

1. Map each scenario → test file → pass/fail; list gaps.
2. Fix defects and add missing tests (target: every row green).
3. DPP: determinism, quota, weak-topic bias, shortage backfill, repeat
   exclusion — verify against `dpp_engine_test.dart` after the WIP dedup fix.

**Exit gate:** every must-pass row has a named passing test or a documented
device-only exception (see Phase 5).

---

## 6. Phase 3 — Content: PYQ answer keys  *(agent research → owner validates)*

**Goal:** turn 817 review-only questions into gradable practice.

1. Research official NTA answer-key sources for NEET 2015–2018, 2021–22
   (official nta.ac.in keys / official answer-key PDFs per exam).
2. If a trustworthy source exists: build a key-extraction script, backfill
   `pyq_official.json` `correctAnswer` fields, spot-validate a sample against
   the source PDFs, and **never fabricate keys** (pipeline doc rule).
3. Enable auto-grading for keyed questions in the quiz/DPP paths; questions
   without keys stay review-only (app already refuses to score nulls).
4. If no source: document the honest status and keep review-only.
5. Optional later: OCR for 2020/2023/24 papers (out of beta scope).

**Exit gate:** keyed questions grade correctly end-to-end, or documented
decision to stay review-only.

---

## 7. Phase 4+5 — Packaging + real-device validation  *(owner + agent)*

### Phase 4 — Release packaging

1. **Owner:** generate a release keystore (`keytool -genkeypair …`), keep it
   out of git; agent wires `android/key.properties` + signing config check.
2. Version: bump to a beta identifier (e.g. `1.0.0+2` with changelog note).
3. Build `flutter build apk --release --split-per-abi` → smoke-install.
4. Build `flutter build web --release` (guest/local PWA shell; hosting
   decision deferred — artifact only).
5. Docs pass: README + PRODUCT.md state local-only beta scope honestly
   (no cloud sync / remote AI claims); ARCHITECTURE.md feature-flag table
   refreshed.

### Phase 5 — Real-device validation (Week 7 local subset)

1. Agent prepares the run sheet from `docs/REAL_DEVICE_TEST.md` + Phase 2
   matrix; owner runs it on the physical device with the release APK.
2. Must pass: install/upgrade, offline+online startup, local login, guest
   mode, exam start/resume/submit (kill mid-exam), DPP generation, quiz
   scoring, timer expiry, account deletion (local), crash-free navigation.
3. Agent records results, fixes any defects, re-runs.

**Beta exit gate:** release APK signed, must-pass matrix green on a physical
device, docs honest, zero open engine-correctness defects.

---

## 8. Deferred ledger (cloud re-entry conditions)

| Item | Roadmap ref | Re-entry condition | Owner |
|---|---|---|---|
| Staging Supabase apply | Week 1 | Owner issues Supabase PAT; commands already scripted (`apply-migrations.mjs`, `verify-staging.mjs`) | Owner |
| Google OAuth config + merge decision | Week 2A | Phase 1 audit verdict + cloud beta decision | Owner + agent |
| Cloud reset / 2FA / deletion | Week 2B | Staging live | Owner |
| RLS isolation acceptance | Week 3 | Staging live | Agent |
| Sync reliability (UUID migration, tombstones) | Week 4C | Cloud sync in scope | Agent |
| Public web / SEO / a11y | Week 5 | Growth phase | Agent |
| Sentry / backups / rollback drill | Week 6 | Pre-public-launch | Owner + agent |
| Controlled rollout | Week 8 | All gates green | Owner |

---

## 9. Ownership matrix

| # | Action | Who |
|---|---|---|
| 1 | Install Flutter, run suite, commit WIP | Agent |
| 2 | Branch audit + verdicts | Agent |
| 3 | Branch deletion / archive confirmation | Owner |
| 4 | Rotate leaked Google API key | Owner |
| 5 | Engine gap fixes + tests | Agent |
| 6 | PYQ key research + backfill script | Agent |
| 7 | PYQ key spot-validation | Owner |
| 8 | Keystore generation | Owner |
| 9 | Signed APK + web build + docs pass | Agent |
| 10 | Physical-device must-pass run | Owner |
| 11 | Defect fixes from device run | Agent |

---

## 10. Immediate next actions

1. ~~Install Flutter 3.50.3~~ → **in progress** (background).
2. `flutter pub get` + full test run → commit WIP engine fixes (Phase 0).
3. Branch audit report (Phase 1).
4. Owner: rotate Google API key; generate keystore when ready.