# NEET PYQ Pipeline

Real previous-year questions extracted from the scanned-downloaded PDFs in
`NEET_PYQ/` into a structured, reviewable JSON bank.

## What exists today

| Stage | Tool | Output |
|---|---|---|
| Layout text | `tools/extract_pyq_text.py` | `outputs/pyq_text/neet_<year>.txt` |
| Parse to MCQs | `tools/parse_pyq_v3.py` | `outputs/pyq_parsed/neet_<year>.json` |
| Shipped asset | (combined in-run) | `assets/questions/pyq_official.json` |

**Current bank: 817 text-complete questions** across 2015–2018 and 2021–2022
(4 options each, subject-tagged). Question *numbering* is per-paper and
faithful to the PDF. **255 of them (2021: 177, 2022: 78) carry official
answer keys**; the 2015–2018 rows are still key-less.

## Honest limitations

1. **`correctAnswer` is null for 2015–2018.** Official NTA final keys for
   2021/2022 are attached (see `key_sources` in the bank header); the
   CBSE-era keys for 2015–2018 have no obtainable official source yet.
   Key-less rows stay review/practice *content*, not auto-gradable MCQs —
   the app must not score them. Do not fabricate keys.
2. **2019 and 2020 and 2023/2024 are excluded.** 2019's PDF is a solutions
   book, not a question paper; 2020/2023/2024 PDFs are pure scanned images
   (0 extractable chars) and need OCR — out of scope until OCR tooling is added.
3. **Formula-heavy questions are skipped.** Options rendered as vector
   images in the PDF can't be extracted by text means; those rows are
   flagged `incomplete` and dropped from the shipped set (visible per-year in
   `outputs/pyq_parsed/neet_<year>.json` under `total_parsed` vs `complete`).
4. **Cross-column bleed.** Two-column pages occasionally interleave text from
   the neighbouring column (parser chooses the better of two de-column
   strategies per page). Spot-verify before trusting any specific question.

## Rebuilding the bank

```bash
python tools/extract_pyq_text.py     # PDFs -> layout text
python tools/parse_pyq_v3.py         # text -> per-year JSON + asset
```

## Next steps to production-grade

1. ~~Obtain official NTA answer keys~~ — **done for 2021/2022**:
   `NEET_PYQ/KEY_2021.pdf` (NTA final key, BOOK O1 — matches the bank's
   2021 booklet code) and `NEET_PYQ/KEY_2022.pdf` (NTA final key, SET R6 —
   matches the bank's 2022 booklet code); source URLs are recorded in the
   bank's `key_sources` header. `python tools/enrich_with_keys.py [--apply]`
   attaches `correctAnswer` by (subject, question number) and refuses
   low-confidence years (≤50% matched or conflicting duplicates) so a bad
   parse can never write guesses. **Remaining:** official CBSE-era keys for
   2015–2018 (cbse.nic.in era; not reachable from current mirrors) — until
   then those years stay review-only.
2. Add OCR (e.g. Tesseract) for 2020/2023/2024 scanned papers.
3. `PyqImportService` already imports the bank safely: keyed rows become
   gradable, null-key rows are skipped (`skippedNoKey`). Re-run enrichment
   whenever a new official key PDF lands in `NEET_PYQ/`.
