"""The high street of Snooze Circle: six shops that look like what they sell, with something to read and find on every side.

Loaded by street.py, which lends its walls, windows and roofs through use(). Fronts face -Y at y = -3.
The words on signs are added in Godot: see SHOPS in world/street/street_decor.gd.
"""
from street_kit import *

F = -3.0  # the front wall


def use(lent):
    globals().update({name: lent[name] for name in ("prism", "shingles", "gable", "window", "chimney", "shell", "lantern", "pot_plant", "balcony", "downpipe", "arc_roof") if name in lent})


# --- small things for a wall that faces -Y at y = 0; put() hangs them anywhere ---

def put(parts, x, y, z, side=0, tilt=0.0):
    """side 0 is on the front wall; 1 and -1 are the right and left walls, 2 the back."""
    obj = join(parts)
    pivot(obj, (0, 0, 0))
    obj.rotation_euler = (0, math.radians(tilt), math.radians(90 * side))
    obj.location = (x, y, z)
    select(obj)
    bpy.ops.object.transform_apply()
    return [obj]


def poster(w, h, paper="PaperCream", lines=3):
    """Paper with a curled corner, tape, a picture and a few lines nobody can read."""
    verts, n = [], 5
    for j in range(n):
        for i in range(n):
            u, v = i / (n - 1), j / (n - 1)
            verts.append(((u - 0.5) * w, -0.012 - 0.07 * w * max(0, u - 0.6) * max(0, 0.5 - v) * 6, (v - 0.5) * h))
    faces = [(j * n + i, j * n + i + 1, (j + 1) * n + i + 1, (j + 1) * n + i) for j in range(n - 1) for i in range(n - 1)]
    out = [solid(verts, faces, paper)]
    out += [block((s * w * 0.42, -0.02, h * 0.47), (w * 0.2, 0.006, h * 0.08), "Mustard", 0, (0, s * 35, 0)) for s in (-1, 1)]
    return out + [block((rng.uniform(-0.04, 0.04) * w, -0.017, h * (0.3 - 0.14 * i)), (w * rng.uniform(0.45, 0.75), 0.006, h * 0.045), "Shadowy", 0) for i in range(lines)]


def loose_bricks(w, h, count, mats=("BrickDark", "BrickPale", "Brick")):
    """Bricks that stick out, in small groups, so that the wall catches the light."""
    out = []
    while len(out) < count:
        cx, cz = rng.uniform(-0.47, 0.47) * w, rng.uniform(0.03, 0.97) * h
        for i in range(rng.randint(1, 5)):
            row = i // 2
            x, z = cx + (i % 2) * 0.26 + row * 0.13, round((cz + row * 0.115) / 0.115) * 0.115
            if abs(x) < w / 2 - 0.13 and z < h:
                out.append(block((x, -0.012 - rng.uniform(0, 0.025), z), (0.24, 0.06, 0.098), rng.choice(mats), 0.012, (rng.uniform(-2, 2), rng.uniform(-3, 3), rng.uniform(-3, 3))))
    return out


def ghost_sign(w, h, wall):
    """An advert painted on the bricks long ago; most of it is still there."""
    out = [block((0, -0.008, 0), (w, 0.02, h), "Ghost Paint", 0)]
    out += [block((0, -0.014, s * (h / 2 - 0.1)), (w - 0.16, 0.02, 0.05), "Ghost Ink", 0) for s in (-1, 1)] + [block((s * (w / 2 - 0.1), -0.014, 0), (0.05, 0.02, h - 0.16), "Ghost Ink", 0) for s in (-1, 1)]
    for _ in range(26):  # worn off, mostly at the edges
        side = rng.random() < 0.6
        x, z = (rng.choice((-1, 1)) * w * rng.uniform(0.42, 0.5), rng.uniform(-0.5, 0.5) * h) if side else (rng.uniform(-0.5, 0.5) * w, rng.choice((-1, 1)) * h * rng.uniform(0.42, 0.5))
        out.append(block((x, -0.016, round(z / 0.115) * 0.115), (0.24 * rng.choice((0.5, 1, 1)), 0.022, 0.1), wall, 0))
    return out


def blind_window(w, h, fill="BrickDark", trim="Stone"):
    """Bricked up, not very well."""
    out = [block((0, -0.03, h / 2 + 0.1), (w + 0.3, 0.12, 0.2), trim, 0.03), block((0, -0.08, -h / 2 - 0.06), (w + 0.3, 0.24, 0.12), trim, 0.03), block((0, -0.005, 0), (w, 0.02, h), "Soil", 0)]
    rows = round(h / 0.13)
    for j in range(rows):
        for i in range(round(w / 0.27) + 1):
            x = -w / 2 + (i + (0.5 if j % 2 else 0.0)) * 0.27
            if abs(x) < w / 2 - 0.08 and rng.random() > (0.25 if j > rows - 3 else 0.02):
                out.append(block((x, -0.02 - rng.uniform(0, 0.03), -h / 2 + (j + 0.5) * h / rows), (0.25, 0.07, h / rows - 0.02), rng.choice((fill, fill, "BrickPale")), 0.012, (0, rng.uniform(-4, 4), rng.uniform(-4, 4))))
    return out


def drain(h, mat="Iron", bend=True):
    """Comes down the wall with a leaky joint."""
    out = [tube([(0, -0.1, 0.35), (0.015, -0.1, h * 0.5), (0, -0.1, h - 0.4), (0, -0.02, h - 0.1)], [0.06] * 4, M(mat), 10), tube([(0, -0.1, 0.4), (0, -0.12, 0.18), (0.02, -0.34, 0.08)], [0.062, 0.062, 0.066], M(mat), 10), lathe((0, -0.12, h - 0.2), [(0.07, 0), (0.16, 0.16), (0.17, 0.3), (0.13, 0.3)], mat, 10)]
    for z in (0.7, h * 0.36, h * 0.66):
        out += [ring((0.005, -0.1, z), 0.066, 0.02, M(mat)), block((0, -0.03, z), (0.2, 0.05, 0.06), mat, 0.01)]
    return out + leaves([drum((0.02, -0.3, 0), 0.22, 0.08, "Leaf", 0.1, 8)], 30, 0.12)


def lamp_arm():
    """Bent arm with an enamel shade."""
    return [ball((0, -0.02, 0), (0.09, 0.04, 0.09), M("Iron"), detail=12), tube([(0, 0, 0), (0, -0.25, 0.28), (0, -0.55, 0.22), (0, -0.62, 0.05)], [0.022] * 4, M("Iron"), 8), lathe((0, -0.62, -0.16), [(0.24, 0), (0.22, 0.04), (0.08, 0.15), (0.05, 0.24)], "TrimGreen", 18), ball((0, -0.62, -0.14), 0.075, M("LampGlow"), detail=12)]


