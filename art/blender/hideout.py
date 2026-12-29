"""The hideout under the truck garage, where the burglar gets dressed: a turntable, a three-part mirror, shelves, a clothes rail and a work bench.
The hats, shoes and dyes are put in by main/hideout_room.gd, and the glass of the mirror too. Look for the numbers there."""
import math
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from clay import *
import street_kit
from street_kit import *

OUT, PICTURE = sys.argv[sys.argv.index("--") + 1:][:2]
street_kit.COLORS.update({
    "ClayWall": ((0.86, 0.72, 0.52), 0.9), "ClaySea": ((0.16, 0.42, 0.42), 0.85), "ClaySea2": ((0.2, 0.48, 0.47), 0.85), "Tin": ((0.78, 0.82, 0.86), 0.3, 0.5), "Paper": ((0.96, 0.9, 0.76), 0.8),
    "Velvet": ((0.55, 0.09, 0.2), 0.9), "ClothMoss": ((0.33, 0.42, 0.22), 0.95), "ClothInk": ((0.09, 0.1, 0.17), 0.95), "ClothSun": ((0.92, 0.62, 0.14), 0.95), "ClothPlum": ((0.4, 0.2, 0.5), 0.95), "BulbWarm": ((1, 0.86, 0.58), 0.3, 0, 6),
    "Night": ((0.12, 0.2, 0.42), 0.3, 0, 0.6), "Moon": ((1, 0.96, 0.8), 0.4, 0, 2.6), "StringRed": ((0.82, 0.16, 0.14), 0.8), "Cork": ((0.62, 0.42, 0.24), 0.95),
})
WOODS = ("Wood", "Wood", "TrimBrown")


def bar(points, r, mat, sides=10):
    return tube(points, [r] * len(points), M(mat), sides)


def floor():
    out = []
    for i in range(33):
        y = -5.8 + (i + 0.5) * 0.25
        cut = rng.uniform(-2, 2)
        for a, b in ((-4.6, cut), (cut, 4.6)):
            out.append(block(((a + b) / 2, y, -0.03), (b - a - 0.012, 0.238, 0.06), rng.choice(WOODS), 0.008))
    # a round rug, plaited in rings
    for i, mat in enumerate(("ClothSun", "ClothRed", "ClothWhite", "ClothRed", "ClothInk", "ClothSun")):
        out.append(ring((0, -0.35, 0.012), 0.72 + i * 0.105, 0.052, M(mat), (0, 0, 0), (1, 1, 0.42)))
    return out


def walls():
    out = []
    for i in range(22):
        x = -4.6 + (i + 0.5) * 9.2 / 22
        out.append(block((x, 2.3, 0.6), (9.2 / 22 - 0.006, 0.07, 1.2), ("ClaySea", "ClaySea2")[i % 2], 0.012))
    out += [block((0, 2.33, 2.3), (9.2, 0.06, 2.3), "ClayWall", 0), block((0, 2.25, 1.24), (9.2, 0.1, 0.09), "TrimBrown", 0.02), block((0, 2.24, 0.1), (9.2, 0.08, 0.2), "TrimBrown", 0.02)]
    # where the plaster fell off
    for cx, cz, wide, high in ((-2.62, 2.72, 5, 5), (2.95, 2.9, 4, 4)):
        for r in range(high):
            for c in range(wide):
                if abs(c - (wide - 1) / 2) + abs(r - (high - 1) / 2) > (wide + high) / 3.4:
                    continue
                out.append(block((cx + (c - wide / 2) * 0.235 + 0.115 * (r % 2), 2.285, cz + (r - high / 2) * 0.1), (0.22, 0.05, 0.085), rng.choice(("Brick", "BrickDark", "BrickPale")), 0.012))
    for s in (-1, 1):
        out += [block((s * 4.6, -1.7, 1.75), (0.07, 8.2, 3.5), "ClayWall", 0), block((s * 4.55, -1.7, 0.6), (0.06, 8.2, 1.2), "ClaySea", 0.01), block((s * 4.5, -1.7, 1.24), (0.1, 8.2, 0.09), "TrimBrown", 0.02)]
    out += [block((0, -5.8, 1.75), (9.2, 0.07, 3.5), "ClayWall", 0), block((0, -5.74, 0.6), (9.2, 0.06, 1.2), "ClaySea2", 0.01)]
    # beams with rope around them
    for y in (1.6, -0.6, -2.8):
        out.append(block((0, y, 3.32), (9.2, 0.24, 0.26), "TrimBrown", 0.04))
    for x in (-2.95, 2.75):
        out.append(block((x, 1.7, 1.7), (0.2, 0.2, 3.4), "TrimBrown", 0.04))
        out += [ring((x, 1.7, 1.95 + i * 0.035), 0.135, 0.02, M("Rope")) for i in range(5)]
    # the way in, seen in the mirror
    out += [block((0.9, -5.7, 1.05), (1.0, 0.08, 2.1), "DoorTeal", 0.03), block((0.9, -5.7, 2.16), (1.2, 0.12, 0.12), "TrimBrown", 0.02), ball((0.56, -5.62, 1.0), 0.05, M("Gold"))]
    return out


