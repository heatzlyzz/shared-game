"""A goose with opinions. The name of the output file picks which one:

goose         moving parts for shared/goose_model.gd: Body, NeckA, NeckB, Head (with Eye, Lid and Brow on both sides, Beak
              and Mask), Tail, WingL/R, LegL/R, ShinL/R, FootL/R and Collar
goose_awake   the same one in one piece, for statues and skaters
goose_asleep  sits on her feet with a sleep mask on that keeps glaring

They face -Y and stand on z = 0. Everything white starts with "Feather", so she can be made of gold.
"""
import os
import random
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from clay import *
from people import *
from mathutils import Matrix

OUT, PICTURE = sys.argv[sys.argv.index("--") + 1:][:2]
NAME = os.path.splitext(os.path.basename(OUT))[0]
ASLEEP = NAME == "goose_asleep"
reset()
white = material("Feather", (0.95, 0.94, 0.9), 0.85)
shade = material("FeatherShade", (0.84, 0.84, 0.83), 0.85)
tip = material("FeatherTip", (0.52, 0.52, 0.57), 0.85)
bill = material("Bill", (0.98, 0.55, 0.14), 0.4)
rim = material("BillRim", (0.8, 0.36, 0.1), 0.5)
inside = material("Mouth", (0.34, 0.06, 0.08), 0.5)
tongue = material("Tongue", (0.92, 0.4, 0.45), 0.4)
teeth = material("Teeth", (0.98, 0.96, 0.88), 0.3)
eyes = material("EyeWhite", (1, 1, 1), 0.12)
iris = material("Iris", (0.32, 0.62, 0.8), 0.15)
ink = material("Ink", (0.03, 0.025, 0.035), 0.3)
shine = material("Shine", (1, 1, 1), 0.2, emission=0.8)
lids = material("LidOrange", (0.93, 0.62, 0.3), 0.6)
mask = material("Mask", (0.08, 0.08, 0.11), 0.85)
leather = material("Leather", (0.6, 0.1, 0.12), 0.6)
steel = material("Spikes", (0.85, 0.86, 0.9), 0.25, 0.8)
gold = material("Tag", (0.98, 0.76, 0.25), 0.28, 0.8)
silk = material("Silk", (0.4, 0.24, 0.56), 0.55)
lace = material("Lace", (0.86, 0.72, 0.92), 0.8)
SIDES = ((1, "L"), (-1, "R"))
V = lambda *p: Vector(p)
rng = random.Random(12)


def feather(root, end, out, wide, mat, thick=0.006, bend=0.0, rows=7):
    """A flat, rounded feather from root to end. "out" is the way its good side looks."""
    root, end, out = Vector(root), Vector(end), Vector(out).normalized()
    along = end - root
    side = along.cross(out).normalized()
    verts, faces = [], []
    for i in range(rows + 1):
        t = i / rows
        w = wide * (0.45 + 0.55 * math.sin(min(1.0, t * 1.5) * math.pi / 2)) * max(0.0, 1 - max(0.0, (t - 0.62) / 0.38) ** 2.2) ** 0.5 + 0.0006
        middle = root + along * t + out * bend * 4 * t * (1 - t)
        for u, lift in ((-1, 0), (-0.5, 0.75), (0, 1.25), (0.5, 0.75), (1, 0), (0, -0.4)):
            verts.append(middle + side * w * u + out * thick * lift)
    for i in range(rows):
        for j in range(6):
            a, b = i * 6 + j, i * 6 + (j + 1) % 6
            faces.append((a, b, b + 6, a + 6))
    return shape(verts, faces + [tuple(range(6)), tuple(range(rows * 6, rows * 6 + 6))], mat)