def side_door(color, glow=True):
    """Two worn steps, a stable door and a bell pull."""
    out = [block((0, -0.45, 0.1), (1.5, 0.9, 0.2), "Stone", 0.04), block((0.03, -0.28, 0.28), (1.25, 0.56, 0.18), "Stone", 0.04, (0, 1, 1)), block((0, -0.03, 1.42), (1.16, 0.12, 2.12), "Trim", 0.03)]
    out += [block((-0.375 + i * 0.25, -0.09, 1.38), (0.235, 0.05, 1.98), color, 0.012) for i in range(4)] + [block((0, -0.13, z), (0.96, 0.04, 0.11), color, 0.015) for z in (0.62, 1.32, 2.08)]
    out += [block((0, -0.14, 1.41), (0.98, 0.02, 0.025), "Rubber", 0), ball((0.38, -0.18, 1.16), 0.045, M("Gold"), detail=10), block((-0.4, -0.16, 2.08), (0.24, 0.02, 0.05), "Iron", 0.005), block((-0.4, -0.16, 0.62), (0.24, 0.02, 0.05), "Iron", 0.005)]
    if glow:
        out += [pane(0, -0.118, 1.84, 0.4, 0.3)] + [block((0, -0.13, 1.84), (0.03, 0.03, 0.32), color, 0)]
    return out + [tube([(0.72, -0.05, 2.1), (0.72, -0.08, 1.6)], [0.01, 0.01], M("Rope"), 5), ball((0.72, -0.08, 1.56), 0.035, M("RedPaint"), detail=8)]


def suitcase(w, d, h, mat, straps="Wood"):
    """Stands on z = 0. Labels from places it has never been."""
    out = [block((0, 0, h / 2), (w, d, h), mat, min(h, d) * 0.18)] + [block((s * w * 0.3, 0, h / 2), (w * 0.08, d + 0.02, h + 0.02), straps, 0.012) for s in (-1, 1)] + [tube([(-w * 0.12, -d / 2, h * 0.55), (-w * 0.09, -d / 2 - 0.07, h * 0.58), (w * 0.09, -d / 2 - 0.07, h * 0.58), (w * 0.12, -d / 2, h * 0.55)], [0.018] * 4, M(straps), 6)]
    out += [block((s * w * 0.18, -d / 2 - 0.012, h * 0.75), (0.05, 0.02, 0.07), "Gold", 0.006) for s in (-1, 1)]
    return out + [block((w * 0.4 * s, -d / 2 - 0.008, h * rng.uniform(0.3, 0.7)), (0.09, 0.01, 0.07), rng.choice(("PaperCream", "PaperPink", "PaperBlue")), 0, (0, rng.uniform(-30, 30), 0)) for s in (-1, 1)]


def umbrella(length, mat, is_open=False):
    """Hangs from its handle at z = 0, or stands open on z = 0."""
    if is_open:
        out, n = [tube([(0, 0, 0.12), (0, 0, length)], [0.014, 0.014], M("Iron"), 6)], 8
        verts, faces, names = [(0, 0, length)], [], []
        for i in range(n):
            a = math.tau * i / n
            verts += [(math.cos(a) * length * 0.36, math.sin(a) * length * 0.36, length * 0.88), (math.cos(a) * length * 0.62, math.sin(a) * length * 0.62, length * 0.62)]
        for i in range(n):
            a, b = 1 + 2 * i, 1 + 2 * ((i + 1) % n)
            quads = [(0, a, b), (a, a + 1, b + 1, b)]
            faces += quads + [q[::-1] for q in quads]
            names += [mat if i % 2 else "TrimWhite"] * 4
        return out + [solid(verts, faces, names, smooth=False), tube([(0, 0, 0.12), (0.03, 0, 0.0), (0.1, 0, 0.03), (0.1, 0, 0.1)], [0.022] * 4, M("Wood"), 8)]
    return [tube([(0.1, 0, -0.06), (0.09, 0, 0.02), (0.03, 0, 0.03), (0, 0, -0.08), (0, 0, -0.25)], [0.018] * 5, M("Wood"), 8), lathe((0, 0, -length), [(0.008, 0), (0.05, length * 0.3), (0.062, length * 0.62), (0.025, length - 0.22)], mat, 8), drum((0, 0, -length * 0.6), 0.062, 0.03, "Gold", sides=8)]


def crate(k=0.5, mat="Wood"):
    out = [block((0, 0, k / 2), (k * 0.92, k * 0.92, k * 0.9), "Soil", 0)]
    for s in (-1, 1):
        for i in range(4):
            out += [block((s * k * 0.48, 0, (i + 0.5) * k / 4), (0.03, k, k / 4 - 0.02), mat, 0.008), block((0, s * k * 0.48, (i + 0.5) * k / 4), (k, 0.03, k / 4 - 0.02), mat, 0.008)]
    return out + [block((a * k * 0.48, b * k * 0.5, k / 2), (0.07, 0.03, k), mat, 0.008) for a in (-1, 1) for b in (-1, 1)]


def cat_sitting(mat="Ginger", tail=True):
    """Upright and proud, facing -Y."""
    out = [melt([ball((0, 0.06, 0.13), (0.115, 0.15, 0.13)), ball((0, 0.0, 0.26), (0.085, 0.09, 0.13)), ball((0, -0.04, 0.42), (0.09, 0.08, 0.075)), tube([(-0.05, -0.05, 0.24), (-0.05, -0.08, 0.02)], [0.035, 0.03]), tube([(0.05, -0.05, 0.24), (0.05, -0.08, 0.02)], [0.035, 0.03])], M(mat), 0.014, 3, 0.4)]
    for s in (-1, 1):
        out += [solid([(s * 0.025, -0.05, 0.47), (s * 0.085, -0.04, 0.455), (s * 0.068, -0.05, 0.55), (s * 0.055, -0.01, 0.47)], [(0, 1, 2), (1, 3, 2), (3, 0, 2)], mat, smooth=False, outward=True), ball((s * 0.036, -0.112, 0.435), (0.017, 0.01, 0.02), M("EyeGlow"), detail=8), ball((s * 0.036, -0.121, 0.435), (0.005, 0.005, 0.016), M("Rubber"), detail=6)]
        out += [tube([(s * 0.03, -0.12, 0.4), (s * 0.13, -0.12, 0.41 + 0.02 * k)], [0.0025, 0.001], M("Feather"), 3) for k in (-1, 1)]
    out += [ball((0, -0.12, 0.405), (0.014, 0.01, 0.01), M("Petal"), detail=8), ball((0, -0.105, 0.385), (0.035, 0.025, 0.02), M("Feather"), detail=8)]
    return out + ([tube([(0.05, 0.18, 0.05), (0.16, 0.14, 0.02), (0.2, 0.0, -0.1), (0.17, -0.02, -0.26), (0.2, -0.03, -0.32)], [0.03, 0.03, 0.028, 0.024, 0.012], M(mat), 8)] if tail else [])


def pigeon(turn=0.0):
    out = [ball((0, 0, 0.1), (0.07, 0.12, 0.075), M("Fur"), (12, 0, 0), 12), ball((0, -0.09, 0.2), 0.045, M("SignBlue"), detail=10), tube([(0, -0.06, 0.13), (0, -0.09, 0.19)], [0.05, 0.038], M("Teal"), 8), ball((0, -0.14, 0.195), (0.01, 0.025, 0.01), M("Orange"), detail=6), block((0, 0.14, 0.09), (0.07, 0.12, 0.02), "FurDark", 0.008, (-12, 0, 0))]
    return put(out + [ball((s * 0.035, -0.115, 0.21), 0.009, M("Orange"), detail=6) for s in (-1, 1)], 0, 0, 0, turn / 90)


# --- the shopfront ---

