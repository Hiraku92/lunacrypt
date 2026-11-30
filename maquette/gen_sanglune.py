import os, json, math, random, datetime

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "sanglune")
PROJ = os.path.join(ROOT, "project")
os.makedirs(PROJ, exist_ok=True)

LH = 281.333


def n(v):
    if abs(v - round(v)) < 1e-6:
        return str(int(round(v)))
    return f"{v:.2f}".rstrip('0').rstrip('.')


def R(x, y, w, h, fill, op=None):
    o = f' opacity="{op}"' if op is not None else ''
    return f'<rect x="{n(x)}" y="{n(y)}" width="{n(w)}" height="{n(h)}" fill="{fill}"{o}/>'


def spr(rows, pal, x0, y0, ps=1, flip=False, op=None):
    out = []
    for j, row in enumerate(rows):
        if flip:
            row = row[::-1]
        i = 0
        while i < len(row):
            c = row[i]
            if c in '. ':
                i += 1
                continue
            k = i
            while k < len(row) and row[k] == c:
                k += 1
            out.append(R(x0 + i * ps, y0 + j * ps, (k - i) * ps, ps, pal[c]))
            i = k
    s = ''.join(out)
    if op is not None:
        s = f'<g opacity="{op}">{s}</g>'
    return s


def mask(x0, y0, w, h, fn):
    """fn(x,y)-> color or None, local coords; merges runs."""
    out = []
    for y in range(h):
        x = 0
        while x < w:
            c = fn(x, y)
            if c is None:
                x += 1
                continue
            k = x
            while k < w and fn(k, y) == c:
                k += 1
            out.append(R(x0 + x, y0 + y, k - x, 1, c))
            x = k
    return ''.join(out)


def disk(cx, cy, r, fill, op=None, r0=-1.0):
    x0, y0 = int(math.floor(cx - r)) - 1, int(math.floor(cy - r)) - 1
    size = int(2 * r) + 4

    def fn(x, y):
        d = math.hypot(x0 + x + .5 - cx, y0 + y + .5 - cy)
        return fill if r0 < d <= r else None
    s = mask(x0, y0, size, size, fn)
    if op is not None:
        s = f'<g opacity="{op}">{s}</g>'
    return s


def line(x0, y0, x1, y1, fill, op=None):
    pts = []
    dx, dy = abs(x1 - x0), -abs(y1 - y0)
    sx, sy = (1 if x0 < x1 else -1), (1 if y0 < y1 else -1)
    err = dx + dy
    x, y = x0, y0
    while True:
        pts.append(R(x, y, 1, 1, fill))
        if x == x1 and y == y1:
            break
        e2 = 2 * err
        if e2 >= dy:
            err += dy
            x += sx
        if e2 <= dx:
            err += dx
            y += sy
    s = ''.join(pts)
    if op is not None:
        s = f'<g opacity="{op}">{s}</g>'
    return s


