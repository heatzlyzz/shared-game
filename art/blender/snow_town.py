"""The mountain village of Mitten Peak: four snowed-in houses and everything around them.

Loaded by street.py, which lends its walls, windows, doors and roofs through use().
"""
from street_kit import *

COLORS.update({
    "Snow": ((0.9, 0.95, 1.0), 0.75), "Ice": ((0.6, 0.83, 0.95), 0.12), "IceDark": ((0.42, 0.68, 0.86), 0.15), "WoodLog": ((0.52, 0.3, 0.16), 0.8), "WoodPale": ((0.7, 0.47, 0.27), 0.8),
    "ClayRoofBrown": ((0.36, 0.22, 0.17), 0.85), "ClayRoofBrown2": ((0.46, 0.29, 0.21), 0.85), "ClayRoofRose": ((0.62, 0.2, 0.3), 0.85), "ClayRoofRose2": ((0.74, 0.3, 0.38), 0.85),
    "ClayToy": ((0.96, 0.8, 0.45), 0.85), "ClayNight": ((0.3, 0.36, 0.58), 0.85), "Copper": ((0.36, 0.68, 0.6), 0.5, 0.3), "Coal": ((0.05, 0.05, 0.06), 0.8), "Carrot": ((0.98, 0.5, 0.12), 0.7),
    "PineSnow": ((0.13, 0.36, 0.3), 0.95), "TrimCandy": ((0.86, 0.16, 0.2), 0.5), "SkiBlue": ((0.2, 0.5, 0.85), 0.4), "ClothGreen": ((0.2, 0.55, 0.4), 0.95), "Cocoa": ((0.35, 0.18, 0.1), 0.6),
})


def use(lent):
    """Takes the house building functions from street.py."""
    globals().update({name: lent[name] for name in ("prism", "shingles", "gable", "window", "door", "chimney", "shell", "wonk", "balcony", "vane", "lantern", "pot_plant")})


def blanket(shape, across, along, thick=0.16, lump=0.05):
    """A layer of snow over shape(u, v), thin at its edges and lumpy on top."""
    top, low = [], []
    for i in range(across + 1):
        for j in range(along + 1):
            u, v = i / across, j / along
            at = Vector(shape(u, v))
            edge = min(1.0, 6 * min(u, 1 - u, v, 1 - v) + 0.3)
            top.append(at + Vector((0, 0, thick * edge + rng.uniform(0, lump) * edge)))
            low.append(at - Vector((0, 0, 0.02)))
    n, w = len(top), along + 1
    faces = [(i * w + j, (i + 1) * w + j, (i + 1) * w + j + 1, i * w + j + 1) for i in range(across) for j in range(along)]
    faces += [tuple(k + n for k in f[::-1]) for f in faces]
    rim = [j for j in range(w)] + [i * w + along for i in range(1, across + 1)] + [across * w + j for j in range(along - 1, -1, -1)] + [i * w for i in range(across - 1, 0, -1)]
    faces += [(a, b, b + n, a + n) for a, b in zip(rim, rim[1:] + rim[:1])]
    return solid(top + low, faces, "Snow", outward=True)


def roof_snow(width, depth, height, z, y=0.0, over=0.4, cover=0.92):
    """Snow on both sides of a gable roof, with a wavy lower edge."""
    out = []
    for s in (-1, 1):
        phase = rng.uniform(0, 6)

        def side(u, v, s=s, phase=phase):
            low = 1 - cover + 0.07 * math.sin(v * 9 + phase) + 0.04 * math.sin(v * 23 + phase)
            part = low + (1.01 - low) * u
            return (s * (width / 2 + over) * (1 - part), y + (v - 0.5) * (depth + over * 1.7), z + 0.02 - over * height / (width / 2) * (1 - part) + height * part + 0.14)
        out.append(blanket(side, 9, 22))
    return out


def icicles(x0, x1, y, z, count, long=0.42):
    out = []
    for i in range(count):
        x, k = x0 + (x1 - x0) * (i + rng.uniform(0.2, 0.8)) / count, long * rng.uniform(0.35, 1.0)
        out.append(drum((x, y, z - k), 0.004, k, "Ice", 0.035, 6))
    return out


def heap(at, size, count=1):
    """A pile of snow."""
    return [ball((at[0] + rng.uniform(-0.3, 0.3) * size * (count > 1), at[1] + rng.uniform(-0.2, 0.2) * size * (count > 1), at[2]), (size * rng.uniform(0.7, 1.0), size * rng.uniform(0.5, 0.75), size * rng.uniform(0.28, 0.42)), M("Snow"), detail=24) for _ in range(count)]


