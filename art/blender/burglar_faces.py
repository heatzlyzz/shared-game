"""The burglars' heads: skull, nose, mouths, brows, lids and hair. burglar.py uses the rookie's, burglar_people.py the others'.

Everything is modeled large around eyes at EYES, like the hats. Nose, Hair and brows are parts of their own, so that everybody can wear
everybody's (shared/looks.gd). Hat_none is the hair a hat would squash.
"""
import math
import random

from mathutils import Euler, Matrix, Vector

from clay import *
from burglar_body import BIG
from people import *

EYES = (0, 0, 1.405)
EYE = 0.076
EYE_AT = {s: Vector((s * 0.086, -0.152, 1.405)) for s in (1, -1)}
SIDES = ((1, "L"), (-1, "R"))
CROWN = Vector((0, 0.01, 1.42))
FACES = {
    "rookie": {"nose": [((0.004, -0.262, -0.05), 0.044), ((0.014, -0.298, -0.066), 0.066)], "wings": 0.0, "ears": 1.25, "cheeks": 1.15, "chin": 0.9},
    "cat": {"jaw": 0.86, "chin": 0.62, "drop": 0.012, "cheeks": 0.9, "nose": [((0, -0.246, -0.056), 0.022), ((0, -0.268, -0.054), 0.021)], "wings": 0.012, "brow": 0.8},
    "muscle": {"jaw": 1.08, "chin": 1.7, "drop": 0.016, "cheeks": 0.95, "ears": 0.86, "nose": [((-0.014, -0.25, -0.035), 0.04), ((0.006, -0.272, -0.07), 0.055)], "wings": 0.036},
    "professor": {"jaw": 0.86, "chin": 0.75, "drop": -0.008, "cheeks": 0.86, "ears": 1.25, "nose": [((0, -0.256, -0.062), 0.027), ((0, -0.288, -0.088), 0.031), ((0, -0.288, -0.106), 0.03)], "wings": 0.019, "old": 0.55},
    "acrobat": {"jaw": 0.96, "chin": 1.5, "drop": 0.026, "cheeks": 1.0, "nose": [((0, -0.254, -0.04), 0.025), ((0, -0.268, -0.074), 0.027), ((0, -0.262, -0.088), 0.024)], "wings": 0.018, "ears": 0.9, "brow": 0.8},
    "granny": {"jaw": 1.1, "chin": 0.8, "drop": -0.012, "cheeks": 1.2, "nose": [((0, -0.256, -0.066), 0.03), ((0, -0.27, -0.074), 0.037)], "wings": 0.02, "old": 0.8, "ears": 1.05},
    "baker": {"jaw": 1.16, "chin": 0.55, "drop": -0.004, "cheeks": 1.12, "ears": 0.8, "nose": [((0.0, -0.25, -0.05), 0.03), ((-0.004, -0.27, -0.052), 0.046)], "wings": 0.0},
    "dot": {"jaw": 0.84, "chin": 0.6, "drop": 0.0, "cheeks": 0.95, "ears": 1.1, "nose": [((0, -0.25, -0.05), 0.022), ((0.004, -0.29, -0.036), 0.024), ((0.006, -0.315, -0.022), 0.018)], "wings": 0.0, "old": 0.3},
}
# Noses, brows and hair anybody can choose, by their names in shared/looks.gd.
NOSES = {
    "button": {"nose": [((0, -0.24, -0.052), 0.022), ((0, -0.255, -0.05), 0.03)], "wings": 0.0},
    "potato": {"nose": [((-0.004, -0.255, -0.05), 0.05), ((0.008, -0.292, -0.074), 0.072)], "wings": 0.032},
    "long": {"nose": [((0, -0.26, -0.05), 0.027), ((0.004, -0.34, -0.052), 0.026), ((0.012, -0.415, -0.036), 0.031)], "wings": 0.014},
    "hook": {"nose": [((0.004, -0.275, -0.012), 0.029), ((0.0, -0.305, -0.055), 0.029), ((-0.004, -0.285, -0.112), 0.023)], "wings": 0.02},
    "clown": {"nose": [((0, -0.285, -0.055), 0.068)], "wings": 0.0},
}
HAIRS = ("messy", "curly", "bun", "pony", "bob", "mohawk", "braids", "afro")
# How thick, how arched, how many loose hairs, and how much higher the inner and the outer end are.
BROWS = {"rookie": (1.45, 0.018, 3, 0, 0), "cat": (0.62, 0.028, 0, 0, 0.014), "muscle": (1.7, 0.008, 3, -0.004, 0), "professor": (1.15, 0.018, 5, 0, 0), "acrobat": (0.6, 0.032, 0, 0, 0), "granny": (0.62, 0.022, 0, 0, 0),
         "baker": (0.95, 0.034, 0, 0.004, -0.006), "dot": (0.75, 0.012, 2, 0.006, 0),
         "thin": (0.5, 0.036, 0, 0.018, 0.012), "thick": (1.9, 0.016, 7, 0, 0), "angry": (1.35, 0.0, 0, -0.026, 0.03), "one": (1.35, 0.004, 4, -0.004, 0)}


def skull(who, mat, triangles, ears=True, nose=True):
    s = Sculpt((-0.32, -0.36, 1.1), (0.32, 0.24, 1.63), 0.0052)
    cartoon_head(s, EYES, FACES[who] if nose else {**FACES[who], "wings": 0.0, "nose": [((0, -0.205, -0.05), 0.02)]}, ears)
    return s.mesh(mat, triangles)


