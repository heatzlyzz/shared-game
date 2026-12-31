"""Things for those who look twice: a road sign that is too hot, a crate somebody lives in, and far too much cake."""
from street_kit import *

COLORS.update({
    "Violet Paint": ((0.36, 0.13, 0.74), 0.5), "Violet Dark": ((0.13, 0.05, 0.3), 0.6), "Violet Light": ((0.66, 0.45, 1.0), 0.5), "Bone White": ((0.95, 0.92, 0.99), 0.6), "Night Ink": ((0.05, 0.03, 0.1), 0.7),
    "Icing": ((0.98, 0.94, 0.95), 0.6), "Icing Pink": ((0.95, 0.55, 0.68), 0.6), "Sponge": ((0.9, 0.68, 0.38), 0.9), "Berry": ((0.8, 0.1, 0.18), 0.4), "CrateWood": ((0.62, 0.42, 0.24), 0.85), "CrateWood2": ((0.72, 0.5, 0.3), 0.85), "CrateWood3": ((0.52, 0.34, 0.19), 0.85),
})


def bone(start, end, thick):
    start, end = Vector(start), Vector(end)
    way = (end - start).normalized()
    side = way.cross(Vector((0, 1, 0))).normalized()
    knobs = [ball(at + side * s * thick * 1.05 + out * thick * 0.3, thick * 1.25, detail=12) for at, out in ((start, -way), (end, way)) for s in (-1, 1)]
    return melt(knobs + [tube([start, end], [thick, thick], sides=12)], M("Bone White"), thick * 0.24, 4, 0.3)


def emblem(at=(0, 0, 0), size=1.0):
    """Our own skull for HEAT_CAUTION, of the same family as the one on his vest: round, gap-toothed, a little lopsided, with a lick of fire on top. Faces -Y, about 2 wide."""
    out = [bone((-s * 0.74, 0.12, -0.6), (s * 0.78, 0.12, 0.56 + 0.05 * s), 0.12) for s in (1, -1)]
    out += [melt([ball((0, 0, 0.14), (0.62, 0.3, 0.54)), ball((0.02, -0.02, -0.38), (0.36, 0.24, 0.24))], M("Bone White"), 0.035, 5, 0.3)]
    for s in (-1, 1):  # two hollows, one bigger than the other
        out.append(ball((s * 0.24, -0.215, 0.08), (0.19 + 0.015 * s, 0.075, 0.17), M("Violet Dark"), (0, s * -16, 0), 16))
    out.append(ball((0.0, -0.285, -0.17), (0.065, 0.05, 0.085), M("Violet Dark"), detail=10))
    out += [block((x, -0.225, -0.47), (0.03, 0.09, 0.2), "Violet Dark", 0.01, (0, x * 20, 0)) for x in (-0.15, 0.0, 0.17)]
    for x, tall, tip, mat in ((-0.24, 0.42, -0.1, "Violet Paint"), (0.2, 0.46, 0.12, "Violet Paint"), (-0.02, 0.66, -0.05, "Violet Light")):
        out.append(tube([(x, 0.1, 0.5), (x - tip * 0.6, 0.1, 0.62 + tall * 0.3), (x + tip, 0.1, 0.6 + tall)], [0.17, 0.13, 0.008], M(mat), 10))
    obj = join(out)
    pivot(obj, (0, 0, 0))
    obj.scale = (size,) * 3
    obj.location = at
    select(obj)
    bpy.ops.object.transform_apply()
    return [obj]


def heat_skull():
    return emblem()


