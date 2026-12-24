"""Draws the showcase zine's pictures as linocuts, one ink on white, into design/zine/images/.

Usage, from the repository root:  python3 -I design/zine/draw-showcase.py design/zine/images

A picture is a block of ink with white cut out of it. Shapes are drawn at SS times their size,
shrunk and cut to pure black and white, as a copier wants them.
"""
import math
import random
import re
import sys

from PIL import Image, ImageChops, ImageDraw, ImageFilter

OUT = sys.argv[1]
SS = 2
INK, PAPER = 0, 255


def flat(path, steps=24):
    """The closed polygons of an SVG path of absolute M, L, C and Z."""
    polygons, points = [], []
    for command, rest in re.findall(r'([MLCZ])([^MLCZ]*)', path):
        n = [float(x) for x in re.findall(r'-?[\d.]+', rest)]
        pairs = list(zip(n[::2], n[1::2]))
        if command == 'M':
            points = pairs[:]
        elif command == 'L':
            points += pairs
        elif command == 'C':
            for i in range(0, len(pairs), 3):
                p0, (p1, p2, p3) = points[-1], pairs[i:i + 3]
                for k in range(1, steps + 1):
                    t = k / steps
                    a, b, c, e = (1 - t) ** 3, 3 * t * (1 - t) ** 2, 3 * t * t * (1 - t), t ** 3
                    points.append(tuple(a * p0[j] + b * p1[j] + c * p2[j] + e * p3[j] for j in (0, 1)))
        else:
            polygons.append(points)
    return polygons or [points]


def place(points, x, y, scale=1.0, flip=False, turn=0.0):
    cos, sin = math.cos(turn), math.sin(turn)
    placed = []
    for px, py in points:
        px, py = px * scale * (-1 if flip else 1), py * scale
        placed.append((x + px * cos - py * sin, y + px * sin + py * cos))
    return placed


class Block:
    def __init__(self, width, height, ground=INK, seed=1):
        self.size = (width, height)
        self.im = Image.new('L', (width * SS, height * SS), ground)
        self.draw = ImageDraw.Draw(self.im)
        self.random = random.Random(seed)

    def poly(self, points, fill):
        self.draw.polygon([(x * SS, y * SS) for x, y in points], fill=fill)

    def disc(self, x, y, r, fill):
        self.draw.ellipse([(x - r) * SS, (y - r) * SS, (x + r) * SS, (y + r) * SS], fill=fill)

    def rect(self, x0, y0, x1, y1, fill):
        """A rectangle cut by hand: its corners a little out of true."""
        j = lambda: self.random.uniform(-2.5, 2.5)
        self.poly([(x0 + j(), y0 + j()), (x1 + j(), y0 + j()), (x1 + j(), y1 + j()), (x0 + j(), y1 + j())], fill)

    def cut(self, points, width, fill=PAPER, lead=0.35):
        """A gouge along `points`: thin where it enters, widest at `lead`, thin where it leaves."""
        if len(points) < 2:
            return
        left, right = [], []
        for i, (x, y) in enumerate(points):
            (ax, ay), (bx, by) = points[max(0, i - 1)], points[min(len(points) - 1, i + 1)]
            length = math.hypot(bx - ax, by - ay) or 1
            t = i / (len(points) - 1)
            w = width / 2 * max(0.12, math.sin(math.pi * t ** (math.log(0.5) / math.log(lead))))
            nx, ny = -(by - ay) / length * w, (bx - ax) / length * w
            left.append((x + nx, y + ny))
            right.append((x - nx, y - ny))
        self.poly(left + right[::-1], fill)

    def stroke(self, points, width, fill):
        self.draw.line([(x * SS, y * SS) for x, y in points], fill=fill, width=round(width * SS), joint='curve')
        for x, y in (points[0], points[-1]):
            self.disc(x, y, width / 2, fill)

    def curve(self, path, *where, steps=16):
        return place(flat(path, steps)[0], *where)

    def rays(self, x, y, inner, outer, count, width, keep=None):
        """Gouges out from a light. `keep` is a mask they stay off."""
        for i in range(count):
            angle = 2 * math.pi * (i + self.random.uniform(-0.25, 0.25)) / count
            r = inner + self.random.uniform(0, 26)
            while r < outer:
                length = self.random.uniform(50, 130)
                line = [(x + (r + length * k / 8) * math.cos(angle), y + (r + length * k / 8) * math.sin(angle)) for k in range(9)]
                inside = all(6 <= px < self.size[0] - 6 and 6 <= py < self.size[1] - 6 for px, py in line)
                if inside and not (keep and any(keep.getpixel((int(px), int(py))) for px, py in line)):
                    self.cut(line, width * self.random.uniform(0.75, 1.15) * (1 + (r - inner) / outer * 0.6))
                r += length + self.random.uniform(16, 44)

    def edge(self, depth=5):
        """The block's rim, chipped where the knife slipped."""
        width, height = self.size
        for along, across in ((width, 0), (width, 1), (height, 2), (height, 3)):
            points, at = [], 0
            while at < along:
                points.append((at, self.random.uniform(0, depth)))
                at += self.random.uniform(18, 70)
            points.append((along, 0))
            rim = [(0, -4)] + points + [(along, -4)]
            turned = {
                0: [(a, b) for a, b in rim],
                1: [(a, height - b) for a, b in rim],
                2: [(b, a) for a, b in rim],
                3: [(width - b, a) for a, b in rim],
            }[across]
            self.poly(turned, PAPER)

    def save(self, name):
        im = self.im.resize(self.size, Image.LANCZOS).point(lambda v: 0 if v < 128 else 255).convert('1')
        im.save(f'{OUT}/{name}', optimize=True)
        print(name, im.size)


