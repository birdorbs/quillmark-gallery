"""Reads the Swiss QR Code back from rasters and compares it, line by line, with chapter 4 of the
Swiss Implementation Guidelines for the QR-bill 2.4.

    python3 design/swiss_qr_invoice/decode.py [--samples <directory of SIX's sample data>]

The expected lines are worked out here from each document, not by the quill. The faulty documents
must print no code and warn at the field named. Needs quillmark and pdftoppm on the path, and
zxing-cpp, opencv-python-headless, Pillow and PyYAML.
"""
import copy, json, re, subprocess, sys, tempfile, unicodedata
from decimal import Decimal as D, ROUND_HALF_UP
from pathlib import Path
import cv2, yaml, zxingcpp
from PIL import Image

ROOT = Path(__file__).resolve().parents[2]
QUILL = ROOT / 'quills/swiss_qr_invoice/0.1.0'
FIXTURES = Path(__file__).parent / 'fixtures'
WORD = dict(english='Invoice', german='Rechnung', french='Facture', italian='Fattura')
NAMES = ['QR type', 'version', 'coding', 'IBAN'] + [f'{who} {part}' for who in ('creditor', 'ultimate creditor') for part in ('type', 'name', 'street', 'number', 'postal code', 'town', 'country')] \
    + ['amount', 'currency'] + [f'debtor {part}' for part in ('type', 'name', 'street', 'number', 'postal code', 'town', 'country')] + ['reference type', 'reference', 'message', 'trailer']
FOLD = str.maketrans({'’': "'", '‘': "'", '“': '"', '”': '"', '„': '"', '–': '-', '—': '-'})
tmp = Path(tempfile.mkdtemp())
failed = 0

def say(ok, what):
    global failed
    failed += not ok
    print(('ok   ' if ok else 'FAIL ') + what)

def cents(x): return x.quantize(D('0.01'), ROUND_HALF_UP)

def balance(doc):
    groups = {}
    for row in doc.get('items') or []:
        rate = row.get('vat_rate')
        line = cents(D(str(row.get('quantity', 1))) * D(str(row['rate'])))
        groups[rate] = groups.get(rate, D(0)) + line
    total = D(0)
    for rate, gross in groups.items():
        base = gross - cents(gross * D(str(doc.get('discount_rate', 0))) / 100)
        total += base + cents(base * D(str(rate or 0)) / 100)
    return total - D(str(doc.get('amount_paid', 0)))

def clean(x): return re.sub(r'\s+', ' ', unicodedata.normalize('NFC', str(x or '')).translate(FOLD)).strip()

def expected(doc):
    pay, seller, buyer = doc['payment'], doc['from'], doc.get('bill_to') or {}
    address = lambda r, name=None: ['S', clean(name or r['name']), clean(r.get('street')), clean(r.get('building_number')), clean(r.get('postal_code')), clean(r.get('town')), r.get('country', 'CH')]
    ref = re.sub(r'\s', '', str(pay.get('reference') or ''))
    message = clean(pay.get('message')) or ('' if ref or not doc.get('number') else (WORD[doc.get('language', 'english')] + ' ' if doc.get('items') else '') + str(doc['number']))
    return ['SPC', '0200', '1', re.sub(r'\s', '', pay['iban'])] + address(seller, pay.get('account_holder')) + [''] * 7 \
        + ['' if pay.get('open_amount') else f'{balance(doc):.2f}', doc.get('currency', 'CHF')] \
        + (address(buyer) if buyer.get('name') and buyer.get('postal_code') and buyer.get('town') else [''] * 7) \
        + ['NON' if not ref else 'SCOR' if ref.startswith('RF') else 'QRR', ref, message, 'EPD']

def write(doc, name):
    path = tmp / f'{name}.md'
    path.write_text('~~~\n$quill: swiss_qr_invoice@0.1\n$kind: main\n' + ''.join(f'{k}: {json.dumps(v, ensure_ascii=False, default=str)}\n' for k, v in doc.items()) + '~~~\n')
    return path

def read(path): return {k: v for k, v in yaml.safe_load(path.read_text().split('~~~')[1]).items() if k[0] != '$'}

def render(path):
    out = tmp / ((path.stem if path else 'example') + '.pdf')
    run = subprocess.run(['quillmark', 'render', str(QUILL), *([str(path)] if path else []), '-o', str(out), '--today', '2026-12-23'], capture_output=True, text=True)
    if run.returncode: raise SystemExit(run.stderr + run.stdout)
    return out, run.stderr + run.stdout

def codes(pdf, ppi):
    stem = tmp / f'{pdf.stem}-{ppi}'
    subprocess.run(['pdftoppm', '-r', str(ppi), '-png', str(pdf), str(stem)], check=True)
    page = sorted(tmp.glob(f'{stem.name}-*.png'))[-1]
    found = [r for r in zxingcpp.read_barcodes(Image.open(page)) if r.format == zxingcpp.BarcodeFormat.QRCode]
    second = cv2.QRCodeDetector().detectAndDecode(cv2.imread(str(page)))[0]
    return found, second

