#!/usr/bin/env python3
"""Attach official NTA answer keys to assets/questions/pyq_official.json.

Drop official answer-key PDFs into NEET_PYQ/ as KEY_<year>.pdf (NTA publishes
one provisional/final key per year), then run:

    python tools/enrich_with_keys.py                 # dry run, prints plan
    python tools/enrich_with_keys.py --apply         # writes the JSON

Keys are matched by (year, subject, question number). A year's keys are
written only when the parse is confident: at least half of that year's
questions matched, no conflicting duplicates. Otherwise the year is left
untouched and reported — a wrong key is worse than a missing one, because
the quiz engine must never grade against a guess.

Text extraction uses pypdf/PyPDF2 when available, else the `pdftotext`
binary. A plain-text key file can be supplied with --keys-text <path>
(year inferred from --year) for testing the parser without a PDF.
"""

import argparse
import json
import re
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
BANK = ROOT / "assets" / "questions" / "pyq_official.json"
KEY_DIR = ROOT / "NEET_PYQ"

SUBJECTS = ("Physics", "Chemistry", "Botany", "Zoology", "Biology")


def extract_text(path: Path) -> str:
    try:
        from pypdf import PdfReader  # type: ignore
    except ImportError:
        try:
            from PyPDF2 import PdfReader  # type: ignore
        except ImportError:
            PdfReader = None  # type: ignore
    if PdfReader is not None:
        reader = PdfReader(str(path))
        return "\n".join((page.extract_text() or "") for page in reader.pages)
    proc = subprocess.run(
        ["pdftotext", "-layout", str(path), "-"],
        capture_output=True, text=True, check=True,
    )
    return proc.stdout


def normalise_digit(value: str) -> int | None:
    """Map an answer token (1-4 or A-D) to a 1-based option number."""
    value = value.strip().upper()
    if value.isdigit() and 1 <= int(value) <= 4:
        return int(value)
    if len(value) == 1 and "A" <= value <= "D":
        return ord(value) - ord("A") + 1
    return None


# Patterns for the shapes official keys take, most explicit first:
#   "1. (2)"   "Q1: B"   "1 - 3"   "1) (4)"   "01. 2"
PATTERNS = [
    re.compile(r"(?m)^\s*(?:Q\.?\s*)?(\d{1,3})\s*[.):\-]\s*\(?([1-4A-Da-d])\)?\s*$"),
    re.compile(r"(?m)^\s*(?:Q\.?\s*)?(\d{1,3})\s*[.):\-]\s*\(?([1-4A-Da-d])\)?"),
]

# NTA book-code pages list answers as a flat grid of "qnum answer" pairs on
# one line, e.g. " 1   1   51   4   101   3   151   2". A line qualifies only
# when every token is a bare question number or a bare answer, alternating
# number-first and ending on an answer — headers, dates and page numbers
# (which contain words, dots or pipes) therefore never qualify.
GRID_TOKEN = re.compile(r"^\(?(?:\d{1,3}|[1-4A-Da-d])\)?$")


def parse_grid_line(line: str) -> list[tuple[int, int]]:
    """Return [(qnum, option_number), ...] when the line is a pure answer grid."""
    tokens = line.split()
    if len(tokens) < 2 or len(tokens) % 2 != 0:
        return []
    for token in tokens:
        if not GRID_TOKEN.match(token):
            return []
    pairs: list[tuple[int, int]] = []
    for i in range(0, len(tokens), 2):
        qnum = int(tokens[i].strip("()"))
        digit = normalise_digit(tokens[i + 1])
        # Anomalous entries (NTA has printed "5"/"E" for withdrawn or
        # disputed questions) skip their pair only; the rest of the row
        # still parses. Those questions simply stay unkeyed.
        if digit is None or not 1 <= qnum <= 200:
            continue
        pairs.append((qnum, digit))
    return pairs


