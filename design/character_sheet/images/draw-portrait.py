"""Draws the showcase's portrait of Odile Marsh as an SVG, scaled by a browser to 900 x 1200 and saved as odile.png.

Usage:  python3 -I draw-portrait.py portrait.svg
"""
import random,sys
random.seed(7)
INK='#231A18';OX='#7A2E2A';CR='#F3E6CB';GO='#E0A548';SK='#EBC39A';SH='#B9785A';CO='#5E6B70';CD='#38434A';HA='#4A2A22'
o=[]
a=o.append
a('<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 600 800" width="600" height="800">')
a(f'<rect width="600" height="800" fill="{INK}"/>')
# shelves
for y in (-30,130,290,450,610):
    x=-10
    while x<610:
        w=random.choice([18,22,26,32,38]); h=random.randint(92,132)
        c=random.choice([OX,OX,'#4B2A26','#5B4A3A','#39464C','#8A6A3E','#3A2A27'])
        a(f'<rect x="{x}" y="{y+146-h}" width="{w-3}" height="{h}" fill="{c}"/>')
        if random.random()<.7:
            for yy in (16,h-24): a(f'<rect x="{x}" y="{y+146-h+yy}" width="{w-3}" height="4" fill="{INK}" opacity=".55"/>')
        x+=w
    a(f'<rect x="0" y="{y+146}" width="600" height="12" fill="#6B4C31"/><rect x="0" y="{y+154}" width="600" height="6" fill="{INK}"/>')
# lamp glow behind the head
a(f'<circle cx="300" cy="330" r="236" fill="{GO}"/><circle cx="300" cy="330" r="214" fill="{CR}"/>')
# coat
a(f'<path d="M40 800 C48 660 92 590 206 556 L300 600 L394 556 C508 590 552 660 560 800 Z" fill="{CO}"/>')
a(f'<path d="M300 600 L394 556 C508 590 552 660 560 800 L300 800 Z" fill="{CD}"/>')
# neck
a(f'<path d="M256 440 L256 560 L300 620 L344 560 L344 440 Z" fill="{SK}"/><path d="M256 470 C280 520 320 520 344 470 L344 560 L300 620 L290 545 Z" fill="{SH}"/>')
# shirt and scarf
a(f'<path d="M232 540 C262 580 338 580 368 540 L378 580 C340 622 260 622 222 580 Z" fill="{OX}"/><path d="M286 598 L322 598 L346 716 L300 734 Z" fill="{OX}"/><path d="M322 598 L346 716 L326 723 L304 598 Z" fill="#54201E"/>')
for y in (716,): 
    for x in range(302,346,8): a(f'<path d="M{x} {730-(x-300)*.35} l2 16" stroke="{OX}" stroke-width="4"/>')
