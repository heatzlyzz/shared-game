"""The old television, the suit of armour and the cooker hood."""
import math
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from furn import *


def tv():
    """A big old set on four little feet: bulging glass, a cloth speaker, two dials and a bent aerial."""
    p = [box(-0.6, 0.6, -0.085, 0.045, 0.045, 0.66, "wood", 0.035, 3), box(-0.44, 0.44, 0.03, 0.1, 0.10, 0.58, "enamel_dark", 0.045, 2)]
    p += [box(-0.6, 0.6, -0.093, -0.02, z0, z1, "wood_dark", 0.012, 2) for z0, z1 in ((0.045, 0.075), (0.632, 0.662))]
    p += [leg(s * 0.5, y, 0.06, "wood_dark", 0.014, 0.022, 0.012) for s in (-1, 1) for y in (-0.055, 0.03)]
    # picture tube in a cream mask with a brass lip
    p += [slab(rrect(-0.56, 0.27, 0.10, 0.607, 0.085, 6), -0.098, -0.06, "enamel_cream"), slab(rrect(-0.525, 0.235, 0.132, 0.577, 0.075, 6), -0.103, -0.06, "brass"), slab(rrect(-0.514, 0.224, 0.143, 0.566, 0.07, 6), -0.1045, -0.06, "enamel_dark")]
    # the works, on the right: channel dial, volume dial, speaker cloth behind brass bars
    p += [slab(rrect(0.305, 0.565, 0.10, 0.607, 0.03, 4), -0.097, -0.06, "enamel_dark"), slab(rrect(0.312, 0.558, 0.107, 0.60, 0.026, 4), -0.0985, -0.06, "wood_light")]
    for z, r, turn in ((0.52, 0.056, 40), (0.39, 0.043, -60)):
        p += [cyl((0.435, -0.0985, z), r, 0.006, "enamel_cream", 0.002, 28, (90, 0, 0)), lathe([(r * 0.66, 0), (r * 0.66, 0.012), (r * 0.56, 0.02), (0, 0.02)], (0.435, -0.1035, z), "brass", 24, (90, 0, 0))]
        t = math.radians(turn)
        p.append(box(0.435 - 0.0055, 0.435 + 0.0055, -0.131, -0.118, z - r * 0.6, z + r * 0.6, "enamel_dark", 0.004, rot=(0, turn, 0)))
        p += [ball((0.435 + r * 0.84 * math.sin(math.radians(a)), -0.1045, z + r * 0.84 * math.cos(math.radians(a))), (0.003, 0.0018, 0.003), "glaze_red" if a == 0 else "ink", detail=8) for a in range(0, 360, 30)]
    p += [box(0.33, 0.54, -0.1005, -0.09, 0.165, 0.325, "cream", 0.006)] + [cyl((0.345 + 0.0225 * k, -0.103, 0.162), 0.0045, 0.166, "brass", 0.002, 8) for k in range(9)]
    p += [box(0.33, 0.54, -0.1035, -0.095, 0.117, 0.149, "brass", 0.004), words("GOGGLER 3000", 0.435, -0.1045, 0.1335, 0.0165), ball((0.545, -0.1, 0.59), (0.006, 0.004, 0.006), "led", detail=8)]
    p += [box(0.20, 0.285, -0.107, -0.09, 0.588, 0.606, "book_gold", 0.001, rot=(0, -28, 0))]
    # aerial: a round foot, one straight rod, one that met somebody, and a helpful bit of foil
    p += [lathe([(0.05, 0), (0.05, 0.008), (0.03, 0.022), (0.012, 0.028), (0, 0.028)], (0, -0.01, 0.655), "enamel_dark", 20)]
    p += [rope([(-0.006, -0.01, 0.68), (-0.16, -0.01, 0.745)], 0.0035, "steel", 8), rope(curve([(0.006, -0.01, 0.68), (0.07, -0.01, 0.715), (0.1, -0.01, 0.70), (0.17, -0.01, 0.738)], 5), 0.0035, "steel", 8), ball((-0.16, -0.01, 0.744), 0.0062, "brass", detail=10), ball((0.17, -0.01, 0.738), 0.0062, "brass", detail=10),
          ball((-0.11, -0.01, 0.724), (0.022, 0.012, 0.017), "steel", (10, 20, 0), 7)]
    rings = []
    for k in range(6): # the glass swells forward in the middle
        t = k / 5
        rings.append([(x * 1.0 + -0.145, -0.1035 - 0.0215 * (1 - (1 - t) ** 2) , z + 0.3545) for x, z in rrect(-0.362 * (1 - t * 0.92), 0.362 * (1 - t * 0.92), -0.205 * (1 - t * 0.92), 0.205 * (1 - t * 0.92), 0.066 * (1 - t * 0.9), 6)])
    glass = [loft(rings, "glass", (False, True)), slab([(-0.43, 0.52), (-0.36, 0.53), (-0.42, 0.40), (-0.455, 0.40)], -0.1215, -0.112, "book_night"), slab([(-0.335, 0.53), (-0.315, 0.53), (-0.39, 0.40), (-0.402, 0.40)], -0.124, -0.115, "book_night")]
    return {"tv": (p, None), "Screen": (glass, None)}