def moon_window():
    """A round hatch just under the ceiling, with the moon in it."""
    x, y, z = 1.62, 2.24, 2.62
    out = [drum((x, y, z), 0.4, 0.04, "Night"), ring((x, y - 0.03, z), 0.42, 0.055, M("TrimBrown"), (90, 0, 0)), ball((x + 0.12, y - 0.03, z + 0.1), (0.13, 0.02, 0.13), M("Moon"))]
    out[0].rotation_euler = (math.radians(90), 0, 0)
    out += [bar([(x - 0.4, y - 0.05, z), (x + 0.4, y - 0.05, z)], 0.018, "TrimBrown"), bar([(x, y - 0.05, z - 0.4), (x, y - 0.05, z + 0.4)], 0.018, "TrimBrown")]
    out += [ball((x + a, y - 0.03, z + b), 0.012, M("Moon"), detail=8) for a, b in ((-0.2, 0.2), (-0.26, -0.1), (-0.1, -0.22), (0.2, -0.18), (-0.08, 0.1))]
    return out


def turntable():
    out = [drum((0, 0, 0.06), 0.72, 0.12, "TrimBrown", 0.7, 56), drum((0, 0, 0.14), 0.64, 0.05, "Wood", 0.64, 56), ring((0, 0, 0.125), 0.68, 0.022, M("Gold")), ring((0, 0, 0.165), 0.55, 0.008, M("ClothSun"))]
    for i in range(20):
        a = math.tau * (i + 0.5) / 20
        out.append(ball((math.cos(a) * 0.715, math.sin(a) * 0.715, 0.062), 0.026, M("BulbWarm"), detail=10))
    # a chalk mark that says where to stand
    out += [block((s * 0.115, -0.02, 0.167), (0.07, 0.2, 0.004), "Paper", 0.002) for s in (-1, 1)]
    return out


def mirror():
    """Glass: middle 0.98 x 2.02 at (0, 1.2), sides 0.62 x 1.86 turned 32 degrees. All of them stand 0.16 above the floor."""
    out = []
    def frame(at, turn, w, h, crest):
        parts = [block((0, 0.035, h / 2), (w + 0.1, 0.04, h + 0.1), "TrimBrown", 0.01)]
        for s in (-1, 1):
            parts += [block((s * (w / 2 + 0.045), 0, h / 2), (0.09, 0.09, h + 0.18), "Gold", 0.025), ball((s * (w / 2 + 0.045), 0, h + 0.13), 0.055, M("Gold"), detail=16)]
        parts += [block((0, 0, -0.045), (w, 0.09, 0.09), "Gold", 0.025), block((0, 0, h + 0.045), (w, 0.09, 0.09), "Gold", 0.025)]
        if crest:
            parts += [plate((0, 0, h + 0.09), [(-w / 2, 0), (w / 2, 0), (w / 2 - 0.1, 0.05)] + [(a, 0.05 + b) for a, b in arc(w / 2 - 0.16, 0, 180, 14, 0.55)] + [(-w / 2 + 0.1, 0.05)], 0.07, "Gold"), ball((0, -0.045, h + 0.21), (0.12, 0.03, 0.08), M("Velvet"))]
            for i in range(7):
                z = 0.24 + i * (h - 0.48) / 6
                parts += [ball((s * (w / 2 + 0.045), -0.055, z), 0.036, M("BulbWarm"), detail=12) for s in (-1, 1)]
        for p in parts:
            p.matrix_world = Matrix.Translation(at) @ Matrix.Rotation(math.radians(turn), 4, "Z") @ p.matrix_world
        return parts
    out += frame((0, 1.2, 0.16), 0, 0.98, 2.02, True)
    k = math.radians(32)
    for s in (-1, 1):
        x = s * (0.58 + math.cos(k) * 0.4)
        out += frame((x, 1.2 - math.sin(k) * 0.4, 0.16), -s * 32, 0.62, 1.86, False)
    out += [block((0, 1.22, 0.05), (1.3, 0.3, 0.1), "TrimBrown", 0.03)]
    return out