def chalet():
    w, d, h = 8.0, 6.0, 3.1
    f = -d / 2
    out = shell(w, d, h, "WoodPale", corner="WoodLog", quoins=False) + gable(w, d, 2.7, h, "WoodPale", "ClayRoofBrown", over=0.75, trim="WoodLog")
    for i in range(9):  # log walls that cross at the corners
        z = 0.52 + i * 0.29
        for side in (-1, 1):
            out.append(tube([(side * (w / 2 + 0.02), f - 0.3, z + 0.14), (side * (w / 2 + 0.02), -f + 0.3, z + 0.14)], [0.15, 0.15], M("WoodLog"), 10))
        for a, b in ((-w / 2 - 0.32, -3.1), (-1.18, -0.72), (0.72, 1.18), (3.1, w / 2 + 0.32)) if 0.9 < z < 2.35 else ((-w / 2 - 0.32, -0.72), (0.72, w / 2 + 0.32)):
            out.append(tube([(a, f - 0.03, z), (b, f - 0.03, z)], [0.15, 0.15], M("WoodLog"), 10))
    out += door(f - 0.12, "DoorTeal", pots="cone") + chimney(2.3, 0.9, h + 0.4, 2.6, "Stone")
    for x in (-2.15, 2.15):
        out += window(x, f - 0.1, 1.65, 1.15, 1.15, "TrimGreen", curtain="CurtainRed")
    out += window(0, f, h + 0.95, 0.95, 1.15, "TrimRed", box=False, curtain="CurtainRed") + balcony(0, f, h + 0.2, 4.4, 1.0, "WoodLog", "WoodPale")
    # hearts cut in the balcony, skis and a sled on the wall
    for x in (-1.75, 1.75):
        out += [ball((x + s * 0.07, f - 1.06, h + 0.62), (0.09, 0.03, 0.09), M("TrimCandy"), detail=10) for s in (-1, 1)] + [plate((x, f - 1.06, h + 0.42), [(-0.15, 0.18), (0.15, 0.18), (0, 0)], 0.05, "TrimCandy")]
    for i, mat in enumerate(("SkiBlue", "SkiBlue")):
        out += [block((-3.55 + i * 0.2, f - 0.27, 1.45), (0.11, 0.035, 2.1), mat, 0.015, (0, 5 - 10 * i, 0)), tube([(-3.55 + i * 0.2, f - 0.27, 2.45), (-3.55 + i * 0.2, f - 0.33, 2.6)], [0.05, 0.03], M(mat), 6)]
    out += roof_snow(w, d, 2.7, h, over=0.75) + icicles(-4.6, -3.2, f - 0.55, h - 0.38, 8) + icicles(3.2, 4.6, f - 0.55, h - 0.38, 8) + heap((-4.4, f - 0.4, 0), 0.9, 2) + heap((4.5, f - 0.2, 0), 1.0, 2) + heap((2.3, 0.9, h + 3.1), 0.42)
    return wonk(out, h, d + 0.8, 0.0, 0.14)


def candy(x, y, z, tall, radius=0.36):
    """A striped chimney."""
    out = [drum((x, y, z + i * tall / 7), radius, tall / 7, "TrimCandy" if i % 2 else "TrimWhite", sides=28) for i in range(7)]
    return out + [ring((x, y, z + tall), radius + 0.02, 0.09, M("TrimWhite")), drum((x, y, z + tall - 0.02), radius - 0.08, 0.04, "Coal")] + [blanket(lambda u, v: (x + math.cos(v * math.pi) * (radius + 0.02 + 0.08 * u), y - math.sin(v * math.pi) * (radius + 0.02 + 0.08 * u), z + tall + 0.05), 2, 14, 0.1, 0.02)]


def cog(at, radius, teeth, mat, turn=0.0):
    outline = []
    for i in range(teeth * 4):
        a = math.tau * (i + 0.5) / (teeth * 4) + turn
        r = radius if i % 4 < 2 else radius * 0.8
        outline.append((math.cos(a) * r, math.sin(a) * r))
    return [plate(at, outline, 0.1, mat), ring((at[0], at[1] - 0.06, at[2]), radius * 0.5, 0.045, M(mat), (90, 0, 0)), ball((at[0], at[1] - 0.06, at[2]), (radius * 0.18, 0.05, radius * 0.18), M("Iron"), detail=12)]