def nose_of(kind, triangles=900):
    """Only the nose. Its root is hidden in the skull."""
    look = NOSES.get(kind) or FACES[kind]
    honk = kind == "clown"
    p = lambda x, y, z: (EYES[0] + x, EYES[1] + y, EYES[2] + z)
    s = Sculpt((-0.13, -0.47, 1.23), (0.13, -0.14, 1.47), 0.0044)
    spots, sizes = [p(*q) for q, _ in look["nose"]], [r for _, r in look["nose"]]
    if honk:
        s.add(s.ellipse(spots[0], (sizes[0],) * 3))
    else:
        s.add(s.line([p(0, -0.19, 0.03), p(0, -0.21, -0.03)] + spots, [0.014, 0.022] + sizes), 0.03)
        s.add(s.ellipse(spots[-1], (sizes[-1] * 1.02,) * 3), 0.01)
    if look["wings"]:
        x, y, z = spots[-1]
        r, w = sizes[-1], look["wings"]
        s.add(s.ellipse((x + r * 0.9, y + 0.034, z - r * 0.12), (w, w * 1.3, w * 0.9), True), 0.014)
        s.cut(s.ellipse((x + r * 0.5, y + 0.006, z - r * 0.95), (w * 0.5, w * 0.7, w * 0.45), True), 0.008)
    made = s.mesh(material("Honk", (0.86, 0.12, 0.1), 0.55) if honk else material("Skin", (0.95, 0.72, 0.57), 0.5), triangles)
    tip, wide = Vector(spots[-1]), sizes[-1] * 1.5
    if not honk:
        def ruddy(x, y, z):
            red = 0.8 * math.exp(-((Vector((x, y, z)) - tip).length / wide) ** 2)
            return 1 - 0.02 * red, 1 - 0.3 * red, 1 - 0.32 * red
        tint(made, ruddy)
    return made


def brows_of(kind, on, hair, light, name, head=None):
    thick, arch, bushy, inner, outer = BROWS[kind]
    for s, side in SIDES:
        lift = 0.016 if s == 1 else 0.0  # one a little higher than the other
        if kind == "rookie":  # as if he had an idea
            lift, arch = (0.002, 0.024) if s == 1 else (-0.027, 0.002)
        start = 0.004 if kind == "one" else 0.024
        brow = [on.front(s * x, z + lift * (0.4 if kind == "one" else 1), 0.021) for x, z in ((start, 1.474 + inner), (0.085, 1.474 + arch + (inner + outer) / 2), (0.154, 1.468 + outer))]
        hairs = [strand(brow, [0.012 * thick, 0.0175 * thick, 0.005 * thick], hair, 8, 6, 0.8)]
        for i in range(bushy):
            t = (i + 1) / (bushy + 1)
            hairs.append(tuft(on.front(s * (0.03 + 0.12 * t), 1.474 + arch * math.sin(t * math.pi) + lift, 0.022), (s * 0.8, -0.25, 0.55 - i * 0.12), 0.045 if kind == "professor" else 0.03, 0.0095 * thick, light if i % 2 else hair, (0, 0, -0.004), 5))
        part(name("Brow" + side), hairs, (s * 0.085, -0.2, 1.48), head)