def shell(rings, mat="steel"):
    """Armour plate from (half width, half depth, height, x, y) rings, squarish like a barrel."""
    return loft([oval(a, b, z, 28, 2.3, (x, y)) for a, b, z, x, y in rings], mat)


def limb(a, b, ra, rb, mat="steel", n=5):
    """Round plate between two points that swells a little in the middle."""
    a, b = Vector(a), Vector(b)
    pts = [a.lerp(b, i / n) for i in range(n + 1)]
    return rope(pts, [(ra + (rb - ra) * i / n) * (1 + 0.14 * math.sin(math.pi * i / n)) for i in range(n + 1)], mat, 18)


def armor():
    """Sir Nobody: big shoulders, a round belly, a beak of a visor, and a plume he is proud of."""
    p = [box(-0.33, 0.33, -0.25, 0.25, 0, 0.05, "wood_dark", 0.014, 2), box(-0.30, 0.30, -0.22, 0.22, 0.045, 0.10, "wood", 0.018, 2), box(-0.13, 0.13, -0.258, -0.24, 0.012, 0.04, "brass", 0.004), words("SIR NOBODY", 0, -0.2595, 0.026, 0.0165)]
    for s in (-1, 1):
        x = s * 0.115
        # pointed shoe in overlapping plates, greave, knee cup with a fan, thigh
        p += [ball((x + s * 0.012, -0.05 - 0.042 * k, 0.128 - 0.007 * k), (0.062 - 0.008 * k, 0.05, 0.034 - 0.005 * k), "steel" if k % 2 else "steel_dark", detail=16) for k in range(4)]
        p += [shell([(0.05, 0.055, 0.12, x, 0.01), (0.058, 0.062, 0.2, x, 0.012), (0.082, 0.085, 0.34, x, 0.02), (0.07, 0.07, 0.47, x, 0.005)]), box(x - 0.004, x + 0.004, -0.07, -0.05, 0.16, 0.44, "brass", 0.003, rot=(4, 0, 0))]
        p += [ball((x, -0.012, 0.515), (0.078, 0.086, 0.07), "steel", detail=18), ball((x + s * 0.07, 0.0, 0.515), (0.016, 0.06, 0.055), "brass", detail=14), shell([(0.07, 0.072, 0.545, x, 0.0), (0.094, 0.098, 0.7, x, 0.004), (0.1, 0.105, 0.86, x * 0.95, 0.006)])]
        # skirt plates, shoulder in three layers, arm, elbow, big gauntlet
        x0, x1 = sorted((s * 0.03, s * 0.2))
        p += [box(x0, x1, -0.158 + 0.012 * k, -0.142 + 0.012 * k, 0.845 - 0.075 * k, 0.945 - 0.075 * k, "steel", 0.007, 2, rot=(5, 0, s * 16)) for k in range(3)] + [ball((s * 0.115, -0.163 + 0.012 * k, 0.86 - 0.075 * k), 0.007, "brass", detail=8) for k in range(3)]
        p += [ball((s * (0.235 + 0.022 * k), 0, 1.455 - 0.05 * k), (0.115 - 0.012 * k, 0.118 - 0.012 * k, 0.082), "steel", (0, s * 22, 0), 20) for k in range(3)]
        p += [ring_((s * 0.262, 0, 1.36), 0.082, 0.007, "brass", (0, s * 22, 0))]
        hand = Vector((0.27, -0.21, 1.03)) if s > 0 else Vector((-0.20, -0.18, 1.0))
        elbow = Vector((s * 0.325, 0.02, 1.13))
        p += [limb((s * 0.272, 0, 1.36), elbow, 0.058, 0.05), ball(elbow, 0.062, "steel", detail=16), ball(elbow + Vector((s * 0.045, 0.012, 0)), (0.014, 0.045, 0.045), "brass", detail=14), limb(elbow, hand.lerp(elbow, 0.25), 0.05, 0.064), ball(hand, (0.062, 0.06, 0.056), "steel", detail=16)]
        p += [ball(hand + Vector((0.052 * math.cos(a), -0.028, 0.03 - 0.02 * k)), (0.018, 0.03, 0.0125), "steel", detail=10) for k, a in enumerate((2.2, 1.9, 1.7, 1.6))]
    # breastplate with a ridge, belt, collar
    p += [shell([(0.2, 0.15, 0.86, 0, 0), (0.165, 0.128, 0.96, 0, 0), (0.158, 0.125, 1.02, 0, 0), (0.205, 0.172, 1.14, 0, -0.012), (0.225, 0.178, 1.28, 0, -0.01), (0.205, 0.145, 1.42, 0, 0), (0.12, 0.1, 1.5, 0, 0), (0.09, 0.085, 1.53, 0, 0)])]
    p += [shell([(0.168, 0.133, 0.985, 0, 0), (0.176, 0.14, 1.0, 0, 0), (0.168, 0.133, 1.015, 0, 0)], "brass"), slab([(-0.03, 0.97), (0.03, 0.97), (0.03, 1.03), (-0.03, 1.03)], -0.152, -0.12, "brass"), rope(curve([(0, -0.139, 1.05), (0, -0.192, 1.16), (0, -0.194, 1.28), (0, -0.15, 1.41)], 5), 0.0085, "brass", 8)]
    p += [ball((s * (0.05 + 0.045 * k), -0.176 + 0.02 * k, 1.375 - 0.0 * k), 0.007, "brass", detail=8) for s in (-1, 1) for k in range(3)]
    # helmet: dome, comb, hinged beak with slots, dark behind the slit
    p += [shell([(0.088, 0.09, 1.51, 0, 0), (0.112, 0.118, 1.55, 0, 0), (0.12, 0.13, 1.64, 0, 0), (0.114, 0.126, 1.72, 0, 0.002), (0.085, 0.098, 1.79, 0, 0.006), (0.035, 0.045, 1.825, 0, 0.01)]), slab([(-0.1, 1.655), (0.1, 1.655), (0.1, 1.69), (-0.1, 1.69)], -0.131, -0.09, "ink")]
    p += [loft([oval(0.123 * w, 0.135 * w + e, z, 28, 2.0, (0, -e * 0.95)) for w, e, z in ((0.9, 0.0, 1.535), (1.0, 0.03, 1.57), (1.02, 0.05, 1.61), (1.02, 0.022, 1.652))], "steel"), rope([(0.0, -0.13 + 0.135 * math.sin(a) - 0.0, 1.7 + 0.135 * math.cos(a)) if False else (0, 0.137 * math.sin(a), 1.695 + 0.137 * math.cos(a)) for a in [math.radians(d) for d in range(-50, 100, 12)]], 0.009, "brass", 8)]
    p += [cyl((s * 0.122, -0.005, 1.665), 0.024, 0.014, "brass", 0.004, 16, (0, s * 90, 0)) for s in (-1, 1)] + [box(s * 0.045 - 0.006, s * 0.045 + 0.006, -0.196, -0.15, 1.585 - 0.0, 1.63, "ink", 0.004, rot=(0, 0, s * 22)) for s in (-1.5, -0.7, 0.7, 1.5)]
    for k in range(9): # plume: overlapping tufts that sweep back
        t = k / 8
        p.append(ball((0, 0.03 + 0.2 * t + 0.02 * math.sin(k), 1.865 + 0.045 * math.sin(t * 3.0) - 0.16 * t * t), (0.034 - 0.012 * t, 0.055, 0.05 - 0.018 * t), "red" if k % 2 else "glaze_red", (-60 + 95 * t, 0, 0), 12))
    # halberd in the right hand (seen from the front: left)
    p += [cyl((0.27, -0.235, 0.1), 0.0155, 1.68, "wood", 0.004, 12), lathe([(0.02, 0), (0.024, 0.05), (0.017, 0.1), (0.009, 0.14), (0, 0.24)], (0.27, -0.235, 1.67), "steel", 12), cyl((0.27, -0.235, 1.5), 0.021, 0.16, "brass", 0.004, 14)]
    p += [slab([(0.28, 1.62), (0.355, 1.68), (0.385, 1.59), (0.36, 1.48), (0.28, 1.545)], -0.241, -0.229, "steel"), slab([(0.262, 1.565), (0.262, 1.61), (0.175, 1.6)], -0.241, -0.229, "steel")]
    return p


