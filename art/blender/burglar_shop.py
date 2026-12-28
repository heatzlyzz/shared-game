"""The burglar shop on the street, the ladder, and everything it sells. Builds the piece named by the output file."""
import math
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from clay import *
import street_kit
from street_kit import *

OUT, PICTURE = sys.argv[sys.argv.index("--") + 1:][:2]
street_kit.COLORS.update({
    "Rubber": ((0.09, 0.09, 0.11), 0.8), "Lime": ((0.45, 1.0, 0.4), 0.2, 0, 1.6), "Tin": ((0.78, 0.82, 0.86), 0.3, 0.5), "Plum": ((0.36, 0.17, 0.4), 0.7),
    "Rose": ((0.95, 0.5, 0.62), 0.4), "Bone": ((0.96, 0.9, 0.76), 0.7), "Velvet": ((0.6, 0.1, 0.2), 0.9),
    "ShopGlow": ((1.0, 0.66, 0.3), 0.7, 0, 0.6), "NeonRed": ((1.0, 0.16, 0.14), 0.3, 0, 4.0), "NeonGold": ((1.0, 0.7, 0.2), 0.3, 0, 4.0), "NeonRose": ((1.0, 0.35, 0.65), 0.3, 0, 3.5),
})


def bar(points, r, mat, sides=10):
    return tube(points, [r] * len(points), M(mat), sides)


def ladder():
    """3.6 m tall, foot at the origin, standing straight up. The climbing side faces -Y."""
    out = []
    for s in (-1, 1):
        out += [block((s * 0.21, 0, 1.8), (0.06, 0.085, 3.52), "Wood", 0.016), block((s * 0.21, 0, 0.05), (0.085, 0.115, 0.1), "Rubber", 0.02), block((s * 0.21, 0, 3.53), (0.075, 0.1, 0.14), "TrimRed", 0.02)]
        out += [block((s * 0.21, 0, z), (0.07, 0.095, 0.035), "DoorMustard", 0.008) for z in (0.75, 2.75)]
    for i in range(11):
        z = 0.3 + i * 0.31
        out.append(bar([(-0.23, 0, z), (0, 0.004, z - 0.004), (0.23, 0, z)], 0.021, "Wood"))
        out += [ball((s * 0.245, 0, z), (0.012, 0.018, 0.018), M("Tin"), detail=8) for s in (-1, 1)]
    return out


def oil_can():
    out = [lathe((0, 0, 0), [(0, 0), (0.15, 0), (0.158, 0.012), (0.15, 0.03), (0.15, 0.13), (0.142, 0.15), (0.06, 0.225), (0.045, 0.235), (0.045, 0.27), (0.03, 0.28), (0, 0.28)], "TrimRed", 40),
           lathe((0, 0, 0), [(0.152, 0.05), (0.156, 0.055), (0.156, 0.105), (0.152, 0.11)], "DoorMustard", 40), ring((0, 0, 0.018), 0.153, 0.01, M("Tin")), ring((0, 0, 0.14), 0.146, 0.008, M("Tin"))]
    out += [tube([(0.02, 0, 0.27), (0.07, 0, 0.36), (0.2, 0, 0.44), (0.29, 0, 0.45)], [0.026, 0.02, 0.013, 0.009], M("Tin"), 14), bar([(-0.14, 0, 0.06), (-0.25, 0, 0.1), (-0.25, 0, 0.23), (-0.1, 0, 0.23), (-0.04, 0, 0.25)], 0.014, "Tin")]
    drop = lathe((0.3, 0, 0.36), [(0, 0), (0.016, 0.006), (0.021, 0.02), (0.013, 0.04), (0.004, 0.06), (0, 0.068)], "Mustard", 16)
    return out + [drop, ball((0, -0.156, 0.08), (0.024, 0.006, 0.024), M("Iron"), detail=12)]


