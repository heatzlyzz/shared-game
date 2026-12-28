"""Study: desk and office chair."""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from furn import *


def desk():
    p = planks(-0.75, 0.75, -0.35, 0.35, 0.705, 0.75, 4, r=0.012)
    # Drawer tower on the right, two legs on the left, a thin drawer between them
    p += carcass(0.27, 0.70, -0.295, 0.32, 0.07, 0.71, "wood", "wood_light", 0.05) + [box(0.285, 0.685, -0.27, 0.30, 0, 0.08, "wood_dark", 0.008)]
    for z0, z1 in ((0.09, 0.355), (0.365, 0.53), (0.54, 0.695)):
        p += drawer(0.28, 0.69, z0, z1, -0.295, "teal", kind="bar")
    # paper label in a brass frame on each drawer: IDEAS, BAD IDEAS, SNACKS
    for z, text in ((0.655, "IDEAS"), (0.488, "BILLS"), (0.29, "SNACKS")):
        p += [box(0.445, 0.525, -0.3225, -0.317, z - 0.014, z + 0.014, "brass", 0.002), box(0.45, 0.52, -0.3235, -0.32, z - 0.010, z + 0.010, "paper", 0.0008), words(text, 0.485, -0.3238, z, 0.0105)]
    p += [box(-0.70, 0.275, 0.285, 0.31, 0.33, 0.71, "wood_dark", 0.006), box(-0.69, 0.275, -0.28, 0.30, 0.62, 0.71, "wood", 0.008)]
    p += [box(-0.60 + 0.21 * k, -0.60 + 0.21 * k + 0.19, 0.279, 0.287, 0.36, 0.60, "wood", 0.004) for k in range(4)]
    p += drawer(-0.60, 0.20, 0.628, 0.70, -0.28, "teal", 2)
    for y in (-0.27, 0.27):
        p.append(box(-0.70, -0.63, y - 0.035, y + 0.035, 0.03, 0.71, "wood_dark", 0.012, 2, shape=lambda a, b, c: (a * (0.86 + 0.4 * c), b * (0.86 + 0.4 * c), c)))
        p.append(box(-0.692, -0.638, y - 0.027, y + 0.027, 0, 0.036, "brass", 0.006))
    p += [box(-0.68, -0.65, -0.26, 0.26, 0.13, 0.165, "wood_dark", 0.008)] + screw(-0.665, -0.306, 0.148, 0.007)
    # Waste basket full of bad ideas
    p += [lathe([(0.085, 0), (0.09, 0.004), (0.115, 0.25), (0.12, 0.256), (0.112, 0.256), (0.106, 0.245), (0.09, 0.16), (0, 0.16)], (0.12, 0.10, 0), "enamel_red", 20)]
    p += [rope([(0.12 + r * math.cos(t), 0.10 + r * math.sin(t), z) for t in [math.tau * k / 20 for k in range(20)]], 0.003, "enamel_cream", 5, True) for z, r in ((0.05, 0.0965), (0.21, 0.1115))]
    for k in range(7):
        a = k * 1.1
        loose = k == 6  # this one missed
        paper = ball((-0.05, -0.02, 0.033) if loose else (0.12 + 0.045 * math.cos(a) * (k > 0), 0.10 + 0.045 * math.sin(a) * (k > 0), 0.225 + 0.02 * (k % 2) + 0.03 * (k == 0)), 0.036, "paper", detail=10)
        for v in paper.data.vertices:
            v.co *= random.uniform(0.8, 1.15)
        for f in paper.data.polygons:
            f.use_smooth = False
        if loose:
            low = min(v.co.z for v in paper.data.vertices) + paper.location.z
            for v in paper.data.vertices:
                v.co.z -= low
        p.append(paper)
    # Notes stuck to the side of the drawer tower, and old gum under the top
    for y, z, mat, turn in ((-0.115, 0.565, "book_gold", 3), (0.0, 0.545, "pink", -5)):
        for part in note(-0.045, 0.045, -0.045, 0.045, 0, mat, 3, rot=turn):
            for v in part.data.vertices:
                v.co = Vector((0.7005 - v.co.y, y + v.co.x, z + v.co.z))
            part.data.materials[0] = part.data.materials[0]
            p.append(part)
    p.append(ball((-0.3, -0.31, 0.703), (0.013, 0.012, 0.006), "pink", detail=8))
    return p


