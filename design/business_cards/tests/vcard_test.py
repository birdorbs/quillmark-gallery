"""Tests of the business cards' contact code.

1. The rules in quills/business_cards/0.1.0/vcard.typ, case by case, compiled on their own.
2. The quill's example rendered, and each QR code read back from the PNG and compared whole.
3. Each fixture whose rows carry `# N:` and `# FN:` comments (the naming cases, the scripts and
   the maximal file) rendered by the quill, each QR code read back from the PNG, checked to be a
   whole vCard and compared with them; for the maximal file, every property must be kept.

Run from the repository root: python3 -I design/business_cards/tests/vcard_test.py
It needs the quillmark CLI on PATH, and numpy and Pillow for the second part.
"""

import json
import os
import re
import shutil
import subprocess
import sys
import tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.abspath(os.path.join(HERE, "..", "..", ".."))
QUILL = os.path.join(ROOT, "quills", "business_cards", "0.1.0")
FIXTURES = os.path.join(ROOT, "design", "business_cards", "fixtures")
sys.path.insert(0, HERE)

from qr_read import read_qr  # noqa: E402

CRLF = "\r\n"


def card(*lines):
    return CRLF.join(("BEGIN:VCARD", "VERSION:3.0") + lines + ("END:VCARD",)) + CRLF


# (what it shows, name-parts arguments, expected family, given, suffixes, found)
NAMES = [
    ("the last word files", ("Ines Calloway",), "Calloway", "Ines", [], True),
    ("a hyphen holds a family name together", ("Rafael Ndiaye-Brooks",), "Ndiaye-Brooks", "Rafael", [], True),
    ("one word is the family name", ("Teodora",), "Teodora", "", [], True),
    ("a suffix follows the comma", ("Dana Whitcombe, PE",), "Whitcombe", "Dana", ["PE"], True),
    ("each comma opens a suffix", ("Dana Whitcombe, PE, LEED AP",), "Whitcombe", "Dana", ["PE", "LEED AP"], True),
    ("spaces are squashed", ("  Ines   Calloway ,  Jr. ",), "Calloway", "Ines", ["Jr."], True),
    ("a compound family name", ("Lucía García Márquez", "García Márquez"), "García Márquez", "Lucía", [], True),
    ("the family name first", ("Kobayashi Hana", "Kobayashi"), "Kobayashi", "Hana", [], True),
    ("a family name in the middle", ("Nguyễn Thị Minh Châu", "Nguyễn"), "Nguyễn", "Thị Minh Châu", [], True),
    ("found whatever its case", ("Ludwig van Beethoven", "Van Beethoven"), "van Beethoven", "Ludwig", [], True),
    ("found only as whole words", ("Anna Bergström", "Berg"), "Berg", "Anna Bergström", [], False),
    ("not found", ("Lucía García", "Márquez"), "Márquez", "Lucía García", [], False),
    ("a family name and a suffix", ("Kobayashi Hana, PhD", "Kobayashi"), "Kobayashi", "Hana", ["PhD"], True),
    ("a generation needs no comma", ("Martin Ruiz Jr.",), "Ruiz", "Martin", ["Jr."], True),
    ("a numeral generation", ("Christopher Montgomery-Abernathy III",), "Montgomery-Abernathy", "Christopher", ["III"], True),
    ("a generation before a credential", ("Martin Ruiz Sr, PE",), "Ruiz", "Martin", ["Sr", "PE"], True),
    ("a generation and a family name", ("Kobayashi Hana Jr.", "Kobayashi"), "Kobayashi", "Hana", ["Jr."], True),
    ("a family name that ends with the generation", ("Henry Ford II", "Ford II"), "Ford II", "Henry", [], True),
    ("two words keep their last", ("Sammy Jr.",), "Jr.", "Sammy", [], True),
    ("a closing V is an initial", ("Anand Kumar V",), "V", "Anand Kumar", [], True),
    ("a generation only as a whole word", ("Ines Calloway Junior",), "Junior", "Ines Calloway", [], True),
    ("Cyrillic", ("Олена Коваленко",), "Коваленко", "Олена", [], True),
    ("no name", ("",), "", "", [], True),
]