def stethoscope():
    out = [bar([(0, 0.0, 0.3), (0.02, -0.02, 0.2), (0.12, -0.05, 0.1), (0.24, -0.04, 0.045), (0.3, 0.05, 0.03), (0.2, 0.15, 0.03), (0.05, 0.13, 0.03), (-0.08, 0.02, 0.03), (-0.14, -0.1, 0.05)], 0.0145, "TrimBlue", 12)]
    for s in (-1, 1):
        out += [bar([(0, 0, 0.29), (s * 0.05, 0, 0.35), (s * 0.12, 0, 0.45), (s * 0.115, 0, 0.55), (s * 0.06, 0, 0.6)], 0.011, "Tin"), ball((s * 0.05, 0, 0.605), (0.024, 0.02, 0.02), M("Rubber"), detail=12)]
    out += [drum((0, 0, 0.262), 0.024, 0.06, "Tin"), drum((-0.17, -0.13, 0.0), 0.075, 0.03, "Tin"), drum((-0.17, -0.13, 0.028), 0.066, 0.012, "Bone"), ring((-0.17, -0.13, 0.032), 0.071, 0.009, M("TrimRed")), ball((-0.17, -0.13, 0.05), (0.02, 0.02, 0.016), M("Tin"), detail=12)]
    return out


def treats():
    out = [lathe((0, 0, 0), [(0, 0), (0.14, 0), (0.165, 0.04), (0.17, 0.2), (0.155, 0.32), (0.165, 0.4), (0.15, 0.4), (0.14, 0.33), (0, 0.33)], "Rope", 40), ring((0, 0, 0.335), 0.158, 0.012, M("TrimRed"))]
    def bone(at, turn, k=1.0):
        parts = [ball((x * 0.07, z * 0.02, 0), 0.027, M("Bone"), detail=14) for x in (-1, 1) for z in (-1, 1)] + [bar([(-0.07, 0, 0), (0.07, 0, 0)], 0.02, "Bone")]
        one = join(parts)
        pivot(one, (0, 0, 0))
        one.scale = (k, k, k)
        one.rotation_euler = [math.radians(a) for a in turn]
        one.location = at
        return one
    out += [bone(*b) for b in (((0.02, 0, 0.42), (0, 60, 20)), ((-0.07, 0.03, 0.42), (30, 75, 80)), ((0.08, 0.03, 0.4), (10, -50, -30)), ((-0.02, -0.06, 0.41), (0, 85, 130)), ((0.24, -0.1, 0.027), (90, 0, 30)), ((-0.21, -0.13, 0.027), (90, 0, -50)))]
    out += [ball((0, -0.168, 0.17), (0.05, 0.012, 0.043), M("ClayRoofRed"), detail=16)] + [ball((x, -0.166, z), (0.019, 0.012, 0.024), M("ClayRoofRed"), detail=12) for x, z in ((-0.056, 0.216), (-0.02, 0.24), (0.02, 0.24), (0.056, 0.216))]
    return out


def goggles():
    """Three glowing eyes on a leather strap."""
    out = [ring((0, 0.1, 0.17), 0.17, 0.022, M("TrimBrown"), (0, 0, 0), (1, 1.0, 1.5)), block((0, -0.075, 0.17), (0.3, 0.06, 0.11), "Rubber", 0.025)]
    for x, z, r in ((-0.085, 0.17, 0.06), (0.085, 0.17, 0.06), (0, 0.255, 0.038)):
        parts = [drum((0, 0, 0), r, 0.13, "Iron", r * 0.88), ring((0, 0, 0.13), r * 0.9, 0.011, M("Gold")), ring((0, 0, 0.05), r * 0.99, 0.008, M("Tin")), ball((0, 0, 0.125), (r * 0.8, r * 0.8, 0.016), M("Lime"), detail=20), ball((-r * 0.3, -r * -0.3, 0.139), (r * 0.17, r * 0.17, 0.004), M("White"), detail=8)]
        one = join(parts)
        pivot(one, (0, 0, 0))
        one.rotation_euler = (math.radians(90), 0, 0)
        one.location = (x, -0.09, z)
        out.append(one)
    return out + [block((0.166, -0.01, 0.17), (0.02, 0.05, 0.05), "Gold", 0.006), block((-0.166, -0.01, 0.17), (0.02, 0.05, 0.05), "Gold", 0.006), drum((0.05, -0.08, 0.225), 0.012, 0.03, "TrimRed")]


