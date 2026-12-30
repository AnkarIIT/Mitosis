# Real-device smoke test — CBT kill & resume

Run on a physical Android device with a release build before every public
release. This is the one flow unit/widget tests cannot cover: process death
mid-exam.

> This is the detailed kill/resume procedure. For the full Phase 5 must-pass
> checklist (install/upgrade, offline startup, auth, DPP, quiz, timer,
> deletion, navigation) see [`DEVICE_RUNSHEET.md`](DEVICE_RUNSHEET.md).

## Setup
1. Install the release APK (`flutter build apk --release --split-per-abi`).
2. Sign in as guest, complete onboarding.

## Steps
1. Today tab → start the full NEET mock (180Q / 180min config).
2. Answer ~50 questions spread across Physics, Chemistry, Botany, Zoology.
   Flag a few, visit the palette, change some answers.
3. Force-stop the app (Settings → Apps → NEET Mitos → Force stop), or run
   `adb shell am kill-all`. Do **not** swipe-away-only — the process must die.
4. Reopen the app. The Today tab must show **"Resume Mock Test"**.
5. Tap resume and verify:
   - [ ] Timer continues from roughly where it stopped (small drift only
         from wall-clock passing while killed is acceptable if documented;
         ideally remaining time is preserved exactly).
   - [ ] Palette marks (answered / flagged / current) match step 2.
   - [ ] Changing an answer still works; section navigation works.
6. Submit the test. Verify:
   - [ ] Score equals a manual calculation from the saved answers
         (+4 correct, −1 wrong, Section-B cap respected).
   - [ ] Result screen, analytics, and error book reflect the attempt.
   - [ ] The resume card disappears.

## Discard path
7. Start another mock, kill the app again, resume, then discard from the
   instructions screen. Verify the checkpoint is cleared and no stale
   resume card appears.

## Record
Note device model, Android version, build number, and pass/fail per
checkbox in the release PR description.