def heat_sign():
    """A warning sign that means it. The words on the lower board are written in the game."""
    out = [drum((0, 0, 0), 0.045, 2.75, "Zinc", 0.04, 12), drum((0, 0, 0), 0.13, 0.07, "Iron", 0.09, 12), ball((0, 0, 2.77), 0.055, M("Zinc"), detail=10)]
    for wide, y, mat in ((0.94, -0.05, "Bone White"), (0.86, -0.062, "Night Ink"), (0.79, -0.072, "Violet Paint")):
        out.append(block((0, y, 2.1), (wide, 0.03, wide), mat, 0.012, (0, 45, 0)))
    out.append(block((0, -0.03, 2.1), (0.9, 0.02, 0.9), "Zinc", 0.01, (0, 45, 0)))
    out += emblem((0, -0.11, 2.06), 0.32)
    out += [block((0, -0.06, 1.33), (0.98, 0.03, 0.3), "Bone White", 0.02, (0, 2, 0)), block((0, -0.07, 1.33), (0.92, 0.03, 0.245), "Night Ink", 0.015, (0, 2, 0))]
    out += [ball((x, -0.09, z), 0.02, M("Zinc"), detail=8) for x, z in ((0, 2.63), (0, 1.57), (0.53, 2.1), (-0.53, 2.1), (-0.42, 1.345), (0.42, 1.315))]
    # scorched at one corner, and one screw has given up
    return out + [block((0.41, -0.08, 2.02), (0.1, 0.018, 0.16), "Night Ink", 0.01, (0, 40, 0)), ring((0, 0, 1.75), 0.06, 0.02, M("Iron")), ring((0, 0, 1.36), 0.06, 0.02, M("Iron"))]


def makers_crate():
    """Delivered long ago. There is light inside, and somebody has made a tiny door."""
    out, wood = [], ("CrateWood", "CrateWood2", "CrateWood3")
    out.append(block((0, 0, 0.44), (1.0, 0.72, 0.8), "WindowGlow", 0.0))
    for k in range(5):
        z = 0.12 + k * 0.165
        for s in (-1, 1):
            out.append(block((rng.uniform(-0.01, 0.01), s * 0.39, z), (1.1, 0.045, 0.145), wood[(k + s) % 3], 0.012, (0, rng.uniform(-1, 1), 0)))
            out.append(block((s * 0.53, 0, z), (0.045, 0.76, 0.145), wood[(k * 2 + s) % 3], 0.012, (rng.uniform(-1, 1), 0, 0)))
    for x in (-1, 1):
        for y in (-1, 1):
            out.append(block((x * 0.51, y * 0.425, 0.44), (0.12, 0.04, 0.86), "CrateWood3", 0.012))
            out += [ball((x * 0.51, y * 0.45, z), 0.016, M("Iron"), detail=6) for z in (0.12, 0.28, 0.61, 0.77)]
    out += [block((0, 0, 0.03), (1.12, 0.8, 0.06), "CrateWood3", 0.01), block((-0.12, -0.42, 0.56), (0.62, 0.012, 0.37), "PaperCream", 0.004, (0, 2.5, 0))]
    # the tiny door, with a step, a knob and a mat's worth of light under it
    out += [block((0.36, -0.42, 0.2), (0.21, 0.02, 0.33), "WindowGlow", 0), block((0.36, -0.428, 0.215), (0.19, 0.03, 0.3), "DoorPurple", 0.012), ball((0.42, -0.455, 0.2), 0.016, M("Gold"), detail=8), block((0.36, -0.5, 0.03), (0.24, 0.13, 0.05), "Stone", 0.015)]
    out += [block((0.36, -0.432, 0.385), (0.25, 0.035, 0.03), "TrimWhite", 0.006)] + [block((0.36 + s * 0.112, -0.432, 0.2), (0.028, 0.035, 0.34), "TrimWhite", 0.006) for s in (-1, 1)]
    return out


def crate_lid():
    """Lies on the crate and jumps when somebody knocks. The origin is its hinge at the back."""
    return [block((0, -0.41 + (k - 2) * 0.165, 0.02), (1.16, 0.15, 0.04), ("CrateWood2", "CrateWood", "CrateWood3")[k % 3], 0.012, (0, 0, rng.uniform(-1, 1))) for k in range(5)] + [block((x, -0.41, 0.05), (0.1, 0.8, 0.03), "CrateWood3", 0.01) for x in (-0.42, 0.42)] + [tube([(-0.24, -0.16, 0.02), (-0.24, -0.16, 0.38)], [0.045, 0.05], M("Zinc"), 8), lathe((-0.24, -0.16, 0.36), [(0.09, 0.0), (0.09, 0.02), (0.0, 0.08)], "Zinc", 10)]  # with a stove pipe


