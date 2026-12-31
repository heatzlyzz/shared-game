"""The burglars' heads: skull, nose, mouths, brows, lids and hair. burglar.py uses the rookie's, burglar_people.py the others'.

Everything is modeled large around eyes at EYES, like the hats. Nose, Hair and brows are parts of their own, so that everybody can wear
everybody's (shared/looks.gd). Hat_none is the hair a hat would squash.
"""
import math
import random

import bmesh

from mathutils import Euler, Matrix, Vector

from clay import *
from burglar_body import BIG
from people import *

EYES = (0, 0, 1.405)
EYE = 0.073
EYE_AT = {s: Vector((s * 0.081, -0.143, 1.394)) for s in (1, -1)}
SIDES = ((1, "L"), (-1, "R"))
CROWN = Vector((0, 0.01, 1.42))
UNDER_HAT = 1.448  # above this everybody may wear a hat
# Everybody has one clear shape: "jaw" is how wide the lower half is, "low" how far it hangs, "square" how boxy, "cheeks" how much they puff,
# "chin" how far the chin comes forward, how wide it is and how far down, "bones" are cheekbones, "line" is a sharp jaw, "old" presses in smile lines and crow's feet.
FACES = {
    "rookie": {"jaw": 1.02, "low": 0.008, "cheeks": 1.1, "ears": 1.2, "chin": (0.022, 0.062, 0.0), "nose": [((0, -0.216, -0.046), 0.028), ((0, -0.244, -0.072), 0.041)], "flat": (1.2, 0.95, 0.88)},
    "cat": {"jaw": 0.66, "low": 0.02, "cheeks": 0.5, "ears": 0.85, "chin": (0.012, 0.036, 0.004), "bones": 0.7, "nose": [((0, -0.205, -0.045), 0.013), ((0, -0.236, -0.072), 0.02)], "flat": (1.1, 0.95, 0.75)},
    "muscle": {"jaw": 1.2, "low": 0.03, "square": 1.0, "cheeks": 0.2, "ears": 0.8, "chin": (0.034, 0.085, 0.004), "nose": [((0.006, -0.222, -0.03), 0.034), ((-0.004, -0.25, -0.072), 0.056)], "flat": (1.3, 0.85, 0.8)},
    "professor": {"jaw": 0.68, "low": 0.046, "cheeks": 0.15, "ears": 1.3, "chin": (0.022, 0.05, 0.004), "bones": 1.0, "old": 0.8, "nose": [((0, -0.222, -0.028), 0.022), ((0, -0.272, -0.066), 0.03), ((0, -0.282, -0.106), 0.033)]},
    "acrobat": {"jaw": 0.8, "low": 0.036, "cheeks": 0.3, "ears": 0.85, "chin": (0.016, 0.052, 0.002), "bones": 1.0, "nose": [((0, -0.214, -0.028), 0.018), ((0, -0.246, -0.078), 0.032)], "flat": (1.2, 0.85, 0.8)},
    "granny": {"jaw": 1.1, "low": 0.0, "cheeks": 1.4, "ears": 0.95, "chin": (0.026, 0.045, -0.006), "old": 1.0, "nose": [((0, -0.216, -0.05), 0.024), ((0, -0.25, -0.082), 0.038)], "flat": (1.15, 1.0, 0.9)},
    "baker": {"jaw": 1.2, "low": 0.014, "cheeks": 1.6, "ears": 0.75, "chin": (0.03, 0.055, -0.024), "double": 1.0, "nose": [((0, -0.24, -0.068), 0.036)], "flat": (1.15, 0.95, 0.9)},
    "dot": {"jaw": 0.86, "low": 0.0, "cheeks": 1.0, "ears": 1.05, "chin": (0.018, 0.035, 0.0), "old": 0.8, "nose": [((0, -0.212, -0.045), 0.016), ((0, -0.24, -0.074), 0.028)], "flat": (1.15, 0.95, 0.85)},
    "heat": {"jaw": 0.85, "low": 0.016, "cheeks": 0.45, "ears": 0.9, "chin": (0.022, 0.06, 0.0), "bones": 0.5, "line": 1.0, "nose": [((0, -0.214, -0.034), 0.02), ((0, -0.244, -0.072), 0.031)], "flat": (1.15, 0.9, 0.82)},
}
# Noses, brows and hair anybody can choose, by their names in shared/looks.gd.
NOSES = {
    "button": {"nose": [((0, -0.226, -0.074), 0.025)]},
    "potato": {"nose": [((0, -0.262, -0.08), 0.062)], "flat": (1.15, 0.9, 0.88)},
    "long": {"nose": [((0, -0.22, -0.066), 0.027), ((0, -0.31, -0.07), 0.028), ((0, -0.375, -0.062), 0.033)]},
    "hook": {"nose": [((0, -0.235, -0.036), 0.024), ((0, -0.285, -0.062), 0.028), ((0, -0.278, -0.112), 0.022)]},
    "clown": {"nose": [((0, -0.27, -0.074), 0.062)]},
}
HAIRS = ("messy", "curly", "bun", "pony", "bob", "mohawk", "braids", "afro")
# How thick, how arched, how many loose hairs, and how much higher the inner and the outer end are.
# How far the upper lids hang open (nearer to 0 is sleepier), and how they slant.
LIDS = {"rookie": (-0.74, -0.03), "cat": (-0.5, 0.16), "muscle": (-0.4, 0.05), "professor": (-0.98, -0.08), "acrobat": (-0.56, 0.12), "granny": (-0.62, -0.18), "baker": (-0.84, -0.08), "dot": (-0.66, -0.1), "heat": (-0.5, 0.1)}
BROWS = {"rookie": (1.25, 0.016, 0, 0, 0), "cat": (0.7, 0.0, 0, -0.022, -0.006), "muscle": (1.75, 0.0, 0, -0.008, 0), "professor": (1.35, 0.022, 0, 0, 0), "acrobat": (0.7, 0.03, 0, 0, 0), "granny": (0.7, 0.02, 0, 0, 0),
         "baker": (0.95, 0.026, 0, 0, 0), "dot": (0.8, 0.014, 0, 0.006, 0), "heat": (1.1, 0.012, 0, -0.012, 0.012),
         "thin": (0.5, 0.036, 0, 0.018, 0.012), "thick": (2.0, 0.012, 0, 0, 0), "angry": (1.35, 0.0, 0, -0.026, 0.026), "one": (1.35, 0.004, 0, -0.004, 0)}


