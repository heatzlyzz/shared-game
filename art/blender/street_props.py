"""Things that stand around the roundabout, and the small town behind it. All face -Y and stand on z = 0."""
from street_kit import *


def curbs():
    """Worn curb stones along the road, lowered in front of each garden path and at the crossing."""
    out = []

    def stone(x, y, turn, length, high):
        out.append(block((x, y, high / 2 - 0.02), (0.24, length - 0.03, high + 0.04), "StoneLight", 0.03, (0, 0, turn + rng.uniform(-0.6, 0.6))))
    for radius, count in ((10.42, 60), (5.58, 34)):
        for i in range(count):
            a = math.tau * (i + 0.5) / count  # 0 is the entrance, toward -Y
            if radius > 6 and abs(math.sin(a)) * radius < 2.8 and math.cos(a) > 0:
                continue
            near = abs((a / (math.tau / 6) + 0.5) % 1 - 0.5) * math.tau / 6 * radius
            stone(math.sin(a) * radius, -math.cos(a) * radius, math.degrees(a) + 90, math.tau * radius / count, 0.035 if near < 1.2 and radius > 6 else rng.uniform(0.07, 0.085))
    for s in (-1, 1):
        for i in range(24):
            stone(s * 2.7, -10.3 - i, 0, 1.0, 0.035 if 3 <= i <= 5 else rng.uniform(0.07, 0.085))
    return out


def grate():
    return [block((0, 0, 0), (0.66, 0.42, 0.03), "Iron", 0.01)] + [block((-0.24 + i * 0.096, 0, 0.014), (0.045, 0.3, 0.02), "Rubber", 0) for i in range(6)]


def manhole():
    """With a goose on it, as everything here."""
    out = [drum((0, 0, -0.01), 0.45, 0.025, "Iron", sides=28), ring((0, 0, 0.015), 0.4, 0.014, M("Iron"))]
    return out + [block((math.cos(a) * r, math.sin(a) * r, 0.018), (0.075, 0.075, 0.016), "Iron", 0.005, (0, 0, math.degrees(a))) for r, n in ((0.1, 5), (0.2, 10), (0.31, 16)) for a in [math.tau * i / n for i in range(n)]]


def bench():
    out = [block((0, -0.22 + i * 0.145, 0.46), (1.8, 0.125, 0.06), "Wood", 0.02, (0, rng.uniform(-0.5, 0.5), 0)) for i in range(4)] + [block((0, 0.28 + i * 0.05, 0.64 + i * 0.16), (1.8, 0.05, 0.13), "Wood", 0.02, (-16, rng.uniform(-1, 1), 0)) for i in range(3)]
    for s in (-0.75, 0.75):
        out += [tube([(s, -0.36, 0), (s, -0.26, 0.24), (s, -0.28, 0.42), (s, 0.2, 0.42), (s, 0.32, 0.64), (s, 0.46, 1.08)], [0.04] * 6, M("Iron"), 8), tube([(s, 0.4, 0), (s, 0.26, 0.24), (s, 0.2, 0.42)], [0.04] * 3, M("Iron"), 8),
                tube([(s, 0.32, 0.7), (s, 0.0, 0.73), (s, -0.3, 0.7), (s, -0.33, 0.6), (s, -0.25, 0.57)], [0.035] * 5, M("Iron"), 8)]
    return out + [block((0, 0.365, 0.96), (0.26, 0.012, 0.07), "Gold", 0.005, (-16, 0, 0))]


def bin_can():
    """Dented can with rubbish bags, a fish bone and a banana skin beside it."""
    out = [lathe((0, 0, 0), [(0.27, 0), (0.31, 0.02), (0.36, 0.8), (0.39, 0.8), (0.39, 0.85), (0.34, 0.85), (0.33, 0.7), (0, 0.7)], "Steel", 22)] + [ring((0, 0, z), 0.315 + z * 0.055, 0.016, M("Steel")) for z in (0.12, 0.4, 0.66)]
    out += [tube([(s * 0.36, -0.09, 0.6), (s * 0.44, -0.07, 0.57), (s * 0.44, 0.07, 0.57), (s * 0.36, 0.09, 0.6)], [0.017] * 4, M("Iron"), 6) for s in (-1, 1)]
    for x, y, k, mat in ((0.68, 0.1, 1.0, "Rubber"), (0.5, -0.32, 0.65, "TrimGreen")):
        folds = lathe((x, y, 0), [(0, 0), (0.2 * k, 0.01), (0.29 * k, 0.12 * k), (0.27 * k, 0.3 * k), (0.12 * k, 0.44 * k), (0.045 * k, 0.5 * k), (0.06 * k, 0.55 * k), (0.12 * k, 0.62 * k), (0, 0.57 * k)], mat, 18)
        for i, v in enumerate(folds.data.vertices):  # pleats toward the knot
            fold = 1 + 0.12 * math.cos(9 * math.atan2(v.co.y - y, v.co.x - x)) * min(v.co.z / (0.3 * k), 1.0)
            v.co.x, v.co.y = x + (v.co.x - x) * fold, y + (v.co.y - y) * fold
        out += [folds, ring((x, y, 0.5 * k), 0.055 * k, 0.018, M("Mustard"))]
    out += [tube([(-0.66, -0.28, 0.02), (-0.4, -0.4, 0.02)], [0.014, 0.014], M("Feather"), 6), plate((-0.35, -0.42, 0.03), [(-0.06, 0), (0.0, -0.035), (0.08, 0), (0.0, 0.035)], 0.05, "Feather", (90, 0, -25))] + [block((-0.63 + i * 0.07, -0.293 - i * 0.032, 0.02), (0.016, 0.15 - i * 0.015, 0.014), "Feather", 0, (0, 0, -25)) for i in range(4)]
    return out + [tube([(0.1, -0.55, 0.07), (0.1 + math.cos(a) * 0.1, -0.55 + math.sin(a) * 0.1, 0.06), (0.1 + math.cos(a) * 0.2, -0.55 + math.sin(a) * 0.2, 0.012)], [0.03, 0.03, 0.012], M("Mustard"), 6) for a in (0.4, 2.0, 3.6, 5.2)]