def tiles(x0, y0, x1, y1, c, seed, tw=10, th=10, stagger=True, checker=None, specks=2):
    rnd = random.Random(seed)
    out = [R(x0, y0, x1 - x0, y1 - y0, c['base'])]
    row = 0
    y = y0
    while y < y1:
        hh = min(th, y1 - y)
        off = (tw // 2 if (stagger and row % 2) else 0)
        x = x0 - off
        col = 0
        while x < x1:
            a, b = max(x, x0), min(x + tw, x1)
            if b > a:
                if checker and (row + col) % 2:
                    out.append(R(a, y, b - a, hh, checker))
                if rnd.random() < .55:
                    out.append(R(a, y, b - a - 1, 1, c['light']))
                if rnd.random() < .35:
                    out.append(R(a, y + hh - 2, b - a - 1, 1, c['dark']))
                for _ in range(specks):
                    sx, sy = rnd.randint(a, max(a, b - 2)), rnd.randint(y + 1, max(y + 1, y + hh - 2))
                    out.append(R(sx, sy, 1, 1, rnd.choice([c['light'], c['dark']])))
                if rnd.random() < .08 and hh >= 8 and b - a >= 6:
                    cx, cy = a + 2, y + 2
                    for _ in range(4):
                        out.append(R(cx, cy, 1, 1, c['mortar']))
                        cx += rnd.choice([0, 1])
                        cy += 1
                out.append(R(b - 1, y, 1, hh, c['mortar']))
            x += tw
            col += 1
        out.append(R(x0, y + hh - 1, x1 - x0, 1, c['mortar']))
        y += th
        row += 1
    return ''.join(out)


def bayer(x, y):
    return [[0, 2], [3, 1]][y % 2][x % 2] / 4.0


# ---------------------------------------------------------------- sprites
HERO = [
    ".....kkkk.....",
    "...kkhhhhkk...",
    "..khhhhhhhhk..",
    "..khHhhhhHhk..",
    "..kHssssssHk..",
    "..kHsesesHHk..",
    "..khssssssHk..",
    ".kkhHssdsHhkk.",
    "kcCkkggggkkCck",
    "kcCkwwrrwwkCck",
    "kcCkkwrrwkkCck",
    "kccCkppppkCcck",
    "kRcCkppppkCcRk",
    "kRccCkppkCccRk",
    ".kRcckbkkbkcRk",
    "..kRkkbk.kbkk.",
    "...kk.bk.kb...",
    "......kk.kk...",
]
HERO[5] = "..kHsessesHk.."

SKEL = [
    "...kkkkkk...",
    "..kbbbbbbk..",
    "..kbBbbBbk..",
    "..kbBbbBbk..",
    "..kbbbbbbk..",
    "...kbkbkbk..",
    "....kkkkk...",
    "..kkbkbkbkk.",
    ".kbkbbbbbkbk",
    ".kbkkbkbkkbk",
    ".kk.kbbbk.kk",
    "....kbkbk...",
    "...kbk.kbk..",
    "...kbk.kbk..",
    "..kkk...kkk.",
]

BAT = [
    "k...........k",
    "kk...kkk...kk",
    "kpk.kpppk.kpk",
    "kppkpepepkppk",
    ".kpppppppppk.",
    "..kpk.k.kpk..",
    "...k.....k...",
]

GHOST = [
    "...kkkkk...",
    "..kwwwwwk..",
    ".kwwwwwwwk.",
    ".kwkkwkkwk.",
    ".kwkkwkkwk.",
    ".kwwwwwwwk.",
    ".kwwwkwwwk.",
    ".kwwwwwwwk.",
    "kwwwwwwwwwk",
    "kwwwwwwwwwk",
    "kwwkwwwkwwk",
    "kwk.kwk.kwk",
    ".k...k...k.",
]

KNIGHT = [
    "....kkkk....",
    "..kkaaaakk..",
    ".kaaaaaaaak.",
    ".kaKeKKeKak.",
    ".kaaaaaaaak.",
    "..kaAaaAak..",
    ".kkkaaaakkk.",
    "kaaakaakaaak",
    "kAaakRRkaaAk",
    "kAakkRRkkaAk",
    ".kk.kRRk.kk.",
    "....kRRk....",
    "...kaakaak..",
    "...kak.kak..",
    "...kak.kak..",
    "..kkk...kkk.",
]

DAGGER = [".w.", ".w.", "wWw", ".w.", ".g.", "ggg", ".g."]
BOLT = [".y.", "yYy", ".y.", ".b.", ".b.", ".b.", "f.f"]
BONE = ["b...b", ".bbb.", "b...b"]
SKULL = [".bbb.", "bkbkb", "bbbbb", ".b.b."]
SOUL = [".o.", "oOo", ".o."]
COIN = [".yy.", "yYyy", "yyyk", ".kk."]


def shadow(x, y, w):
    return R(x + 1, y, w - 2, 1, "#000", .35) + R(x, y + 1, w, 1, "#000", .35) + R(x + 1, y + 2, w - 2, 1, "#000", .25)


def hpbar(x, y, w, frac, fill="#e0303f"):
    return R(x - 1, y - 1, w + 2, 4, "#07050a") + R(x, y, w, 2, "#3a1a22") + R(x, y, max(1, round(w * frac)), 2, fill) + R(x, y, max(1, round(w * frac)), 1, "#ffffff", .35)


def candle(x, y, glow="#ffb347"):
    s = disk(x + 1.5, y + 1, 6, glow, .12) + disk(x + 1.5, y + 1, 3.5, glow, .18)
    s += R(x + 1, y - 2, 1, 1, "#fff6c8") + R(x, y - 1, 3, 2, "#ffd27a") + R(x + 1, y + 1, 1, 1, "#ff8a3d")
    s += R(x, y + 2, 3, 5, "#e9e2c8") + R(x + 2, y + 2, 1, 5, "#b8ae8e") + R(x - 1, y + 7, 5, 1, "#8a6a2a")
    return s


def joystick(cx, cy):
    s = disk(cx, cy, 18, "#000000", .22)
    s += disk(cx, cy, 18, "#ffffff", .30, r0=16.4)
    kx, ky = cx - 5, cy - 4
    s += disk(kx, ky + 1, 7.5, "#000000", .35)
    s += disk(kx, ky, 7.5, "#ffffff", .55)
    s += disk(kx, ky, 7.5, "#ffffff", .5, r0=6.4)
    s += disk(kx - 2, ky - 2, 2.2, "#ffffff", .6)
    return s


# ---------------------------------------------------------------- HTML helpers
FONT_LINK = '<link href="https://fonts.googleapis.com/css2?family=Jacquard+24&amp;family=Pixelify+Sans:wght@400;600;700&amp;family=Silkscreen:wght@400;700&amp;display=swap" rel="stylesheet">'
TXT_OUT = "text-shadow: 2px 0 0 #07050c, -2px 0 0 #07050c, 0 2px 0 #07050c, 0 -2px 0 #07050c, 2px 2px 0 #07050c, -2px -2px 0 #07050c, 2px -2px 0 #07050c, -2px 2px 0 #07050c"


def px_icon(rows, pal, ps, label=None):
    w = max(len(r) for r in rows)
    h = len(rows)
    aria = f'role="img" aria-label="{label}"' if label else 'aria-hidden="true"'
    return (f'<svg {aria} width="{w*ps}" height="{h*ps}" viewBox="0 0 {w} {h}" shape-rendering="crispEdges" '
            f'style="display: block; flex-shrink: 0">{spr(rows, pal, 0, 0)}</svg>')


PAUSE_ICON = ["kk.kk", "kk.kk", "kk.kk", "kk.kk", "kk.kk", "kk.kk"]


def hud(chapter, room, level, xp, souls, accent, panel, border, extra=""):
    coin = px_icon(SOUL, {"o": accent, "O": "#ffffff"}, 5)
    pause = px_icon(PAUSE_ICON, {"k": "#f2eefc"}, 3)
    return f'''
<div style="position: absolute; left: 0; top: 0; width: 390px; box-sizing: border-box; padding: 10px 12px 0; display: flex; flex-direction: column; gap: 8px">
<div style="display: flex; align-items: center; justify-content: space-between; gap: 10px">
<button aria-label="Pause" style="width: 44px; height: 44px; display: flex; align-items: center; justify-content: center; background: {panel}; border: 3px solid {border}; box-shadow: 0 0 0 2px #07050c; padding: 0; cursor: pointer">{pause}</button>
<div style="display: flex; flex-direction: column; align-items: center; gap: 2px; font-family: 'Silkscreen', monospace; color: #f2eefc; {TXT_OUT}">
<span style="font-size: 11px; letter-spacing: 1px; color: #b9b2d6">{chapter}</span>
<span style="font-size: 15px; font-weight: 700">{room}</span>
</div>
<div style="display: flex; align-items: center; gap: 6px; min-width: 92px; justify-content: flex-end; font-family: 'Silkscreen', monospace; font-size: 15px; font-weight: 700; color: #f2eefc; {TXT_OUT}">{coin}<span>{souls}</span></div>
</div>
<div style="position: relative; height: 18px; background: #07050c; border: 2px solid {border}; box-sizing: border-box">
<div style="position: absolute; left: 0; top: 0; bottom: 0; width: {int(xp*100)}%; background: {accent}"></div>
<div style="position: absolute; left: 0; top: 0; height: 4px; width: {int(xp*100)}%; background: #ffffff; opacity: .35"></div>
<span style="position: absolute; left: 0; right: 0; top: -1px; text-align: center; font-family: 'Silkscreen', monospace; font-size: 11px; font-weight: 700; color: #ffffff; {TXT_OUT}">NIV. {level}</span>
</div>
{extra}
</div>'''


def label(x, y, text, color="#ffffff", size=14, center=True):
    tr = "transform: translateX(-50%);" if center else ""
    return (f'<span style="position: absolute; left: {x}px; top: {y}px; {tr} white-space: nowrap; font-family: \'Silkscreen\', monospace; '
            f'font-weight: 700; font-size: {size}px; color: {color}; {TXT_OUT}">{text}</span>')


def page(title, board_label, body, aria):
    return f'''<!doctype html>
<html lang="fr">
<head>
<meta charset="utf-8">
<title>{title}</title>
<script src="./support.js"></script>
</head>
<body>
<x-dc>
<helmet>
{FONT_LINK}
<style>
body{{margin:0;background:#07050c}}
a{{color:#e3b44c}}a:hover{{color:#ffd27a}}
</style>
</helmet>
<div style="width: 390px; height: 844px; position: relative; overflow: hidden; background: #07050c; font-family: 'Silkscreen', monospace">
{body}
</div>
</x-dc>
<script type="text/x-dc" data-dc-script data-props='{{"$preview":{{"width":390,"height":844}}}}'>
class Component extends DCLogic {{
renderVals() {{
return {{}};
}}
}}
</script>
</body>
</html>
'''


def svg_scene(inner, aria):
    return (f'<svg role="img" aria-label="{aria}" width="390" height="844" viewBox="0 0 130 {LH}" preserveAspectRatio="none" '
            f'shape-rendering="crispEdges" style="position: absolute; left: 0; top: 0; display: block">{inner}</svg>')


# ---------------------------------------------------------------- Piste A : Clair de lune
PA = dict(
    floor=dict(base="#2a2d48", mortar="#1b1d33", light="#363b5e", dark="#222540"),
    wall=dict(base="#1f1b33", mortar="#110e20", light="#2e2848", dark="#18152a"),
)
HERO_A = dict(k="#0e0a16", h="#e6e2f2", H="#a7a0c8", s="#f0d2bc", d="#c99c86", e="#d0303f", c="#22305e", C="#3b4f94",
              R="#b3263a", g="#e3b44c", w="#e8e4f4", r="#b3263a", p="#2a1f45", b="#1a1426")
SKEL_A = dict(k="#120e14", b="#e9e2c8", B="#c23040")
BAT_A = dict(k="#0d0a12", p="#5b3a7a", e="#ff3b4f")
DAG = dict(w="#dfe6ff", W="#ffffff", g="#e3b44c")


def arch_window(cx, top, w, h, frame, sky, moon=False, seed=1):
    x0 = cx - w // 2
    r = w / 2

    def inside(x, y, rr):
        if y >= r:
            return abs(x + .5 - r) <= rr
        return math.hypot(x + .5 - r, y + .5 - r) <= rr

    def fn(x, y):
        if inside(x, y, r - 2):
            return sky
        if inside(x, y, r):
            return frame
        return None
    s = mask(x0, top, w, h, fn)
    rnd = random.Random(seed)
    for _ in range(7):
        sx, sy = rnd.randint(2, w - 3), rnd.randint(3, h - 3)
        if inside(sx, sy, r - 3):
            s += R(x0 + sx, top + sy, 1, 1, "#c9d3ff", rnd.choice([.5, .8, 1]))
    if moon:
        s += disk(cx, top + 9, 4.6, "#f2ecd0") + disk(cx + 1.6, top + 8, 4.2, sky)
    s += R(cx, top + 2, 1, h - 2, frame) + R(x0 + 2, top + h // 2 + 2, w - 4, 1, frame)
    s += R(x0 - 1, top + h, w + 2, 2, "#3a3660")
    return s


def gate(cx, top, w, h, frame, inner, bar):
    x0 = cx - w // 2
    r = w / 2

    def inside(x, y, rr):
        if y >= r:
            return abs(x + .5 - r) <= rr
        return math.hypot(x + .5 - r, y + .5 - r) <= rr

    def fn(x, y):
        if inside(x, y, r - 2):
            return bar if (x - 3) % 3 == 0 and y > 2 else inner
        if inside(x, y, r):
            return frame
        return None
    return mask(x0, top, w, h, fn)


def pillar(x, y, h, base, light, dark):
    s = R(x + 2, y + h + 4, 12, 3, "#000", .3)
    s += R(x, y + h, 12, 4, dark) + R(x, y + h, 12, 1, light)
    s += R(x + 1, y + 3, 10, h - 3, base) + R(x + 1, y + 3, 2, h - 3, light) + R(x + 9, y + 3, 2, h - 3, dark)
    for k in range(y + 6, y + h, 6):
        s += R(x + 1, k, 10, 1, dark)
    s += R(x - 1, y, 14, 3, base) + R(x - 1, y, 14, 1, light) + R(x - 1, y + 3, 14, 1, dark)
    return s


def scene_a(dim=False):
    s = R(0, 0, 130, 29, "#0a0812")
    s += tiles(0, 28, 130, 62, PA['wall'], 3, tw=8, th=4, specks=1)
    s += arch_window(28, 31, 15, 26, "#4a4670", "#0d1030", moon=True, seed=4)
    s += arch_window(102, 31, 15, 26, "#4a4670", "#0d1030", seed=9)
    s += R(53, 34, 24, 28, "#2e2848")
    s += gate(65, 36, 20, 26, "#4a4670", "#07060d", "#3b3a52")
    s += R(62, 49, 6, 5, "#5a1020") + R(63, 50, 4, 3, "#c23040")
    s += candle(44, 44) + candle(84, 44)
    s += tiles(0, 62, 6, 268, PA['wall'], 5, tw=6, th=4, specks=0)
    s += tiles(124, 62, 130, 268, PA['wall'], 6, tw=6, th=4, specks=0)
    s += tiles(6, 62, 124, 268, PA['floor'], 11)
    s += R(6, 62, 118, 3, "#000", .38) + R(6, 62, 3, 206, "#000", .25) + R(121, 62, 3, 206, "#000", .25)
    s += tiles(0, 268, 130, LH, PA['wall'], 8, tw=8, th=4, specks=0) + R(0, 268, 130, 1, "#4a4670")
    # rug path
    s += R(54, 66, 22, 200, "#3a2050", .35)
    # obstacles
    s += pillar(18, 100, 22, "#4a4670", "#6b6798", "#2e2a4a")
    s += pillar(100, 100, 22, "#4a4670", "#6b6798", "#2e2a4a")
    # coffin
    s += R(56, 152, 20, 3, "#000", .3)
    s += R(57, 140, 16, 12, "#3a2418") + R(57, 140, 16, 1, "#5e3c28") + R(58, 143, 14, 1, "#2a170e")
    s += R(64, 142, 2, 8, "#e3b44c") + R(61, 145, 8, 2, "#e3b44c")
    # souls on floor
    for (x, y) in [(16, 196), (108, 226), (112, 214), (22, 236)]:
        s += disk(x + 1.5, y + 1.5, 4, "#7fb4ff", .18) + spr(SOUL, {"o": "#7fb4ff", "O": "#ffffff"}, x, y)
    # enemies
    s += shadow(28, 94, 12) + spr(SKEL, SKEL_A, 28, 80) + hpbar(29, 76, 10, .7)
    s += shadow(90, 92, 12) + spr(SKEL, SKEL_A, 90, 78, flip=True) + hpbar(91, 74, 10, 1)
    s += shadow(59, 132, 12) + spr(SKEL, SKEL_A, 59, 118) + hpbar(60, 114, 10, .25)
    s += R(42, 178, 9, 1, "#000", .25) + spr(BAT, BAT_A, 38, 164) + hpbar(40, 160, 9, .6)
    s += R(91, 190, 9, 1, "#000", .25) + spr(BAT, BAT_A, 88, 176, flip=True) + hpbar(90, 172, 9, 1)
    # enemy projectile (bone arc)
    s += line(36, 96, 40, 108, "#e9e2c8", .25) + spr(BONE, {"b": "#e9e2c8"}, 39, 109)
    # hero daggers + trails
    for (x, y) in [(64, 186), (64, 168), (65, 150)]:
        s += R(x + 1, y + 7, 1, 9, "#dfe6ff", .25) + spr(DAGGER, DAG, x, y)
    s += disk(65, 126, 6, "#ffffff", .25) + R(62, 124, 7, 1, "#ffffff", .8) + R(64, 122, 1, 5, "#ffffff", .8)
    # hero
    s += shadow(58, 216, 14) + spr(HERO_A, HERO_A, 58, 199) + hpbar(57, 194, 16, .82, "#4ccf6a")
    s += joystick(65, 249)
    return s


def overlays_a():
    o = label(195, 341, "-128")
    o += label(105, 222, "-64", size=12)
    o += label(195, 556, "842", color="#c8ffd2", size=12)
    return o


# ---------------------------------------------------------------- Piste B : Cathédrale écarlate
PB = dict(
    floor=dict(base="#2f1920", mortar="#1a0c11", light="#47262f", dark="#24121a"),
    wall=dict(base="#2a1a1f", mortar="#160c10", light="#3d262d", dark="#20131a"),
)
HERO_B = dict(k="#0e0a0e", h="#2b2230", H="#4a3d55", s="#f0d2bc", d="#c99c86", e="#3a2a40", c="#5a1420", C="#8e2233",
              R="#e3b44c", g="#e3b44c", w="#efe6d6", r="#8e1b2a", p="#2a1a22", b="#1a1014")
KNIGHT_B = dict(k="#0f0d12", a="#8f97a8", A="#c5ccd8", K="#1a1a22", e="#ff3030", R="#8e1b2a")
GHOST_B = dict(k="#2a2f4a", w="#dfe8ff")
BOLT_P = dict(y="#ffd27a", Y="#ffffff", b="#8a5a2a", f="#e3b44c")


def rose_window(cx, cy, r):
    cols = ["#c0392b", "#2e86c1", "#f1c40f", "#27ae60", "#8e44ad", "#2e86c1", "#e67e22", "#c0392b"]
    x0, y0 = int(cx - r) - 1, int(cy - r) - 1
    size = int(2 * r) + 3

    def fn(x, y):
        px, py = x0 + x + .5 - cx, y0 + y + .5 - cy
        d = math.hypot(px, py)
        if d > r:
            return None
        if d > r - 1.5:
            return "#8a7a5a"
        if d < 2.2:
            return "#f1c40f"
        if d < 3.2:
            return "#0d0a0c"
        a = (math.atan2(py, px) + math.pi) / (2 * math.pi) * 8
        if abs(a - round(a)) < .09 or abs(d - r * .6) < .6:
            return "#0d0a0c"
        seg = int(a) % 8
        return cols[(seg + (1 if d < r * .6 else 0)) % 8]
    return mask(x0, y0, size, size, fn)


def pew(x, y, w):
    s = R(x + 1, y + 7, w, 2, "#000", .3)
    s += R(x, y, w, 3, "#4a2a1a") + R(x, y, w, 1, "#6b3f26")
    s += R(x, y + 3, w, 4, "#2a170e") + R(x, y + 3, w, 1, "#5a341f")
    s += R(x, y, 1, 7, "#1a0e08") + R(x + w - 1, y, 1, 7, "#1a0e08")
    return s


def scene_b():
    s = R(0, 0, 130, 29, "#0c0608")
    s += tiles(0, 28, 130, 62, PB['wall'], 13, tw=8, th=4, specks=1)
    s += disk(65, 45, 16, "#ff6a4a", .10)
    s += rose_window(65, 45, 14)
    for x in (24, 106):
        s += arch_window(x, 33, 11, 24, "#5a3a40", "#3a1830", seed=x)
    s += candle(40, 46, "#ffb347") + candle(88, 46, "#ffb347")
    s += tiles(0, 62, 6, 268, PB['wall'], 15, tw=6, th=4, specks=0)
    s += tiles(124, 62, 130, 268, PB['wall'], 16, tw=6, th=4, specks=0)
    s += tiles(6, 62, 124, 268, PB['floor'], 17, tw=10, th=10, stagger=False, checker="#3d2028", specks=1)
    # carpet
    s += R(52, 62, 26, 206, "#8e1b2a") + R(52, 62, 1, 206, "#d9a441") + R(77, 62, 1, 206, "#d9a441")
    s += R(54, 62, 1, 206, "#6e1220") + R(75, 62, 1, 206, "#6e1220")
    for yy in range(70, 266, 14):
        s += R(64, yy, 2, 1, "#d9a441") + R(63, yy + 1, 4, 1, "#d9a441") + R(64, yy + 2, 2, 1, "#d9a441")
    s += R(6, 62, 118, 3, "#000", .4) + R(6, 62, 3, 206, "#000", .25) + R(121, 62, 3, 206, "#000", .25)
    s += tiles(0, 268, 130, LH, PB['wall'], 18, tw=8, th=4, specks=0) + R(0, 268, 130, 1, "#5a3a40")
    # pews
    for yy in (128, 146):
        s += pew(10, yy, 32) + pew(88, yy, 32)
    # boss
    s += disk(65, 84, 22, "#ff3030", .07)
    s += R(54, 99, 22, 2, "#000", .35) + R(52, 101, 26, 2, "#000", .25)
    s += spr(KNIGHT, KNIGHT_B, 53, 67, ps=2)
    # bullet ring
    for ring, rad, count, off in ((0, 24, 12, 0), (1, 38, 12, 15)):
        for i in range(count):
            a = math.radians(i * 360 / count + off)
            bx, by = 65 + rad * math.cos(a), 84 + rad * math.sin(a)
            if 64 < by < 262 and 8 < bx < 120 and not (ring == 0 and by < 70):
                s += disk(bx, by, 3.2, "#ff3b3b", .35) + disk(bx, by, 2, "#ff3b3b") + R(round(bx) - 1, round(by) - 1, 1, 1, "#ffd0d0")
    # ghosts
    s += spr(GHOST, GHOST_B, 16, 178, op=.7) + R(18, 194, 8, 1, "#000", .2)
    s += spr(GHOST, GHOST_B, 102, 190, flip=True, op=.7)
    # bolts
    for (x, y) in [(64, 184), (64, 162), (64, 140)]:
        s += R(x + 1, y + 7, 1, 10, "#ffd27a", .3) + spr(BOLT, BOLT_P, x, y)
    s += disk(65, 104, 5, "#ffffff", .3)
    # hero
    s += shadow(58, 216, 14) + spr(HERO, HERO_B, 58, 199) + hpbar(57, 194, 16, .58, "#4ccf6a")
    s += joystick(65, 249)
    return s


def overlays_b():
    o = label(195, 286, "CRIT ! 1 240", color="#ffd27a", size=15)
    o += label(195, 556, "611", color="#c8ffd2", size=12)
    return o


def boss_bar():
    return f'''<div style="display: flex; flex-direction: column; gap: 3px; margin-top: 2px">
<span style="font-family: 'Pixelify Sans', monospace; font-size: 14px; font-weight: 700; letter-spacing: 1px; color: #ffd27a; text-align: center; {TXT_OUT}">LE GARDIEN DE LA NEF</span>
<div style="position: relative; height: 12px; background: #07050c; border: 2px solid #d9a441; box-sizing: border-box">
<div style="position: absolute; left: 0; top: 0; bottom: 0; width: 68%; background: #c0202f"></div>
<div style="position: absolute; left: 68%; top: 0; bottom: 0; width: 9%; background: #ffd0d0; opacity: .6"></div>
</div>
</div>'''


# ---------------------------------------------------------------- Piste C : Catacombes
PC = dict(
    floor=dict(base="#2b2a1f", mortar="#1c1b13", light="#3a3828", dark="#23221a"),
    wall=dict(base="#3b3628", mortar="#211e15", light="#4d4734", dark="#2d291e"),
)
HERO_C = dict(k="#0b0d0a", h="#4b5a46", H="#313b2e", s="#e0c4a8", d="#b8987c", e="#7fffb0", c="#2b3326", C="#43503b",
              R="#7fffb0", g="#9fd8b0", w="#cfd8c6", r="#3f6a4c", p="#1d2219", b="#141810")
SKEL_C = dict(k="#14130c", b="#cfc6a0", B="#6cff9e")
GHOST_C = dict(k="#1d3a2a", w="#8affc1")


def scene_c():
    s = R(0, 0, 130, 29, "#070806")
    s += R(0, 28, 130, 34, "#2d291e")
    for yy in (30, 40, 50):
        for xx in range(2 + (yy // 10 % 2) * 5, 128, 10):
            if 52 <= xx <= 74:
                continue
            s += R(xx, yy, 8, 8, "#14120c") + R(xx, yy + 8, 8, 1, "#4d4734")
            s += spr(SKULL, {"b": "#cfc6a0", "k": "#14120c"}, xx + 1, yy + 3)
    s += gate(65, 34, 22, 28, "#4d4734", "#040403", "#040403")
    for x in (22, 108):
        s += R(x, 48, 3, 6, "#3a2414") + R(x - 1, 47, 5, 2, "#5a3a20")
        s += R(x, 43, 3, 4, "#ffb347") + R(x + 1, 41, 1, 3, "#ffe08a") + R(x + 1, 45, 1, 2, "#ff7a2a")
    s += tiles(0, 62, 6, 268, PC['wall'], 21, tw=6, th=4, specks=0)
    s += tiles(124, 62, 130, 268, PC['wall'], 22, tw=6, th=4, specks=0)
    s += tiles(6, 62, 124, 268, PC['floor'], 23, tw=12, th=8, specks=4)
    s += R(6, 62, 118, 3, "#000", .45)
    s += tiles(0, 268, 130, LH, PC['wall'], 24, tw=8, th=4, specks=0)
    # pits
    for (x, y, w, h) in ((14, 118, 20, 14), (94, 150, 20, 14)):
        s += R(x - 1, y - 1, w + 2, h + 2, "#3a3828") + R(x, y, w, h, "#050504") + R(x, y, w, 3, "#14130c")
    # bones on floor
    rnd = random.Random(5)
    for _ in range(7):
        bx, by = rnd.randint(10, 115), rnd.randint(70, 260)
        s += spr(BONE, {"b": "#8f8768"}, bx, by)
    s += spr(SKULL, {"b": "#a59c7a", "k": "#1c1b13"}, 40, 236)
    # enemies
    s += shadow(38, 104, 12) + spr(SKEL, SKEL_C, 38, 90) + hpbar(39, 86, 10, .5)
    s += shadow(84, 114, 12) + spr(SKEL, SKEL_C, 84, 100, flip=True) + hpbar(85, 96, 10, .9)
    s += disk(25, 170, 9, "#8affc1", .12) + spr(GHOST, GHOST_C, 20, 164, op=.65)
    s += disk(106, 190, 9, "#8affc1", .12) + spr(GHOST, GHOST_C, 101, 184, flip=True, op=.65)
    # spectral bolt toward skeleton
    s += line(62, 196, 46, 110, "#7fffb0", .25)
    s += disk(48, 116, 3, "#7fffb0", .5) + disk(48, 116, 1.6, "#eafff2")
    # hero + orbiting blades
    hx, hy = 58, 196
    s += shadow(hx, hy + 17, 14) + spr(HERO, HERO_C, hx, hy) + hpbar(hx - 1, hy - 5, 16, .9, "#4ccf6a")
    cx, cy = hx + 7, hy + 9
    for i, ang in enumerate((20, 110, 200, 290)):
        for t in range(1, 5):
            a = math.radians(ang - t * 9)
            s += R(round(cx + 15 * math.cos(a)), round(cy + 15 * math.sin(a)), 1, 1, "#7fffb0", .45 - t * .09)
        a = math.radians(ang)
        bx, by = round(cx + 15 * math.cos(a)), round(cy + 15 * math.sin(a))
        s += spr([".a.", "aWa", ".a."], {"a": "#7fffb0", "W": "#ffffff"}, bx - 1, by - 1)
    # darkness map (pixel lighting, dithered)
    lights = [(cx, cy, 40), (23.5, 44, 24), (109.5, 44, 24), (25, 170, 13), (106, 190, 13), (48, 116, 10)]
    cell = 2
    dark = []
    for gy in range(int(29 / cell), int(LH / cell) + 1):
        row = []
        for gx in range(0, 65):
            px, py = gx * cell + 1, gy * cell + 1
            v = min(min(1.0, math.hypot(px - lx, py - ly) / r) for (lx, ly, r) in lights)
            idx = int(min(3, max(0, v * 3.2 + bayer(gx, gy) - .35)))
            row.append([0, .32, .58, .8][idx])
        x = 0
        while x < 65:
            a = row[x]
            k = x
            while k < 65 and row[k] == a:
                k += 1
            if a > 0:
                dark.append(R(x * cell, gy * cell, (k - x) * cell, cell, "#020302", a))
            x = k
    s += ''.join(dark)
    s += joystick(65, 249)
    return s


DON_DAGGERS = ["...w....w...", "...w....w...", "..wWw..wWw..", "...w....w...", "...w....w...", "...w....w...",
               "..ggg..ggg..", "...b....b...", "...b....b...", "..ggg..ggg.."]
DON_BLOOD = [".....r......", ".....r......", "....rrr.....", "....rrr.....", "...rrrrr....", "..rrrrrrr...",
             "..rRrrrrr...", "..rRrrrrr...", "..rrrrrrr...", "...rrrrr....", "....rrr....."]


def ricochet_rows():
    g = [['.'] * 12 for _ in range(12)]
    def pl(a, b):
        (x0, y0), (x1, y1) = a, b
        dx, dy = abs(x1 - x0), -abs(y1 - y0)
        sx, sy = (1 if x0 < x1 else -1), (1 if y0 < y1 else -1)
        err = dx + dy
        while True:
            g[y0][x0] = 'w'
            if (x0, y0) == (x1, y1):
                break
            e2 = 2 * err
            if e2 >= dy:
                err += dy; x0 += sx
            if e2 <= dx:
                err += dx; y0 += sy
    pl((1, 1), (5, 9))
    pl((5, 9), (10, 2))
    for (x, y) in ((9, 1), (10, 1), (11, 1), (11, 2), (11, 3), (8, 1)):
        g[y][x] = 'W'
    for x in range(12):
        g[11][x] = 'k'
    g[10] = ['.'] * 12
    return [''.join(r) for r in g]


DON_RICO = ricochet_rows()
DON_ORBIT = ["....aa......", "...a..a.....", "..a....a.W..", ".a......aWW.", ".a..ww..a...", "a..wwww..a..",
             ".a..ww..a...", ".WW.....a...", "..W....a....", "...a..a.....", "....aa......"]


def scene_c_extra():
    icons = [(DON_ORBIT, {"a": "#7fffb0", "w": "#cfd8c6", "W": "#ffffff"}, "Lames orbitales"),
             (DON_DAGGERS, {"w": "#dfe6ff", "W": "#ffffff", "g": "#e3b44c", "b": "#8a5a2a"}, "Double lame"),
             (DON_RICO, {"w": "#dfe6ff", "W": "#ffffff", "k": "#6b6798"}, "Ricochet"),
             (DON_BLOOD, {"r": "#c0202f", "R": "#ff8a8a"}, "Soif de sang")]
    cells = ''.join(
        f'<div style="width: 34px; height: 34px; display: flex; align-items: center; justify-content: center; background: #0f140d; border: 2px solid #3f6a4c">{px_icon(r, p, 2, lab)}</div>'
        for r, p, lab in icons)
    return f'<div style="display: flex; gap: 6px">{cells}</div>'


# ---------------------------------------------------------------- level-up modal (piste A)
def don_card(icon_rows, pal, name, rarity, rcolor, desc, border):
    ic = px_icon(icon_rows, pal, 5, None)
    return f'''<button style="width: 100%; display: flex; align-items: center; gap: 14px; text-align: left; padding: 12px; background: #14101f; border: 3px solid {border}; box-shadow: 0 0 0 3px #07050c, inset 0 -4px 0 #0b0814; cursor: pointer; font-family: 'Silkscreen', monospace">
<div style="width: 76px; height: 76px; flex-shrink: 0; display: flex; align-items: center; justify-content: center; background: #07050c; border: 2px solid {rcolor}">{ic}</div>
<div style="display: flex; flex-direction: column; gap: 5px; min-width: 0">
<span style="font-size: 11px; font-weight: 700; letter-spacing: 1px; color: {rcolor}">{rarity}</span>
<span style="font-family: 'Pixelify Sans', monospace; font-size: 20px; font-weight: 700; color: #f2eefc">{name}</span>
<span style="font-family: 'Pixelify Sans', monospace; font-size: 14px; line-height: 1.3; color: #c9c3e0">{desc}</span>
</div>
</button>'''


def modal():
    cards = don_card(DON_DAGGERS, {"w": "#dfe6ff", "W": "#ffffff", "g": "#e3b44c", "b": "#8a5a2a"}, "Double lame", "RARE",
                     "#7fb4ff", "Tu lances deux dagues à chaque attaque.", "#3b4f94")
    cards += don_card(DON_RICO, {"w": "#dfe6ff", "W": "#ffffff", "k": "#6b6798"}, "Ricochet", "RARE", "#7fb4ff",
                      "Tes dagues rebondissent deux fois sur les murs.", "#3b4f94")
    cards += don_card(DON_BLOOD, {"r": "#c0202f", "R": "#ff8a8a"}, "Soif de sang", "ÉPIQUE", "#e06aff",
                      "Chaque ennemi tué te rend 3 % de vie.", "#7a3a94")
    reroll = px_icon(["..www...", ".w...w.W", "w.....WW", "w....WWW", "w.......", ".w...w..", "..www..."], {"w": "#e3b44c", "W": "#ffd27a"}, 3)
    return f'''
<div style="position: absolute; inset: 0; background: #07050c; opacity: .78"></div>
<div style="position: absolute; left: 0; top: 0; width: 390px; height: 844px; box-sizing: border-box; padding: 96px 20px 40px; display: flex; flex-direction: column; align-items: center; gap: 14px">
<span style="font-family: 'Jacquard 24', serif; font-size: 64px; line-height: 1; color: #e3b44c; {TXT_OUT}">Niveau 8</span>
<span style="font-family: 'Silkscreen', monospace; font-size: 14px; letter-spacing: 2px; color: #f2eefc; margin-bottom: 10px">CHOISIS UN DON</span>
<div style="width: 100%; display: flex; flex-direction: column; gap: 16px">
{cards}
</div>
<button style="margin-top: 14px; min-height: 48px; display: flex; align-items: center; gap: 10px; padding: 10px 18px; background: #1f1830; border: 3px solid #e3b44c; box-shadow: 0 0 0 3px #07050c; cursor: pointer; font-family: 'Silkscreen', monospace; font-size: 13px; font-weight: 700; color: #ffd27a">{reroll}<span>RELANCER · 1 GRATUIT</span></button>
<span style="font-family: 'Pixelify Sans', monospace; font-size: 13px; color: #b9b2d6">Aucune pub pour relancer : une relance offerte par partie.</span>
</div>'''


# ---------------------------------------------------------------- accueil
def scene_home():
    s = ''
    bands = ["#07061a", "#0d0a24", "#140d2e", "#1d1036", "#2a1238", "#3a1436", "#4e1832", "#62202e"]
    y = 0
    bh = 21
    for i, c in enumerate(bands):
        s += R(0, y, 130, bh, c)
        if i + 1 < len(bands):
            nxt = bands[i + 1]
            for dx in range(0, 130, 2):
                s += R(dx + (0 if True else 1), y + bh - 2, 1, 1, nxt) + R(dx + 1, y + bh - 1, 1, 1, nxt)
        y += bh
    rnd = random.Random(42)
    for _ in range(40):
        sx, sy = rnd.randint(0, 129), rnd.randint(0, 90)
        s += R(sx, sy, 1, 1, "#e8e4ff", rnd.choice([.4, .7, 1]))
    # blood moon
    s += disk(92, 52, 30, "#ff5a4a", .06) + disk(92, 52, 24, "#ff5a4a", .10)
    s += disk(92, 52, 18, "#d8473f") + disk(90, 50, 15.5, "#e8584a")
    for (cx, cy, r) in ((86, 46, 3), (98, 58, 2.5), (95, 44, 1.6), (84, 58, 1.8)):
        s += disk(cx, cy, r, "#b83a36")
    s += disk(84, 44, 2, "#ff9a84", .6)
    # castle silhouette
    rnd = random.Random(7)
    sil = "#0a0712"
    s += mask(0, 120, 130, 60, lambda x, y: sil if y > 34 - 10 * math.sin((x + 10) / 26) else None)
    towers = [(8, 6, 98), (22, 9, 70), (34, 7, 88), (48, 12, 56), (62, 8, 80), (76, 14, 44), (92, 7, 74), (104, 10, 62), (118, 7, 92)]
    for (x, w, top) in towers:
        s += R(x, top, w, 160 - top, sil)
        for k in range(x, x + w, 2):
            s += R(k, top - 2, 1, 2, sil)
        if w >= 9:
            for j in range(w // 2 + 2):
                s += R(x + j - 1, top - 3 - j * 2 + 2, w + 2 - 2 * j, 2, sil) if w + 2 - 2 * j > 0 else ''
            s += R(x + w // 2, top - w - 3, 1, 4, sil)
        for _ in range(2):
            if rnd.random() < .8:
                wx, wy = x + rnd.randint(1, max(1, w - 3)), top + rnd.randint(6, 40)
                s += R(wx, wy, 1, 2, "#ffb347") + R(wx, wy, 1, 1, "#ffe08a")
    s += R(0, 160, 130, 130, sil)
    for (bx, by) in ((40, 30), (52, 22), (64, 36), (110, 92)):
        s += spr(["k...k", ".kkk.", "..k.."], {"k": "#050309"}, bx, by)
    # mist
    for yy, op in ((150, .10), (156, .14), (162, .08)):
        s += R(0, yy, 130, 3, "#8a6aa8", op)
    # ground scene for hero
    s += R(0, 172, 130, 120, "#07050c")
    return s


NAV = [
    (["..........", ".........w", "........ww", ".......ww.", "......ww..", ".g...ww...", "..g.ww....", "...gw.....", "..bgg.....", ".b...g....", "b........."], {"w": "#dfe6ff", "g": "#e3b44c", "b": "#8a5a2a"}, "Équipement"),
    (["....y.....", "....y.....", "...yyy....", "yyyyyyyyy.", ".yyyyyyy..", "..yyyyy...", "..yy.yy...", ".yy...yy..", ".y.....y.."], {"y": "#e3b44c"}, "Talents"),
    (["w.w.w.w", "wwwwwww", ".wwwww.", ".wkwkw.", ".wwwww.", ".wwkww.", ".wwkww.", "wwwwwww"], {"w": "#ffd27a", "k": "#3a1218"}, "Donjon"),
    (["..wwwww...", ".wwwwwww..", "wwwwwwwww.", "wkkwwwkkw.", "wkkwwwkkw.", "wwwwkwwww.", ".wwwwwww..", "..w.w.w...", "..wwwww..."], {"w": "#e9e2c8", "k": "#1a1426"}, "Bestiaire"),
]


def gear_rows():
    rows = []
    for y in range(10):
        r = ''
        for x in range(10):
            dx, dy = x + .5 - 5, y + .5 - 5
            d = math.hypot(dx, dy)
            a = math.degrees(math.atan2(dy, dx)) % 45
            if 1.6 < d <= 3.4 or (3.4 < d <= 4.8 and (a < 14 or a > 31)):
                r += 'w'
            else:
                r += '.'
        rows.append(r)
    return rows


NAV.append((gear_rows(), {"w": "#b9b2d6"}, "Réglages"))


def home_html():
    souls = px_icon(SOUL, {"o": "#7fb4ff", "O": "#ffffff"}, 5)
    nav = ''
    for i, (rows, pal, lab) in enumerate(NAV):
        active = (i == 2)
        bg = "#2a1238" if active else "#110d1c"
        bd = "#e3b44c" if active else "#2e2848"
        col = "#ffd27a" if active else "#b9b2d6"
        nav += (f'<button style="flex: 1 1 0; min-width: 0; min-height: 64px; display: flex; flex-direction: column; align-items: center; justify-content: center; gap: 6px; '
                f'background: {bg}; border: 0; border-top: 3px solid {bd}; cursor: pointer; padding: 6px 2px">{px_icon(rows, pal, 3, None)}'
                f'<span style="font-family: \'Silkscreen\', monospace; font-size: 9px; color: {col}">{lab}</span></button>')
    left = px_icon(["...k", "..kk", ".kkk", "kkkk", ".kkk", "..kk", "...k"], {"k": "#e3b44c"}, 3)
    right = px_icon(["k...", "kk..", "kkk.", "kkkk", "kkk.", "kk..", "k..."], {"k": "#e3b44c"}, 3)
    hero = px_icon(HERO, HERO_A, 5, "Le héros")
    return f'''
<div style="position: absolute; left: 0; top: 0; width: 390px; box-sizing: border-box; padding: 12px 14px; display: flex; align-items: center; justify-content: space-between">
<div style="display: flex; align-items: center; gap: 8px; padding: 6px 10px; background: #110d1c; border: 3px solid #2e2848; box-shadow: 0 0 0 2px #07050c">
<span style="font-family: 'Silkscreen', monospace; font-size: 11px; color: #b9b2d6">NIV.</span>
<span style="font-family: 'Silkscreen', monospace; font-size: 16px; font-weight: 700; color: #f2eefc">14</span>
</div>
<div style="display: flex; align-items: center; gap: 8px; padding: 6px 10px; background: #110d1c; border: 3px solid #2e2848; box-shadow: 0 0 0 2px #07050c">{souls}
<span style="font-family: 'Silkscreen', monospace; font-size: 16px; font-weight: 700; color: #f2eefc">12 480</span>
</div>
</div>
<div style="position: absolute; left: 0; top: 70px; width: 390px; display: flex; flex-direction: column; align-items: center; gap: 2px">
<span style="font-family: 'Jacquard 24', serif; font-size: 84px; line-height: 1; color: #f2eefc; {TXT_OUT}">Sanglune</span>
<span style="font-family: 'Silkscreen', monospace; font-size: 11px; letter-spacing: 2px; color: #ffb1a3; {TXT_OUT}">LA NUIT NE FINIT JAMAIS</span>
</div>
<div style="position: absolute; left: 0; top: 452px; width: 390px; display: flex; justify-content: center">{hero}</div>
<div style="position: absolute; left: 0; top: 452px; width: 390px; height: 1px"></div>
<div style="position: absolute; left: 20px; right: 20px; top: 560px; display: flex; flex-direction: column; gap: 14px">
<div style="display: flex; align-items: center; gap: 10px; padding: 10px; background: #110d1c; border: 3px solid #2e2848; box-shadow: 0 0 0 3px #07050c">
<button aria-label="Chapitre précédent" style="width: 44px; height: 44px; flex-shrink: 0; display: flex; align-items: center; justify-content: center; background: #1f1830; border: 2px solid #3b3358; cursor: pointer; padding: 0">{left}</button>
<div style="flex: 1 1 auto; display: flex; flex-direction: column; align-items: center; gap: 4px; min-width: 0">
<span style="font-family: 'Silkscreen', monospace; font-size: 11px; color: #b9b2d6">CHAPITRE 3</span>
<span style="font-family: 'Pixelify Sans', monospace; font-size: 20px; font-weight: 700; color: #f2eefc">La Nef engloutie</span>
<span style="font-family: 'Silkscreen', monospace; font-size: 10px; color: #7fb4ff">MEILLEUR : SALLE 38 / 50</span>
</div>
<button aria-label="Chapitre suivant" style="width: 44px; height: 44px; flex-shrink: 0; display: flex; align-items: center; justify-content: center; background: #1f1830; border: 2px solid #3b3358; cursor: pointer; padding: 0">{right}</button>
</div>
<button style="min-height: 68px; display: flex; flex-direction: column; align-items: center; justify-content: center; gap: 2px; background: #8e1b2a; border: 3px solid #e3b44c; box-shadow: 0 0 0 3px #07050c, inset 0 -6px 0 #5a0f1a, inset 0 4px 0 #b3263a; cursor: pointer">
<span style="font-family: 'Silkscreen', monospace; font-size: 26px; font-weight: 700; color: #fff6e0; {TXT_OUT}">JOUER</span>
<span style="font-family: 'Pixelify Sans', monospace; font-size: 12px; color: #ffd8c8">Sans énergie, sans pub</span>
</button>
</div>
<nav aria-label="Menu principal" style="position: absolute; left: 0; bottom: 0; width: 390px; display: flex; background: #0b0814">{nav}</nav>'''


# ---------------------------------------------------------------- write files
def write(name, content):
    with open(os.path.join(PROJ, name), "w", encoding="utf-8", newline="\n") as f:
        f.write(content)
    print(name, len(content))


A_ARIA = "Piste A : salle de château au clair de lune, le héros lance des dagues sur des squelettes et des chauves-souris"
write("Main.dc.html", page("Piste A · Clair de lune", "", svg_scene(scene_a(), A_ARIA) + overlays_a() +
      hud("CHAPITRE 3", "SALLE 12 / 50", 7, .62, "1 284", "#7fb4ff", "#14101f", "#3b3358"), A_ARIA))
B_ARIA = "Piste B : nef de cathédrale, combat contre un chevalier géant qui tire un anneau de projectiles"
write("piste-b.dc.html", page("Piste B · Cathédrale écarlate", "", svg_scene(scene_b(), B_ARIA) + overlays_b() +
      hud("CHAPITRE 3", "SALLE 25 / 50 · BOSS", 11, .35, "2 906", "#e3b44c", "#1c0e14", "#5a3a40", boss_bar()), B_ARIA))
C_ARIA = "Piste C : catacombes plongées dans le noir, éclairées par des torches et par les lames spectrales qui tournent autour du héros"
write("piste-c.dc.html", page("Piste C · Catacombes", "", svg_scene(scene_c(), C_ARIA) +
      label(141, 255, "-96", color="#b6ffd2", size=13) +
      hud("CHAPITRE 2", "SALLE 31 / 50", 9, .8, "3 517", "#7fffb0", "#0f140d", "#3f6a4c", scene_c_extra()), C_ARIA))
write("don.dc.html", page("Choix d'un don", "", svg_scene(scene_a(), "Salle en pause derrière le choix du don") + modal(), ""))
write("accueil.dc.html", page("Accueil", "", svg_scene(scene_home(), "Château gothique sous une lune rouge") + home_html(), ""))

now = datetime.datetime.utcnow().strftime("%Y-%m-%dT%H:%M:%SZ")
boards = {}
order = ["Main.dc.html", "piste-b.dc.html", "piste-c.dc.html", "don.dc.html", "accueil.dc.html"]
titles = ["Piste A · Clair de lune", "Piste B · Cathédrale écarlate", "Piste C · Catacombes", "Choix d'un don (piste A)", "Accueil (piste A)"]
for i, (f, t) in enumerate(zip(order, titles)):
    x = i * 470 + (80 if i >= 3 else 0)
    boards[f] = {"x": x, "y": 0, "w": 390, "h": 844, "title": t}
canvas = {
    "v": 3, "createdOnFiles": {"v": 1, "at": now},
    "title": "Maquette jeu iPhone : roguelite gothique pixel art",
    "launch": {"view": "canvas"}, "pages": [], "boards": boards, "order": order,
    "notes": {
        "pistes": {"x": 0, "y": -260, "text": "Trois pistes en jeu", "kind": "title1", "maxW": 1330},
        "ecrans": {"x": 1490, "y": -260, "text": "Écrans de la piste A", "kind": "title1", "maxW": 860},
    },
    "designSystems": [],
}
with open(os.path.join(PROJ, "canvas.json"), "w", encoding="utf-8", newline="\n") as f:
    json.dump(canvas, f, ensure_ascii=False, indent=1)
print("ok", ROOT)
