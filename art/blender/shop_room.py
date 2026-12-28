"""Inside the burglar shop: the shelves, the wall for the line-up, and Fingers, who runs the place. Builds the piece named by the output file."""
import math
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from clay import *
import street_kit
from street_kit import *

OUT, PICTURE = sys.argv[sys.argv.index("--") + 1:][:2]
street_kit.COLORS.update({
    "Plum": ((0.3, 0.13, 0.36), 0.7), "ClayPlum": ((0.36, 0.2, 0.5), 0.85), "ClayPlum2": ((0.42, 0.25, 0.56), 0.85), "Velvet": ((0.55, 0.09, 0.2), 0.9), "Tin": ((0.78, 0.82, 0.86), 0.3, 0.5), "Paper": ((0.96, 0.9, 0.76), 0.8),
    "ClayChart": ((0.6, 0.56, 0.52), 0.85), "Nook": ((0.62, 0.3, 0.12), 0.9, 0, 0.1), "FurGrey": ((0.5, 0.49, 0.54), 0.95), "FurLight": ((0.93, 0.9, 0.86), 0.95), "FurBlack": ((0.1, 0.09, 0.12), 0.95),
    "EyeWhite": ((1, 1, 1), 0.2), "Shine": ((1, 1, 1), 0.1, 0, 1.0), "Vest": ((0.75, 0.16, 0.2), 0.9), "Shirt": ((0.95, 0.93, 0.86), 0.9), "Visor": ((0.15, 0.62, 0.36), 0.25), "Felt": ((0.14, 0.4, 0.3), 0.95),
})
WOODS = ("Wood", "Wood", "TrimBrown")


def bar(points, r, mat, sides=10):
    return tube(points, [r] * len(points), M(mat), sides)


def planks(x0, x1, y0, y1, z, mat="Wood"):
    n = round((y1 - y0) / 0.24)
    return [block(((x0 + x1) / 2, y0 + (i + 0.5) * (y1 - y0) / n, z - 0.03), (x1 - x0, (y1 - y0) / n - 0.012, 0.06), rng.choice(WOODS), 0.008) for i in range(n)]


def panelling(x0, x1, y, z0, z1, mats=("ClayPlum", "ClayPlum2")):
    n = round((x1 - x0) / 0.42)
    k = (x1 - x0) / n
    return [block((x0 + (i + 0.5) * k, y, (z0 + z1) / 2), (k - 0.004, 0.06, z1 - z0), mats[i % 2], 0.01) for i in range(n)]


def poster(at, size, back, turn=0):
    w, h = size
    return [block(at, (w, 0.02, h), "Paper", 0.004, (0, turn, 0)), block((at[0], at[1] - 0.012, at[2] + h * 0.06), (w * 0.8, 0.01, h * 0.62), back, 0.003, (0, turn, 0)), ball((at[0], at[1] - 0.02, at[2] + h * 0.44), 0.022, M("TrimRed"), detail=10)]