# A small perching bird, facing right, 340 by 270; its feet stand at (196, 300).
BIRD = ('M 334 98 L 305 82 C 298 58 270 46 244 53 C 218 60 206 82 186 102 C 156 130 112 160 80 190 '
        'L 4 240 L 18 262 L 98 230 C 122 252 160 264 200 256 C 252 246 296 206 304 160 '
        'C 308 138 304 122 306 108 Z')
WING = 'M 246 128 C 206 122 164 146 128 178 C 104 200 82 214 56 230 C 108 230 168 222 206 196 C 238 174 254 152 246 128 Z'
FEATHERS = (
    'M 226 146 C 196 150 160 172 118 206', 'M 232 158 C 204 170 172 190 130 212',
    'M 226 172 C 206 186 182 200 150 212', 'M 200 142 C 176 150 150 170 122 192',
)
# A robin's face and breast, and a sparrow's cheek.
BREAST = 'M 296 104 C 276 94 256 104 254 126 C 252 150 262 176 282 184 C 296 170 300 146 299 124 Z'
CHEEK = 'M 282 98 C 264 90 238 96 230 114 C 240 130 264 132 276 120 Z'


def bird(block, x, y, scale, flip=False, ink=INK, cuts=PAPER, legs=46, marks=None, turn=0.0):
    """A bird whose feet stand at (x, y), in `ink`, its marks cut in `cuts`."""
    where = (x, y, scale, flip, turn)
    at = lambda path: [[(px - 196, py - 254 - legs) for px, py in one] for one in flat(path)]
    for foot in (178, 212):
        leg = [(foot - 196, -legs - 8), (foot - 190, -6), (foot - 190, 0)]
        block.stroke(place(leg, *where), 7 * scale, ink)
        block.stroke(place([(foot - 206, 0), (foot - 172, 0)], *where), 7 * scale, ink)
    for one in at(BIRD):
        block.poly(place(one, *where), ink)
    if not marks:
        return
    wing = place(at(WING)[0], *where)
    block.stroke(wing + wing[:1], 5 * scale, cuts)
    for feather in FEATHERS:
        block.cut(place(at(feather)[0], *where), 9 * scale, cuts)
    for k in range(3):
        tail = [(96 - 28 * t, 206 + 4 * k + 18 * t) for t in (0, 1, 2)]
        block.cut(place([(px - 196, py - 254 - legs) for px, py in tail], *where), 5 * scale, cuts)
    if marks == 'robin':
        block.poly(place(at(BREAST)[0], *where), cuts)
        for px, py in ((272, 128), (286, 132), (268, 146), (282, 150), (276, 166), (264, 118)):
            fleck = [(px - 196, py - 254 - legs), (px - 200, py - 246 - legs)]
            block.stroke(place(fleck, *where), 4 * scale, ink)
    if marks == 'sparrow':
        block.poly(place(at(CHEEK)[0], *where), cuts)
    if marks in ('sparrow', 'plain'):
        for px, py in ((262, 176), (276, 190), (250, 200), (232, 214), (258, 218), (212, 232), (236, 236)):
            fleck = [(px - 196, py - 254 - legs), (px - 206, py - 246 - legs), (px - 214, py - 243 - legs)]
            block.cut(place(fleck, *where), 6 * scale, cuts)
    if marks == 'starling':
        rng = random.Random(7)
        for _ in range(26):
            px, py = rng.uniform(214, 292), rng.uniform(120, 236)
            if (px - 240) / 60 + (py - 180) / 70 < 0.9:
                fleck = place([(px - 196, py - 254 - legs)], *where)[0]
                block.disc(*fleck, 3.4 * scale, cuts)
    eye = place([(279 - 196, 78 - 254 - legs)], *where)[0]
    if marks == 'robin':
        block.disc(*eye, 10 * scale, cuts)
        block.disc(*eye, 6 * scale, ink)
    else:
        block.disc(*eye, 7 * scale, cuts)