def front(w, paint_, awning, door_mat, goods, door_x=0.0, stripes=True):
    """Two deep show windows with real things in them, a door in between, awnings, and a board for the name at z = 3.15."""
    out = [block((0, F - 0.2, 0.28), (w + 0.1, 0.55, 0.56), paint_, 0.04), block((0, F - 0.22, 3.15), (w + 0.12, 0.56, 0.64), paint_, 0.05), block((0, F - 0.3, 3.53), (w + 0.45, 0.8, 0.12), "Trim", 0.035), block((0, F - 0.27, 2.8), (w + 0.2, 0.7, 0.07), "Trim", 0.02)]
    out += [block((x, F - 0.22, 1.66), (0.32, 0.56, 2.3), paint_, 0.04) for x in (-w / 2 + 0.13, w / 2 - 0.13, door_x - 0.8, door_x + 0.8)]
    out += [block((x, F - 0.5, z), (0.2, 0.05, k), "Trim", 0.02) for x in (-w / 2 + 0.13, w / 2 - 0.13, door_x - 0.8, door_x + 0.8) for z, k in ((1.75, 1.5), (0.78, 0.22))]
    for s, things in zip((-1, 1), goods):
        a, b = sorted((s * (w / 2 - 0.3), door_x + s * 0.96))
        x, wide = (a + b) / 2, b - a
        out += [pane(x, F - 0.015, 1.7, wide, 2.24, kind=1), block((x, F - 0.22, 0.58), (wide, 0.5, 0.08), "Wood", 0.01), block((x, F - 0.48, 0.65), (wide, 0.1, 0.16), "Trim", 0.02), block((x, F - 0.48, 2.36), (wide, 0.05, 0.05), "Trim", 0.01)]
        out += [block((a + wide * i / 3, F - 0.48, 1.7), (0.045, 0.05, 2.1), "Trim", 0.01) for i in (1, 2)] + things(x, wide)
        out += [block((a + wide * (i + 0.5) / 5, F - 0.3, 0.33), (wide / 5 - 0.1, 0.42, 0.3), paint_, 0.05) for i in range(5)]
        n = max(6, round((wide + 0.3) / 0.27))
        for i in range(n):  # awning with a scalloped edge
            k = (wide + 0.34) / n
            ax, mat = x - (wide + 0.34) / 2 + (i + 0.5) * k, awning if i % 2 else "TrimWhite"
            low = [(ax + k / 2 * math.cos(math.radians(t)), F - 1.5, 2.28 - 0.13 * math.sin(math.radians(t))) for t in range(0, 181, 45)]
            verts = [(ax - k / 2, F - 0.5, 2.98), (ax + k / 2, F - 0.5, 2.98), (ax + k / 2, F - 1.05, 2.78), (ax - k / 2, F - 1.05, 2.78), (ax + k / 2, F - 1.48, 2.45), (ax - k / 2, F - 1.48, 2.45)] + low
            faces = [(0, 3, 2, 1), (3, 5, 4, 2), (5, 10, 9, 8, 7, 6, 4)]
            out.append(solid(verts, faces + [q[::-1] for q in faces], mat, smooth=False))
        out += [tube([(x + e * (wide / 2 + 0.12), F - 0.5, 2.3), (x + e * (wide / 2 + 0.12), F - 1.47, 2.44)], [0.018, 0.018], M("Iron"), 6) for e in (-1, 1)]
    x, y = door_x, F - 0.1
    out += [block((x, F - 0.32, 0.09), (1.5, 0.9, 0.18), "Stone", 0.03), block((x, y, 1.45), (1.24, 0.14, 2.6), "Trim", 0.02), block((x, y - 0.06, 1.35), (1.06, 0.1, 2.36), door_mat, 0.02), pane(x, y - 0.115, 1.78, 0.74, 1.2, kind=1), block((x, y - 0.12, 2.42), (0.86, 0.04, 0.08), door_mat, 0.015), block((x, y - 0.12, 1.14), (0.86, 0.04, 0.08), door_mat, 0.015)]
    out += [block((x + s * 0.4, y - 0.12, 1.78), (0.08, 0.04, 1.3), door_mat, 0.015) for s in (-1, 1)] + [block((x, y - 0.12, 0.72), (0.7, 0.04, 0.5), door_mat, 0.04), tube([(x + 0.43, y - 0.13, 1.1), (x + 0.44, y - 0.22, 1.16), (x + 0.44, y - 0.22, 1.42), (x + 0.43, y - 0.13, 1.48)], [0.02] * 4, M("Gold"), 8)]
    out += put([block((0, 0, 0), (0.42, 0.015, 0.2), "PaperCream", 0.01), tube([(-0.12, 0, 0.1), (0, -0.01, 0.24), (0.12, 0, 0.1)], [0.006] * 3, M("Rope"), 4)], x, y - 0.13, 1.6, 0, 6)
    return out


def upstairs(xs, z, w=1.0, h=1.25, shutters=None, curtain="CurtainCream", dark=()):
    out = []
    for i, x in enumerate(xs):
        out += window(x, F, z, w, h, shutters, lit=i not in dark, box=i % 2 == 0, curtain=curtain)
    return out


def body(w, h, wall, corner="Stone"):
    """Walls with corner stones and a foot."""
    out = [block((0, 0, h / 2), (w, 6.0, h), wall, 0.02), block((0, 0, 0.2), (w + 0.12, 6.12, 0.4), "Stone", 0.04), block((0, 0, h - 0.08), (w + 0.2, 6.2, 0.16), "Trim", 0.03)]
    for sx in (-1, 1):
        for sy in (-1, 1):
            for i in range(int((h - 0.6) / 0.42)):
                k = 0.46 if i % 2 else 0.28
                if sy > 0 or i > 6:  # the shopfront covers the lower front corners
                    out.append(block((sx * (w / 2 - k / 2 + 0.05), sy * (3.0 - (0.74 - k) / 2 + 0.05), 0.62 + i * 0.42), (k, 0.74 - k, 0.36), corner, 0.03))
    return out


