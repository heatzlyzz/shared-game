"""Kitchen and dining room."""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from furn import *


def cabinet(top=0.88):
    return [box(-0.43, 0.43, -0.22, 0.29, 0, 0.10, "wood_dark", 0.006)] + carcass(-0.45, 0.45, -0.265, 0.30, 0.09, top, "teal", "teal_light", 0.055)


def counter():
    p = cabinet() + planks(-0.45, 0.45, -0.295, 0.31, 0.88, 0.92, 4, ("wood_light", "wood"), 0.007)
    p += drawer(-0.435, -0.005, 0.70, 0.865, -0.265, "teal", kind="bar") + drawer(0.005, 0.435, 0.70, 0.865, -0.265, "teal", kind="bar")
    p += panel(-0.435, -0.005, 0.115, 0.69, -0.265, "teal", "teal_light") + panel(0.005, 0.435, 0.115, 0.69, -0.265, "teal", "teal_light")
    p += [pull(s * 0.035, -0.285, 0.56, 0.11, upright=True) for s in (-1, 1)]
    p += [hinge(s * 0.437, z, -0.285, s, 0.045) for s in (-1, 1) for z in (0.20, 0.61)]
    # Knife cuts from many hurried breakfasts, and the corner of a tea towel shut in the drawer
    p += [rope([(x, y, 0.9199), (x + dx, y + dy, 0.9199)], 0.0007, "wood_dark", 4) for x, y, dx, dy in ((0.12, -0.12, 0.09, 0.05), (0.14, -0.14, 0.10, 0.045), (0.15, -0.10, 0.05, 0.05), (0.19, -0.16, 0.06, 0.07))]
    for k, mat in enumerate(("cream", "red", "cream", "red", "cream")):
        a, b = 0.10 + k * 0.022, 0.10 + (k + 1) * 0.022
        low = [0.70 - 0.085 * (1 - abs(x - 0.155) / 0.075) for x in (a, b)]
        p.append(loft([[(a, -0.2885, 0.704), (b, -0.2885, 0.704), (b, -0.2855, 0.704), (a, -0.2855, 0.704)], [(a, -0.295, 0.692), (b, -0.295, 0.692), (b, -0.291, 0.692), (a, -0.291, 0.692)], [(a, -0.293, low[0]), (b, -0.293, low[1]), (b, -0.289, low[1]), (a, -0.289, low[0])]], mat))
    return p