def toy_head(s, at, look, ears=True):
    """A skull with a brow, eye sockets, cheeks, a jaw and a chin. "at" is between the eyes. Above the brow all heads are the same, for the hats."""
    p = lambda x, y, z: (at[0] + x, at[1] + y, at[2] + z)
    jaw, low, square, cheeks = look.get("jaw", 1.0), look.get("low", 0.0), look.get("square", 0.0), look.get("cheeks", 1.0)
    s.add(s.ellipse(p(0, 0.012, 0.02), (0.214, 0.204, 0.182)))
    s.add(s.ellipse(p(0, -0.004, -0.095 - low * 0.6), (0.222 * jaw, 0.196, 0.142 + low * 0.4)), 0.14)
    if square:
        s.add(s.block(p(0, -0.01, -0.115 - low), (0.2 * jaw, 0.172, 0.108), 0.085), 0.09 - 0.03 * square)
    if cheeks:
        s.add(s.ellipse(p(0.12 * jaw, -0.09, -0.105), (0.095, 0.088, 0.07 + 0.012 * cheeks), True), 0.05 + 0.03 * cheeks)
    if look.get("bones"):
        s.add(s.ellipse(p(0.142, -0.1, -0.066), (0.052, 0.042, 0.024), True, (0, -24, 0)), 0.05 * look["bones"])
    if look.get("chin"):
        out, wide, drop = look["chin"]
        s.add(s.ellipse(p(0, -0.096 - out, -0.182 - low * 0.8 - drop), (wide * 1.1, 0.05, 0.042)), 0.085)
    if look.get("line"):  # from below the ear, around the corner of the jaw, to the chin
        s.add(s.line([p(0.142, 0.03, -0.08), p(0.13, 0.0, -0.17), p(0.098, -0.078, -0.194 - low * 0.5), p(0.05, -0.128, -0.204 - low * 0.5)], [0.03, 0.03, 0.027, 0.026], True), 0.06)
        s.add(s.block(p(0, -0.13, -0.196 - low * 0.5), (0.058, 0.034, 0.028), 0.022), 0.06)
    if look.get("double"):
        s.add(s.ellipse(p(0, -0.09, -0.232 - low), (0.125, 0.085, 0.04)), 0.02)
    # a brow over sockets, so the eyes lie in the face and not on it
    s.add(s.line([p(0.02, -0.178, 0.058), p(0.09, -0.178, 0.074), p(0.152, -0.132, 0.056)], [0.02, 0.027, 0.018], True), 0.045)
    for w in (1, -1):
        spot = EYE_AT[w] - Vector(EYES)
        s.cut(s.ellipse(p(spot.x, spot.y - 0.012, spot.z), (EYE * 1.08, EYE * 1.08, EYE * 1.08)), 0.014)
    if look.get("old"):
        k = look["old"]
        s.fold([p(0.058, -0.21, -0.085), p(0.098 * min(1, jaw + 0.05), -0.186, -0.122), p(0.104 * min(1, jaw + 0.05), -0.168, -0.162)], -0.0085 * k, 0.0075, True)
        for turn in (0.012, -0.008, -0.028):
            s.fold([p(0.162, -0.112, turn - 0.004), p(0.192, -0.07, turn * 1.9)], -0.005 * k, 0.006, True)
    s.add(s.line([p(0, 0.02, -0.1), p(0, 0.012, -0.29)], [0.08, 0.095]), 0.03)
    if ears:
        e = look.get("ears", 1.0)
        s.add(s.ellipse(p(0.228, 0.02, -0.035), (0.03 * e, 0.032 * e, 0.052 * e), True, (0, 10, -22)), 0.014)
        s.cut(s.ellipse(p(0.228 + 0.026 * e, -0.008, -0.033), (0.018 * e, 0.018 * e, 0.03 * e), True, (0, 10, -22)), 0.012)