def body_shape(low):
    """A pear with a proud chest. "low" lets it down onto the floor."""
    s = Sculpt((-0.34, -0.42, 0.0), (0.34, 0.56, 0.86), 0.0075)
    s.add(s.ellipse((0, 0.05, 0.4 - low), (0.205, 0.29, 0.185)))
    s.add(s.ellipse((0, -0.13, 0.45 - low), (0.172, 0.165, 0.18)), 0.07)
    s.add(s.ellipse((0, 0.12, 0.33 - low), (0.17, 0.2, 0.14)), 0.05)
    s.add(s.line([(0, 0.26, 0.45 - low), (0, 0.41, 0.52 - low)], [0.105, 0.05]), 0.08)
    s.add(s.line([(0, -0.14, 0.53 - low), (0, -0.2, 0.64 - low)], [0.115, 0.07]), 0.08)
    if low:
        s.add(s.ellipse((0, 0.03, 0.09), (0.265, 0.33, 0.1)), 0.09)
        s.field = np.maximum(s.field, 0.004 - s.at[2])
    else:
        s.add(s.ellipse((0.095, 0.06, 0.31), (0.082, 0.1, 0.085), True), 0.04)
    s.cut(s.line([(0, -0.32, 0.4 - low), (0, -0.22, 0.24 - low)], [0.004, 0.012]), 0.05)
    return s.mesh(white, 3600)


def plumage(on, low):
    """Rows of feathers over the back and chest, and a shaggy bottom."""
    made = []
    for row in range(5):  # the back
        y = -0.02 + 0.075 * row
        for i in range(5 - row % 2):
            x = (i - (4 - row % 2) / 2) * 0.062
            at = on.out((0, y, 0.4 - low), (x * 3.4, 0, 1), -0.002)
            to = on.out((0, y + 0.1, 0.4 - low), (x * 3.4, 0, 1), 0.012)
            made.append(feather(at, to, (x * 3, 0, 1), 0.038, shade if (row + i) % 3 == 0 else white))
    for row in range(4):  # the chest
        z = 0.58 - 0.062 * row - low
        for i in range(5 + row % 2):
            a = (i - (4 + row % 2) / 2) * 0.34
            way = V(math.sin(a), -math.cos(a), 0)
            made.append(feather(on.out((0, -0.1, z), way, -0.002), on.out((0, -0.1, z - 0.08), way, 0.013), way, 0.034, shade if (row * 2 + i) % 5 == 0 else white, 0.005))
    for s in (1, -1):  # fluffy thighs and belly
        for i in range(8):
            a = math.radians(18 + 42 * i) if not low else math.radians(20 + 20 * i)
            way = V(math.sin(a) * s, -math.cos(a), -0.25)
            c = V(s * 0.09, 0.06, 0.31) if not low else V(0, 0.04, 0.09)
            at = on.out(c, way, -0.004)
            made.append(tuft(at, way * 0.35 + V(0, 0.15, -1) if not low else way + V(0, 0.2, 0.1), 0.05, 0.02, shade if i % 3 == 1 else white, sides=6))
    return made


def tail(low):
    made = []
    root = V(0, 0.4, 0.51 - low)
    for i, a in enumerate((-46, -24, 0, 24, 46, -34, -12, 12, 34)):
        upper = i > 4
        w = math.radians(a)
        long = (0.2 if not upper else 0.15) - abs(a) * 0.0007
        way = V(math.sin(w) * 0.75, math.cos(w) * 0.8, 0.62 + (0.12 if upper else 0) - abs(a) * 0.003)
        made.append(feather(root + V(math.sin(w) * 0.03, -0.02, 0.012 * upper), root + way * long, (0, -0.65, 0.75), 0.044 if not upper else 0.036, tip if i in (0, 4) else (shade if upper else white), 0.007, -0.012))
    return made