def ridge_roof(w, h, rise, mats, over=0.35, bend=0.25):
    """Ridge along the street. It sags, and the lowest rows flick up."""
    out, rows, count = [], 9, round((w + 2 * over) / 0.5)
    out.append(solid([(s * w / 2, y, z) for s in (-1, 1) for y, z in ((-3.0, h), (3.0, h), (0, h + rise))], [(0, 2, 1), (3, 4, 5)], mats[2], smooth=False))
    for s in (-1, 1):
        for i in range(rows):
            t, u = i / rows, (i + 1.3) / rows
            y0, y1 = s * (3.0 + over) * (1 - t), s * (3.0 + over) * (1 - min(u, 1.02))
            z0, z1 = h - 0.1 + rise * t + bend * (1 - t) ** 3, h - 0.1 + rise * min(u, 1.02) + bend * (1 - min(u, 1)) ** 3
            wide = (w + 2 * over) / count
            for j in range(count + i % 2):
                x = -w / 2 - over + (j + (0.0 if i % 2 else 0.5)) * wide
                a, b = max(x - wide / 2, -w / 2 - over), min(x + wide / 2, w / 2 + over)
                sag = -0.2 * (1 - (2 * x / w) ** 2) * t
                lift = rng.uniform(0.05, 0.08)
                skew = rng.uniform(-0.015, 0.015) if rng.random() > 0.04 else 0.09
                verts = [(a + 0.012, y0, z0 + sag + skew), ((a + b) / 2, y0 + s * 0.05, z0 + sag - 0.02), (b - 0.012, y0, z0 + sag - skew), (b - 0.012, y1, z1 + sag), (a + 0.012, y1, z1 + sag)]
                verts = verts + [(p[0], p[1], p[2] + lift) for p in verts]
                faces = [(5, 6, 7, 8, 9), (0, 1, 6, 5), (1, 2, 7, 6), (2, 3, 8, 7), (4, 0, 5, 9)]
                out.append(solid(verts, faces if s < 0 else [f[::-1] for f in faces], mats[0] if rng.random() < 0.7 else mats[1], smooth=False))
        out.append(solid([(-w / 2 - over, s * (3 + over), h - 0.16 + bend), (w / 2 + over, s * (3 + over), h - 0.16 + bend), (w / 2 + over, s * 2.95, h - 0.24), (-w / 2 - over, s * 2.95, h - 0.24)], [(0, 1, 2, 3), (3, 2, 1, 0)], "Wood", smooth=False))
        out += [tube([(e * (w / 2 + over - 0.02), s * (3 + over) * (1 - t), h - 0.1 + rise * t + bend * (1 - t) ** 3) for t in (0, 0.2, 0.45, 0.75, 1)], [0.09] * 5, M("Trim"), 6) for e in (-1, 1)]
        out.append(tube([(-w / 2 - over, s * (3.1 + over), h - 0.08 + bend), (w / 2 + over, s * (3.1 + over), h - 0.12 + bend)], [0.08, 0.08], M("Iron"), 8))
    return out + [ball((-w / 2 - over + (w + 2 * over) * (i + 0.5) / 14, 0, h + rise - 0.2 * (1 - (2 * (i + 0.5) / 14 - 1) ** 2) + 0.02), (0.3, 0.15, 0.12), M(mats[i % 2]), detail=10) for i in range(14)]


# --- the six shops ---

def loaf(x, y, z, long=0.4, kind=0):
    """Fresh bread: round, long or a stick."""
    if kind == 1:
        return [tube([(x - long / 2, y, z + 0.05), (x, y, z + 0.075), (x + long / 2, y, z + 0.05)], [0.035, 0.055, 0.035], M("Crust"), 10)] + [block((x + (i - 1.5) * long * 0.2, y - 0.02, z + 0.12), (0.05, 0.05, 0.012), "CrustPale", 0.004, (0, 0, 30)) for i in range(4)]
    return [ball((x, y, z + 0.1), (long / 2, 0.13, 0.12), M("Crust"), detail=14)] + [ball((x + (i - 1) * long * 0.24, y - 0.02, z + 0.19), (0.025, 0.09, 0.03), M("CrustPale"), (0, 0, 20), 8) for i in range(3)]


def pretzel(at, k, mat="Crust"):
    points = [(0, 0, -0.32), (0.3, 0, 0.15), (0.42, 0, 0.42), (0.18, 0, 0.55), (0.0, 0.02, 0.28), (-0.2, 0.02, -0.02), (-0.3, 0.02, -0.28)]
    out = [tube([(at[0] + s * a * k, at[1] + s * b, at[2] + c * k) for a, b, c in points], [0.09 * k * t for t in (1.2, 1.1, 1, 1, 0.9, 0.75, 0.6)], M(mat), 12) for s in (-1, 1)]
    return out + [ball((at[0] + s * a * k, at[1] - 0.09 * k, at[2] + c * k), 0.022 * k, M("Feather"), detail=6) for s in (-1, 1) for a, c in ((0.15, -0.1), (0.38, 0.3), (0.3, 0.5), (0.08, 0.38))]


def shop_loaf():
    """The Daily Loaf: a slice of bread for a gable, and an oven for a chimney."""
    w, h = 6.6, 6.0

    def bread(x, wide):
        out = [block((x, F - 0.2, 1.4), (wide, 0.34, 0.04), "Wood", 0.01)]
        for z in (0.63, 1.42):
            out += [part for i in range(4) for part in loaf(x + (i - 1.5) * wide * 0.24, F - 0.24 + rng.uniform(-0.04, 0.04), z, rng.uniform(0.34, 0.46), i % 3 == 1)]
        return out + [lathe((x + wide * 0.3, F - 0.2, 0.62), [(0.1, 0), (0.15, 0.3), (0.13, 0.3)], "Rope", 12)] + [tube([(x + wide * 0.3 + a, F - 0.2, 0.68), (x + wide * 0.3 + a * 2.2, F - 0.22, 1.25)], [0.04, 0.035], M("Crust"), 8) for a in (-0.05, 0.03, 0.08)]
    out = body(w, h, "ClayCream") + front(w, "TrimGreen", "TrimRed", "DoorRed", (bread, bread)) + upstairs((-2.0, 0, 2.0), 4.75, 0.95, 1.2, "TrimGreen", "CurtainRed", (2,))
    # the slice: crust round a crumb of plaster
    slice_ = [(-3.0, 0), (3.0, 0), (3.02, 0.9), (3.3, 1.25), (3.36, 1.75), (3.1, 2.25), (2.5, 2.6), (1.4, 2.82), (0, 2.88), (-1.4, 2.82), (-2.5, 2.6), (-3.1, 2.25), (-3.36, 1.75), (-3.3, 1.25), (-3.02, 0.9)]
    out += [plate((0, F + 0.1, h), slice_, 0.5, "Crust"), plate((0, F - 0.13, h + 0.12), [(x * 0.92, z * 0.9) for x, z in slice_], 0.1, "ClayCream")]
    out += [ball((rng.uniform(-2.5, 2.5), F - 0.18, h + rng.uniform(0.4, 2.3)), (rng.uniform(0.05, 0.13), 0.02, rng.uniform(0.04, 0.09)), M("CrustPale"), detail=8) for _ in range(16)]
    out += [ring((0, F - 0.2, h + 1.35), 0.6, 0.09, M("Trim"), (90, 0, 0)), plate((0, F - 0.17, h + 1.35), arc(0.58, 0, 345, 23), 0.04, "WindowGlow")] + pretzel((0, F - 0.24, h + 1.24), 0.85)
    out += gable(w - 0.4, 5.6, 2.3, h, "ClayCream", "ClayRoofRed", y=0.2, over=0.3)
    # a bottle oven at the back corner
    out += [lathe((1.9, 1.2, h + 0.2), [(0.95, 0), (1.0, 0.7), (0.9, 1.4), (0.6, 2.1), (0.36, 2.7), (0.33, 3.3), (0.44, 3.36), (0.44, 3.55), (0.28, 3.55), (0.26, 3.2)], "Brick", 22)] + [ring((1.9, 1.2, h + z), r, 0.05, M("Iron")) for z, r in ((1.0, 1.0), (1.75, 0.86), (2.5, 0.52))]
    # the wall you see from town
    s, x = 1, w / 2
    out += put(side_door("DoorTeal"), x, 1.6, 0, s) + put(lamp_arm(), x, 1.6, 2.75, s) + put(ghost_sign(3.3, 1.9, "ClayCream"), x, -0.7, 4.75, s) + put(drain(h + 0.3), x, 2.75, 0, s)
    out += put(blind_window(0.9, 1.1), x, -0.9, 2.2, s) + put(poster(0.5, 0.7, "PaperPink"), x, -2.2, 1.75, s, 4) + put(poster(0.45, 0.6, "PaperBlue"), x, -2.75, 1.6, s, -5) + put(poster(0.4, 0.55), x, 0.35, 1.7, s, 3)
    for i, (y, k) in enumerate(((-0.4, 1.0), (-1.0, 0.92), (-0.72, 0.95))):  # sacks of flour, and a mouse's hat trick
        out.append(melt([ball((x + 0.45, y, 0.3 + (i == 2) * 0.48), (0.3 * k, 0.36 * k, 0.3 * k)), ball((x + 0.45, y, 0.6 + (i == 2) * 0.48), (0.1, 0.12, 0.09))], M("Cardboard"), 0.03, 4, 0.5))
        out.append(ring((x + 0.45, y, 0.56 + (i == 2) * 0.48), 0.09, 0.02, M("Rope")))
    out += put(crate(0.55), x + 0.5, -2.1, 0, s) + put([part for i in range(3) for part in loaf(0, (i - 1) * 0.14, 0.02 + (i == 1) * 0.1, 0.42)], x + 0.5, -2.1, 0.55, s) + put(cat_sitting("Feather"), x + 0.15, -0.9, 1.66, s)
    out += put(blind_window(0.8, 1.0, "Brick"), -x, 0.6, 4.6, -1) + put(loose_bricks(5.0, 5.0, 14), -x, 0, 0.4, -1)
    # a pretzel to hang over the pavement
    out += [tube([(-w / 2 + 0.2, F - 0.5, 4.0), (-w / 2 + 0.2, F - 1.35, 4.05)], [0.03, 0.03], M("Iron"), 8)] + put(pretzel((0, 0, 0), 0.75, "Gold"), -w / 2 + 0.2, F - 1.0, 3.55, 1)
    return out