def raccoon():
    """Only the part that looks out of a bin, wearing its lid. The rim is at z = 0."""
    out = [melt([ball((0, 0, 0.17), (0.2, 0.16, 0.16)), ball((0, -0.14, 0.12), (0.085, 0.1, 0.065)), ball((0, 0.02, -0.12), (0.21, 0.18, 0.24))] + [ball((s * 0.2, 0.0, 0.13), (0.06, 0.05, 0.07)) for s in (-1, 1)], M("Fur"), 0.02, 2, 0.5)]
    for s in (-1, 1):
        out += [plate((s * 0.14, 0.0, 0.28), [(-0.06, -0.03), (0.06, -0.03), (0.04, 0.07), (0, 0.11), (-0.04, 0.07)], 0.04, "Fur", (0, s * 22, 0)), ball((s * 0.09, -0.118, 0.185), (0.08, 0.045, 0.052), M("FurDark"), (0, s * 24, 0), 14), ball((s * 0.078, -0.155, 0.19), 0.03, M("EyeGlow"), detail=12), ball((s * 0.074, -0.181, 0.191), 0.015, M("Rubber"), detail=8), ball((s * 0.095, -0.12, 0.25), (0.065, 0.03, 0.02), M("Feather"), (0, s * 24, 0), 10),
                ball((s * 0.17, -0.26, 0.02), (0.05, 0.06, 0.035), M("FurDark"), detail=12), tube([(s * 0.16, -0.1, -0.06), (s * 0.17, -0.24, 0.02)], [0.05, 0.038], M("Fur"), 8)] + [ball((s * 0.17 + (i - 1) * 0.032, -0.32, 0.005), (0.014, 0.03, 0.016), M("FurDark"), detail=8) for i in range(3)]
        out += leaves([ball((s * 0.21, -0.02, 0.12), (0.03, 0.05, 0.07), M("Fur"), detail=8)], 26, 0.07, ("Fur", "Feather"), 0)  # cheek tufts
    out += [ball((0, -0.235, 0.145), (0.03, 0.022, 0.022), M("Rubber"), detail=10), ball((0, -0.17, 0.105), (0.055, 0.06, 0.035), M("Feather"), detail=12)]
    lid = join([lathe((0, 0, 0), [(0.4, -0.04), (0.41, 0), (0.37, 0.03), (0.2, 0.09), (0, 0.11)], "Steel", 22), tube([(-0.1, 0, 0.09), (-0.08, 0, 0.17), (0.08, 0, 0.17), (0.1, 0, 0.09)], [0.018] * 4, M("Iron"), 6)])
    lid.location = (0.02, 0.05, 0.33)
    lid.rotation_euler = (math.radians(-13), math.radians(9), 0)
    return out + [lid]


def cat():
    """Asleep, curled up."""
    out = [melt([ring((0, 0.02, 0.1), 0.17, 0.1, None, stretch=(1.15, 0.9, 1)), ball((0.05, 0.06, 0.11), (0.2, 0.16, 0.12)), ball((-0.18, -0.11, 0.14), (0.105, 0.09, 0.08))], M("Ginger"), 0.02, 3, 0.6)]
    paint(out[0], M("Bark"), lambda x, y, z: z > 0.1 and x > -0.08 and math.sin(math.atan2(y - 0.02, x) * 11) > 0.5)
    for s in (-1, 1):
        out += [plate((-0.18 + s * 0.06, -0.1, 0.19), [(-0.035, 0), (0.035, 0), (s * 0.012, 0.075)], 0.025, "Ginger"), tube([(-0.19 + s * 0.022, -0.19, 0.16), (-0.19 + s * 0.045, -0.193, 0.15), (-0.19 + s * 0.068, -0.18, 0.16)], [0.006] * 3, M("Rubber"), 4)]
    return out + [tube([(0.3, 0.02, 0.07), (0.22, -0.17, 0.05), (0.02, -0.25, 0.045), (-0.16, -0.23, 0.05)], [0.045, 0.045, 0.042, 0.035], M("Ginger"), 10), ball((-0.17, -0.22, 0.052), (0.05, 0.04, 0.04), M("Feather"), detail=10), ball((-0.19, -0.205, 0.125), (0.012, 0.01, 0.008), M("Petal"), detail=8), ball((-0.19, -0.185, 0.11), (0.045, 0.03, 0.03), M("Feather"), detail=10)]


def goose_awake():
    return goose()


def goose_asleep():
    return goose(asleep=True)


def street_sign():
    """Two name plates on a post; the words are added in Godot."""
    return [lathe((0, 0, 0), [(0.12, 0), (0.12, 0.06), (0.055, 0.12), (0.045, 2.5), (0.08, 2.52), (0.08, 2.57), (0.035, 2.61), (0.06, 2.68), (0, 2.76)], "Iron", 12), block((0.58, 0, 2.28), (1.24, 0.05, 0.3), "TrimGreen", 0.02, (0, 2, 0)), block((0.58, -0.004, 2.28), (1.16, 0.052, 0.22), "TrimWhite", 0.01, (0, 2, 0)), tube([(0.04, 0, 2.02), (0.3, 0, 2.06), (0.42, 0, 2.14)], [0.016] * 3, M("Iron"), 6)]


def round_sign():
    """Goes round in circles, says the sign."""
    disc = [drum((0, 0, 0), 0.38, 0.04, "TrimWhite", sides=28), drum((0, 0, 0.012), 0.345, 0.036, "SignBlue", sides=28)]
    for i in range(3):
        a = math.tau * i / 3
        tip, wide = a + 1.75, 0.085
        disc += [tube([(math.cos(a + t) * 0.2, math.sin(a + t) * 0.2, 0.052) for t in (0, 0.4, 0.8, 1.2)], [0.028] * 4, M("TrimWhite"), 6), solid([(math.cos(a + 1.15) * (0.2 - wide), math.sin(a + 1.15) * (0.2 - wide), 0.064), (math.cos(a + 1.15) * (0.2 + wide), math.sin(a + 1.15) * (0.2 + wide), 0.064), (math.cos(tip) * 0.2, math.sin(tip) * 0.2, 0.064)], [(0, 1, 2)], "TrimWhite", smooth=False)]
    disc = join(disc)
    pivot(disc, (0, 0, 0))
    disc.rotation_euler = (math.radians(90), math.radians(9), 0)
    disc.location = (0, 0, 2.05)
    return [disc, drum((0, 0.04, 0), 0.045, 2.35, "Steel", sides=12), drum((0, 0.04, 0), 0.14, 0.06, "Stone", sides=14)]


def little_roof(w, d, z, mat="ClayRoofRed"):
    return [block((0, s * d * 0.24, z + 0.12), (w + rng.uniform(-0.03, 0.03), d * 0.6, 0.06), mat, 0.02, (s * -28, 0, 0)) for s in (-1, 1)] + [block((0, 0, z + 0.21), (w + 0.06, 0.1, 0.07), mat + "2", 0.02)]


def notice_board():
    """Posters come from Godot, on the front at y = -0.05."""
    return [block((s * 0.78, 0, 1.0), (0.13, 0.13, 2.0), "Wood", 0.03, (0, s * 1.5, 0)) for s in (-1, 1)] + [block((0, 0, 1.35), (1.45, 0.07, 1.0), "Rope", 0.01), block((0, -0.02, 1.88), (1.6, 0.14, 0.11), "Wood", 0.025), block((0, -0.02, 0.82), (1.6, 0.14, 0.11), "Wood", 0.025)] + little_roof(2.0, 0.7, 2.0)


def warning_sign():
    """A hand-made board on a stake."""
    return [block((0, 0.04, 0.5), (0.1, 0.06, 1.0), "Wood", 0.015, (0, 2, 0)), block((0, 0, 1.0), (1.02, 0.05, 0.28), "TrimWhite", 0.02, (0, -3, 0)), block((0.02, 0, 0.7), (0.9, 0.05, 0.25), "TrimWhite", 0.02, (0, 2, 0))] + [ball((s * 0.03, -0.028, z), 0.014, M("Iron"), detail=6) for s in (-1, 1) for z in (0.7, 1.0)]


# One metre of fence each, along x.
def fence_picket():
    out = [block((0, 0.035, z), (1.0, 0.045, 0.08), "TrimWhite", 0.015) for z in (0.22, 0.52)]
    for i in range(5):
        tall = 0.68 + rng.uniform(-0.05, 0.05)
        out.append(plate((-0.4 + i * 0.2, 0, 0), [(-0.065, 0.02), (0.065, 0.02), (0.065, tall), (0, tall + 0.1), (-0.065, tall)], 0.04, "TrimWhite", (0, rng.uniform(-5, 5), 0)))
    return out