def wing(s, low):
    """Folded along the body: a shoulder and three rows of feathers, the longest ones crossing over the tail."""
    drop = V(0, 0, -low)
    f = Sculpt((0.08, -0.2, 0.28), (0.33, 0.3, 0.68), 0.0065)
    f.add(f.ellipse((0.196, -0.04, 0.475), (0.046, 0.125, 0.105), turn=(-12, 0, -4)))
    f.add(f.ellipse((0.2, 0.08, 0.46), (0.032, 0.16, 0.085), turn=(-14, 0, 3)), 0.05)
    pieces = [f.mesh(white, 700)]
    out = V(1, 0.05, 0.3)
    for i in range(6):  # flight feathers
        t = i / 5
        pieces.append(feather((0.185 + 0.006 * t, 0.0 + 0.02 * i, 0.55 - 0.032 * i), (0.165 + 0.012 * t, 0.42 - 0.052 * i, 0.555 - 0.058 * i), out, 0.036, tip if i < 3 else shade, 0.006, 0.016))
    for i in range(6):
        t = i / 5
        pieces.append(feather((0.205 + 0.008 * math.sin(t * 3), -0.03 + 0.008 * i, 0.555 - 0.03 * i), (0.212 + 0.018 * math.sin(t * 3), 0.215 - 0.02 * i, 0.55 - 0.046 * i), out, 0.031, shade if i % 2 else white, 0.006, 0.01))
    for i in range(5):
        t = i / 4
        pieces.append(feather((0.215 + 0.018 * math.sin(t * 3), -0.09 + 0.006 * i, 0.54 - 0.032 * i), (0.228 + 0.02 * math.sin(t * 3), 0.075 - 0.012 * i, 0.535 - 0.038 * i), out, 0.028, white if i % 2 else shade, 0.006, 0.008))
    obj = join(pieces)
    obj.data.transform(Matrix.Translation(drop) @ Matrix.Scale(s, 4, (1, 0, 0)))
    if s < 0:
        obj.data.flip_normals()
    return obj


def neck_shape(line, radii):
    """The deep, slanting furrows of a goose's neck."""
    low = [min(p[i] for p in line) - 0.12 for i in range(3)]
    high = [max(p[i] for p in line) + 0.12 for i in range(3)]
    n = Sculpt(low, high, 0.0052)
    smooth = curve(line, 6)
    n.add(n.line(smooth, [radii[0] + (radii[1] - radii[0]) * i / (len(smooth) - 1) for i in range(len(smooth))]))
    turn = np.arctan2(n.at[0] - line[0][0], line[0][1] - n.at[1])
    n.field += 0.0058 * np.sin(turn * 9 + (n.at[2] - line[0][2]) * 26 * np.sign(n.at[0]))
    return n.mesh(white, 2200)


# the head is modeled around C, and turned as one afterward
C = V(0, -0.2, 1.0)


def head_shape():
    h = Sculpt((-0.2, -0.42, 0.82), (0.2, 0.0, 1.2), 0.005)
    h.add(h.ellipse(C + V(0, 0.01, 0.012), (0.104, 0.122, 0.1)))
    h.add(h.ellipse(C + V(0.052, -0.045, -0.038), (0.058, 0.066, 0.05), True), 0.04)
    h.add(h.ellipse(C + V(0, -0.075, -0.005), (0.062, 0.05, 0.052)), 0.03)
    h.add(h.line([C + V(0.03, -0.095, 0.082), C + V(0.095, -0.062, 0.076)], [0.018, 0.016], True), 0.03)  # brow ridge
    h.cut(h.ellipse(C + V(0.066, -0.135, 0.032), (0.045, 0.04, 0.045), True), 0.025)
    h.add(h.line([C + V(0, 0.015, -0.02), C + V(0, 0.018, -0.1)], [0.06, 0.052]), 0.03)
    return h.mesh(white, 2600)


