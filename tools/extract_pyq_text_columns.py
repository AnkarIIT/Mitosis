"""Column-aware text extraction from NEET PYQ PDFs.

Why this exists
---------------
pypdf ``extraction_mode="layout"`` (tools/extract_pyq_text.py) merges the
paper's two columns line-by-line: the PDF's text-showing operations span the
whole visual row, so left/right column fragments interleave and questions
bleed into each other (2022 Physics Q49's option even swallowed another
question's stem). This tool rebuilds true reading order from word-level
coordinates instead.

How it works
------------
1. ``pdftotext -bbox`` (poppler, already used elsewhere in the repo
   toolchain) gives every word a bounding box. Word-level boxes are required:
   pypdf's ``visitor_text`` only reports the start (x, y) of each whole text
   operation, and those operations span columns, so they cannot be split
   reliably.
2. Words are clustered into visual lines by vertical overlap / y-center
   proximity (poppler's y axis grows downward, so reading order is ascending
   yMin; this mirrors "y descending then x" in PDF user space).
3. Per page, the column gutter is detected as the modal x-band of wide
   (>= MIN_GUTTER_GAP pt) inter-word gaps that cross the middle of the page.
   The gutter is only trusted when most text rows straddle it (confidence
   gate), so single-column pages (instructions, covers) pass through
   unchanged.
4. Lines are split at the gutter: left-column text is emitted first, then the
   right column, each in natural top-to-bottom order. Centered headers/footers
   (full-width lines whose text is continuous across the gutter) are treated
   as page furniture: header/footer-band ones are dropped, mid-band ones are
   kept in flow inside the left column.
5. Pages are joined with the same ``===== PAGE BREAK =====`` marker the
   downstream parsers (tools/parse_pyq_v3.py) expect, so the output is a
   drop-in replacement for ``outputs/pyq_text/neet_YYYY.txt``.

Usage:
    python tools/extract_pyq_text_columns.py           # all digital years
    python tools/extract_pyq_text_columns.py 2022      # single year
    python tools/extract_pyq_text_columns.py 2022 --debug   # per-page stats
"""
import os
import subprocess
import sys
import xml.etree.ElementTree as ET

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
PDF_DIR = os.path.join(ROOT, "NEET_PYQ")
OUT_DIR = os.path.join(ROOT, "outputs", "pyq_text")

# Years whose PDFs contain digital text (2020/2023/2024 are scanned images).
DIGITAL_YEARS = [2015, 2016, 2017, 2018, 2019, 2021, 2022]

PAGE_BREAK = "\n\n===== PAGE BREAK =====\n\n"

MIN_GUTTER_GAP = 6.0    # pt; the 2022 paper's real gutter is only ~10pt wide
SPLIT_GAP = 8.0         # pt; border gap proving a row is two separate columns
GUTTER_BAND = (0.30, 0.70)  # gutter must cross this fraction of page width
MIN_CONFIDENCE = 0.30   # gutter needs straddling gaps on >= 30% of lines


def _bbox_pages(pdf_path: str):
    """Return one (page width, word boxes) pair per page via pdftotext -bbox."""
    proc = subprocess.run(
        ["pdftotext", "-bbox", pdf_path, "-"],
        capture_output=True, check=True,
    )
    root = ET.fromstring(proc.stdout)
    pages = []
    for page in root.iter():
        if page.tag.split("}")[-1] != "page":
            continue
        page_w = float(page.attrib.get("width", 595.0))
        words = []
        for el in page.iter():
            if el.tag.split("}")[-1] != "word":
                continue
            text = " ".join((el.text or "").split())
            if not text:
                continue
            words.append(
                {
                    "x0": float(el.attrib["xMin"]),
                    "x1": float(el.attrib["xMax"]),
                    "y0": float(el.attrib["yMin"]),
                    "y1": float(el.attrib["yMax"]),
                    "text": text,
                }
            )
        pages.append((page_w, words))
    return pages