def hair_of(kind, bald, hair, light):
    """Low hair, which fits under every hat, and high hair, which does not."""
    rng = random.Random(4)
    gold = material("Gold", (1.0, 0.74, 0.22), 0.28, 0.75)
    under_hair = Surface(bald)

    def spot(around, up, lift):
        """A place on the head: degrees round from the front (positive is their left), degrees up, meters off the skin."""
        a, e = math.radians(around), math.radians(up)
        way = Vector((math.sin(a) * math.cos(e), -math.cos(a) * math.cos(e), math.sin(e)))
        at, _, _, _ = under_hair.tree.ray_cast(CROWN + way * 2, -way)
        return at + way * lift

    def lock(places, radii, mat=hair, flat=0.55, sides=8, steps=4):
        return strand([spot(*p) for p in places], radii, mat, sides, steps, flat)

    def curl(a, e, r, lift):
        at = spot(a, e, lift)
        out = (at - CROWN).normalized()
        side = out.cross(Vector((0, 0, 1))).normalized()
        up = side.cross(out)
        wound = [at + (side * math.cos(t) + up * math.sin(t)) * r * q + out * r * (0.86 - 0.5 * q) for t, q in [(j * 0.95 + a, 1.0 - 0.115 * j) for j in range(8)]]
        return [ball(at, r * 0.95, hair, detail=12), strand(wound, [r * 0.22, r * 0.34, r * 0.3, r * 0.22], light, 6, 3)]

    # hair that fits under every hat, and hair that does not
    low, high = [], []
    line = {"rookie": lambda x, y, z: min(z - (1.5 - max(0.0, y + 0.02) * 1.9), z - 1.24),
            "cat": lambda x, y, z: min(z - (1.5 - max(0.0, y + 0.06) * 2.6 - 0.12 * max(0.0, abs(x) - 0.1)), z - 1.24),
            "muscle": lambda x, y, z: max(min(z - (1.49 - max(0.0, y + 0.04) * 1.7), z - 1.29), -1),
            "professor": lambda x, y, z: min(z - 1.33, y - 0.03, 1.47 + 0.1 * y - z),
            "acrobat": lambda x, y, z: min(z - (1.49 - max(0.0, y + 0.05) * 1.9), z - 1.27),
            "granny": lambda x, y, z: min(z - (1.5 - max(0.0, y + 0.05) * 2.0), z - 1.26),
            "messy": lambda x, y, z: min(z - (1.5 - max(0.0, y + 0.02) * 1.9), z - 1.24),
            "curly": lambda x, y, z: min(z - (1.5 - max(0.0, y + 0.05) * 2.0), z - 1.25),
            "mohawk": lambda x, y, z: min(z - (1.5 - max(0.0, y + 0.04) * 1.7), z - 1.3),
            "afro": lambda x, y, z: min(z - (1.5 - max(0.0, y + 0.05) * 2.0), z - 1.25),
            "baker": lambda x, y, z: min(z - 1.33, y - 0.0, 1.45 + 0.1 * y - z)}.get(kind, lambda x, y, z: min(z - (1.49 - max(0.0, y + 0.05) * 1.9), z - 1.27))
    low.append(patch(bald, hair, line, 0.002, 0.007 if kind in ("muscle", "mohawk") else 0.012))
    if kind == "rookie":
        for i in range(15):  # shaggy, with ends that flick out
            a = 78 + 204 * i / 14
            way = 1 if a < 180 else -1
            short = min(abs(a - 90), abs(a - 270)) < 22
            k = rng.uniform(-3, 3)
            low.append(lock([(a - 4 * way, 26, 0.006), (a, 8, 0.013)] + ([(a + 3 * way, 1, 0.016), (a + 5 * way, -7 + k, 0.022)] if short else [(a + 3 * way, -16, 0.015), (a + 7 * way, -30 + k, 0.022), (a + 13 * way, -38 + k, 0.042)]),
                            [0.02, 0.032, 0.029, 0.018, 0.004], light if i % 4 == 1 else hair))
        for w in (1, -1):  # curved sideburns
            low.append(lock([(w * 72, 24, 0.004), (w * 68, 6, 0.007), (w * 66, -8, 0.006), (w * 60, -19 - 3 * w, 0.005)], [0.016, 0.023, 0.018, 0.003], hair))
            low.append(lock([(w * 80, 22, 0.006), (w * 77, 4, 0.009), (w * 74, -8, 0.007)], [0.014, 0.018, 0.003], light))
        low.append(lock([(-14, 27, 0.004), (-20, 20, 0.012), (-32, 15, 0.012), (-42, 17, 0.018)], [0.012, 0.017, 0.013, 0.003], hair))  # one always escapes
        for i in range(10):  # a quiff that will not lie down
            x = -52 + 11.5 * i
            up = 1 - abs(i - 4.5) / 7
            high.append(lock([(x, 24, 0.002), (x - 4, 40, 0.035 + 0.045 * up), (x - 16, 60, 0.05 + 0.055 * up), (x - 48, 66, 0.045 + 0.05 * up + 0.012 * (i % 3))], [0.02, 0.036, 0.034, 0.005], light if i % 3 == 1 else hair, 0.65))
        for i in range(8):
            a = 92 + 25 * i
            high.append(lock([(a, 72, 0.012), (a + 8, 52, 0.028), (a + 14, 34, 0.026), (a + 20, 18, 0.026)], [0.024, 0.037, 0.034, 0.006], light if i % 3 == 0 else hair))
        high.append(lock([(178, 62, 0.02), (184, 56, 0.07), (170, 48, 0.1)], [0.02, 0.018, 0.003], light))
    elif kind in ("cat", "bob"):
        for i in range(17):  # a sharp bob
            a = 62 + 236 * i / 16
            w = 1 if a < 180 else -1
            front = max(0.0, 1 - min(a - 62, 298 - a) / 32)
            low.append(lock([(a, 27, 0.006), (a, 6, 0.014), (a - 2 * w * front, -16, 0.017), (a - 9 * w * front, -31 - 4 * front, 0.012), (a - (6 + 17 * front) * w, -38 - 8 * front, 0.002 + 0.004 * front)], [0.02, 0.031, 0.034, 0.028, 0.004], light if i in (3, 9, 12) else hair, 0.5))
        for i in range(8):  # fringe swept to one side, only a little of it below a hat
            high.append(lock([(30 - 6 * i, 62, 0.01), (22 - 9 * i, 42, 0.022), (8 - 11 * i, 26, 0.018), (-6 - 11 * i, 17 - (i % 2) * 2, 0.012)], [0.022, 0.034, 0.028, 0.004], light if i in (2, 6) else hair, 0.5))
        for i in range(14):
            a = 45 + 270 * i / 13
            high.append(lock([(a * 0.6 + 72, 80, 0.006), (a, 58, 0.02), (a, 32, 0.022), (a, 12, 0.02)], [0.02, 0.036, 0.038, 0.012], light if i in (4, 9) else hair, 0.5))
        high.append(lock([(10, 78, 0.01), (-10, 74, 0.07), (-30, 60, 0.085)], [0.014, 0.012, 0.002], light))
    elif kind == "muscle":
        for i in range(9):  # combed back to a proud little bun
            a = -64 + 16 * i
            high.append(lock([(a, 25, 0.002), (a * 1.05, 45, 0.014), (a * 1.3, 66, 0.018), (180, 68, 0.03)], [0.016, 0.03, 0.03, 0.02], light if i % 3 == 1 else hair))
        for i in range(6):
            a = 100 + 32 * i
            high.append(lock([(a, 22, 0.002), (a, 42, 0.014), (180, 62, 0.03)], [0.016, 0.03, 0.02], hair))
        bun = spot(180, 68, 0.066)
        high.append(ball(bun, 0.05, hair, detail=16))
        for i in range(7):
            t = math.tau * i / 7
            c = lambda q, r: bun + Vector((math.sin(q) * r, math.cos(q) * r * 0.75, math.cos(q) * r * 0.65))
            high.append(strand([c(t, 0.02) + Vector((0, 0.03, 0.036)), c(t + 0.7, 0.045) + Vector((0, 0.018, 0.02)), c(t + 1.3, 0.052) - Vector((0, 0.008, 0.012))], [0.01, 0.02, 0.006], light if i % 3 == 0 else hair, 7, 3))
        high.append(ring(spot(180, 68, 0.028), 0.034, 0.0095, material("BandanaRed", (0.78, 0.1, 0.1), 0.9), (-24, 0, 0)))
    elif kind == "professor":
        for i in range(26):  # bald on top, a storm at the sides
            a = 74 + 212 * i / 25
            w = 1 if a < 180 else -1
            side = 1 - abs(abs(a - 180) - 78) / 78
            k = rng.uniform(-1, 1)
            low.append(lock([(a, 8 - 14 * (i % 2), 0.0), (a + 3 * w, 6 - 17 * (i % 2), 0.03 + 0.014 * side), (a + (9 + 5 * k) * w, 3 - 26 * (i % 2) + 8 * k, 0.045 + 0.04 * side)], [0.03, 0.036, 0.008], light if i % 3 else hair, 0.75))
        for a, b, k in ((-8, 30, 0.075), (12, 60, 0.09), (4, -40, 0.06)):  # three hairs with ideas of their own
            high.append(lock([(a, 74, 0.0), (a + b * 0.3, 78, 0.04), (a + b, 70, k), (a + b * 2, 62, k * 0.75)], [0.0048, 0.0042, 0.0036, 0.001], hair, 1.0, 6))
    elif kind == "acrobat":
        for i in range(17):  # slick, all of it pulled into the bun
            a = 48 + 264 * i / 16
            w = 1 if a < 180 else -1
            low.append(lock([(a, 27, 0.005), (a + (180 - a) * 0.4, 16, 0.013), (a + (180 - a) * 0.75, 2, 0.016), (180 - 5 * w, -8, 0.02)], [0.016, 0.026, 0.024, 0.014], light if i % 4 == 1 else hair, 0.5))
            high.append(lock([(a * 0.86 + 25, 27, 0.004), (a * 0.7 + 54, 50, 0.012), (a * 0.4 + 108, 60, 0.015), (180, 34, 0.014)], [0.016, 0.03, 0.03, 0.02], light if i % 4 == 1 else hair, 0.45))
        for i in range(9):
            a = -56 + 14 * i
            high.append(lock([(a, 26, 0.003), (a * 0.95, 48, 0.013), (a * 0.8, 72, 0.016), (180, 60, 0.014)], [0.014, 0.027, 0.03, 0.02], light if i % 3 == 0 else hair, 0.45))
        bun = spot(180, -7, 0.055)
        low.append(ball(bun, (0.07, 0.056, 0.066), hair, detail=18))
        for i in range(3):
            loop = [bun + Vector((math.sin(t) * r, 0.05 - r * 0.55, math.cos(t) * r)) for t, r in [(i * math.tau / 3 + j * 0.75, 0.018 + 0.0085 * j) for j in range(8)]]
            low.append(strand(loop, [0.008, 0.019, 0.019, 0.008], light if i == 0 else hair, 8, 3))
        low += [strand([bun + Vector((-0.075, 0.02, 0.07)), bun + Vector((0.08, 0.03, -0.055))], [0.006, 0.005], gold, 7, 1), ball(bun + Vector((-0.08, 0.02, 0.075)), 0.016, gold, detail=12)]
        low.append(lock([(58, 26, 0.003), (62, 10, 0.006), (57, -4, 0.006), (50, -7, 0.007), (49, -1, 0.007), (53, 1, 0.008)], [0.01, 0.0125, 0.009, 0.007, 0.006, 0.003], hair, 0.7, 7))  # kiss curl
        low.append(lock([(-60, 24, 0.003), (-64, 6, 0.006), (-60, -8, 0.006)], [0.01, 0.0125, 0.003], hair, 0.7, 7))
    elif kind == "granny":  # sets of soft curls
        for i in range(15):
            low += curl(62 + 236 * i / 14, 4 - 5 * (i % 2), 0.036, 0.004)
        for i in range(11):
            low += curl(100 + 16 * i, -17 - 3 * (i % 2), 0.034, 0.004)
        for e, n, r in ((24, 15, 0.042), (44, 12, 0.047), (64, 8, 0.05), (86, 1, 0.054)):
            for i in range(n):
                high += curl(360 * (i + 0.5 * (n % 2)) / n, e, r, 0.012)
    elif kind == "messy":  # slept on it, badly
        for i in range(17):
            a = 62 + 236 * i / 16
            way = 1 if a < 180 else -1
            k = rng.uniform(-6, 6)
            low.append(lock([(a, 26, 0.005), (a + 3 * way, 6, 0.018), (a + 2 * way, -14 + k, 0.03), (a - (8 + k) * way, -24 + 2 * k, 0.062)], [0.02, 0.036, 0.03, 0.004], light if i % 4 == 1 else hair, 0.6))
        for i in range(30):
            a, e = 137.5 * i, 86 - 60 * (i / 30) ** 0.8
            k = rng.uniform(-28, 28)
            high.append(lock([(a, e, 0.0), (a + k * 0.4, e + 3, 0.05), (a + k, e - 4, 0.1 + 0.05 * rng.random()), (a + k * 1.8, e - 14, 0.125 + 0.05 * rng.random())], [0.034, 0.042, 0.03, 0.004], light if i % 4 == 1 else hair, 0.7, 7))
    elif kind == "curly":
        for i in range(12):
            low += curl(66 + 228 * i / 11, 4 - 9 * (i % 2), 0.05, 0.012)
        for i in range(9):
            low += curl(100 + 20 * i, -22 - 5 * (i % 2), 0.05, 0.012)
        for e, n, r in ((22, 12, 0.058), (44, 10, 0.066), (66, 6, 0.068), (88, 1, 0.07)):
            for i in range(n):
                high += curl(360 * (i + 0.5 * (n % 4 == 2)) / n + rng.uniform(-6, 6), e, r * rng.uniform(0.9, 1.1), 0.024)
    elif kind == "mohawk":
        for i in range(13):  # over the top like a cockerel
            t = i / 12
            e = 30 + 175 * t
            a, up = (0, e) if e <= 90 else (180, 180 - e)
            tall = 0.13 + 0.09 * math.sin(math.pi * min(1.0, t * 1.15)) + 0.02 * (i % 2)
            back = e + 14 + 6 * (i % 2)
            b, up2 = (0, back) if back <= 90 else (180, 180 - back)
            mid = (b, up2, tall * 0.6)
            high.append(lock([(a, up, -0.01), mid, (b, up2 - (6 if b else -6), tall)], [0.045, 0.045, 0.007], light if i % 3 == 1 else hair, 0.62, 8))
    elif kind == "afro":
        for i in range(17):
            a = 58 + 244 * i / 16
            low += [ball(spot(a, 8, 0.036), 0.066 * rng.uniform(0.9, 1.12), light if i % 5 == 1 else hair, detail=12), ball(spot(a, -17, 0.03), 0.058 * rng.uniform(0.9, 1.1), hair, detail=12)]
        for i in range(46):
            a, e = 137.5 * i, 90 - 68 * (i / 46) ** 0.62
            high.append(ball(spot(a, e, 0.095), 0.085 * rng.uniform(0.9, 1.15), light if i % 6 == 1 else hair, detail=12))
    elif kind == "baker":  # little at the sides, and one swirl of whipped cream
        for i in range(12):
            low += curl(88 + 184 * i / 11, 3 - 15 * (i % 2), 0.034, 0.006)
        at = spot(0, 84, 0.0)
        wound = [at + Vector((math.cos(j * 0.8) * (0.052 - 0.0036 * j), math.sin(j * 0.8) * (0.052 - 0.0036 * j), 0.0095 * j)) for j in range(14)]
        high.append(strand(wound + [wound[-1] + Vector((0.016, -0.01, 0.028)), wound[-1] + Vector((0.034, -0.02, 0.022))], [0.022, 0.03, 0.028, 0.027, 0.026, 0.025, 0.024, 0.022, 0.02, 0.019, 0.017, 0.015, 0.013, 0.012, 0.01, 0.003], hair, 9, 2))
    else:  # combed tight to the back, and then something happens: bun, pony, braids, dot
        for i in range(17):
            a = 48 + 264 * i / 16
            low.append(lock([(a, 27, 0.005), (a + (180 - a) * 0.35, 14, 0.013), (a + (180 - a) * 0.7, 0, 0.016), (a + (180 - a) * 0.9, -10, 0.014)], [0.016, 0.028, 0.026, 0.014], light if i % 4 == 1 else hair, 0.5))
        for i in range(20):
            a = 360 * i / 20 - 180
            high.append(lock([(a, 24, 0.003), (a, 44, 0.013), (a, 64, 0.018), (a, 80, 0.02)], [0.02, 0.037, 0.034, 0.018], light if i % 4 == 1 else hair, 0.45))
        if kind in ("bun", "dot"):
            top = spot(180, 74, 0.075 if kind == "bun" else 0.06)
            big = 0.1 if kind == "bun" else 0.085
            high.append(ball(top, (big, big, big * 0.86), hair, detail=20))
            for i in range(7):
                t = math.tau * i / 7
                c = lambda q, r, z: top + Vector((math.sin(q) * r, math.cos(q) * r, z)) * (big / 0.1)
                high.append(strand([c(t, 0.09, -0.05), c(t + 0.5, 0.106, 0.0), c(t + 1.1, 0.08, 0.056), c(t + 1.9, 0.02, 0.09)], [0.012, 0.03, 0.028, 0.008], light if i % 3 == 0 else hair, 7, 3))
            if kind == "dot":  # two pencils she has been looking for all day
                for tilt, wood in ((0.7, "PencilYellow"), (-0.9, "PencilRed")):
                    way = Vector((math.cos(tilt), 0.12, math.sin(tilt)))
                    paint_ = material(wood, (0.95, 0.7, 0.15) if tilt > 0 else (0.8, 0.2, 0.16), 0.6)
                    high += [strand([top - way * 0.15, top + way * 0.15], [0.0125] * 2, paint_, 6, 1), strand([top + way * 0.15, top + way * 0.185], [0.0125, 0.001], material("PencilWood", (0.93, 0.78, 0.58), 0.8), 6, 1), strand([top - way * 0.18, top - way * 0.15], [0.0135] * 2, material("Rubber", (0.92, 0.5, 0.52), 0.8), 8, 1)]
                for a, e in ((20, 40), (-150, 30), (110, 34)):
                    high.append(lock([(a, e, 0.01), (a + 14, e + 14, 0.07), (a + 34, e + 8, 0.1)], [0.01, 0.009, 0.002], light, 0.8, 6))
            else:
                high.append(ring(spot(180, 74, 0.008), 0.056, 0.014, material("Scrunchie", (0.93, 0.35, 0.5), 0.85), (-16, 0, 0)))
        elif kind == "pony":
            root = spot(180, 6, 0.03)
            low.append(ring(root, 0.034, 0.015, material("Scrunchie", (0.93, 0.35, 0.5), 0.85), (76, 0, 0)))
            for dx, long, mat in ((0, 0.3, hair), (0.024, 0.26, light), (-0.026, 0.27, hair), (0.008, 0.22, hair)):
                low.append(strand([root + Vector((dx * 0.4, -0.02, 0)), root + Vector((dx, 0.085, 0.03)), root + Vector((dx * 1.9, 0.15, -0.06)), root + Vector((dx * 2.2, 0.15, -long * 0.72)), root + Vector((dx + 0.03, 0.2, -long))], [0.024, 0.036, 0.046, 0.04, 0.004], mat, 9, 5))
        elif kind == "braids":
            for s in (1, -1):
                root = spot(s * 112, -10, 0.022)
                line_ = curve([root, root + Vector((s * 0.05, -0.02, -0.05)), root + Vector((s * 0.075, -0.05, -0.13)), root + Vector((s * 0.07 + 0.02, -0.07, -0.22))], 4)
                for i, at in enumerate(line_):
                    r = 0.035 - 0.0011 * i
                    low.append(ball(at + Vector((s * 0.012 * (-1) ** i, 0.006 * (-1) ** i, 0)), (r, r * 0.9, r * 0.74), light if i % 4 == 1 else hair, (0, 24 * (-1) ** i, 0), 12))
                low += [ring(line_[-1] + Vector((0, 0, -0.018)), 0.017, 0.01, material("Scrunchie", (0.93, 0.35, 0.5), 0.85)), tuft(line_[-1] + Vector((0, 0, -0.022)), (s * 0.2, -0.1, -1), 0.055, 0.024, hair, (0, 0, 0), 8)]
    return low, high