def claw():
    """A grabber: trigger below, two padded fingers on top. It leans a little."""
    out = [bar([(0, 0, 0.13), (0, 0, 0.62)], 0.017, "Tin", 14), bar([(0, 0, 0.02), (0, 0.004, 0.17)], 0.032, "TrimRed", 14), block((0, 0, 0.18), (0.065, 0.065, 0.05), "Rubber", 0.012),
           bar([(0, -0.02, 0.17), (0, -0.09, 0.15), (0, -0.1, 0.05), (0, -0.06, 0.02)], 0.011, "DoorMustard"), block((0, 0, 0.62), (0.1, 0.045, 0.06), "DoorMustard", 0.014), ball((0, -0.026, 0.62), 0.016, M("Iron"), detail=10)]
    for s in (-1, 1):
        out += [bar([(s * 0.03, 0, 0.64), (s * 0.125, 0, 0.7), (s * 0.12, 0, 0.8), (s * 0.05, 0, 0.86)], 0.014, "Tin"), ball((s * 0.047, 0, 0.86), (0.026, 0.034, 0.03), M("TrimRed"), detail=14), ball((s * 0.034, 0, 0.62), 0.012, M("Iron"), detail=8)]
    out += [ring((0, 0, z), 0.019, 0.005, M("TrimRed")) for z in (0.3, 0.45)]
    obj = join(out)
    pivot(obj, (0, 0, 0))
    obj.rotation_euler = (0, math.radians(14), 0)
    obj.location = (-0.1, 0, 0)
    return [obj]


def music_box():
    """A winding box with a tiny dancing sheep."""
    out = [block((0, 0, 0.09), (0.32, 0.24, 0.15), "Plum", 0.02), block((0, 0, 0.012), (0.35, 0.27, 0.024), "Gold", 0.008), block((0, 0, 0.166), (0.34, 0.26, 0.018), "Gold", 0.006), block((0, 0, 0.176), (0.27, 0.19, 0.01), "Velvet", 0),
           block((0, 0.155, 0.29), (0.34, 0.03, 0.25), "Plum", 0.012, (-14, 0, 0)), block((0, 0.137, 0.29), (0.27, 0.012, 0.18), "Velvet", 0, (-14, 0, 0)), drum((0, 0, 0.18), 0.06, 0.018, "Gold")]
    out += [ball((0, 0.0, 0.29), (0.06, 0.047, 0.05), M("Feather"), detail=14)] + [ball((math.sin(a) * 0.05, math.cos(a) * 0.036, 0.29 + 0.028 * math.sin(a * 2.7)), 0.026, M("Feather"), detail=10) for a in [math.tau * i / 9 for i in range(9)]]
    out += [ball((0.075, -0.01, 0.325), (0.032, 0.027, 0.03), M("FurDark"), detail=14), ball((0.075, -0.01, 0.35), (0.026, 0.026, 0.018), M("Feather"), detail=10)] + [ball((0.07, -0.01 + s * 0.034, 0.328), (0.01, 0.02, 0.008), M("FurDark"), detail=8) for s in (-1, 1)]
    out += [bar([(0.02, 0, 0.26), (0.02, 0, 0.19)], 0.008, "FurDark", 8), bar([(-0.03, 0, 0.27), (-0.07, 0, 0.23)], 0.008, "FurDark", 8)]
    out += [bar([(0.17, 0, 0.09), (0.215, 0, 0.09)], 0.01, "Gold"), ball((0.225, 0, 0.115), (0.01, 0.026, 0.028), M("Gold"), detail=12), ball((0.225, 0, 0.065), (0.01, 0.026, 0.028), M("Gold"), detail=12)]
    return out + [plate((x, -0.124, 0.09), [(0, 0.032), (0.024, 0), (0, -0.032), (-0.024, 0)], 0.008, "Gold") for x in (-0.09, 0, 0.09)]


def perfume():
    """Eau de Bacon, in a round bottle with a pump."""
    out = [ball((0, 0, 0.135), (0.13, 0.095, 0.13), M("Rose"), detail=32), drum((0, 0, 0), 0.075, 0.018, "Gold"), drum((0, 0, 0.255), 0.036, 0.04, "Gold"), drum((0, 0, 0.292), 0.05, 0.05, "Gold", 0.044), bar([(0.04, 0, 0.32), (0.075, 0, 0.32)], 0.009, "Gold")]
    out += [bar([(-0.04, 0, 0.317), (-0.12, 0, 0.32), (-0.17, 0, 0.28), (-0.2, 0, 0.24)], 0.009, "Plum"), ball((-0.215, 0, 0.19), (0.052, 0.052, 0.062), M("Plum"), detail=20)]
    for k in range(5):
        a = k * 0.9
        out.append(bar([(-0.215 + 0.053 * math.cos(a), 0.053 * math.sin(a), 0.145), (-0.215 + 0.056 * math.cos(a), 0.056 * math.sin(a), 0.19), (-0.215 + 0.02 * math.cos(a), 0.02 * math.sin(a), 0.245)], 0.003, "Gold", 6))
    label = [block((0, -0.09, 0.135), (0.13, 0.012, 0.09), "Bone", 0.004)]
    for j, mat in ((0.018, "TrimRed"), (0.0, "Rose"), (-0.016, "TrimRed")):
        pts = [(-0.05 + i * 0.02, -0.098, 0.135 + j + 0.007 * (1 if i % 2 else -1)) for i in range(6)]
        label.append(bar(pts, 0.006, mat, 6))
    return out + label