def shelves():
    """Boards at 0.42, 0.9, 1.4 and 1.92, 1.05 wide, in the middle x -2.02, y 1.62."""
    x, y = -2.02, 1.62
    out = [block((x + s * 0.56, y, 1.16), (0.06, 0.42, 2.32), "TrimBrown", 0.015) for s in (-1, 1)] + [block((x, y + 0.2, 1.16), (1.1, 0.03, 2.3), "ClothInk", 0)]
    for z in (0.42, 0.9, 1.4, 1.92):
        out += [block((x, y, z - 0.025), (1.08, 0.44, 0.05), "Wood", 0.012), block((x, y - 0.22, z - 0.03), (1.08, 0.02, 0.07), "Gold", 0.008)]
    out += [block((x, y, 2.33), (1.26, 0.5, 0.07), "TrimBrown", 0.02), block((x, y, 0.06), (1.2, 0.46, 0.12), "TrimBrown", 0.02)]
    # on top: a hat box, a suitcase and a goose that watches
    out += [drum((x - 0.34, y, 2.47), 0.2, 0.2, "PaperPink", 0.2), drum((x - 0.34, y, 2.58), 0.215, 0.05, "Velvet", 0.215), block((x + 0.18, y, 2.46), (0.56, 0.3, 0.2), "Cork", 0.04), bar([(x + 0.08, y - 0.02, 2.56), (x + 0.1, y - 0.02, 2.61), (x + 0.26, y - 0.02, 2.61), (x + 0.28, y - 0.02, 2.56)], 0.015, "TrimBrown")]
    out += [block((x + 0.18 + s * 0.16, y - 0.155, 2.46), (0.035, 0.012, 0.2), "TrimBrown", 0.004) for s in (-1, 1)]
    # boxes at the bottom
    out += [block((x - 0.27, y, 0.22), (0.42, 0.34, 0.2), "Cardboard", 0.012), block((x + 0.22, y, 0.2), (0.44, 0.34, 0.16), "PaperBlue", 0.012), block((x + 0.22, y, 0.29), (0.46, 0.36, 0.04), "PaperCream", 0.01)]
    return out


def clothes_rail():
    """Sweaters on hangers."""
    x0, x1, y, z = 1.42, 2.62, 1.55, 1.78
    out = [bar([(x, y, 0.06), (x, y, z)], 0.022, "Tin", 14) for x in (x0, x1)] + [bar([(x0 - 0.1, y, z), (x1 + 0.1, y, z)], 0.022, "Tin", 14)] + [bar([(x, y - 0.24, 0.05), (x, y + 0.24, 0.05)], 0.024, "Tin", 12) for x in (x0, x1)]
    for i, mats in enumerate((("ClothInk", "ClothWhite"), ("ClothRed", "ClothWhite"), ("ClothSun", "ClothInk"), ("ClothMoss", "ClothSun"), ("ClothPlum", "ClothSun"))):
        x = x0 + 0.2 + i * 0.2
        turn = rng.uniform(-9, 9)
        out += [bar([(x, y, z + 0.02), (x, y + 0.02, z - 0.04), (x, y, z - 0.09)], 0.008, "Tin", 8)]
        # a sweater seen from the side: five bands, wider at the shoulders
        for b in range(6):
            w = (0.42, 0.44, 0.4, 0.38, 0.38, 0.39)[b]
            out.append(block((x, y, z - 0.16 - b * 0.105), (0.085, w, 0.105), mats[b % 2], 0.03, (0, 0, turn)))
        for s in (-1, 1):
            out.append(tube([(x, y + s * 0.19, z - 0.15), (x + 0.02, y + s * 0.28, z - 0.32), (x + 0.03, y + s * 0.27, z - 0.58)], [0.052, 0.05, 0.043], M(mats[0]), 12))
    return out