def skull(who, mat, triangles, ears=True, nose=True):
    s = Sculpt((-0.34, -0.36, 1.1), (0.34, 0.26, 1.63), 0.0052)
    toy_head(s, EYES, FACES[who], ears)
    return s.mesh(mat, triangles)


def nose_of(kind, triangles=900):
    """Only the nose. Its root is hidden in the skull."""
    look = NOSES.get(kind) or FACES[kind]
    honk = kind == "clown"
    s = Sculpt((-0.13, -0.47, 1.23), (0.13, -0.1, 1.47), 0.0044)
    spots, sizes = [tuple(EYES[i] + q[i] for i in range(3)) for q, _ in look["nose"]], [r for _, r in look["nose"]]
    x, y, z = spots[0]
    r = sizes[-1]
    s.add(s.line([(x, y + 0.1, z + 0.004)] + spots, [sizes[0] * 0.85] + sizes))
    s.add(s.ellipse(spots[-1], tuple(r * k * 1.06 for k in look.get("flat", (1, 1, 1)))), 0.014)
    made = s.mesh(material("Honk", (0.86, 0.12, 0.1), 0.55) if honk else material("Skin", (0.95, 0.72, 0.57), 0.5), triangles)
    tip, wide = Vector(spots[-1]), r * 1.7
    if not honk:
        def ruddy(x, y, z):
            red = math.exp(-((Vector((x, y, z)) - tip).length / wide) ** 2)
            return 1 - 0.02 * red, 1 - 0.2 * red, 1 - 0.2 * red
        tint(made, ruddy)
    return made


def over_eye(x, z, on=None):
    """Just in front of the open lids and of the mask, where eyebrows show under every hat."""
    middle = EYE_AT[1]
    deep = (EYE * 1.26) ** 2 - (z - middle.z) ** 2 - (abs(x) - middle.x) ** 2 * 0.6
    y = middle.y - math.sqrt(max(deep, 0.0009)) - 0.008
    return Vector((x, min(y, on.front(x, z).y - 0.017) if on else y, z))


def brows_of(kind, on, hair, light, name, head=None):
    thick, arch, bushy, inner, outer = BROWS[kind]
    for s, side in SIDES:
        lift = 0.02 + (0.01 if s == 1 else 0.0)  # one a little higher than the other
        start = 0.004 if kind == "one" else 0.024
        brow = [over_eye(s * x, z + lift * (0.4 if kind == "one" else 1) - 0.026, on) for x, z in ((start + 0.012, 1.474 + inner), (0.085, 1.474 + arch + (inner + outer) / 2), (0.142, 1.47 + outer))]
        hairs = [strand(brow, [0.012 * thick, 0.0155 * thick, 0.012 * thick], hair, 10, 6, 0.9)]
        for i in range(bushy):
            t = (i + 1) / (bushy + 1)
            hairs.append(tuft(on.front(s * (0.03 + 0.12 * t), 1.474 + arch * math.sin(t * math.pi) + lift, 0.022), (s * 0.8, -0.25, 0.55 - i * 0.12), 0.045 if kind == "professor" else 0.03, 0.0095 * thick, light if i % 2 else hair, (0, 0, -0.004), 5))
        part(name("Brow" + side), hairs, (s * 0.085, -0.2, 1.48), head)