def soldier(x, y, k=1.0):
    """A wooden nutcracker on guard, turned on a lathe and painted by hand."""
    out = [lathe((0, 0, 0), [(0, 0), (0.39, 0), (0.41, 0.025), (0.41, 0.09), (0.385, 0.12), (0.37, 0.15), (0.34, 0.165), (0, 0.165)], "TrimGreen", 40), ring((0, 0, 0.105), 0.4, 0.016, M("Gold"))]
    # coat with a skirt, belt and collar; tall hat with a band, a plume and a badge
    out += [lathe((0, 0, 0.8), [(0, 0), (0.29, 0), (0.3, 0.02), (0.262, 0.1), (0.245, 0.17), (0.262, 0.3), (0.292, 0.46), (0.298, 0.57), (0.27, 0.68), (0.19, 0.75), (0.13, 0.78), (0, 0.79)], "RedPaint", 40), ring((0, 0, 0.815), 0.292, 0.02, M("Gold")), ring((0, 0, 0.96), 0.25, 0.034, M("TrimWhite")), block((0, -0.27, 0.96), (0.11, 0.05, 0.09), "Gold", 0.015), ring((0, 0, 1.57), 0.15, 0.04, M("Gold"))]
    out += [lathe((0, 0, 1.56), [(0, 0), (0.15, 0), (0.185, 0.035), (0.205, 0.1), (0.212, 0.2), (0.212, 0.36), (0.2, 0.42), (0, 0.42)], "Skin", 36), lathe((0, 0, 1.93), [(0, 0), (0.232, 0), (0.24, 0.02), (0.238, 0.08), (0.248, 0.3), (0.268, 0.47), (0.272, 0.5), (0.26, 0.515), (0, 0.52)], "Coal", 40), ring((0, 0, 1.975), 0.238, 0.024, M("Gold")), ring((0, 0, 2.42), 0.268, 0.016, M("Gold"))]
    out += [ball((0, -0.2, 1.94), (0.16, 0.13, 0.016), M("Coal"), (14, 0, 0), 20), plate((0, -0.262, 2.17), [(0, 0.1), (0.075, 0.05), (0.06, -0.05), (0, -0.09), (-0.06, -0.05), (-0.075, 0.05)], 0.03, "Gold", (-4, 0, 0)), ball((0, -0.283, 2.175), (0.026, 0.014, 0.026), M("TrimRed"), detail=10)]
    out += [tube([(0, -0.19, 2.42), (0, -0.2, 2.56), (0.01, -0.17, 2.68)], [0.035, 0.05, 0.02], M("TrimRed"), 12)] + [ball((0.03 * math.sin(q * 2.4), -0.2 + 0.03 * math.cos(q * 2.4), 2.48 + 0.025 * q), 0.032, M("TrimRed"), detail=8) for q in range(8)]
    # the jaw that cracks the nuts, a moustache, a white beard
    out += [block((0, -0.195, 1.7), (0.2, 0.07, 0.085), "TrimWhite", 0.014), block((0, -0.234, 1.7), (0.2, 0.006, 0.008), "Coal", 0), *[block((q * 0.04, -0.234, 1.7), (0.006, 0.006, 0.075), "Coal", 0) for q in (-2, -1, 0, 1, 2)], tube([(0, -0.2, 1.88), (0, -0.25, 1.83), (0, -0.245, 1.79)], [0.026, 0.04, 0.046], M("Skin"), 14), ball((0, -0.215, 1.635), (0.12, 0.04, 0.035), M("Skin"), detail=14)]
    out += [tube([(q * 0.032, -0.2, 1.62), (q * 0.036, -0.235, 1.53), (q * 0.022, -0.255, 1.43 + 0.022 * abs(q))], [0.026, 0.028, 0.006], M("TrimWhite"), 8) for q in range(-3, 4)]
    for s in (-1, 1):
        out += [tube([(s * 0.008, -0.235, 1.772), (s * 0.075, -0.245, 1.755), (s * 0.14, -0.22, 1.78), (s * 0.17, -0.19, 1.82)], [0.03, 0.03, 0.02, 0.005], M("Coal"), 10), ball((s * 0.082, -0.19, 1.885), (0.026, 0.016, 0.03), M("Coal"), detail=12), ball((s * 0.075, -0.205, 1.895), 0.007, M("TrimWhite"), detail=6), tube([(s * 0.045, -0.2, 1.93), (s * 0.12, -0.185, 1.935)], [0.013, 0.009], M("Coal"), 7), ball((s * 0.13, -0.165, 1.8), (0.036, 0.014, 0.03), M("Petal"), detail=10)]
        out += [ball((s * 0.2, 0.03, 1.8), (0.035, 0.12, 0.17), M("TrimWhite"), detail=16)]  # hair
        # trousers with a gold stripe and tall boots
        out += [lathe((s * 0.135, 0, 0.16), [(0.1, 0), (0.118, 0.02), (0.115, 0.1), (0.104, 0.24), (0.116, 0.3), (0.116, 0.33), (0.1, 0.33)], "Coal", 24), ball((s * 0.135, -0.09, 0.2), (0.1, 0.15, 0.062), M("Coal"), detail=18), lathe((s * 0.135, 0, 0.47), [(0.1, 0), (0.112, 0.08), (0.12, 0.38)], "TrimBlue", 24), tube([(s * 0.24, 0, 0.5), (s * 0.254, 0, 0.8)], [0.013, 0.013], M("Gold"), 6)]
        # arms with a joint, white gloves, epaulettes with a fringe
        out += [tube([(s * 0.3, 0, 1.46), (s * 0.375, 0, 1.36), (s * 0.385, -0.01, 1.19)], [0.075, 0.084, 0.072], M("RedPaint"), 18), tube([(s * 0.385, -0.01, 1.2), (s * 0.375, -0.05, 1.02)], [0.074, 0.066], M("RedPaint"), 18), ring((s * 0.376, -0.047, 1.03), 0.066, 0.017, M("Gold")), ball((s * 0.374, -0.06, 0.955), (0.068, 0.072, 0.082), M("TrimWhite"), detail=16), ball((s * 0.33, -0.1, 0.965), (0.025, 0.03, 0.045), M("TrimWhite"), detail=10)]
        out += [ball((s * 0.32, 0, 1.505), (0.135, 0.125, 0.04), M("Gold"), (0, s * 16, 0), 20)] + [tube([(s * (0.32 + math.cos(a) * 0.125), math.sin(a) * 0.115, 1.49 - 0.035 * math.cos(a)), (s * (0.325 + math.cos(a) * 0.135), math.sin(a) * 0.125, 1.42 - 0.035 * math.cos(a))], [0.012, 0.009], M("Gold"), 5) for a in [math.radians(-80 + 20 * q) for q in range(9)]]
        out += [ball((s * 0.09, -0.262 - 0.008 * q, 1.12 + 0.13 * q), 0.024, M("Gold"), detail=10) for q in range(3)]
    out += [tube([(-0.09, -0.27 - 0.008 * q, 1.12 + 0.13 * q), (0.09, -0.27 - 0.008 * q, 1.12 + 0.13 * q)], [0.01, 0.01], M("Gold"), 5) for q in range(3)]
    # a sabre at the shoulder
    out += [tube([(0.374, -0.08, 0.86), (0.374, -0.12, 0.99)], [0.02, 0.02], M("Coal"), 10), ring((0.374, -0.125, 0.99), 0.05, 0.012, M("Gold"), (18, 0, 0)), plate((0.374, -0.13, 1.0), [(-0.024, 0), (0.024, 0), (0.026, 0.55), (0.0, 0.68), (-0.02, 0.55)], 0.014, "Zinc", (16, 0, 90))]
    obj = put_at(out, x, y, k)
    return [obj]