ESCAPES = [
    ("plain", "Fernhollow Joinery", "Fernhollow Joinery"),
    ("comma", "Smith, Jones & Co", "Smith\\, Jones & Co"),
    ("semicolon", "Alpha; Beta", "Alpha\\; Beta"),
    ("backslash", "A\\B", "A\\\\B"),
    ("line break", "One\nTwo", "One\\nTwo"),
]

URLS = [
    ("a bare host", "fernhollow.example", "https://fernhollow.example"),
    ("a path", "fernhollow.example/shop", "https://fernhollow.example/shop"),
    ("a scheme", "http://fernhollow.example", "http://fernhollow.example"),
    ("a port is no scheme", "fernhollow.example:8080", "https://fernhollow.example:8080"),
    ("blank", "", ""),
]

FULL = dict(
    name="Ines Calloway",
    organization="Fernhollow Joinery",
    title="Founder and Lead Joiner",
    phone="(541) 555-0128",
    email="ines@fernhollow.example",
    website="fernhollow.example",
    address=["41 Mill Race Lane", "Hood River, OR 97031"],
)

CARDS = [
    ("the example's first card", FULL, card(
        "N:Calloway;Ines;;;",
        "FN:Ines Calloway",
        "ORG:Fernhollow Joinery",
        "TITLE:Founder and Lead Joiner",
        "TEL;TYPE=WORK,VOICE:(541) 555-0128",
        "EMAIL;TYPE=INTERNET:ines@fernhollow.example",
        "URL:https://fernhollow.example",
        "ADR;TYPE=WORK:;;41 Mill Race Lane\\nHood River\\, OR 97031;;;;",
    )),
    ("leaving out the address and the title", dict(FULL, **{"leave-out": ["ADR", "TITLE"]}), card(
        "N:Calloway;Ines;;;",
        "FN:Ines Calloway",
        "ORG:Fernhollow Joinery",
        "TEL;TYPE=WORK,VOICE:(541) 555-0128",
        "EMAIL;TYPE=INTERNET:ines@fernhollow.example",
        "URL:https://fernhollow.example",
    )),
    ("suffixes and escapes", dict(name="Dana Whitcombe, PE, LEED AP", organization="Whitcombe; Ruiz, Engineers"), card(
        "N:Whitcombe;Dana;;;PE,LEED AP",
        "FN:Dana Whitcombe\\, PE\\, LEED AP",
        "ORG:Whitcombe\\; Ruiz\\, Engineers",
    )),
    ("a title", dict(name="Dr. Henry Louis Banks III, MD"), card(
        "N:Banks;Henry Louis;;Dr.;III,MD", "FN:Dr. Henry Louis Banks III\\, MD",
    )),
    ("titles without a full stop", dict(name="Prof Dr Banks", family="Banks"), card(
        "N:Banks;;;Prof,Dr;", "FN:Prof Dr Banks",
    )),
    ("only a title", dict(name="Dr."), card("N:Dr.;;;;", "FN:Dr.")),
    ("only a name", dict(name="Teodora"), card("N:Teodora;;;;", "FN:Teodora")),
    ("the organisation's own card", dict(FULL, name="", title="Ignored"), card(
        "N:;;;;",
        "FN:Fernhollow Joinery",
        "ORG:Fernhollow Joinery",
        "TEL;TYPE=WORK,VOICE:(541) 555-0128",
        "EMAIL;TYPE=INTERNET:ines@fernhollow.example",
        "URL:https://fernhollow.example",
        "ADR;TYPE=WORK:;;41 Mill Race Lane\\nHood River\\, OR 97031;;;;",
        "X-ABShowAs:COMPANY",
    )),
    ("blank address lines are dropped", dict(name="A B", address=["", "Hood River"]), card(
        "N:B;A;;;", "FN:A B", "ADR;TYPE=WORK:;;Hood River;;;;",
    )),
]