def sink():
    p = cabinet(0.60)
    p += [box(s * 0.45, s * 0.375, -0.265, 0.30, 0.601, 0.88, "teal", 0.006) for s in (-1, 1)] + [box(-0.40, 0.40, 0.20, 0.30, 0.59, 0.88, "teal", 0.006)]
    # Wooden top around the hole
    p += [box(s * 0.45, s * 0.372, -0.295, 0.31, 0.88, 0.92, "wood_light", 0.007) for s in (-1, 1)] + [box(-0.3712, 0.3712, 0.165, 0.31, 0.88, 0.92, "wood", 0.007)]

    # Deep farmhouse basin
    def ring(a, y0, y1, z, r):
        return [(x, y, z) for x, y in rrect(-a, a, y0, y1, r, 4)]
    p.append(loft([ring(0.355, -0.285, 0.155, 0.62, 0.03), ring(0.37, -0.30, 0.17, 0.635, 0.035), ring(0.37, -0.30, 0.17, 0.895, 0.035), ring(0.363, -0.293, 0.163, 0.905, 0.03),
                   ring(0.335, -0.262, 0.135, 0.905, 0.035), ring(0.327, -0.254, 0.127, 0.895, 0.04), ring(0.315, -0.242, 0.115, 0.69, 0.05), ring(0.28, -0.21, 0.08, 0.668, 0.06)], "white"))
    # a chip where the frying pan won, and two flutes along the apron
    p += [ball((0.24, -0.297, 0.893), (0.014, 0.006, 0.010), "book_night", detail=8)] + [box(-0.33, 0.33, -0.3025, -0.297, z, z + 0.007, "white", 0.003) for z in (0.655, 0.672)]
    p += [cyl((0, -0.06, 0.664), 0.036, 0.007, "steel", 0.003, 20), cyl((0, -0.06, 0.6705), 0.022, 0.002, "black", 0.0005, 16)]
    p += panel(-0.435, -0.005, 0.115, 0.585, -0.265, "teal", "teal_light") + panel(0.005, 0.435, 0.115, 0.585, -0.265, "teal", "teal_light")
    p += [pull(-0.22, -0.285, 0.545, 0.26), pull(0.22, -0.285, 0.545, 0.26)] + [hinge(s * 0.437, z, -0.285, s, 0.045) for s in (-1, 1) for z in (0.19, 0.50)]
    p += towel(-0.30, -0.15, -0.307, 0.545, 0.25, back=0.03)
    # Yesterday's plate and a mug still soaking
    p += [lathe([(0.05, 0), (0.085, 0.008), (0.105, 0.02), (0.10, 0.021), (0.08, 0.012), (0, 0.007)], (-0.17, -0.03, 0.70), "glaze_gold", 24, (24, 0, 10)),
          lathe([(0.032, 0), (0.036, 0.004), (0.036, 0.075), (0.031, 0.075), (0.030, 0.01), (0, 0.008)], (0.17, 0.0, 0.668), "glaze_red", 18),
          rope([(0.20, 0.0, 0.727), (0.226, 0.0, 0.722), (0.226, 0.0, 0.695), (0.20, 0.0, 0.688)], 0.005, "glaze_red", 6)]
    tap = [lathe([(0.036, 0), (0.036, 0.004), (0.026, 0.010), (0.02, 0.022), (0.0165, 0.05)], (0, 0.225, 0.918), "brass", 20), rope(curve([(0, 0.225, 0.925), (0, 0.225, 1.08), (0, 0.20, 1.17), (0, 0.12, 1.20), (0, 0.045, 1.17), (0, 0.03, 1.10)], 6), 0.0125, "brass", 12),
           lathe([(0.0125, 0), (0.0175, 0.003), (0.0175, 0.012), (0.015, 0.014), (0.0175, 0.016), (0.0175, 0.028), (0.0125, 0.03)], (0, 0.03, 1.08), "brass", 14), clay.ring((0, 0.225, 1.06), 0.0135, 0.004, M("brass")), ball((0.0, 0.03, 1.072), (0.004, 0.004, 0.007), "glaze_blue", detail=8)]
    for s, dot in ((-1, "glaze_red"), (1, "glaze_blue")):
        tap += [lathe([(0.026, 0), (0.026, 0.004), (0.017, 0.012), (0.019, 0.032), (0.008, 0.04), (0.007, 0.055)], (s * 0.11, 0.225, 0.918), "brass", 16), ball((s * 0.11, 0.225, 0.98), (0.013, 0.013, 0.009), dot, detail=10)]
        for c, d in ((0.8, 0.6), (-0.6, 0.8)):
            tap += [rope([(s * 0.11 - 0.036 * c, 0.225 - 0.036 * d, 0.972), (s * 0.11 - 0.02 * c, 0.225 - 0.02 * d, 0.972), (s * 0.11 + 0.02 * c, 0.225 + 0.02 * d, 0.972), (s * 0.11 + 0.036 * c, 0.225 + 0.036 * d, 0.972)], [0.0075, 0.005, 0.005, 0.0075], "white", 8)]
    return {"kitchen_sink": (p, None), "Tap": (tap, None)}


def digit(x, segments):
    """Glowing seven-segment digit on the stove clock."""
    w, h = 0.017, 0.017
    places = {"a": (0, h, 1), "g": (0, 0, 1), "d": (0, -h, 1), "b": (w / 2, h / 2, 0), "c": (w / 2, -h / 2, 0), "f": (-w / 2, h / 2, 0), "e": (-w / 2, -h / 2, 0)}
    out = []
    for s in segments:
        dx, dz, lie = places[s]
        a, b = (0.0075, 0.0018) if lie else (0.0018, 0.0070)
        out.append(tile(x + dx - a, x + dx + a, 0.816 + dz - b, 0.816 + dz + b, -0.2945, "clocklight", 0.001, 0.0004))
    return out