def _median(values):
    vs = sorted(values)
    return vs[len(vs) // 2] if vs else 0.0


def cluster_lines(words):
    """Group words into visual lines (y proximity + vertical overlap)."""
    if not words:
        return []
    words = sorted(words, key=lambda w: ((w["y0"] + w["y1"]) / 2, w["x0"]))
    tol = max(2.0, 0.5 * _median(w["y1"] - w["y0"] for w in words))
    lines = []
    for w in words:
        yc = (w["y0"] + w["y1"]) / 2
        if lines:
            ln = lines[-1]
            overlap = min(ln["y1"], w["y1"]) - max(ln["y0"], w["y0"])
            wh = w["y1"] - w["y0"]
            if (wh > 0 and overlap >= 0.45 * wh) or abs(yc - ln["yc"]) <= tol:
                ln["words"].append(w)
                ln["y0"] = min(ln["y0"], w["y0"])
                ln["y1"] = max(ln["y1"], w["y1"])
                continue
        lines.append({"yc": yc, "y0": w["y0"], "y1": w["y1"], "words": [w]})
    for ln in lines:
        ln["words"].sort(key=lambda w: w["x0"])
        ln["yc"] = sum((w["y0"] + w["y1"]) / 2 for w in ln["words"]) / len(ln["words"])
    return lines


def find_gutter(words, page_w):
    """Best column boundary: the empty band the most text rows straddle.

    Line clustering MUST happen per column (the two columns run on different
    line pitches; a global y-cluster chains rows into one mega-line whose
    x-sorted text interleaves — the exact corruption this tool fixes). The
    split point is found geometrically among empty x-bands, scored by how
    many rows carry text abutting BOTH edges — the true column boundary wins
    over wider-but-one-sided bands (e.g. a ragged right edge in the band).
    """
    if not words:
        return None
    y_max = max(w["y1"] for w in words)
    body = [
        w for w in words
        if w["y0"] > 0.06 * y_max and w["y1"] < 0.94 * y_max
    ]
    if not body:
        body = words
    lo, hi = GUTTER_BAND[0] * page_w, GUTTER_BAND[1] * page_w
    intervals = sorted(
        (w["x0"], w["x1"]) for w in body if w["x1"] > lo and w["x0"] < hi
    )
    if not intervals:
        return None
    bands = []
    cur = lo
    for x0, x1 in intervals:
        if x0 > cur:
            bands.append((cur, x0))
        cur = max(cur, x1)
        if cur >= hi:
            break
    if cur < hi:
        bands.append((cur, hi))
    bands = [b for b in bands if b[1] - b[0] >= MIN_GUTTER_GAP]
    if not bands:
        return None
    # Rows = coarse y-bins; a row straddles a band when it has text ending
    # near the band's left edge AND text starting near its right edge.
    rows = {}
    for w in body:
        rows.setdefault(round(w["y0"] / 3), []).append(w)

    def straddles(band):
        s, e = band
        n = 0
        for rws in rows.values():
            if (
                any(abs(w["x1"] - s) <= 20 for w in rws)
                and any(abs(w["x0"] - e) <= 20 for w in rws)
            ):
                n += 1
        return n

    scored = sorted(bands, key=lambda b: (-straddles(b), b[0]))
    s, e = scored[0]
    if straddles((s, e)) < max(4, MIN_CONFIDENCE * len(rows)):
        return None
    return (s + e) / 2


def split_lines(lines, gutter):
    """Partition lines into left-column / right-column / full-width rows."""
    left, right, fullwidth = [], [], []
    for ln in lines:
        ws = ln["words"]
        lw = [w for w in ws if (w["x0"] + w["x1"]) / 2 < gutter]
        rw = [w for w in ws if (w["x0"] + w["x1"]) / 2 >= gutter]
        if not lw or not rw:
            (left if lw else right).append(ln)
            continue
        border_gap = None
        for a, b in zip(ws, ws[1:]):
            # Split only where the gutter genuinely falls inside a gap; the
            # previous "first pair whose centers straddle" rule cut through the
            # right column whenever the gutter estimate was a few points off.
            if a["x1"] <= gutter <= b["x0"]:
                border_gap = b["x0"] - a["x1"]
                break
        if border_gap is not None and border_gap >= SPLIT_GAP:
            left.append({**ln, "words": lw})
            right.append({**ln, "words": rw})
        else:
            fullwidth.append(ln)  # continuous text across the gutter
    return left, right, fullwidth


def render_page(words, page_w):
    """One page -> column-ordered text (left column, then right column)."""
    gutter = find_gutter(words, page_w)
    if gutter is None:
        lines = cluster_lines(words)
        if not lines:
            return ""
        streams = [lines]
    else:
        lw = [w for w in words if (w["x0"] + w["x1"]) / 2 < gutter]
        rw = [w for w in words if (w["x0"] + w["x1"]) / 2 >= gutter]
        left_lines = cluster_lines(lw)
        right_lines = cluster_lines(rw)
        left_lines.sort(key=lambda ln: ln["y0"])
        right_lines.sort(key=lambda ln: ln["y0"])
        streams = [left_lines, right_lines]
    out = []
    for stream in streams:
        for ln in stream:
            text = " ".join(w["text"] for w in ln["words"]).strip()
            if text:
                out.append(text)
    return "\n".join(out)


def extract_year(year: int, debug: bool = False) -> str:
    pdf_path = os.path.join(PDF_DIR, f"NEET_{year}.pdf")
    pages = _bbox_pages(pdf_path)
    texts = []
    for i, (page_w, words) in enumerate(pages, 1):
        text = render_page(words, page_w)
        if debug:
            lines = cluster_lines(words)
            gutter, peak = detect_gutter(lines, page_w)
            print(
                f"[{year}] page {i:2d}: words={len(words):4d} lines={len(lines):3d} "
                f"gutter={gutter and round(gutter, 1)} peak={peak}",
                file=sys.stderr,
            )
        texts.append(text)
    return PAGE_BREAK.join(texts)


def main() -> None:
    os.makedirs(OUT_DIR, exist_ok=True)
    args = [a for a in sys.argv[1:] if not a.startswith("-")]
    debug = "--debug" in sys.argv[1:]
    years = [int(a) for a in args] or DIGITAL_YEARS
    for year in years:
        text = extract_year(year, debug=debug)
        out_path = os.path.join(OUT_DIR, f"neet_{year}_columns.txt")
        with open(out_path, "w", encoding="utf-8") as f:
            f.write(text)
        print(f"{year}: {len(text)} chars -> {out_path}")


if __name__ == "__main__":
    main()