def shop_shelves():
    """Nine lit nooks, three by three, 0.98 wide and 0.86 high. The first one starts at x -1.9, the lowest shelf is at z 0.55."""
    out = planks(-4.4, 4.4, -3.4, 0.4, 0) + panelling(-4.4, 4.4, 0.36, 0, 4.6) + [block((0, 0.31, 0.12), (8.8, 0.06, 0.24), "TrimBrown", 0.015), block((0, 0.3, 3.55), (8.8, 0.1, 0.12), "Gold", 0.02)]
    left, wide, high, low = -1.9, 0.98, 0.86, 0.55
    right, top = left + 3 * wide, low + 3 * high
    # the big cabinet
    out += [block(((left + right) / 2, 0.24, (low + top) / 2), (right - left, 0.08, top - low), "Plum", 0), block(((left + right) / 2, 0.02, 0.26), (right - left + 0.26, 0.62, 0.5), "TrimBrown", 0.03)]
    for i in range(3):
        x = left + (i + 0.5) * wide
        out += [block((x, -0.3, 0.27), (wide - 0.12, 0.04, 0.34), "Wood", 0.02), block((x, -0.33, 0.27), (0.22, 0.03, 0.05), "Gold", 0.012)]
        for j in range(3):
            z = low + j * high
            # an arched back that glows like a lamp is hidden above it
            out.append(plate((x, 0.19, z), [(-0.42, 0.03), (0.42, 0.03), (0.42, 0.5)] + [(a, 0.5 + b) for a, b in arc(0.42, 0, 180, 14, 0.62)] + [(-0.42, 0.5)], 0.02, "Nook"))
            out += [block((x, -0.02, z), (wide - 0.05, 0.5, 0.05), "Wood", 0.014), block((x, -0.27, z), (wide - 0.04, 0.03, 0.1), "TrimBrown", 0.012)]
            # corner brackets and a lamp in every nook
            for s in (-1, 1):
                out.append(plate((x + s * (wide / 2 - 0.05), -0.24, z + high - 0.055), [(0, 0), (-s * 0.19, 0), (-s * 0.1, -0.05), (-s * 0.04, -0.12), (0, -0.22)], 0.035, "Gold"))
            out += [drum((x, -0.12, z + high - 0.09), 0.075, 0.06, "Gold", 0.03, 20), ball((x, -0.12, z + high - 0.095), (0.05, 0.05, 0.03), M("LampGlow"), detail=14), drum((x, -0.03, z + 0.024), 0.31, 0.02, "Velvet", 0.3, 40), ring((x, -0.03, z + 0.03), 0.31, 0.012, M("Gold"), (0, 0, 0))]
    for i in range(4):
        x = left + i * wide
        out += [block((x, -0.02, (low + top) / 2), (0.08, 0.54, top - low), "TrimBrown", 0.018), block((x, -0.3, (low + top) / 2), (0.05, 0.03, top - low - 0.05), "Gold", 0.01)]
        out += [ball((x, -0.27, top + 0.2), 0.07, M("Gold"), detail=18), drum((x, -0.27, top + 0.08), 0.05, 0.08, "TrimBrown", 0.035, 16)]
    out += [block(((left + right) / 2, -0.02, top + 0.04), (right - left + 0.28, 0.64, 0.1), "TrimBrown", 0.03), block(((left + right) / 2, -0.33, top + 0.04), (right - left + 0.2, 0.03, 0.04), "Gold", 0.01)]
    # what is stored on top of it
    out += [block((-1.3, 0, top + 0.2), (0.5, 0.35, 0.24), "Cardboard", 0.012, (0, 0, 8)), block((-1.3, -0.18, top + 0.2), (0.12, 0.02, 0.24), "Paper", 0, (0, 0, 8)), drum((0.35, 0.02, top + 0.09), 0.1, 0.24, "Tin", 0.1), drum((0.6, 0.02, top + 0.09), 0.12, 0.16, "TrimRed", 0.12), bar([(-0.6, 0, top + 0.13), (0.05, 0, top + 0.13)], 0.045, "Felt", 14), bar([(-0.6, -0.1, top + 0.13), (-0.05, -0.1, top + 0.13)], 0.04, "Velvet", 14)]
    # behind the shopkeeper: a safe that is not very safe, a tool board, posters
    out += [block((-3.72, -0.05, 0.55), (0.95, 0.75, 1.1), "Iron", 0.06), block((-3.72, -0.44, 0.55), (0.78, 0.05, 0.92), "Zinc", 0.04), ring((-3.62, -0.48, 0.6), 0.11, 0.018, M("Gold"), (90, 0, 0)), ball((-3.62, -0.49, 0.6), 0.035, M("Gold"), detail=14)]
    out += [bar([(-3.62, -0.49, 0.6), (-3.62 + math.cos(a) * 0.11, -0.49, 0.6 + math.sin(a) * 0.11)], 0.012, "Gold", 8) for a in (0.5, 2.6, 4.7)]
    out += poster((-3.75, 0.31, 2.5), (0.5, 0.66), "ClothBlue", -4) + poster((-2.4, 0.31, 2.55), (0.42, 0.55), "Mustard", 5)
    out += [block((-3.05, 0.3, 1.75), (1.5, 0.04, 0.85), "Wood", 0.02)]
    for i, x in enumerate((-3.62, -3.4, -3.18)):  # spanners
        out += [bar([(x, 0.25, 1.45), (x, 0.25, 1.95)], 0.02, "Tin"), ring((x, 0.25, 2.0), 0.05, 0.016, M("Tin"), (90, 0, 0)), ball((x, 0.25, 1.44), 0.03, M("Tin"), detail=10)]
    out += [bar([(-2.85, 0.24, 1.42), (-2.85, 0.24, 1.98), (-2.78, 0.24, 2.08), (-2.7, 0.24, 2.02)], 0.024, "TrimRed"), ring((-2.5, 0.25, 1.85), 0.12, 0.012, M("Tin"), (90, 0, 0)), bar([(-2.5, 0.25, 1.73), (-2.5, 0.25, 1.45)], 0.018, "Wood")]
    # and on the right, where the price card hangs
    out += [block((2.6, 0.0, 0.5), (1.5, 0.6, 1.0), "TrimBrown", 0.03)] + poster((1.75, 0.31, 2.9), (0.44, 0.56), "Petal", 3)
    # the counter: the shopkeeper leans on it
    out += [block((-3.0, -1.02, 0.46), (1.75, 0.62, 0.92), "TrimBrown", 0.03), block((-3.0, -1.02, 0.96), (1.95, 0.78, 0.1), "Wood", 0.03), block((-3.0, -1.36, 0.88), (1.8, 0.05, 0.06), "Gold", 0.012)]
    for i in range(4):
        out += [block((-3.66 + i * 0.44, -1.345, 0.45), (0.36, 0.03, 0.66), "ClayPlum2", 0.02), plate((-3.66 + i * 0.44, -1.37, 0.45), [(0, 0.13), (0.09, 0), (0, -0.13), (-0.09, 0)], 0.016, "Gold")]
    # a till, coins and a bell
    out += [block((-2.42, -0.95, 1.13), (0.42, 0.36, 0.24), "Velvet", 0.04), block((-2.42, -0.88, 1.33), (0.36, 0.14, 0.2), "Gold", 0.04), block((-2.42, -0.962, 1.35), (0.26, 0.02, 0.1), "Paper", 0.004), bar([(-2.19, -0.95, 1.2), (-2.12, -0.95, 1.36)], 0.014, "Tin"), ball((-2.12, -0.95, 1.38), 0.03, M("Gold"), detail=12)]
    out += [drum((-2.55 + i * 0.09, -1.12 + 0.02 * j, 1.245 + 0.0 * j), 0.028, 0.02, "Paper", sides=12) for i in range(4) for j in (0, 3)]
    out += [drum((-3.62 + (i % 2) * 0.1, -1.2, 1.012 + i * 0.012), 0.04, 0.012, "Gold", sides=16) for i in range(6)]
    return out