def put_at(parts, x, y, k):
    obj = join(parts)
    pivot(obj, (0, 0, 0))
    obj.scale = (k, k, k)
    obj.location = (x, y, 0)
    select(obj)
    bpy.ops.object.transform_apply()
    return obj


def toyworks():
    w, d, h = 9.4, 6.0, 4.2
    f = -d / 2
    out = shell(w, d, h, "ClayToy", corner="TrimCandy") + door(f, "DoorRed", light="Gold", pots="cone", pot="Gold")
    for i in range(3):  # saw-tooth roof with a window in every tooth
        x = (i - 1) * w / 3
        a, b = x - w / 6 - 0.03, x + w / 6 + 0.03
        verts = [(a, f - 0.35, h), (b, f - 0.35, h), (a, f - 0.35, h + 1.65), (a, -f + 0.35, h), (b, -f + 0.35, h), (a, -f + 0.35, h + 1.65)]
        out += [solid(verts, [(0, 1, 2), (4, 3, 5), (1, 4, 5, 2), (0, 2, 5, 3), (0, 3, 4, 1)], ["ClayToy", "ClayToy", "ClayRoofRose", "ClayRoofRose2", "ClayRoofRose"], smooth=False, outward=True)]
        out += [ball((x - 0.62, f - 0.36, h + 0.55), (0.36, 0.05, 0.36), M("WindowGlow")), ring((x - 0.62, f - 0.38, h + 0.55), 0.37, 0.06, M("TrimWhite"), (90, 0, 0)), block((x - 0.62, f - 0.41, h + 0.55), (0.04, 0.03, 0.7), "TrimWhite", 0), block((x - 0.62, f - 0.41, h + 0.55), (0.7, 0.03, 0.04), "TrimWhite", 0)]
        out.append(blanket(lambda u, v, a=a, b=b: (a + (b - a) * (0.02 + 0.9 * u), (v - 0.5) * (d + 0.6), h + 1.65 * (1 - (0.02 + 0.9 * u)) + 0.02), 7, 18, 0.15))
    for x in (-3.3, 3.3):
        out += window(x, f, 1.7, 1.5, 1.5, None, curtain="CurtainCream") + window(x, f, 3.45, 1.1, 0.8, None, box=False, curtain=None)
        out += [block((x + (i - 2) * 0.36, f - 0.42, 2.62), (0.36, 0.8, 0.05), "TrimCandy" if i % 2 else "TrimWhite", 0.01, (24, 0, 0)) for i in range(5)]
    out += candy(-3.4, 1.4, h + 0.9, 2.6) + candy(3.9, 1.0, h + 0.3, 2.2, 0.3)
    out += cog((-0.55, f - 0.14, 3.35), 0.5, 10, "Gold") + cog((0.38, f - 0.18, 3.55), 0.4, 8, "Copper", 0.2) + cog((0.98, f - 0.13, 3.15), 0.27, 7, "TrimCandy", 0.1)
    out += soldier(-1.45, f - 0.75, 0.86) + soldier(1.45, f - 0.75, 0.86)
    # a giant spring with a duck, jumping out of the roof
    out += [tube([(math.cos(t * 0.7) * 0.3 + 0.9, 0.2 + math.sin(t * 0.7) * 0.3, h + 0.6 + t * 0.045) for t in range(46)], [0.045] * 46, M("Zinc"), 8), ball((0.9, 0.2, h + 3.0), (0.5, 0.62, 0.42), M("Mustard")), ball((0.9, -0.25, h + 3.55), 0.34, M("Mustard")), ball((0.9, -0.62, h + 3.5), (0.17, 0.2, 0.07), M("Orange"), detail=12)]
    out += [ball((0.9 + s * 0.14, -0.53, h + 3.65), 0.05, M("Coal"), detail=10) for s in (-1, 1)] + heap((-4.8, f - 0.3, 0), 1.0, 2) + heap((4.9, f - 0.3, 0), 0.9, 2) + icicles(-4.8, 4.8, f - 0.37, h, 20, 0.35)
    return wonk(out, h, d + 0.8, 0.0, 0.08)