def office_chair():
    p = [cyl((0, 0, 0.09), 0.04, 0.07, "iron", 0.012, 18), cyl((0, 0, 0.14), 0.028, 0.14, "black", 0.004, 16), cyl((0, 0, 0.26), 0.017, 0.12, "steel", 0.002, 14), box(-0.10, 0.10, -0.10, 0.10, 0.37, 0.395, "iron", 0.01)]
    for k in range(5):
        a = math.radians(90 + 72 * k)
        c, s = math.cos(a), math.sin(a)
        p += [rope([(0.02 * c, 0.02 * s, 0.125), (0.14 * c, 0.14 * s, 0.112), (0.262 * c, 0.262 * s, 0.083)], [0.026, 0.022, 0.017], "wood_dark", 8), cyl((0.262 * c, 0.262 * s, 0.045), 0.008, 0.04, "steel", 0.001, 8)]
        p += [cyl((0.262 * c - s * d - 0.0, 0.262 * s + c * d, 0.027), 0.027, 0.016, "black", 0.005, 14, (0, 90, math.degrees(a) + 90)) for d in (-0.020, 0.005)]

    def seatpan(x, y, z):
        return (x * (1 - 0.12 * max(0, y)), y, z + 0.0)
    p += [box(-0.245, 0.245, -0.297, 0.21, 0.39, 0.41, "wood", 0.009, 1, shape=seatpan), box(-0.24, 0.24, -0.292, 0.205, 0.405, 0.475, "red", 0.033, 2, (0, 0, 0.008), 4, shape=seatpan),
          rope([(x, y, 0.437) for x, y in rrect(-0.243, 0.243, -0.295, 0.206, 0.04)], 0.006, "cream", 6, True)]
    # Back support, wooden shell and buttoned cushion
    p += [rope(curve([(0, 0.06, 0.375), (0, 0.22, 0.38), (0, 0.262, 0.47), (0, 0.262, 0.66)], 5), 0.017, "iron", 8)]

    def hug(x, y, z):
        return (x * (1 - 0.35 * max(0, z)), y - 0.55 * x * x, z)
    p += [box(-0.225, 0.225, 0.225, 0.25, 0.555, 0.982, "wood", 0.012, 1, (0, 0, 0.02), 6, (-7, 0, 0), hug), box(-0.21, 0.21, 0.17, 0.23, 0.57, 0.96, "red", 0.028, 2, (0, 0.018, 0.018), 6, (-7, 0, 0), hug)]
    p += [ball((x, 0.158 - 0.55 * x * x + (z - 0.765) * 0.12 - (0.004 if x == 0 else -0.002), z), (0.012, 0.008, 0.012), "cream", detail=10) for x, z in ((0, 0.765), (-0.09, 0.84), (0.09, 0.84), (-0.09, 0.69), (0.09, 0.69))]
    for s in (-1, 1):
        p += [rope(curve([(s * 0.18, 0.02, 0.395), (s * 0.275, 0.02, 0.41), (s * 0.28, 0.02, 0.50), (s * 0.275, 0.02, 0.62)], 4), 0.013, "iron", 8), box(s * 0.25, s * 0.30, -0.13, 0.13, 0.615, 0.65, "wood", 0.016, 2)]
    p.append(rope([(0.10, -0.02, 0.38), (0.20, -0.06, 0.375), (0.23, -0.07, 0.37)], [0.005, 0.005, 0.010], "black", 6))
    return p


run({"desk": (1.5, 0.75, 0.7, desk), "office_chair": (0.6, 1.0, 0.6, office_chair)})