def silhouette(block, *args, grow=0, **kwargs):
    """The shape alone, as a mask, grown by `grow`."""
    alone = Block(*block.size, ground=0)
    bird(alone, *args, ink=255, **kwargs)
    mask = alone.im.resize(block.size)
    return mask.filter(ImageFilter.MaxFilter(2 * grow + 1)) if grow else mask


def house(block, x0, x1, eaves, ridge, base, windows, ink=INK, line=PAPER, chimney=None, lit=PAPER):
    middle = (x0 + x1) / 2
    if chimney is not None:
        cx, top = chimney
        block.rect(cx - 24, top, cx + 24, eaves, ink)
        block.rect(cx - 31, top - 13, cx + 31, top + 2, ink)
        for px in (cx - 14, cx + 14):
            block.rect(px - 8, top - 38, px + 8, top - 10, ink)
    roof = [(x0 - 16, eaves), (middle, ridge), (x1 + 16, eaves)]
    block.poly([(x0, base), (x0, eaves)] + roof + [(x1, eaves), (x1, base)], ink)
    block.cut([(x0 - 6, eaves + 13), (x0 + (middle - x0) / 2, (eaves + ridge) / 2 + 13), (middle, ridge + 13)], 6, line, 0.5)
    block.cut([(x1 + 6, eaves + 13), (x1 - (x1 - middle) / 2, (eaves + ridge) / 2 + 13), (middle, ridge + 13)], 6, line, 0.5)
    for wx, wy, ww, wh in windows:
        block.rect(wx, wy, wx + ww, wy + wh, lit)
        block.rect(wx + ww / 2 - 3, wy - 2, wx + ww / 2 + 3, wy + wh + 2, ink)
        block.rect(wx - 2, wy + wh / 2 - 3, wx + ww + 2, wy + wh / 2 + 3, ink)


