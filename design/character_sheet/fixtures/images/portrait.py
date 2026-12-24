# Draws an original portrait of the example character: a hooded scholar, face centred.
import sys
from PIL import Image, ImageDraw, ImageFilter

def portrait(w, h, out):
    s = min(w / 600, h / 800)
    img = Image.new("RGB", (w, h), (226, 220, 206))
    d = ImageDraw.Draw(img)
    for y in range(h):  # soft vertical wash
        t = y / max(h - 1, 1)
        d.line([(0, y), (w, y)], fill=(int(214 - 30 * t), int(206 - 28 * t), int(190 - 22 * t)))
    cx, cy = w / 2, h / 2
    S = lambda v: v * s
    # coat and shoulders
    d.polygon([(cx - S(250), h), (cx - S(200), cy + S(170)), (cx - S(90), cy + S(110)),
               (cx + S(90), cy + S(110)), (cx + S(200), cy + S(170)), (cx + S(250), h)], fill=(92, 98, 104))
    d.polygon([(cx - S(40), cy + S(118)), (cx, cy + S(260)), (cx + S(40), cy + S(118))], fill=(232, 226, 212))
    # hood
    d.ellipse([cx - S(150), cy - S(190), cx + S(150), cy + S(170)], fill=(74, 80, 88))
    # neck and face
    d.rectangle([cx - S(36), cy + S(40), cx + S(36), cy + S(125)], fill=(214, 176, 150))
    d.ellipse([cx - S(92), cy - S(120), cx + S(92), cy + S(95)], fill=(226, 188, 160))
    # hair under the hood
    d.chord([cx - S(96), cy - S(130), cx + S(96), cy + S(10)], 180, 360, fill=(58, 40, 32))
    # eyes, brows, nose, mouth
    for ex in (-38, 38):
        d.ellipse([cx + S(ex) - S(9), cy - S(22), cx + S(ex) + S(9), cy - S(6)], fill=(40, 34, 30))
        d.line([cx + S(ex) - S(20), cy - S(40), cx + S(ex) + S(18), cy - S(44)], fill=(58, 40, 32), width=max(1, int(S(6))))
    d.line([cx, cy - S(10), cx - S(10), cy + S(30), cx + S(6), cy + S(32)], fill=(180, 138, 116), width=max(1, int(S(4))))
    d.arc([cx - S(30), cy + S(36), cx + S(30), cy + S(62)], 20, 160, fill=(150, 80, 70), width=max(1, int(S(5))))
    # spectacles
    for ex in (-38, 38):
        d.ellipse([cx + S(ex) - S(26), cy - S(36), cx + S(ex) + S(26), cy + S(8)], outline=(122, 46, 42), width=max(1, int(S(4))))
    d.line([cx - S(12), cy - S(16), cx + S(12), cy - S(16)], fill=(122, 46, 42), width=max(1, int(S(4))))
    # a quill tucked in the coat
    d.line([cx + S(120), h - S(10), cx + S(170), cy + S(120)], fill=(240, 236, 226), width=max(1, int(S(10))))
    img = img.filter(ImageFilter.SMOOTH)
    img.save(out, optimize=True)

w, h, out = int(sys.argv[1]), int(sys.argv[2]), sys.argv[3]
portrait(w, h, out)
