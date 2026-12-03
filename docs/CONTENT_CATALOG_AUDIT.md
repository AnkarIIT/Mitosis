# Mitos content catalog audit

Audit scope: the in-app Class 11/Class 12 chapter catalog and the current NEET UG 2026 syllabus structure. Counts below describe the app catalog; they are not a certification of complete syllabus coverage.

Reference: [Official NTA NEET UG 2026 syllabus](https://neet.nta.nic.in/document/syllabus-for-neet-ug-2026-examination/).

## Current app counts

| App section | Class 11 | Class 12 | Total |
|---|---:|---:|---:|
| Physics | 15 | 14 | 29 |
| Chemistry | 14 | 16 | 30 |
| Botany | 6 | 1 | 7 |
| Zoology | 8 | 3 | 11 |
| General Biology | 5 | 9 | 14 |
| Biology total | 19 | 13 | 32 |

Biology is shown as three student-facing sections. This is a navigation grouping, not a claim that every chapter is exclusively one discipline; foundational cell, genetics, ecology, and evolution content remains in General Biology.

## Coverage findings

- The catalog is based on a legacy NCERT chapter structure. It contains chapters no longer present in rationalised textbook editions and does not consistently mirror the current NTA unit headings.
- Physics contains the older `Physical World` entry and does not expose Experimental Skills as a dedicated syllabus section.
- Chemistry is arranged by textbook chapters and does not expose Practical Chemistry as a dedicated section.
- Biology chapter counts are present across the three sections, but the class split and chapter grouping still require a line-by-line reconciliation against the official NEET UG 2026 syllabus before the app can claim complete coverage.
- The app must not label all listed chapters as current NEET syllabus content until that reconciliation and an expert content review are complete.

## NCERT PDF distribution

The repository contains NCERT chapter PDFs for local development, but the app build excludes `assets/ncert_books/` and extracted NCERT text. Distribution is disabled in `NcertBookCatalog` pending written permission. The Resources screen provides a user-selected PDF path instead. Do not turn on bundled delivery or extracted textbook text without documented authorization.

Reference: [NCERT textbook copyright and terms of use](https://ncert.nic.in/textbook.php).

## Next content work

1. Reconcile every app chapter and unit with the official NEET UG 2026 syllabus.
2. Add explicit Physics Experimental Skills and Chemistry Practical Chemistry structures where required by the official syllabus.
3. Have a subject expert review the Botany, Zoology, and General Biology grouping and all mappings.
4. Obtain written distribution permission or use a lawful user-provided / authorized source for full NCERT chapter access.
5. Version bundled question content and review answer keys/explanations before each release.