def compare(name, path, want, ppis=(150, 300)):
    pdf, _ = render(path)
    for ppi in ppis:
        found, second = codes(pdf, ppi)
        if len(found) != 1: say(False, f'{name} at {ppi} ppi: {len(found)} codes'); continue
        got = found[0].bytes.decode('utf-8').split('\n')
        wrong = [f'{n}: {g!r}, expected {w!r}' for n, g, w in zip(NAMES, got, want) if g != w]
        if found[0].bytes != '\n'.join(want).encode(): wrong.append(f'the bytes differ, {len(got)} lines')
        say(not wrong, f'{name} at {ppi} ppi: 31 lines, {len(found[0].bytes)} bytes, correction {found[0].ec_level}, second decoder {"agrees" if second == chr(10).join(want) else "reads nothing" if not second else "DIFFERS"}  ' + '; '.join(wrong))
        if found[0].ec_level != 'M' or (second and second != '\n'.join(want)): say(False, name)

def example(field):
    """What the example document holds: each field's own example, or its default."""
    if 'example' in field: return field['example']
    if field['type'] == 'object': return {key: example(it) for key, it in field['properties'].items()}
    return field.get('default', '')

schema = yaml.safe_load((QUILL / 'Quill.yaml').read_text())['schema']['main']['fields']
compare('example', None, expected({key: example(field) for key, field in schema.items()}))
for path in sorted(FIXTURES.glob('*.md')):
    if path.stem not in ('credit', 'paid', 'unusable'): compare(path.stem, path, expected(read(path)))
for name in ('credit', 'paid', 'unusable'):
    pdf, _ = render(FIXTURES / f'{name}.md')
    say(not codes(pdf, 200)[0], f'{name}: no code')

def iban(country, bank):
    n = int(''.join(str(int(c, 36)) for c in bank + country + '00'))
    return f'{country}{98 - n % 97:02d}{bank}'

base = read(FIXTURES / 'minimal.md')
def variant(**changes):
    doc = copy.deepcopy(base)
    for key, value in changes.items():
        at = doc; *path, last = key.split('__')
        for step in path: at = at[step]
        at[last] = value
    return doc

QR, PLAIN = 'CH5831999000055501420', base['payment']['iban']
good = {
    'umlauts and €': variant(from__name='Çağla Šťastný & Œuvre ŁØ', payment__message='Größe €5 ñ ç ß ș Ț'),
    'the least amount': variant(items=[dict(description='x', quantity=1, rate=0.01)]),
    'the greatest amount': variant(items=[dict(description='x', quantity=1, rate=999999999.99)]),
    'the first and last QR bank number': variant(payment__iban=iban('CH', '30000' + '0' * 12), payment__reference='21 00000 00003 13947 14300 09017'),
    'a creditor reference in small letters': variant(payment__reference='rf18 5390 0754 7034'),
    'the longest payload, two bytes a letter': variant(from__name='Ä' * 70, from__street='Ö' * 70, from__building_number='ü' * 16, from__postal_code='9' * 16, from__town='é' * 35, from__country='DE', bill_to__country='DE', bill_to__name='Ä' * 70, bill_to__street='Ö' * 70, bill_to__building_number='ü' * 16, bill_to__postal_code='1' * 16, bill_to__town='é' * 35, payment__message='M' * 120),
}
# What people type, and what the code must hold in its place.
tidied = {
    'accents typed apart from their letters': (variant(from__name='Zoe\u0301 Mu\u0308ller'), 'creditor name', 'Zoé Müller'),
    'a postal code after CH-': (variant(from__postal_code='CH-3011'), 'creditor postal code', '3011'),
    'a postal code after FL-': (variant(bill_to__postal_code='FL-9490', bill_to__town='Vaduz', bill_to__country='LI'), 'debtor postal code', '9490'),
    'a postal code after D-': (variant(bill_to__postal_code='D-78462', bill_to__town='Konstanz', bill_to__country='DE'), 'debtor postal code', '78462'),
    'a Polish postal code': (variant(bill_to__postal_code='00-950', bill_to__town='Warszawa', bill_to__country='PL'), 'debtor postal code', '00-950'),
    'a British postcode': (variant(bill_to__postal_code='EC1A 1BB', bill_to__town='London', bill_to__country='gb'), 'debtor country', 'GB'),
    'hyphens in the IBAN': (variant(payment__iban='CH49-0000-0000-0555-0142-0'), 'IBAN', PLAIN),
    'a zero-width space': (variant(from__town='Be\u200brn'), 'creditor town', 'Bern'),
}
for name, (doc, part, value) in tidied.items():
    want = expected(doc)
    want[NAMES.index(part)] = value
    compare(name, write(doc, re.sub(r'\W', '-', name)), want, (300,))