def fence_iron():
    out = [block((0, 0, 0.1), (1.0, 0.24, 0.22), "BrickPink", 0.02), block((0, 0, 0.24), (1.02, 0.3, 0.08), "StoneLight", 0.02)] + [block((0, 0, z), (1.0, 0.035, 0.04), "Iron", 0) for z in (0.36, 0.74)]
    return out + [lathe((-0.417 + i * 0.1667, 0, 0.27), [(0.016, 0), (0.016, 0.52), (0.045, 0.56), (0, 0.72)], "Iron", 6) for i in range(6)]


def fence_stone():
    out = []
    for row in range(3):
        x = -0.5
        while x < 0.45:
            long = min(rng.uniform(0.22, 0.4), 0.5 - x)
            out.append(block((x + long / 2, rng.uniform(-0.02, 0.02), 0.1 + row * 0.18), (long - 0.015, 0.34 - row * 0.03, 0.175), rng.choice(("Stone", "StoneLight")), 0.045, (0, rng.uniform(-3, 3), 0)))
            x += long
    return out + [block((i, 0, 0.6), (0.49, 0.38, 0.1), "StoneLight", 0.035, (rng.uniform(-3, 3), rng.uniform(-2, 2), 0)) for i in (-0.25, 0.25)]


def fence_rope():
    return [lathe((-0.5, 0, 0), [(0.095, 0), (0.085, 0.6), (0.115, 0.63), (0.115, 0.7), (0, 0.76)], "Wood", 10), ring((-0.5, 0, 0.53), 0.092, 0.03, M("Rope"))] + [tube([(-0.5 + t, 0, z - 0.4 * t * (1 - t)) for t in (0, 0.25, 0.5, 0.75, 1.0)], [0.032] * 5, M("Rope"), 8) for z in (0.55, 0.32)]


def fence_gold():
    out = [block((0, 0, 0.08), (1.0, 0.24, 0.18), "StoneLight", 0.025), block((0, 0, 0.74), (1.0, 0.06, 0.06), "Gold", 0.02), block((0, 0, 0.23), (1.0, 0.05, 0.04), "Gold", 0)]
    for i in range(4):
        x = -0.375 + i * 0.25
        out += [lathe((x, 0, 0.18), [(0.02, 0), (0.02, 0.6), (0.055, 0.64), (0.02, 0.69), (0, 0.8)], "Gold", 8), ring((x + 0.125, 0, 0.48), 0.09, 0.016, M("Gold"), (90, 0, 0), (1, 1, 1.6))]
    return out


def gnome(hat="TrimRed", coat="TrimBlue"):
    """Garden gnome with a long nose and a coat with buttons."""
    out = [lathe((0, 0, 0.06), [(0.12, 0), (0.142, 0.012), (0.152, 0.05), (0.15, 0.09), (0.136, 0.14), (0.115, 0.185), (0.09, 0.23), (0.06, 0.26), (0, 0.272)], coat, 28), ring((0, 0, 0.16), 0.14, 0.02, M("Rubber")), block((0, -0.14, 0.16), (0.06, 0.02, 0.05), "Gold", 0.005), ball((0, -0.01, 0.36), (0.09, 0.085, 0.085), M("Skin"), detail=22)] + [ball((0, -0.142 + 0.012 * k, 0.215 + 0.05 * k), 0.011, M("Gold"), detail=8) for k in range(2)]
    tip = tube([(0, 0.005, 0.4), (0, 0.01, 0.46), (0, 0.02, 0.56), (0.02, 0.035, 0.66), (0.055, 0.052, 0.74)], [0.115, 0.098, 0.066, 0.034, 0.008], M(hat), 28)
    beard = plate((0, -0.08, 0.36), [(-0.09, 0), (0.09, 0), (0.075, -0.1), (0.035, -0.17), (0.0, -0.25), (-0.035, -0.17), (-0.075, -0.1)], 0.05, "Feather", (-8, 0, 0))
    out += [tip, ring((0, 0.0, 0.415), 0.108, 0.018, M(hat)), beard, ball((0, -0.115, 0.375), (0.025, 0.045, 0.025), M("Petal"), detail=10)]
    for s in (-1, 1):
        out += [ball((s * 0.035, -0.085, 0.4), 0.012, M("Rubber"), detail=8), tube([(s * 0.06, -0.02, 0.04), (s * 0.065, -0.13, 0.035)], [0.05, 0.045], M("Rubber"), 8), tube([(s * 0.1, 0, 0.28), (s * 0.17, -0.04, 0.2), (s * 0.1, -0.13, 0.18)], [0.038, 0.04, 0.032], M(coat), 8), ball((s * 0.085, -0.145, 0.18), 0.03, M("Skin"), detail=8), tube([(s * 0.01, -0.12, 0.35), (s * 0.06, -0.125, 0.34), (s * 0.1, -0.1, 0.37)], [0.018, 0.016, 0.005], M("Feather"), 6)]
    return out


def gnome_spy():
    """Keeps an eye on the burglars through his spyglass."""
    return gnome("DoorMustard", "TrimGreen") + [tube([(0.035, -0.1, 0.4), (0.04, -0.2, 0.41)], [0.022, 0.024], M("Gold"), 10), tube([(0.04, -0.2, 0.41), (0.045, -0.3, 0.42)], [0.03, 0.034], M("Gold"), 10)]


def logs():
    out = []
    for row, count in enumerate((5, 4, 3)):
        for i in range(count):
            x, z = (i - (count - 1) / 2) * 0.27, 0.14 + row * 0.225
            r, long, turn = rng.uniform(0.11, 0.135), rng.uniform(0.72, 0.9), rng.uniform(-0.05, 0.05)
            for part, k, mat in ((long, 1, "Bark"), (long + 0.014, 0.85, "Rope"), (long + 0.02, 0.4, "Cardboard")):
                bpy.ops.mesh.primitive_cylinder_add(vertices=10, radius=r * k, depth=part, location=(x, 0, z), rotation=(math.pi / 2, 0, turn))
                bpy.context.object.data.materials.append(M(mat))
                bpy.ops.object.shade_auto_smooth()
                out.append(bpy.context.object)
    return out + [drum((1.05, 0, 0), 0.24, 0.36, "Bark", 0.21, 12), drum((1.05, 0, 0.36), 0.2, 0.01, "Rope", sides=12), tube([(1.05, 0.02, 0.4), (1.2, 0.02, 0.72), (1.3, 0.02, 0.88)], [0.022, 0.022, 0.03], M("Wood"), 8), block((1.05, 0.02, 0.44), (0.26, 0.06, 0.15), "Steel", 0.02, (0, -25, 0))]