def cover():
    """Sparrows on the wires at sunrise: black on the sun, white off it."""
    w, h = 1520, 1180
    block = Block(w, h, seed=4)
    sun = (800, 560, 430)
    wires = [lambda x, a=a, s=s: a + s * (1 - ((x - 760) / 760) ** 2) + (x - 760) * 0.03 for a, s in ((360, 46), (560, 54), (742, 60))]
    over = Block(w, h, ground=0)
    for wire in wires:
        over.stroke([(x, wire(x)) for x in range(-10, w + 20, 20)], 8, 255)
    perched = ((790, 1, 1.12, True, 'sparrow'), (512, 0, 0.62, False, 'plain'), (1050, 0, 0.62, True, 'plain'),
               (196, 1, 0.66, False, 'plain'), (1340, 1, 0.62, True, 'plain'), (560, 2, 0.6, False, 'plain'))
    for x, n, scale, flip, marks in perched:
        bird(over, x, wires[n](x) - 3, scale, flip, ink=255, cuts=0, legs=34, marks=marks)
    keep = over.im.resize((w, h)).filter(ImageFilter.MaxFilter(25))
    roofs = ImageDraw.Draw(keep)
    roofs.rectangle([0, 880, w, h], fill=255)
    block.rays(*sun[:2], sun[2] + 18, 900, 120, 10, keep)
    block.disc(*sun, PAPER)
    block.im = ImageChops.difference(block.im, over.im)
    block.draw = ImageDraw.Draw(block.im)
    base = h + 10
    row = ((-60, 262, 1010, 900, (150, 890)), (262, 560, 1040, 940, None), (560, 880, 1000, 880, (790, 872)),
           (880, 1190, 1036, 936, None), (1190, 1580, 1004, 890, (1300, 880)))
    for x0, x1, eaves, ridge, chimney in row:
        wide = x1 - x0
        windows = [(x0 + wide * k - 26, eaves + 46, 52, 66) for k in (0.28, 0.72)]
        house(block, x0, x1, eaves, ridge, base, windows, chimney=chimney)
    block.edge()
    block.save('dawn.png')


def leaf(block, x, y, length, angle, fill=PAPER, vein=INK):
    w = length * 0.3
    path = f'M 0 0 C {length * .25} {-w} {length * .7} {-w} {length} 0 C {length * .7} {w} {length * .25} {w} 0 0 Z'
    block.poly(place(flat(path, 10)[0], x, y, 1, False, angle), fill)
    block.cut(place([(length * .08, 0), (length * .45, 0), (length * .86, 0)], x, y, 1, False, angle), 6, vein)


def hedge():
    """A cock sparrow in the hedge."""
    w, h = 1520, 900
    block = Block(w, h, seed=11)
    sparrow = (700, 800, 2.05)
    keep = silhouette(block, *sparrow, legs=30, grow=26)
    twig = [(x, 806 + 26 * math.sin(x / 260)) for x in range(-20, w + 40, 20)]
    ImageDraw.Draw(keep).line(twig, fill=255, width=70)
    kept = []
    tries = 0
    while len(kept) < 150 and tries < 9000:
        tries += 1
        length, angle = block.random.uniform(90, 150), block.random.uniform(-2.6, -0.5)
        x, y = block.random.uniform(-40, w + 40), block.random.uniform(20, h + 60)
        along = [(x + length * t * math.cos(angle), y + length * t * math.sin(angle)) for t in (0, .25, .5, .75, 1)]
        if any(0 <= px < w and 0 <= py < h and keep.getpixel((int(px), int(py))) for px, py in along):
            continue
        middle = along[2]
        if any(math.hypot(middle[0] - a, middle[1] - b) < 66 for a, b in kept):
            continue
        kept.append(middle)
        leaf(block, x, y, length, angle)
    halo = silhouette(block, *sparrow, legs=30, grow=11).resize(block.im.size, Image.LANCZOS)
    block.im.paste(PAPER, (0, 0), halo)
    block.draw = ImageDraw.Draw(block.im)
    block.stroke(twig, 34, PAPER)
    block.stroke(twig, 18, INK)
    bird(block, *sparrow, legs=30, marks='sparrow')
    block.edge()
    block.save('hedge.png')


