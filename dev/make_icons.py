#!/usr/bin/env python3
"""Draw the hub tile icons as PNG (1x 64 px and @2x 128 px) with Pillow.

usage: python3 dev/make_icons.py Resources/Images

PNG, not SVG: tool4d 21.2 LTS (100695) renders no SVG in FORM SCREENSHOT
(static picture or button icon) and CONVERT PICTURE of an SVG writes a
0-byte PNG, so SVG icons cannot be verified headlessly (FINDINGS.md).
Shapes are in a 64x64 design grid.
"""
import os
import sys

from PIL import Image, ImageDraw

BLUE = (61, 133, 198, 255)
BLUE_DARK = (108, 180, 238, 255)  # _dark variant: 4D picks it in dark mode
FILL_DARK = (42, 47, 53, 255)
SS = 8  # supersampling

ICONS = {
    "student": [("rect", 12, 6, 36, 50), ("rect", 48, 14, 5, 10), ("rect", 48, 28, 5, 10),
                ("rect", 18, 12, 24, 20), ("circle", 30, 19, 4),
                ("poly", [(22, 31), (24, 26), (30, 24), (36, 26), (38, 31)]),
                ("line", 20, 40, 40, 40), ("line", 20, 46, 40, 46)],
    "course": [("rect", 12, 4, 40, 56), ("line", 18, 11, 30, 11), ("rect", 18, 20, 28, 34),
               ("line", 18, 29, 46, 29), ("line", 18, 37, 46, 37), ("line", 18, 45, 46, 45),
               ("line", 30, 20, 30, 54)],
    "material": [("poly", [(8, 24), (32, 12), (56, 24), (32, 36), (8, 24)]),
                 ("poly", [(8, 32), (32, 44), (56, 32)]), ("poly", [(8, 40), (32, 52), (56, 40)]),
                 ("line", 26, 20, 38, 26)],
    "ledger": [("rect", 6, 6, 30, 46), ("line", 12, 14, 30, 14), ("line", 12, 22, 30, 22),
               ("line", 12, 30, 30, 30), ("line", 12, 38, 22, 38), ("line", 21, 14, 21, 38),
               ("fillrect", 32, 26, 26, 32), ("rect", 32, 26, 26, 32), ("rect", 36, 30, 18, 7),
               ("rect", 36, 41, 7, 6), ("rect", 47, 41, 7, 6), ("rect", 36, 50, 7, 5), ("rect", 47, 50, 7, 5)],
    "history": [("poly", [(14, 6), (42, 6), (50, 14), (50, 40)]), ("poly", [(14, 6), (14, 56), (40, 56)]),
                ("line", 20, 18, 42, 18), ("line", 20, 26, 42, 26), ("line", 20, 34, 42, 34),
                ("line", 20, 42, 34, 42), ("fillcircle", 48, 50, 9), ("circle", 48, 50, 9),
                ("poly", [(44, 45), (48, 50), (52, 45)]), ("line", 48, 50, 48, 56), ("line", 44, 52, 52, 52)],
}


def draw(shapes, size, ink=BLUE, paper=(255, 255, 255, 255)):
    big = size * SS
    k = big / 64
    w = max(1, round(2.5 * k))
    im = Image.new("RGBA", (big, big), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    for s in shapes:
        kind = s[0]
        if kind == "rect":
            x, y, ww, hh = s[1:]
            d.rectangle([x * k, y * k, (x + ww) * k, (y + hh) * k], outline=ink, width=w)
        elif kind == "fillrect":
            x, y, ww, hh = s[1:]
            d.rectangle([x * k, y * k, (x + ww) * k, (y + hh) * k], fill=paper)
        elif kind == "line":
            x1, y1, x2, y2 = s[1:]
            d.line([x1 * k, y1 * k, x2 * k, y2 * k], fill=ink, width=w)
        elif kind == "poly":
            d.line([(x * k, y * k) for x, y in s[1]], fill=ink, width=w, joint="curve")
        elif kind in ("circle", "fillcircle"):
            cx, cy, r = s[1:]
            box = [(cx - r) * k, (cy - r) * k, (cx + r) * k, (cy + r) * k]
            if kind == "circle":
                d.ellipse(box, outline=ink, width=w)
            else:
                d.ellipse(box, fill=paper)
    return im.resize((size, size), Image.LANCZOS)


def main(out):
    os.makedirs(out, exist_ok=True)
    for name, shapes in ICONS.items():
        draw(shapes, 64).save(os.path.join(out, f"{name}.png"))
        draw(shapes, 128).save(os.path.join(out, f"{name}@2x.png"))
        draw(shapes, 64, BLUE_DARK, FILL_DARK).save(os.path.join(out, f"{name}_dark.png"))
        draw(shapes, 128, BLUE_DARK, FILL_DARK).save(os.path.join(out, f"{name}_dark@2x.png"))
        print("icon", name)


if __name__ == "__main__":
    main(sys.argv[1])