# collar
a(f'<path d="M206 556 L236 500 L262 566 L286 640 L236 690 L196 600 Z" fill="#78868A"/><path d="M394 556 L364 500 L340 566 L330 640 L376 690 L410 600 Z" fill="#4A575D"/>')
# pockets, papers, buttons
a(f'<path d="M120 700 L136 640 L160 646 L152 700 Z" fill="{CR}"/><path d="M150 700 L172 652 L196 664 L184 700 Z" fill="#DCC9A2"/><rect x="104" y="696" width="104" height="104" fill="{CO}" stroke="{INK}" stroke-width="5"/><path d="M104 696 h104 v26 l-52 14 l-52 -14 Z" fill="#78868A" stroke="{INK}" stroke-width="5"/>')
a(f'<rect x="398" y="706" width="96" height="104" fill="{CD}" stroke="{INK}" stroke-width="5"/><path d="M398 706 h96 v24 l-48 14 l-48 -14 Z" fill="#4A575D" stroke="{INK}" stroke-width="5"/>')
a(f'<rect x="424" y="640" width="12" height="70" rx="4" fill="{GO}"/><path d="M424 640 h12 l-6 -20 Z" fill="{CR}"/>')
# hair back, bun, quill
a(f'<path d="M382 60 C420 40 470 50 520 8 C512 70 470 112 400 128 Z" fill="{CR}" stroke="{INK}" stroke-width="5"/><path d="M516 14 C460 70 420 100 340 160" stroke="{INK}" stroke-width="5" fill="none"/><path d="M470 78 l-22 -12 M446 98 l-20 -14 M424 112 l-20 -12" stroke="{INK}" stroke-width="4"/>')
a(f'<circle cx="318" cy="132" r="58" fill="{HA}"/><path d="M276 118 C300 94 344 100 362 128 M274 142 C304 118 340 126 360 152" stroke="#7C4A35" stroke-width="5" fill="none"/>')
a(f'<path d="M186 330 C170 200 226 148 300 148 C376 148 430 200 414 330 C416 392 420 420 408 446 C392 458 372 452 356 440 L244 440 C228 452 208 458 192 446 C180 420 184 392 186 330 Z" fill="{HA}"/>')
# ears
a(f'<ellipse cx="203" cy="348" rx="17" ry="30" fill="{SK}"/><ellipse cx="397" cy="348" rx="17" ry="30" fill="{SH}"/><circle cx="203" cy="386" r="6" fill="{GO}"/><circle cx="397" cy="386" r="6" fill="{GO}"/>')
# face: light left, shade right
F="M208 300 C208 236 246 206 300 206 C354 206 392 236 392 300 C394 372 378 428 346 462 C326 482 314 488 300 488 C286 488 274 482 254 462 C222 428 206 372 208 300 Z"
a(f'<clipPath id="f"><path d="{F}"/></clipPath><path d="{F}" fill="{SK}"/>')
a(f'<g clip-path="url(#f)"><path d="M306 200 C320 250 306 290 308 318 L326 376 C322 392 312 396 304 398 C312 420 322 430 316 450 C312 470 306 480 300 492 L420 492 L420 200 Z" fill="{SH}"/></g>')
# parted hair front
a(f'<path d="M196 330 C190 226 236 176 290 176 C286 220 252 268 214 288 C208 300 206 316 206 340 Z" fill="{HA}"/><path d="M404 330 C410 226 366 176 284 176 C300 226 344 268 386 288 C392 300 394 316 394 340 Z" fill="#33201B"/>')
a(f'<path d="M206 262 C226 226 250 202 276 190 M202 288 C214 266 240 240 262 216" stroke="#7C4A35" stroke-width="5" fill="none" stroke-linecap="round"/>')
a(f'<path d="M204 330 C196 366 204 398 198 430" stroke="{HA}" stroke-width="6" fill="none" stroke-linecap="round"/>')
# brows
a(f'<path d="M226 310 C240 298 262 298 278 308" stroke="{HA}" stroke-width="8" fill="none" stroke-linecap="round"/><path d="M322 304 C338 292 360 292 374 304" stroke="#33201B" stroke-width="8" fill="none" stroke-linecap="round"/>')
# eyes
for cx,wh in ((253,CR),(347,'#E3CDA8')):
    a(f'<path d="M{cx-21} 346 C{cx-10} 330 {cx+10} 330 {cx+21} 346 C{cx+10} 357 {cx-10} 357 {cx-21} 346 Z" fill="{wh}"/><circle cx="{cx-3}" cy="344" r="9.5" fill="{INK}"/><circle cx="{cx-6}" cy="341" r="2.8" fill="#fff"/><path d="M{cx-23} 346 C{cx-10} 328 {cx+10} 328 {cx+23} 346" stroke="{INK}" stroke-width="5" fill="none" stroke-linecap="round"/>')
# spectacles
a(f'<g fill="none" stroke="{INK}" stroke-width="5"><circle cx="253" cy="346" r="35"/><circle cx="347" cy="346" r="35"/><path d="M288 340 C294 332 306 332 312 340 M218 342 L198 334 M382 342 L402 334"/></g><path d="M232 330 l12 -10 M326 330 l12 -10" stroke="#fff" stroke-width="4" stroke-linecap="round"/>')
# nose and mouth
a(f'<path d="M294 372 C284 392 280 398 288 404 C294 408 306 408 314 402" stroke="#8C4F3A" stroke-width="5" fill="none" stroke-linecap="round"/>')
a(f'<path d="M270 436 C284 428 294 430 300 433 C308 430 320 428 334 432 C322 446 284 450 270 436 Z" fill="#8E3A32"/><path d="M266 436 C286 440 316 438 340 429" stroke="{INK}" stroke-width="4" fill="none" stroke-linecap="round"/>')
# ink smudge on the cheek
a(f'<path d="M234 404 l22 8 M232 414 l14 5" stroke="{INK}" stroke-width="5" stroke-linecap="round" opacity=".8"/>')
# coat stitches
a(f'<path d="M262 660 L268 800" stroke="{INK}" stroke-width="5"/><circle cx="246" cy="726" r="8" fill="{GO}"/><circle cx="250" cy="780" r="8" fill="{GO}"/>')
a('</svg>')
open(sys.argv[1],'w').write('\n'.join(o))