def bicycle():
    """Leans on nothing in particular; the basket is full of bread."""
    def pipe(points, r=0.026, mat="DoorTeal"):
        return tube(points, [r] * len(points), M(mat), 8)
    out = []
    for y in (-0.52, 0.52):
        out += [ring((0, y, 0.33), 0.3, 0.032, M("Rubber"), (0, 90, 0)), ring((0, y, 0.33), 0.265, 0.013, M("Steel"), (0, 90, 0)), ball((0, y, 0.33), (0.05, 0.035, 0.035), M("Steel"), detail=8), tube([(0, y - 0.35, 0.42), (0, y - 0.18, 0.64), (0, y + 0.1, 0.69), (0, y + 0.31, 0.53)], [0.02] * 4, M("DoorTeal"), 6)]
        out += [tube([(0, y, 0.33), (0, y + math.cos(a) * 0.27, 0.33 + math.sin(a) * 0.27)], [0.005, 0.005], M("Steel"), 4) for a in [math.tau * i / 8 for i in range(8)]]
    out += [pipe(p) for p in ([(0, -0.52, 0.33), (0, -0.38, 0.74), (0, -0.33, 0.94)], [(0, -0.38, 0.72), (0, 0.02, 0.32)], [(0, -0.36, 0.78), (0, 0.16, 0.74)], [(0, 0.02, 0.32), (0, 0.2, 0.9)], [(0, 0.52, 0.33), (0, 0.02, 0.32)], [(0, 0.52, 0.33), (0, 0.16, 0.74)])]
    out += [ball((0, 0.22, 0.93), (0.1, 0.16, 0.05), M("Bark"), detail=12), pipe([(-0.28, -0.18, 1.0), (-0.2, -0.34, 0.99), (0, -0.33, 0.96), (0.2, -0.34, 0.99), (0.28, -0.18, 1.0)], 0.018, "Steel"), ring((0, 0.02, 0.32), 0.085, 0.016, M("Steel"), (0, 90, 0)), block((0.1, 0.02, 0.2), (0.1, 0.06, 0.025), "Rubber", 0.005), block((-0.1, 0.02, 0.44), (0.1, 0.06, 0.025), "Rubber", 0.005)]
    return out + [lathe((0, -0.6, 0.76), [(0.13, 0), (0.18, 0.22), (0.2, 0.23), (0.17, 0.24), (0.12, 0.03), (0, 0.03)], "Rope", 14), tube([(-0.05, -0.6, 0.85), (0.02, -0.54, 1.06), (0.12, -0.5, 1.2)], [0.036, 0.04, 0.026], M("Cardboard"), 8), tube([(0.05, -0.65, 0.85), (0.0, -0.72, 1.08), (-0.02, -0.75, 1.16)], [0.036, 0.036, 0.022], M("Cardboard"), 8)]


def parcels():
    """A tower of deliveries that nobody has taken in."""
    out = []
    for x, y, z, w, d, h, turn in ((0, 0, 0, 0.66, 0.54, 0.4, 4), (0.03, 0.02, 0.4, 0.5, 0.42, 0.28, -9), (-0.05, 0, 0.68, 0.36, 0.32, 0.32, 14), (0.03, 0.01, 1.0, 0.24, 0.22, 0.12, -20), (0.58, -0.1, 0, 0.34, 0.38, 0.24, 25)):
        out += [block((x, y, z + h / 2), (w, d, h - 0.006), "Cardboard", 0.02, (0, 0, turn)), block((x, y, z + h / 2), (0.06, d + 0.008, h), "Rope", 0, (0, 0, turn))]
    return out


def boat():
    """Little rowing boat, now a flower bed."""
    n, m, verts, faces, names = 14, 9, [], [], []
    for skin in (1.0, 0.9):
        for i in range(n + 1):
            t = i / n * 2 - 1
            wide, keel, top = 0.52 * (1 - abs(t) ** 2.6 * (1.0 if t < 0 else 0.45)) * skin + 0.02, 0.03 + 0.14 * abs(t) ** 3, 0.48 + 0.2 * t * t
            for j in range(m):
                a = math.pi * j / (m - 1)
                verts.append((-math.cos(a) * wide, t * 1.25 * (skin * 0.5 + 0.5), top - math.sin(a) ** 0.7 * (top - keel) * skin))
    for s in range(2):
        for i in range(n):
            for j in range(m - 1):
                a = s * (n + 1) * m + i * m + j
                faces.append((a, a + 1, a + m + 1, a + m) if s else (a, a + m, a + m + 1, a + 1))
                names.append("Wood" if s else "TrimWhite" if j in (0, 1, m - 3, m - 2) else "TrimRed")
    out = [solid(verts, faces, names)]
    for s in (-1, 1):
        rim = [(s * (0.52 * (1 - abs(t) ** 2.6 * (1.0 if t < 0 else 0.45)) + 0.02), t * 1.25, 0.48 + 0.2 * t * t) for t in [i / 5 - 1 for i in range(11)]]
        out.append(tube(rim, [0.036] * 11, M("TrimBlue"), 8))
    out += [block((0, 1.23, 0.44), (0.58, 0.07, 0.46), "Wood", 0.02), block((0, 0.85, 0.48), (0.84, 0.2, 0.05), "Wood", 0.015), block((0, -0.1, 0.4), (0.8, 1.5, 0.1), "Soil", 0.02)]
    for y, w, mats in ((-0.55, 0.55, ("Sky", "Feather")), (0.02, 0.75, ("RedPaint", "Feather")), (0.48, 0.7, ("Sky", "Mustard"))):
        out += flower_heap((0, y, 0.45), (w, 0.55, 0.3), 16, 0.1, mats)
    return out + [tube([(0.25, 0.6, 0.6), (1.1, 0.45, 0.14)], [0.028, 0.028], M("Wood"), 8), block((1.2, 0.44, 0.08), (0.44, 0.17, 0.045), "TrimRed", 0.02, (0, 27, 0))]


def anchor():
    out = [tube([(0, 0, 0.12), (0, 0, 1.15)], [0.075, 0.06], M("Iron"), 10), ring((0, 0, 1.28), 0.12, 0.036, M("Iron"), (90, 0, 0)), tube([(-0.36, 0, 1.0), (0.36, 0, 1.0)], [0.045, 0.045], M("Wood"), 8), tube([(-0.52, 0, 0.46), (-0.34, 0, 0.18), (0, 0, 0.08), (0.34, 0, 0.18), (0.52, 0, 0.46)], [0.045, 0.065, 0.08, 0.065, 0.045], M("Iron"), 10)]
    out += [plate((s * 0.52, 0, 0.46), [(-0.13, -0.09), (0.13, -0.09), (0, 0.18)], 0.08, "Iron", (0, s * 28, 0)) for s in (-1, 1)]
    coil = [(math.cos(i * 0.8) * 0.1, math.sin(i * 0.8) * 0.1, 0.95 - i * 0.026) for i in range(28)] + [(0.34 + math.cos(i * 0.8) * 0.2, 0.1 + math.sin(i * 0.8) * 0.2, 0.03) for i in range(20)]
    return out + [tube(coil, [0.022] * len(coil), M("Rope"), 6)]


def lobster_pot():
    """The tenant looks happy with the place."""
    out = [block((0, 0, 0.04), (0.76, 0.5, 0.06), "Wood", 0.015)] + [tube([(x, y, z) for y, z in ((-0.23, 0.05), (-0.21, 0.28), (0, 0.44), (0.21, 0.28), (0.23, 0.05))], [0.024] * 5, M("Wood"), 6) for x in (-0.35, 0, 0.35)]
    out += [tube([(-0.37, y, z), (0.37, y, z)], [0.018, 0.018], M("Wood"), 6) for y, z in ((-0.22, 0.2), (0, 0.44), (0.14, 0.37), (0.22, 0.2))]
    for x in [-0.33 + i * 0.13 for i in range(5)]:
        out += [tube([(x + a, -0.22, 0.07), (x + b, -0.2, 0.28), (x + c, 0, 0.43)], [0.008] * 3, M("Rope"), 4) for a, b, c in ((0, 0.1, 0.14), (0.14, 0.04, 0))]
    out += [ball((0.05, -0.05, 0.14), (0.12, 0.085, 0.065), M("RedPaint"), detail=14)]
    for s in (-1, 1):
        out += [ball((0.05 + s * 0.14, -0.17, 0.13), (0.05, 0.065, 0.04), M("RedPaint"), detail=10), ball((0.05 + s * 0.036, -0.13, 0.21), 0.021, M("Feather"), detail=8), ball((0.05 + s * 0.036, -0.149, 0.212), 0.01, M("Rubber"), detail=6)]
    return out + [lathe((0.66, 0.1, 0.02), [(0, 0), (0.1, 0.03), (0.15, 0.14), (0.13, 0.26), (0.03, 0.34), (0.025, 0.5), (0, 0.5)], "Mustard", 14), ring((0.66, 0.1, 0.16), 0.145, 0.024, M("RedPaint"))]