def stove():
    p = [box(-0.38, 0.38, -0.23, 0.30, 0, 0.07, "enamel_dark", 0.006), box(-0.4, 0.4, -0.27, 0.325, 0.06, 0.89, "enamel_cream", 0.012), box(-0.4, 0.4, -0.285, 0.325, 0.88, 0.908, "steel", 0.01),
         box(-0.37, 0.37, -0.25, 0.29, 0.90, 0.912, "iron", 0.004)]
    # side panels pressed into the metal
    p += [box(s * 0.396, s * 0.4025, -0.21, 0.27, 0.13, 0.82, "enamel_cream", 0.003) for s in (-1, 1)]
    # Burners: flat iron stars, their tops are level at 0.92
    for x, y, r in ((-0.19, -0.12, 0.10), (0.19, -0.12, 0.085), (-0.19, 0.155, 0.085), (0.19, 0.155, 0.10)):
        p += [cyl((x, y, 0.908), r, 0.0055, "black", 0.002, 24), cyl((x, y, 0.91), r * 0.4, 0.008, "steel", 0.003, 14), cyl((x, y, 0.91), r * 0.2, 0.0092, "brass", 0.002, 12)]
        p.append(rope([(x + r * 0.9 * math.cos(t), y + r * 0.9 * math.sin(t), 0.9148) for t in [2 * math.pi * k / 24 for k in range(24)]], 0.005, "iron", 6, True))
        for k in range(4):
            t = math.radians(17 + 90 * k)
            p.append(rope([(x + r * 0.32 * math.cos(t), y + r * 0.32 * math.sin(t), 0.9152 + 0.0001 * k), (x + r * 1.04 * math.cos(t), y + r * 1.04 * math.sin(t), 0.9152 + 0.0001 * k)], 0.0046, "iron", 6))
    # one pasta spiral that will live here forever
    p.append(rope([(0.03 + 0.0035 * k, 0.03 + 0.006 * math.sin(k * 1.4), 0.9145 + 0.0025 * math.cos(k * 1.4)) for k in range(12)], 0.003, "glaze_gold", 5))
    # Control panel with five knobs and a clock that nobody ever set
    p.append(box(-0.4, 0.4, -0.29, -0.26, 0.755, 0.875, "enamel_cream", 0.012))
    for i, x in enumerate((-0.33, -0.24, -0.15, 0.24, 0.33)):
        turn = math.radians((0, 0, 0, 0, 65)[i])
        p += [cyl((x, -0.288, 0.815), 0.031, 0.006, "steel", 0.002, 18, (90, 0, 0)), lathe([(0.026, 0), (0.026, 0.008), (0.022, 0.010), (0.021, 0.022), (0.017, 0.026), (0, 0.026)], (x, -0.292, 0.815), "enamel_red", 18, (90, 0, 0))]
        p.append(box(x - 0.0045, x + 0.0045, -0.3225, -0.312, 0.795, 0.835, "enamel_red", 0.002))
        p.append(box(x - 0.0012, x + 0.0012, -0.3232, -0.32, 0.818, 0.834, "paper", 0.0005))
        p += [ball((x + 0.037 * math.sin(math.radians(a)), -0.2895, 0.815 + 0.037 * math.cos(math.radians(a))), (0.0017, 0.0012, 0.0017), "ink", detail=6) for a in (-120, -60, 0, 60, 120)]
    p.append(box(-0.08, 0.15, -0.2945, -0.28, 0.785, 0.847, "enamel_dark", 0.006))
    for x, segments in ((-0.045, "bc"), (-0.01, "abged"), (0.07, "abcdef"), (0.105, "abcdef")):
        p += digit(x, segments)
    p += [tile(0.028, 0.032, z, z + 0.004, -0.2945, "clocklight", 0.001, 0.0004) for z in (0.807, 0.822)]
    # Oven door, window, handle with towel, and the pan drawer
    p += [box(-0.385, 0.385, -0.293, -0.262, 0.245, 0.742, "enamel_cream", 0.014), box(-0.29, 0.29, -0.299, -0.285, 0.30, 0.60, "steel", 0.012), box(-0.27, 0.27, -0.3015, -0.29, 0.32, 0.58, "glass", 0.008)]
    p += [box(-0.25, 0.25, -0.3025, -0.299, z, z + 0.005, "iron", 0.001) for z in (0.40, 0.48)]
    p += [slab([(a, 0.565), (a + w, 0.565), (a + w - 0.09, 0.335), (a - 0.09, 0.335)], -0.3022, -0.30, "enamel_dark") for a, w in ((0.02, 0.05), (0.09, 0.02))]
    p += [disc(-0.235 + d, 0.628, 0.010, 0.010, -0.2945, -0.29, m, 14) for d, m in ((0, "enamel_red"), (0.026, "glaze_gold"), (0.052, "book_teal"))] + [words("BLAZE & SON", -0.085, -0.2935, 0.628, 0.020)]
    p.append(pull(0, -0.291, 0.675, 0.62, "steel", out=0.042, r=0.0105))
    p += towel(0.06, 0.23, -0.323, 0.675, 0.24, mats=("teal_light", "cream"))
    p += [box(-0.385, 0.385, -0.293, -0.262, 0.082, 0.232, "enamel_cream", 0.014), pull(0, -0.291, 0.175, 0.30, "steel", out=0.03, r=0.009)]
    return p