def shop_lost():
    """Lost & Found: everything on the roof is somebody's."""
    w, h = 6.9, 6.3
    cases = ("RedPaint", "Teal", "Wood", "Mustard", "TrimBlue", "Cardboard", "DoorPurple")

    def finds(x, wide):
        out, at = [], x - wide / 2 + 0.3
        out += put(suitcase(0.55, 0.26, 0.38, "Teal"), at + 0.05, F - 0.24, 0.62) + put(suitcase(0.44, 0.24, 0.28, "RedPaint"), at + 0.02, F - 0.24, 1.0, 0) + put([ball((0, 0, 0.12), (0.12, 0.12, 0.14), M("Wood"), detail=12), ball((0, -0.04, 0.3), 0.1, M("Wood"), detail=12)] + [ball((s * 0.08, -0.02, 0.38), 0.04, M("Wood"), detail=8) for s in (-1, 1)], at, F - 0.24, 1.28)
        for i, mat in enumerate(("RedPaint", "TrimGreen", "Mustard")):
            out += put(umbrella(0.8, mat), x + 0.12 + i * 0.16, F - 0.3, 2.2, 0)
        out += [lathe((x + wide * 0.36, F - 0.25, 0.62), [(0.16, 0), (0.05, 0.1), (0.05, 0.42), (0.15, 0.55), (0.13, 0.8), (0, 0.84)], "CurtainCream", 14)]  # a lamp? a leg? both
        out += [ball((x + 0.02 + i * 0.13, F - 0.36, 0.68), (0.05, 0.11, 0.05), M(mat), detail=8) for i, mat in enumerate(("Iron", "RedPaint", "Iron", "Petal"))]  # single shoes
        return out + [tube([(x - wide / 2, F - 0.3, 2.24), (x + wide / 2, F - 0.3, 2.24)], [0.012, 0.012], M("Iron"), 5)]
    out = body(w, h, "BrickPink") + front(w, "TrimBlue", "TrimBlue", "DoorMustard", (finds, finds)) + upstairs((-2.2, 0.0, 2.2), 4.85, 1.0, 1.25, "TrimBlue", "CurtainBlue", (0,)) + ridge_roof(w, h, 2.1, ("ClayRoofBlue", "ClayRoofBlue2", "BrickPink"))
    # the tower of luggage, held together by hope
    z, x0 = h + 1.75, -1.5
    for i, (a, b, c, turn) in enumerate(((1.7, 0.95, 0.62, 4), (1.4, 0.85, 0.5, -9), (1.15, 0.8, 0.55, 12), (1.3, 0.7, 0.36, -5), (0.8, 0.6, 0.5, 16), (0.6, 0.45, 0.3, -12))):
        out += put(suitcase(a, b, c, cases[i]), x0 + 0.1 * math.sin(i * 1.7) + 0.03 * i * i, -0.7, z, turn / 90, 1.5 * math.sin(i * 2.1))
        z += c - 0.01
    out += put(umbrella(1.2, "TrimRed", True), x0 + 0.8, -0.7, z - 0.05, 0, 9) + [tube([(x0 - 1.0, -0.9, h + 1.3), (x0 - 0.75, -1.2, h + 2.9), (x0 + 0.5, -1.05, z - 0.25), (x0 + 1.2, -0.9, h + 2.8), (x0 + 1.15, -0.8, h + 1.4)], [0.022] * 5, M("Rope"), 6)]
    out += chimney(2.5, 0.7, h + 1.2, 1.9)
    # the wall beside the burglar shop
    s, x = -1, -w / 2
    out += put(loose_bricks(5.4, 5.6, 46), x, 0, 0.45, s) + put(ghost_sign(3.7, 2.15, "BrickPink"), x, 0.55, 4.5, s) + put(blind_window(1.0, 1.25), x, 1.5, 2.1, s) + put(drain(h + 0.15, "TrimBlue"), x, -2.55, 0, s) + put(lamp_arm(), x, -0.1, 3.2, s)
    out += put(side_door("TrimRed"), x, -0.1, 0, s)
    for y, z, kw, paper, turn in ((-1.05, 1.9, 0.52, "PaperCream", 5), (-1.62, 1.75, 0.46, "PaperPink", -6), (-1.15, 1.2, 0.42, "PaperBlue", -3), (-1.72, 1.12, 0.4, "PaperCream", 8), (-2.12, 1.55, 0.36, "PaperBlue", 3)):
        out += put(poster(kw, kw * 1.36, paper), x, y, z, s, turn)
    out += [tube([(x - 0.04, 0.95, 3.02), (x - 0.12, 1.5, 2.96), (x - 0.04, 2.15, 3.02)], [0.012] * 3, M("Rope"), 5)]
    out += put(umbrella(0.95, "TrimGreen"), x - 0.12, 2.5, 2.9, s) + put([ball((0, 0, 0), (0.09, 0.05, 0.12), M("ClothRed"), detail=10)] + [ball(((i - 1.5) * 0.04, 0, 0.13), (0.022, 0.03, 0.05), M("ClothRed"), detail=6) for i in range(4)] + [ball((0.1, 0, 0.03), (0.035, 0.03, 0.05), M("ClothRed"), detail=6)], x - 0.18, -2.55, 1.72, s, 8)  # one glove, on the pipe
    out += put(suitcase(0.85, 0.5, 0.6, "Mustard"), x - 0.45, 1.25, 0, s) + put(suitcase(0.7, 0.42, 0.42, "TrimGreen"), x - 0.45, 1.3, 0.6, s) + put(cat_sitting("Fur"), x - 0.42, 1.3, 1.02, s) + put(crate(0.6), x - 0.5, 2.15, 0, s)
    out += put([lathe((0, 0, 0), [(0.26, 0), (0.3, 0.35), (0.26, 0.7), (0.23, 0.7), (0.22, 0.1)], "Wood", 16), ring((0, 0, 0.14), 0.28, 0.02, M("Iron")), ring((0, 0, 0.56), 0.285, 0.02, M("Iron"))] + [part for i, mat in enumerate(("RedPaint", "TrimBlue", "Mustard")) for part in put(umbrella(0.95, mat), math.cos(i * 2.1) * 0.12, math.sin(i * 2.1) * 0.1, 1.2, i, 6 - i * 6)], x - 0.45, -2.15, 0, s)
    return out + put(loose_bricks(5.0, 5.2, 12), -x, 0, 0.4, 1)