def comb(objects, scalp, is_low):
    """Parts hair around the ears and the open eyes, and presses what a hat covers flat against the head."""
    ears = [(Vector((s * 0.232, 0.018, 1.37)), Vector((0.046, 0.046, 0.068))) for s in (1, -1)]
    eyes = [(EYE_AT[s], Vector((EYE, EYE, EYE)) * 1.16) for s in (1, -1)]
    for obj in objects:
        if any("Scrunchie" in m.name for m in obj.data.materials if m):
            continue
        into, back = obj.matrix_world.copy(), obj.matrix_world.inverted()
        for v in obj.data.vertices:
            at = into @ v.co
            for middle, size in ears + eyes:
                off = at - middle
                q = Vector((off.x / size.x, off.y / size.y, off.z / size.z))
                if q.length < 1.0:
                    q = q.normalized() if q.length > 0.001 else Vector((0, 1, 0))
                    at = middle + Vector((q.x * size.x, q.y * size.y, q.z * size.z))
            if is_low and at.z > UNDER_HAT - 0.035:
                skin_, _, _, _ = scalp.tree.ray_cast(CROWN + (at - CROWN).normalized() * 2, -(at - CROWN).normalized())
                if skin_:
                    lift = (at - CROWN).length - (skin_ - CROWN).length
                    t = min(1.0, (at.z - UNDER_HAT + 0.035) / 0.035)
                    most = 0.007 + 0.05 * (1 - t) ** 2
                    if lift > most:
                        at = skin_ + (at - CROWN).normalized() * most
            v.co = back @ at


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
            "heat": lambda x, y, z: min(z - (1.525 - max(0.0, y + 0.05) * 2.6), z - 1.27),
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
            high.append(lock([(30 - 6 * i, 62, 0.01), (22 - 9 * i, 42, 0.022), (8 - 11 * i, 26, 0.018), (-6 - 11 * i, 17 - (i % 2) * 2, 0.012)], [0.022, 0.034, 0.028, 0.004], light if i in (1, 4, 7) else hair, 0.5))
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
    elif kind == "heat":  # longer black hair, combed down, with bangs
        polar = lambda a, e: Vector((math.sin(math.radians(a)) * math.cos(math.radians(e)), -math.cos(math.radians(a)) * math.cos(math.radians(e)), math.sin(math.radians(e))))

        def swept(ways, wide, mat, lifts, flat=0.36, sides=9):
            """A lock over these directions: lies flat on the head, with a soft ridge in the middle and a round end."""
            points = []
            for way, lift in zip(ways, lifts):
                way = Vector(way).normalized()
                points.append(under_hair.tree.ray_cast(CROWN + way * 2, -way)[0] + way * lift)
            line = curve(points, 6)
            verts, faces, count = [], [], len(line)
            for i, at in enumerate(line):
                along = (line[min(i + 1, count - 1)] - line[max(i - 1, 0)]).normalized()
                out = at - CROWN
                out = (out - along * out.dot(along)).normalized()
                side, t = along.cross(out), i / (count - 1)
                r = wide * (0.7 + 0.3 * math.sin(min(1.0, t / 0.3) * math.pi / 2)) * math.sqrt(max(0.0, 1 - max(0.0, (t - 0.45) / 0.55) ** 2.4)) + 0.001
                for j in range(sides):
                    turn = math.tau * j / sides + math.pi / 2
                    verts.append(at + side * math.cos(turn) * r + out * math.sin(turn) * r * flat * (1.2 if j == 0 else 1.0))
                if i:
                    p, q = (i - 1) * sides, i * sides
                    faces += [(p + j, p + (j + 1) % sides, q + (j + 1) % sides, q + j) for j in range(sides)]
            verts += [line[0], line[-1]]
            for j in range(sides):
                faces += [(len(verts) - 2, (j + 1) % sides, j), (len(verts) - 1, (count - 1) * sides + j, (count - 1) * sides + (j + 1) % sides)]
            return shape(verts, faces, mat)

        for i in range(11):  # down to the collar, tucked in at the end
            a = 96 + 168 * i / 10
            low.append(swept([polar(a, 34), polar(a, 14), polar(a, -8), polar(a, -26), polar(a + (180 - a) * 0.05, -43 - 3 * (i % 2))], 0.047, light if i % 3 == 1 else hair, (0.0, 0.012, 0.022, 0.026, 0.02), 0.42))
        for w in (1, -1):  # in front of the ears
            low.append(swept([polar(w * 86, 28), polar(w * 80, 12), polar(w * 75, -4), polar(w * 71, -18), polar(w * 68, -30)], 0.03, hair, (0.0, 0.008, 0.012, 0.012, 0.01), 0.42))
        high.append(ball(CROWN + Vector((0, 0.026, 0.036)), (0.216, 0.2, 0.184), hair, detail=28))
        front, back = Vector((-0.1, -0.5, 1.0)), Vector((-0.06, 0.62, 0.95))
        for w, count in ((1, 8), (-1, 7)):
            for i in range(count):  # from the crown down, on both sides, the front ones last so they lie on top
                u = 1 - i / (count - 1)
                root, a = front.lerp(back, u), math.radians(66 + 106 * u)
                side, up = Vector((w * math.sin(a), -math.cos(a), 0)), 0.005 * (i % 2)
                ways = [root, root.normalized() * 0.62 + side * 0.55 + Vector((0, 0, 0.12)), side + Vector((0, 0, 0.42)), side, side + Vector((0, 0, -0.42 - 0.22 * u))]
                high.append(swept(ways, 0.066 if 0 < i < count - 1 else 0.056, light if i % 3 == 1 else hair, (0.02, 0.034 + up, 0.037 + up, 0.034 + up, 0.022 + up)))
        for i in (0, 10, 1, 9, 2, 8, 4, 6, 3, 7, 5):  # the bangs stop at the eyebrows, and get longer towards the temples
            a = -68 + 136 * i / 10
            end = 15.5 - 26 * max(0.0, (abs(a) - 32) / 36) ** 1.3 + (1.6, -1.2, 0.6)[i % 3]
            up = 0.005 * (i % 3)
            high.append(swept([polar(a * 0.7 + 12, 72), polar(a * 0.92 + 7, 54), polar(a + 3, 40), polar(a - 1, (40 + end) / 2), polar(a - 5, end)], 0.047 if abs(a) < 60 else 0.042, light if i % 3 == 1 else hair,
                              (0.022 + up, 0.044 + up, 0.052 + up, 0.05 + up, 0.04 + up)))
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
            root = spot(180, -6, 0.03)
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
    comb(low, under_hair, True)
    comb(high, under_hair, False)
    return low, high