def igloo():
    r = 3.3
    verts, faces, names, rows = [], [], [], 9
    for i in range(rows):  # ice blocks laid in rings
        t0, t1 = math.pi / 2 * i / rows, math.pi / 2 * (i + 1) / rows
        count = max(5, round(26 * math.cos((t0 + t1) / 2)))
        for j in range(count):
            a0, a1 = math.tau * (j + 0.02 + i % 2 * 0.5) / count, math.tau * (j + 0.98 + i % 2 * 0.5) / count
            push, n = rng.uniform(0, 0.05), len(verts)
            steps = 3
            for k in range(steps + 1):
                a = a0 + (a1 - a0) * k / steps
                for t, grow in ((t0 + 0.006, 0), (t0 + 0.03, 0.07), (t1 - 0.03, 0.07), (t1 - 0.006, 0)):
                    far = r + grow + push
                    verts.append((math.cos(a) * math.cos(t) * far, math.sin(a) * math.cos(t) * far, math.sin(t) * far * 1.08))
            mat = rng.choice(("Snow", "Snow", "Snow", "Ice"))
            for k in range(steps):
                for m in range(3):
                    faces.append((n + k * 4 + m, n + (k + 1) * 4 + m, n + (k + 1) * 4 + m + 1, n + k * 4 + m + 1))
                    names.append(mat)
    out = [solid(verts, faces, names, outward=False), ball((0, 0, 0), (r - 0.02, r - 0.02, r * 1.08 - 0.02), M("IceDark"), detail=32)]
    f = -4.35
    for i in range(9):  # the tunnel
        a0 = math.pi * i / 9
        mid = a0 + math.pi / 18
        for j in range(3):
            out.append(block((math.cos(mid) * 1.05, -2.75 - j * 0.6, math.sin(mid) * 1.55 + 0.75 * (0.4 if 1 < i < 7 else 0.15)), (0.36, 0.57, 0.62), "Snow" if (i + j) % 3 else "Ice", 0.07, (0, -math.degrees(mid), 0)))
    out += [block((0, f + 0.35, 1.15), (1.75, 0.5, 2.3), "IceDark", 0.05)] + door(f + 0.12, "DoorBlue", pots="", light="Iron")
    out += [ring((0, f + 0.05, 2.62), 0.24, 0.075, M("ClothGreen"), (90, 0, 0))] + [ball((math.cos(math.tau * i / 7) * 0.24, f - 0.03, 2.62 + math.sin(math.tau * i / 7) * 0.24), 0.04, M("TrimCandy"), detail=8) for i in range(7)]
    for angle in (-52, 52):  # round windows glowing through the ice
        a = math.radians(angle - 90)
        x, y = math.cos(a) * 3.12, math.sin(a) * 3.12
        out += [ball((x, y, 1.45), (0.5, 0.16, 0.5), M("WindowGlow"), (0, 0, angle)), ring((x * 1.03, y * 1.03, 1.45), 0.5, 0.1, M("TrimBlue"), (90, 0, angle)), block((x * 1.055, y * 1.055, 1.45), (0.06, 0.05, 0.95), "TrimBlue", 0, (0, 0, angle)), block((x * 1.055, y * 1.055, 1.45), (0.95, 0.05, 0.06), "TrimBlue", 0, (0, 0, angle))]
    out += [drum((1.3, 0.9, 2.7), 0.2, 1.4, "Zinc"), drum((1.3, 0.9, 4.1), 0.34, 0.22, "Zinc", 0.05), tube([(-0.2, 0, 3.5), (-0.2, 0, 5.1)], [0.035, 0.03], M("Wood"), 8), plate((0.2, 0, 4.55), [(-0.36, 0), (0.5, 0.2), (-0.36, 0.48)], 0.03, "TrimCandy")]
    return out + heap((-3.4, -1.2, 0), 1.0, 2) + heap((3.4, -1.0, 0), 1.1, 2)


def observatory():
    w, d, h = 8.2, 6.0, 3.6
    f = -d / 2
    out = shell(w, d, h, "ClayNight", corner="StoneLight") + door(f, "DoorPurple", light="Gold", pots="cone", pot="Gold")
    out += [block((0, 0, h + 0.09), (w + 0.5, d + 0.5, 0.24), "StoneLight", 0.05), drum((0, 0.1, h + 0.2), 2.75, 1.0, "ClayNight", sides=48), ring((0, 0.1, h + 1.2), 2.75, 0.09, M("Gold"))]
    # a copper dome with a gap where the telescope looks out
    verts, faces, names = [], [], []
    n, m, r, z0 = 40, 12, 2.7, h + 1.22
    for i in range(n + 1):
        a = math.radians(-90 + 13 + (360 - 26) * i / n)
        for j in range(m + 1):
            t = math.pi / 2 * j / m
            verts.append((math.cos(a) * math.cos(t) * r, 0.1 + math.sin(a) * math.cos(t) * r, z0 + math.sin(t) * r))
    for i in range(n):
        for j in range(m):
            k = i * (m + 1) + j
            faces += [(k, k + m + 1, k + m + 2, k + 1)]
            names += ["Copper"]
    out += [solid(verts, faces, names), ball((0, 0.1, z0), (2.62, 2.62, 2.62), M("Coal"), detail=28)]
    for i in range(0, n + 1, 5):
        a = math.radians(-90 + 13 + (360 - 26) * i / n)
        out.append(tube([(math.cos(a) * math.cos(t) * r * 1.01, 0.1 + math.sin(a) * math.cos(t) * r * 1.01, z0 + math.sin(t) * r * 1.01) for t in [math.pi / 2 * k / 9 for k in range(10)]], [0.05] * 10, M("Gold"), 6))
    way = Vector((0, -math.cos(math.radians(38)), math.sin(math.radians(38))))
    at = Vector((0, 0.1, z0 + 0.35))
    for a, b, k, mat in ((1.6, 3.0, 0.42, "TrimWhite"), (2.9, 4.0, 0.5, "TrimWhite"), (3.95, 4.1, 0.56, "Gold"), (2.85, 2.98, 0.5, "Gold")):
        out.append(tube([at + way * a, at + way * b], [k, k], M(mat), 24))
    out.append(ball(at + way * 4.1, (0.46, 0.46, 0.1), M("Ice"), (90 - 38, 0, 0)))
    for x in (-2.55, 2.55):
        out += window(x, f, 1.75, 1.2, 1.5, None, curtain="CurtainBlue")
        out += [ring((x, f - 0.09, 3.05), 0.2, 0.03, M("Gold"), (90, 0, 0)), ball((x + 0.03, f - 0.09, 3.05), (0.11, 0.03, 0.11), M("Gold"), detail=12)]
    star = [(math.sin(math.tau * i / 10) * (0.34 if i % 2 == 0 else 0.15), math.cos(math.tau * i / 10) * (0.34 if i % 2 == 0 else 0.15)) for i in range(10)]
    out += [plate((0, f - 0.12, 3.18), star, 0.07, "Gold")] + [plate((x, f - 0.06, z), [(a * 0.35, b * 0.35) for a, b in star], 0.04, "Gold") for x, z in ((-1.3, 2.95), (1.35, 2.8), (-3.6, 2.6), (3.6, 2.9))]
    for i in range(18):  # snow round the edge of the flat roof
        a = math.tau * i / 18
        out += heap((max(-w / 2, min(w / 2, math.cos(a) * 5.6)), max(f, min(-f, math.sin(a) * 4.4)), h + 0.2), 0.62)
    out.append(blanket(lambda u, v: (math.cos(math.pi * v) * math.cos(0.75 + 0.8 * u) * 2.72, 0.1 + abs(math.sin(math.pi * v)) * math.cos(0.75 + 0.8 * u) * 2.72, z0 + math.sin(0.75 + 0.8 * u) * 2.72), 7, 20, 0.12))
    return wonk(out + icicles(-4.2, 4.2, f - 0.24, h, 18, 0.4) + heap((-4.3, f - 0.2, 0), 0.9, 2) + heap((4.4, f - 0.2, 0), 1.0, 2), h, d + 0.8, 0.0, 0.0)