ADDRESS = "ADR;TYPE=WORK:;;41 Mill Race Lane\\nHood River\\, OR 97031;;;;"

# The codes of the quill's example, read back whole, back by back.
EXAMPLE = [
    card(
        "N:Calloway;Ines;;;",
        "FN:Ines Calloway",
        "ORG:Fernhollow Joinery",
        "TITLE:Founder and Lead Joiner",
        "TEL;TYPE=WORK,VOICE:(541) 555-0128",
        "EMAIL;TYPE=INTERNET:ines@fernhollow.example",
        "URL:https://fernhollow.example",
        ADDRESS,
    ),
    card(
        "N:Ndiaye-Brooks;Rafael;;;",
        "FN:Rafael Ndiaye-Brooks",
        "ORG:Fernhollow Joinery",
        "TITLE:Workshop Manager",
        "TEL;TYPE=WORK,VOICE:(541) 555-0127",
        "EMAIL;TYPE=INTERNET:rafael@fernhollow.example",
        "URL:https://fernhollow.example",
        ADDRESS,
    ),
]

# Properties every code of a fixture must keep, beyond its `# N:` and `# FN:` comments.
KEPT = {
    "maximal": ["ORG", "TITLE", "TEL;TYPE=WORK,VOICE", "EMAIL;TYPE=INTERNET", "URL", "ADR;TYPE=WORK"],
}


def typ(value):
    """A Python value as a Typst literal."""
    if isinstance(value, bool):
        return "true" if value else "false"
    if isinstance(value, str):
        return json.dumps(value, ensure_ascii=False)
    if isinstance(value, (list, tuple)):
        return "(" + "".join(typ(item) + ", " for item in value) + ")"
    raise TypeError(value)


def unit_plate():
    out = ['#import "vcard.typ": *', "#let failures = ()"]
    def check(label, got, want):
        out.append(
            f"#if {got} != {typ(want)} {{ failures.push({typ(label)} + \": got \" + repr({got}) + \", want \" + repr({typ(want)})) }}"
        )
    for label, args, family, given, suffixes, found in NAMES:
        call = f"name-parts({typ(args[0])}" + (f", family: {typ(args[1])}" if len(args) > 1 else "") + ")"
        out.append(f"#let n = {call}")
        for key, want in (("family", family), ("given", given), ("suffixes", suffixes), ("found", found)):
            check(f"name-parts, {label}, {key}", f"n.{key}", want)
    for label, value, want in ESCAPES:
        check(f"escape, {label}", f"escape({typ(value)})", want)
    for label, value, want in URLS:
        check(f"url, {label}", f"url({typ(value)})", want)
    for label, args, want in CARDS:
        call = "vcard(" + ", ".join(f"{key}: {typ(value)}" for key, value in args.items()) + ")"
        check(f"vcard, {label}", call, want)
    out.append('#if failures.len() > 0 { panic(failures.join("\\n")) }')
    out.append("All cases pass.")
    return "\n".join(out) + "\n"


def run(args):
    result = subprocess.run(["quillmark", *args, "--json"], capture_output=True, text=True)
    try:
        return json.loads(result.stdout)
    except json.JSONDecodeError:
        return {"ok": False, "diagnostics": [{"message": result.stdout + result.stderr}]}


def test_rules():
    count = sum(4 for _ in NAMES) + len(ESCAPES) + len(URLS) + len(CARDS)
    with tempfile.TemporaryDirectory() as work:
        quill = os.path.join(work, "vcard_test")
        os.mkdir(quill)
        shutil.copy(os.path.join(QUILL, "vcard.typ"), quill)
        with open(os.path.join(quill, "Quill.yaml"), "w") as f:
            f.write('quill:\n  name: vcard_test\n  version: "0.1.0"\n  backend: typst\n  description: Tests of vcard.typ\nschema:\n')
        with open(os.path.join(quill, "plate.typ"), "w") as f:
            f.write(unit_plate())
        report = run(["render", quill, "-o", os.path.join(work, "out.pdf")])
    if report.get("ok"):
        print(f"pass  vcard.typ: {count} checks")
        return True
    for diagnostic in report.get("diagnostics", []):
        print("fail  vcard.typ: " + diagnostic.get("message", ""))
    return False


