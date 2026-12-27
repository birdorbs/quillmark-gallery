"""Proves the zine quill's imposition from the PDFs it renders.

For both formats on both papers, and for the reading-order output, it renders documents whose
every page carries its own number, then reads back from each PDF where each page landed: which
sheet and side, which cell, at what rotation, and which of its edges is the spine. It checks
that against the convention the brief follows, and against what folding needs, page by page:

- mini: the convention's cell and turn for each of the eight pages; every page's head on the
  sheet's centre line and its foot on a sheet edge; each spread's two pages turned alike, side
  by side, sharing their spine on a crease.
- booklet: each sheet side holds two pages summing to N + 1 with the lower one on the right of a
  front; every recto on a right half; each recto backed, through a short-edge flip, by the next
  page; the sheets nest, outer first.
- pages: page n is PDF page n, upright, at the zine page's size.

Each inside page is found by its heading and again by its folio stamp, so a stamp placed apart
from its page fails too. With --strip DIR it also cuts each mini sheet into its panels, turns them
as read and lays them out in reading order, as a picture of the folded zine to look at.

With --mutate it checks itself: it copies the quill, swaps mini pages 3 and 4 and each booklet
back's two pages in the copy's plate, runs every case on the copy, and passes only if every
print-sheet case fails and every reading-order case still passes.

Usage, from the repository root:  python3 -I design/zine/impose-check.py [--strip DIR] [--mutate]
Needs pdfplumber, and Pillow and pdftoppm for --strip. Exits 1 on any failure.
"""

import math
import re
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

import pdfplumber

ROOT = Path(__file__).resolve().parents[2]
QUILL = ROOT / "quills" / "zine" / "0.1.0"
# The mutation --mutate makes in a copy of the plate: mini pages 3 and 4 trade cells, and each
# booklet back's two pages trade halves.
MUTATION = [
    ("    (2, 0, true),\n    (1, 0, true),\n", "    (1, 0, true),\n    (2, 0, true),\n"),
    ("    at-cell(0, 0, false, zine-page(2 + 2 * k))\n    at-cell(1, 0, false, zine-page(total - 1 - 2 * k))\n",
     "    at-cell(1, 0, false, zine-page(2 + 2 * k))\n    at-cell(0, 0, false, zine-page(total - 1 - 2 * k))\n"),
]
BIN = ROOT / "node_modules" / ".bin" / "quillmark"

PT = 1.0
INCH = 72 * PT
MM = INCH / 25.4
SHEETS = {"us_letter": (11 * INCH, 8.5 * INCH), "a4": (297 * MM, 210 * MM)}
MARGINS = {  # spine, fore-edge, head, foot, as the brief sets them
    "mini": (6 * MM, 0.4 * INCH, 6 * MM, 0.3 * INCH),
    "booklet": (0.5 * INCH, 0.4 * INCH, 0.5 * INCH, 0.5 * INCH),
}
# The one-sheet mini zine: page -> (column, row, turned), from the convention in the brief.
MINI = {1: (3, 1, False), 2: (3, 0, True), 3: (2, 0, True), 4: (1, 0, True),
        5: (0, 0, True), 6: (0, 1, False), 7: (1, 1, False), 8: (2, 1, False)}
TOL = 0.6  # points

failures = []


def fail(case, message):
    failures.append(f"{case}: {message}")
    print(f"  FAIL {message}")


def document(fmt, paper, output, inside):
    head = [
        "# document :: P1", "", "~~~yaml", "$quill: zine@0.1", f"format: {fmt}", f"paper: {paper}",
        f"output: {output}", "back_cover: PBACK", "~~~", "",
    ]
    for n in range(inside):
        head += ["# page ::", "", "~~~yaml", f"heading: P{n + 2}", "~~~", ""]
    return "\n".join(head)


def render(case, markdown, work):
    source = work / f"{case}.md"
    pdf = work / f"{case}.pdf"
    source.write_text(markdown)
    run = subprocess.run([str(BIN), "render", str(PLATE), str(source), "-o", str(pdf), "--today", "2026-12-23"],
                         capture_output=True, text=True)
    if run.returncode != 0:
        raise SystemExit(f"{case} did not render:\n{run.stdout}{run.stderr}")
    return pdf