def pine_snow():
    rng.seed(21)
    out = [drum((0, 0, 0), 0.16, 0.7, "Bark", 0.12, 10)]
    for i in range(5):
        z, r = 0.45 + i * 0.62, 1.15 - i * 0.2
        points, count = [], 11
        for k in range(count):
            a = math.tau * (k + 0.5 * (i % 2)) / count
            points.append((a, r * rng.uniform(0.88, 1.08)))
        verts, faces, names = [(0, 0, z + 0.95)], [], []
        for a, far in points:
            b = math.tau / count / 2
            verts += [(math.cos(a - b) * far * 0.72, math.sin(a - b) * far * 0.72, z + 0.16), (math.cos(a) * far, math.sin(a) * far, z - 0.12)]
        for k in range(2 * count):
            faces.append((0, 1 + k, 1 + (k + 1) % (2 * count)))
            names.append("PineSnow")
        out.append(solid(verts, faces + [f[::-1] for f in faces], names * 2, smooth=False))
        cap, side = [(0, 0, z + 1.0)], []
        for a, far in points:
            b = math.tau / count / 2
            cap += [(math.cos(a - b) * far * 0.42, math.sin(a - b) * far * 0.42, z + 0.52), (math.cos(a) * far * 0.8, math.sin(a) * far * 0.8, z + 0.13)]
        side = [(0, 1 + k, 1 + (k + 1) % (2 * count)) for k in range(2 * count)]
        out.append(solid(cap, side, "Snow"))
    return out


def snowman(hat="Coal", scarf="ClothRed", tilt=6):
    out = [ball((0, 0, 0.42), (0.5, 0.48, 0.45), M("Snow")), ball((0, 0, 1.03), (0.36, 0.35, 0.33), M("Snow")), ball((0, 0, 1.52), (0.26, 0.25, 0.25), M("Snow")), tube([(0, -0.22, 1.52), (0.02, -0.48, 1.49)], [0.045, 0.008], M("Carrot"), 10)]
    out += [ball((s * 0.09, -0.225, 1.6), 0.03, M("Coal"), detail=8) for s in (-1, 1)] + [ball((math.sin(a) * 0.14, -0.225 + abs(a) * 0.03, 1.47 - math.cos(a) * 0.08), 0.017, M("Coal"), detail=8) for a in (-1.0, -0.5, 0, 0.5, 1.0)] + [ball((0, -0.345, z), 0.032, M("Coal"), detail=8) for z in (0.92, 1.05, 1.18)]
    out += [ring((0, 0, 1.31), 0.23, 0.065, M(scarf)), tube([(0.14, -0.2, 1.3), (0.2, -0.33, 1.12), (0.18, -0.36, 0.93)], [0.06, 0.055, 0.06], M(scarf), 8), drum((0, 0.01, 1.7), 0.3, 0.035, hat), drum((0.0, 0.01, 1.72), 0.19, 0.3, hat, 0.2), ring((0, 0.01, 1.77), 0.195, 0.025, M(scarf))]
    for s in (-1, 1):
        out += [tube([(s * 0.3, 0, 1.1), (s * 0.55, -0.04, 1.28), (s * 0.78, -0.1, 1.36)], [0.025, 0.02, 0.014], M("Bark"), 7), tube([(s * 0.62, -0.05, 1.31), (s * 0.7, -0.02, 1.45)], [0.014, 0.008], M("Bark"), 6)]
    return out + heap((0, 0, 0), 0.62)


def snowman_spy():
    """Peeps through binoculars."""
    return snowman("TrimGreen", "ClothBlue") + [tube([(s * 0.075, -0.22, 1.6), (s * 0.075, -0.42, 1.6)], [0.05, 0.062], M("Coal"), 12) for s in (-1, 1)]