def parse_key_text(text: str) -> dict[tuple[str, int], int]:
    """Parse key text into {(subject, qnum): option_number}.

    Subject sections are recognised by a line containing exactly a subject
    name; questions before any header belong to ''. Conflicting duplicates
    abort the whole parse (ValueError) rather than guessing.
    """
    answers: dict[tuple[str, int], int] = {}
    subject = ""
    lines = text.splitlines()
    for line in lines:
        stripped = line.strip()
        upper = stripped.upper()
        for name in SUBJECTS:
            if upper == name.upper() or upper.startswith(name.upper() + " SECTION"):
                subject = name
                break
        grid = parse_grid_line(stripped)
        if grid:
            for qnum, digit in grid:
                key = (subject, qnum)
                if key in answers and answers[key] != digit:
                    raise ValueError(
                        f"conflicting answers for {key}: {answers[key]} vs {digit}"
                    )
                answers[key] = digit
            continue
        matched = None
        for pattern in PATTERNS:
            matched = pattern.match(line)
            if matched:
                break
        if not matched:
            continue
        qnum = int(matched.group(1))
        digit = normalise_digit(matched.group(2))
        if digit is None:
            continue
        key = (subject, qnum)
        if key in answers and answers[key] != digit:
            raise ValueError(f"conflicting answers for {key}: {answers[key]} vs {digit}")
        answers[key] = digit
    return answers


def apply_keys(bank: dict, keys_by_year: dict[int, dict]) -> dict:
    """Return (new_bank, report). A year is written only if >=50% of its
    questions received a key and its parse had no conflicts."""
    report: dict[int, dict] = {}
    questions = bank["questions"]
    by_year: dict[int, list[dict]] = {}
    for q in questions:
        by_year.setdefault(q["year"], []).append(q)

    for year, year_questions in sorted(by_year.items()):
        keys = keys_by_year.get(year)
        if not keys:
            report[year] = {"status": "no key file", "matched": 0, "total": len(year_questions)}
            continue
        matched = 0
        pending: list[tuple[dict, str]] = []
        for q in year_questions:
            # Keys are per subject when sections exist, else subjectless.
            digit = keys.get((q["subject"], q["qnum"]))
            if digit is None:
                digit = keys.get(("", q["qnum"]))
            if digit is None:
                # CBSE-era keys label the biology section "Biology" while the
                # bank splits it into Botany/Zoology; a qnum is unique within
                # a year, so adopt it when exactly one section carries it.
                carriers = {
                    s: d for (s, n), d in keys.items() if n == q["qnum"] and s
                }
                if len(carriers) == 1:
                    digit = next(iter(carriers.values()))
            answer_text = (q.get("options") or {}).get(str(digit)) if digit else None
            if answer_text:
                pending.append((q, answer_text))
                matched += 1
        if matched * 2 <= len(year_questions):
            report[year] = {
                "status": f"low confidence ({matched}/{len(year_questions)}), skipped",
                "matched": matched,
                "total": len(year_questions),
            }
            continue
        for q, answer_text in pending:
            q["correctAnswer"] = answer_text
        report[year] = {"status": "applied", "matched": matched, "total": len(year_questions)}
    return bank, report


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--apply", action="store_true", help="write the bank back to disk")
    parser.add_argument("--keys-text", type=Path, help="plain-text answer key (one year)")
    parser.add_argument("--year", type=int, help="year for --keys-text")
    args = parser.parse_args()

    keys_by_year: dict[int, dict] = {}
    if args.keys_text:
        if not args.year:
            parser.error("--year is required with --keys-text")
        keys_by_year[args.year] = parse_key_text(args.keys_text.read_text(errors="ignore"))
    else:
        for key_pdf in sorted(KEY_DIR.glob("KEY_*.pdf")):
            m = re.search(r"KEY_(\d{4})", key_pdf.name)
            if not m:
                continue
            year = int(m.group(1))
            try:
                keys_by_year[year] = parse_key_text(extract_text(key_pdf))
            except ValueError as exc:
                print(f"{key_pdf.name}: parse aborted ({exc}); year skipped", file=sys.stderr)

    if not keys_by_year:
        print("No KEY_<year>.pdf files in NEET_PYQ/ and no --keys-text given.")
        return 1

    bank = json.loads(BANK.read_text(errors="ignore"))
    bank, report = apply_keys(bank, keys_by_year)
    for year, info in sorted(report.items()):
        print(f"{year}: {info['status']} ({info['matched']}/{info['total']})")

    if args.apply:
        BANK.write_text(json.dumps(bank, ensure_ascii=False, indent=1))
        print(f"Wrote {BANK.relative_to(ROOT)}")
    else:
        print("Dry run — pass --apply to write keys into the bank.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