def lampshade():
    """With a fringe, and a hat band to keep it on."""
    n, out = 16, []
    for i in range(n):
        a, b = math.tau * i / n, math.tau * (i + 1) / n
        out.append(solid([(math.cos(t) * r, math.sin(t) * r, z) for t, r, z in ((a, 0.24, 0.05), (b, 0.24, 0.05), (b, 0.12, 0.33), (a, 0.12, 0.33))], [(0, 1, 2, 3), (3, 2, 1, 0)], "CurtainCream" if i % 2 else "CurtainRed", smooth=False))
        for k in range(3):
            t = a + (b - a) * (k + 0.5) / 3
            out.append(bar([(math.cos(t) * 0.24, math.sin(t) * 0.24, 0.05), (math.cos(t) * 0.245, math.sin(t) * 0.245, 0.005)], 0.007, "Gold", 6))
    return out + [ring((0, 0, 0.05), 0.24, 0.011, M("Gold")), ring((0, 0, 0.33), 0.12, 0.011, M("Gold")), bar([(-0.12, 0, 0.33), (0, 0, 0.36), (0.12, 0, 0.33)], 0.007, "Gold"), ball((0, 0, 0.385), 0.022, M("Gold"), detail=14), bar([(0.1, -0.2, 0.05), (0.105, -0.215, -0.06)], 0.004, "Gold", 6), ball((0.105, -0.215, -0.07), 0.013, M("TrimRed"), detail=10)]


def shingles(x0, x1, foot, ridge, rows, count, mats, sag=0.0):
    """One slope of a crooked roof. foot and ridge are (y, z)."""
    out = []
    dy, dz = ridge[0] - foot[0], ridge[1] - foot[1]
    slope, angle = math.hypot(dy, dz), math.degrees(math.atan2(dz, abs(dy)))
    k = (x1 - x0) / count
    for i in range(rows):
        t = (i + 0.5) / rows
        for j in range(count):
            x = x0 + (j + 0.5 + (0.22 if i % 2 else -0.22)) * k
            low = sag * (1 - (2 * (x - x0) / (x1 - x0) - 1) ** 2)
            out.append(block((x, foot[0] + dy * t, foot[1] + dz * t + 0.07 - low), (k - 0.012, slope / rows + 0.1, 0.06), rng.choice(mats), 0.014, ((angle - 5) * (1 if dy > 0 else -1), 0, rng.uniform(-2.5, 2.5))))
    return out