def toy_lid(at, size, mat, eye_=EYE):
    """Half a shell around the very middle of the eye. Nothing of it ever comes nearer than 1.05 eyes, so it cannot cut into the eye."""
    size *= eye_
    dome = lathe([(eye_ * 1.07, 0.0)] + [(max(math.cos(a) * size, 0.0004), math.sin(a) * size) for a in [math.pi / 2 * i / 9 for i in range(10)]], mat, 36, at)
    bm = bmesh.new()
    bm.from_mesh(dome.data)
    bmesh.ops.delete(bm, geom=[f for f in bm.faces if len(f.verts) > 4], context="FACES_ONLY")  # the flat bottom would lie inside the eye
    bm.to_mesh(dome.data)
    bm.free()
    return dome


def toy_eye(at, white, iris, ink, shine, eye_=EYE):
    """A clean eye: a ring of ink, a wide iris, a small pupil and two bright spots."""
    pieces = [ball(at, eye_, white, detail=32)]
    for r, lift, mat, x, z in ((0.64, 1.008, ink, 0, 0), (0.585, 1.017, iris, 0, 0), (0.36, 1.027, ink, 0, 0), (0.15, 1.037, shine, 0.2, 0.22), (0.07, 1.037, shine, -0.2, -0.2)):
        spots = [Vector((x, 0, z))]
        rows = 5
        for i in range(1, rows + 1):
            spots += [Vector((x + math.cos(a) * r * i / rows, 0, z + math.sin(a) * r * i / rows)) for a in [math.tau * j / 32 for j in range(32)]]
        points = [at + Vector((q.x, -math.sqrt(1 - q.x ** 2 - q.z ** 2), q.z)) * lift * eye_ for q in spots]
        faces = [(0, 1 + j, 1 + (j + 1) % 32) for j in range(32)]
        faces += [(1 + i * 32 + j, 33 + i * 32 + j, 33 + i * 32 + (j + 1) % 32, 1 + i * 32 + (j + 1) % 32) for i in range(rows - 1) for j in range(32)]
        disc = shape(points, faces, mat)
        if disc.data.polygons[0].normal.y > 0:
            disc.data.flip_normals()
        pieces.append(disc)
    return join(pieces)