def bill_shape():
    b = Sculpt((-0.09, -0.52, 0.88), (0.09, -0.24, 1.08), 0.0036)
    b.add(b.ellipse(C + V(0, -0.115, 0.0), (0.052, 0.05, 0.043)))
    b.add(b.line([C + V(0, -0.13, 0.002), C + V(0, -0.2, -0.014), C + V(0, -0.262, -0.028)], [0.048, 0.043, 0.04], flat=(1.12, 1, 0.62)), 0.02)
    b.add(b.ellipse(C + V(0, -0.128, 0.034), (0.03, 0.032, 0.024)), 0.02)  # the knob
    b.add(b.ellipse(C + V(0, -0.297, -0.03), (0.022, 0.014, 0.014)), 0.012)  # the hook
    b.cut(b.line([C + V(0.019, -0.175, 0.024), C + V(0.021, -0.2, 0.017)], [0.0065, 0.005], True), 0.006)
    b.field = np.maximum(b.field, (C.z - 0.034) - b.at[2] + 0.02 * np.clip(np.abs(b.at[0]) / 0.05, 0, 1) ** 2)
    return b.mesh(bill, 1500)


def lower_bill():
    b = Sculpt((-0.09, -0.5, 0.9), (0.09, -0.24, 1.02), 0.0036)
    b.add(b.line([C + V(0, -0.1, -0.034), C + V(0, -0.2, -0.042), C + V(0, -0.262, -0.044)], [0.044, 0.038, 0.032], flat=(1.05, 1, 0.55)))
    b.field = np.maximum(b.field, b.at[2] - (C.z - 0.037) - 0.018 * np.clip(np.abs(b.at[0]) / 0.05, 0, 1) ** 2)
    pieces = [b.mesh(bill, 700)]
    pieces.append(ball(C + V(0, -0.19, -0.035), (0.034, 0.082, 0.004), inside, detail=14))
    pieces.append(strand([C + V(0, -0.12, -0.034), C + V(0, -0.19, -0.026), C + V(0, -0.246, -0.03)], [0.018, 0.021, 0.013], tongue, 8, 4, 0.45))
    for s in (1, -1):  # yes, geese have these
        pieces += [ball(C + V(s * (0.0385 - 0.0009 * i), -0.125 - 0.02 * i, -0.027 - 0.001 * i), (0.0036, 0.006, 0.0075), teeth, detail=6) for i in range(7)]
    return pieces


def brow(s, mat=ink):
    """Three thick feathers in a frown, one eyebrow higher than the other."""
    lift = 0.01 if s > 0 else 0.0
    root = C + V(s * 0.016, -0.13, 0.068 + lift)
    made = [strand([root, root + V(s * 0.045, 0.006, 0.02), root + V(s * 0.098, 0.05, 0.026)], [0.0135, 0.0165, 0.004], mat, 8, 5, 0.8)]
    made += [tuft(root + V(s * (0.03 + 0.026 * i), 0.002 + 0.009 * i, 0.016 + 0.008 * i), (s * 0.75, 0.1, 0.75 - 0.1 * i), 0.042, 0.0115, mat, sides=6) for i in range(3)]
    return made


def crest():
    """Slept on it wrong."""
    spot = C + V(0, 0.03, 0.105)
    return [strand([spot + V(x * 0.3, y, -0.012), spot + V(x * 0.6, y + 0.012, 0.03), spot + V(x, y + 0.05, 0.05 + z)], [0.014, 0.0125, 0.002], m, 7, 4, 0.6)
            for x, y, z, m in ((-0.04, 0.0, 0.0, white), (0.0, -0.01, 0.03, white), (0.045, 0.0, 0.005, shade), (0.02, 0.03, -0.01, white), (-0.02, 0.035, -0.015, shade))]


