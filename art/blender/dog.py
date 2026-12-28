"""The dog: long body, short legs, floppy ears and shaggy tufts. Material Fur is recolored for each house.

Parts: Body, Head (with Eye, Lid and Ear on both sides), Tail and LegFrontL, LegFrontR, LegBackL, LegBackR.
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from clay import *
from people import *
from mathutils import Matrix

OUT, PICTURE = sys.argv[sys.argv.index("--") + 1:][:2]
reset()
# faces for the portraits: how far the lids turn and how the brows move
MOOD = globals().get("MOOD", "")
UPPER, UNDER, BROWS = {"nap": (0.62, 0.62, 0.0), "growl": (-0.3, 0.35, -0.016), "happy": (-0.72, 0.2, 0.012)}.get(MOOD, (-0.68, 0.62, 0.008))
fur = material("Fur", (0.85, 0.53, 0.26), 0.9)
shade = material("FurShade", (0.72, 0.41, 0.19), 0.9)
cream = material("Cream", (0.98, 0.91, 0.78), 0.9)
brown = material("Ears", (0.47, 0.26, 0.13), 0.9)
light = material("EarLock", (0.58, 0.34, 0.18), 0.9)
inside = material("EarInside", (0.85, 0.6, 0.5), 0.8)
eyes = material("EyeWhite", (1, 1, 1), 0.12)
iris = material("Iris", (0.42, 0.24, 0.1), 0.12)
ink = material("Ink", (0.02, 0.015, 0.02), 0.08)
nose = material("Nose", (0.09, 0.07, 0.08), 0.22)
shine = material("Shine", (1, 1, 1), 0.2, emission=0.7)
mouth = material("Mouth", (0.3, 0.07, 0.09), 0.5)
pink = material("Tongue", (0.96, 0.44, 0.5), 0.35)
tongue_fold = material("TongueFold", (0.8, 0.3, 0.38), 0.4)
pad = material("Pads", (0.35, 0.22, 0.22), 0.7)
red = cloth(material("Collar", (0.82, 0.13, 0.17), 0.7), "weave", 0.5)
thread = material("Thread", (0.98, 0.88, 0.66), 0.9)
gold = material("Tag", (0.98, 0.76, 0.25), 0.28, 0.8)
SIDES = ((1, "L"), (-1, "R"))
rng = random.Random(3)


def locks(on, spots, length, radius, mats, lift=-0.003):
    """Tufts lying on the fur: spots are (point near the surface, direction)."""
    made = []
    for i, (at, along) in enumerate(spots):
        root = on.out(at[0], at[1], lift)
        made.append(tuft(root, along, length * rng.uniform(0.85, 1.2), radius * rng.uniform(0.85, 1.15), mats[i % len(mats)], (rng.uniform(-0.004, 0.004), 0.004, -0.006), 6))
    return made


# --- body: deep chest, tucked belly, haunches ---
s = Sculpt((-0.2, -0.36, 0.1), (0.2, 0.36, 0.48), 0.0052)
s.add(s.ellipse((0, -0.12, 0.275), (0.118, 0.135, 0.128)))
s.add(s.ellipse((0, 0.03, 0.28), (0.103, 0.17, 0.1)), 0.05)
s.add(s.ellipse((0, 0.16, 0.285), (0.116, 0.115, 0.112)), 0.05)
s.add(s.ellipse((0.07, 0.165, 0.255), (0.06, 0.085, 0.085), True), 0.03)
s.add(s.ellipse((0.068, -0.13, 0.255), (0.05, 0.065, 0.08), True), 0.03)
s.add(s.line([(0, -0.17, 0.31), (0, -0.225, 0.4)], [0.093, 0.078]), 0.04)
s.fold([(0.11, -0.05, 0.33), (0.1, -0.055, 0.2)], -0.006, 0.014, True)
s.fold([(0.11, 0.085, 0.33), (0.108, 0.075, 0.2)], -0.006, 0.014, True)
bodyfur = s.mesh(fur, 3000)
color(bodyfur, cream, lambda x, y, z: max(0.205 - z - 0.35 * abs(x) + 0.006 * math.sin(y * 90), (0.066 + 0.008 * math.sin(z * 120) - abs(x)) if y < -0.2 and z < 0.39 else -0.05))
color(bodyfur, shade, lambda x, y, z: min(z - 0.335 - 0.012 * math.sin(y * 45) - 0.8 * max(0.0, -0.1 - y), 0.2 - y + 0.3 * abs(x), y + 0.2))
on = Surface(bodyfur)
body = [bodyfur]
core = Vector((0, -0.14, 0.29))
body += locks(on, [((core, (x, -0.8, h)), (x * 0.6, -0.55, -1)) for h in (-0.5, -0.1, 0.25) for x in (-0.42, -0.14, 0.14, 0.42)], 0.058, 0.019, [cream])
body += locks(on, [((Vector((0, y, 0.29)), (x, 0, 1)), (x * 0.3, 1, -0.02)) for y, x in ((-0.04, -0.12), (0.0, 0.14), (0.06, -0.14), (0.1, 0.12), (0.15, -0.05))], 0.06, 0.015, [shade], -0.009)
for w in (1, -1):
    body += locks(on, [((Vector((0, 0.16, 0.27)), (w, y, h)), (w * 0.25, 0.75, -0.75)) for y, h in ((0.75, 0.35), (0.85, -0.05), (0.6, -0.4), (1.5, 0.1))], 0.062, 0.019, [fur])
    body += locks(on, [((Vector((0, -0.13, 0.27)), (w, y, h)), (w * 0.08, 0.6, -0.9)) for y, h in ((0.55, 0.45), (0.65, 0.05), (0.3, 0.0))], 0.055, 0.017, [shade, fur], -0.008)
# collar with a buckle, stitching and a bone tag
collar = lathe(band(0.098, -0.017, 0.017, 0.07), red, 56, (0, -0.212, 0.383), turn=(27, 0, 0))
turn = Euler((math.radians(27), 0, 0)).to_matrix()
ring_at = lambda a, r, z: Vector((0, -0.212, 0.383)) + turn @ Vector((math.sin(a) * r, -math.cos(a) * r, z))
body += [boxwrap(collar)] + [stitches([ring_at(math.tau * i / 24, 0.0985, z) for i in range(25)], thread, 0.009, 0.008, 0.002) for z in (-0.009, 0.009)]
body.append(strand([ring_at(a, 0.104, z) for a, z in ((0.75, -0.02), (1.1, -0.02), (1.1, 0.02), (0.75, 0.02), (0.75, -0.02))], [0.0042] * 2, gold, 6, 1))
hook = ring_at(0, 0.106, -0.014)
body.append(ring(hook + Vector((0, 0, -0.008)), 0.011, 0.0028, gold, (0, 90, 0)))
tag = hook + Vector((0, -0.006, -0.036))
body += [box(tag, (0.034, 0.008, 0.015), gold)] + [ball(tag + Vector((x * 0.018, 0, z * 0.0085)), (0.011, 0.0055, 0.011), gold, detail=14) for x in (-1, 1) for z in (-1, 1)]
body = part("Body", body)

# --- head: domed skull, stop, square muzzle with lips ---
h = Sculpt((-0.18, -0.53, 0.29), (0.18, -0.1, 0.63), 0.0044)
h.add(h.ellipse((0, -0.262, 0.485), (0.122, 0.112, 0.103)))
h.add(h.ellipse((0.06, -0.315, 0.44), (0.066, 0.062, 0.06), True), 0.03)
h.add(h.line([(0, -0.33, 0.445), (0, -0.425, 0.44)], [0.062, 0.047], flat=(1.05, 1, 0.92)), 0.035)
h.add(h.ellipse((0.032, -0.42, 0.424), (0.036, 0.045, 0.036), True), 0.016)
h.add(h.ellipse((0, -0.385, 0.386), (0.04, 0.052, 0.022)), 0.012)
h.add(h.line([(0.024, -0.352, 0.545), (0.055, -0.345, 0.549), (0.088, -0.315, 0.532)], [0.013, 0.0155, 0.01], True), 0.02)
h.cut(h.ellipse((0.053, -0.378, 0.5), (0.032, 0.026, 0.03), True), 0.02)
h.cut(h.line([(0, -0.472, 0.445), (0, -0.468, 0.4)], [0.003, 0.004]), 0.008)
h.cut(h.line([(0, -0.47, 0.402), (0.035, -0.452, 0.394), (0.068, -0.395, 0.398), (0.083, -0.345, 0.414)], [0.0035, 0.005, 0.005, 0.003], True), 0.006)
headfur = h.mesh(fur, 3600)
color(headfur, cream, lambda x, y, z: max(min(-0.352 - y - 0.25 * max(0.0, z - 0.45), 0.476 - z + 0.2 * abs(x)), min(0.017 + 0.28 * max(0.0, z - 0.5) - abs(x) + 0.004 * math.sin(z * 150), -0.29 - y + 0.0, z - 0.455)))
on = Surface(headfur)
EYE = 0.0345
head = [headfur]
at = Vector((0, -0.468, 0.463))
n = Sculpt((-0.06, -0.53, 0.41), (0.06, -0.42, 0.51), 0.0026)
n.add(n.ellipse(at, (0.033, 0.023, 0.021)))
n.add(n.ellipse(at + Vector((0, -0.004, -0.014)), (0.015, 0.018, 0.016)), 0.012)
n.cut(n.ellipse(at + Vector((0.0165, -0.02, -0.004)), (0.0075, 0.01, 0.0055), True, (0, 25, 0)), 0.005)
n.cut(n.line([tuple(at + Vector((0, -0.026, -0.004))), tuple(at + Vector((0, -0.022, -0.03)))], [0.0015, 0.002]), 0.004)
head += [n.mesh(nose, 700), ball(at + Vector((0.008, -0.016, 0.0155)), (0.007, 0.004, 0.003), shine, detail=10)]
# tongue out to one side
tongue = [(0.012, -0.415, 0.393), (0.016, -0.452, 0.386), (0.019, -0.472, 0.366), (0.02, -0.473, 0.338)]
if MOOD == "growl":  # teeth instead of a tongue
    head.append(patch(headfur, mouth, lambda x, y, z: min(0.056 - abs(x), 0.412 - z - 1.5 * x * x, z - 0.388 - 2 * x * x) if y < -0.38 else -1, 0.0015, 0.0))
    head += [strand([on.front(w * x, 0.408, 0.002), on.front(w * x, 0.4, 0.004), on.front(w * x, 0.4 - long, 0.006)], [0.006, 0.0065, 0.001], eyes, 7, 3) for w in (1, -1) for x, long in ((0.014, 0.01), (0.028, 0.012), (0.045, 0.028))]
else:
    head += [strand(tongue, [0.02, 0.022, 0.0225, 0.012], pink, 12, 5, 0.36), strand([Vector(p) + Vector((0, -0.007, 0.004)) for p in tongue[1:]], [0.0016, 0.0024, 0.001], tongue_fold, 5, 4)]
for w in (1, -1):
    for x, z in ((0.032, 0.432), (0.044, 0.421), (0.043, 0.441)):  # whisker spots
        head.append(ball(on.front(w * x, z, 0.0005), 0.0032, brown, detail=8))
    head += locks(on, [((Vector((0, -0.29, 0.45)), (w, y, hh)), (w * 0.35, 0.5, -0.9)) for y, hh in ((-0.35, -0.5), (-0.1, -0.6), (0.15, -0.45))], 0.042, 0.015, [fur, shade], -0.007)
    head += locks(on, [((Vector((0, -0.37, 0.42)), (w * x, -0.35, -1)), (w * 0.25, -0.1, -1)) for x in (0.25, 0.7)], 0.024, 0.013, [cream])
head += locks(on, [((Vector((0, -0.27, 0.48)), (x, y, 1)), (x * 0.9 + 0.12, -0.5, 0.55)) for x, y in ((-0.2, -0.35), (0.05, -0.42), (0.25, -0.3), (-0.05, -0.15), (0.15, -0.1), (-0.22, -0.05))], 0.055, 0.019, [fur, shade, cream])
head = part("Head", head, (0, -0.22, 0.42))
for w, side in SIDES:
    at = Vector((w * 0.052, -0.342, 0.5))
    part("Eye" + side, [eye(at, EYE * (0.9 if UPPER > 0.5 else 1), eyes, iris, ink, shine, (0, 2))], at, head)
    dome, under = lid(at, EYE * 1.08, fur, brown), lid(at, EYE * 1.07, fur, brown)
    dome.data.transform(Matrix.Translation(at) @ Euler((UPPER, w * -0.18, 0)).to_matrix().to_4x4() @ Matrix.Translation(-at))
    under.data.transform(Matrix.Translation(at) @ Euler((math.pi + UNDER, 0, 0)).to_matrix().to_4x4() @ Matrix.Translation(-at))
    part("Lid" + side, [dome], at, head)
    part("Under" + side, [under], at, head)
    brow = [on.front(w * x, z, 0.006) for x, z in ((0.026, 0.558 + BROWS), (0.05, 0.568 + BROWS * 0.4), (0.078, 0.553 - BROWS * 0.5))]
    part("Brow" + side, [strand(brow, [0.007, 0.0105, 0.004], cream, 7, 4, 0.8)], brow[1], head)
    # ear: a folded flap with long wavy locks
    line = [Vector((w * 0.075, -0.225, 0.572)), Vector((w * 0.128, -0.24, 0.562)), Vector((w * 0.158, -0.262, 0.49)), Vector((w * 0.162, -0.272, 0.405)), Vector((w * 0.155, -0.272, 0.352))]
    e = Sculpt((min(w * 0.04, w * 0.22), -0.36, 0.31), (max(w * 0.04, w * 0.22), -0.16, 0.62), 0.0045)
    e.add(e.line(line, [0.024, 0.036, 0.05, 0.053, 0.03], flat=(0.42, 1, 0.8)))
    e.add(e.line(line[:3], [0.022, 0.026, 0.02]), 0.02)
    for dy in (-0.022, 0.004, 0.026):
        e.fold([tuple(line[1] + Vector((w * 0.018, dy * 0.6, 0))), tuple(line[2] + Vector((w * 0.022, dy, 0))), tuple(line[3] + Vector((w * 0.022, dy * 1.2, 0)))], -0.005, 0.006)
    ear = [e.mesh(brown, 900)]
    ear.append(strand([p + Vector((-w * 0.017, -0.004, 0)) for p in line[2:4]], [0.02, 0.028], inside, 8, 4, 0.3))
    for i in range(6):
        dy = -0.04 + 0.016 * i
        ear.append(tuft(Vector((w * 0.158, -0.272 + dy, 0.385 - 0.02 * math.sin(i * 0.63))), (w * 0.08, dy * 2.5, -1), 0.062, 0.017, brown if i % 2 else light, (w * 0.01, 0, 0), 6))
    for i in range(4):
        ear.append(tuft(Vector((w * (0.166 + 0.004 * (i % 2)), -0.292 + 0.017 * i, 0.47 - 0.012 * (i % 2))), (w * 0.12, 0.05, -1), 0.075, 0.0135, light, (w * 0.004, 0, 0), 6))
    part("Ear" + side, ear, line[0], head)

# --- legs with toes, claws and pads ---
for s_, side in SIDES:
    for y, end in ((-0.14, "Front"), (0.16, "Back")):
        x = s_ * 0.08
        g = Sculpt((x - 0.09, y - 0.13, 0.0), (x + 0.09, y + 0.1, 0.33), 0.0042)
        if end == "Front":
            g.add(g.line([(s_ * 0.074, y, 0.245), (x, y + 0.008, 0.13), (x, y - 0.004, 0.045)], [0.055, 0.037, 0.036]))
        else:
            g.add(g.line([(s_ * 0.074, y, 0.245), (x, y - 0.012, 0.17), (x, y + 0.026, 0.1), (x, y + 0.004, 0.04)], [0.062, 0.05, 0.034, 0.034]))
        g.add(g.ellipse((x, y - 0.022, 0.032), (0.044, 0.052, 0.03)), 0.015)
        for i in range(3):
            g.add(g.ellipse((x + (i - 1) * 0.027, y - 0.062 + 0.008 * abs(i - 1), 0.026), (0.0165, 0.024, 0.0225)), 0.004)
        g.field = np.maximum(g.field, 0.004 - g.at[2])
        limb = g.mesh(fur, 1100)
        color(limb, cream, lambda px, py, pz: 0.088 + 0.007 * math.sin(math.atan2(px - x, py - y) * 5) - pz)
        on = Surface(limb)
        pieces = [limb]
        for i in range(3):
            pieces.append(strand([(x + (i - 1) * 0.027, y - 0.081 + 0.008 * abs(i - 1), 0.02), (x + (i - 1) * 0.028, y - 0.092 + 0.008 * abs(i - 1), 0.009)], [0.0052, 0.002], nose, 6, 2))
            pieces.append(ball((x + (i - 1) * 0.026, y - 0.058 + 0.008 * abs(i - 1), 0.0045), (0.011, 0.013, 0.0045), pad, detail=10))
        pieces.append(ball((x, y - 0.018, 0.0045), (0.025, 0.02, 0.0045), pad, detail=12))
        back = 0.1 if end == "Front" else 0.17
        pieces += locks(on, [((Vector((x, y, z)), (dx, 1, 0)), (dx * 0.4, 0.55, -1)) for z, dx in ((back + 0.045, 0.3), (back + 0.02, -0.35), (back, 0.1))], 0.045, 0.014, [fur, shade])
        part("Leg" + end + side, pieces, (s_ * 0.075, y, 0.2))

# --- tail: a plume that curls up ---
line = [(0, 0.245, 0.32), (0, 0.312, 0.362), (0, 0.342, 0.43), (0, 0.322, 0.492)]
tail = [strand(line, [0.034, 0.033, 0.029, 0.014], fur, 12, 6)]
path = curve(line, 5)
for i, at in enumerate(path[2:]):
    for k in range(4):
        a = k * math.pi / 2 + i * 0.7
        t = i / (len(path) - 3)
        along = (path[min(i + 3, len(path) - 1)] - path[i + 1]).normalized()
        out = Vector((math.cos(a), 0, 0)) + Vector((0, 1, 0)).cross(Vector((1, 0, 0))) * 0 + along.cross(Vector((1, 0, 0))) * math.sin(a)
        tail.append(tuft(at + out * 0.014, along * 0.9 + out * 0.55, 0.052 * (1 - 0.2 * t), 0.0155, cream if t > 0.6 else (fur if (i + k) % 3 else shade), (0, 0.004, 0), 6))
part("Tail", tail, (0, 0.25, 0.32))

settle({"Body": 8500, "Head": 8500, "EyeL": 800, "EyeR": 800, "LidL": 400, "LidR": 400, "EarL": 2400, "EarR": 2400, "Tail": 2600, "LegFrontL": 2100, "LegFrontR": 2100, "LegBackL": 2100, "LegBackR": 2100})
shade_corners(0.5, 0.05, skip=("Lid",))
for s_, side in SIDES:
    for y, end, r in ((-0.14, "Front", 0.041), (0.16, "Back", 0.05)):
        split("Leg" + end + side, "Shin" + end + side, (s_ * 0.079, y + (0.006 if end == "Front" else -0.006), 0.125), (0, 0, -1), r, fur)
count()
export(OUT)
if not MOOD:
    preview(PICTURE, (0, -0.05, 0.31), 1.9, 38, 0.3)
    shots(PICTURE, [("face", (0, -0.3, 0.46), 0.95, 14, 0.06), ("rear", (0, -0.03, 0.31), 1.9, 215, 0.45), ("side", (0, -0.05, 0.31), 1.9, 90, 0.05)])