def dial(k, hour, minute, rim="Gold", face="PaperCream"):
    """A clock face, `k` in radius. None of them agree."""
    out = [ring((0, -0.05, 0), k, k * 0.11, M(rim), (90, 0, 0)), plate((0, -0.03, 0), arc(k * 0.98, 0, 348, 29), 0.06, face)]
    out += [block((math.sin(math.tau * i / 12) * k * 0.8, -0.065, math.cos(math.tau * i / 12) * k * 0.8), (k * 0.05, 0.01, k * (0.18 if i % 3 == 0 else 0.1)), "Iron", 0, (0, 30 * i, 0)) for i in range(12)]
    for turn, long, thick in ((hour * 30 + minute / 2, 0.5, 0.09), (minute * 6, 0.74, 0.06)):
        a = math.radians(turn)
        out.append(block((math.sin(a) * k * long * 0.42, -0.075, math.cos(a) * k * long * 0.42), (k * thick, 0.015, k * long), "Iron", 0, (0, turn, 0)))
    return out + [ball((0, -0.08, 0), k * 0.08, M(rim), detail=8)]


def shop_clocks():
    """Slow Clocks: a thin tower that leans on its own time."""
    w, h = 6.4, 6.4

    def ticking(x, wide):
        out = put(dial(0.28, 3, 40, "TrimRed"), x - wide * 0.28, F - 0.2, 1.72) + put(dial(0.2, 9, 5, "Gold"), x + 0.1, F - 0.2, 2.02) + put(dial(0.24, 7, 20, "Teal"), x + wide * 0.32, F - 0.2, 1.72)
        for i, k in enumerate((0.9, 0.7)):  # mantel clocks and a cuckoo
            cx = x - wide * 0.2 + i * wide * 0.42
            out += [plate((cx, F - 0.24, 0.62), [(-0.2, 0), (0.2, 0), (0.17, 0.12), (0.17, 0.42 * k), (0, 0.62 * k), (-0.17, 0.42 * k), (-0.17, 0.12)], 0.2, "Wood")] + put(dial(0.12, 2 + i * 5, 50, "Gold"), cx, F - 0.35, 0.62 + 0.3 * k)
        return out
    out = body(w, h, "Mint") + front(w, "TrimBrown", "DoorMustard", "DoorTeal", (ticking, ticking)) + upstairs((-1.95, 1.95), 4.9, 1.0, 1.3, "TrimBrown", "CurtainGreen", (1,)) + ridge_roof(w, h, 1.9, ("ClayRoofPurple", "ClayRoofPurple2", "Mint"))
    # the tower over the door
    out += [block((0, F + 0.7, h + 0.9), (1.9, 1.9, 4.6), "Mint", 0.03), block((0, F + 0.7, h + 3.2), (2.2, 2.2, 0.2), "Trim", 0.05), block((0, F + 0.7, h + 0.75), (2.05, 2.05, 0.14), "Trim", 0.03)] + [block((a * 0.92, F + 0.7 + b * 0.92, h + 1.95), (0.2, 0.2, 2.3), "Trim", 0.03) for a in (-1, 1) for b in (-1, 1)]
    out += put(dial(0.78, 4, 10), 0, F - 0.26, h + 2.0) + put(dial(0.78, 11, 35), 0.96, F + 0.7, h + 2.0, 1) + put(dial(0.78, 7, 50), -0.96, F + 0.7, h + 2.0, -1)
    tip = h + 3.3
    out += [lathe((0, F + 0.7, tip), [(1.62, 0), (1.3, 0.28), (0.92, 0.8), (0.55, 1.5), (0.2, 2.2), (0.06, 2.6), (0, 2.62)], "ClayRoofPurple", 4)] + [ball((0, F + 0.7, tip + 2.65), 0.12, M("Gold"), detail=12), tube([(0, F + 0.7, tip + 2.6), (0, F + 0.7, tip + 3.3)], [0.02, 0.02], M("Iron"), 6)]
    # a cuckoo that is late
    out += [block((0, F - 0.06, 4.9), (1.0, 0.2, 1.1), "Wood", 0.03), plate((0, F - 0.1, 5.4), [(-0.72, 0), (0.72, 0), (0, 0.5)], 0.34, "ClayRoofPurple2"), block((0, F - 0.17, 4.95), (0.5, 0.04, 0.6), "Soil", 0.01), block((0.42, F - 0.38, 4.95), (0.04, 0.44, 0.6), "DoorMustard", 0.01, (0, 0, 14)), block((-0.42, F - 0.38, 4.95), (0.04, 0.44, 0.6), "DoorMustard", 0.01, (0, 0, -14))]
    out += [tube([(0, F - 0.1, 4.75), (0.05, F - 0.4, 4.7), (0, F - 0.62, 4.82)], [0.03] * 3, M("Zinc"), 6), ball((0, F - 0.72, 4.95), (0.12, 0.17, 0.13), M("SignBlue"), detail=12), ball((0, F - 0.83, 5.1), 0.09, M("SignBlue"), detail=12), ball((0, F - 0.94, 5.09), (0.025, 0.07, 0.02), M("Orange"), detail=8)] + [block((s * 0.05, F - 0.9, 5.135), (0.06, 0.03, 0.012), "Feather", 0, (0, s * 18, 0)) for s in (-1, 1)]
    for s, x in ((1, w / 2), (-1, -w / 2)):
        out += put(drain(h, "TrimBrown"), x, 2.5, 0, s) + put(dial(0.62, 1, 25, "TrimBrown"), x, 0.2, 4.6, s) + put(blind_window(0.8, 1.0), x, -1.3, 2.2, s)
    return out