def bench():
    """The work bench on the right: a sewing machine, scissors, yarn. Top at 0.86."""
    x, y = 3.45, 0.75
    out = [block((x, y, 0.83), (1.0, 1.7, 0.07), "Wood", 0.02)] + [block((x + a * 0.4, y + b * 0.74, 0.4), (0.09, 0.09, 0.8), "TrimBrown", 0.015) for a in (-1, 1) for b in (-1, 1)]
    out += [block((x, y - 0.1, 0.92), (0.24, 0.52, 0.09), "Iron", 0.03), block((x, y + 0.1, 1.1), (0.13, 0.12, 0.34), "Iron", 0.04), block((x, y - 0.1, 1.26), (0.14, 0.52, 0.13), "Iron", 0.05), bar([(x, y - 0.3, 1.2), (x, y - 0.3, 0.98)], 0.014, "Tin"), drum((x, y + 0.19, 1.25), 0.09, 0.04, "Gold")]
    out += [ball((x - 0.2 + i * 0.14, y + 0.6 - (i % 2) * 0.12, 0.95), 0.085, M(m), detail=18) for i, m in enumerate(("ClothRed", "ClothSun", "ClothPlum"))]
    return out


def on_the_wall():
    """The plan: photos and red string. And a lamp cord with bulbs from beam to beam."""
    out = [block((-3.72, 2.24, 1.95), (0.95, 0.04, 0.8), "Cork", 0.01), block((-3.72, 2.23, 2.36), (1.03, 0.06, 0.05), "TrimBrown", 0.01), block((-3.72, 2.23, 1.54), (1.03, 0.06, 0.05), "TrimBrown", 0.01)]
    spots = [(-4.0, 2.18), (-3.7, 2.1), (-3.42, 2.22), (-3.92, 1.76), (-3.52, 1.78)]
    for i, (a, b) in enumerate(spots):
        out += [block((a, 2.21, b), (0.18, 0.012, 0.2), "Paper", 0.003, (0, rng.uniform(-8, 8), 0)), block((a, 2.2, b + 0.02), (0.14, 0.01, 0.12), ("ClothBlue", "ClothMoss", "Petal", "ClothSun", "Lilac")[i], 0)]
    out += [bar([(spots[i][0], 2.185, spots[i][1] + 0.09), (spots[j][0], 2.185, spots[j][1] + 0.09)], 0.005, "StringRed", 6) for i, j in ((0, 1), (1, 2), (1, 3), (2, 4), (3, 4))]
    points = [(-4.5 + i * 0.36, 1.45, 3.16 - 0.24 * abs(math.sin(i * math.pi / 6.25))) for i in range(26)]
    out.append(bar(points, 0.01, "Rubber", 6))
    for p in points[1::2]:
        out += [drum((p[0], p[1], p[2] - 0.035), 0.022, 0.05, "Iron", 0.016, 12), ball((p[0], p[1], p[2] - 0.085), (0.036, 0.036, 0.045), M("BulbWarm"), detail=12)]
    return out


def hideout():
    return floor() + walls() + moon_window() + turntable() + mirror() + shelves() + clothes_rail() + bench() + on_the_wall()


name = os.path.splitext(os.path.basename(OUT))[0]
reset()
pivot(join(globals()[name](), name.title().replace("_", "")), (0, 0, 0))
export(OUT)
preview(PICTURE, (0, 0, 1.15), 6.2, 4, 0.5)