for name, doc in good.items():
    want = expected(doc)
    want[NAMES.index('reference')] = want[NAMES.index('reference')].upper()
    if want[NAMES.index('reference')].startswith('RF'): want[NAMES.index('reference type')] = 'SCOR'
    compare(name, write(doc, re.sub(r'\W', '-', name)), want, (300,))

faulty = {
    'a mistyped IBAN': (variant(payment__iban=PLAIN[:-1] + '1'), 'payment.iban'),
    'an IBAN one digit short': (variant(payment__iban=PLAIN[:-1]), 'payment.iban'),
    'a German IBAN': (variant(payment__iban='DE47000000000005550142'), 'payment.iban'),
    'no IBAN': (variant(payment__iban=''), 'payment.iban'),
    'a QR-IBAN without a reference': (variant(payment__iban=QR), 'payment.reference'),
    'a QR-IBAN in EUR': (variant(payment__iban=QR, payment__reference='210000000003139471430009017', currency='EUR'), 'payment.iban'),
    'a QR-IBAN with a creditor reference': (variant(payment__iban=QR, payment__reference='RF18539007547034'), 'payment.reference'),
    'a QR reference with a wrong check digit': (variant(payment__iban=QR, payment__reference='210000000003139471430009018'), 'payment.reference'),
    'a QR reference of 26 digits': (variant(payment__iban=QR, payment__reference='21000000000313947143000901'), 'is 7'),
    'a QR reference of zeros': (variant(payment__iban=QR, payment__reference='0' * 27), 'payment.reference'),
    'an IBAN with a QR reference': (variant(payment__reference='210000000003139471430009017'), 'payment.reference'),
    'a creditor reference with wrong check digits': (variant(payment__reference='RF19539007547034'), 'payment.reference'),
    'free text as a reference': (variant(payment__reference='Invoice 7'), 'payment.reference'),
    'a character outside the set': (variant(from__name='Σοφία'), 'from.name'),
    'an emoji in the message': (variant(payment__message='Merci 🙂'), 'payment.message'),
    'a name of 71 characters': (variant(from__name='N' * 71), 'from.name'),
    'no postal code for the seller': (variant(from__postal_code=''), 'from.postal_code'),
    'a country that is no code': (variant(from__country='1X'), 'from.country'),
    'a country people take for a code': (variant(from__country='UK'), 'Type GB'),
    'two letters that are no country': (variant(from__country='XX'), 'from.country'),
    'a Swiss postal code of five digits': (variant(from__postal_code='30110'), 'from.postal_code'),
    "another country's letters before the postal code": (variant(from__postal_code='SI-1000'), 'from.postal_code'),
    'too great an amount': (variant(items=[dict(description='x', quantity=2, rate=999999999)]), 'main.items'),
    'a payload past version 25': (variant(from__name='Ä' * 70, from__street='Ö' * 70, from__building_number='ü' * 16, from__postal_code='ö' * 16, from__town='é' * 35, from__country='DE', bill_to__country='DE', bill_to__name='Ä' * 70, bill_to__street='Ö' * 70, bill_to__building_number='ü' * 16, bill_to__postal_code='ö' * 16, bill_to__town='é' * 35, payment__message='ä' * 140), 'payment.message'),
}
for name, (doc, field) in faulty.items():
    pdf, said = render(write(doc, re.sub(r'\W', '-', name)))
    count = len(codes(pdf, 200)[0]) if 'typst::plate_warning' in said else 1
    say(count == 0 and field in said, f'{name}: no code, warned with "{field}"')

if '--samples' in sys.argv:
    # SIX's own data, typed into the form and read back. They predate the end of combined addresses.
    for path in sorted(Path(sys.argv[sys.argv.index('--samples') + 1]).rglob('*.txt')):
        want = path.read_text(encoding='utf-8-sig').replace('\r', '').split('\n')
        want += [''] * (31 - len(want))
        if want[0] != 'SPC' or want[4] != 'S' or want[20] not in ('S', ''): print(f'skip {path.stem}: combined address or no data'); continue
        party = lambda at: dict(zip(('name', 'street', 'building_number', 'postal_code', 'town', 'country'), want[at:at + 6]))
        doc = dict(issued='2026-01-05', items=[dict(description='Sample', quantity=1, rate=float(want[18] or 1))], currency=want[19], bill_to=party(21) if want[20] else {}, **{'from': party(5)},
                   payment=dict(iban=want[3], reference=want[28], message=want[29], open_amount=want[18] == ''))
        if want[19] == 'EUR' and want[27] == 'QRR' or want[18] and float(want[18]) == 0: print(f'skip {path.stem}: not payable under 2.4'); continue
        compare(f'SIX {path.stem}', write(doc, re.sub(r'\W', '-', path.stem)), want[:31], (200,))

print(f'{failed} failed'); sys.exit(failed > 0)