def leg(s, name):
    """A straight leg for the game to bend: hip at 0.325, heel at 0.18."""
    x = s * 0.085
    if name == "Leg":
        return [lathe([(0.02, 0.16), (0.03, 0.18), (0.029, 0.23), (0.034, 0.29), (0.03, 0.335)], bill, 14, (x, 0.06, 0)), ball((x, 0.06, 0.28), (0.052, 0.058, 0.055), white, detail=14)] + [tuft((x + math.sin(a) * 0.032, 0.06 + math.cos(a) * 0.036, 0.275), (math.sin(a) * 0.4, math.cos(a) * 0.4, -1), 0.055, 0.018, shade if i % 3 == 0 else white, sides=6) for i, a in enumerate([math.tau * k / 9 for k in range(9)])]
    rings = [lathe([(0.0195, z - 0.007), (0.0228, z), (0.0195, z + 0.007)], bill, 12, (x, 0.06, 0)) for z in (0.07, 0.092, 0.114, 0.136)]
    return [lathe([(0.021, 0.03), (0.0195, 0.06), (0.019, 0.12), (0.022, 0.175)], bill, 14, (x, 0.06, 0)), ball((x, 0.06, 0.18), (0.029, 0.031, 0.029), bill, detail=12)] + rings


def foot(s, at):
    """A big flat flipper with three toes, turned in a little."""
    at = Vector(at)
    toes = [(-34, 0.135), (0, 0.17), (34, 0.135)]
    ends = [at + V(math.sin(math.radians(a - 7 * s)) * r, -math.cos(math.radians(a - 7 * s)) * r, 0.0) for a, r in toes]
    edge = []
    for a, b in zip(ends, ends[1:]):
        edge += [a.lerp(b, i / 5) + (at - a.lerp(b, i / 5)) * 0.17 * math.sin(math.pi * i / 5) for i in range(6)]
    top = [at + V(0, 0.018, 0.022)] + [p + V(0, 0, 0.012) for p in edge]
    n = len(top)
    web = shape(top + [V(p.x, p.y, 0.002) for p in top], [(0, i, i + 1) for i in range(1, n - 1)] + [(n, n + i + 1, n + i) for i in range(1, n - 1)] + [(i, n + i, n + (i + 1) % n, (i + 1) % n) for i in range(n)], rim, False)
    made = [web, ball(at + V(0, 0, 0.026), (0.03, 0.034, 0.024), bill, detail=12), strand([at + V(0, 0.01, 0.02), at + V(0, 0.045, 0.01)], [0.014, 0.006], bill, 7, 2)]
    for e in ends:
        middle = at.lerp(e, 0.55)
        made += [strand([at + V(0, -0.005, 0.028), middle + V(0, 0, 0.02), e + V(0, 0, 0.013)], [0.018, 0.013, 0.0135], bill, 8, 4), tuft(e + V(0, 0, 0.012), (e - at).normalized() + V(0, 0, -0.25), 0.024, 0.0075, ink, sides=6)]
    return made


def eye_pieces(s):
    at = C + V(s * 0.058, -0.088, 0.034)
    size = 0.047
    dome = lid(at, size * 1.08, lids, rim)
    dome.data.transform(Matrix.Translation(at) @ Euler((-0.42, s * 0.3, 0)).to_matrix().to_4x4() @ Matrix.Translation(-at))
    under = lid(at, size * 1.06, lids)
    under.data.transform(Matrix.Translation(at) @ Euler((math.pi + 0.5, 0, 0)).to_matrix().to_4x4() @ Matrix.Translation(-at))
    return at, eye(at, size, eyes, iris, ink, shine, (s * 10, 0)), dome, under