def rink():
    """A frozen pond with a snowy bank and a goose made of ice."""
    out = [drum((0, 0, 0.0), 3.55, 0.1, "Ice", sides=64)]
    for i in range(40):
        a = math.tau * i / 40
        out += heap((math.cos(a) * 3.65, math.sin(a) * 3.65, 0.04), rng.uniform(0.36, 0.6))
    out += [lathe((0, 0, 0.08), [(0.75, 0), (0.75, 0.3), (0.62, 0.36), (0.6, 0.72), (0.7, 0.8), (0, 0.8)], "IceDark", 8)] + goose((0, 0.1, 0.86), 1.5, "Ice", brows=False)
    return out


def sled():
    out = [block((x, 0, 0.3), (0.12, 1.2, 0.035), "WoodPale", 0.012) for x in (-0.21, -0.07, 0.07, 0.21)] + [block((0, y, 0.26), (0.56, 0.08, 0.05), "Wood", 0.012) for y in (-0.42, 0.4)]
    for s in (-1, 1):
        out += [tube([(s * 0.25, 0.65, 0.05), (s * 0.25, -0.5, 0.05), (s * 0.25, -0.74, 0.14), (s * 0.25, -0.78, 0.32), (s * 0.25, -0.6, 0.38)], [0.028] * 5, M("TrimCandy"), 8)] + [tube([(s * 0.25, y, 0.05), (s * 0.22, y, 0.27)], [0.022] * 2, M("Iron"), 7) for y in (-0.42, 0.4)]
    return out + [tube([(-0.25, -0.74, 0.3), (0, -1.1, 0.08), (0.2, -1.3, 0.03), (0.25, -0.74, 0.3)], [0.014] * 4, M("Rope"), 6)]


def skis():
    out = [block((0, 0, 0.95), (1.3, 0.09, 0.1), "Wood", 0.02), block((-0.6, 0, 0.5), (0.1, 0.12, 1.0), "Wood", 0.02), block((0.6, 0, 0.5), (0.1, 0.12, 1.0), "Wood", 0.02)]
    for i, mat in enumerate(("SkiBlue", "SkiBlue", "TrimCandy", "TrimCandy", "Mustard")):
        x = -0.42 + i * 0.2
        out += [block((x, -0.1, 0.88), (0.1, 0.03, 1.75), mat, 0.012, (-6, (i % 3 - 1) * 3, 0)), tube([(x, 0.0, 1.72), (x, -0.07, 1.9)], [0.045, 0.02], M(mat), 6)]
    return out + heap((0, 0, 0), 0.8, 2)


def cocoa_stand():
    """A stall that sells hot chocolate, in a mug as big as a bathtub."""
    out = [block((0, 0, 0.5), (2.1, 1.0, 1.0), "WoodPale", 0.03), block((0, -0.05, 1.03), (2.3, 1.2, 0.08), "WoodLog", 0.02)] + [block((s * 1.0, y, 1.3), (0.1, 0.1, 2.6), "WoodLog", 0.02) for s in (-1, 1) for y in (-0.45, 0.45)]
    out += [block((-0.96 + i * 0.32, -0.12, 2.55), (0.32, 1.6, 0.06), "TrimCandy" if i % 2 else "TrimWhite", 0.012, (14, 0, 0)) for i in range(7)] + [block((-0.8 + i * 0.32, -0.53, 0.52), (0.28, 0.04, 0.85), "TrimGreen" if i % 2 else "TrimCandy", 0.012) for i in range(6)]
    out += [blanket(lambda u, v: ((u - 0.5) * 2.2, 0.62 - 1.4 * v, 2.38 + 0.35 * (1 - v)), 9, 7, 0.13)]
    out += [lathe((0, 0.05, 2.75), [(0.3, 0), (0.42, 0.06), (0.46, 0.62), (0.42, 0.62), (0.4, 0.5), (0, 0.5)], "RedPaint", 28), ring((0.52, 0.05, 3.05), 0.17, 0.05, M("RedPaint"), (90, 0, 0)), drum((0, 0.05, 3.2), 0.41, 0.06, "Cocoa")]
    out += [block((x, y, 3.3), (0.17, 0.17, 0.13), "TrimWhite", 0.05, (8, 5, t)) for x, y, t in ((-0.14, 0.0, 20), (0.12, 0.12, 50), (0.08, -0.14, 5))]
    for x in (-0.7, -0.45, 0.55):
        out += [drum((x, -0.3, 1.07), 0.07, 0.15, "TrimCandy" if x < -0.5 else "TrimWhite", 0.08, 16), ring((x + 0.09, -0.3, 1.14), 0.04, 0.012, M("TrimWhite"), (90, 0, 0))]
    return out + [drum((0.15, 0.1, 1.07), 0.2, 0.34, "Zinc", 0.18), drum((0.15, 0.1, 1.41), 0.2, 0.03, "Zinc", 0.05)] + heap((-1.2, 0.1, 0), 0.5) + heap((1.25, -0.1, 0), 0.55)


def fence_log():
    out = [drum((0, 0, 0), 0.075, 0.85, "WoodLog", 0.07, 10)] + heap((0, 0, 0.86), 0.12) + [tube([(-0.55, s * 0.05, z), (0.55, -s * 0.05, z + 0.03 * s)], [0.05, 0.055], M("WoodPale"), 8) for z, s in ((0.32, 1), (0.64, -1))]
    return out + [blanket(lambda u, v: ((u - 0.5) * 1.05, (v - 0.5) * 0.11, 0.69), 6, 2, 0.05, 0.02)]


