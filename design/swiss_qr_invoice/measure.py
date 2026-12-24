"""Measures the payment part of rendered PDFs against the QR-bill's published dimensions.

    python3 design/swiss_qr_invoice/measure.py [--perforated] [--open] <render.pdf>...

Every figure is from the Swiss Implementation Guidelines for the QR-bill 2.4 (IG) or the Style
Guide 1.1 (SG), named beside its check. Positions come from the PDF, the code's edges from a raster
at 1200 ppi. Needs pdfplumber, Pillow and pdftoppm.
"""
import subprocess, sys, tempfile
from pathlib import Path
import pdfplumber
from PIL import Image

MM = 72 / 25.4
TITLES = {  # IG Annex C
    'Payment part': ('Receipt', 'Currency', 'Amount', 'Acceptance point', 'Account / Payable to', 'Separate before paying in', 'Payable by'),
    'Zahlteil': ('Empfangsschein', 'Währung', 'Betrag', 'Annahmestelle', 'Konto / Zahlbar an', 'Vor der Einzahlung abzutrennen', 'Zahlbar durch'),
    'Section paiement': ('Récépissé', 'Monnaie', 'Montant', 'Point de dépôt', 'Compte / Payable à', 'À détacher avant le versement', 'Payable par'),
    'Sezione pagamento': ('Ricevuta', 'Valuta', 'Importo', 'Punto di accettazione', 'Conto / Pagabile a', 'Da staccare prima del versamento', 'Pagabile da'),
}
failed = 0

def check(what, got, want, tolerance=0.05, source=''):
    global failed
    ok = abs(got - want) <= tolerance
    failed += not ok
    print(f"  {'ok  ' if ok else 'FAIL'} {what:<58}{got:8.2f} (want {want:g}) {source}")

def rule(what, ok, source='', detail=''):
    global failed
    failed += not ok
    print(f"  {'ok  ' if ok else 'FAIL'} {what:<58}{detail} {source}")

def runs(chars):
    """Characters of one line, size and face, as (text, x0, x1, baseline, size, font), in mm and pt."""
    out = []
    for c in chars:
        base = round(c['matrix'][5], 1)
        font = c['fontname'].split('+')[-1]
        if out and out[-1]['base'] == base and out[-1]['font'] == font and abs(c['x0'] - out[-1]['x1']) < 1:
            out[-1]['text'] += c['text']; out[-1]['x1'] = c['x1']
        else:
            out.append(dict(text=c['text'], x0=c['x0'], x1=c['x1'], base=base, size=c['size'], font=font))
    return out