def streetlight():
    """The robin singing on the fence under the streetlight."""
    w, h = 1520, 980
    block = Block(w, h, seed=5)
    lamp = (1130, 130)
    pool = [(lamp[0] - 70, lamp[1]), (lamp[0] + 70, lamp[1]), (1400, h), (150, h)]
    rng = block.random
    for _ in range(46):
        x, y = rng.uniform(40, 760), rng.uniform(40, 520)
        if (x - 40) / 720 + y / 620 < 1.0:
            block.disc(x, y, rng.choice((3, 4, 6)), PAPER)
    block.poly(pool, PAPER)
    block.poly([(lamp[0] - 96, lamp[1] + 4), (lamp[0] - 56, 74), (lamp[0] + 56, 74), (lamp[0] + 96, lamp[1] + 4)], INK)
    block.stroke([(lamp[0] - 104, lamp[1] + 6), (lamp[0] - 62, 66), (lamp[0] + 62, 66), (lamp[0] + 104, lamp[1] + 6)], 7, PAPER)
    block.stroke([(lamp[0] + 40, 66), (lamp[0] + 130, 36), (1440, 48), (1456, 130), (1456, h)], 15, PAPER)
    for k in range(9):
        t = (k + 0.5) / 9
        x = 210 + t * 1130
        block.cut([(lamp[0] - 54 + 108 * t + (x - lamp[0] + 54 - 108 * t) * s, lamp[1] + 24 + (h - lamp[1]) * s) for s in (.02, .1, .2)], 8, INK)
    rail = 770
    for k, x in enumerate(range(-30, w, 146)):
        top = rail - 34 + 8 * math.sin(k * 2.1)
        block.poly([(x, h + 4), (x, top + 30), (x + 58, top), (x + 116, top + 30), (x + 116, h + 4)], INK)
        block.stroke([(x, h + 4), (x, top + 30), (x + 58, top), (x + 116, top + 30), (x + 116, h + 4)], 7, PAPER)
        block.cut([(x + 40, top + 60), (x + 36, top + 130), (x + 42, top + 210)], 9)
        block.cut([(x + 78, top + 90), (x + 82, top + 150), (x + 76, top + 230)], 7)
    robin = (790, 738, 1.7)
    halo = silhouette(block, *robin, legs=34, grow=9).resize(block.im.size, Image.LANCZOS)
    block.im.paste(PAPER, (0, 0), halo)
    block.draw = ImageDraw.Draw(block.im)
    bird(block, *robin, legs=34, marks='robin')
    block.edge()
    block.save('streetlight.png')


def murmuration():
    """A thousand starlings, turning over the roofs."""
    w, h = 1290, 2060
    block = Block(w, h, ground=PAPER, seed=23)
    rng = block.random
    spine = flat('M 150 1300 C 420 1500 900 1330 1010 1040 C 1100 780 560 860 470 610 C 390 380 760 180 1180 300', 90)[0]
    placed = []
    for _ in range(60000):
        i = rng.randrange(1, len(spine) - 1)
        t = i / len(spine)
        (ax, ay), (bx, by) = spine[i - 1], spine[i + 1]
        heading = math.atan2(by - ay, bx - ax)
        spread = 30 + 128 * math.sin(math.pi * min(1, t * 1.02)) ** 0.8 * (0.62 + 0.38 * math.cos(t * 13))
        off, along = rng.gauss(0, 0.62) * spread, rng.gauss(0, 18)
        x = spine[i][0] - off * math.sin(heading) + along * math.cos(heading)
        y = spine[i][1] + off * math.cos(heading) + along * math.sin(heading)
        size = rng.uniform(8, 13.5) * (1.12 - 0.35 * t)
        if not (24 < x < w - 24 and 24 < y < 1610):
            continue
        if any(abs(x - a) < 17 and math.hypot(x - a, y - b) < 0.86 * (size + s) for a, b, s in placed):
            continue
        placed.append((x, y, size))
        turn = heading + rng.gauss(0, 0.35)
        lift = rng.uniform(0.35, 1.0)
        wings = [(1.3, 0), (0.3, -0.3), (-0.5, -1.5 * lift), (-0.35, -0.2), (-1.1, 0), (-0.35, 0.25), (-0.3, 1.3 * lift), (0.35, 0.3)]
        block.poly(place(wings, x, y, size * 1.25, False, turn), INK)
        if len(placed) >= 1150:
            break
    base = h + 10
    row = ((-90, 250, 1830, 1720, (120, 1690)), (250, 560, 1870, 1780, None), (840, 1130, 1862, 1766, (930, 1744)), (1130, 1400, 1826, 1730, None))
    for x0, x1, eaves, ridge, chimney in row:
        wide = x1 - x0
        windows = [(x0 + wide * k - 26, eaves + 62, 52, 70) for k in (0.3, 0.7) if 40 < x0 + wide * k < w - 40]
        house(block, x0, x1, eaves, ridge, base, windows, chimney=chimney)
    # The launderette: a flat roof, its sign, and three machines in the window.
    block.rect(548, 1800, 852, base, INK)
    block.rect(536, 1786, 864, 1810, INK)
    block.rect(572, 1836, 828, 1884, PAPER)
    letters = {
        'W': 'M 0 0 L 7 30 L 14 8 L 21 30 L 28 0', 'A': 'M 0 30 L 12 0 L 24 30 M 5 20 L 19 20',
        'S': 'M 20 3 L 4 0 L 1 12 L 20 17 L 18 30 L 0 27', 'H': 'M 0 0 L 0 30 M 20 0 L 20 30 M 0 15 L 20 15',
    }
    x = 638
    for letter in 'WASH':
        for part in re.findall(r'M[^M]*', letters[letter]):
            block.stroke([(x + px, 1845 + py) for px, py in flat(part)[0]], 7, INK)
        x += 36
    for k in range(3):
        cx = 612 + 88 * k
        block.disc(cx, 1962, 34, PAPER)
        block.disc(cx, 1962, 24, INK)
        block.cut([(cx - 14, 1966), (cx, 1974), (cx + 14, 1962)], 7)
    block.stroke([(1262, 1790), (1262, 1650)], 7, INK)
    for k, y in enumerate((1660, 1684, 1708)):
        block.stroke([(1226 + 7 * k, y), (1262 + 16 - 5 * k, y)], 6, INK)
    block.save('murmuration.png')


