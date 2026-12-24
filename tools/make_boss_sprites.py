"""Genera los sprites de los jefes: python tools/make_boss_sprites.py (requiere Pillow)."""
from PIL import Image, ImageDraw, ImageColor
W, H, CX, CY = 88, 76, 44, 38
INK = (16, 8, 24, 255)

def tone(c, f):
    r = ImageColor.getrgb(c)
    return tuple(int(v + (255 - v) * f) if f > 0 else int(v * (1 + f)) for v in r) + (255,)

def part(img, kind, pts, col, mirror=True):
    m = Image.new("1", (W, H))
    d = ImageDraw.Draw(m)
    for s in ([1, -1] if mirror else [1]):  # una sola máscara: sin costura central
        q = [(CX + x * s - (s < 0), CY + y) for x, y in pts]
        if kind == "p":
            d.polygon(q, fill=1)
        else:  # elipse: esquinas opuestas
            (a, b), (c, e) = q
            d.ellipse([min(a, c), b, max(a, c), e], fill=1)
    if m.getbbox():
        inside = lambda x, y: 0 <= x < W and 0 <= y < H and m.getpixel((x, y))
        box = m.getbbox()
        for y in range(H):
            for x in range(W):
                if inside(x, y):
                    if not inside(x, y - 2) or not inside(x - 2, y): c = tone(col, .38)
                    elif not inside(x, y + 2) or not inside(x + 2, y): c = tone(col, -.45)
                    elif y > (box[1] + box[3]) / 2 and (x + y) % 2: c = tone(col, -.22)
                    else: c = tone(col, 0)
                    img.putpixel((x, y), c)
                elif any(inside(x + i, y + j) for i, j in ((1, 0), (-1, 0), (0, 1), (0, -1))):
                    img.putpixel((x, y), INK)

p = lambda pts, c, m=True: ("p", pts, c, m)
e = lambda x0, y0, x1, y1, c, m=False: ("e", [(x0, y0), (x1, y1)], c, m)
eye = lambda x, y, c: [e(x - 4, y - 4, x + 4, y + 4, "#ffffff", True), e(x - 2, y - 2, x + 2, y + 3, c, True)]
feathers = lambda c, n: [p([(8, -6 + i * 6), (40 - i * 5, -30 + i * 10), (30 - i * 3, -10 + i * 9), (10, 2 + i * 5)], c) for i in range(n)]