def make_head(who, body=None):
    """Builds the parts of one head around material names the game recolors. Returns the Head part."""
    skin, fold = material("Skin", (0.95, 0.72, 0.57), 0.5), material("Fold", (0.8, 0.5, 0.4), 0.6)
    hair, light = material("Hair", (0.55, 0.27, 0.12), 0.75), material("HairLight", (0.72, 0.38, 0.17), 0.7)
    white, inside = material("White", (0.96, 0.95, 0.92), 0.35), material("Mouth", (0.3, 0.06, 0.07), 0.5)
    red, gold = material("Tongue", (0.86, 0.3, 0.32), 0.45), material("Gold", (1.0, 0.74, 0.22), 0.28, 0.75)
    eyes, iris = material("EyeWhite", (0.97, 0.95, 0.9), 0.55), material("Iris", (0.24, 0.5, 0.42), 0.5)
    ink, shine = material("Ink", (0.05, 0.04, 0.05), 0.4), material("Shine", (1, 1, 1), 0.4, emission=0.5)
    pearl = material("Pearl", (0.97, 0.95, 0.9), 0.15)
    lipstick = {"acrobat": material("LipBerry", (0.75, 0.1, 0.32), 0.3), "granny": material("LipCoral", (0.9, 0.3, 0.32), 0.35)}.get(who)
    shadow = {"cat": material("LidPlum", (0.42, 0.25, 0.5), 0.5), "acrobat": material("LidTeal", (0.1, 0.55, 0.58), 0.4), "granny": material("LidSky", (0.52, 0.68, 0.86), 0.5)}.get(who, skin)
    face = skull(who, skin, 5200, True, False)
    face_bare = face.copy()
    face_bare.data = face.data.copy()
    bpy.context.collection.objects.link(face_bare)
    on = Surface(face)
    ruddy = {"rookie": 1.0, "granny": 1.0, "professor": 0.8, "baker": 1.3}.get(who, 0.6)
    beard = {"rookie": 0.8, "muscle": 1.6}.get(who, 0.0)

    def complexion(x, y, z):
        blush = 0.0 if y > 0.02 else math.exp(-((abs(x) - 0.132) / 0.042) ** 2 - ((z - 1.318) / 0.032) ** 2) * 0.85
        blush = max(blush, 0.55 * min(1.0, max(0.0, (abs(x) - 0.205) * 30))) * ruddy
        stubble = min(1.0, max(0.0, (1.29 - z - 0.25 * abs(x)) * 22)) * (y < 0.03) * min(1.0, max(0.0, (z - 1.16) * 20)) * beard
        return (1 - 0.18 * stubble, 1 - 0.3 * blush - 0.18 * stubble, 1 - 0.32 * blush - 0.15 * stubble)

    tint(face, complexion)
    bald = skull(who, None, 4500, False, False)
    low, high = hair_of(who, bald, hair, light)
    head = [face]
    extra = lambda x, z, r, mat, lift=0.0005: ball(on.front(x, z, lift), (r, r * 0.45, r), mat, detail=8)
    if who == "rookie":
        head += [extra(s * (0.105 + dx), 1.338 + dz, r, fold) for s in (1, -1) for dx, dz, r in ((0, 0, 0.005), (0.022, 0.007, 0.0042), (0.04, -0.004, 0.0046), (0.014, -0.018, 0.0038), (-0.02, -0.007, 0.0036))]
        tape, dots = material("Plaster", (0.93, 0.7, 0.5), 0.8), material("PlasterPad", (0.98, 0.9, 0.78), 0.8)  # a plaster from the last job
        at = Vector((-0.125, 0, 1.292))
        for turn, mat, wide, lift in ((0.5, tape, 0.034, 0.0035), (0.5, dots, 0.012, 0.0055)):
            c, d = math.cos(turn), math.sin(turn)
            grid = [on.front(at.x + u * wide * c - v * 0.0125 * d, at.z + u * wide * d + v * 0.0125 * c, lift) for u in (-1, -0.6, 0, 0.6, 1) for v in ((-0.6, 0, 0.6) if abs(u) == 1 and mat is tape else (-1, 0, 1))]
            strip = shape(grid, [(i * 3 + j, i * 3 + 3 + j, i * 3 + 4 + j, i * 3 + 1 + j) for i in range(4) for j in range(2)], mat)
            if sum(f.normal.y for f in strip.data.polygons) > 0:
                strip.data.flip_normals()
            head.append(strip)
    if who == "cat":
        head += [extra(-0.088, 1.302, 0.0055, ink)]
    if who == "muscle":
        ear = on.out((0, 0, 1.36), (1, 0.12, 0), 0.0)
        head.append(ring(ear + Vector((0.004, 0, -0.012)), 0.0155, 0.004, gold, (90, 0, 65)))
        head.append(strand([on.front(0.004, 1.194 + dz, -0.0005) for dz in (0.014, 0.0, -0.014)], [0.0015, 0.005, 0.0015], fold, 6, 3))
    if who == "professor":
        head += [extra(x, z, 0.0048, fold, 0) for x, z in ((0.06, 1.53), (0.088, 1.545), (-0.09, 1.515))]
        head += [extra(0.142, 1.262, 0.008, ink), extra(0.152, 1.273, 0.005, ink)]  # his pen leaks
    if who == "acrobat":
        head += [extra(0.072, 1.293, 0.006, ink)]
        for s in (1, -1):
            ear = on.out((0, 0, 1.345), (s, 0.1, 0), 0.0)
            head += [ball(ear + Vector((s * 0.003, -0.004, 0.002)), 0.009, gold, detail=10), ring(ear + Vector((s * 0.008, -0.004, -0.04)), 0.034, 0.0048, gold, (90, 0, 78))]
    if who == "granny":
        for s in (1, -1):
            ear = on.out((0, 0, 1.34), (s, 0.1, 0), 0.0)
            head += [ball(ear + Vector((s * 0.006, -0.008, -0.004)), 0.017, pearl, detail=12)]
        for s in (1, -1):
            head.append(strand([on.front(s * (0.078 + dx), 1.262 + dz, 0.0) for dx, dz in ((0.03, 0.03), (0.042, 0.004), (0.034, -0.022))], [0.0015, 0.0042, 0.0015], fold, 6, 4))
    head.append(strand([on.front(x, 1.207 + FACES[who].get("drop", 0) * -0.6 + 1.5 * (x - 0.008) ** 2, -0.0008) for x in (-0.034, 0.008, 0.05)], [0.002, 0.005, 0.002], fold, 6, 4))
    name = lambda part_: part_ if who == "rookie" else part_ + "_" + who
    head = part(name("Head"), head, (0, 0, 1.13), body)

    mats = (inside, white, fold, red, gold)
    lips = (lipstick, 0.0075) if lipstick else None
    smile = {"rookie": dict(z=1.25, x=0.018, wide=0.104, opened=0.06, curve_=0.03, tilt=0.014, teeth=((-0.62, -0.13), (0.1, 0.62))),
             "cat": dict(z=1.243, x=0.01, wide=0.07, opened=0.0, curve_=0.02, tilt=0.011),
             "muscle": dict(z=1.25, x=0.0, wide=0.09, opened=0.036, curve_=0.014, teeth=((-0.6, -0.33), (-0.31, -0.02), (0.0, 0.29), (0.31, 0.6)), gold=2),
             "professor": dict(z=1.247, x=0.0, wide=0.066, opened=0.036, curve_=0.02, tilt=-0.004, teeth=((-0.32, -0.02), (0.02, 0.32))),
             "acrobat": dict(z=1.25, x=0.004, wide=0.088, opened=0.046, curve_=0.026, tilt=0.003, teeth=((-0.78, 0.78),), lips=lips),
             "granny": dict(z=1.25, x=0.0, wide=0.066, opened=0.0, curve_=0.018, tilt=0.003, lips=lips),
             "baker": dict(z=1.256, x=-0.006, wide=0.082, opened=0.03, curve_=0.034, tilt=-0.006, teeth=((-0.5, 0.5),)),
             "dot": dict(z=1.246, x=0.01, wide=0.05, opened=0.022, curve_=0.012, tilt=0.008, teeth=((-0.45, -0.02), (0.04, 0.5)))}[who]
    at = (0.012, -0.2, 1.246)
    made = mouth_of(on, mats, **smile)
    if who == "cat":  # one fang
        made.append(decal(on, 0.036, 0.05, lambda q: 1.234 + abs(q - 0.043) * 2.0, lambda q: 1.2515, white, 0.0045, 6, 2))
    part(name("MouthSmile"), made, at, head)
    part(name("MouthOh"), mouth_oh(on, mats, size=1.1 if who == "muscle" else 1.0, lips=lips), at, head)
    part(name("MouthWorry"), mouth_worry(on, mats, lips=lips), at, head)

    for s, side in SIDES:
        at = EYE_AT[s]
        if who == "rookie":
            part("Eye" + side, [eye(at, EYE, eyes, iris, ink, shine, (0, 0), ((0.17, 0.2, 0.13),))], at, head)
        dome = [lid(at, EYE * 1.075, shadow, fold)]
        if shadow != skin:  # lashes
            for i in range(5 if who != "granny" else 3):
                a = s * math.radians((26, 44, 60, 74, 87)[i])
                out = Vector((math.sin(a), -math.cos(a), 0))
                foot = at + out * EYE * 1.08
                long = (0.012 + 0.0055 * i) * (1 if who != "granny" else 0.8)
                dome.append(strand([foot, foot + out * long * 0.7 + Vector((s * 0.002, 0, -0.002)), foot + out * long + Vector((s * 0.006, 0, 0.012))], [0.0042, 0.0034, 0.0008], ink, 6, 3))
        dome = join(dome)
        dome.data.transform(Matrix.Translation(at) @ Euler(({"muscle": -0.3, "cat": -0.46}.get(who, -0.62), s * -0.14, 0)).to_matrix().to_4x4() @ Matrix.Translation(-at))
        part(name("Lid" + side), [dome], at, head)
        under = lid(at, EYE * 1.065, skin)
        under.data.transform(Matrix.Translation(at) @ Euler((math.pi + 0.78, 0, 0)).to_matrix().to_4x4() @ Matrix.Translation(-at))
        part(name("Under" + side), [under], at, head)
    brows_of(who, on, hair, light, name, head)
    part(name("Nose"), [nose_of(who)], (0, -0.2, 1.36), head)
    part(name("Hair"), low, (0, 0, 1.13), head)
    part(name("Hat_none"), high, (0, 0, 1.13), head)
    make_mask(name("Face_mask"), face_bare, head)
    bpy.data.objects.remove(bald)
    return head, on