def shop_lineup():
    """A wall with a height chart, and a low stage, 5.4 m wide."""
    out = planks(-5, 7, -4.2, 0.4, 0) + [block((1, 0.36, 2.4), (12, 0.06, 4.8), "ClayChart", 0)]
    for i in range(9):  # every 25 cm, with a thick line for each half meter
        z = 0.22 + i * 0.25
        out.append(block((1, 0.325, z), (12, 0.012, 0.04 if i % 2 == 0 else 0.014), "FurBlack", 0))
    out += [block((0, -0.5, 0.11), (6.0, 1.5, 0.2), "TrimBrown", 0.03), block((0, -1.27, 0.11), (6.0, 0.05, 0.08), "Gold", 0.012), block((0, -0.5, 0.215), (5.8, 1.36, 0.02), "Felt", 0)]
    # curtains on both sides, and lamps above
    for s in (-1, 1):
        out += [bar([(s * (3.2 + i * 0.13), 0.12 + 0.06 * (i % 2), 0.02), (s * (3.18 + i * 0.13), 0.12 + 0.06 * (i % 2), 1.2), (s * (3.12 + i * 0.12), 0.12 + 0.06 * (i % 2), 3.7)], 0.085, "Velvet", 14) for i in range(14)]
        out.append(ring((s * 3.75, 0.1, 1.15), 0.62, 0.035, M("Gold"), (0, 0, 0), (1, 0.32, 1)))
    out += [bar([(-3.1, -0.9, 3.35), (3.1, -0.9, 3.35)], 0.035, "Iron")]
    for i in range(6):
        x = -2.4 + i * 0.96
        out += [drum((x, -0.86, 3.02), 0.16, 0.24, "Iron", 0.09, 24), ball((x, -0.86, 3.03), (0.13, 0.13, 0.04), M("LampGlow"), detail=16), bar([(x, -0.88, 3.2), (x, -0.9, 3.35)], 0.02, "Iron", 8)]
    return out