BOSSES = [  # (alas, cuerpo)
 ([],  # 1 Zyrax: mantis-avispa sin alas
  [p([(8, -10), (24, -24), (40, -18), (42, 4), (36, -8), (24, -12), (12, 0)], "#6a1cb0"),
   p([(36, -10), (42, 4), (39, 20), (36, 4), (31, -8)], "#d8f06a"),
   p([(10, 6), (26, 10), (32, 26), (27, 24), (22, 15), (8, 13)], "#6a1cb0"),
   e(-9, -37, 9, -20, "#9d2fe8"), e(-13, -27, 13, -9, "#7cd010"),
   p([(0, -37), (5, -33), (0, -28)], "#f4e27a"),
   p([(0, -18), (20, -14), (25, 0), (13, 10), (0, 12)], "#4f9a12"),
   p([(10, -14), (19, -29), (19, -12)], "#d8f06a"),
   p([(0, -13), (14, -8), (17, 7), (9, 20), (0, 25)], "#86e01a"),
   p([(2, -3), (14, -9), (15, 0), (7, 5)], "#2a0838"), p([(4, -2), (13, -7), (12, -1), (7, 2)], "#ff2bd0"),
   e(4, -11, 7, -8, "#ff2bd0", True), p([(0, -18), (6, -9), (0, 0)], "#9d2fe8"),
   p([(0, 11), (8, 14), (5, 22), (0, 19)], "#2a0838"),
   p([(8, 13), (19, 20), (17, 31), (5, 37), (12, 28), (12, 23), (6, 20)], "#f4e27a")]),
 (feathers("#e08a22", 3),  # 2 Kragor
  [p([(0, -34), (16, -28), (26, -6), (18, 8), (0, 12)], "#a85a24"), p([(14, -22), (24, -34), (22, -16)], "#f2c230"),
   e(8, -4, 22, 24, "#4f9a3a", True), e(-9, -2, 9, 30, "#5cae40"), *eye(14, 10, "#e0103a"),
   p([(0, 6), (8, 8), (6, 13), (0, 12)], "#d52018"), e(-4, 19, 4, 27, "#2a0c10"), p([(0, -38), (5, -20), (0, -12)], "#d52018")]),
 (feathers("#2a78d8", 2),  # 3 Crion
  [p([(8, -8), (20, -20), (24, 4), (19, 20), (14, 4)], "#35c6e8"), p([(0, -36), (12, -16), (17, 6), (0, 30)], "#1f7fe0"),
   p([(0, -36), (7, -10), (0, 4)], "#9af2ff"), e(-9, -2, 9, 16, "#e8ffff"), e(-4, 3, 4, 12, "#0066ff")]),
 ([p([(20, -12), (34, -28), (36, -12), (43, -4), (38, 14), (24, 12)], "#5a2a30")],  # 4 Vulkan
  [p([(0, -30), (8, -36), (12, -24), (24, -22), (28, -4), (22, 16), (10, 26), (0, 24)], "#4a3038"),
   p([(6, -10), (22, -14), (17, -3), (8, -2)], "#ffb000"), p([(0, 6), (18, 5), (12, 20), (0, 22)], "#ff3a00"),
   p([(3, 6), (8, 6), (5, 13)], "#fff0c0"), p([(10, 6), (15, 6), (12, 11)], "#fff0c0"), p([(0, -28), (3, -18), (0, -8)], "#ff8c00")]),
 (feathers("#8fa6c4", 2),  # 5 Unit-09
  [p([(0, -34), (10, -18), (16, 8), (0, 26)], "#b0c4de"), p([(10, -6), (22, -2), (22, 8), (10, 10)], "#1668c8"),
   e(12, -3, 24, 15, "#0099ff", True), e(15, 3, 21, 9, "#00ffff", True),
   e(-12, -12, 12, 12, "#26304a"), e(-8, -8, 8, 8, "#ffffff"), e(-4, -3, 4, 6, "#00c8ff"), p([(0, -38), (3, -22), (0, -16)], "#0099ff")]),
 ([p([(12, -6), (30, -24), (40, -30), (34, -12), (20, 4)], "#7a00cc")],  # 6 Zoltar
  [e(-15, -34, 15, 0, "#ff00cc"), *eye(7, -18, "#3a0060"), e(-30, -10, 30, 14, "#6b4a8a"),
   e(-24, -4, 24, 6, "#a070c0"), e(12, 0, 24, 14, "#ff4500", True), e(4, 6, 10, 12, "#ffc400", True)]),
 ([q for i in range(3) for q in [p([(12, -10 + i * 6), (42 - i * 3, -34 + i * 22), (43 - i * 3, -26 + i * 22), (30, -12 + i * 14), (14, 0 + i * 6)], ["#ffd23a", "#e8a010", "#b87008"][i])]],  # 7 Omega
  [p([(14, -14), (28, -22), (32, -4), (20, 4)], "#d89a10"), p([(22, -2), (31, 0), (33, 22), (26, 28), (21, 18)], "#8a5a10"),
   p([(23, 24), (27, 36), (29, 27), (34, 34), (33, 22)], "#c8c0d8"), p([(0, -12), (20, -14), (14, 12), (6, 28), (0, 30)], "#c8860c"),
   e(-10, -7, 10, 13, "#2a0c28"), e(-6, -3, 6, 9, "#ff1744"),
   p([(7, -30), (18, -37), (17, -24), (10, -19)], "#e8e0f0"), p([(0, -34), (11, -28), (9, -13), (0, -9)], "#f2b418"),
   p([(2, -22), (9, -27), (8, -21), (2, -19)], "#ff1744"), p([(0, -17), (6, -16), (4, -12), (0, -12)], "#2a0c28")]),
]
for n, layers in enumerate(BOSSES, 1):
    for name, parts in zip(("wings", "body"), layers):
        img = Image.new("RGBA", (W, H))
        for spec in parts:
            part(img, *spec)
        img.save(f"assets/sprites/bosses_px/boss{n}_{name}.png")