def flamingo():
    """Goldie's are gold, of course."""
    out = [melt([ball((0, 0.06, 0.78), (0.14, 0.23, 0.13)), tube([(0, -0.08, 0.82), (0, -0.25, 0.92), (0, -0.16, 1.12), (0, -0.09, 1.28), (0, -0.21, 1.35)], [0.07, 0.05, 0.045, 0.045, 0.058])], M("Gold"), 0.02, 3, 0.6)] + leaves([ball((0, 0.16, 0.8), (0.12, 0.16, 0.1), M("Gold"), detail=8)], 60, 0.14, ("Gold",))
    return out + [tube([(0, -0.24, 1.35), (0, -0.34, 1.33), (0, -0.37, 1.24)], [0.036, 0.03, 0.01], M("Rubber"), 8), tube([(0.05, 0.08, 0.7), (0.05, 0.1, 0.38), (0.05, 0.06, 0)], [0.018] * 3, M("Gold"), 6), tube([(-0.05, 0.08, 0.7), (-0.05, -0.02, 0.45), (0.03, 0.09, 0.4)], [0.018] * 3, M("Gold"), 6)] + [ball((s * 0.048, -0.225, 1.37), 0.012, M("Rubber"), detail=6) for s in (-1, 1)]


def bust():
    """Goldie, by Goldie, in gold: a grand moustache, a monocle, a buttonhole and a very tall hat."""
    g = "Gold"
    out = [lathe((0, 0, 0), [(0.46, 0), (0.46, 0.08), (0.44, 0.1), (0.44, 0.15), (0.37, 0.19), (0.31, 0.26), (0.285, 0.34), (0.275, 0.78), (0.3, 0.83), (0.36, 0.88), (0.42, 0.92), (0.43, 0.96), (0.43, 1.0), (0.41, 1.02), (0, 1.02)], "StoneLight", 32)]
    out += [drum((math.cos(a) * 0.272, math.sin(a) * 0.272, 0.36), 0.024, 0.41, "StoneLight", sides=10) for a in [math.tau * (i + 0.5) / 14 for i in range(14)] if math.sin(a) > -0.6]
    out += [ring((0, 0, 0.835), 0.3, 0.016, M(g)), ring((0, 0, 0.25), 0.325, 0.016, M(g)), block((0, -0.285, 0.56), (0.38, 0.06, 0.2), g, 0.02), block((0, -0.312, 0.585), (0.28, 0.02, 0.03), "Iron", 0.005), block((0, -0.312, 0.53), (0.2, 0.02, 0.02), "Iron", 0.005)]
    chest = [ball((0, 0.01, 1.14), (0.35, 0.19, 0.2)), tube([(-0.27, 0.01, 1.17), (0, 0, 1.26), (0.27, 0.01, 1.17)], [0.1, 0.125, 0.1]), ball((0, -0.09, 1.13), (0.22, 0.15, 0.15)), tube([(0, 0, 1.18), (0, -0.01, 1.42)], [0.115, 0.1])] + [ball((s * 0.27, 0.01, 1.17), (0.12, 0.15, 0.12)) for s in (-1, 1)]
    head = [ball((0, -0.01, 1.6), (0.175, 0.175, 0.19)), ball((0, -0.045, 1.5), (0.155, 0.15, 0.12)), ball((0, -0.13, 1.435), (0.075, 0.06, 0.05)), ball((0, -0.225, 1.565), (0.05, 0.07, 0.052)), tube([(0, -0.17, 1.65), (0, -0.215, 1.59)], [0.026, 0.04])]
    head += [ball((s * 0.1, -0.13, 1.545), (0.06, 0.06, 0.05)) for s in (-1, 1)] + [ball((s * 0.182, 0.0, 1.585), (0.028, 0.045, 0.06)) for s in (-1, 1)]
    out += [melt(chest, M(g), 0.014, 3, 0.6), melt(head, M(g), 0.011, 2, 0.6)]
    for s in (-1, 1):
        out += [tube([(s * 0.005, -0.235, 1.505), (s * 0.07, -0.24, 1.482), (s * 0.15, -0.205, 1.49), (s * 0.205, -0.17, 1.54), (s * 0.19, -0.165, 1.575), (s * 0.17, -0.17, 1.56)], [0.03, 0.036, 0.027, 0.017, 0.011, 0.007], M(g), 10)]
        out += [ball((s * 0.07, -0.158, 1.635), (0.03, 0.022, 0.026), M(g), detail=14), tube([(s * 0.03, -0.178, 1.685 - 0.012), (s * 0.075, -0.182, 1.7), (s * 0.125, -0.145, 1.685)], [0.012, 0.017, 0.008], M(g), 8)]
        out += [ball((s * (0.168 + 0.004 * k), 0.02 + 0.035 * k, 1.53 + 0.05 * (k % 3)), (0.03, 0.035, 0.032), M(g), detail=10) for k in range(5)]
        out += [solid([(s * 0.035, -0.225, 1.3), (s * 0.2, -0.14, 1.33), (s * 0.225, -0.165, 1.24), (s * 0.16, -0.21, 1.22), (s * 0.19, -0.215, 1.18), (s * 0.02, -0.258, 1.06)], [(0, 1, 2, 3, 4, 5)[::s]], g, False), tube([(s * 0.02, -0.258, 1.06), (s * 0.19, -0.217, 1.18), (s * 0.16, -0.212, 1.22), (s * 0.225, -0.167, 1.24), (s * 0.2, -0.142, 1.33)], [0.011] * 5, M(g), 8)]
        out += [ball((s * 0.055, -0.185, 1.36), (0.055, 0.032, 0.036), M(g), (0, s * 14, 0), 12)]
    out += [ball((0, -0.2, 1.36), (0.02, 0.022, 0.022), M(g), detail=10)] + [ball((0, -0.262 + 0.01 * k, 1.03 + 0.0 - 0.045 * k), 0.015, M(g), detail=8) for k in range(1)] + [ball((0.165 + 0.018 * math.cos(a), -0.19, 1.275 + 0.018 * math.sin(a)), (0.013, 0.012, 0.013), M(g), detail=8) for a in [math.tau * i / 5 for i in range(5)]]
    out += [ring((0.07, -0.183, 1.635), 0.047, 0.0085, M(g), (90, 0, 0)), tube([(0.115, -0.175, 1.62), (0.15, -0.2, 1.5), (0.13, -0.23, 1.36), (0.12, -0.225, 1.25)], [0.005] * 4, M(g), 6)]
    out += [lathe((0, 0, 1.735), [(0.17, 0.0), (0.26, 0.006), (0.29, 0.03), (0.285, 0.042), (0.25, 0.026), (0.172, 0.03), (0.163, 0.09), (0.166, 0.2), (0.19, 0.33), (0.186, 0.342), (0, 0.345)], g, 36), ring((0, 0, 1.79), 0.168, 0.014, M("Iron"), stretch=(1, 1, 1.8))]
    return out