def chimney():
    """The blackbird on the chimney of the corner shop, after rain."""
    w, h = 1520, 900
    block = Block(w, h, ground=PAPER, seed=31)
    rng = block.random
    x, y = 640, 640
    # The song: rings out from the open beak, broken by hand.
    beak = (x + 330, y - 392)
    for k in range(7):
        r = 92 + 66 * k
        start = -0.98
        while start < 0.62:
            sweep = rng.uniform(46, 96) / r
            arc = [(beak[0] + r * math.cos(start + sweep * s / 10), beak[1] + r * math.sin(start + sweep * s / 10)) for s in range(11)]
            if all(10 < px < w - 10 and 10 < py < h - 10 for px, py in arc):
                block.cut(arc, 13 + k, INK, 0.5)
            start += sweep + rng.uniform(16, 30) / r
    bird(block, x, y, 2.0, legs=36, marks='plain', turn=-0.12)
    # The beak opens over the head: an upper and a lower half, outlined, since a blackbird's is pale.
    for half in ('M 298 66 L 356 62 L 302 88 Z', 'M 300 92 L 350 104 L 302 110 Z'):
        points = place([(px - 196, py - 290) for px, py in flat(half)[0]], x, y, 2.0, False, -0.12)
        block.poly(points, PAPER)
        block.stroke(points + points[:1], 9, INK)
    gap = place([(px - 196, py - 290) for px, py in ((306, 89), (372, 80), (372, 98), (306, 93))], x, y, 2.0, False, -0.12)
    block.poly(gap, PAPER)
    block.rect(x - 78, y, x + 78, y + 110, INK)
    block.rect(x - 94, y - 4, x + 94, y + 26, INK)
    block.rect(x + 130, y + 10, x + 250, y + 110, INK)
    block.rect(x + 116, y, x + 264, y + 28, INK)
    block.rect(x - 190, y + 98, x + 330, y + 136, INK)
    block.rect(x - 160, y + 130, x + 300, h + 6, INK)
    for course in range(3):
        cy = y + 156 + 40 * course
        block.cut([(x - 158, cy), (x + 60, cy + 2), (x + 298, cy)], 7, lead=0.5)
        for k in range(6):
            cx = x - 130 + 84 * k + (42 if course % 2 else 0)
            if cx < x + 290:
                block.cut([(cx, cy + 4), (cx, cy + 20), (cx, cy + 37)], 6, lead=0.5)
    block.save('chimney.png')


