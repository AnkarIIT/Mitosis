# Branch Audit — 2026-12-29

**Method:** all four remote branches have **unrelated histories** with `main`
(no merge base; the repo was re-split — see `backup-before-split`). Git merge
is not viable, so this audit compares branch *content* against main's evolved
tree and checks whether each branch's subject matter already landed.

## Verdicts

| Branch | Tip | Verdict | Evidence |
|---|---|---|---|
| `feature/oauth-and-login-redesign` | `aec4e93` Add Google/Microsoft OAuth + redesigned login | **Only branch with standalone value — archive, port later if cloud beta resumes** | Tip is one clean commit: 5 files, +738/−244 (`google_auth_service.dart`, auth_service +37, auth_providers +32, auth_screen redesign, auth_flow_test +86). But main's `auth_screen.dart` diverged heavily (684 vs 898 lines, 1410-line diff) — the redesign was built on the pre-Fresh-Focus base. Porting = re-applying OAuth logic onto the current login screen, not a cherry-pick. Out of scope for local-only beta. |
| `fix/exam-dpp-quiz-engine-fixes` | `ae01c45` Fix Exam/DPP/Quiz engine flaws | **Superseded — archive** | Subject landed on main as `830748f` ("Fix Exam, DPP, Quiz engines, theme mode dark text contrast & security"); engines have since evolved further (current WIP adds resume/dedup fixes on top). |
| `fix/security-performance-hardening` | `a68c2f2` Fix security/performance/design issues | **Superseded — archive** | Subject landed on main as `64482e0` (P0/P1 hardening) + `e9145d9`. Residual `security_utils.dart` diff is `dart format` line-wrapping only — zero functional difference. |
| `fix/theme-mode-dark-theme-visibility-fix` | `48f9287` Fix theme mode switching + dark text visibility | **Superseded — archive** | Main has a fully evolved `ThemeNotifier` (persisted mode, switching) and custom high-contrast `_textTheme` in `app_theme.dart` — strictly beyond the branch's 3-file fix. |
| `backup-before-split` (local) | `6b91e44` | **Genuine duplicate snapshot — tag, then delete (owner confirms)** | Its 52 "unique" commits are all auto-sync `chore: update …` duplicates of recent main work (same files, same pattern as main's recent history). No unique content. |

## Recommended actions

1. **Keep** `aec4e93` recoverable: it lives on the remote branch; if the
   branch is deleted, note the SHA here (or tag it first:
   `git tag oauth-redesign-archive origin/feature/oauth-and-login-redesign-8989415489806925691`).
2. **Archive/delete** the three `fix/*` remote branches and
   `backup-before-split` after owner confirmation (irreversible).
3. **Owner action (unrelated to branches but mandatory):** rotate the Google
   API key leaked in history (commit `e825f34`). Redaction in docs ≠ revocation.

## If a cloud beta resumes

Port OAuth as fresh work against the current login screen:
- Re-apply `google_auth_service.dart` + auth_service/auth_providers hooks
  (small, ~70 lines of logic).
- Redesign the current `auth_screen.dart` (Fresh Focus) with the Google/
  Microsoft entry points — the branch's 824-line screen rewrite is *not*
  reusable as-is.
- Re-run `scripts/verify-oauth-config.mjs` once Google Cloud clients exist.
- Estimate: ~1 focused day, plus staging/OAuth configuration (owner).