def make_mask(name, face, head):
    """A cloth mask that follows this very face, nose and all."""
    cloth_, thread = material("Dark", (0.07, 0.07, 0.1), 0.65), material("Thread", (0.93, 0.85, 0.66), 0.9)
    holes = lambda x, y, z: min(math.hypot(x - s * 0.088, z - 1.405) for s in (-1, 1)) - EYE * 1.1 if y < 0 else 1
    bridge = lambda x: math.exp(-(x / 0.047) ** 2)  # it only just crosses the nose
    side = lambda y: 0.103 - 0.076 * min(1.0, max(0.0, (y + 0.17) / 0.17))
    middle = lambda y: 1.402 + 0.062 * min(1.0, max(0.0, (y + 0.15) / 0.15))
    top = lambda x, y: middle(y) + side(y) - 0.028 * bridge(x) * (y < 0)
    low = lambda x, y: middle(y) - side(y) + 0.137 * bridge(x) * (y < 0)
    bare = lambda x, y, z: 1 if z > 1.39 else y + 0.236  # never onto the tip of the nose
    mask = patch(face, cloth_, lambda x, y, z: min(top(x, y) - z, z - low(x, y), holes(x, y, z), 0.216 - abs(x) + max(0.0, -y - 0.05), bare(x, y, z)), 0.004, 0.0075, 2)
    on_mask = Surface(mask)
    pieces = [mask]
    on_face = Surface(face)

    def runs(spots, inside):
        """Splits a line into the pieces that are on the mask."""
        found, now = [], []
        for spot in spots + [None]:
            if spot and inside(*spot):
                now.append(spot)
            elif now:
                found.append(now)
                now = []
        return [run for run in found if len(run) > 4]

    def between(x, z):
        y = on_face.front(x, z).y
        return min(top(x, y) - z, z - low(x, y), bare(x, y, z))

    def edge(x, line):
        """Height of the upper or lower edge as seen from the front."""
        z = 1.405
        for _ in range(6):
            z = line(x, on_face.front(x, z).y)
        return z
    hems = []
    for s in (-1, 1):  # a rolled hem hides the cut, thread runs next to it
        circle = lambda r: [(s * 0.088 + s * math.sin(a) * r, 1.405 + math.cos(a) * r) for a in [math.radians(-125 + 5 * i) for i in range(73)]]
        hems += runs(circle(EYE * 1.1 + 0.002), lambda x, z: between(x, z) > 0.0)
        for run in runs(circle(EYE * 1.1 + 0.013), lambda x, z: between(x, z) > 0.007):
            pieces.append(stitches([on_mask.front(x, z, 0.0008) for x, z in run], thread, 0.009, 0.0085, 0.0024))
    row = [i * 0.004 - 0.2 for i in range(101)]
    hems += runs([(x, edge(x, low)) for x in row], lambda x, z: min(holes(x, -1, z), bare(x, on_face.front(x, z).y, z)) > 0) + runs([(x, edge(x, top)) for x in row], lambda x, z: holes(x, -1, z) > 0)
    for run in hems:
        pieces.append(strand([on_face.front(x, z, 0.007) for x, z in run[::2]], [0.0068] * 2, cloth_, 7, 1))
    for dz in (-0.017, 0.017):
        pieces.append(stitches([on_mask.out((0, 0.02, 1.464 + dz), (math.sin(a), -math.cos(a), 0), 0.0006) for a in [math.radians(80 + i * 10) for i in range(21)]], thread, 0.009, 0.0085, 0.0022))
    knot = Vector((0, 0.24, 1.464))
    pieces += [ball(knot, (0.03, 0.02, 0.026), cloth_), ball(knot + Vector((0.012, 0.012, 0.004)), (0.016, 0.012, 0.024), cloth_, (0, 24, 0))]
    mask = part(name, pieces, (0, 0, 1.13), head)
    if name == "Face_mask":
        part("MaskTails", [strand([knot, knot + Vector((s * 0.035, 0.035, -0.03)), knot + Vector((s * 0.05, 0.045, -0.09)), knot + Vector((s * 0.085, 0.06, -0.15 + s * 0.012))], [0.013, 0.021, 0.026, 0.022], cloth_, 10, 5, 0.25) for s in (-1, 1)], knot, mask)
    bpy.data.objects.remove(face)


def shrink(objects):
    """Heads, hats and faces are modeled around their own neck: this puts them on the body, big."""
    bpy.context.view_layer.update()
    was = {obj: obj.matrix_world.copy() for obj in objects}
    for obj in objects:  # what they turn around has to come along, or a lid would open where it should shut
        place = Matrix.Translation(BIG @ was[obj].translation)
        obj.data.transform(place.inverted() @ BIG @ was[obj])
        obj.matrix_world = place
        bpy.context.view_layer.update()