HERON = ('M 0 84 L 82 60 C 94 44 122 42 138 56 L 208 78 L 142 78 C 148 104 122 126 122 152 C 122 180 164 186 200 204 '
         'C 246 226 284 262 312 312 L 268 304 C 234 326 184 330 152 306 C 118 282 112 252 106 224 C 94 198 84 178 90 148 '
         'C 94 122 114 106 108 92 C 100 86 92 86 82 88 Z')


def bins():
    """The heron on the bins, by the moon."""
    w, h = 1520, 1060
    block = Block(w, h, seed=8)
    top = 640
    heron = lambda path: [(px - 190, py - 430) for px, py in flat(path)[0]]
    where = (800, top, 1.36, False)
    alone = Block(w, h, ground=0)
    alone.poly(place(heron(HERON), *where), 255)
    keep = alone.im.resize((w, h)).filter(ImageFilter.MaxFilter(41))
    ImageDraw.Draw(keep).rectangle([0, top - 60, w, h], fill=255)
    ImageDraw.Draw(keep).rectangle([700, 400, 900, h], fill=255)
    moon = (1230, 210, 120)
    block.rays(*moon[:2], 150, 1300, 84, 9, keep)
    block.disc(*moon, PAPER)
    block.disc(moon[0] + 50, moon[1] - 26, 104, INK)
    block.poly(place(heron(HERON), *where), PAPER)
    for leg in (((172, 312), (176, 372), (168, 430)), ((206, 316), (214, 374), (206, 430))):
        block.stroke(place([(px - 190, py - 430) for px, py in leg], *where), 9, PAPER)
        foot = leg[-1]
        block.stroke(place([(foot[0] - 206, -2), (foot[0] - 176, -2)], *where), 9, PAPER)
    block.cut(place(heron('M 90 58 C 112 52 134 60 196 76'), *where), 15, INK)
    block.disc(*place([(97 - 190, 69 - 430)], *where)[0], 6, INK)
    for wing in ('M 142 214 C 186 214 240 246 292 300', 'M 140 236 C 184 240 224 262 262 298', 'M 144 258 C 176 262 206 278 232 300'):
        block.cut(place(heron(wing), *where), 14, INK)
    for px, py in ((104, 140), (102, 158), (104, 176), (110, 194)):
        block.cut(place([(px - 190, py - 430), (px - 186, py - 422), (px - 182, py - 412)], *where), 8, INK)
    for k, x in enumerate((130, 576, 1022)):
        block.poly([(x + 14, top + 66), (x + 372, top + 66), (x + 342, h + 6), (x + 44, h + 6)], PAPER)
        block.poly([(x - 6, top + 58), (x + 6, top + 16), (x + 380, top + 4), (x + 392, top + 58)], PAPER)
        block.stroke([(x + 12, top + 66), (x + 374, top + 66)], 12, INK)
        for number, shape in ((0, '29'), (1, '31'), (2, '33')):
            if number == k:
                digits(block, shape, x + 193, top + 180)
        for rib in (78, 308):
            block.cut([(x + rib, top + 110), (x + rib + (10 if rib < 190 else -10), top + 250), (x + rib + (18 if rib < 190 else -18), h - 40)], 12, INK, 0.5)
    block.edge()
    block.save('bins.png')


def digits(block, number, x, y):
    """A house number in fat strokes, centred on x."""
    shapes = {
        '1': ('M 14 22 L 40 4 L 40 120',),
        '2': ('M 6 30 C 8 -6 72 -6 70 34 C 68 62 20 86 6 118 L 74 118',),
        '3': ('M 6 14 C 30 -8 72 2 68 32 C 66 52 46 56 32 56 C 52 56 76 64 72 92 C 68 124 24 126 4 104',),
        '9': ('M 68 40 C 66 -6 8 -6 8 38 C 8 78 62 76 68 40 C 70 80 62 112 30 120',),
    }
    start = x - (len(number) * 92 - 14) / 2
    for i, digit in enumerate(number):
        for path in shapes[digit]:
            block.stroke([(start + 92 * i + px, y + py) for px, py in flat(path)[0]], 19, INK)


for picture in (cover, hedge, streetlight, murmuration, chimney, bins):
    picture()
