"""The high street of Mitten Peak: six mountain shops, each with a hat of its own. Fronts face -Y at y = -3.

Loaded by street.py. The words on signs are added in Godot: see SHOPS in world/street/mountain_decor.gd.
"""
from street_kit import *
import street_shops as town
from street_shops import F, put, poster, blind_window, drain, lamp_arm, side_door, crate, sock, puff, cat_sitting, umbrella


def use(lent):
    globals().update({name: lent[name] for name in ("chimney", "window", "gable", "lantern")})
    import snow_town
    globals().update({name: getattr(snow_town, name) for name in ("blanket", "roof_snow", "icicles", "heap", "skis")})


# --- mountain carpentry ---

def logs(w, h, mat="WoodPale", alt="WoodLog", d=6.0):
    """Walls of round logs that cross at the corners, on a stone foot. Some logs have seen a bear."""
    out, n = [block((0, 0, h / 2), (w - 0.16, d - 0.16, h), mat, 0), block((0, 0, 0.22), (w + 0.16, d + 0.16, 0.44), "Stone", 0.05)], round((h - 0.4) / 0.3)
    for i in range(n):
        z, m = 0.56 + i * 0.3, alt if rng.random() < 0.22 else mat
        for s in (-1, 1):
            if s > 0 or z > 3.4:
                out.append(tube([(-w / 2 - 0.28, s * d / 2, z), (0, s * d / 2, z + rng.uniform(-0.015, 0.015)), (w / 2 + 0.28, s * d / 2, z)], [0.16] * 3, M(m), 9))
            out.append(tube([(s * w / 2, -d / 2 - (0.28 if z > 3.4 else 0), z + 0.04), (s * w / 2, 0, z + 0.04 + rng.uniform(-0.015, 0.015)), (s * w / 2, d / 2 + 0.28, z + 0.04)], [0.16] * 3, M(m), 9))
    return out


def planks(w, h, mats, d=6.0):
    """Upright painted boards on the sides and the back."""
    out = [block((0, 0, h / 2), (w - 0.06, d - 0.06, h), mats[0], 0), block((0, 0, 0.22), (w + 0.12, d + 0.12, 0.44), "Stone", 0.05), block((0, 0, h - 0.08), (w + 0.16, d + 0.16, 0.16), "Trim", 0.03)]
    for s in (-1, 1):
        for i in range(round(d / 0.36)):
            out.append(block((s * w / 2, -d / 2 + 0.18 + i * 0.36, h / 2 + 0.2), (0.07, 0.34, h - 0.5), rng.choice(mats), 0.014, (rng.uniform(-0.4, 0.4), 0, 0)))
        out += [block((s * (w / 2 + 0.02), e * d / 2, h / 2 + 0.2), (0.16, 0.16, h - 0.5), "Trim", 0.03) for e in (-1, 1)]
    for i in range(round(w / 0.36)):
        x = -w / 2 + 0.18 + i * 0.36
        out.append(block((x, d / 2, h / 2 + 0.2), (0.34, 0.07, h - 0.5), rng.choice(mats), 0.014))
        out.append(block((x, -d / 2, (h + 3.5) / 2), (0.34, 0.07, h - 3.5), rng.choice(mats), 0.014))
    return out


def cap(x, y, z, w, d, k=0.16):
    """Snow lying on something flat."""
    return blanket(lambda u, v: (x + (u - 0.5) * w, y + (v - 0.5) * d, z), max(3, round(w / 0.4)), max(3, round(d / 0.4)), k, 0.05)


def front(w, paint_, awning, door_mat, goods):
    """The shopfront of the other town, with winter on top."""
    out = town.front(w, paint_, awning, door_mat, goods) + [cap(0, F - 0.32, 3.58, w + 0.4, 0.7, 0.13)] + icicles(-w / 2, w / 2, F - 0.66, 3.5, 22, 0.36)
    for s in (-1, 1):
        out += [cap(s * (w / 4 + 0.35), F - 0.78, 2.93, w / 2 - 1.1, 0.5, 0.1)] + heap((s * (w / 2 + 0.1), F - 0.3, 0), 0.6, 2)
    return out


def firewood(rows=5, wide=9):
    """Split logs under a little board, against a wall."""
    out = []
    for j in range(rows):
        for i in range(wide - j % 2):
            x, z = (i - (wide - 1) / 2 + 0.5 * (j % 2)) * 0.21, 0.12 + j * 0.185
            out += [tube([(x, -0.5, z), (x, -0.03, z)], [0.1, 0.1], M("Bark"), 8), plate((x, -0.505, z), arc(0.082, 0, 320, 8), 0.02, "WoodPale")]
    top = 0.12 + rows * 0.185 + 0.06
    return out + [block((0, -0.3, top), (wide * 0.22 + 0.2, 0.75, 0.05), "Wood", 0.012, (6, 0, 0)), cap(0, -0.32, top + 0.03, wide * 0.22 + 0.1, 0.65, 0.13)] + [block((s * wide * 0.113, -0.3, top / 2), (0.06, 0.5, top), "Wood", 0.012) for s in (-1, 1)]


def shovel():
    return [tube([(0, -0.38, 0.35), (0, -0.05, 1.5)], [0.02, 0.02], M("WoodPale"), 6), tube([(-0.09, -0.04, 1.52), (0.09, -0.04, 1.52)], [0.022, 0.022], M("RedPaint"), 6), block((0, -0.44, 0.2), (0.36, 0.05, 0.42), "SkiBlue", 0.03, (-15, 0, 0))]


def billboard(w, h):
    """An empty painted board; Godot writes on it."""
    out = [block((0, -0.08, 0), (w, 0.07, h), "Ghost Paint", 0.03), cap(0, -0.1, h / 2 + 0.03, w + 0.1, 0.2, 0.1)]
    out += [block((0, -0.1, s * h / 2), (w + 0.12, 0.1, 0.09), "TrimRed", 0.02) for s in (-1, 1)] + [block((s * w / 2, -0.1, 0), (0.09, 0.1, h + 0.05), "TrimRed", 0.02) for s in (-1, 1)]
    return out