def expectations(path):
    """The rows of a naming fixture, each with its expected N and FN, from the comments."""
    rows, current = [], None
    for line in open(path, encoding="utf-8"):
        if re.match(r"\s*- name:", line):
            current = {}
            rows.append(current)
        found = re.match(r"\s*# (N|FN): (.*)$", line)
        if found and current is not None:
            current[found.group(1)] = found.group(2)
    return rows


def codes(work, stem, document, count):
    """The text of each of the first `count` codes of a rendered document, one back after each
    front, or a reason it could not be read."""
    args = ["render", QUILL] + ([document] if document else [])
    report = run(args + ["-o", os.path.join(work, stem + ".png"), "--ppi", "300", "--today", "2026-12-23"])
    if not report.get("ok"):
        return "did not render"
    texts = []
    for i in range(count):
        page = os.path.join(work, f"{stem}-{2 * i + 2}.png")
        if not os.path.exists(page):
            page = os.path.join(work, f"{stem}.png")
        try:
            texts.append(read_qr(page).decode("utf-8"))
        except Exception as error:  # a page with no readable code
            return f"row {i + 1}: no code read ({error})"
    return texts


def plural(count, word):
    return f"{count} {word}" + ("" if count == 1 else "s")


def well_formed(text):
    return text.startswith("BEGIN:VCARD" + CRLF + "VERSION:3.0" + CRLF) and text.endswith(CRLF + "END:VCARD" + CRLF)


def test_example():
    with tempfile.TemporaryDirectory() as work:
        texts = codes(work, "example", None, len(EXAMPLE))
    if isinstance(texts, str):
        print(f"fail  example: {texts}")
        return False
    ok = True
    for i, (got, want) in enumerate(zip(texts, EXAMPLE)):
        if got != want:
            print(f"fail  example, row {i + 1}: read {got!r}, expected {want!r}")
            ok = False
    if ok:
        print(f"pass  example: {plural(len(texts), 'code')} read back whole")
    return ok


def test_fixtures():
    names = sorted(
        name for name in os.listdir(FIXTURES)
        if name.endswith(".md") and "# N:" in open(os.path.join(FIXTURES, name), encoding="utf-8").read()
    )
    passed = True
    with tempfile.TemporaryDirectory() as work:
        for name in names:
            stem = name[:-3]
            rows = expectations(os.path.join(FIXTURES, name))
            texts = codes(work, stem, os.path.join(FIXTURES, name), len(rows))
            if isinstance(texts, str):
                print(f"fail  {stem}: {texts}")
                passed = False
                continue
            ok = True
            for i, (row, text) in enumerate(zip(rows, texts)):
                lines = dict(line.split(":", 1) for line in text.split(CRLF) if ":" in line)
                if not well_formed(text):
                    print(f"fail  {stem}, row {i + 1}: not a whole vCard: {text!r}")
                    ok = False
                for key, want in row.items():
                    got = lines.get(key)
                    if got != want:
                        print(f"fail  {stem}, row {i + 1}: {key} read {got!r}, expected {want!r}")
                        ok = False
                for key in KEPT.get(stem, []):
                    if key not in lines:
                        print(f"fail  {stem}, row {i + 1}: {key} left out")
                        ok = False
            if ok:
                print(f"pass  {stem}: {plural(len(rows), 'code')} read back")
            passed = passed and ok
    return passed


if __name__ == "__main__":
    passed = test_rules()
    passed = test_example() and passed
    passed = test_fixtures() and passed
    sys.exit(0 if passed else 1)