def fingers():
    """The shopkeeper: a large raccoon in a waistcoat. He is 1.75 m tall and has moving parts."""
    made = {}
    body = [melt([ball((0, 0.03, 0.62), (0.36, 0.3, 0.42)), ball((0, 0.02, 0.98), (0.27, 0.22, 0.25))], M("FurGrey"), 0.02, 6, 0.5)]
    body += [melt([ball((0, 0.0, 0.66), (0.385, 0.315, 0.37)), ball((0, 0.0, 0.97), (0.3, 0.24, 0.2))], M("Vest"), 0.02, 6, 0.5), ball((0, -0.09, 0.86), (0.17, 0.215, 0.33), M("Shirt"), (6, 0, 0))]
    body += [ball((0, -0.325 + 0.02 * i, 0.72 + i * 0.12), 0.022, M("Gold"), detail=12) for i in range(3)] + [ball((s * 0.075, -0.24, 1.1), (0.08, 0.035, 0.055), M("Mustard"), (0, s * 14, 0), 16) for s in (-1, 1)] + [ball((0, -0.255, 1.1), 0.028, M("TrimRed"), detail=12)]
    body += [tube([(0.12, -0.32, 0.78), (0.2, -0.34, 0.68), (0.28, -0.24, 0.76)], [0.009] * 3, M("Gold"), 8)] + [ball((s * 0.17, -0.02, 0.17), (0.13, 0.17, 0.17), M("FurGrey"), detail=18) for s in (-1, 1)] + [ball((s * 0.17, -0.12, 0.05), (0.11, 0.19, 0.06), M("FurBlack"), detail=18) for s in (-1, 1)]
    made["Body"] = (body, (0, 0, 0))
    head = [melt([ball((0, 0, 1.36), (0.3, 0.25, 0.235)), ball((0.17, -0.03, 1.29), (0.17, 0.16, 0.13)), ball((-0.17, -0.03, 1.29), (0.17, 0.16, 0.13)), ball((0, -0.2, 1.27), (0.115, 0.15, 0.09))], M("FurGrey"), 0.016, 6, 0.5)]
    # mask, brows, snout
    head += [ball((s * 0.135, -0.165, 1.375), (0.135, 0.085, 0.085), M("FurBlack"), (0, s * 20, s * 14), 22) for s in (-1, 1)]
    head += [ball((s * 0.13, -0.165, 1.475), (0.12, 0.07, 0.038), M("FurLight"), (0, s * 16, s * 14), 18) for s in (-1, 1)] + [ball((s * 0.27, -0.1, 1.27), (0.1, 0.1, 0.075), M("FurLight"), detail=18) for s in (-1, 1)]
    head += [ball((0, -0.275, 1.26), (0.105, 0.125, 0.07), M("FurLight"), detail=22), ball((0, -0.395, 1.3), (0.046, 0.034, 0.034), M("FurBlack"), detail=16), ball((-0.012, -0.424, 1.313), (0.012, 0.006, 0.007), M("Shine"), detail=8)]
    head += [tube([(-0.075, -0.365, 1.232), (0, -0.395, 1.215), (0.095, -0.36, 1.25)], [0.007] * 3, M("FurBlack"), 8), block((0.045, -0.385, 1.213), (0.026, 0.012, 0.026), "Gold", 0.004)]
    head += [tube([(s * 0.09, -0.34, z), (s * 0.24, -0.33, z + d)], [0.0035, 0.0015], M("FurLight"), 5) for s in (-1, 1) for z, d in ((1.275, 0.03), (1.26, -0.012))]
    for s in (-1, 1):
        head += [ball((s * 0.12, -0.225, 1.385), (0.058, 0.04, 0.06), M("EyeWhite"), detail=20), ball((s * 0.112, -0.258, 1.383), (0.031, 0.014, 0.036), M("FurBlack"), detail=16), ball((s * 0.112 - 0.012, -0.271, 1.398), (0.01, 0.004, 0.011), M("Shine"), detail=8)]
        head += [melt([ball((s * 0.21, 0.03, 1.565), (0.1, 0.05, 0.115), rotation=(0, s * 24, 0))], M("FurGrey"), 0.012, 3, 0.6), ball((s * 0.212, -0.012, 1.567), (0.066, 0.03, 0.08), M("FurBlack"), (0, s * 24, 0), 16)]
    # a croupier's visor
    head += [ring((0, 0.0, 1.5), 0.262, 0.026, M("Felt"), (0, 0, 0), (1.0, 0.86, 1.3))]
    n = 18
    inner = [(math.cos(math.pi * (1 + i / n)) * 0.26, math.sin(math.pi * (1 + i / n)) * 0.225, 1.5) for i in range(n + 1)]
    outer = [(x * 1.32, y * 1.85, 1.465 - 0.02 * abs(x) * 4) for x, y, _ in inner]
    k = n + 1
    head.append(solid(inner + outer, [(i, i + 1, k + i + 1, k + i) for i in range(n)] + [(k + i, k + i + 1, i + 1, i) for i in range(n)], "Visor"))
    made["Head"] = (head, (0, 0.02, 1.16))
    for s, name in ((-1, "ArmR"), (1, "ArmL")):  # a hand leaning on the counter, a hand for talking
        arm = [melt([tube([(s * 0.27, 0, 1.02), (s * 0.42, -0.1, 0.82), (s * 0.36, -0.36, 0.86)], [0.095, 0.08, 0.06])], M("Shirt"), 0.016, 5, 0.5), ring((s * 0.365, -0.35, 0.86), 0.062, 0.018, M("Mustard"), (80, 0, s * -10))]
        arm += [ball((s * 0.355, -0.42, 0.87), (0.06, 0.07, 0.045), M("FurBlack"), detail=16)] + [tube([(s * 0.355 + d, -0.45, 0.875), (s * 0.355 + d * 1.7, -0.54, 0.87)], [0.022, 0.014], M("FurBlack"), 8) for d in (-0.035, -0.012, 0.012, 0.035)]
        made[name] = (arm, (s * 0.25, 0, 1.02))
    tail = [ball((0.28 + 0.13 * math.sin(i * 0.5), 0.3 + 0.05 * i - 0.004 * i * i, 0.35 + i * 0.105), (0.13 + 0.05 * math.sin(i * 0.42), 0.13 + 0.05 * math.sin(i * 0.42), 0.085), M("FurBlack" if i % 2 else "FurGrey"), (0, 12, 0), 18) for i in range(8)]
    made["Tail"] = (tail, (0.25, 0.25, 0.35))
    return made


name = os.path.splitext(os.path.basename(OUT))[0]
reset()
if name == "fingers":
    for part, (pieces, at) in fingers().items():
        pivot(join(pieces, part), at)
    export(OUT)
    preview(PICTURE, (0, 0, 0.95), 5.0, 22, 0.35)
else:
    pivot(join(globals()[name](), name.title().replace("_", "")), (0, 0, 0))
    export(OUT)
    preview(PICTURE, (-0.5, 0, 1.7), 12, 6, 0.4)