def bay(x, f):
    """A deep shop window without glass. What is on show in it is added in Godot."""
    w, d, low, top = 1.62, 0.62, 0.92, 2.3
    out = [block((x, f - d / 2, 0.42), (w + 0.1, d, 0.84), "DoorPurple", 0.03), block((x, f - d / 2 - 0.02, low - 0.04), (w + 0.26, d + 0.16, 0.12), "Wood", 0.03), block((x, f - d / 2, top + 0.08), (w + 0.2, d + 0.1, 0.16), "TrimBrown", 0.03), block((x, f - 0.03, (low + top) / 2), (w, 0.02, top - low), "ShopGlow", 0)]
    out += [plate((x - 0.54 + i * 0.36, f - d - 0.005, 0.42), [(0, 0.2), (0.12, 0), (0, -0.2), (-0.12, 0)], 0.03, "Gold") for i in range(4)]
    for s in (-1, 1):
        out += [block((x + s * (w / 2 - 0.02), f - d + 0.03, (low + top) / 2), (0.1, 0.1, top - low), "TrimBrown", 0.02), block((x + s * (w / 2 - 0.02), f - 0.07, (low + top) / 2), (0.08, 0.1, top - low), "TrimBrown", 0.01), plate((x + s * (w / 2 - 0.07), f - d, top), [(0, 0), (-s * 0.3, 0), (-s * 0.16, -0.06), (-s * 0.06, -0.16), (0, -0.32)], 0.05, "Gold")]
    out += [block((x, f - d + 0.02, top - 0.2), (w - 0.1, 0.035, 0.035), "TrimBrown", 0)] + [ball((x - 0.6 + i * 0.4, f - 0.3, top - 0.05), (0.045, 0.045, 0.03), M("LampGlow"), detail=10) for i in range(4)]
    out += [block((x, f - 0.32, low + 0.05), (w - 0.14, 0.5, 0.05), "Velvet", 0.02)]
    k = 2.06 / 9
    for i in range(9):  # a striped awning with scallops
        ax = x - 1.03 + (i + 0.5) * k
        rim = [(ax + math.cos(a) * k / 2, f - 1.25, 2.33 + math.sin(a) * 0.14) for a in [math.pi + math.pi * n / 8 for n in range(9)]]
        verts = [(ax - k / 2, f - 0.02, 2.86), (ax + k / 2, f - 0.02, 2.86), (ax + k / 2, f - 1.25, 2.4), (ax - k / 2, f - 1.25, 2.4)] + rim
        out.append(solid(verts, [(0, 3, 2, 1), (0, 1, 2, 3), (3,) + tuple(range(4, 13)) + (2,), (2,) + tuple(range(12, 3, -1)) + (3,)], "DoorMustard" if i % 2 else "Plum", smooth=False))
    return out + [bar([(x - 1.04, f - 1.25, 2.4), (x + 1.04, f - 1.25, 2.4)], 0.025, "Gold")]