def runs(page):
    """The page's text as runs of characters set along one baseline, with where each starts."""
    found, current = [], None
    for char in page.chars:
        a, b, _, _, e, f = char["matrix"]
        turn = round(math.degrees(math.atan2(b, a))) % 360
        origin = (e, page.height - f)
        if current and current["turn"] == turn and math.dist(current["next"], origin) < 2:
            current["text"] += char["text"]
        else:
            current = {"text": char["text"], "turn": turn, "origin": origin, "size": char["size"]}
            found.append(current)
        advance = char["adv"]
        current["next"] = (e + advance * math.cos(math.radians(turn)), page.height - f - advance * math.sin(math.radians(turn)))
    for run in found:
        run["text"] = run["text"].strip()
    return found


def locate(pdf):
    """Every page marker and folio stamp in the PDF: number -> list of finds."""
    marks, stamps = {}, {}
    with pdfplumber.open(pdf) as doc:
        sizes = [(p.width, p.height) for p in doc.pages]
        for index, page in enumerate(doc.pages):
            for run in runs(page):
                find = {"side": index, "turn": run["turn"], "origin": run["origin"], "size": run["size"]}
                if m := re.fullmatch(r"P(\d+|BACK)", run["text"]):
                    marks.setdefault(m.group(1), []).append(find)
                elif re.fullmatch(r"\d+", run["text"]):
                    stamps.setdefault(int(run["text"]), []).append(find)
    return marks, stamps, sizes


def one(case, table, key):
    finds = table.get(key, [])
    if len(finds) != 1:
        fail(case, f"page {key} found {len(finds)} times, not once")
        return None
    return finds[0]