def measure(path, perforated, opened):
    print(path)
    with pdfplumber.open(path) as pdf:
        page = next((p for p in pdf.pages if any(t in (p.extract_text() or '') for t in TITLES)), None)
        if page is None: rule('has a payment part', False); return
        number, H = page.page_number, float(page.height)
        check('page width', float(page.width) / MM, 210, source='SG 6'); check('page height', H / MM, 297)
        top = H - 105 * MM
        inside = [c for c in page.chars if c['top'] >= top - 0.1 and c['text'].strip()]
        spaced = [c for c in page.chars if c['top'] >= top - 0.1]
        text = runs(spaced)
        find = lambda s, x=0: next((r for r in text if r['text'].strip() == s and r['x0'] / MM >= x), None)
        title = next(t for t in TITLES if find(t))
        receipt, currency, amount, acceptance, payable, separate, debtor = TITLES[title]
        mm = lambda r: (r['x0'] / MM, (H - r['base']) / MM - 192)

        fonts = {c['fontname'].split('+')[-1] for c in inside}
        rule('typefaces', fonts <= {'LiberationSans', 'LiberationSans-Bold'}, 'IG 3.4', ' '.join(sorted(fonts)))
        black = {tuple(c['non_stroking_color']) if c['non_stroking_color'] is not None else () for c in inside}
        rule('text is black', all(sum(c[:3]) == 0 if len(c) != 4 else c[3] == 1 for c in black), 'IG 3.4', str(black))

        for word, x in ((receipt, 5), (title, 67)):
            check(f'"{word}" size', find(word)['size'], 11, source='IG 3.4'); check(f'"{word}" left edge', mm(find(word))[0], x, 0.4, 'SG 6')
            rule(f'"{word}" in bold', 'Bold' in find(word)['font'], 'IG 3.5.1')
        heading, small = find(payable, 100), find(payable)
        check('information section, left edge', mm(heading)[0], 118, 0.4, 'SG 6')
        values = {round(r['size'], 1) for r in text if r['x0'] / MM > 117 and 'Bold' not in r['font']}
        rule('payment part headings 6 to 8 pt', 6 <= heading['size'] <= 8.01, 'IG 3.4', f"{heading['size']:g}")
        rule('payment part values one size, 2 pt larger, to 10 pt', len(values) == 1 and abs(min(values) - heading['size'] - 2) < 0.1, 'IG 3.4', str(values))
        rule('amount headings the same size as the others', abs(find(currency, 62)['size'] - heading['size']) < 0.01 and abs(find(amount, 62)['size'] - heading['size']) < 0.01, 'IG 3.4')
        check('receipt headings size', small['size'], 6, source='IG 3.4')
        rv = {round(r['size'], 1) for r in text if r['x1'] / MM < 62 and 'Bold' not in r['font']}
        rule('receipt values 8 pt, no less than 6', all(6 <= v <= 8 for v in rv), 'IG 3.4, 3.6.2', str(rv))
        for word, x in ((currency, 5), (currency, 67)): check(f'"{word}" left edge', mm(find(word, x - 1))[0], x, 0.4, 'SG 6')
        a = find(acceptance); check('acceptance point, right edge', a['x1'] / MM, 57, 0.2, 'IG 3.6.4'); rule('acceptance point under the amount', mm(a)[1] > 82, 'SG 6')

        # Nothing printed in the 5 mm round the sections.
        left = [c for c in inside if c['x0'] / MM < 62]; right = [c for c in inside if c['x0'] / MM >= 62]
        code = (67, 113); y = lambda c: (c['top'] - top) / MM; y2 = lambda c: (c['bottom'] - top) / MM
        rule('receipt text inside 5..57 mm', min(c['x0'] for c in left) / MM >= 4.99 and max(c['x1'] for c in left) / MM <= 57.01, 'SG 6', f"{min(c['x0'] for c in left)/MM:.2f}..{max(c['x1'] for c in left)/MM:.2f}")
        rule('payment part text inside 67..205 mm', min(c['x0'] for c in right) / MM >= 66.99 and max(c['x1'] for c in right) / MM <= 205.01, 'SG 6', f"{min(c['x0'] for c in right)/MM:.2f}..{max(c['x1'] for c in right)/MM:.2f}")
        rule('text ends 5 mm above the foot', max(y2(c) for c in inside) <= 100, 'SG 6', f'{max(y2(c) for c in inside):.2f}')
        near = [c['text'] for c in right if c['x1'] / MM > code[0] - 5 and c['x0'] / MM < code[1] + 4.99 and y2(c) > 12.1 and y(c) < 67.9]
        rule('no text within 5 mm of the code', not near, 'IG 3.5.2', ''.join(near))

        # The lines to cut by, and the note above them.
        lines = [l for l in page.lines + page.rects if l['bottom'] >= top - 1]
        across = [l for l in lines if abs(l['width'] / MM - 210) < 0.2]; down = [l for l in lines if abs(l['height'] / MM - 105) < 0.2 and l['width'] < 2]
        if perforated: rule('no printed lines on perforated paper', not across and not down, 'IG 3.1')
        else:
            rule('one line across, one down', len(across) == 1 and len(down) == 1, 'IG 3.7')
            check('line across, from the foot', (H - across[0]['top']) / MM, 105, 0.15, 'IG 2.2'); check('line down, receipt width', down[0]['x0'] / MM, 62, 0.15, 'IG 2.2')
            note = next((r for r in runs(page.chars) if r['text'].strip() == separate), None)
            rule('note above the line, outside the slip', note is not None and note['base'] > 105 * MM, 'IG 3.7')

        # The corner marks of the empty fields.
        strokes = [l for l in page.lines if l['top'] >= top and max(l['width'], l['height']) / MM < 4]
        if not opened: rule('no corner marks', not strokes, 'IG 3.1')
        else:
            for name, (x0, x1), (y0, y1), (w, h) in (
                ('receipt payer', (4, 58), (12, 67), (52, 20)), ('receipt amount', (20, 58), (67.5, 81), (30, 10)),
                ('payment part payer', (117, 206), (5, 90), (65, 25)), ('payment part amount', (66, 117), (67.5, 91), (40, 15))):
                m = [l for l in strokes if x0 <= l['x0'] / MM and l['x1'] / MM <= x1 and y0 <= (l['top'] - top) / MM and (l['bottom'] - top) / MM <= y1]
                rule(f'{name}: eight strokes', len(m) == 8, 'SG 7', str(len(m)))
                if len(m) != 8: continue
                t = 0.75
                xs = [v for l in m for v in ((l['x0'] - t / 2, l['x1'] + t / 2) if l['height'] > l['width'] else (l['x0'], l['x1']))]
                ys = [v for l in m for v in ((l['top'] - t / 2, l['bottom'] + t / 2) if l['width'] > l['height'] else (l['top'], l['bottom']))]
                check(f'{name}: width', (max(xs) - min(xs)) / MM, w, source='SG 7'); check(f'{name}: height', (max(ys) - min(ys)) / MM, h, source='SG 7')
                rule(f'{name}: marks 3 mm, 0.75 pt', all(abs(max(l['width'], l['height']) / MM - 3) < 0.05 and abs(l['linewidth'] - 0.75) < 0.01 for l in m), 'SG 7')

    # The code, from the raster: its dark squares and its cross.
    ppi = 1200; px = ppi / 25.4
    with tempfile.TemporaryDirectory() as tmp:
        box = [round(v * px) for v in (62.5, 192 + 12.5, 55, 55)]
        subprocess.run(['pdftoppm', '-r', str(ppi), '-f', str(number), '-l', str(number), '-x', str(box[0]), '-y', str(box[1]), '-W', str(box[2]), '-H', str(box[3]), '-gray', '-singlefile', str(path), f'{tmp}/c'], check=True)
        im = Image.open(f'{tmp}/c.pgm').point(lambda v: 255 if v < 128 else 0)
    x0, y0, x1, y1 = im.getbbox()
    check('code width', (x1 - x0) / px, 46, source='IG 6.4'); check('code height', (y1 - y0) / px, 46, source='IG 6.4')
    check('code left edge', 62.5 + x0 / px, 67, source='SG 6'); check('code top edge', 12.5 + y0 / px, 17, source='SG 6')
    rule('5 mm of white round the code', min(x0, y0) / px >= 4.45, 'IG 3.5.2')
    # The finder pattern is seven modules wide.
    row = y0 + round(0.2 * px); run = 0
    while im.getpixel((x0 + run, row)): run += 1
    module = run / px / 7
    rule('module size', module >= 0.39, 'IG 6.3', f'{module:.3f} mm, {round(46 / module)} modules')
    cx, cy = (x0 + x1) // 2, (y0 + y1) // 2
    dark = lambda x, y: im.getpixel((round(cx + x * px), round(cy + y * px))) > 0
    rule('cross: white arms, black square, white border to 7 mm', not dark(0, 0) and not dark(1.8, 0) and not dark(0, -1.8) and dark(2.4, 0) and dark(1.5, 1.5) and dark(2.9, 2.9)
         and not any(dark(s * 3.25, t / 10) or dark(t / 10, s * 3.25) for s in (-1, 1) for t in range(-34, 35)), 'IG 6.4.2')

args = sys.argv[1:]
flags = {a for a in args if a.startswith('--')}
for path in (a for a in args if not a.startswith('--')): measure(Path(path), '--perforated' in flags, '--open' in flags)
print(f'{failed} failed'); sys.exit(failed > 0)