def toy_smile(on, z, x, wide, opened, up, tilt, inside, white, tongue, gold, lips):
    """A line that smiles, or a grin like a slice of melon with one clean row of teeth."""
    high = lambda q: z + up * ((q - x) / wide) ** 2 + tilt * (q - x) / wide
    round_ = lambda q, w=1.0, m=0.0: max(0.0, 1 - ((q - x - m) / (wide * w)) ** 2) ** 0.5
    low = lambda q: high(q) - opened * round_(q) - 0.0005
    pieces = []
    line = [on.front(q, high(q), 0.0012) for q in [x - wide + 2 * wide * i / 16 for i in range(17)]]
    if opened:
        pieces.append(decal(on, x - wide, x + wide, low, high, inside, 0.0015, 32, 6))
        pieces.append(decal(on, x - wide * 0.5, x + wide * 0.5, lambda q: low(q) + 0.001, lambda q: low(q) + opened * 0.36 * round_(q, 0.5), tongue, 0.003, 16, 3))
        deep = lambda q: high(q) - min(opened * round_(q) * 0.8, opened * 0.3)
        pieces.append(decal(on, x - wide * 0.86, x + wide * 0.86, deep, high, white, 0.0042, 28, 2))
        if gold:
            pieces.append(decal(on, x + wide * 0.2, x + wide * 0.46, lambda q: deep(q) - 0.001, high, gold, 0.0062, 6, 2))
        if lips:
            pieces.append(strand([on.front(q, low(q), 0.002) for q in [x + wide * math.sin(math.pi * (i / 16 - 0.5)) for i in range(17)]], [0.006, 0.009, 0.006], lips, 8, 1))
    pieces.append(strand(line, [0.0065, 0.0075, 0.0065], lips or inside, 8, 1))
    return pieces


def toy_oh(on, inside, tongue, lips):
    w, h, z = 0.038, 0.048, 1.258
    round_ = lambda q, k=1.0: h * max(0.0, 1 - (q / (w * k)) ** 2) ** 0.5
    pieces = [decal(on, -w, w, lambda q: z - round_(q), lambda q: z + round_(q), inside, 0.0015, 18, 6),
              decal(on, -w * 0.7, w * 0.7, lambda q: z - round_(q) + 0.001, lambda q: z - h * 0.71 + 0.4 * round_(q, 0.7), tongue, 0.003, 12, 3)]
    if lips:
        pieces.append(strand([on.front(math.sin(a) * w, z + math.cos(a) * h, 0.002) for a in [math.tau * i / 24 for i in range(25)]], [0.007] * 2, lips, 8, 1))
    return pieces