def big_cake():
    """Three floors, candles, and a key baked into the top by mistake."""
    out = [lathe((0, 0, 0), [(0.0, 0.0), (0.72, 0.0), (0.78, 0.05), (0.72, 0.05), (0.0, 0.04)], "Trim", 32)]
    base = 0.05
    for i, (r, h) in enumerate(((0.6, 0.36), (0.42, 0.32), (0.25, 0.28))):
        out += [drum((0, 0, base), r - 0.012, h - 0.05, "Sponge", sides=30), drum((0, 0, base + h * 0.35), r, h * 0.14, "Icing Pink", sides=30)]
        n = 14 - i * 3
        out.append(lathe((0, 0, base), [(r + 0.02, h - 0.12), (r + 0.03, h - 0.04), (r - 0.02, h), (0.0, h)], ("Icing", "Icing Pink", "Icing")[i], 30))
        for k in range(n):
            a = math.tau * k / n
            out.append(tube([(math.cos(a) * (r + 0.012), math.sin(a) * (r + 0.012), base + h - 0.08), (math.cos(a) * (r + 0.02), math.sin(a) * (r + 0.02), base + h - 0.15 - 0.05 * (k * 5 % 3))], [0.045, 0.035], M(("Icing", "Icing Pink", "Icing")[i]), 6))
        if i < 2:
            out += [ball((math.cos(a) * (r - 0.08), math.sin(a) * (r - 0.08), base + h + 0.025), 0.045, M("Berry"), detail=8) for a in [math.tau * (k + 0.5) / (9 - i * 2) for k in range(9 - i * 2)]]
        base += h
    for k in range(5):
        a = math.tau * k / 5 + 0.3
        x, y = math.cos(a) * 0.16, math.sin(a) * 0.16
        out += [drum((x, y, base), 0.022, 0.17, ("TrimCandy", "SkiBlue")[k % 2], sides=8), lathe((x, y, base + 0.175), [(0.0, 0.0), (0.022, 0.03), (0.014, 0.065), (0.0, 0.1)], "LampGlow", 7)]
    return out + [ring((0.0, 0.0, base + 0.13), 0.06, 0.02, M("Gold"), (90, 0, 25)), block((0, 0, base + 0.03), (0.035, 0.035, 0.12), "Gold", 0.006)]


def napkin():
    """A checked napkin that works as a parachute. Everything on it hangs from 0, 0, 0."""
    n, verts, faces, names = 12, [], [], []
    for i in range(n + 1):
        for j in range(n + 1):
            x, y = (i / n - 0.5) * 2, (j / n - 0.5) * 2
            d = min(1.45, math.hypot(x, y))
            verts.append((x * 0.98, y * 0.98, 1.95 - 0.36 * d ** 2 + 0.05 * math.sin(math.atan2(y, x) * 6) * d))
    for i in range(n):
        for j in range(n):
            faces.append((i * (n + 1) + j, (i + 1) * (n + 1) + j, (i + 1) * (n + 1) + j + 1, i * (n + 1) + j + 1))
            names.append("TrimRed" if (i // 2 + j // 2) % 2 else "TrimWhite")
    out = [solid(verts + [(x, y, z - 0.02) for x, y, z in verts], faces + [tuple(k + len(verts) for k in f[::-1]) for f in faces], names * 2)]
    return out + [tube([(sx * 0.96, sy * 0.96, 1.25), (sx * 0.1, sy * 0.1, 0.0)], [0.012, 0.012], M("Rope"), 5) for sx in (-1, 1) for sy in (-1, 1)]


PIECES = dict(heat_sign=heat_sign, heat_skull=heat_skull, makers_crate=makers_crate, crate_lid=crate_lid, big_cake=big_cake, napkin=napkin)