def ring_(at, radius, thick, mat, rot):
    return rope(place([(radius * math.cos(a), radius * math.sin(a), 0) for a in [math.tau * i / 24 for i in range(24)]], at, rot), thick, mat, 8, True)


def hood():
    """Copper bell over the stove: folded seams, a brass rail with a ladle and a spoon, bands and big rivets. Its back is at y = 0.25."""
    b = 0.25
    def level(w, d, z): return [(x, y, z) for x, y in rrect(-w, w, b - d, b, 0.045 if w > 0.2 else 0.025, 4)]
    p = [loft([level(0.38, 0.49, 0.0), level(0.39, 0.5, 0.012), level(0.39, 0.5, 0.075), level(0.378, 0.488, 0.09)], "metal_copper")]
    p.append(loft([level(0.145 + 0.228 * (1 - t) ** 1.9, 0.265 + 0.215 * (1 - t) ** 1.9, 0.085 + 0.56 * t) for t in [k / 12 for k in range(13)]], "metal_copper"))
    p.append(loft([level(0.138, 0.258, 0.64), level(0.138, 0.258, 1.357)], "metal_copper"))
    for z in (0.645, 1.0, 1.32):
        p.append(loft([level(0.143, 0.263, z - 0.018), level(0.15, 0.27, z - 0.012), level(0.15, 0.27, z + 0.012), level(0.143, 0.263, z + 0.018)], "brass"))
        p += [ball((-0.105 + 0.07 * i, b - 0.271, z), (0.008, 0.005, 0.008), "brass", detail=10) for i in range(4)]
    p += [ball((-0.33 + i * 0.0825, b - 0.501, 0.044), (0.011, 0.007, 0.011), "brass", detail=10) for i in range(9)]
    for x in (-1, 0, 1): # folded seams
        p.append(rope([(x * (0.10 + 0.21 * (1 - t) ** 1.9), b - 0.265 - 0.215 * (1 - t) ** 1.9, 0.085 + 0.56 * t) for t in [k / 10 for k in range(11)]], 0.0065, "metal_copper", 8))
    return p


run({"tv": (1.2, 0.75, 0.2, tv), "armor": (0.8, 1.91, 0.56, armor), "hood": (0.78, 1.357, 0.5, hood)})