def burglar_shop():
    """The Crooked Crowbar, 5.6 m wide and two crooked stories high. Its front faces -Y. The words on the sign are added in Godot at z = 3.12."""
    w, d, h, f = 5.4, 4.2, 3.5, -2.1
    roof = ("ClayRoofPurple", "ClayRoofPurple", "ClayRoofPurple2")
    out = [block((0, 0, 1.75), (w, d, h), "ClayLilac", 0.04), block((0, 0, 0.16), (w + 0.18, d + 0.18, 0.32), "Stone", 0.05), block((0, f - 0.45, 0.07), (1.5, 0.95, 0.14), "StoneLight", 0.04)]
    for i in range(16):  # rough corner stones
        s, z = (-1 if i % 2 else 1), 0.45 + (i // 2) * 0.37
        out.append(block((s * (w / 2 - 0.06), f, z), (rng.uniform(0.26, 0.42), 0.2, 0.33), rng.choice(("Stone", "StoneLight")), 0.04, (0, 0, rng.uniform(-3, 3))))
    # the sign, with bulbs all around it
    out += [block((0, f - 0.14, 3.12), (5.1, 0.18, 0.72), "TrimBrown", 0.05, (0, -1.2, 0)), block((0, f - 0.24, 3.12), (4.84, 0.05, 0.5), "DoorPurple", 0.03, (0, -1.2, 0)), block((0, f - 0.2, 3.5), (5.3, 0.34, 0.09), "Gold", 0.02, (0, -1.2, 0))]
    for i in range(24):
        x = -2.44 + i * 4.88 / 23
        out += [ball((x, f - 0.27, 3.12 + s * 0.3 + 0.021 * x), 0.034, M("LampGlow" if (i + (s > 0)) % 2 else "NeonRose"), detail=10) for s in (-1, 1)]
    # the door, and somebody looking out
    out += [block((0, f - 0.06, 1.27), (1.4, 0.2, 2.5), "TrimBrown", 0.05), block((0, f - 0.15, 1.24), (1.08, 0.1, 2.24), "DoorRed", 0.03)]
    out += [block((x, f - 0.205, 0.7), (0.4, 0.03, 0.78), "TrimBrown", 0.015) for x in (-0.26, 0.26)] + [block((x, f - 0.222, 0.7), (0.3, 0.02, 0.66), "DoorRed", 0.012) for x in (-0.26, 0.26)]
    out += [block((0, f - 0.21, 1.78), (0.66, 0.05, 0.24), "Iron", 0.02), block((0, f - 0.236, 1.78), (0.54, 0.02, 0.13), "WindowGlow", 0)] + [block((x, f - 0.205, z), (0.14, 0.03, 0.07), "Gold", 0.012) for x in (-0.46,) for z in (0.45, 2.05)]
    out += [ball((s * 0.11, f - 0.245, 1.78), (0.05, 0.012, 0.052), M("Feather"), detail=14) for s in (-1, 1)] + [ball((s * 0.11 + 0.014, f - 0.257, 1.775), (0.022, 0.008, 0.026), M("Iron"), detail=10) for s in (-1, 1)]
    out += [ball((0.43, f - 0.24, 1.16), 0.05, M("Gold"), detail=14), ring((0, f - 0.23, 1.42), 0.08, 0.016, M("Gold"), (90, 0, 0)), ball((0, f - 0.235, 1.5), 0.03, M("Gold"), detail=10)]
    out += bay(-1.72, f) + bay(1.72, f)
    # the lower roof
    out += shingles(-w / 2 - 0.4, w / 2 + 0.4, (f - 0.45, h + 0.08), (-0.2, h + 1.25), 5, 15, roof, 0.05) + shingles(-w / 2 - 0.4, w / 2 + 0.4, (-f + 0.45, h + 0.08), (0.2, h + 1.25), 5, 15, roof, 0.05)
    for s in (-1, 1):  # boards under the shingles
        slope = math.degrees(math.atan2(1.17, 2.35))
        out.append(block((0, s * 1.375, h + 0.62), (w + 0.76, 2.68, 0.07), "TrimBrown", 0.01, (-s * slope, 0, 0)))
    out.append(solid([(s * w / 2, yy, z) for s in (-1, 1) for yy, z in ((-d / 2, h), (d / 2, h), (0, h + 1.15))], [(0, 2, 1), (3, 4, 5)], "ClayLilac", smooth=False))
    # the upper room: it leans, and has a roof like a wizard's hat
    top = [block((0, 0, 0.9), (2.5, 2.5, 1.9), "ClayCream", 0.04)] + [block((sx * 1.22, sy * 1.22, 0.9), (0.18, 0.18, 1.94), "TrimBrown", 0.03) for sx in (-1, 1) for sy in (-1, 1)]
    top += [block((0, -1.25, z), (2.6, 0.12, 0.15), "TrimBrown", 0.03) for z in (0.06, 1.78)] + [block((s * 0.92, -1.25, 0.9), (0.11, 0.08, 1.75), "TrimBrown", 0.02, (0, s * 22, 0)) for s in (-1, 1)]
    top += [ball((0, -1.25, 0.95), (0.5, 0.04, 0.5), M("ShopGlow"), detail=32), ring((0, -1.3, 0.95), 0.52, 0.075, M("TrimBrown"), (90, 0, 0)), block((0, -1.32, 0.95), (1.0, 0.045, 0.05), "TrimBrown", 0), block((0, -1.32, 0.95), (0.05, 0.045, 1.0), "TrimBrown", 0), block((0, -1.42, 0.36), (1.1, 0.26, 0.24), "Wood", 0.03)]
    top += flower_heap((0, -1.42, 0.5), (1.0, 0.24, 0.24), 16)
    for s in (-1, 1):
        top.append(ball((s * 0.24, -1.29, 0.72), (0.075, 0.012, 0.09), M("Feather"), detail=12))
    n, layers = 14, 8
    for i in range(layers):
        t, u = i / layers, (i + 1) / layers
        r0, r1 = 2.02 * (1 - t) ** 1.25 + 0.05, 2.02 * (1 - u) ** 1.25 + 0.05
        z0, z1 = 1.72 + 3.0 * t, 1.72 + 3.0 * u
        bend = 0.75 * t * t
        for j in range(n):
            a, b = math.tau * (j + (0.5 if i % 2 else 0)) / n, math.tau * (j + 0.94 + (0.5 if i % 2 else 0)) / n
            pts = [(math.cos(q) * r + bend_x, math.sin(q) * r, z) for q, r, z, bend_x in ((a, r0 + 0.09, z0 - 0.06, bend), (b, r0 + 0.09, z0 - 0.06, bend), (b, r1, z1, 0.75 * u * u), (a, r1, z1, 0.75 * u * u))]
            low = [(math.cos(q) * r0 + bend, math.sin(q) * r0, z0 - 0.11) for q in (a, b)]
            top.append(solid(pts + low, [(0, 1, 2, 3), (3, 2, 1, 0), (4, 5, 1, 0), (0, 1, 5, 4)], rng.choice(roof), smooth=False))
    eaves = [(math.cos(math.tau * j / 28) * 2.05, math.sin(math.tau * j / 28) * 2.05) for j in range(28)]
    top.append(solid([(x, y, 1.66) for x, y in eaves] + [(x * 0.5, y * 0.5, 1.95) for x, y in eaves] + [(0, 0, 1.95)], [(j, j + 28, (j + 1) % 28 + 28, (j + 1) % 28) for j in range(28)] + [(j, (j + 1) % 28, (j + 1) % 28 + 28, j + 28) for j in range(28)], "TrimBrown", smooth=False))
    top += [block((math.cos(math.tau * j / 14) * 1.62, math.sin(math.tau * j / 14) * 1.62, 1.7), (0.85, 0.09, 0.1), "Wood", 0.015, (0, 0, 360 * j / 14)) for j in range(14)]
    top += [ball((0.8, 0, 4.78), 0.1, M("Gold"), detail=16), bar([(0.8, 0, 4.8), (0.8, 0, 5.2)], 0.02, "Iron", 8), plate((0.8, 0, 5.2), [(-0.34, 0.03), (-0.1, 0.05), (-0.06, 0.2), (0, 0.06), (0.05, 0.2), (0.12, 0.06), (0.3, 0.12), (0.22, 0), (0.3, -0.1), (0, -0.05), (-0.34, -0.03)], 0.03, "Gold")]
    tower = join(top)
    pivot(tower, (0, 0, 0))
    tower.rotation_euler = (0, math.radians(-3.5), 0)
    tower.location = (-1.05, -0.45, h + 0.35)
    select(tower)
    bpy.ops.object.transform_apply()
    out.append(tower)
    # a crowbar in neon on the lower roof, and an arrow to the door
    y = f - 0.12
    frame = [bar([(x, y + 0.05, 3.55), (x, y + 0.05, z)], 0.028, "Iron", 8) for x, z in ((0.75, 4.35), (2.2, 5.0))] + [bar([(0.4, y + 0.06, 4.1), (2.45, y + 0.06, 4.72)], 0.022, "Iron", 8)]
    path = [(0.35, 4.0), (0.62, 4.12), (2.05, 4.62), (2.42, 4.86), (2.44, 5.22), (2.14, 5.36), (1.9, 5.22)]
    out += frame + [tube([(x, y, z) for x, z in path], [0.07] * 7, M("NeonRed"), 14), tube([(x + 0.06, y - 0.01, z - 0.17) for x, z in path[:3]], [0.022] * 3, M("NeonGold"), 8)]
    out += [bar([(2.5 + i * 0.09, y, 4.95 + i * 0.12), (2.62 + i * 0.12, y, 5.0 + i * 0.17)], 0.02, "NeonGold", 8) for i in range(3)]
    # the chimney leans the other way
    for i in range(6):
        out.append(block((2.05 + i * 0.035, 0.9, h + 0.6 + i * 0.26), (0.54, 0.54, 0.245), "Brick", 0.03, (0, 2 + i, i * 3)))
    out += [block((2.3, 0.9, h + 2.18), (0.68, 0.68, 0.12), "Stone", 0.03, (0, 7, 14)), drum((2.32, 0.9, h + 2.22), 0.13, 0.3, "ClayRoofRed2", 0.15)]
    # the hanging sign with a mask
    e = w / 2 + 0.12
    out += [bar([(w / 2 - 0.1, f - 0.05, 2.75), (e, f - 0.5, 2.9), (e, f - 1.35, 2.84)], 0.026, "Iron"), plate((e, f - 0.95, 2.4), [(math.cos(a) * 0.4, math.sin(a) * 0.4) for a in [math.tau * i / 32 for i in range(32)]], 0.06, "Bone", (0, 0, 90)), ring((e, f - 0.95, 2.4), 0.4, 0.035, M("Gold"), (0, 90, 0))] + [ball((e, f - 0.95 + math.cos(math.tau * i / 10) * 0.4, 2.4 + math.sin(math.tau * i / 10) * 0.4), 0.032, M("LampGlow"), detail=8) for i in range(10)]
    for side in (-1, 1):
        mx = e + side * 0.035
        out += [ball((mx, f - 0.95 + s * 0.13, 2.43), (0.014, 0.16, 0.11), M("Iron"), detail=18) for s in (-1, 1)] + [ball((mx + side * 0.013, f - 0.95 + s * 0.13, 2.43), (0.009, 0.06, 0.06), M("White"), detail=14) for s in (-1, 1)] + [ball((mx + side * 0.02, f - 0.94 + s * 0.13, 2.42), (0.006, 0.027, 0.032), M("Iron"), detail=10) for s in (-1, 1)]
    # what did not fit inside
    out += [block((-3.0, f - 0.5, 0.28), (0.7, 0.6, 0.54), "Wood", 0.02, (0, 0, 8)), block((-3.0, f - 0.82, 0.28), (0.68, 0.03, 0.09), "Trim", 0.01, (0, 0, 8)), block((-2.95, f - 0.45, 0.75), (0.5, 0.44, 0.38), "Cardboard", 0.015, (0, 0, -12)), drum((-3.12, f - 0.45, 0.94), 0.11, 0.22, "TrimRed", 0.1), ball((-2.86, f - 0.5, 1.04), 0.1, M("DoorMustard"), detail=14)]
    out += [lathe((3.02, f - 0.6, 0), [(0, 0), (0.26, 0), (0.32, 0.2), (0.33, 0.4), (0.3, 0.62), (0.26, 0.76), (0.22, 0.76), (0.22, 0.6), (0, 0.6)], "Wood", 24)] + [ring((3.02, f - 0.6, z), r, 0.016, M("Iron")) for z, r in ((0.14, 0.305), (0.62, 0.302))]
    out += [bar([(3.02 + a * 0.05, f - 0.6 + b * 0.05, 0.3), (3.02 + a * 0.2, f - 0.6 + b * 0.16, 1.35)], 0.02, m) for a, b, m in ((-1, 0, "TrimRed"), (1, 0.4, "Wood"), (0.1, -1, "Tin"), (-0.4, 0.9, "DoorTeal"))]
    # a crooked path of slabs from the pavement
    for i in range(5):
        for s in (-1, 0, 1):
            out.append(block((s * 0.62 + rng.uniform(-0.05, 0.05), f - 1.25 - i * 0.44, 0.0), (0.56, 0.4, 0.08), rng.choice(("StoneLight", "StoneLight", "Stone")), 0.05, (0, 0, rng.uniform(-6, 6))))
    return out + [block((0, f - 0.62, 0.15), (1.0, 0.5, 0.03), "ClayRoofRed", 0.008)] + [block((0, f - 0.62, 0.17), (0.86, 0.38, 0.012), "DoorMustard", 0.004)] + lantern(-0.82, f - 0.1, 2.3) + lantern(0.82, f - 0.1, 2.3)


def lantern(x, y, z, metal="Iron"):
    out = [block((x, y - 0.02, z + 0.1), (0.1, 0.04, 0.26), metal, 0.015), bar([(x, y - 0.03, z + 0.06), (x, y - 0.14, z + 0.2), (x, y - 0.2, z + 0.14)], 0.016, metal, 8)]
    return out + [drum((x, y - 0.2, z - 0.14), 0.05, 0.2, "LampGlow", 0.07, 6), drum((x, y - 0.2, z + 0.06), 0.1, 0.07, metal, 0.02, 6), drum((x, y - 0.2, z - 0.17), 0.06, 0.03, metal, sides=6)]


GEAR = (oil_can, stethoscope, treats, goggles, claw, music_box, perfume, lampshade)
name = os.path.splitext(os.path.basename(OUT))[0]
reset()
if name == "gear":  # one file, with a part for each thing
    for i, make in enumerate(GEAR):
        obj = join(make(), make.__name__)
        pivot(obj, (0, 0, 0))
        obj.data.name = make.__name__
    export(OUT)
    for i, make in enumerate(GEAR):
        bpy.data.objects[make.__name__].location = ((i % 4 - 1.5) * 0.65, (1 - i // 4) * 0.0, (1 - i // 4) * 0.95)
    preview(PICTURE, (0, 0, 0.85), 5.2, 14, 0.7)
else:
    pivot(join(globals()[name](), name.title().replace("_", "")), (0, 0, 0))
    export(OUT)
    preview(PICTURE, *(((0, 0, 1.8), 7.0, 30, 0.5) if name == "ladder" else ((0, 0, 3.2), 18, 24, 1.0)))