def make_head(who, body=None):
    """Builds the parts of one head around material names the game recolors. Returns the Head part."""
    skin, fold = material("Skin", (0.95, 0.72, 0.57), 0.5), material("Fold", (0.8, 0.5, 0.4), 0.6)
    hair, light = material("Hair", (0.55, 0.27, 0.12), 0.75), material("HairLight", (0.72, 0.38, 0.17), 0.7)
    white, inside = material("White", (0.96, 0.95, 0.92), 0.35), material("MouthDark", (0.07, 0.02, 0.12), 0.5) if who == "heat" else material("Mouth", (0.3, 0.06, 0.07), 0.5)
    red, gold = material("TongueViolet", (0.42, 0.16, 0.8), 0.45) if who == "heat" else material("Tongue", (0.86, 0.3, 0.32), 0.45), material("Gold", (1.0, 0.74, 0.22), 0.28, 0.75)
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
    beard = {"muscle": 1.6}.get(who, 0.0)

    def complexion(x, y, z):
        """Two soft round spots of blush, and a shadow where a beard would grow."""
        blush = 0.0 if y > 0.02 else math.exp(-(((abs(x) - 0.15) / 0.045) ** 2 + ((z - 1.3) / 0.034) ** 2) ** 1.5) * 0.7 * ruddy
        stubble = min(1.0, max(0.0, (1.285 - z - 0.2 * abs(x)) * 30)) * (y < 0.03) * beard
        return (1 - 0.1 * stubble, 1 - 0.26 * blush - 0.1 * stubble, 1 - 0.24 * blush - 0.07 * stubble)

    tint(face, complexion)
    bald = skull(who, None, 4500, False, False)
    low, high = hair_of(who, bald, hair, light)
    head = [face]
    if who == "muscle":
        ear = on.out((0, 0, 1.36), (1, 0.1, 0), 0.0)
        head.append(ring(ear + Vector((0.004, 0, -0.024)), 0.019, 0.0055, gold, (90, 0, 65)))
    if who == "acrobat":
        for s in (1, -1):
            head.append(ring(on.out((0, 0, 1.345), (s, 0.1, 0), 0.0) + Vector((s * 0.004, -0.004, -0.044)), 0.036, 0.006, gold, (90, 0, 78)))
    if who == "granny":
        for s in (1, -1):
            head.append(ball(on.out((0, 0, 1.335), (s, 0.1, 0), 0.0) + Vector((s * 0.004, -0.008, -0.01)), 0.02, pearl, detail=14))
    freckle = material("Freckle", (0.72, 0.4, 0.27), 0.7)
    plaster, pad = material("Plaster", (0.93, 0.78, 0.6), 0.8), material("PlasterPad", (0.98, 0.92, 0.82), 0.85)

    def bandage(x, z, tilt, long=0.036, wide=0.0125):
        """A sticking plaster, for a bump of last night."""
        c, d = math.cos(math.radians(tilt)), math.sin(math.radians(tilt))
        u = lambda px, pz: ((px - x) * c + (pz - z) * d, -(px - x) * d + (pz - z) * c)
        over = lambda a, b: (lambda px, py, pz: min(wide - abs(u(px, pz)[1]), a - max(0.0, abs(u(px, pz)[0]) - 0.0) - 6 * max(0.0, abs(u(px, pz)[1]) - b) ** 2 / wide) if py < 0 else -1)
        return [patch(face, plaster, over(long, wide * 0.4), 0.001, 0.0035, 3), patch(face, pad, over(wide * 0.95, wide), 0.0035, 0.002, 3)]

    if who == "rookie":
        for s in (1, -1):
            for x, z, r in ((0.112, 1.318, 0.0058), (0.136, 1.326, 0.005), (0.127, 1.304, 0.0052), (0.153, 1.309, 0.0045)):
                head.append(ball(on.front(s * x, z, 0.0004), (r, 0.0022, r), freckle, (0, 0, s * 38), 10))
        head += bandage(-0.142, 1.262, -32)
    if who == "cat":
        head.append(ball(on.front(0.082, 1.262, 0.001), 0.0055, ink, detail=10))
    if who == "muscle":
        head += bandage(0.012, 1.306 + 0.112, 12, 0.044, 0.014)
    name = lambda part_: part_ if who == "rookie" else part_ + "_" + who
    head = part(name("Head"), head, (0, 0, 1.13), body)

    lips = lipstick or fold
    line_ = material("LidLine", (0.2, 0.1, 0.08), 0.6)
    # height, middle, width, how far open, how far the corners go up, and how much one corner goes up more
    smile = {"rookie": (1.292, 0.012, 0.092, 0.062, 0.022, 0.01), "cat": (1.272, 0.008, 0.056, 0.0, 0.02, 0.008), "muscle": (1.272, 0.0, 0.082, 0.034, 0.008, 0.0), "professor": (1.272, 0.0, 0.052, 0.032, 0.012, -0.004),
             "acrobat": (1.275, 0.0, 0.088, 0.062, 0.022, 0.0), "granny": (1.268, 0.0, 0.06, 0.0, 0.022, 0.0), "baker": (1.288, 0.0, 0.074, 0.046, 0.022, 0.0), "dot": (1.276, 0.006, 0.036, 0.0, 0.012, 0.006), "heat": (1.266, 0.014, 0.06, 0.024, 0.012, 0.014)}[who]
    at = (0.0, -0.2, 1.262)
    part(name("MouthSmile"), toy_smile(on, *smile, inside, white, red, gold if who == "muscle" else None, lipstick), at, head)
    part(name("MouthOh"), toy_oh(on, inside, red, lipstick), at, head)
    wave = [on.front(0.06 * u, 1.262 - 0.012 * u * u + 0.006 * math.sin(u * 8.5), 0.001) for u in [i / 10 - 1 for i in range(21)]]
    part(name("MouthWorry"), [strand(wave, [0.0065] * 3, lipstick or inside, 8, 2)], at, head)

    for s, side in SIDES:
        at = EYE_AT[s]
        if who == "rookie":
            part("Eye" + side, [toy_eye(at, eyes, iris, ink, shine)], at, head)
        dome = [toy_lid(at, 1.135, shadow)]
        if shadow != skin:  # lashes
            for i in range(5 if who != "granny" else 3):
                a = s * math.radians((26, 44, 60, 74, 87)[i])
                out = Vector((math.sin(a), -math.cos(a), 0))
                foot = at + out * EYE * 1.08
                long = (0.012 + 0.0055 * i) * (1 if who != "granny" else 0.8)
                dome.append(strand([foot, foot + out * long * 0.7 + Vector((s * 0.002, 0, -0.002)), foot + out * long + Vector((s * 0.006, 0, 0.012))], [0.0042, 0.0034, 0.0008], ink, 6, 3))
        # the edge of the lid, drawn with a brush
        edge = [at + Vector((math.sin(a), -math.cos(a), 0)) * EYE * 1.147 for a in [math.radians(-98 + 196 * i / 18) for i in range(19)]]
        dome.append(strand(edge, [0.0025, 0.0056, 0.0062, 0.0056, 0.0025], ink if shadow != skin else line_, 7, 1))
        dome = join(dome)
        dome.data.transform(Matrix.Translation(at) @ Euler((LIDS[who][0], s * LIDS[who][1], 0)).to_matrix().to_4x4() @ Matrix.Translation(-at))
        part(name("Lid" + side), [dome], at, head)
        under = toy_lid(at, 1.1, skin)
        under.data.transform(Matrix.Translation(at) @ Euler((math.pi + 0.98, 0, 0)).to_matrix().to_4x4() @ Matrix.Translation(-at))
        part(name("Under" + side), [under], at, head)
    brows_of(who, on, hair, light, name, head)
    part(name("Nose"), [nose_of(who)], (0, -0.2, 1.36), head)
    part(name("Hair"), low, (0, 0, 1.13), head)
    part(name("Hat_none"), high, (0, 0, 1.13), head)
    make_mask(name("Face_mask"), face_bare, head)
    bpy.data.objects.remove(bald)
    return head, on