def gondola():
    """A cable car for four, with a bench, a door and somebody's skis on the back. Hangs from the origin."""
    out = [block((0, 0, -1.86), (1.25, 1.7, 0.62), "RedPaint", 0.16), block((0, 0, -1.3), (1.12, 1.56, 0.62), "WindowGlow", 0.08), block((0, 0, -0.96), (1.34, 1.8, 0.14), "RedPaint", 0.06), block((0, 0, -1.56), (1.3, 1.75, 0.06), "TrimWhite", 0.02)]
    for sx in (-1, 1):
        out += [tube([(sx * 0.56, sy * 0.78, -1.62), (sx * 0.55, sy * 0.77, -0.95)], [0.055, 0.05], M("RedPaint"), 10) for sy in (-1, 1)] + [block((sx * 0.57, y, -1.28), (0.05, 0.06, 0.62), "TrimWhite", 0.015) for y in (-0.3, 0.3)]
        out += [block((sx * 0.632, 0, -1.84), (0.025, 0.5, 0.46), "TrimRed", 0.03), block((sx * 0.65, 0.17, -1.74), (0.03, 0.1, 0.03), "Zinc", 0.01), block((sx * 0.63, 0, -2.14), (0.16, 0.62, 0.035), "Iron", 0.012)]
        out += [tube([(sx * 0.66, y, -2.06), (sx * 0.66, y, -1.98)], [0.09, 0.09], M("Iron"), 12) for y in (-0.7, 0.7)]
    out += [block((0, sy * 0.79, -1.28), (0.05, 0.05, 0.62), "TrimWhite", 0.015) for sy in (-1, 1)] + [tube([(0.0, -0.88, -1.86), (0, -0.89, -1.86)], [0.15, 0.15], M("TrimWhite"), 24)]
    # hanger, two grips with wheels on the rope
    out += [tube([(0, 0, -0.9), (0, 0.0, -0.5), (0.0, 0.06, -0.2), (0, 0.04, -0.02)], [0.06, 0.05, 0.05, 0.06], M("Iron"), 12), ring((0, 0, -0.89), 0.12, 0.035, M("Zinc")), block((0, 0, -0.02), (0.1, 0.62, 0.1), "Iron", 0.03)] + [ring((0, y, 0.05), 0.055, 0.028, M("Zinc"), (0, 90, 0)) for y in (-0.22, 0.22)]
    out += [tube([(-0.2 + 0.1 * q, 0.94, -2.05), (-0.18 + 0.1 * q, 0.95, -1.1), (-0.17 + 0.1 * q, 0.99, -0.85)], [0.022, 0.024, 0.012], M(("TrimBlue", "TrimBlue", "DoorMustard", "DoorMustard")[q]), 8) for q in range(4)] + [block((0, 0.9, -1.75), (0.6, 0.1, 0.05), "Iron", 0.015)]
    return out + [blanket(lambda u, v: ((u - 0.5) * 1.25, (v - 0.5) * 1.7, -0.88), 8, 10, 0.15)]


def pylon():
    out = [block((s * (0.75 - 0.055 * k), 0, k * 0.9 + 0.45), (0.12, 0.14, 0.98), "Iron", 0.01, (0, s * -3.5, 0)) for s in (-1, 1) for k in range(10)]
    out += [block((0, 0, 0.9 * k + 0.45), (1.5 - 0.11 * k, 0.08, 0.08), "Iron", 0) for k in range(1, 10)] + [block((0, 0, 9.0), (4.2, 0.2, 0.2), "Iron", 0.03)]
    return out + [ring((s * 1.95, 0, 9.12), 0.16, 0.04, M("Zinc"), (0, 90, 0)) for s in (-1, 1)] + heap((0, 0, 0), 1.0, 3) + heap((0, 0, 9.1), 0.5)


def cabin():
    """A small house for the far side of the village."""
    out = shell(5.4, 4.6, 2.6, "WoodPale", corner="WoodLog", quoins=False) + gable(5.4, 4.6, 2.3, 2.6, "WoodPale", "ClayRoofBrown", over=0.5, trim="WoodLog") + roof_snow(5.4, 4.6, 2.3, 2.6, over=0.5)
    for x in (-1.5, 1.5):
        out += window(x, -2.3, 1.5, 1.0, 1.0, "TrimRed", box=False, curtain=None)
    return out + chimney(1.2, 0.5, 2.9, 2.0, "Stone", 1) + [block((0, -2.33, 1.15), (0.95, 0.1, 1.9), "DoorTeal", 0.03)] + heap((-2.6, -2.3, 0), 0.9, 2) + heap((2.7, -2.2, 0), 0.9, 2)


HOUSES = dict(chalet=chalet, toyworks=toyworks, igloo=igloo, observatory=observatory)
PIECES = dict(**HOUSES, pine_snow=pine_snow, snowman=snowman, snowman_spy=snowman_spy, rink=rink, sled=sled, skis=skis, cocoa_stand=cocoa_stand, fence_log=fence_log, gondola=gondola, pylon=pylon, cabin=cabin,
              nutcracker=lambda: soldier(0, 0, 0.8), snow_heap=lambda: heap((0, 0, 0), 0.9, 4))