def golden_toilet():
    g = "Gold"
    out = [lathe((0, -0.08, 0), [(0.18, 0), (0.18, 0.05), (0.12, 0.12), (0.12, 0.2), (0.22, 0.34), (0.24, 0.42), (0.18, 0.42), (0.16, 0.34), (0, 0.34)], g, 20), ring((0, -0.08, 0.43), 0.205, 0.035, M(g)), block((0, 0.22, 0.6), (0.46, 0.2, 0.42), g, 0.05), block((0, 0.22, 0.83), (0.5, 0.25, 0.06), g, 0.025), ball((0, 0.22, 0.88), (0.04, 0.04, 0.025), M("Feather"), detail=10)]
    return out + flower_heap((0, -0.08, 0.42), (0.32, 0.32, 0.28), 16, 0.1, ("Violet", "Petal", "Feather"))


def urn():
    return [lathe((0, 0, 0), [(0.19, 0), (0.19, 0.06), (0.07, 0.13), (0.07, 0.2), (0.19, 0.34), (0.23, 0.54), (0.16, 0.64), (0.25, 0.7), (0.25, 0.75), (0.17, 0.72), (0, 0.68)], "Gold", 18)] + [ring((s * 0.23, 0, 0.5), 0.08, 0.02, M("Gold"), (90, 0, 0)) for s in (-1, 1)] + flower_heap((0, 0, 0.72), (0.36, 0.36, 0.28), 14, 0.1, ("Violet", "Feather"))


def topiary_goose():
    out = [lathe((0, 0, 0), [(0.22, 0), (0.3, 0.3), (0.35, 0.3), (0.35, 0.4), (0.28, 0.4), (0.27, 0.33), (0, 0.33)], "ClayRoofRed2", 18), drum((0, 0, 0.3), 0.045, 0.4, "Bark", sides=8)]
    body = melt([ball((0, 0.12, 0.88), (0.31, 0.47, 0.29)), ball((0, 0.58, 1.04), (0.12, 0.18, 0.1)), tube([(0, -0.18, 0.97), (0, -0.34, 1.32), (0, -0.27, 1.62)], [0.18, 0.12, 0.11]), ball((0, -0.31, 1.68), (0.13, 0.18, 0.13)), ball((0, -0.5, 1.65), (0.065, 0.11, 0.05))], M("LeafDark"), 0.045, 2, 0.4)
    return out + [body] + leaves([body], 620, 0.12, ("Leaf", "Leaf", "LeafLight", "LeafDark"))


def laundry():
    """Gordon's washing between two poles, 3.4 m apart. The cloth moves in the wind."""
    out = [drum((s * 1.7, 0, 0), 0.065, 2.05, "Wood", 0.05, 10) for s in (-1, 1)] + [block((s * 1.7, 0, 1.93), (0.08, 0.5, 0.08), "Wood", 0.02) for s in (-1, 1)] + [tube([(-1.7, 0, 1.95), (0, 0, 1.82), (1.7, 0, 1.95)], [0.014] * 3, M("Rope"), 6)]
    johns = [(-0.22, 0), (0.22, 0), (0.27, -0.3), (0.22, -1.0), (0.07, -1.0), (0.02, -0.42), (-0.02, -0.42), (-0.07, -1.0), (-0.22, -1.0), (-0.27, -0.3)]
    shirt = [(-0.16, 0), (0.16, 0), (0.45, -0.26), (0.34, -0.38), (0.21, -0.26), (0.24, -0.72), (-0.24, -0.72), (-0.21, -0.26), (-0.34, -0.38), (-0.45, -0.26)]
    pants = [(-0.26, 0), (0.26, 0), (0.33, -0.44), (0.05, -0.44), (0, -0.24), (-0.05, -0.44), (-0.33, -0.44)]
    sock = [(-0.055, 0), (0.055, 0), (0.055, -0.22), (0.17, -0.27), (0.17, -0.35), (0, -0.36), (-0.055, -0.29)]
    out += [plate((x, 0, z), cut, 0.03, mat) for x, z, cut, mat in ((-1.15, 1.87, johns, "ClothRed"), (-0.35, 1.84, shirt, "ClothBlue"), (0.44, 1.84, pants, "ClothWhite"), (0.98, 1.87, sock, "ClothBlue"), (1.3, 1.9, sock, "ClothRed"))]
    out += [plate((0.44 + x, -0.02, 1.84 + z), [(-0.045, 0), (0, -0.055), (0.045, 0), (0.022, 0.03), (0, 0.008), (-0.022, 0.03)], 0.012, "ClothRed") for x, z in ((-0.16, -0.09), (0.02, -0.13), (0.18, -0.08), (-0.2, -0.3), (0.19, -0.3))]
    return out + [block((x, 0, 1.88), (0.025, 0.06, 0.1), "Mustard", 0) for x in (-1.32, -0.98, -0.48, -0.22, 0.24, 0.62, 0.98, 1.3)]


def cone():
    return [block((0, 0, 0.025), (0.42, 0.42, 0.05), "Orange", 0.02), lathe((0, 0, 0.04), [(0.178, 0), (0.17, 0.012), (0.158, 0.02), (0.12, 0.2)], "Orange", 32), lathe((0, 0, 0.24), [(0.12, 0), (0.123, 0.004), (0.088, 0.166), (0.085, 0.17)], "TrimWhite", 32), lathe((0, 0, 0.41), [(0.085, 0), (0.066, 0.085)], "Orange", 32), lathe((0, 0, 0.495), [(0.066, 0), (0.05, 0.07)], "TrimWhite", 32), lathe((0, 0, 0.565), [(0.05, 0), (0.036, 0.07), (0.034, 0.085), (0.026, 0.088), (0.022, 0.07)], "Orange", 32)] + [block((s * 0.17, t * 0.17, 0.055), (0.05, 0.05, 0.02), "Orange", 0.008) for s in (-1, 1) for t in (-1, 1)]


def rocks():
    """Three weathered boulders with chipped edges and moss on the side that never sees the sun."""
    out = []
    for x, y, r in ((0, 0, 0.36), (0.42, -0.12, 0.23), (-0.34, -0.2, 0.18)):
        bpy.ops.mesh.primitive_ico_sphere_add(subdivisions=4, radius=1)
        obj = bpy.context.object
        cuts = [(Vector((rng.uniform(-1, 1), rng.uniform(-1, 1), rng.uniform(-0.35, 1))).normalized(), rng.uniform(0.62, 0.86)) for _ in range(11)]
        for v in obj.data.vertices:
            p = v.co.copy()
            for way, far in cuts:  # flat faces where pieces broke off, with soft edges
                over = p.dot(way) - far
                if over > 0:
                    p -= way * over * 0.92
            v.co = p * (1 + 0.018 * math.sin(p.x * 11 + p.y * 7) * math.sin(p.z * 13))
        obj.scale = (r * 1.15, r * 0.95, r * 0.86)
        obj.rotation_euler = (0, 0, rng.uniform(0, 6))
        obj.location = (x, y, r * 0.42)
        select(obj)
        bpy.ops.object.transform_apply(location=False)
        obj.data.materials.append(M("Stone"))
        obj.data.materials.append(M("StoneLight"))
        obj.data.materials.append(M("LeafDark"))
        for face in obj.data.polygons:
            c = face.center
            if face.normal.z > 0.55 and math.sin(c.x / r * 3 + 1) + math.sin(c.y / r * 4) > 0.75:
                face.material_index = 2
            elif face.normal.z > 0.82:
                face.material_index = 1
        bpy.ops.object.shade_smooth()
        out.append(obj)
    return out