def frame(find, cell_w, cell_h):
    """Where a find sits: its cell, and its start's inset from the cell's own left and top."""
    x, y = find["origin"]
    col, row = int(x // cell_w), int(y // cell_h)
    if find["turn"] == 0:
        inset = (x - col * cell_w, y - row * cell_h)
    elif find["turn"] == 180:
        inset = ((col + 1) * cell_w - x, (row + 1) * cell_h - y)
    else:
        inset = None
    return col, row, inset


def edges(col, row, turned, recto, cell_w, cell_h):
    """A page's spine, head and foot as sheet coordinates: an x, a y, a y."""
    left, right, top, bottom = col * cell_w, (col + 1) * cell_w, row * cell_h, (row + 1) * cell_h
    own_left, own_right = (right, left) if turned else (left, right)
    own_top, own_bottom = (bottom, top) if turned else (top, bottom)
    return (own_left if recto else own_right), own_top, own_bottom


def check_inset(case, number, inset, fmt, size):
    """The run starts at the content box's left edge, its baseline a cap height under its head."""
    spine, fore, head, _ = MARGINS[fmt]
    want = spine if number % 2 == 1 else fore
    if abs(inset[0] - want) > TOL:
        fail(case, f"page {number} starts {inset[0] / MM:.2f} mm in from its own left, not {want / MM:.2f} mm")
    if inset[1] < head + 0.55 * size - TOL or inset[1] > head + 0.7 * size + TOL:
        fail(case, f"page {number} starts {inset[1] / MM:.2f} mm under its head, not just under {head / MM:.2f} mm")


def pages_of(case, marks, stamps, total):
    """Each page's find: the marker for the covers and the written pages, else the stamp."""
    found = {}
    for number in range(1, total + 1):
        key = "BACK" if number == total else str(number)
        if key in marks:
            found[number] = one(case, marks, key)
        elif number not in (1, total):
            found[number] = one(case, stamps, number)
    return found


def check_stamps(case, marks, stamps, total, cell_of):
    for number in range(2, total):
        stamp = one(case, stamps, number)
        if stamp is None:
            continue
        if str(number) in marks:
            mark = marks[str(number)][0]
            if (stamp["side"], stamp["turn"]) != (mark["side"], mark["turn"]) or cell_of(stamp) != cell_of(mark):
                fail(case, f"page {number}'s stamp is not on page {number}")


def mini(case, paper, inside):
    pdf = render(case, document("mini", paper, "print_sheet", inside), WORK)
    marks, stamps, sizes = locate(pdf)
    sheet_w, sheet_h = SHEETS[paper]
    if len(sizes) != 1 or max(abs(sizes[0][0] - sheet_w), abs(sizes[0][1] - sheet_h)) > TOL:
        fail(case, f"the sheet is {sizes}, not one {sheet_w:.1f} x {sheet_h:.1f} pt page")
    cell_w, cell_h = sheet_w / 4, sheet_h / 2
    found = pages_of(case, marks, stamps, 8)
    placed = {}
    for number, find in sorted(found.items()):
        if find is None:
            continue
        col, row, inset = frame(find, cell_w, cell_h)
        turned = find["turn"] == 180
        placed[number] = (col, row, turned)
        if (col, row, turned) != MINI[number]:
            c, r, t = MINI[number]
            fail(case, f"page {number} is in column {col + 1}, row {row + 1}, turned {find['turn']}°; the convention puts it in column {c + 1}, row {r + 1}, turned {180 if t else 0}°")
            continue
        if inset is None:
            fail(case, f"page {number} is turned {find['turn']}°")
            continue
        if number in (1, 8) or str(number) in marks:
            check_inset(case, number, inset, "mini", find["size"])
        _, head, foot = edges(col, row, turned, number % 2 == 1, cell_w, cell_h)
        if abs(head - sheet_h / 2) > TOL or abs(foot - sheet_h / 2) < sheet_h / 2 - TOL:
            fail(case, f"page {number}'s head is not on the sheet's centre line, or its foot not on a sheet edge")
    if len(placed) != 8:
        fail(case, f"found {len(placed)} of 8 pages")
        return pdf
    for left, right in ((8, 1), (2, 3), (4, 5), (6, 7)):
        a, b = placed[left], placed[right]
        spine_a = edges(*a, False, cell_w, cell_h)[0]
        spine_b = edges(*b, True, cell_w, cell_h)[0]
        creases = [cell_w, 2 * cell_w, 3 * cell_w]
        if a[1] != b[1] or a[2] != b[2] or abs(spine_a - spine_b) > TOL or min(abs(spine_a - c) for c in creases) > TOL:
            fail(case, f"pages {left} and {right} do not face each other across a shared crease")
    check_stamps(case, marks, stamps, 8, lambda find: frame(find, cell_w, cell_h)[:2])
    return pdf


def booklet(case, paper, inside):
    pdf = render(case, document("booklet", paper, "print_sheet", inside), WORK)
    marks, stamps, sizes = locate(pdf)
    total = max(4, -(-(inside + 2) // 4) * 4)
    sheet_w, sheet_h = SHEETS[paper]
    if len(sizes) != total // 2:
        fail(case, f"{len(sizes)} sheet sides for {total} pages, not {total // 2}")
    for size in sizes:
        if max(abs(size[0] - sheet_w), abs(size[1] - sheet_h)) > TOL:
            fail(case, f"a sheet side is {size}, not {sheet_w:.1f} x {sheet_h:.1f} pt")
    cell_w = sheet_w / 2
    found = pages_of(case, marks, stamps, total)
    where = {}
    for number, find in sorted(found.items()):
        if find is None:
            continue
        col, row, inset = frame(find, cell_w, sheet_h)
        if find["turn"] != 0 or row != 0:
            fail(case, f"page {number} is turned {find['turn']}°")
            continue
        if number in (1, total) or str(number) in marks:
            check_inset(case, number, inset, "booklet", find["size"])
        if (col == 1) != (number % 2 == 1):
            fail(case, f"page {number} is on the {'right' if col else 'left'} half; a {'recto' if number % 2 else 'verso'} belongs on the {'right' if number % 2 else 'left'}")
        where[number] = (find["side"], col)
    if len(where) != total:
        fail(case, f"found {len(where)} of {total} pages")
        return pdf
    at = {spot: number for number, spot in where.items()}
    for (side, col), number in at.items():
        partner = at.get((side, 1 - col))
        if partner is None or number + partner != total + 1:
            fail(case, f"page {number} shares its side with page {partner}; a saddle-stitched side holds two pages summing to {total + 1}")
        if number % 2 == 1:
            behind = at.get((side + 1 if side % 2 == 0 else side - 1, 1 - col))
            if behind != number + 1:
                fail(case, f"page {number} is backed by page {behind} through a short-edge flip, not by page {number + 1}")
    for k in range(total // 4):
        if at.get((2 * k, 1)) != 1 + 2 * k:
            fail(case, f"sheet {k + 1}'s front right holds page {at.get((2 * k, 1))}, not page {1 + 2 * k}: the sheets do not nest outer first")
    check_stamps(case, marks, stamps, total, lambda find: (find["side"], frame(find, cell_w, sheet_h)[0]))
    return pdf


def reading(case, fmt, paper, inside):
    pdf = render(case, document(fmt, paper, "pages", inside), WORK)
    marks, stamps, sizes = locate(pdf)
    total = 8 if fmt == "mini" else max(4, -(-(inside + 2) // 4) * 4)
    sheet_w, sheet_h = SHEETS[paper]
    want = (sheet_w / 4, sheet_h / 2) if fmt == "mini" else (sheet_w / 2, sheet_h)
    if len(sizes) != total:
        fail(case, f"{len(sizes)} PDF pages for {total} zine pages")
    for size in sizes:
        if max(abs(size[0] - want[0]), abs(size[1] - want[1])) > TOL:
            fail(case, f"a page is {size[0]:.1f} x {size[1]:.1f} pt, not {want[0]:.1f} x {want[1]:.1f}")
    for number, find in sorted(pages_of(case, marks, stamps, total).items()):
        if find is None:
            continue
        if find["side"] != number - 1 or find["turn"] != 0:
            fail(case, f"page {number} is PDF page {find['side'] + 1}, turned {find['turn']}°")
        elif number in (1, total) or str(number) in marks:
            check_inset(case, number, frame(find, *want)[2], fmt, find["size"])
    return pdf


def strip(pdf, out):
    """The mini sheet cut into panels, each turned as read: the covers alone, the spreads paired."""
    from PIL import Image
    stem = out / pdf.stem
    subprocess.run(["pdftoppm", "-r", "100", "-png", "-singlefile", str(pdf), str(stem)], check=True)
    sheet = Image.open(f"{stem}.png").convert("RGB")
    w, h = sheet.width / 4, sheet.height / 2
    panels = {}
    for number, (col, row, turned) in MINI.items():
        panel = sheet.crop((round(col * w), round(row * h), round((col + 1) * w), round((row + 1) * h)))
        panels[number] = panel.rotate(180) if turned else panel
    pw, ph = panels[1].size
    gap = 24
    folded = Image.new("RGB", (8 * pw + 4 * gap, ph), "#b8b8b8")
    x = 0
    for spread in ((1,), (2, 3), (4, 5), (6, 7), (8,)):
        for number in spread:
            folded.paste(panels[number], (x, 0))
            x += pw
        x += gap
    folded.save(out / f"{pdf.stem}-folded.png")


PLATE = QUILL


def run_cases(out):
    """Every case, in order; returns each case's name and whether it passed."""
    cases = []
    for paper in SHEETS:
        for inside in (6, 2):
            cases.append((f"mini-{paper}-{inside}", lambda c, p=paper, i=inside: mini(c, p, i)))
        for inside in (6, 3, 38):
            cases.append((f"booklet-{paper}-{inside}", lambda c, p=paper, i=inside: booklet(c, p, i)))
        cases.append((f"pages-mini-{paper}", lambda c, p=paper: reading(c, "mini", p, 6)))
        cases.append((f"pages-booklet-{paper}", lambda c, p=paper: reading(c, "booklet", p, 7)))
    results = []
    for case, check in cases:
        before = len(failures)
        print(case)
        pdf = check(case)
        if out is not None and case.startswith("mini-") and case.endswith("-6"):
            strip(pdf, out)
        passed = len(failures) == before
        print(f"  {'ok' if passed else 'FAILED'}")
        results.append((case, passed))
    return results


def mutated(work):
    """A copy of the quill whose plate carries MUTATION."""
    copy = work / "mutated"
    shutil.copytree(QUILL, copy)
    plate = copy / "plate.typ"
    text = plate.read_text()
    for old, new in MUTATION:
        if text.count(old) != 1:
            raise SystemExit(f"--mutate: the plate no longer holds, once, the lines it swaps:\n{old}")
        text = text.replace(old, new)
    plate.write_text(text)
    return copy


def main():
    global WORK, PLATE
    out = None
    if "--strip" in sys.argv:
        out = Path(sys.argv[sys.argv.index("--strip") + 1])
        out.mkdir(parents=True, exist_ok=True)
    mutate = "--mutate" in sys.argv
    with tempfile.TemporaryDirectory() as work:
        WORK = Path(work)
        if mutate:
            PLATE = mutated(WORK)
        results = run_cases(out)
    failed = [case for case, passed in results if not passed]
    print(f"\n{len(results)} cases, {len(failures)} failures")
    if not mutate:
        sys.exit(1 if failures else 0)
    # The mutation moves pages on the print sheet and nothing in reading order.
    missed = [case for case, passed in results if passed and not case.startswith("pages-")]
    wrong = [case for case in failed if case.startswith("pages-")]
    sheets = sum(1 for case, _ in results if not case.startswith("pages-"))
    print(f"mutated plate: {sheets - len(missed)} of {sheets} print-sheet cases failed, as they must")
    for case in missed:
        print(f"  MISSED {case} passed on the mutated plate")
    for case in wrong:
        print(f"  WRONG {case} failed, though the mutation leaves reading order alone")
    sys.exit(1 if missed or wrong else 0)


if __name__ == "__main__":
    main()