def puff(w, d, h, mat, z=0.0, buttons=0):
    """A stuffed cushion with pinched corners."""
    n, verts, faces = 18, [], []
    for side in (1, -1):
        for j in range(n + 1):
            for i in range(n + 1):
                u, v = i / n * 2 - 1, j / n * 2 - 1
                fat = max(0.0, (1 - u ** 4) * (1 - v ** 4)) ** 0.45
                pinch = 1 - 0.09 * (1 - abs(u) ** 2) * abs(v) ** 6 - 0.0
                pinch2 = 1 - 0.09 * (1 - abs(v) ** 2) * abs(u) ** 6
                fold = 0.03 * math.sin((u + v) * 14) * fat * (abs(u * v) ** 0.7)
                verts.append((u * w / 2 * pinch2, v * d / 2 * pinch, z + h / 2 + side * (h / 2 * fat + fold)))
    m = (n + 1) ** 2
    for j in range(n):
        for i in range(n):
            k = j * (n + 1) + i
            faces += [(k, k + 1, k + n + 2, k + n + 1), (m + k, m + k + n + 1, m + k + n + 2, m + k + 1)]
    out = [solid(verts, faces, mat)]
    # the piping follows the seam exactly
    fine = 4 if w > 2 else 1  # the small ones in the window are only seen from far away
    side = [k / fine - 1 for k in range(2 * fine)]
    rim = [(u, -1) for u in side] + [(1, v) for v in side] + [(-u, 1) for u in side] + [(-1, -v) for v in side] + [(-1, -1)]
    return out + [tube([(u * w / 2 * (1 - 0.09 * (1 - v * v) * abs(u) ** 6), v * d / 2 * (1 - 0.09 * (1 - u * u) * abs(v) ** 6), z + h / 2) for u, v in rim], [min(0.05, 0.012 + w * 0.006)] * len(rim), M("Gold"), 6)]


def shop_pillow():
    """Pillow Talk: do not lean on the roof."""
    w, h = 6.7, 5.7

    def soft(x, wide):
        out = []
        for i, mat in enumerate(("CurtainPurple", "ClothPillow", "CurtainBlue")):
            out += put(puff(0.78 - i * 0.08, 0.36, 0.26, mat), x - wide * 0.22, F - 0.23, 0.62 + i * 0.22, i * 0.03)
        out += put(puff(0.6, 0.5, 0.22, "CurtainRed"), x + wide * 0.28, F - 0.2, 0.62) + put(puff(0.5, 0.5, 0.2, "ClothPillow"), x + wide * 0.28, F - 0.2, 0.82, 0.1)
        return out + [ball((x + wide * 0.28, F - 0.25, 1.1), (0.14, 0.12, 0.09), M("Ginger"), detail=10), ball((x + wide * 0.28 - 0.13, F - 0.27, 1.1), 0.07, M("Ginger"), detail=10)] + [tube([(x + a, F - 0.3, 2.55), (x + a, F - 0.3, 2.55 - b)], [0.006, 0.006], M("Rope"), 3) for a, b in ((-0.4, 0.35), (0.1, 0.6), (0.45, 0.3))] + [plate((x + a, F - 0.3, 2.45 - b), [(-0.09, 0.04), (-0.03, 0.1), (0.07, 0.1), (0.0, 0.03), (0.03, -0.05), (0.09, -0.07), (-0.02, -0.11), (-0.09, -0.05)], 0.02, "Gold") for a, b in ((-0.4, 0.35), (0.1, 0.6), (0.45, 0.3))]
    out = body(w, h, "Lilac", "StoneLight") + front(w, "DoorPurple", "Pink", "DoorBlue", (soft, soft)) + upstairs((-2.1, 0, 2.1), 4.6, 0.95, 1.1, "TrimWhite", "CurtainPurple", (1,))
    # quilted roof, with a pillow the size of a bus on top
    out += put(puff(w + 0.7, 6.8, 2.5, "Violet"), 0, 0, h - 0.7) + put(puff(4.6, 3.6, 1.7, "ClothPillow"), 0.2, -0.5, h + 1.15, 0.08, 5) + put(puff(2.6, 2.2, 1.1, "Pink"), -0.9, -0.7, h + 2.55, -0.15, -8)
    for i in range(5):  # stripes on the big one
        out.append(tube([(0.2 + (i - 2) * 0.75, -2.2, h + 1.95 + 0.05 * (2 - i)), (0.2 + (i - 2) * 0.75, -1.6, h + 2.62 + 0.06 * (2 - i)), (0.2 + (i - 2) * 0.75, -0.6, h + 2.83 + 0.06 * (2 - i))], [0.03] * 3, M("SignBlue"), 5))
    out += put(cat_sitting("FurDark"), 1.35, -1.0, h + 2.86)
    for _ in range(26):  # one of them leaks
        x, y = rng.uniform(-2.6, 3.0), rng.uniform(-3.9, -3.2)
        out.append(ball((x, y, h + 0.45 + rng.uniform(-0.05, 0.3)), (0.12, 0.03, 0.012), M("Feather"), (rng.uniform(-30, 30), rng.uniform(-40, 40), rng.uniform(0, 180)), 6))
    for s, x in ((1, w / 2), (-1, -w / 2)):
        out += put(drain(h - 0.2, "TrimWhite"), x, 2.5, 0, s) + put(blind_window(0.9, 1.1), x, 0.4, 4.3, s) + put(puff(0.9, 0.7, 0.3, "Mustard"), x + s * 0.4, -1.8, 0, s) + put(poster(0.45, 0.6, "PaperBlue"), x, -1.6, 1.8, s, 5)
    return out


def sock(k, mat, toe):
    """Hangs from z = 0, toe to the right."""
    leg = [(-0.16, 0), (0.16, 0), (0.17, -0.62), (0.4, -0.78), (0.5, -0.92), (0.44, -1.06), (0.2, -1.1), (-0.1, -1.0), (-0.2, -0.8), (-0.17, -0.4)]
    out = [plate((0, 0, 0), [(x * k, z * k) for x, z in leg], 0.16 * k, mat), plate((0, 0, 0), [(x * k * 1.04, z * k) for x, z in ((0.28, -0.7), (0.4, -0.78), (0.5, -0.92), (0.44, -1.06), (0.26, -1.09))], 0.18 * k, toe), block((0, 0, -0.05 * k), (0.37 * k, 0.2 * k, 0.13 * k), toe, 0.02 * k)]
    return out + [block((0, 0, (-0.2 - 0.14 * i) * k), (0.345 * k, 0.175 * k, 0.05 * k), toe, 0) for i in range(3)]


