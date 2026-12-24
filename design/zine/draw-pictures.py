"""Draws the zine fixtures' pictures, pure black line art, into design/zine/fixtures/images/.

Usage, from the repository root:  python3 -I design/zine/draw-pictures.py design/zine/fixtures/images
"""
import sys
from PIL import Image, ImageDraw
out = sys.argv[1]
S = 4  # supersample, then threshold to 1-bit

def canvas(w, h):
    im = Image.new('L', (w*S, h*S), 255)
    return im, ImageDraw.Draw(im)

def finish(im, w, h, name):
    im = im.resize((w, h), Image.LANCZOS).point(lambda v: 0 if v < 128 else 255)
    left, top, right, bottom = Image.eval(im, lambda v: 255 - v).getbbox()
    pad = 24
    im = im.crop((max(0, left - pad), max(0, top - pad), min(w, right + pad), min(h, bottom + pad))).convert('1')
    im.save(f'{out}/{name}', optimize=True)

def bird(dr, cx, cy, r, facing=1, lw=10):
    k = S
    # body
    dr.ellipse([ (cx-1.3*r)*k, (cy-0.8*r)*k, (cx+1.1*r)*k, (cy+0.9*r)*k ], fill=0)
    # head
    hx = cx + facing*0.95*r; hy = cy-0.85*r
    dr.ellipse([ (hx-0.6*r)*k, (hy-0.6*r)*k, (hx+0.6*r)*k, (hy+0.6*r)*k ], fill=0)
    # beak
    dr.polygon([ ((hx+facing*0.5*r)*k,(hy-0.18*r)*k), ((hx+facing*1.05*r)*k,(hy+0.05*r)*k), ((hx+facing*0.5*r)*k,(hy+0.22*r)*k) ], fill=0)
    # eye
    dr.ellipse([ (hx+facing*0.2*r-0.13*r)*k, (hy-0.2*r-0.13*r)*k, (hx+facing*0.2*r+0.13*r)*k, (hy-0.2*r+0.13*r)*k ], fill=255)
    # tail
    tx = cx - facing*1.1*r
    dr.polygon([ (tx*k,(cy-0.2*r)*k), ((tx-facing*1.3*r)*k,(cy-0.9*r)*k), ((tx-facing*1.45*r)*k,(cy-0.45*r)*k), ((tx+facing*0.2*r)*k,(cy+0.45*r)*k) ], fill=0)
    # wing: white lines across the body
    for i in range(3):
        y = cy - 0.15*r + i*0.28*r
        dr.line([ ((cx-facing*0.9*r)*k, (y-0.25*r)*k), ((cx+facing*0.35*r)*k, (y+0.05*r)*k) ], fill=255, width=int(lw*k*0.6))
    # legs
    for dx in (-0.15, 0.25):
        lx = cx + facing*dx*r
        dr.line([ (lx*k,(cy+0.8*r)*k), (lx*k,(cy+1.35*r)*k) ], fill=0, width=int(lw*k*0.7))
    return cy + 1.35*r

# Cover: three sparrows on a wire, wide.
w, h = 1400, 900
im, dr = canvas(w, h)
wire = 640
dr.line([(0, (wire-40)*S), (w*S, (wire+40)*S)], fill=0, width=12*S)
for i, (x, r, fc) in enumerate(((300, 95, 1), (720, 120, -1), (1110, 90, 1))):
    y = wire - 40 + 80*x/w
    bird(dr, x, y - 1.35*r, r, fc)
finish(im, w, h, 'sparrows.png')

# A robin, upright.
w, h = 900, 1100
im, dr = canvas(w, h)
foot = bird(dr, 470, 520, 230, 1, lw=16)
dr.rectangle([60*S, (foot+10)*S, 860*S, (foot+50)*S], fill=0)
finish(im, w, h, 'robin.png')

# A seed feeder: a tube with ports, hung from a hook, wide enough to sit beside words.
w, h = 1000, 1000
im, dr = canvas(w, h)
cx = 500
dr.arc([ (cx-70)*S, 20*S, (cx+70)*S, 160*S ], 180, 360, fill=0, width=16*S)
dr.line([ (cx*S, 90*S), (cx*S, 190*S) ], fill=0, width=16*S)
dr.rounded_rectangle([ (cx-150)*S, 190*S, (cx+150)*S, 260*S ], radius=30*S, fill=0)
dr.rectangle([ (cx-120)*S, 260*S, (cx+120)*S, 880*S ], outline=0, width=18*S)
for i, y in enumerate(range(330, 860, 34)):
    for x in range(cx-100, cx+101, 40):
        if (x//40 + i) % 2 == 0:
            dr.ellipse([ (x-7)*S, (y-7)*S, (x+7)*S, (y+7)*S ], fill=0)
for y in (420, 640, 840):
    for side in (-1, 1):
        dr.ellipse([ (cx+side*120-26)*S, (y-26)*S, (cx+side*120+26)*S, (y+26)*S ], fill=0)
        dr.line([ (cx+side*120)*S, (y+30)*S, (cx+side*230)*S, (y+30)*S ], fill=0, width=14*S)
dr.rounded_rectangle([ (cx-150)*S, 880*S, (cx+150)*S, 950*S ], radius=30*S, fill=0)
bird(dr, cx+300, 600, 70, -1, lw=8)
finish(im, w, h, 'feeder.png')
