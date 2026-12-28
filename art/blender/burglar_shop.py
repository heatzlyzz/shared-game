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


def burglar_shop():
    """A crooked little shop, 5.4 m wide. Its front faces -Y. The words on the sign are added in Godot at z = 2.98."""
    w, d, h, f = 5.2, 4.2, 3.4, -2.1
    out = [block((0, 0, 1.7), (w, d, h), "ClayLilac", 0.04), block((0, 0, 0.16), (w + 0.16, d + 0.16, 0.32), "Stone", 0.05), block((0, f - 0.35, 0.07), (1.7, 0.75, 0.14), "StoneLight", 0.04)]
    out += [block((s * (w / 2 - 0.03), y, 1.75), (0.24, 0.24, 3.3), "TrimBrown", 0.04, (0, s * 1.2, 0)) for s in (-1, 1) for y in (f, -f)]
    # sign board
    out += [block((0, f - 0.12, 2.98), (4.6, 0.16, 0.66), "TrimBrown", 0.05, (0, -1.2, 0)), block((0, f - 0.21, 2.98), (4.36, 0.05, 0.47), "DoorPurple", 0.03, (0, -1.2, 0))]
    out += [ball((-2.12 + i * 0.471, f - 0.235, 3.255 + 0.021 * (-2.12 + i * 0.471)), 0.034, M("LampGlow"), detail=10) for i in range(10)]
    # door with a peephole flap
    out += [block((0, f - 0.05, 1.27), (1.32, 0.16, 2.44), "TrimBrown", 0.04), block((0, f - 0.12, 1.24), (1.04, 0.1, 2.24), "DoorPurple", 0.03)]
    out += [block((x, f - 0.175, z), (0.4, 0.03, 0.8), "Plum", 0.015) for x in (-0.25, 0.25) for z in (0.72,)] + [block((0, f - 0.18, 1.72), (0.62, 0.05, 0.2), "Iron", 0.02), block((0, f - 0.206, 1.72), (0.5, 0.02, 0.1), "WindowGlow", 0)]
    out += [ball((s * 0.1, f - 0.215, 1.72), (0.042, 0.012, 0.042), M("Feather"), detail=12) for s in (-1, 1)] + [ball((s * 0.1 + 0.012, f - 0.226, 1.718), (0.019, 0.008, 0.019), M("Iron"), detail=8) for s in (-1, 1)]
    out += [ball((0.42, f - 0.21, 1.16), 0.045, M("Gold"), detail=12), ring((0, f - 0.19, 1.42), 0.075, 0.014, M("Gold"), (90, 0, 0))]
    for s in (-1, 1):  # windows full of tools of the trade
        x = s * 1.62
        out += [block((x, f - 0.02, 1.55), (1.62, 0.16, 1.5), "TrimBrown", 0.04), block((x, f - 0.075, 1.55), (1.4, 0.08, 1.28), "WindowGlow", 0), block((x, f - 0.27, 0.8), (1.78, 0.46, 0.12), "Wood", 0.03), block((x, f - 0.13, 1.55), (0.05, 0.05, 1.28), "TrimBrown", 0), block((x, f - 0.13, 1.93), (1.4, 0.05, 0.05), "TrimBrown", 0)]
        k = 1.9 / 7
        for i in range(7):
            ax = x - 0.95 + (i + 0.5) * k
            verts = [(ax - k / 2, f - 0.05, 2.62), (ax + k / 2, f - 0.05, 2.62), (ax + k / 2, f - 0.85, 2.3), (ax - k / 2, f - 0.85, 2.3), (ax + k / 2, f - 0.87, 2.14), (ax, f - 0.87, 2.07), (ax - k / 2, f - 0.87, 2.14)]
            out.append(solid(verts, [(0, 3, 2, 1), (3, 6, 5, 4, 2), (0, 1, 2, 3)], "DoorMustard" if i % 2 else "Plum", smooth=False))
    y = f - 0.118
    out += [bar([(-2.1, y, 0.98), (-2.1, y, 1.62), (-2.02, y, 1.74), (-1.93, y, 1.68)], 0.028, "Shadowy"), block((-2.1, y, 0.98), (0.11, 0.03, 0.05), "Shadowy", 0.01)]  # crowbar
    out += [ring((-1.32, y, 1.32), 0.13, 0.022, M("Shadowy"), (90, 0, 0)), bar([(-1.23, y, 1.22), (-1.1, y, 1.05)], 0.024, "Shadowy"), plate((-1.7, y, 0.9), [(-0.12, 0), (0.12, 0), (0.15, 0.16), (0.06, 0.3), (0.09, 0.36), (-0.09, 0.36), (-0.06, 0.3), (-0.15, 0.16)], 0.02, "CurtainRed")]
    out += [ring((1.2, y, 1.4), 0.17, 0.03, M("Shadowy"), (90, 0, 0)), bar([(1.2, y, 1.23), (1.26, y, 1.06), (1.18, y, 0.92)], 0.016, "Shadowy"), plate((2.0, y, 0.88), [(-0.16, 0), (0.16, 0), (0.09, 0.32), (-0.09, 0.32)], 0.02, "CurtainRed"), bar([(2.0, y, 1.2), (2.0, y, 1.3)], 0.014, "Shadowy")]
    out += [plate((1.62, y, 0.88), [(-0.11, 0), (0.11, 0), (0.11, 0.22), (0.05, 0.22), (0.05, 0.3), (-0.05, 0.3), (-0.05, 0.22), (-0.11, 0.22)], 0.02, "CurtainGreen")]
    # crooked roof
    rise, over, rows = 1.9, 0.42, 8
    out.append(solid([(s * w / 2, yy, z) for s in (-1, 1) for yy, z in ((-d / 2, h), (d / 2, h), (0, h + rise))], [(0, 2, 1), (3, 4, 5)], "ClayLilac", smooth=False))
    slope, angle = math.hypot(d / 2 + over, rise + 0.2), math.degrees(math.atan2(rise + 0.2, d / 2 + over))
    count = 13
    for s in (-1, 1):
        for i in range(rows):
            t = (i + 0.5) / rows
            for j in range(count):
                x = -(w + 0.7) / 2 + (j + 0.5 + (0.25 if i % 2 else -0.25)) * (w + 0.7) / count
                sag = 0.13 * math.cos(x / w * 2.4) - 0.07
                out.append(block((x, s * (d / 2 + over) * (1 - t), h - 0.14 + (rise + 0.2) * t + 0.1 - sag * t), ((w + 0.7) / count - 0.012, slope / rows + 0.1, 0.055), rng.choice(("ClayRoofPurple", "ClayRoofPurple", "ClayRoofPurple2")), 0.014, (s * -(angle - 5), 0, rng.uniform(-2, 2))))
    out += [block((-w / 2 - 0.3 + j * 0.45, 0, h + rise + 0.2 - (0.13 * math.cos((-w / 2 - 0.3 + j * 0.45) / w * 2.4) - 0.07)), (0.44, 0.24, 0.1), "ClayRoofPurple2", 0.03) for j in range(14)]
    # little gable window with somebody in it
    out += [ring((-w / 2 - 0.02, 0, h + 0.62), 0.33, 0.06, M("TrimBrown"), (0, 90, 0))]
    # chimney that leans, a raccoon mask weather sign, a crowbar on the roof
    for i in range(6):
        out.append(block((1.75 + i * 0.03, 0.75, h + 0.75 + i * 0.26), (0.56, 0.56, 0.245), "Brick", 0.03, (0, 2 + i, i * 3)))
    out += [block((1.96, 0.75, h + 2.33), (0.7, 0.7, 0.12), "Stone", 0.03, (0, 7, 14)), drum((1.98, 0.75, h + 2.37), 0.13, 0.3, "ClayRoofRed2", 0.15)]
    crow = [tube([(-1.15, f - 0.3, 3.5), (0.75, f - 0.3, 3.92), (1.12, f - 0.3, 4.06), (1.2, f - 0.3, 4.32), (1.02, f - 0.3, 4.44)], [0.075, 0.075, 0.075, 0.07, 0.05], M("TrimRed"), 14), block((-1.27, f - 0.3, 3.47), (0.34, 0.2, 0.06), "Tin", 0.02, (0, -12, 0)), ball((1.0, f - 0.3, 4.45), (0.09, 0.07, 0.04), M("Tin"), detail=12)]
    out += crow + [bar([(x, f - 0.28, 3.33), (x, f - 0.29, z)], 0.024, "Iron", 8) for x, z in ((-0.7, 3.56), (0.6, 3.86))]
    # hanging sign with a mask, on the corner
    out += [bar([(w / 2 - 0.1, f - 0.05, 2.5), (w / 2 + 0.05, f - 0.5, 2.62), (w / 2 + 0.05, f - 0.95, 2.56)], 0.022, "Iron"), plate((w / 2 + 0.05, f - 0.62, 2.13), [(x * 0.3, z) for x, z in arc(1.0, 0, 345, 24)] and [(math.cos(a) * 0.31, math.sin(a) * 0.31) for a in [math.tau * i / 28 for i in range(28)]], 0.05, "Bone", (0, 0, 90)), ring((w / 2 + 0.05, f - 0.62, 2.13), 0.31, 0.03, M("Gold"), (0, 90, 0))]
    for side in (-1, 1):
        mx = w / 2 + 0.05 + side * 0.03
        out += [ball((mx, f - 0.62 + s * 0.1, 2.16), (0.012, 0.125, 0.085), M("Iron"), detail=16) for s in (-1, 1)] + [ball((mx + side * 0.012, f - 0.62 + s * 0.1, 2.16), (0.008, 0.045, 0.045), M("White"), detail=12) for s in (-1, 1)]
    # outside: a crate, a bin of umbrellas and a mat
    out += [block((-2.15, f - 0.75, 0.24), (0.62, 0.5, 0.46), "Wood", 0.02, (0, 0, 8)), block((-2.15, f - 1.01, 0.24), (0.6, 0.03, 0.08), "Trim", 0.01, (0, 0, 8)), drum((-2.2, f - 0.7, 0.47), 0.1, 0.2, "TrimRed", 0.09), ball((-1.98, f - 0.78, 0.55), 0.09, M("DoorMustard"), detail=14)]
    out += [drum((0.98, f - 0.48, 0.02), 0.17, 0.42, "Teal", 0.19), ring((0.98, f - 0.48, 0.43), 0.185, 0.018, M("Gold"))] + [bar([(0.98 + a * 0.05, f - 0.48 + b * 0.05, 0.1), (0.98 + a * 0.13, f - 0.48 + b * 0.1, 0.95)], 0.017, m) for a, b, m in ((-1, 0, "TrimRed"), (1, 0.4, "Wood"), (0.1, -1, "Tin"))]
    out += [block((x, f - y, 0.0), (1.1, 0.46, 0.09), "StoneLight", 0.04, (0, 0, a)) for x, y, a in ((0.06, 1.1, 3), (-0.08, 1.72, -4), (0.05, 2.34, 2))]
    return out + [block((0, f - 0.55, 0.15), (0.95, 0.5, 0.025), "ClayRoofRed", 0.008)] + lantern(-0.95, f - 0.06, 2.08) + lantern(0.95, f - 0.06, 2.08)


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
    preview(PICTURE, *(((0, 0, 1.8), 7.0, 30, 0.5) if name == "ladder" else ((0, 0, 2.3), 13.5, 24, 1.4)))