def shop_socks():
    """Socks (left ones): stepped gable with a stocking for a chimney."""
    w, h = 6.6, 6.1
    pairs = (("RedPaint", "TrimWhite"), ("Teal", "Mustard"), ("Mustard", "RedPaint"), ("TrimBlue", "TrimWhite"), ("Violet", "Mustard"), ("Orange", "Teal"))

    def singles(x, wide):
        out = [tube([(x - wide / 2, F - 0.28, 2.2), (x, F - 0.28, 2.12), (x + wide / 2, F - 0.28, 2.2)], [0.012] * 3, M("Rope"), 5)]
        for i in range(4):
            out += put(sock(0.6, *pairs[(i * 2 + (x > 0)) % 6]), x + (i - 1.6) * wide * 0.23, F - 0.28, 2.17, 0, rng.uniform(-6, 6))
        return out + put(crate(0.42), x, F - 0.24, 0.62) + [ball((x + (i - 1.5) * 0.1, F - 0.26, 1.08), (0.08, 0.1, 0.09), M(pairs[i][0]), detail=8) for i in range(4)]
    out = body(w, h, "Pink") + front(w, "TrimRed", "TrimRed", "DoorBlue", (singles, singles)) + upstairs((-2.0, 0, 2.0), 4.8, 0.95, 1.2, "TrimRed", "CurtainRed", (0,)) + gable(w - 0.5, 5.6, 2.2, h, "Pink", "ClayRoofRose", y=0.25, over=0.3)
    steps = [(-3.3, 0), (3.3, 0), (3.3, 0.75), (2.4, 0.75), (2.4, 1.5), (1.5, 1.5), (1.5, 2.25), (0.75, 2.25), (0.75, 2.85), (-0.75, 2.85), (-0.75, 2.25), (-1.5, 2.25), (-1.5, 1.5), (-2.4, 1.5), (-2.4, 0.75), (-3.3, 0.75)]
    out += [plate((0, F + 0.1, h), steps, 0.45, "BrickPink")] + [block((x, F + 0.1, h + z + 0.06), (k, 0.62, 0.13), "Trim", 0.03) for x, z, k in ((-2.85, 0.75, 1.05), (2.85, 0.75, 1.05), (-1.95, 1.5, 1.05), (1.95, 1.5, 1.05), (-1.12, 2.25, 0.9), (1.12, 2.25, 0.9), (0, 2.85, 1.7))]
    out += [plate((0.05, F - 0.16, h + 2.15), [(x * 1.25, z * 1.25) for x, z in ((-0.16, 0), (0.16, 0), (0.17, -0.62), (0.4, -0.78), (0.5, -0.92), (0.44, -1.06), (0.2, -1.1), (-0.1, -1.0), (-0.2, -0.8), (-0.17, -0.4))], 0.08, "TrimWhite")]
    # the chimney: a leg upside down, toe to the wind
    big = put(sock(2.6, "RedPaint", "TrimWhite"), 0, 0, 0)
    big[0].rotation_euler.y = math.pi
    big[0].location = (1.7, 0.6, h + 0.9)
    out += big
    for s, x in ((1, w / 2), (-1, -w / 2)):
        out += put(drain(h, "TrimRed"), x, 2.5, 0, s) + [tube([(x + s * 0.1, -2.4, 4.4), (x + s * 0.1, 0, 4.15), (x + s * 0.1, 2.2, 4.4)], [0.014] * 3, M("Rope"), 5)]
        for i in range(6):
            out += put(sock(0.75, *pairs[i]), x + s * 0.12, -2.0 + i * 0.75, 4.22 + 0.06 * abs(i - 2.5), s, rng.uniform(-7, 7))
    return out


def shop_barber():
    """Grandpa's Barber: glasses for windows, a moustache over the door and a flat top."""
    w, h = 6.8, 6.4

    def bottles(x, wide):
        out = []
        for i in range(6):
            tall, mat = rng.uniform(0.2, 0.42), ("Teal", "RedPaint", "Mustard", "TrimWhite", "SignBlue", "Violet")[i]
            out.append(lathe((x + (i - 2.5) * wide * 0.13, F - 0.26, 0.62), [(0.07, 0), (0.075, tall * 0.6), (0.025, tall * 0.75), (0.025, tall), (0, tall)], mat, 10))
        out += [ball((x - wide * 0.25, F - 0.22, 1.5), (0.15, 0.14, 0.2), M("Skin"), detail=12), ball((x - wide * 0.25, F - 0.18, 1.6), (0.2, 0.17, 0.2), M("Ginger"), detail=12), ball((x + wide * 0.22, F - 0.22, 1.5), (0.15, 0.14, 0.2), M("Skin"), detail=12), ball((x + wide * 0.22, F - 0.18, 1.72), (0.13, 0.14, 0.3), M("Violet"), detail=12)]
        return out + [block((x, F - 0.2, 1.25), (wide, 0.3, 0.04), "Wood", 0.01)]
    out = body(w, h, "ClayCream", "BrickPale") + front(w, "TrimBlue", "TrimRed", "DoorRed", (bottles, bottles)) + upstairs((-1.75, 1.75), 4.95, 1.25, 1.15, None, "CurtainBlue")
    # spectacles round the windows, a nose, a moustache
    for s in (-1, 1):
        out += [ring((s * 1.75, F - 0.3, 4.95), 1.02, 0.09, M("Iron"), (90, 0, 0)), tube([(s * 2.75, F - 0.3, 5.05), (s * 3.2, F - 0.28, 5.2), (s * 3.5, F + 0.6, 5.2)], [0.07] * 3, M("Iron"), 8), block((s * 1.75, F - 0.2, 6.15), (1.5, 0.3, 0.24), "FurDark", 0.09, (0, s * -10, 0))]
        out.append(tube([(0, F - 0.35, 4.12), (s * 0.5, F - 0.42, 4.2), (s * 1.05, F - 0.4, 4.0), (s * 1.6, F - 0.35, 3.98), (s * 1.95, F - 0.3, 4.3), (s * 1.8, F - 0.3, 4.48)], [0.12, 0.24, 0.23, 0.15, 0.07, 0.02], M("FurDark"), 14))
    out += [tube([(-0.76, F - 0.3, 5.1), (0, F - 0.34, 5.3), (0.76, F - 0.3, 5.1)], [0.07] * 3, M("Iron"), 8), ball((0, F - 0.18, 4.62), (0.3, 0.34, 0.36), M("Skin"), detail=18)]
    # hair: a hedge cut perfectly flat, but for one lock
    n = 13
    hair = [block((-w / 2 + (i + 0.5) * w / n + 0.0, F + 0.9, h + 0.62), (w / n + 0.08, 2.2, 1.25 + rng.uniform(-0.03, 0.03)), "LeafDark", 0.1) for i in range(n)]
    out += hair + leaves(hair, 1500, 0.2, ("LeafDark", "Leaf"), 0.02) + [tube([(2.4, F + 0.6, h + 1.1), (2.7, F + 0.5, h + 1.9), (3.2, F + 0.4, h + 2.1), (3.3, F + 0.4, h + 1.85)], [0.16, 0.12, 0.08, 0.02], M("LeafDark"), 8)]
    out += [block((0, 1.2, h + 0.05), (w + 0.3, 3.8, 0.2), "Stone", 0.03)] + chimney(-2.3, 1.7, h - 0.2, 1.7)
    # comb and scissors, still up there
    out += put([block((0, 0, 0.12), (2.0, 0.1, 0.24), "Mustard", 0.05)] + [block((-0.93 + i * 0.094, 0, -0.16), (0.05, 0.08, 0.4), "Mustard", 0.012) for i in range(21)], -1.3, F + 0.3, h + 1.5, 0, -14)
    for y in (F - 0.75,):  # the pole
        x = w / 2 - 0.1
        out += [block((x, F - 0.55, z), (0.09, 0.5, 0.07), "Gold", 0.02) for z in (3.85, 5.0)] + [drum((x, y, 3.85), 0.17, 1.15, "TrimWhite", sides=20), ball((x, y, 5.08), 0.2, M("Gold"), detail=14), ball((x, y, 3.8), (0.2, 0.2, 0.12), M("Gold"), detail=14)]
        for k, mat in ((0, "RedPaint"), (math.pi, "SignBlue")):
            out.append(tube([(x + math.cos(k + t * 0.7) * 0.165, y + math.sin(k + t * 0.7) * 0.165, 3.9 + t * 0.052) for t in range(21)], [0.04] * 21, M(mat), 6))
    for s, x in ((1, w / 2), (-1, -w / 2)):
        out += put(drain(h - 0.1, "TrimBlue"), x, 2.5, 0, s) + put(blind_window(0.9, 1.1), x, 0.5, 4.4, s)
    return out


PIECES = {f.__name__: f for f in (shop_loaf, shop_lost, shop_clocks, shop_pillow, shop_socks, shop_barber)}