def make_mask(name, face, head):
    """The oldest burglar mask there is: one soft black band with two round holes."""
    cloth_ = material("Dark", (0.07, 0.07, 0.1), 0.75)
    holes = lambda x, y, z: min(math.hypot(x - s * EYE_AT[1].x, z - EYE_AT[1].z) for s in (-1, 1)) - EYE * 0.88 if y < 0 else 1
    front = lambda y: (lambda t: t * t * (3 - 2 * t))(min(1.0, max(0.0, (-0.08 - y) / 0.09)))
    high = lambda x, y: 1.428 + (0.064 - 0.02 * math.exp(-(x / 0.04) ** 2)) * front(y)
    low = lambda x, y: 1.38 - (0.08 - 0.036 * math.exp(-(x / 0.045) ** 2)) * front(y)
    mask = patch(face, cloth_, lambda x, y, z: min(high(x, y) - z, z - low(x, y), holes(x, y, z), -0.092 - y), 0.003, 0.011, 2)
    strap_ = patch(face, cloth_, lambda x, y, z: min(1.43 - z, z - 1.392, y + 0.1), 0.001, 0.005, 1)  # thin, so it stays under the hair
    knot = Vector((0, 0.25, 1.412))
    mask = part(name, [mask, strap_, ball(knot, (0.036, 0.024, 0.032), cloth_)], (0, 0, 1.13), head)
    if name == "Face_mask":
        part("MaskTails", [strand([knot, knot + Vector((s * 0.04, 0.035, -0.03)), knot + Vector((s * 0.058, 0.045, -0.09)), knot + Vector((s * 0.09, 0.06, -0.15 + s * 0.012))], [0.016, 0.026, 0.032, 0.028], cloth_, 10, 5, 0.3) for s in (-1, 1)], knot, mask)
    bpy.data.objects.remove(face)


def soften_sockets(name="Head"):
    """Takes most of the shade out of the eye sockets, or everybody looks tired."""
    head = bpy.data.objects[name]
    for v, c in zip(head.data.vertices, head.data.color_attributes["Col"].data):
        at = BIG.inverted() @ head.matrix_world @ v.co
        near = min((at - EYE_AT[s]).length for s in (1, -1)) / EYE
        k = 0.75 * min(1.0, max(0.0, (1.75 - near) / 0.5))
        c.color = tuple(q + (1 - q) * k for q in c.color[:3]) + (1.0,)


def shrink(objects):
    """Heads, hats and faces are modeled around their own neck: this puts them on the body, big."""
    bpy.context.view_layer.update()
    was = {obj: obj.matrix_world.copy() for obj in objects}
    for obj in objects:  # what they turn around has to come along, or a lid would open where it should shut
        place = Matrix.Translation(BIG @ was[obj].translation)
        obj.data.transform(place.inverted() @ BIG @ was[obj])
        obj.matrix_world = place
        bpy.context.view_layer.update()
