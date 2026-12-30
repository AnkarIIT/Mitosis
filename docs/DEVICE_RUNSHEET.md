# Phase 5 — Real-device validation run-sheet

Condensed **must-pass** checklist for the controlled local beta (build
`1.0.0+2`). Run it on a physical Android device with the **release APK** before
calling the beta exit gate green. Unit/widget tests already cover the engine
logic; this run-sheet covers only what a real device can prove — process death
mid-exam, install/upgrade across a real signature, offline startup, and
crash-free navigation.

> **Scope:** this beta is **local/guest only** — no cloud sync, no remote AI,
> and **no Google sign-in** (removed). Test the paths that exist; do not chase
> the deferred ones listed in `RELEASE_ROADMAP.md`.

---

## 0. Sideload the release APK

Artifacts live in `build/app/outputs/flutter-apk/`.

| File | Use for |
|---|---|
| `app-arm64-v8a-release.apk` | **most modern phones — start here** |
| `app-armeabi-v7a-release.apk` | older 32-bit devices |
| `app-x86_64-release.apk` | x86_64 emulators |

- [ ] Pick the APK matching the device ABI (arm64-v8a covers virtually all
      2019+ phones).
- [ ] **If a debug build is already installed, uninstall it first.** The release
      APK is signed with a different key, so installing over a debug build fails
      with `INSTALL_FAILED_UPDATE_INCOMPATIBLE`:
      `adb uninstall com.neetmitos.app`
- [ ] Install — either:
      - adb: `adb install build/app/outputs/flutter-apk/app-arm64-v8a-release.apk`
      - or copy the APK to the device and open it (allow *install unknown apps*
        for the file manager/browser when prompted).
- [ ] App launches to onboarding without crashing.

## Record

| Field | Value |
|---|---|
| Device model | |
| Android version | |
| Build | 1.0.0+2 release (____ abi) |
| Tester | |
| Date | |

---

## 1. Install & upgrade

- [ ] Fresh install launches and completes onboarding.
- [ ] **Upgrade path:** install the new APK over the existing one
      (`adb install -r …`, or tap the new APK). App opens and prior local data
      (account, attempts) is intact — no crash, no data loss.

## 2. Startup — offline & online

- [ ] **Airplane mode on**, cold start: app opens, local study works, no hang or
      crash waiting on the network.
- [ ] Network on, cold start: app opens normally.
- [ ] Toggle airplane mid-session: no crash; cloud/AI stay off (expected).

## 3. Auth — guest & local

- [ ] **Guest mode:** continue as guest and reach the dashboard.
- [ ] **Local account:** register a local email/password account, log out, log
      back in. (No Google sign-in in this beta.)
- [ ] Wrong password rejected; correct password accepted.

## 4. Exam lifecycle — start / resume / submit  *(critical)*

The one flow tests cannot cover: **process death mid-exam**. The full procedure
is in `docs/REAL_DEVICE_TEST.md`; condensed here.

- [ ] Start a full NEET mock (180Q / 180min). Answer ~50 across all four
      sections; flag some; use the palette; change answers.
- [ ] **Kill the process** — Settings → Apps → NEET Mitos → *Force stop*, or
      `adb shell am kill-all`. Do **not** just swipe it away.
- [ ] Reopen → Today shows **"Resume Mock Test"**.
- [ ] Resume: timer roughly preserved; palette marks match; answering and
      section navigation still work.
- [ ] Submit: score matches a manual calculation (+4 / −1, Section-B cap
      respected); result, analytics, and error book reflect it; the resume card
      clears.
- [ ] **Discard path:** start another mock, kill, resume, then discard —
      checkpoint cleared, no stale resume card.

## 5. DPP & quiz

- [ ] **DPP generation:** a Daily Practice Paper generates and is answerable;
      scoring works.
- [ ] **Quiz scoring:** a topic quiz scores correctly (right / wrong / blank per
      the +4 / −1 scheme).

## 6. Timer

- [ ] Let an exam timer run to expiry: it submits **exactly once** (no duplicate
      attempt).
- [ ] Background the app mid-exam, then return: timer remains consistent.

## 7. Data isolation & account deletion (local)

- [ ] With two local accounts (or after a switch), one user's exam data is not
      visible to the other.
- [ ] **Delete account** (local): data is removed, no stale rows remain, and the
      app stays usable afterwards.

## 8. Crash-free navigation

- [ ] Tap through every main screen (Today, DPP, exams, flashcards, review,
      error book, profile/settings) — no crashes, no ANRs.

---

## Recording results

Mark each box pass/fail. For any failure, note the step, observed vs expected
behaviour, and whether it is release-blocking. Attach this filled run-sheet (or
a summary) to the release PR.

**Beta exit gate:** every must-pass item green on a physical device, docs
honest, zero open engine-correctness defects.