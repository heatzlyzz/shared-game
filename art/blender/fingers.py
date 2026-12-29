"""Fingers the raccoon, who runs The Crooked Crowbar. 1.75 m tall, most of it belly and big ideas.

Parts: Body, Tail, ArmL, ArmR and Head, with Eye, Lid and Brow on both sides and four mouths on the head.
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from clay import *
from people import *
from mathutils import Matrix

OUT, PICTURE = sys.argv[sys.argv.index("--") + 1:][:2]
reset()
fur, light, black = material("FurGrey", (0.47, 0.46, 0.52), 0.95), material("FurLight", (0.93, 0.9, 0.85), 0.95), material("FurBlack", (0.1, 0.09, 0.12), 0.95)
deep = material("FurShade", (0.36, 0.35, 0.42), 0.95)
eyes, iris, ink = material("EyeWhite", (1, 1, 1), 0.12), material("IrisAmber", (0.9, 0.55, 0.1), 0.15), material("Ink", (0.02, 0.02, 0.03), 0.08)
shine, gold = material("Shine", (1, 1, 1), 0.2, emission=0.8), material("GoldTooth", (1.0, 0.74, 0.22), 0.28, 0.75)
vest, trim = cloth(material("VestRed", (0.72, 0.13, 0.18), 0.9), "weave", 0.5), material("VestPiping", (0.95, 0.72, 0.28), 0.7)
shirt = cloth(material("ShirtCream", (0.94, 0.91, 0.82), 0.9), "weave", 0.3)
tie, dots = cloth(material("TieMustard", (0.93, 0.66, 0.16), 0.85), "weave", 0.4), material("TieDots", (0.5, 0.12, 0.3), 0.8)
felt, visor = material("VisorFelt", (0.12, 0.36, 0.27), 0.95), material("VisorGreen", (0.12, 0.6, 0.34), 0.2)
mouth, teeth, tongue = material("Mouth", (0.25, 0.05, 0.07), 0.5), material("Teeth", (0.97, 0.95, 0.88), 0.3), material("Tongue", (0.88, 0.35, 0.38), 0.45)
card, thread = material("PriceTag", (0.95, 0.88, 0.68), 0.85), material("TagString", (0.6, 0.5, 0.36), 0.9)
SIDES = ((1, "L"), (-1, "R"))
V = lambda *p: Vector(p)
rng = random.Random(5)

# --- a pear in a waistcoat ---
s = Sculpt((-0.44, -0.42, 0.06), (0.44, 0.4, 1.26), 0.0105)
s.add(s.ellipse((0, 0.01, 0.62), (0.35, 0.3, 0.38)))
s.add(s.ellipse((0, -0.07, 0.6), (0.3, 0.29, 0.29)), 0.06)
s.add(s.ellipse((0, 0.03, 0.96), (0.25, 0.2, 0.24)), 0.1)
s.add(s.line([(0, 0.04, 1.08), (0.18, 0.03, 1.06)], [0.1, 0.1], True), 0.06)
s.add(s.ellipse((0.17, -0.01, 0.18), (0.14, 0.17, 0.15), True), 0.06)
torso = s.mesh(fur, 5200)
on = Surface(torso)
body = [torso]
chest = lambda x, z: 0.035 + 0.2 * min(1.0, max(0.0, (z - 0.72) / 0.36))  # how far the waistcoat stands open
body.append(boxwrap(patch(torso, shirt, lambda x, y, z: min(z - 0.44, 1.17 - z), 0.004, 0.008, 0)))
hem = lambda x, y: 0.44 - (0.075 * max(0.0, 1 - abs(abs(x) - 0.1) / 0.085) if y < 0 else 0.0)
coat = patch(torso, vest, lambda x, y, z: min((abs(x) - chest(x, z)) if y < 0 else 1, z - hem(x, y), 1.13 - z + 0.1 * max(0.0, y), 0.25 - abs(x) + 6 * max(0.0, 0.93 - z)), 0.02, 0.016, 1)
body.append(boxwrap(coat))
over = Surface(coat)
for w in (1, -1):
    edge = [over.front(w * (chest(0, z) + 0.008), z, 0.004) for z in (1.08, 1.0, 0.92, 0.84, 0.76, 0.7, 0.6, 0.5, 0.45)]
    body.append(strand(edge, [0.0095] * 2, trim, 7, 3))
    lapel = [over.front(w * (chest(0, z) + d), z, 0.012) for z, d in ((1.05, 0.03), (0.97, 0.045), (0.88, 0.052), (0.79, 0.03), (0.73, 0.01))]
    body.append(boxwrap(strand(lapel, [0.02, 0.044, 0.05, 0.032, 0.006], vest, 10, 5, 0.35)))
    body.append(stitches([over.front(w * (chest(0, z) + d), z, 0.031) for z, d in ((1.03, 0.045), (0.94, 0.06), (0.86, 0.066), (0.8, 0.045))], trim, 0.016, 0.013, 0.0035))
    body.append(strand([over.front(w * (0.135 + dx), 0.6 - 0.12 * abs(dx), 0.004) for dx in (-0.055, -0.02, 0.02, 0.055)], [0.011] * 2, trim, 7, 3))
    # fur sticking out below the waistcoat and legs that are mostly feet
    for i in range(9):
        a = math.radians(12 + 19 * i)
        body.append(tuft(on.out((0, 0.02, 0.47), (w * math.sin(a), -math.cos(a), -0.1), -0.004), (w * math.sin(a) * 0.5, -math.cos(a) * 0.5, -1), 0.085, 0.032, deep if i % 3 == 1 else fur, (0, 0, 0.0), 6))
    for i, (dx, r) in enumerate(((-0.06, 0.052), (0.0, 0.058), (0.06, 0.052))):
        body.append(ball((w * 0.175 + dx, -0.24, 0.05), (r * 0.72, r * 1.15, 0.045), black, detail=14))
        body.append(tuft((w * 0.175 + dx, -0.285, 0.045), (0, -1, -0.25), 0.045, 0.012, ink, sides=6))
    body += [ball((w * 0.175, -0.13, 0.06), (0.115, 0.17, 0.06), black, detail=18)]
for i, z in enumerate((0.5, 0.58, 0.66)):  # the middle one had enough of that belly
    at = over.front(0.05, z, 0.006) if i != 1 else over.front(0.052, z - 0.012, 0.02)
    body += [ball(at, (0.022, 0.011, 0.022), gold, (0, 0, 0) if i != 1 else (30, 40, 0), 14)]
    if i == 1:
        body.append(strand([over.front(0.045, z + 0.02, 0.002), at + V(-0.004, -0.006, 0.014), at], [0.0028] * 2, thread, 5, 3))
chain = [over.front(x, z, 0.012) for x, z in ((-0.06, 0.7), (-0.1, 0.63), (-0.16, 0.585), (-0.22, 0.6), (-0.25, 0.635))]
links = curve(chain, 5)
for i, (a, b) in enumerate(zip(links[::2], links[2::2])):
    body.append(ring((a + b) / 2, 0.0125, 0.0036, gold, (90 * (i % 2), 0, 40)))
# he forgot to take the price off his own waistcoat
top = over.front(0.23, 0.6, 0.012)
body.append(strand([top, top + V(0.012, -0.02, -0.03), top + V(0.016, -0.03, -0.065)], [0.003] * 2, thread, 5, 4))
low = top + V(0.018, -0.032, -0.065)
tag = shape([low + V(x, y - 0.12 * z, z) for y in (0, -0.006) for x, z in ((-0.014, 0.006), (0.014, 0.006), (0.032, -0.014), (0.032, -0.1), (-0.032, -0.1), (-0.032, -0.014))], [(0, 1, 2, 3, 4, 5), (11, 10, 9, 8, 7, 6)] + [(i, (i + 1) % 6, (i + 1) % 6 + 6, i + 6) for i in range(6)], card, False)
bpy.context.view_layer.update()
body += [tag, ring(low + V(0, -0.006, -0.012), 0.007, 0.0022, gold, (90, 0, 0))]
body += [strand([low + V(x, -0.009 - 0.12 * z, z) for x, z in line], [0.0032] * 2, dots, 5, 2) for line in (((-0.019, -0.04), (-0.019, -0.075)), ((-0.007, -0.04), (0.008, -0.04), (0.008, -0.075), (-0.007, -0.075), (-0.007, -0.041)), ((0.013, -0.04), (0.024, -0.04), (0.024, -0.075), (0.013, -0.075), (0.013, -0.041)), ((-0.024, -0.086), (0.024, -0.052)))]
# bow tie with real loops
knot = V(0, -0.225, 1.1)
for w in (1, -1):
    wing = Sculpt((-0.02 if w > 0 else -0.17, -0.3, 1.0), (0.17 if w > 0 else 0.02, -0.17, 1.2), 0.005)
    wing.add(wing.line([knot, knot + V(w * 0.06, -0.004, 0.012), knot + V(w * 0.115, 0.008, 0.016)], [0.014, 0.046, 0.062], flat=(1, 0.5, 1)))
    wing.fold([knot + V(w * 0.02, -0.03, 0.0), knot + V(w * 0.07, -0.03, 0.022), knot + V(w * 0.11, -0.03, 0.03)], -0.008, 0.008)
    wing.fold([knot + V(w * 0.02, -0.03, 0.0), knot + V(w * 0.07, -0.03, -0.012)], -0.007, 0.008)
    loop = wing.mesh(tie, 700)
    face_ = Surface(loop)
    body.append(boxwrap(loop))
    body += [ball(face_.front(w * x, 1.1 + z, 0.0), (0.0095, 0.003, 0.0095), dots, detail=8) for x, z in ((0.055, 0.03), (0.085, -0.005), (0.115, 0.04), (0.125, -0.012), (0.06, -0.018))]
body.append(boxwrap(ball(knot + V(0, -0.012, 0), (0.03, 0.026, 0.034), tie, detail=16)))
body = part("Body", body)

# --- head: broad cheeks, a pointed snout, and the mask he was born with ---
C = V(0, 0.0, 1.385)
EYE = 0.078
EYE_AT = {w: C + V(w * 0.108, -0.182, 0.028) for w in (1, -1)}
h = Sculpt((-0.42, -0.44, 1.05), (0.42, 0.3, 1.7), 0.0072)
h.add(h.ellipse(C + V(0, 0.01, 0.01), (0.262, 0.23, 0.215)))
h.add(h.ellipse(C + V(0.15, -0.03, -0.1), (0.155, 0.15, 0.115), True, (0, 12, 0)), 0.07)
h.add(h.line([C + V(0, -0.14, -0.05), C + V(0, -0.27, -0.09), C + V(0, -0.36, -0.092)], [0.115, 0.083, 0.052]), 0.06)
h.add(h.ellipse(C + V(0.05, -0.27, -0.118), (0.062, 0.075, 0.046), True), 0.03)
h.add(h.ellipse(C + V(0, -0.21, -0.178), (0.085, 0.1, 0.042)), 0.035)
h.cut(h.ellipse(C + V(0.108, -0.27, 0.03), (0.078, 0.05, 0.076), True), 0.04)
h.add(h.line([V(0, 0.03, 1.27), V(0, 0.03, 1.12)], [0.13, 0.13]), 0.05)
skull = h.mesh(fur, 7600)
on = Surface(skull)
# markings: a white face, the black band, a stripe down the nose
band_ = lambda x, y, z: min(0.082 - 0.1 * max(0.0, abs(x) - 0.1) - abs(z - (C.z + 0.015 - 0.42 * max(0.0, abs(x) - 0.1))), 0.262 - abs(x), abs(x) - 0.018, -0.012 - y)
pale = lambda x, y, z: min(0.27 - abs(x), -0.02 - y, max(min(z - 1.2, 1.345 - z + 0.05 * (abs(x) < 0.1)), min(z - C.z - 0.06, 0.156 - (z - C.z) - 0.25 * abs(abs(x) - 0.12), abs(x) - 0.03)))
color(skull, light, pale)
color(skull, black, band_)
color(skull, deep, lambda x, y, z: min(0.022 - abs(x), z - C.z + 0.03, y + 0.4))
head = [skull]
for w in (1, -1):
    for i in range(6):  # cheek tufts
        a = -58 + 21 * i
        way = V(w * math.cos(math.radians(a * 0.55)), 0.18, math.sin(math.radians(a * 0.8)))
        at = on.out(C + V(w * 0.07, -0.02, -0.085), way, -0.012)
        head.append(tuft(at, (w * 1.0, 0.35, -0.55 + 0.17 * i), 0.13 - 0.013 * abs(i - 2), 0.041, (light, fur, light, deep, fur, fur)[i], (0, 0.01, -0.025), 7))
    # ears, and somebody once took a bite out of one
    e = Sculpt((w * 0.215 - 0.15, -0.09, 1.48), (w * 0.215 + 0.15, 0.13, 1.76), 0.0062)
    root = V(w * 0.2, 0.03, 1.545)
    e.add(e.ellipse(root + V(w * 0.02, 0.0, 0.05), (0.095, 0.045, 0.115), turn=(0, w * 22, 0)))
    e.cut(e.ellipse(root + V(w * 0.022, -0.052, 0.055), (0.062, 0.04, 0.08), turn=(0, w * 22, 0)), 0.02)
    if w < 0:
        e.cut(e.ellipse(root + V(w * 0.105, 0, 0.12), (0.03, 0.08, 0.024), turn=(0, 30, 0)), 0.008)
    flap = e.mesh(fur, 1100)
    color(flap, light, lambda x, y, z: (math.hypot(x - root.x - w * 0.022, (z - root.z - 0.055) * 0.82) - 0.074))
    inner = Surface(flap)
    head += [flap] + [tuft(inner.front(root.x + w * (0.0 + 0.014 * i), root.z - 0.005 + 0.004 * i, 0.0), (w * 0.12 * (i - 1), -0.4, 1), 0.07, 0.014, black, (0, 0.012, 0), 6) for i in range(4)]
    for z, up in ((-0.082, 0.045), (-0.1, 0.01), (-0.118, -0.03)):  # whiskers
        root_ = on.front(w * 0.072, C.z + z, 0.0)
        head += [ball(root_, 0.0055, deep, detail=8), strand([root_, root_ + V(w * 0.1, -0.035, up * 0.8), root_ + V(w * 0.21, -0.01, up * 1.3 - 0.018)], [0.0034, 0.0028, 0.0008], light, 5, 4)]
for i in range(3):  # what is left of his parting
    head.append(tuft(on.out(C, (0.02 * (i - 1), -0.25, 1), -0.006), (0.5 * (i - 1) + 0.15, -0.2, 1), 0.09 - 0.012 * i, 0.021, deep if i == 1 else fur, (0.02, 0.02, -0.01), 6))
tip = C + V(0, -0.408, -0.068)
head += [ball(tip, (0.047, 0.036, 0.036), ink, detail=18), ball(tip + V(-0.014, -0.031, 0.015), (0.012, 0.006, 0.007), shine, detail=8)]
head.append(strand([tip + V(0, 0.004, -0.03), on.front(0, 1.262, 0.0)], [0.0055, 0.004], ink, 6, 2))
# a croupier's visor
head.append(lathe(band(0.257, 1.528, 1.585, 0.05), felt, 56, (0, 0.012, 0), (1.0, 0.92, 1.0)))
rows = []
n = 26
for k, (grow, drop) in enumerate(((1.0, 0.0), (1.32, 0.012), (1.6, 0.004), (1.63, -0.004))):
    rows.append([V(math.cos(a) * 0.262 * (1 + (grow - 1) * 0.42 * abs(math.sin(a))), 0.012 + math.sin(a) * 0.24 * grow, 1.545 - drop - 0.05 * math.cos(a) ** 2 * (grow - 1)) for a in [math.pi * (1 + (i + 0.0) / n) for i in range(n + 1)]])
points = [p for r in rows for p in r] + [p + V(0, 0, 0.009) for r in rows for p in r]
m, size = n + 1, len(rows) * (n + 1)
quads = [(r * m + i, r * m + i + 1, r * m + m + i + 1, r * m + m + i) for r in range(len(rows) - 1) for i in range(n)]
head.append(shape(points, quads + [tuple(size + q for q in reversed(f)) for f in quads] + [((len(rows) - 1) * m + i, (len(rows) - 1) * m + i + 1, size + (len(rows) - 1) * m + i + 1, size + (len(rows) - 1) * m + i) for i in range(n)], visor))
head.append(strand([p + V(0, 0, 0.0045) for p in rows[-1]], [0.0085] * 2, felt, 7, 1))
# a pencil behind his ear, for changing prices
a, b = V(0.262, -0.12, 1.5), V(0.292, 0.13, 1.535)
head += [strand([a, b], [0.0115] * 2, tie, 6, 1), strand([a, a + (a - b).normalized() * 0.032], [0.0115, 0.002], shirt, 6, 1), strand([b, b + (b - a).normalized() * 0.022], [0.0125] * 2, tongue, 8, 1)]
head = part("Head", head, (0, 0.02, 1.16), body)

mats = (mouth, teeth, ink, tongue, gold)
LINE = 1.222
grin = mouth_of(on, mats, z=LINE - 0.004, x=0.008, wide=0.092, opened=0.036, curve_=0.028, tilt=0.008, teeth=((-0.7, -0.38), (-0.35, -0.02), (0.01, 0.33), (0.36, 0.68)), gold=3)
part("MouthSmile", grin, (0, -0.25, LINE), head)
part("MouthOh", mouth_oh(on, mats, z=LINE - 0.012, x=0.0, size=0.95), (0, -0.25, LINE), head)
part("MouthWorry", mouth_worry(on, mats, z=LINE - 0.002, x=0.0, wide=0.066), (0, -0.25, LINE), head)
for w, side in SIDES:
    at = EYE_AT[w]
    part("Eye" + side, [eye(at, EYE, eyes, iris, ink, shine)], at, head)
    dome, under = lid(at, EYE * 1.075, deep, black), lid(at, EYE * 1.065, black)
    dome.data.transform(Matrix.Translation(at) @ Euler((-0.42, w * 0.1, 0)).to_matrix().to_4x4() @ Matrix.Translation(-at))
    under.data.transform(Matrix.Translation(at) @ Euler((math.pi + 0.78, 0, 0)).to_matrix().to_4x4() @ Matrix.Translation(-at))
    part("Lid" + side, [dome], at, head)
    part("Under" + side, [under], at, head)
    lift = 0.012 if w > 0 else 0.0
    line = [on.front(w * x, C.z + z + lift, 0.018) for x, z in ((0.03, 0.098), (0.1, 0.126), (0.185, 0.106))]
    bushy = [strand(line, [0.016, 0.024, 0.007], light, 8, 5, 0.8)]
    bushy += [tuft(on.front(w * (0.045 + 0.026 * i), C.z + 0.104 + 0.018 * math.sin(i * 0.7) + lift, 0.024), (w * (0.4 + 0.12 * i), -0.4, 0.6 - 0.14 * i), 0.05, 0.0135, light, (w * 0.008, 0, -0.01), 6) for i in range(5)]
    part("Brow" + side, bushy, line[1], head)

# --- arms: rolled sleeves, garters, and the fingers he is named after ---
for w, side in SIDES:
    x0, x1 = sorted((w * 0.12, w * 0.56))
    c = Sculpt((x0, -0.47, 0.68), (x1, 0.16, 1.18), 0.0082)
    elbow, wrist = V(w * 0.43, -0.09, 0.82), V(w * 0.375, -0.33, 0.855)
    c.add(c.line([(w * 0.25, 0.01, 1.03), (w * 0.36, -0.03, 0.92), elbow, V(w * 0.405, -0.2, 0.84)], [0.105, 0.098, 0.092, 0.092]))
    c.wrinkles((w * 0.27, 0, 1.0), elbow, 0.014, 2.2, 1.5, 3 + w)
    c.fold([elbow + V(0, -0.05, 0.08), elbow + V(-w * 0.05, -0.04, 0.05)], 0.014, 0.02)
    arm = [boxwrap(c.mesh(shirt, 1500))]
    along = (wrist - elbow).normalized()
    turn = along.rotation_difference(V(0, 0, 1)).inverted().to_euler()
    turn = tuple(math.degrees(t) for t in turn)
    arm.append(boxwrap(lathe(band(0.1, -0.03, 0.03, 0.06), shirt, 40, elbow.lerp(wrist, 0.48), turn=turn)))
    upper = V(w * 0.36, -0.03, 0.92) - V(w * 0.25, 0.01, 1.03)
    turn = tuple(math.degrees(t) for t in V(0, 0, 1).rotation_difference(upper).to_euler())
    arm.append(boxwrap(lathe(band(0.114, -0.017, 0.017, 0.06), tie, 40, V(w * 0.325, -0.017, 0.955), turn=turn)))
    p = Sculpt((wrist.x - 0.13, wrist.y - 0.28, 0.77), (wrist.x + 0.13, wrist.y + 0.16, 0.96), 0.0055)
    p.add(p.line([elbow.lerp(wrist, 0.45), wrist], [0.062, 0.05]))
    p.add(p.ellipse(wrist + V(0, -0.055, 0.002), (0.064, 0.07, 0.042)), 0.03)
    for i in range(4):
        d = i - 1.5
        p.add(p.line([wrist + V(d * 0.03, -0.09, 0.002), wrist + V(d * 0.043, -0.15, 0.018), wrist + V(d * 0.05, -0.2 + 0.012 * abs(d), -0.006)], [0.021, 0.02, 0.0175]), 0.008)
    p.add(p.line([wrist + V(-w * 0.045, -0.03, 0.0), wrist + V(-w * 0.088, -0.075, 0.012), wrist + V(-w * 0.092, -0.115, 0.004)], [0.024, 0.022, 0.018]), 0.012)
    hand = p.mesh(black, 1900)
    color(hand, deep, lambda x, y, z: y - (wrist.y + 0.012 + 0.01 * math.sin(x * 160)))
    arm.append(hand)
    arm += [tuft(wrist + V(d * 0.05, -0.212 + 0.012 * abs(d), -0.002), (d * 0.1, -1, -0.45), 0.032, 0.0095, light, sides=6) for d in (-1.5, -0.5, 0.5, 1.5)]
    if w > 0:  # a ring, from a grateful customer
        arm += [ring(wrist + V(0.5 * 0.043, -0.135, 0.014), 0.0215, 0.0055, gold, (80, 0, 0)), ball(wrist + V(0.5 * 0.043, -0.137, 0.042), (0.013, 0.013, 0.01), dots, detail=10)]
    part("Arm" + side, arm, (w * 0.25, 0, 1.02))

# --- the tail has rings, like it should ---
line = curve([V(0.12, 0.24, 0.3), V(0.3, 0.38, 0.33), V(0.45, 0.44, 0.52), V(0.47, 0.43, 0.78), V(0.38, 0.42, 1.0), V(0.4, 0.42, 1.14)], 6)
fat = [0.075 + 0.075 * math.sin(math.pi * min(1.0, i / (len(line) - 1) * 0.86 + 0.06)) for i in range(len(line))]
t = Sculpt((-0.02, 0.1, 0.14), (0.72, 0.68, 1.3), 0.0115)
t.add(t.line(line, fat))
brush = t.mesh(fur, 2600)
near = lambda x, y, z: min(range(len(line)), key=lambda i: (line[i] - V(x, y, z)).length_squared)
color(brush, black, lambda x, y, z: math.sin(near(x, y, z) / (len(line) - 1) * math.pi * 9) * 0.02)
tail = [brush]
for ring_ in range(9):
    i = min(len(line) - 2, round((ring_ + 0.75) / 9 * (len(line) - 1)))
    along = (line[i + 1] - line[i]).normalized()
    side_ = along.cross(V(0, 1, 0)).normalized()
    other = along.cross(side_)
    for k in range(9):
        a = math.tau * (k + 0.5 * (ring_ % 2)) / 9
        out = side_ * math.cos(a) + other * math.sin(a)
        tail.append(tuft(line[i] + out * fat[i] * 0.86, along + out * 0.42, 0.105, 0.036, black if ring_ % 2 else fur, sides=6))
tail += [tuft(line[-1] + V(math.sin(q) * 0.03, math.cos(q) * 0.03, 0.02), (math.sin(q) * 0.4, math.cos(q) * 0.4, 1), 0.15, 0.05, black, sides=7) for q in (0, 1.6, 3.1, 4.7)]
part("Tail", tail, (0.25, 0.25, 0.35))

settle({"Body": 15000, "Head": 13500, "EyeL": 900, "EyeR": 900, "LidL": 420, "LidR": 420, "BrowL": 900, "BrowR": 900, "MouthSmile": 900, "MouthOh": 700, "MouthWorry": 500, "ArmL": 4600, "ArmR": 4400, "Tail": 5200})
shade_corners(skip=("Lid", "Mouth", "Eye"))
count()
save(OUT)
for name in ("MouthOh", "MouthWorry"):
    bpy.data.objects[name].hide_render = True
preview(PICTURE, (0.05, 0, 0.9), 5.0, 22, 0.35)
shots(PICTURE, [("face", (0, -0.05, 1.4), 2.3, 18, 0.03), ("rear", (0.1, 0, 0.9), 5.0, 205, 0.4), ("side", (0, -0.05, 1.35), 2.6, 75, 0.05)])