def fridge():
    front = -0.345
    p = [box(-0.40, 0.40, -0.25, 0.32, 0, 0.09, "enamel_dark", 0.01), box(-0.425, 0.425, -0.27, 0.355, 0.07, 1.9, "enamel_mint", 0.07, 3)]
    p += [box(-0.36, 0.36, 0.34, 0.375, 0.15, 1.75, "iron", 0.01)] + [rope([(-0.32, 0.372, z), (0.32, 0.372, z)], 0.005, "enamel_dark", 6) for z in (0.3, 0.45, 0.6, 0.75, 0.9)]
    for z0, z1 in ((0.10, 1.255), (1.275, 1.875)):
        p += [box(-0.41, 0.41, -0.285, -0.262, z0 + 0.01, z1 - 0.01, "white", 0.008), box(-0.42, 0.42, front, -0.28, z0, z1, "enamel_mint", 0.03, 3)]
    for z0, z1 in ((0.80, 1.18), (1.34, 1.60)):
        x = -0.345
        p.append(rope(curve([(x, front + 0.004, z0), (x, front - 0.026, z0 + 0.03), (x, front - 0.030, (z0 + z1) / 2), (x, front - 0.026, z1 - 0.03), (x, front + 0.004, z1)], 4), 0.0125, "steel", 10))
        p += [ball((x, front - 0.001, z), (0.021, 0.008, 0.021), "steel", detail=12) for z in (z0, z1)]
    p.append(box(0.12, 0.33, front - 0.006, front + 0.01, 1.79, 1.815, "steel", 0.004))
    y = front
    # Family gallery: a child's drawing of a burglar, a shopping list, magnets
    p += [box(-0.02, 0.24, y - 0.003, y + 0.002, 0.80, 1.12, "white", 0.001), slab([(-0.017, 0.803), (0.237, 0.803), (0.237, 0.87), (0.1, 0.88), (-0.017, 0.865)], y - 0.0038, y - 0.002, "leaf_light")]
    p += [disc(0.10, 0.93, 0.042, 0.052, y - 0.0046, y - 0.002, "enamel_dark", 18), disc(0.10, 1.005, 0.036, 0.034, y - 0.0052, y - 0.002, "pink_skin", 18), slab([(0.063, 1.003), (0.137, 1.003), (0.137, 1.02), (0.063, 1.02)], y - 0.0060, y - 0.003, "enamel_dark"),
          slab([(0.066, 1.024), (0.134, 1.024), (0.122, 1.044), (0.10, 1.049), (0.078, 1.044)], y - 0.0060, y - 0.003, "glaze_red")]
    p += [slab([(0.060, z), (0.140, z), (0.141, z + 0.012), (0.059, z + 0.012)], y - 0.0052, y - 0.003, "paper") for z in (0.90, 0.925, 0.95)]
    p += [disc(0.10 + s * 0.013, 1.0115, 0.006, 0.0055, y - 0.0068, y - 0.004, "white", 10) for s in (-1, 1)] + [disc(0.10 + s * 0.013, 1.0115, 0.0026, 0.003, y - 0.0074, y - 0.004, "enamel_dark", 8) for s in (-1, 1)]
    p += [rope(curve([(0.085, y - 0.0056, 0.990), (0.10, y - 0.0056, 0.984), (0.115, y - 0.0056, 0.991)], 4), 0.0018, "book_plum", 5), disc(0.185, 0.905, 0.025, 0.029, y - 0.0046, y - 0.002, "wood_light", 14), rope([(0.138, y - 0.005, 0.935), (0.172, y - 0.005, 0.925)], 0.005, "enamel_dark", 5)]
    p += [disc(0.02, 1.085, 0.015, 0.015, y - 0.0044, y - 0.002, "book_gold", 14)]
    p += [box(0.18, 0.31, y - 0.003, y + 0.002, 1.45, 1.63, "book_gold", 0.001)] + [box(0.20, 0.20 + w, y - 0.0042, y - 0.002, 1.475 + k * 0.026, 1.4795 + k * 0.026, "wood_dark", 0.0008) for k, w in enumerate((0.05, 0.08, 0.06, 0.09, 0.07))]
    for x, z, mat in ((0.11, 1.105, "glaze_red"), (0.245, 1.615, "teal_dark"), (-0.16, 1.02, "orange"), (-0.12, 0.90, "paper"), (0.02, 1.50, "glaze_red"), (-0.06, 1.56, "paper")):
        p.append(ball((x, y - 0.003, z), (0.016, 0.009, 0.016), mat, detail=12))
    # Name plate, door seals, hinges on the right, and one very important magnet: a banana
    p += [words("POLAR PAL", 0.225, front - 0.0072, 1.8025, 0.0185)] + [box(-0.418, 0.418, front + 0.024, front + 0.031, z, z + 0.006, "steel", 0.002) for z in (1.262, )]
    p += [box(0.395, 0.424, front + 0.012, front + 0.05, z, z + 0.034, "steel", 0.005) for z in (0.085, 1.248, 1.868)]
    p += [rope(curve([(-0.22, y - 0.006, 1.46), (-0.205, y - 0.008, 1.425), (-0.17, y - 0.008, 1.405), (-0.135, y - 0.006, 1.415)], 4), [0.004, 0.009, 0.011, 0.012, 0.0125, 0.013, 0.013, 0.0125, 0.012, 0.011, 0.009, 0.006, 0.003], "glaze_gold", 8), ball((-0.221, y - 0.006, 1.464), 0.0042, "wood_dark", detail=8)]
    return p