def flake(k, mat="TrimWhite"):
    """A snow star cut out of wood."""
    out = []
    for i in range(3):
        out.append(block((0, -0.02, 0), (k * 2, 0.05, k * 0.13), mat, 0.01, (0, 60 * i, 0)))
    for i in range(6):
        a = math.radians(60 * i)
        for s in (-1, 1):
            b = a + s * 0.24
            out.append(block((math.cos(b) * k * 0.72, -0.02, -math.sin(b) * k * 0.72), (k * 0.4, 0.05, k * 0.1), mat, 0.01, (0, 60 * i + s * 42, 0)))
    return out


def upstairs(xs, z, w, h, shutters, curtain, dark=(), F=F):
    out = []
    for i, x in enumerate(xs):
        out += window(x, F - 0.02, z, w, h, shutters, lit=i not in dark, box=False, curtain=curtain) + [cap(x, F - 0.2, z - h / 2 - 0.1, w + 0.2, 0.3, 0.1)]
    return out


def knitted(at, r, tall, mats, rib=30, rows=16, squash=1.0):
    """A woolly dome in cable stitch: fat ribs that twist, in colored bands."""
    across = rib * 4
    verts, faces, names = [], [], []
    for j in range(rows * 2 + 1):
        t = j / (rows * 2)
        a = t * math.pi / 2
        for i in range(across):
            b = math.tau * i / across
            bump = 1 + 0.035 * abs(math.sin(b * rib / 2 + 0.9 * math.sin(j * 0.8))) * (1 - t * 0.6)
            verts.append((at[0] + math.cos(b) * math.cos(a) ** 0.8 * r * bump, at[1] + math.sin(b) * math.cos(a) ** 0.8 * r * squash * bump, at[2] + math.sin(a) * tall))
    for j in range(rows * 2):
        for i in range(across):
            k = (i + 1) % across
            faces.append((j * across + i, j * across + k, (j + 1) * across + k, (j + 1) * across + i))
            zig = (j + (abs((i // 2) % 8 - 4) if 8 <= j < 16 else 0)) // 4
            names.append(mats[zig % len(mats)])
    return [solid(verts, faces, names)]


def fluff(at, r, mat="Feather", count=420):
    """A pompom."""
    core = ball(at, r * 0.8, M(mat), detail=14)
    return [core] + leaves([core], count, r * 0.3, (mat, "TrimWhite"), 0.02)


# --- the six shops ---

def alp_socks():
    """Warm Socks (both feet): the roof wears a hat."""
    w, h = 6.6, 5.2

    def pairs(x, wide):
        out = [tube([(x - wide / 2, F - 0.28, 2.2), (x, F - 0.28, 2.1), (x + wide / 2, F - 0.28, 2.2)], [0.012] * 3, M("Rope"), 5)]
        for i, (a, b) in enumerate((("RedPaint", "TrimWhite"), ("SkiBlue", "Mustard"))):
            out += [part for k in (-0.13, 0.17) for part in put(sock(0.62, a, b), x + (i - 0.5) * wide * 0.46 + k, F - 0.28 + k * 0.2, 2.13, 0, 4 * k)]
        for i, mat in enumerate(("Teal", "RedPaint", "Mustard", "Violet")):  # wool
            out += [ball((x + (i - 1.5) * 0.3, F - 0.24, 0.76), 0.14, M(mat), detail=14)] + [ring((x + (i - 1.5) * 0.3, F - 0.24, 0.76), 0.135, 0.012, M(mat), (t, 20 * i, 0)) for t in (20, 60, 100)]
        return out
    out = logs(w, h) + front(w, "TrimRed", "TrimRed", "DoorTeal", (pairs, pairs)) + upstairs((-1.9, 0, 1.9), 4.35, 0.95, 0.95, "TrimRed", "CurtainRed", (2,), F - 0.15)
    # the hat, its brim turned up, a pompom, and the chimney sticking through
    out += [block((0, 0, h + 0.06), (w + 0.5, 6.5, 0.16), "Wood", 0.03)]
    n, brim, faces = 132, [], []
    for j, (r, z) in enumerate(((0.98, 0.1), (1.05, 0.14), (1.08, 0.5), (1.05, 0.9), (0.95, 0.95))):
        for i in range(n):
            a = math.tau * i / n
            k = r * (1 + 0.022 * abs(math.sin(a * n / 8)))
            c, s = math.cos(a), math.sin(a)
            brim.append((math.copysign(abs(c) ** 0.72, c) * 3.55 * k, math.copysign(abs(s) ** 0.72, s) * 3.35 * k, h + z))
    faces = [(j * n + i, j * n + (i + 1) % n, (j + 1) * n + (i + 1) % n, (j + 1) * n + i) for j in range(4) for i in range(n)]
    out += [solid(brim, faces, "ClothWhite")] + knitted((0, 0, h + 0.8), 3.3, 3.1, ("ClothRed", "ClothRed", "ClothWhite", "ClothGreen"), 32, 14, 0.95) + fluff((0.35, 0, h + 4.2), 0.85)
    out += chimney(2.0, 1.2, h + 2.4, 1.7) + [ring((2.0, 1.2, h + 2.75), 0.52, 0.12, M("ClothGreen")), tube([(2.35, 0.8, h + 2.75), (2.5, 0.6, h + 2.2)], [0.12, 0.1], M("ClothGreen"), 10)]
    # needles through the brim, still knitting the shop next door
    for a, b in (((-3.6, F - 0.75, h + 0.3), (-1.2, F - 0.55, h + 1.9)), ((-1.3, F - 0.7, h + 0.35), (-3.4, F - 0.6, h + 1.9))):
        out += [tube([a, b], [0.02, 0.06], M("Gold"), 8), ball(b, 0.13, M("Mustard"), detail=12)]
    for s, x in ((1, w / 2 + 0.14), (-1, -w / 2 - 0.14)):
        out += put(billboard(3.2, 1.5), x, 0.3, 3.95, s) + put(side_door("DoorMustard"), x - s * 0.06, 1.7, 0, s) + put(lamp_arm(), x, 1.7, 2.75, s) + put(firewood(5, 9), x, -1.0, 0, s) + put(drain(h, "Copper"), x, -2.65, 0, s)
        out += put(shovel(), x, 0.45, 0, s, 6) + put(poster(0.45, 0.6, "PaperBlue"), x, 0.75, 1.75, s, 5) + put(sock(0.8, "SkiBlue", "Mustard"), x + s * 0.06, -0.3, 2.7, s, 5) + put(sock(0.8, "SkiBlue", "Mustard"), x + s * 0.06, -0.75, 2.72, s, -4)
    return out


def alp_mitten():
    """The Soggy Mitten: a tavern in a barrel, and the mitten that lost its other half."""
    w, h = 6.8, 4.4

    def mugs(x, wide):
        out = [block((x, F - 0.2, 1.42), (wide, 0.32, 0.05), "Wood", 0.01)]
        for z in (0.63, 1.45):
            for i in range(4):
                mx = x + (i - 1.5) * wide * 0.24
                mat = ("Zinc", "RedPaint", "SkiBlue", "Mustard")[(i + (z > 1)) % 4]
                out += [drum((mx, F - 0.24, z), 0.12, 0.27, mat, sides=14), ball((mx, F - 0.24, z + 0.28), (0.13, 0.13, 0.07), M("Feather"), detail=10), ring((mx + 0.14, F - 0.26, z + 0.14), 0.075, 0.018, M(mat), (90, 0, 0))]
        return out
    out = planks(w, h, ("WoodPale", "WoodLog", "WoodPale")) + front(w, "TrimGreen", "TrimGreen", "DoorRed", (mugs, mugs))
    # half a barrel lies on top: the staves are the roof
    n = 30
    for i in range(n + 1):
        a = math.pi * i / n
        r = 3.35
        line = [(math.cos(a) * r * k, y, h - 0.1 + math.sin(a) * r * 0.86 * k) for y, k in ((-3.25, 0.9), (-1.6, 1.0), (0, 1.04), (1.6, 1.0), (3.25, 0.9))]
        out.append(tube(line, [0.2] * 5, M("WoodLog" if i % 4 else "Wood"), 8))
    for y, k in ((-2.9, 0.965), (-1.3, 1.075), (1.3, 1.075), (2.9, 0.965)):
        out.append(tube([(math.cos(math.pi * i / 24) * 3.42 * k, y, h - 0.1 + math.sin(math.pi * i / 24) * 2.95 * k) for i in range(25)], [0.09] * 25, M("Iron"), 7))
    for s in (-1, 1):  # barrel heads
        for i in range(15):
            x = -2.8 + i * 0.4
            tall = 2.55 * math.sqrt(max(0.02, 1 - (x / 3.02) ** 2))
            out.append(block((x, s * 2.95, h + tall / 2 - 0.05), (0.385, 0.1, tall), rng.choice(("WoodPale", "WoodPale", "WoodLog")), 0.02))
    snow = lambda u, v: (math.cos(math.radians(38 + 104 * u)) * 3.62, -3.25 + 6.5 * v, h - 0.1 + math.sin(math.radians(38 + 104 * u)) * 3.12 * (1 - 0.12 * (2 * v - 1) ** 4 - 0.02))
    out.append(blanket(snow, 12, 18, 0.2, 0.07))
    out += [ring((0, F - 0.05, h + 1.35), 0.62, 0.1, M("Gold"), (90, 0, 0)), plate((0, F - 0.02, h + 1.35), arc(0.6, 0, 345, 23), 0.05, "WindowGlow")] + [block((0, F - 0.1, h + 1.35), a, "Trim", 0.01) for a in ((1.15, 0.05, 0.05), (0.05, 0.05, 1.15))]
    # the tap, with a bucket under it
    out += [tube([(1.7, F - 0.05, h + 0.55), (1.7, F - 0.55, h + 0.55), (1.7, F - 0.65, h + 0.3)], [0.09, 0.09, 0.07], M("Gold"), 10), block((1.7, F - 0.42, h + 0.76), (0.34, 0.07, 0.07), "Gold", 0.02), ball((1.7, F - 0.67, h + 0.08), (0.05, 0.05, 0.08), M("Ice"), detail=10)]
    # one enormous wet mitten, hung up to dry on the ridge
    z = h + 3.0
    line = [tube([(-1.9, -0.6, z - 0.4), (-1.9, -0.6, z + 3.0)], [0.08, 0.07], M("Wood"), 8), tube([(1.9, -0.6, z - 0.4), (1.9, -0.6, z + 3.0)], [0.08, 0.07], M("Wood"), 8), tube([(-1.9, -0.6, z + 2.9), (0, -0.6, z + 2.6), (1.9, -0.6, z + 2.9)], [0.025] * 3, M("Rope"), 6)]
    hand = [ball((0, -0.6, z + 1.0), (0.78, 0.36, 0.95)), ball((0, -0.6, z + 1.75), (0.62, 0.32, 0.5)), tube([(0.45, -0.62, z + 1.35), (0.95, -0.66, z + 1.15), (1.15, -0.68, z + 0.75)], [0.28, 0.27, 0.22])]
    line += [melt(hand, M("ClothRed"), 0.045, 3, 0.5), melt([ball((0, -0.6, z + 2.2), (0.66, 0.38, 0.28))], M("ClothWhite"), 0.05, 2, 1)] + [ring((0, -0.6, z + 2.06 + 0.13 * i), 0.6, 0.075, M("ClothWhite")) for i in range(3)]
    line += [part for s in (-1, 1) for part in put([block((0, 0, 0), (0.1, 0.12, 0.42), "WoodPale", 0.03)], s * 0.45, -0.6, z + 2.62)] + put(flake(0.42), 0, -1.0, z + 1.05)
    line += [ball((x, -0.6, z + dz), (0.05, 0.05, 0.13), M("Ice"), detail=8) for x, dz in ((-0.3, 0.0), (0.1, -0.12), (0.35, 0.03), (1.15, 0.4))]
    turn = Matrix.Translation((0, -0.6, 0)) @ Matrix.Rotation(math.radians(-40), 4, "Z") @ Matrix.Translation((0, 0.6, 0)) # seen from town and from the street
    for thing in line:
        thing.matrix_world = turn @ thing.matrix_world
    out += line
    out += chimney(-2.0, 1.5, h + 1.6, 2.1, "Stone")
    for s, x in ((-1, -w / 2 - 0.02), (1, w / 2 + 0.02)):
        out += put(billboard(3.0, 1.35), x, 0.4, 3.35, s) + put(side_door("TrimGreen"), x, 2.0, 0, s) + put(drain(h - 0.2, "Copper"), x, -2.75, 0, s) + put(blind_window(0.9, 0.9, "Wood", "Trim"), x, -0.05, 1.85, s)
        for y, zz, k in ((-1.1, 0.42, 1), (-1.95, 0.42, 1), (-1.52, 1.12, 1)):  # casks
            ends = [tube([(x + s * 0.1, y, zz), (x + s * 0.5, y, zz), (x + s * 0.9, y, zz)], [0.34, 0.42, 0.34], M("Wood"), 14)]
            out += ends + [ring((x + s * a, y, zz), 0.385, 0.03, M("Iron"), (0, 90, 0)) for a in (0.26, 0.74)] + [tube([(x + s * 0.88, y, zz), (x + s * 1.02, y, zz)], [0.035, 0.03], M("Gold"), 7)]
        out += put(cat_sitting("Ginger"), x + s * 0.5, -1.52, 1.52, s) + put(poster(0.45, 0.62, "PaperPink"), x, 1.05, 1.8, s, -5) + put(lamp_arm(), x, 2.0, 2.75, s)
    return out


def ski(long, mat, bend=0.0, tip=0.55):
    """Stands up along Z from its tail. The bend is not covered by the guarantee."""
    n, verts, faces = 18, [], []
    for i in range(n + 1):
        t = i / n
        wide = long * 0.042 * (1 - 0.25 * math.sin(t * math.pi)) * (1 if t < 0.93 else 1 - (t - 0.93) * 9)
        y = -0.35 * tip * max(0, t - 0.82) ** 1.4 * long * 1.6 + bend * math.sin(t * math.pi * 2) * long * 0.06
        x = bend * max(0, t - 0.5) ** 2 * long * 0.9
        for sx, sy in ((-1, 0), (1, 0), (1, 0.012), (-1, 0.012)):
            verts.append((x + sx * wide, y + sy * long, t * long))
    for i in range(n):
        for k in range(4):
            faces.append((i * 4 + k, i * 4 + (k + 1) % 4, i * 4 + 4 + (k + 1) % 4, i * 4 + 4 + k))
    return [solid(verts, faces + [(3, 2, 1, 0), tuple(n * 4 + k for k in range(4))], mat, smooth=False, outward=True), block((bend * 0.01, -0.05 * long * 0.3, long * 0.46), (long * 0.07, long * 0.03, long * 0.1), "Iron", 0.01)]


def alp_skis():
    """Skis, Slightly Bent: a roof steep enough to test them on."""
    w, h = 6.6, 3.7

    def rack(x, wide):
        out = [block((x, F - 0.16, 1.9), (wide, 0.06, 0.07), "Wood", 0.012)]
        for i, mat in enumerate(("RedPaint", "SkiBlue", "Mustard", "Teal", "Violet")):
            out += put(ski(1.55, mat, (-1) ** i * (0.35 + 0.1 * i)), x + (i - 2) * wide * 0.19, F - 0.25, 0.64)
        return out
    out = logs(w, h, "WoodLog", "WoodPale") + front(w, "SkiBlue", "TrimBlue", "DoorMustard", (rack, rack))
    # the roof: an arrow that almost reaches the ground
    top, foot, half = h + 5.3, 2.2, 4.25
    for s in (-1, 1):
        side = lambda u, v, s=s: (s * half * (1 - u), -3.7 + 7.4 * v, foot + (top - foot) * u - 0.35 * math.sin(u * math.pi))
        verts, faces, names, rows, cols = [], [], [], 17, 20
        for j in range(rows):
            for i in range(cols):
                u, v, k = j / rows, i / cols, 1.15 / rows
                a, b, c, d = side(u, v + 0.002), side(u, v + 1 / cols - 0.002), side(u + k, v + 1 / cols - 0.002), side(u + k, v + 0.002)
                lift, m = 0.09 + rng.uniform(0, 0.02), len(verts)
                verts += [(a[0] + s * lift, a[1], a[2] + 0.05), (b[0] + s * lift, b[1], b[2] + 0.05), (c[0] + s * 0.05, c[1], c[2]), (d[0] + s * 0.05, d[1], d[2]), a, b]
                q = [(m, m + 1, m + 2, m + 3), (m + 4, m + 5, m + 1, m)]
                faces += q + [f[::-1] for f in q]
                names += [("ClayRoofBrown", "ClayRoofBrown2")[rng.random() < 0.35]] * 4
        out.append(solid(verts, faces, names, smooth=False))
        drift = lambda u, v, s=s: (lambda p: (p[0] + s * 0.1, p[1], p[2] + 0.05))(side(0.28 + 0.05 * math.sin(v * 11 + s) + (0.73 - 0.05 * math.sin(v * 11 + s)) * u, v))
        out.append(blanket(drift, 12, 20, 0.16, 0.05))
        for y in (-3.62, 3.62):
            out.append(tube([side(u, (y + 3.7) / 7.4) for u in (0, 0.25, 0.5, 0.75, 1.01)], [0.13] * 5, M("Trim"), 7))
    for y in (F + 0.02, 3.0):  # gable boards
        for i in range(19):
            x = -3.24 + i * 0.36
            peak = foot + (top - foot) * (1 - abs(x) / half) - 0.55
            if peak > h:
                out.append(block((x, y, (h - 0.2 + peak) / 2), (0.345, 0.1, peak - h + 0.2), rng.choice(("WoodPale", "WoodPale", "WoodLog")), 0.018))
    out += upstairs((-0.95, 0.95), h + 1.35, 0.85, 1.1, "SkiBlue", "CurtainBlue", (1,)) + window(0, F - 0.02, h + 3.0, 0.6, 0.6, None, lit=True, box=False, curtain=None)
    for s in (-1, 1):  # the biggest pair they have, crossed over the ridge
        big = ski(5.2, "RedPaint" if s < 0 else "Mustard", 0.75)
        out += put(big, s * -1.5, F - 0.55, h + 0.7, 0, s * 34)
    # tracks over the snow, and the customer who made them
    for dx in (-0.16, 0.16):
        line = [(half * (1 - u) + 0.3, -0.9 + dx + 0.5 * math.sin(u * 7), foot + (top - foot) * u - 0.35 * math.sin(u * math.pi) + 0.17) for u in (0.36, 0.5, 0.64, 0.78, 0.92, 1.0)]
        out.append(tube(line, [0.06] * 6, M("Ice"), 6))
    lx, lz = 1.5, foot + (top - foot) * (1 - 1.5 / half) - 0.1
    out += heap((lx + 0.1, -0.9, lz + 0.1), 0.75, 2)
    for s, a in ((-1, 14), (1, -20)):
        out += put([tube([(0, 0, 0), (0, 0, 0.5), (0, 0.05, 0.95)], [0.13, 0.12, 0.1], M("ClothBlue"), 10), block((0, -0.06, 1.05), (0.2, 0.42, 0.2), "TrimRed", 0.05)] + [block((0, -0.05, 1.17), (0.11, 1.6, 0.03), "Mustard", 0.01)], lx + s * 0.2, -0.9, lz + 0.15, 0, a)
    for s, x in ((1, w / 2 + 0.16), (-1, -w / 2 - 0.16)):
        out += put(side_door("DoorBlue"), x - s * 0.06, 1.9, 0, s) + put(firewood(4, 8), x, -1.7, 0, s) + put(shovel(), x, 0.9, 0, s, -5)
        for i, mat in enumerate(("Teal", "RedPaint", "Violet")):
            out += put(ski(1.85, mat, 0.5 - i * 0.45), x + s * 0.12, 0.45 - i * 0.24, 0.05, s, -4 + 4 * i)
    return out


def alp_fondue():
    """Fondue & Fond Farewells: a wedge of cheese with a pot on the boil."""
    w, h = 6.8, 4.3

    def cheeses(x, wide):
        out = [block((x, F - 0.2, 1.42), (wide, 0.32, 0.05), "Wood", 0.01)]
        for i, (mat, k) in enumerate((("Mustard", 0.24), ("RedPaint", 0.2), ("CrustPale", 0.22))):
            cx = x + (i - 1) * wide * 0.31
            out += [drum((cx, F - 0.24, 0.62), k, 0.2, mat, sides=22), drum((cx, F - 0.24, 1.45), k * 0.8, 0.16, ("CrustPale", "Mustard", "RedPaint")[i], sides=22)]
            if i < 2:
                out += [plate((cx, F - 0.2, 0.84), [(-0.2, 0), (0.2, 0), (0.2, 0.2), (-0.2, 0.08)], 0.16, "Plastic Yellow")] + [ball((cx + a, F - 0.285, 0.84 + b), (0.03, 0.012, 0.03), M("Crust"), detail=8) for a, b in ((-0.08, 0.05), (0.07, 0.09), (0.13, 0.03))]
        return out + [lathe((x + wide * 0.1, F - 0.22, 1.62), [(0.1, 0), (0.17, 0.08), (0.19, 0.2), (0.17, 0.2), (0.14, 0.06)], "RedPaint", 16)]
    out = planks(w, h, ("CrustPale", "CrustPale", "Mustard")) + front(w, "Mustard", "Mustard", "DoorRed", (cheeses, cheeses))
    # the wedge: rind behind, holes everywhere
    outline = [(-3.0, h - 0.1), (3.0, h - 0.1), (3.0, h + 3.5), (-3.0, h + 0.65)]  # y, z
    verts = [(sx * (w / 2 + 0.25), y * 1.1, z) for sx in (-1, 1) for y, z in outline]
    out += [solid(verts, [(0, 1, 2, 3), (7, 6, 5, 4), (0, 4, 5, 1), (3, 2, 6, 7), (0, 3, 7, 4)], "Plastic Yellow", smooth=False, outward=True), solid([(sx * (w / 2 + 0.32), y, z) for sx in (-1, 1) for y, z in ((3.2, h - 0.16), (3.5, h - 0.16), (3.5, h + 3.75), (3.2, h + 3.62))], [(0, 1, 2, 3), (7, 6, 5, 4), (1, 5, 6, 2), (2, 6, 7, 3), (0, 3, 7, 4), (0, 4, 5, 1)], "Crust", smooth=False, outward=True)]
    slope = 2.85 / 6.6
    for _ in range(17):  # holes on the top
        x, y, r = rng.uniform(-2.9, 2.9), rng.uniform(-2.9, 2.5), rng.uniform(0.16, 0.42)
        z = h + 0.65 + (y + 3.3) * slope
        out += [ball((x, y, z - 0.01), (r, r * 1.05, 0.035), M("Crust"), (math.degrees(math.atan(slope)), 0, 0), 18), ring((x, y, z + 0.005), r, 0.03, M("Mustard"), (math.degrees(math.atan(slope)), 0, 0))]
    for s in (-1, 1):  # and on both sides
        for _ in range(13):
            y = rng.uniform(-2.2, 2.9)
            z, r = h + rng.uniform(0.25, 0.42 + (y + 3.3) * slope), rng.uniform(0.12, 0.3)
            out += [ball((s * (w / 2 + 0.25), y, z), (0.03, r, r), M("Crust"), detail=16), ring((s * (w / 2 + 0.265), y, z), r, 0.028, M("Mustard"), (0, 90, 0))]
    # melted over the edge
    drip = []
    for i in range(30):
        x = -w / 2 - 0.15 + i * (w + 0.3) / 29
        k = rng.uniform(0.1, 0.75) if i % 3 == 0 else rng.uniform(0.02, 0.22)
        drip.append(tube([(x, F - 0.2, h + 0.62), (x, F - 0.38, h + 0.35), (x, F - 0.36, h + 0.05 - k)], [0.16, 0.15, 0.1], M("Plastic Yellow"), 9))
    out += drip
    out.append(blanket(lambda u, v: (-w / 2 - 0.1 + (w + 0.2) * v, 1.3 + 2.05 * u + 0.35 * math.sin(v * 9) * (1 - u), h + 0.67 + (4.6 + 2.05 * u + 0.35 * math.sin(v * 9) * (1 - u)) * slope), 6, 18, 0.16, 0.06))
    out += upstairs((-1.7, 1.7), h - 0.12, 0.8, 0.6, None, None)
    # the pot: chimney, landmark, and dinner
    z = h + 2.35
    out += [lathe((-0.9, 0.2, z), [(0.5, -0.4), (0.95, 0.0), (1.15, 0.5), (1.1, 0.95), (1.25, 1.05), (1.18, 1.15), (0.95, 1.1), (0.9, 0.9)], "RedPaint", 28), ball((-0.9, 0.2, z + 0.98), (1.02, 1.02, 0.14), M("Plastic Yellow"), detail=22), tube([(0.2, 0.2, z + 0.75), (0.9, 0.2, z + 0.9), (1.5, 0.2, z + 1.05)], [0.13, 0.12, 0.14], M("Wood"), 10)]
    out += [ball((-0.9 + math.cos(i * 2.1) * 0.55, 0.2 + math.sin(i * 2.1) * 0.5, z + 1.08), rng.uniform(0.1, 0.18), M("Plastic Yellow"), detail=10) for i in range(5)] + [tube([(-0.9 + math.cos(a) * 1.13, 0.2 + math.sin(a) * 1.13, z + 1.05), (-0.9 + math.cos(a) * 1.2, 0.2 + math.sin(a) * 1.2, z + 0.5)], [0.12, 0.07], M("Plastic Yellow"), 8) for a in (-2.4, -1.5, -0.7)]
    for a, lean, mat in ((-0.35, -24, "Gold"), (0.25, 17, "Zinc")):  # forks
        out += put([tube([(0, 0, 0), (0, 0, 2.4)], [0.035, 0.035], M(mat), 7), tube([(0, 0, 2.3), (0, 0, 2.95)], [0.08, 0.1], M("RedPaint" if mat == "Zinc" else "SkiBlue"), 9), block((0, 0, 0.25), (0.42, 0.4, 0.4), "Crust", 0.08)], -0.9 + a, 0.1, z + 0.85, 0, lean)
    for s, x in ((-1, -w / 2 - 0.04), (1, w / 2 + 0.04)):
        out += put(billboard(3.4, 1.35), x, 0.1, 3.3, s) + put(side_door("TrimRed"), x, 1.8, 0, s) + put(drain(h - 0.2, "Copper"), x, -2.75, 0, s) + put(lamp_arm(), x, 1.8, 2.75, s)
        out += put([drum((0, 0, 0), 0.5, 0.24, "Mustard", sides=26), drum((0.05, 0, 0.24), 0.46, 0.22, "RedPaint", sides=26), drum((-0.03, 0, 0.46), 0.4, 0.2, "CrustPale", sides=26)], x + s * 0.6, -0.4, 0, s) + put([ball((0, 0, 0.09), (0.09, 0.14, 0.08), M("Fur"), detail=10), ball((0, -0.13, 0.12), 0.065, M("Fur"), detail=10), tube([(0, 0.12, 0.05), (0.1, 0.25, 0.03), (0.02, 0.36, 0.06)], [0.012, 0.01, 0.005], M("Petal"), 5)] + [ball((e * 0.05, -0.12, 0.19), (0.04, 0.012, 0.04), M("Petal"), detail=8) for e in (-1, 1)] + [ball((e * 0.028, -0.185, 0.14), 0.011, M("Rubber"), detail=6) for e in (-1, 1)], x + s * 0.6, -0.4, 0.66, s)
        out += put(crate(0.6), x + s * 0.5, -1.7, 0, s) + put([drum((0, 0, 0), 0.24, 0.16, "Mustard", sides=20)], x + s * 0.5, -1.7, 0.6, s) + put(poster(0.5, 0.68, "PaperCream"), x, -1.35, 1.75, s, 5) + put(poster(0.42, 0.56, "PaperPink"), x, 0.85, 1.7, s, -6)
    return out


def alp_snow():
    """Snow (Used): blocks of the stuff, and the owner's whole world under glass."""
    w, h = 6.6, 4.7

    def balls_(x, wide):
        out = [block((x, F - 0.2, 1.42), (wide, 0.32, 0.05), "Ice", 0.01)]
        for z, r, count in ((0.63, 0.15, 5), (1.45, 0.11, 6)):
            out += [ball((x + (i - (count - 1) / 2) * wide / count * 0.95, F - 0.24, z + r * 0.9), r * rng.uniform(0.85, 1.1), M("Snow"), detail=12) for i in range(count)]
            out += [block((x + (i - (count - 1) / 2) * wide / count * 0.95, F - 0.4, z + 0.03), (0.13, 0.01, 0.09), "PaperCream", 0, (-15, 0, 0)) for i in range(count)]
        return out + [lathe((x + wide * 0.32, F - 0.27, 0.62), [(0.12, 0), (0.15, 0.24), (0.13, 0.24)], "SkiBlue", 14), ball((x + wide * 0.32, F - 0.27, 0.86), (0.14, 0.14, 0.09), M("Snow"), detail=10)]
    out = [block((0, 0, h / 2), (w - 0.2, 5.8, h), "Ice", 0)]
    for s in (-1, 1):  # walls of blocks
        for j in range(9):
            tall = h / 9
            for i in range(7):
                y = -2.6 + i * 0.87 + (0.43 if j % 2 else 0)
                if y < 3.0:
                    out.append(block((s * (w / 2 - 0.08), min(y, 2.62), (j + 0.5) * tall), (0.32, 0.83, tall - 0.035), rng.choice(("Snow", "Snow", "Ice")), 0.05, (rng.uniform(-1, 1), 0, rng.uniform(-1, 1))))
            for i in range(8):
                x = -w / 2 + 0.42 + i * 0.85 - (0.42 if j % 2 else 0)
                if abs(x) < w / 2 - 0.1:
                    out.append(block((x, 2.92, (j + 0.5) * tall), (0.81, 0.32, tall - 0.035), rng.choice(("Snow", "Snow", "Ice")), 0.05))
                    if j > 6:
                        out.append(block((x, -2.92, (j + 0.5) * tall), (0.81, 0.32, tall - 0.035), rng.choice(("Snow", "Snow", "Ice")), 0.05))
    out += front(w, "TrimBlue", "SkiBlue", "DoorRed", (balls_, balls_))
    out += [cap(0, 0, h, w + 0.5, 6.4, 0.34)] + [block((0, 0, h - 0.02), (w + 0.4, 6.3, 0.12), "Ice", 0.04)] + icicles(-w / 2, w / 2, F - 0.2, h - 0.05, 20, 0.6)
    for i in range(9):  # battlements against customers with receipts
        out.append(block((-w / 2 + 0.35 + i * (w - 0.7) / 8, F + 0.1, h + 0.45), (0.46, 0.42, 0.5), "Snow", 0.09, (0, rng.uniform(-3, 3), 0)))
    # the globe: a base with a brass plate, a dome of ice stars, and a very small shop
    z = h + 0.3
    out += [lathe((0, 0.7, z), [(1.95, 0), (2.0, 0.2), (1.75, 0.35), (1.7, 0.7), (1.85, 0.85), (1.8, 0.95), (0, 0.95)], "RedPaint", 36), block((0, -1.08, z + 0.5), (1.3, 0.1, 0.32), "Gold", 0.03)]
    cy, cz, r = 0.7, z + 2.35, 1.95
    out += [ball((0, cy, z + 1.0), (1.55, 1.55, 0.35), M("Snow"), detail=24)] + [tube([(math.cos(a) * r * math.cos(b), cy + math.sin(a) * r * math.cos(b), cz + r * math.sin(b)) for b in [math.radians(-46 + 136 * k / 12) for k in range(13)]], [0.03] * 13, M("Zinc"), 6) for a in [math.tau * i / 10 for i in range(10)]]
    out += [ring((0, cy, cz + r * math.sin(b)), r * math.cos(b), 0.028, M("Zinc")) for b in (-0.4, 0.15, 0.7)] + [ball((0, cy, cz + r + 0.05), 0.14, M("Gold"), detail=12)]
    out += [block((0.1, cy, z + 1.55), (1.1, 0.8, 0.75), "SkiBlue", 0.03), pane(-0.15, cy - 0.41, z + 1.55, 0.36, 0.34), block((0.4, cy - 0.41, z + 1.45), (0.24, 0.03, 0.5), "DoorRed", 0.01)] + [block((0.1 + s * 0.32, cy, z + 2.1), (0.85, 1.0, 0.07), "Snow", 0.02, (0, s * 40, 0)) for s in (-1, 1)]
    out += [drum((-0.95, cy - 0.2, z + 1.2), 0.05, 0.3, "Bark", sides=8), lathe((-0.95, cy - 0.2, z + 1.4), [(0.34, 0), (0.12, 0.45), (0.22, 0.42), (0, 0.95)], "PineSnow", 9)]
    out += [ball((math.cos(a) * math.cos(b) * k, cy + math.sin(a) * math.cos(b) * k, cz + 0.2 + math.sin(b) * k), 0.045, M("Snow"), detail=6) for a, b, k in [(rng.uniform(0, 6.3), rng.uniform(-0.1, 1.4), rng.uniform(1.1, 1.7)) for _ in range(46)]]
    for s, x in ((1, w / 2 + 0.08), (-1, -w / 2 - 0.08)):
        out += put(billboard(3.2, 1.35), x, -0.3, 3.45, s) + put(side_door("DoorBlue"), x, 1.75, 0, s) + put(lamp_arm(), x, 1.75, 2.75, s) + put(shovel(), x, 0.7, 0, s, -5)
        for i, mat in enumerate(("Zinc", "RedPaint", "SkiBlue")):  # buckets by year
            out += put([lathe((0, 0, 0), [(0.2, 0), (0.27, 0.42), (0.24, 0.42), (0.2, 0.1)], mat, 16), ball((0, 0, 0.42), (0.25, 0.25, 0.15), M("Snow"), detail=12), ring((0, -0.02, 0.5), 0.24, 0.012, M("Iron"), (70, 0, 0)), block((0, -0.27, 0.22), (0.24, 0.02, 0.14), "PaperCream", 0, (-9, 0, 0))], x + s * 0.4, -2.3 + i * 0.75, 0, s)
    return out


def alp_barber():
    """Grandma's Barber: a bun as big as the house, and she still needs the needles."""
    w, h = 6.8, 5.5

    def wigs(x, wide):
        out = []
        for i, (hair, skin) in enumerate((("Violet", "Skin"), ("Fur", "Skin"), ("Orange", "Skin"))):
            cx = x + (i - 1) * wide * 0.32
            out += [lathe((cx, F - 0.24, 0.62), [(0.12, 0), (0.05, 0.05), (0.05, 0.35)], "Gold", 12), ball((cx, F - 0.24, 1.12), (0.14, 0.13, 0.19), M(skin), detail=14), ball((cx, F - 0.19, 1.26), (0.2, 0.18, 0.17), M(hair), detail=14), ball((cx, F - 0.19, 1.47), 0.12, M(hair), detail=12)]
            out += [ring((cx + s * 0.055, F - 0.37, 1.13), 0.045, 0.01, M("Iron"), (90, 0, 0)) for s in (-1, 1)] + [ball((cx, F - 0.36, 1.02), (0.05, 0.02, 0.018), M("RedPaint"), detail=8)]
        return out
    out = planks(w, h, ("Pink", "Pink", "Lilac")) + front(w, "DoorPurple", "Pink", "DoorTeal", (wigs, wigs)) + upstairs((-2.1, 0, 2.1), 4.55, 0.95, 1.05, "Lilac", "CurtainPurple", (1,))
    # hair in rolls over the whole roof, then the bun
    out += [block((0, 0, h + 0.05), (w + 0.4, 6.4, 0.16), "Trim", 0.03)]
    grey = ("Zinc Hair", "Zinc Hair2")
    COLORS.setdefault("Zinc Hair", ((0.72, 0.73, 0.8), 0.7))
    COLORS.setdefault("Zinc Hair2", ((0.6, 0.61, 0.7), 0.7))
    for i in range(22):
        x = -w / 2 - 0.1 + i * (w + 0.2) / 21
        k = 1 - 0.12 * (2 * i / 21 - 1) ** 4
        out.append(tube([(x, 3.25, h + 0.1), (x * 0.96, 2.9, h + 0.75 * k), (x * 0.62, 1.4, h + 1.5 * k), (x * 0.45, 0, h + 1.75), (x * 0.62, -1.4, h + 1.5 * k), (x * 0.96, -2.9, h + 0.8 * k), (x, -3.35, h + 0.15)], [0.12, 0.24, 0.3, 0.3, 0.3, 0.24, 0.1], M(grey[i % 2]), 9))
    for s in (-1, 1):
        out += [tube([(s * (w / 2 + 0.05), -3.0 + j * 0.75, h + 0.15), (s * (w / 2 - 0.2), -2.85 + j * 0.72, h + 0.8), (s * 1.6, -1.5 + j * 0.4, h + 1.5)], [0.12, 0.26, 0.3], M(grey[j % 2]), 9) for j in range(9)]
    for k in range(5):  # the bun is one long strand
        z, r = h + 1.9 + k * 0.42, (1.5, 1.62, 1.45, 1.05, 0.5)[k]
        line = [(math.cos(a) * r, math.sin(a) * r, z + 0.42 * a / math.tau) for a in [math.tau * i / 26 for i in range(27)]]
        out.append(tube(line, [0.42] * 27, M(grey[k % 2]), 12))
    out.append(ball((0, 0, h + 2.7), (1.35, 1.35, 1.3), M(grey[0]), detail=20))
    for a, turn in ((-1, 52), (1, -47)):
        out += put([tube([(0, 0, -2.6), (0, 0, 2.6)], [0.03, 0.09], M("Gold"), 9), ball((0, 0, 2.65), 0.2, M("RedPaint"), detail=14)], 0, -0.9 + a * 0.25, h + 2.9, 0, turn)
    for i, (x, mat) in enumerate(((-2.7, "Pink"), (-1.65, "Teal"), (1.65, "Mustard"), (2.7, "Pink"))):  # curlers along the forehead
        out += [tube([(x - 0.42, -3.35, h + 0.62), (x + 0.42, -3.35, h + 0.62)], [0.27, 0.27], M(mat), 14)] + [ring((x + d, -3.35, h + 0.62), 0.28, 0.025, M("TrimWhite"), (0, 90, 0)) for d in (-0.35, 0, 0.35)] + [tube([(x - 0.5, -3.66, h + 0.62), (x + 0.5, -3.66, h + 0.62)], [0.02, 0.02], M("Iron"), 5)]
    out += [cap(0, 0, h + 4.05, 0.9, 0.9, 0.2)] + chimney(-2.3, 2.0, h + 0.6, 1.8)
    # a lipstick where the others have a pole
    x = w / 2 - 0.1
    out += [drum((x, F - 0.8, 3.7), 0.2, 0.55, "Gold", sides=20), drum((x, F - 0.8, 4.25), 0.165, 0.3, "Zinc", sides=20), lathe((x, F - 0.8, 4.5), [(0.14, 0), (0.14, 0.4), (0.11, 0.55), (0.0, 0.68)], "RedPaint", 18), block((x, F - 0.55, 3.95), (0.09, 0.5, 0.07), "Gold", 0.02)]
    for s, x in ((-1, -w / 2 - 0.04), (1, w / 2 + 0.04)):
        out += put(billboard(3.2, 1.35), x, -0.2, 4.1, s) + put(side_door("DoorPurple"), x, 1.8, 0, s) + put(drain(h - 0.2, "Copper"), x, -2.75, 0, s) + put(lamp_arm(), x, 1.8, 2.75, s)
        # two dryers, waiting for the bus
        for y in (-0.5, -1.7):
            out += put([block((0, 0, 0.5), (0.72, 0.66, 0.16), "RedPaint", 0.07), block((0, 0.27, 0.95), (0.7, 0.16, 0.85), "RedPaint", 0.07), lathe((0, 0, 0), [(0.3, 0), (0.07, 0.06), (0.07, 0.42)], "Zinc", 14), tube([(0, 0.4, 0.9), (0, 0.4, 1.7), (0, 0.15, 1.95)], [0.03] * 3, M("Zinc"), 7), lathe((0, -0.02, 1.48), [(0.31, 0), (0.33, 0.12), (0.28, 0.36), (0.12, 0.5), (0, 0.52)], "Teal", 20)] + [cap(0, 0, 0.6, 0.6, 0.5, 0.08)], x + s * 0.5, y, 0, s)
        out += put(poster(0.45, 0.62, "PaperBlue"), x, 0.7, 1.75, s, 5)
    return out


PIECES = {f.__name__: f for f in (alp_socks, alp_mitten, alp_skis, alp_fondue, alp_snow, alp_barber)}