def daisies():
    """A patch of wild flowers: round petals in a saucer, a dome in the middle, bent stems and broad leaves."""
    verts, faces, names, stems = [], [], [], []
    for i in range(10):
        x, y, z = rng.gauss(0, 0.19), rng.gauss(0, 0.19), rng.uniform(0.14, 0.36)
        foot = Vector((x * 0.75, y * 0.75, 0))
        head = Vector((x, y, z))
        stems.append(tube([foot, (foot + head) / 2 + Vector((rng.uniform(-0.02, 0.02), 0, 0.02)), head], [0.007, 0.006, 0.006], M("Leaf"), 5))
        out = Vector((rng.uniform(-0.35, 0.35), rng.uniform(-0.5, 0.15), 0.9)).normalized()
        a = out.cross(Vector((0.3, 0.2, 1.0))).normalized()
        b = out.cross(a)
        mat = rng.choice(("Feather", "Feather", "Mustard", "Violet", "Petal"))
        count, k = rng.choice((7, 8, 9)), rng.uniform(0.05, 0.068)
        for p in range(count):
            angle = math.tau * p / count
            along, across = a * math.cos(angle) + b * math.sin(angle), b * math.cos(angle) - a * math.sin(angle)
            wide = 1.25 * math.pi / count
            n = len(verts)
            lift = 0.006 * (p % 2)
            for far, half, up in ((0.16, 0.35, 0.02), (0.55, 0.95, 0.16), (0.86, 0.85, 0.2), (1.0, 0.35, 0.17)):
                for s in (-1, 1):
                    verts.append(head + (along * far + across * s * half * wide * 0.8 + out * (up + (0.05 if s else 0))) * k + out * lift)
                verts.append(head + (along * far + out * (up - 0.07)) * k + out * lift)
            for r in range(3):
                q = n + r * 3
                faces += [(q, q + 2, q + 5, q + 3), (q + 2, q + 1, q + 4, q + 5)]
                names += [mat, mat]
        dome = ball(head + out * k * 0.1, (k * 0.3, k * 0.3, k * 0.22), M("Orange" if mat != "Mustard" else "Wood"), detail=8)
        stems.append(dome)
        for s in range(2):
            turn = rng.uniform(0, math.tau)
            n, way = len(verts), Vector((math.cos(turn), math.sin(turn), 0))
            wide = Vector((-way.y, way.x, 0)) * 0.018
            verts += [foot, foot + way * 0.05 + wide + Vector((0, 0, 0.05)), foot + way * 0.11 + Vector((0, 0, 0.07)), foot + way * 0.05 - wide + Vector((0, 0, 0.05))]
            faces += [(n, n + 1, n + 2), (n, n + 2, n + 3)]
            names += ["Leaf", "Leaf"]
    return [solid(verts, faces, names, smooth=True)] + stems + tuft(0.24, 18)


def tuft(spread=0.13, count=11):
    """A soft cushion of bent blades, for thousands of copies. The colors come from grass.gdshader."""
    verts, faces = [], []
    for i in range(count):
        a, r, tall, lean, wide = math.tau * i * 0.382 + rng.uniform(-0.3, 0.3), spread * math.sqrt((i + 0.5) / count), rng.uniform(0.11, 0.2), rng.uniform(0.03, 0.1), rng.uniform(0.018, 0.027)
        x, y, cos, sin, n = math.cos(a) * r, math.sin(a) * r, math.cos(a), math.sin(a), len(verts)
        side = a + rng.uniform(0.6, 2.4)
        sx, sy = math.cos(side) * wide, math.sin(side) * wide
        verts += [(x - sx, y - sy, 0), (x + sx, y + sy, 0), (x + cos * lean * 0.35 + sx * 0.9, y + sin * lean * 0.35 + sy * 0.9, tall * 0.6), (x + cos * lean * 0.35 - sx * 0.9, y + sin * lean * 0.35 - sy * 0.9, tall * 0.6), (x + cos * lean, y + sin * lean, tall)]
        faces += [(n, n + 1, n + 2, n + 3), (n + 3, n + 2, n + 4)]
    return [solid(verts, faces, "LeafLight", smooth=False)]


def post_box():
    """Stout and round, with a mouth that seems to smile."""
    out = [lathe((0, 0, 0), [(0.3, 0), (0.3, 0.12), (0.26, 0.16)], "Iron", 20), lathe((0, 0, 0.14), [(0.25, 0), (0.255, 1.0), (0.3, 1.04), (0.31, 1.1), (0.27, 1.14), (0.2, 1.24), (0.07, 1.31), (0, 1.32)], "TrimRed", 20)]
    return out + [block((0, -0.25, 1.0), (0.3, 0.05, 0.06), "Rubber", 0.01), block((0, -0.27, 1.05), (0.34, 0.08, 0.03), "TrimRed", 0.012), block((0, -0.25, 0.72), (0.2, 0.03, 0.26), "TrimWhite", 0.01), block((0, -0.245, 0.45), (0.3, 0.03, 0.02), "Gold", 0.005), block((-0.03, -0.29, 1.0), (0.17, 0.09, 0.012), "Feather", 0, (12, 0, 5))]


def bus_stop():
    """Shelter, 2.8 m wide; sign pole on the left."""
    out = [block((s * 1.32, y, 1.15), (0.1, 0.1, 2.3), "TrimGreen", 0.02) for s in (-1, 1) for y in (-0.5, 0.5)] + [block((0, 0.5, z), (2.6, 0.08, 0.1), "TrimGreen", 0.02) for z in (0.5, 1.3, 2.2)]
    out += [block((-1.05 + i * 0.3, 0.5, 0.9), (0.26, 0.04, 0.76), "Wood", 0.015) for i in range(8)] + [block((s * 1.32, 0, 0.9), (0.05, 0.9, 0.76), "Wood", 0.015) for s in (-1, 1)] + [block((s * 1.32, 0, z), (0.08, 0.95, 0.08), "TrimGreen", 0.015) for s in (-1, 1) for z in (0.5, 1.3)]
    roof = shingle_sheet(3.2, 1.7)
    roof.location = (0, 0, 2.42)
    roof.rotation_euler.x = math.radians(9)
    out += [roof, block((0, 0.26, 0.45), (2.3, 0.4, 0.07), "Wood", 0.02)] + [block((s * 0.9, 0.3, 0.22), (0.08, 0.3, 0.42), "Iron", 0.015) for s in (-1, 1)]
    return out + [drum((-1.95, -0.35, 0), 0.05, 3.3, "Steel", sides=10), block((-1.95, -0.38, 3.05), (0.5, 0.05, 0.42), "DoorMustard", 0.06), block((-1.95, -0.4, 1.45), (0.36, 0.04, 0.5), "TrimWhite", 0.015)]