def wall_cabinet():
    p = carcass(-0.435, 0.435, -0.135, 0.175, 0.015, 0.665, "teal", "teal_light", 0.05) + [box(-0.45, 0.45, -0.16, 0.175, 0.655, 0.70, "wood", 0.012), box(-0.44, 0.44, -0.145, 0.175, 0, 0.022, "wood", 0.008)]
    p += panel(-0.425, -0.004, 0.03, 0.645, -0.135, "teal", "teal_light") + panel(0.004, 0.425, 0.03, 0.645, -0.135, "teal", "teal_light")
    p += [knob(s * 0.032, -0.155, 0.12, r=0.015) for s in (-1, 1)] + [hinge(s * 0.428, z, -0.155, s, 0.045) for s in (-1, 1) for z in (0.13, 0.55)]
    return p


def turned(x, y, h, mat, r=0.04):
    """Turned table leg: rings, a vase, and a square block where the rails join, with a peg."""
    k = h / 0.68
    n = 18 if r > 0.03 else 12
    foot = lathe([(r * 0.5, 0), (r * 0.72, 0.008 * k), (r * 0.8, 0.026 * k), (r * 0.62, 0.045 * k)], (x, y, 0), "wood" if mat == "wood_dark" else "wood_dark", n)
    return [foot, lathe([(r * 0.55, 0.04 * k), (r * 0.62, 0.05 * k), (r * 0.62, 0.075 * k), (r * 0.82, 0.08 * k), (r * 0.82, 0.092 * k), (r * 0.62, 0.097 * k), (r * 0.78, 0.18 * k), (r * 1.02, 0.30 * k), (r * 1.1, 0.38 * k), (r * 1.0, 0.44 * k), (r * 0.72, 0.485 * k), (r * 0.7, 0.505 * k), (r * 1.1, 0.515 * k), (r * 1.1, 0.535 * k), (r * 0.8, 0.545 * k), (r * 0.85, 0.57 * k)], (x, y, 0), mat, n),
            box(x - r, x + r, y - r, y + r, 0.56 * k, h, mat, 0.006), cyl((x, y - r + 0.0005, 0.56 * k + (h - 0.56 * k) * 0.55), r * 0.16, 0.002, "wood", 0.0005, 8, (90, 0, 0))]


