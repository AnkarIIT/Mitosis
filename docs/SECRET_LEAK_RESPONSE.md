# Secret-leak response — Gemini API keys

## What happened

Two Google/Gemini API keys (prefix `AIzaSy…`) were committed to the **public**
repo `github.com/AnkarIIT/Mitosis`. They appeared in:

- `docs/STAGING_BOOTSTRAP.md` (redacted in-tree by an earlier commit, still in history)
- `android/app/google-services.json`
- `docs/AUDIT_REPORT.md`
- `tools/generate_questions.py` (removed in-tree, still in history)

The working-tree copies were redacted in commit `69e172b`, **but the keys remain
in git history and the remote is public** — so they must be treated as
**compromised**. Redaction does not revoke a key.

## Step 1 — ROTATE the keys (mandatory, do this first)

Anyone who has ever cloned or pulled the repo can read the history.

1. Open Google Cloud Console → **APIs & Services → Credentials**
   (<https://console.cloud.google.com/apis/credentials>).
2. Locate the Gemini / Generative Language API keys (the two `AIzaSy…` keys).
3. For each: **Regenerate key** (or create a replacement and delete the old
   one). Review billing/usage for abuse before discarding.
4. Restrict the new key(s): **application restrictions** (Android package /
   iOS bundle / browser referrer or IP as appropriate) **and API restrictions**
   (only the Generative Language API).
5. Supply the new key via build-time `--dart-define` or an Edge Function
   secret — **never** commit it.

## Step 2 — Verify

- The old key should now fail (403 / invalid). Test it.
- Confirm the app still works through the proxy / `--dart-define`, not a
  committed key.

## Step 3 — (Optional) Purge git history

Rotation is the real fix. Purging is hygiene so the dead keys don't linger.
It **rewrites history** and needs a force-push to a public repo (breaks existing
clones/forks; GitHub may keep old commit views reachable by SHA for a while).
Do this **only after** rotation.

`git filter-repo` (recommended), in a fresh clone/mirror:

```bash
pip install git-filter-repo
# list the dead keys, one per line, as  <old-key>==
git filter-repo --replace-text keys.txt
git push --force --mirror        # or force-push the rewritten branch
```

Or BFG Repo-Cleaner:

```bash
bfg --replace-text keys.txt      # keys.txt lists the old keys
git push --force
```

After purging: re-clone, confirm no `AIzaSy…` remains, and have collaborators
re-clone.

## Step 4 — Prevent recurrence

- Add CI secret scanning (gitleaks / trufflehog) to `.github/workflows/ci.yml`.
- Add a pre-commit hook (gitleaks) so keys can't be committed.
- Keep secrets in Edge Function env / `--dart-define`, never in tracked files.
- Periodic audit: `git log -S 'AIzaSy' --oneline`.

## Status

- [x] Working-tree keys redacted (commit `69e172b`).
- [ ] **Keys rotated** — OWNER action in Google Cloud Console (do this first).
- [ ] History purged (optional, after rotation).
- [ ] CI secret scanning + pre-commit hook added.