def shingle_sheet(w, d):
    """Flat piece of tiled roof."""
    out, rows, count = [block((0, 0, -0.02), (w, d, 0.06), "Wood", 0.01)], round(d / 0.3), round(w / 0.32)
    for i in range(rows):
        for j in range(count):
            out.append(block((-w / 2 + (j + 0.5) * w / count, -d / 2 + (i + 0.5) * d / rows, 0.04 + rng.uniform(0, 0.015)), (w / count - 0.012, d / rows + 0.06, 0.04), rng.choice(("ClayRoofGreen", "ClayRoofGreen", "ClayRoofGreen2")), 0.012, (4, 0, rng.uniform(-1.5, 1.5))))
    obj = join(out)
    pivot(obj, (0, 0, 0))
    return obj


def shop(kind):
    """Shopfront with a flat above it, about 7 m wide. The sign's words are added in Godot at z = 3.15."""
    wall, paint_, roof, awning = (("ClayCream", "TrimGreen", "ClayRoofRed", "TrimRed"), ("BrickPink", "TrimBlue", "ClayRoofBlue", "TrimBlue"), ("Mint", "TrimBrown", "ClayRoofPurple", "DoorMustard"))[kind]
    w, d, h, f = 6.6 + kind * 0.3, 6.0, 6.0 + 0.5 * kind, -3.0
    out = [block((0, 0, h / 2), (w, d, h), wall, 0.03), block((0, f - 0.08, 0.3), (w + 0.1, 0.3, 0.6), paint_, 0.03), block((0, f - 0.12, 3.15), (w + 0.1, 0.34, 0.62), paint_, 0.05), block((0, f - 0.2, 3.52), (w + 0.4, 0.5, 0.12), "Trim", 0.03)]
    out += [block((s * (w / 2 - 0.12), f - 0.1, 1.6), (0.34, 0.3, 3.0), paint_, 0.04) for s in (-1, 1)] + [block((s * 0.75, f - 0.1, 1.6), (0.22, 0.28, 3.0), paint_, 0.03) for s in (-1, 1)]
    for s in (-1, 1):  # display windows with goods in silhouette
        x, wide = s * (w / 4 + 0.32), w / 2 - 1.1
        out += [block((x, f - 0.02, 1.7), (wide, 0.06, 2.1), "WindowGlow", 0), block((x, f - 0.08, 0.68), (wide, 0.14, 0.1), "Trim", 0.02)] + [block((x + (i - 1) * wide / 3, f - 0.08, 1.7), (0.05, 0.06, 2.1), "Trim", 0) for i in (0.5, 1.5)] + [block((x, f - 0.08, 2.25), (wide, 0.06, 0.05), "Trim", 0)]
        for i in range(6):
            px, tall = x - wide * 0.42 + i * wide * 0.168, rng.uniform(0.18, 0.5)
            out.append(plate((px, f - 0.055, 0.73), [(-0.1, 0), (0.1, 0), (0.13, tall * 0.5), (0.06, tall * 0.8), (0.07, tall), (-0.07, tall), (-0.06, tall * 0.8), (-0.13, tall * 0.5)] if i % 2 else [(-0.13, 0), (0.13, 0), (0.13, tall * 0.7), (-0.13, tall * 0.7)], 0.012, rng.choice(("Shadowy", "CurtainRed", "Shadowy", "CurtainGreen"))))
        for i in range(7):  # awning
            k = (wide + 0.3) / 7
            ax, mat = x - (wide + 0.3) / 2 + (i + 0.5) * k, awning if i % 2 else "TrimWhite"
            verts = [(ax - k / 2, f - 0.1, 2.9), (ax + k / 2, f - 0.1, 2.9), (ax + k / 2, f - 1.1, 2.45), (ax - k / 2, f - 1.1, 2.45), (ax + k / 2, f - 1.12, 2.25), (ax, f - 1.12, 2.18), (ax - k / 2, f - 1.12, 2.25)]
            out.append(solid(verts, [(0, 3, 2, 1), (3, 6, 5, 4, 2)], mat, smooth=False))
        out += [block((s * 1.9, f - 0.02, 4.75), (1.2, 0.08, 1.5), "Trim", 0.02), block((s * 1.9, f - 0.05, 4.75), (0.98, 0.06, 1.28), "WindowGlow" if s + kind else "WindowDark", 0), block((s * 1.9, f - 0.09, 4.75), (0.05, 0.04, 1.28), "Trim", 0), block((s * 1.9, f - 0.09, 4.9), (0.98, 0.04, 0.05), "Trim", 0), block((s * 1.9, f - 0.12, 3.96), (1.4, 0.26, 0.1), "Trim", 0.02)]
    out += [block((0, f - 0.04, 1.35), (1.2, 0.1, 2.5), "Door" + ("Red", "Mustard", "Teal")[kind], 0.02), block((0, f - 0.1, 1.75), (0.8, 0.04, 1.2), "WindowGlow", 0), ball((0.45, f - 0.16, 1.15), 0.05, M("Gold"), detail=10), block((0, f - 0.12, 1.62), (0.4, 0.02, 0.2), "TrimWhite", 0.01, (0, 5, 0))]
    slope, angle = math.hypot(d / 2 + 0.3, 2.3), math.degrees(math.atan2(2.3, d / 2 + 0.3))
    out.append(solid([(s * w / 2, y, z) for s in (-1, 1) for y, z in ((-d / 2, h), (d / 2, h), (0, h + 2.2))], [(0, 2, 1), (3, 4, 5)], wall, smooth=False))
    for s in (-1, 1):
        rows = 8
        for i in range(rows):
            t = (i + 0.5) / rows
            out.append(block((0, s * (d / 2 + 0.3) * (1 - t), h + 2.3 * t + 0.06), (w + 0.5 + rng.uniform(-0.04, 0.04), slope / rows + 0.1, 0.08), roof if i % 2 else roof + "2", 0.02, (s * -(angle - 4), 0, 0)))
    return out + [block((w * 0.3, 0.4, h + 2.2), (0.8, 0.7, 2.0), "Brick", 0.03, (0, 4, 0)), block((w * 0.3 + 0.07, 0.4, h + 3.2), (0.98, 0.88, 0.16), "Stone", 0.03, (0, 4, 0))]


def shop_a():
    return shop(0)


def shop_b():
    return shop(1)


def shop_c():
    return shop(2)


def power_pole():
    """Wires are strung in Godot between the insulators at x = -0.8, 0.8 and z = 5.95."""
    out = [tube([(0, 0, -0.1), (0.05, 0, 3), (-0.03, 0, 6.3)], [0.15, 0.13, 0.1], M("Bark"), 10), block((0, -0.1, 5.7), (2.0, 0.12, 0.14), "Wood", 0.02, (0, 2, 0)), block((0.35, -0.1, 5.4), (0.05, 0.05, 0.75), "Iron", 0, (0, 45, 0)), block((-0.35, -0.1, 5.4), (0.05, 0.05, 0.75), "Iron", 0, (0, -45, 0))]
    return out + [lathe((s * 0.8, -0.1, 5.76), [(0.03, 0), (0.07, 0.05), (0.05, 0.09), (0.07, 0.13), (0, 0.2)], "Feather", 10) for s in (-1, 1)]


PIECES = {f.__name__: f for f in (curbs, grate, manhole, bench, bin_can, raccoon, cat, goose_awake, goose_asleep, street_sign, round_sign, notice_board, warning_sign, fence_picket, fence_iron, fence_stone, fence_rope, fence_gold, gnome, gnome_spy, logs, bicycle, parcels, boat, anchor,
                                  lobster_pot, flamingo, bust, golden_toilet, urn, topiary_goose, laundry, cone, rocks, daisies, tuft, post_box, bus_stop, shop_a, shop_b, shop_c, power_pole)}