def dining_table():
    p = planks(-0.8, 0.8, -0.45, 0.45, 0.70, 0.75, 5, r=0.013)
    p += [box(-0.68, 0.68, s * 0.355 - 0.012, s * 0.355 + 0.012, 0.60, 0.705, "wood_dark", 0.006) for s in (-1, 1)] + [box(s * 0.705 - 0.012, s * 0.705 + 0.012, -0.33, 0.33, 0.60, 0.705, "wood_dark", 0.006) for s in (-1, 1)]
    p += [box(-0.64, 0.64, s * 0.366 - 0.004, s * 0.366 + 0.004, 0.603, 0.613, "wood_light", 0.003) for s in (-1, 1)]
    for x in (-0.70, 0.70):
        for y in (-0.35, 0.35):
            p += turned(x, y, 0.705, "wood_dark", 0.045)
    p += drawer(-0.15, 0.15, 0.622, 0.695, -0.366, "wood", 1, 0.012)
    # Somebody carved their feelings into the edge: a heart, a plus and a goose foot
    turns = [math.tau * k / 16 for k in range(16)]
    p.append(slab([(-0.45 + 0.0008 * 16 * math.sin(t) ** 3, 0.727 + 0.0008 * (13 * math.cos(t) - 5 * math.cos(2 * t) - 2 * math.cos(3 * t) - math.cos(4 * t))) for t in turns], -0.4508, -0.445, "wood_dark"))
    p += [box(-0.42, -0.402, -0.4508, -0.445, 0.725, 0.728, "wood_dark", 0.0004), box(-0.4125, -0.4095, -0.4508, -0.445, 0.717, 0.736, "wood_dark", 0.0004)] + [rope([(-0.375, -0.4502, 0.716), (-0.375 + d, -0.4502, 0.738)], 0.0016, "wood_dark", 5) for d in (-0.011, 0, 0.011)]
    # a beer mat keeps one leg from wobbling
    return p


def dining_chair():
    p = []
    for s in (-1, 1):
        p += turned(s * 0.185, -0.20, 0.42, "wood", 0.024)
        back = curve([(s * 0.185, 0.215, 0.004), (s * 0.18, 0.185, 0.22), (s * 0.18, 0.18, 0.43), (s * 0.185, 0.205, 0.70), (s * 0.188, 0.235, 0.92)], 4)
        p += [rope(back, [0.017 + 0.004 * math.sin(math.pi * i / 16) for i in range(len(back))], "wood", 10), ball((s * 0.188, 0.236, 0.927), (0.022, 0.022, 0.023), "wood_dark", detail=12)]
        p.append(rope([(s * 0.185, -0.19, 0.17), (s * 0.18, 0.18, 0.19)], 0.011, "wood", 8))
    p.append(rope([(-0.18, 0, 0.18), (0.18, 0, 0.18)], 0.011, "wood", 8))

    def taper(x, y, z):
        return (x * (1 - 0.18 * y), y, z)
    p.append(box(-0.22, 0.22, -0.245, 0.205, 0.40, 0.432, "wood", 0.014, 2, shape=taper, n=2))
    p.append(box(-0.20, 0.20, -0.225, 0.165, 0.425, 0.465, "red", 0.019, 2, (0, 0, 0.006), 6, shape=taper))
    p += [ball((x, y, 0.4685), (0.010, 0.010, 0.005), "cream", detail=8) for x, y in ((-0.075, -0.09), (0.075, -0.09), (-0.075, 0.04), (0.075, 0.04))]
    # Curved back slats with a small heart
    for z, h, y in ((0.60, 0.045, 0.193), (0.73, 0.045, 0.208), (0.865, 0.075, 0.227)):
        p.append(box(-0.185, 0.185, y - 0.009, y + 0.009, z - h / 2, z + h / 2, "wood_light", 0.007, 1, (0, 0, 0.008), 8, (-8, 0, 0), lambda a, b, c: (a, b + 0.018 * (1 - (a / 0.185) ** 2), c)))
    turns = [2 * math.pi * k / 24 for k in range(24)]
    heart = [(0.024 * math.sin(t) ** 3, 0.868 + 0.0014 * (13 * math.cos(t) - 5 * math.cos(2 * t) - 2 * math.cos(3 * t) - math.cos(4 * t))) for t in turns]
    p.append(slab(heart, 0.2285, 0.245, "red"))
    return p


run({"dining_table": (1.6, 0.75, 0.9, dining_table), "dining_chair": (0.45, 0.95, 0.5, dining_chair), "kitchen_counter": (0.9, 0.92, 0.62, counter), "kitchen_sink": (0.9, 0.92, 0.62, sink),
     "stove": (0.8, 0.92, 0.65, stove), "fridge": (0.85, 1.9, 0.75, fridge), "wall_cabinet": (0.9, 0.7, 0.35, wall_cabinet)}, columns=4)