if not ASLEEP:
    torso = body_shape(0.0)
    body = part("Body", [torso] + plumage(Surface(torso), 0.0), (0, 0.06, 0.4))
    part("Tail", tail(0.0), (0, 0.38, 0.5), body)
    for s, side in SIDES:
        part("Wing" + side, [wing(s, 0.0)], (s * 0.17, -0.1, 0.53), body)
        part("Leg" + side, leg(s, "Leg"), (s * 0.085, 0.06, 0.325))
        part("Shin" + side, leg(s, "Shin"), (s * 0.085, 0.06, 0.18))
        part("Foot" + side, foot(s, (s * 0.085, 0.06, 0.0)), (s * 0.085, 0.06, 0.04))
    line = [V(0, -0.17, 0.53), V(0, -0.205, 0.68), V(0, -0.2, 0.84), V(0, -0.182, 0.95)]
    part("NeckA", [neck_shape(line, (0.082, 0.063))], line[0])
    skull = head_shape()
    on = Surface(skull)
    # the mask covers a band around the eyes, with a knot behind
    band_ = lambda x, y, z: 0.043 - abs(z - C.z - 0.034 - 0.1 * max(0.0, y + 0.2))
    cover = patch(skull, mask, band_, 0.002, 0.004)
    knot = on.out(C + V(0, 0, 0.06), (0, 1, 0), 0.006)
    ties = [ball(knot, 0.018, mask, detail=12)] + [strand([knot, knot + V(s * 0.03, 0.03, -0.02), knot + V(s * 0.05, 0.075, -0.05 - 0.02 * s)], [0.009, 0.017, 0.012], mask, 8, 4, 0.35) for s in (1, -1)]
    head = part("Head", [skull, bill_shape()] + crest(), (0, -0.185, 0.93))
    part("Mask", [cover] + ties, (0, -0.185, 0.93), head)
    part("Beak", lower_bill(), C + V(0, -0.09, -0.032), head)
    for s, side in SIDES:
        at, globe, dome, under = eye_pieces(s)
        part("Eye" + side, [globe], at, head)
        part("Lid" + side, [dome], at, head)
        part("Under" + side, [under], at, head)
        part("Brow" + side, brow(s), C + V(s * 0.06, -0.125, 0.085), head)
    around = [ring((0, -0.2, 0.655), 0.073, 0.016, leather, (12, 0, 0), (1, 1, 1.2))]
    for i in range(9):
        a = math.tau * (i + 0.5) / 9
        way = V(math.sin(a), -math.cos(a), 0)
        around.append(lathe([(0.0135, 0.0), (0.012, 0.004), (0.0005, 0.034)], steel, 10))
        around[-1].data.transform(Matrix.Translation(V(0, -0.2, 0.655 + 0.02 * way.y) + way * 0.085) @ V(0, 0, 1).rotation_difference(way).to_matrix().to_4x4())
    at = V(0, -0.297, 0.606)  # the bone of a dog she met
    around += [ball(at + V(x, 0, z), 0.0135, gold, detail=10) for x in (-0.022, 0.022) for z in (-0.009, 0.009)] + [strand([at + V(-0.02, 0, 0), at + V(0.02, 0, 0)], [0.01, 0.01], gold, 8, 1)]
    part("Collar", around, (0, -0.193, 0.655))
    settle({"Body": 6200, "Tail": 900, "WingL": 2300, "WingR": 2300, "NeckA": 2000, "Head": 3600, "Beak": 900, "Mask": 900, "EyeL": 700, "EyeR": 700, "LidL": 300, "LidR": 300, "BrowL": 300, "BrowR": 300,
            "LegL": 500, "LegR": 500, "ShinL": 450, "ShinR": 450, "FootL": 520, "FootR": 520, "Collar": 1000})
    if NAME != "goose":
        for name in ("Mask", "Collar"):
            bpy.data.objects.remove(bpy.data.objects[name])
        for s, side in SIDES:  # a proper frown
            bpy.data.objects["Brow" + side].rotation_euler.y = s * 0.5
            bpy.data.objects["Brow" + side].location.z -= 0.012
            bpy.data.objects["Lid" + side].rotation_euler.x = 0.3
    shade_corners(0.5, 0.05, skip=("Lid", "Mask"))
    if NAME == "goose":
        split("NeckA", "NeckB", (0, -0.207, 0.735), (0, 0, 1), 0.0565, white)
    else:
        slim(join([o for o in bpy.data.objects if o.type == "MESH"], "Goose"), 12000)
        pivot(bpy.data.objects["Goose"], (0, 0, 0))
else:
    LOW = 0.2
    torso = body_shape(LOW)
    on = Surface(torso)
    pieces = [torso] + plumage(on, LOW) + tail(LOW) + [wing(s, LOW) for s in (1, -1)]
    # the neck folds up like a hose, and the head rests on the chest
    line = [V(0, -0.15, 0.36), V(0, -0.2, 0.5), V(0, -0.24, 0.6), V(0, -0.3, 0.56)]
    pieces.append(neck_shape(line, (0.09, 0.07)))
    parts_ = [head_shape(), bill_shape()] + lower_bill() + crest()
    on = Surface(parts_[0])
    pad = Sculpt((-0.17, -0.4, 0.93), (0.17, -0.1, 1.14), 0.0045)
    for grow, mat in ((0.0, silk), (0.011, lace)):
        pad.field[:] = 9.0
        pad.add(pad.ellipse(C + V(0.056, -0.098, 0.034), (0.064 + grow, 0.05 - grow * 1.6, 0.055 + grow), True, (0, 0, 24)))
        pad.add(pad.line([C + V(0, -0.115, 0.05), C + V(0.05, -0.1, 0.04)], [0.03, 0.03], True, (1, 1, 1)), 0.02)
        if grow == 0.0:
            cover = [pad.mesh(silk, 1300)]
        else:  # a frill all round, seen from behind the pad
            pad.field += 0.0035 * np.sin(np.arctan2(pad.at[2] - C.z - 0.034, np.abs(pad.at[0]) - 0.056) * 16)
            cover.append(pad.mesh(lace, 1600))
    cover.append(patch(parts_[0], silk, lambda x, y, z: min(0.013 - abs(z - C.z - 0.04), y + 0.24), 0.004, 0.006))
    face = Surface(cover[0])
    for s in (1, -1):  # painted eyes: she sees you
        for r, x, z, mat, lift in ((0.036, 0.052, 0.03, eyes, 0.003), (0.021, 0.043, 0.026, ink, 0.0055), (0.0065, 0.049, 0.033, eyes, 0.0075)):
            tall = lambda q: max(0.0, r * r - (q - s * x) ** 2) ** 0.5
            glare = lambda q: 0.012 + 0.42 * (abs(q) - 0.03) + 0.03 - z  # cut off by the brow
            cover.append(decal(face, s * x - r, s * x + r, lambda q: C.z + z - tall(q), lambda q: C.z + z + max(-tall(q), min(tall(q), glare(q))), mat, lift, 14, 4))
        cover.append(strand([face.front(s * x, C.z + z, 0.007) for x, z in ((0.012, 0.03), (0.05, 0.05), (0.092, 0.066))], [0.008, 0.0105, 0.005], ink, 7, 4, 0.6))
    snooze = join(parts_ + cover)
    snooze.data.transform(Matrix.Translation(V(0, -0.345, 0.56)) @ Euler((math.radians(16), math.radians(9), math.radians(-6))).to_matrix().to_4x4() @ Matrix.Translation(-C))
    pieces.append(snooze)
    for s in (1, -1):
        pieces += foot(s * 1.0, (s * 0.13, -0.2, 0.0))
    body = part("Goose", pieces)
    settle({"Goose": 13000})
    shade_corners(0.5, 0.05)
    bubble = ball((0, 0, 0), 0.055, material("Bubble", (0.75, 0.92, 1.0), 0.05), detail=20)
    glint = ball((0.02, -0.043, 0.024), (0.009, 0.006, 0.012), shine, detail=8)
    bubble = join([bubble, glint], "Bubble")
    bubble.location = snout = V(0.05, -0.6, 0.6)
count()
export(OUT)
preview(PICTURE, (0, -0.02, 0.58), 3.0, 32, 0.3)
shots(PICTURE, [("face", (0, -0.25, 0.98 if not ASLEEP else 0.55), 1.3, 12, 0.02), ("rear", (0, 0, 0.55), 3.0, 215, 0.45), ("side", (0, 0, 0.55), 3.0, 90, 0.05)])
