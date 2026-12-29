"""The sleepy homeowner: striped pajamas, open dressing gown, nightcap, bunny slippers and a flashlight.

An output name that starts with grandma gives her curlers and lipstick instead of a nightcap and moustache.
Material Pajamas is recolored for each house. Parts: Body, Head (with Eye, Lid and Brow on both sides), ArmL, ForeL, ArmR, and Leg and Shin on both sides.
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from clay import *
from people import *
from mathutils import Matrix

OUT, PICTURE = sys.argv[sys.argv.index("--") + 1:][:2]
reset()
GRANNY = globals().get("WHO", os.path.basename(OUT)).startswith("grandma")
# faces for the portraits: how far the lids turn and how the brows move
MOOD = globals().get("MOOD", "")
UPPER, UNDER, INNER, OUTER = {"asleep": (0.75, 0.6, 0.004, -0.006), "awake": (-0.85, 0.85, 0.026, 0.006), "angry": (-0.3, 0.62, -0.024, 0.014)}.get(MOOD, (-0.5, 0.72, 0.0, 0.0))
blue = cloth(material("Pajamas", (0.42, 0.6, 0.9), 0.9), "weave", 0.25)
white = cloth(material("Stripes", (0.95, 0.94, 0.96), 0.9), "weave", 0.25)
robe = cloth(material("Robe", (0.5, 0.17, 0.2), 0.95), "weave", 0.6)
trim = cloth(material("RobeTrim", (0.86, 0.62, 0.3), 0.9), "weave", 0.6)
if GRANNY:
    robe = cloth(material("RobeGran", (0.55, 0.3, 0.62), 0.95), "weave", 0.6)
    trim = cloth(material("RobeGranTrim", (0.97, 0.8, 0.84), 0.9), "weave", 0.6)
skin = material("Skin", (0.95, 0.72, 0.58), 0.5)
fold = material("Fold", (0.78, 0.5, 0.41), 0.6)
hair = material("Moustache", (0.87, 0.85, 0.82), 0.8)
gray = material("HairShade", (0.7, 0.68, 0.67), 0.8)
eyes = material("Eye", (1, 1, 1), 0.12)
iris = material("Iris", (0.3, 0.5, 0.75), 0.15)
ink = material("Ink", (0.02, 0.02, 0.03), 0.08)
shine = material("Shine", (1, 1, 1), 0.2, emission=0.8)
dark = material("Dark", (0.06, 0.05, 0.06), 0.3)
pink = material("Slippers", (0.93, 0.5, 0.64), 0.95)
rose = material("SlipperEar", (0.98, 0.75, 0.78), 0.9)
sole = material("Sole", (0.55, 0.36, 0.25), 0.8)
gold = material("Buttons", (0.96, 0.75, 0.28), 0.3, 0.6)
red = material("Flashlight", (0.85, 0.18, 0.16), 0.35)
steel = material("Rim", (0.8, 0.82, 0.85), 0.25, 0.8)
glass = material("Glass", (1, 0.92, 0.65), 0.2, emission=4.0)
mouth = material("Mouth", (0.3, 0.07, 0.08), 0.5)
cream = material("Hankie", (0.97, 0.95, 0.88), 0.9)
curler = material("Curler", (0.98, 0.45, 0.6), 0.45)
lips = material("Lips", (0.85, 0.16, 0.26), 0.35)
pearl = material("Pearl", (0.97, 0.95, 0.9), 0.15)
BAND = 0.055
SIDES = ((1, "L"), (-1, "R"))
rng = random.Random(8)

# --- body: round belly in a pajama top ---
s = Sculpt((-0.36, -0.36, 0.5), (0.36, 0.34, 1.27), 0.0082)
s.add(s.ellipse((0, 0.0, 0.8), (0.255, 0.225, 0.225)))
s.add(s.ellipse((0, -0.075, 0.79), (0.205, 0.215, 0.175)), 0.05)
s.add(s.ellipse((0, 0.005, 1.03), (0.195, 0.155, 0.17)), 0.07)
s.add(s.line([(0, 0.01, 1.11), (0.16, 0.0, 1.11)], [0.075, 0.08], True), 0.05)
s.add(s.ellipse((0, 0.0, 0.62), (0.215, 0.19, 0.1)), 0.05)
shape_under = s.field.copy()
for way in (1, -1):
    s.fold([(way * 0.1, -0.2, 0.98), (way * 0.03, -0.26, 0.9), (0, -0.28, 0.87)], 0.008, 0.014)
    s.fold([(way * 0.13, -0.17, 0.66), (way * 0.05, -0.23, 0.645), (0, -0.24, 0.65)], 0.011, 0.014)
top = s.mesh(blue, 3600)
stripes(top, white, BAND)
boxwrap(top)
on = Surface(top)
body = [top]
# button strip, buttons, collar flaps
for x in (-0.028, 0.028):
    body.append(strand([on.front(x, z, 0.001) for z in (1.13, 1.05, 0.95, 0.85, 0.75, 0.65, 0.6)], [0.0045] * 2, white, 6, 4))
for z in (0.73, 0.83, 0.93, 1.03):
    at = on.front(0, z, 0.004)
    tilt = -math.degrees(math.atan2(on.front(0, z + 0.02).y - on.front(0, z - 0.02).y, 0.04))
    body += [ball(at, (0.019, 0.009, 0.019), gold, (tilt, 0, 0), 16), stitches([at + Vector((-0.006, -0.01, -0.006)), at + Vector((0.006, -0.01, 0.006))], dark, 0.012, 0.01, 0.0024)]
for way in (1, -1):
    flap = [on.front(way * x, z, 0.014) for x, z in ((0.012, 1.125), (0.045, 1.05), (0.105, 1.075), (0.1, 1.15))]
    neck = [Vector((way * 0.02, -0.105, 1.18)), Vector((way * 0.1, -0.055, 1.2))]
    verts = [neck[0], flap[0], flap[1], flap[2], flap[3], neck[1]]
    collar = shape([v + Vector((0, -d, 0)) for d in (0, 0.01) for v in verts], [(0, 1, 2), (0, 2, 5), (2, 3, 5), (3, 4, 5), (6, 7, 8), (6, 8, 11), (8, 9, 11), (9, 10, 11)] + [(i, (i + 1) % 6, (i + 1) % 6 + 6, i + 6) for i in range(6)], white, False)
    body.append(boxwrap(collar))
body.append(boxwrap(lathe(band(0.125, 1.15, 1.205, 0.08), white, 40, (0, 0.012, 0))))

# dressing gown: open at the front, tied by a cord, falls in folds
g = Sculpt((-0.42, -0.42, 0.42), (0.42, 0.36, 1.27), 0.0085)
g.add(g.ellipse((0, 0.0, 0.8), (0.283, 0.252, 0.24)))
g.add(g.ellipse((0, -0.07, 0.79), (0.232, 0.243, 0.195)), 0.05)
g.add(g.ellipse((0, 0.01, 1.03), (0.217, 0.178, 0.17)), 0.07)
g.add(g.line([(0, 0.014, 1.11), (0.165, 0.004, 1.107)], [0.096, 0.1], True), 0.05)
g.add(g.line([(0, 0.0, 0.76), (0, 0.0, 0.42)], [0.262, 0.3], flat=(1, 0.92, 1)), 0.05)
angle = np.arctan2(g.at[0], -g.at[1])
low = np.clip((0.8 - g.at[2]) / 0.25, 0, 1)
g.field -= low * 0.017 * np.sin(angle * 11 + 0.8 * np.sin(angle * 3)) * (0.6 + 0.4 * np.sin(angle * 2 + 1))
for way in (1, -1):
    g.fold([(way * 0.2, 0.1, 1.05), (way * 0.12, 0.17, 0.95), (0, 0.2, 0.9)], 0.01, 0.016)
    g.fold([(way * 0.24, -0.06, 0.98), (way * 0.24, -0.12, 0.88)], 0.01, 0.016)
gown = g.mesh(None, 9000)
opening = lambda x, y, z: 1.0 if y > 0 else abs(x) - (0.085 + 0.055 * math.sin(max(0.0, min(1.0, (z - 0.72) / 0.42)) * math.pi) + max(0.0, 0.72 - z) * 0.35)
coat = patch(gown, robe, lambda x, y, z: min(opening(x, y, z), z - 0.515 - 0.012 * math.sin(math.atan2(x, -y) * 4), 1.185 - z - max(0.0, -y) * 0.2), 0.0, 0.014, 0)
bpy.data.objects.remove(gown)
slim(coat, 5200)
on_coat = Surface(coat)
body.append(boxwrap(coat))
for way in (1, -1):  # shawl collar and hem
    heights = [1.17, 1.12, 1.05, 0.97, 0.9, 0.84, 0.77]
    line = [Vector((way * 0.07, 0.115, 1.185)), Vector((way * 0.125, 0.03, 1.2))]
    line += [on_coat.front(way * (0.128 + 0.055 * math.sin(max(0.0, min(1.0, (z - 0.72) / 0.42)) * math.pi)), z, 0.012) for z in heights]
    body.append(boxwrap(strand(line, [0.03, 0.038, 0.044, 0.042, 0.032, 0.022], trim, 10, 4, 0.42)))
    body.append(stitches([p + Vector((way * 0.012, -0.019, 0)) for p in line[3:]], robe, 0.012, 0.011, 0.0026))
body.append(boxwrap(strand([Vector((0, 0.13, 1.19)), Vector((0.04, 0.128, 1.19)), Vector((0.07, 0.115, 1.185))], [0.03, 0.03], trim, 10, 3, 0.45)))
body.append(boxwrap(strand([Vector((0, 0.13, 1.19)), Vector((-0.04, 0.128, 1.19)), Vector((-0.07, 0.115, 1.185))], [0.03, 0.03], trim, 10, 3, 0.45)))
waist = [on_coat.out((0, 0, 0.74), (math.sin(a), -math.cos(a), 0), 0.008) for a in [math.tau * i / 24 for i in range(1, 24)]]
front = on.front(0.0, 0.735, 0.03)
cord = [rope([front] + waist + [front], 0.014, trim, steps=4)]
knot = front + Vector((0.0, -0.012, 0))
cord += [ball(knot, (0.026, 0.02, 0.022), trim, detail=14)]
for way, length in ((1, 0.17), (-1, 0.13)):
    end = Vector((way * 0.055, on.front(way * 0.05, 0.65).y - 0.05, 0.735 - length))
    cord += [rope([knot, knot + Vector((way * 0.025, -0.012, -0.04)), end], 0.0115, trim, steps=6), fluff(end + Vector((0, 0, -0.018)), 0.024, trim, 36, 3),
             rope([knot, knot + Vector((way * 0.05, -0.012, 0.028)), knot + Vector((way * 0.075, 0.0, -0.006)), knot + Vector((way * 0.03, -0.004, -0.012))], 0.0105, trim, steps=6)]
# patch pockets: a hankie in one, reading glasses in the other
for way in (1, -1):
    where = lambda x, y, z, grow=0.0: min(0.058 + grow - abs(x - way * 0.195), z - 0.572 + grow, 0.665 + grow - z) if y < 0 else -1
    body.append(boxwrap(patch(coat, robe, where, 0.014, 0.011, 1)))
    body.append(boxwrap(patch(coat, trim, lambda x, y, z: min(0.061 - abs(x - way * 0.195), z - 0.648, 0.674 - z) if y < 0 else -1, 0.022, 0.008, 1)))
    seam = [on_coat.front(way * 0.195 + x, z, 0.026) for x, z in ((-0.05, 0.64), (-0.05, 0.581), (0.05, 0.581), (0.05, 0.64))]
    body += [stitches([a, a.lerp(b, 0.5), b], trim, 0.011, 0.01, 0.0026) for a, b in zip(seam, seam[1:])]
at = on_coat.front(0.195, 0.67, 0.016)
body += [strand([at + Vector((x, 0, -0.02)), at + Vector((x * 1.3, -0.004, 0.02)), at + Vector((x * 1.9, -0.01, 0.045 - abs(x) * 0.3))], [0.02, 0.022, 0.004], cream, 8, 4, 0.5) for x in (-0.024, 0.0, 0.022)]
at = on_coat.front(-0.195, 0.675, 0.018)
body += [strand([at + Vector((x, 0, -0.01)), at + Vector((x, -0.002, 0.03)), at + Vector((x + 0.016, -0.004, 0.036)), at + Vector((x + 0.02, -0.004, 0.02))], [0.004] * 2, dark, 6, 4) for x in (-0.022, 0.012)]
body = part("Body", body)
part("Cord", cord, (0, 0, 0.74), body)  # a part of its own, or it would show through the quilt in bed

# --- head ---
EYES = Vector((0, 0.0, 1.45))
EYE = 0.073
LOOK = {"jaw": 1.08, "chin": 0.72, "drop": 0.004, "cheeks": 1.28, "nose": [((0, -0.254, -0.056), 0.028), ((0, -0.276, -0.064), 0.038)], "wings": 0.02, "old": 0.7, "ears": 1.0} if GRANNY else \
    {"jaw": 1.0, "chin": 1.05, "drop": 0.03, "cheeks": 1.05, "nose": [((0.003, -0.262, -0.045), 0.042), ((0.006, -0.298, -0.074), 0.056), ((0.004, -0.296, -0.092), 0.05)], "wings": 0.026, "old": 1.0, "ears": 1.45}

s = Sculpt((-0.33, -0.38, 1.13), (0.33, 0.24, 1.68), 0.0053)
cartoon_head(s, EYES, LOOK)
face = s.mesh(skin, 6200)
TIP = EYES.z + LOOK["nose"][-1][0][2]


def complexion(x, y, z):
    red = 0.0 if y > 0 else max(math.exp(-((abs(x) - 0.135) / 0.045) ** 2 - ((z - 1.363) / 0.034) ** 2) * 0.8, math.exp(-(math.hypot(x, z - TIP) / 0.05) ** 2) * (y < -0.23) * (0.6 if GRANNY else 1.2), 0.6 * min(1.0, max(0.0, (abs(x) - 0.21) * 30)))
    return (1 - 0.03 * red, 1 - 0.33 * red, 1 - 0.35 * red)


tint(face, complexion)
on = Surface(face)
head = [face]
# fringe around the back of the head, sideburns and what grows out of old ears
for way in (1, -1):
    for i in range(13):
        a, z = math.radians(100 + 6.3 * i), -0.02 - 0.02 * (i % 2)
        at = on.out((0, 0, 1.45), (way * math.sin(a), -math.cos(a), z), 0.002)
        out = 0.75 - 0.045 * i
        head.append(tuft(at + Vector((0, 0, 0.03)), (way * math.sin(a) * out, -math.cos(a) * out, -0.35 - 0.04 * i + 0.15 * (i % 3)), 0.085, 0.029, gray if i % 3 == 0 else hair, (way * 0.008, 0.01, -0.02), 6))
    for i in range(4):
        head.append(tuft(on.out((0, 0, 1.47), (way, -0.38 + 0.09 * i, 0.0), 0.003), (0, -0.15, -1), 0.11 - 0.012 * i, 0.017, hair if i % 2 else gray, (way * 0.006, -0.004, 0), 6))
    if not GRANNY:
        ear = on.out((0, 0, 1.415), (way, 0.03, 0), -0.006)
        head += [tuft(ear + Vector((0, -0.01, 0.012 * j - 0.01)), (way * 0.7, -0.75, 0.25 * j - 0.1), 0.045, 0.007, hair, (way * 0.006, 0, 0.008), 5) for j in range(4)]
if GRANNY:
    cream_ = material("FaceCream", (0.6, 0.86, 0.66), 0.45)  # it has to stay on for eight hours
    edge = lambda x, y, z: 0.012 * math.sin(math.atan2(z - 1.42, abs(x) + 0.001) * 9 + 1.5 * (x > 0))
    def creamy(x, y, z):
        if y > -0.02:
            return -1
        around_eyes = min(math.hypot(x - w * 0.088, z - 1.45) for w in (1, -1)) - EYE * 1.07
        around_mouth = math.hypot(x / 1.5, z - 1.292) - 0.042
        return min(around_eyes, around_mouth, 0.196 + edge(x, y, z) - abs(x) * 0.98, z - 1.235 - edge(x, y, z), -0.025 - y)
    head.append(patch(face, cream_, creamy, 0.002, 0.0075, 1))
    for way in (1, -1):
        ear = on.out((0, 0, 1.4), (way, 0.02, 0), 0.0)
        head += [ball(ear + Vector((way * 0.006, -0.01, -0.02)), 0.021, pearl, detail=14), ball(ear + Vector((way * 0.006, -0.012, -0.056)), 0.015, pearl, detail=12)]
head = part("Head", head, (0, 0, 1.2), body)

# mouths, and only one of them shows
tongue, teeth = material("Tongue", (0.86, 0.3, 0.32), 0.45), material("Teeth", (0.96, 0.93, 0.84), 0.35)
mats = (mouth, teeth, fold, tongue, gold)
paint = (lips, 0.008) if GRANNY else None
LINE = 1.293 if GRANNY else 1.258
MOUTHS = {"MouthSmile": mouth_of(on, mats, z=LINE, wide=0.06, opened=0.0, curve_=0.008 if GRANNY else -0.012, tilt=0.004, lips=paint),
          "MouthOh": mouth_oh(on, mats, z=LINE - 0.004, x=0.004, size=1.0 if GRANNY else 0.92, lips=paint),
          "MouthWorry": mouth_worry(on, mats, z=LINE, x=0.004, wide=0.056, lips=paint)}
grit = lambda q: 0.024 * max(0.0, 1 - (q / 0.082) ** 4) ** 0.5
bend = lambda q: LINE - 0.004 - 0.016 * (q / 0.082) ** 2
row = [decal(on, -0.081, 0.081, lambda q: bend(q) - grit(q), lambda q: bend(q) + grit(q), mouth, 0.0015)]
for i in range(6):  # clenched, and one of them is not his
    a = -0.074 + 0.0247 * i
    for up in (1, -1):
        row.append(decal(on, a + 0.0012, a + 0.0235, lambda q: bend(q) + min(0.001 * up, up * (grit(q) - 0.002)), lambda q: bend(q) + max(0.001 * up, up * (grit(q) - 0.002)), gold if (i, up) == (4, 1) and not GRANNY else teeth, 0.0035, 6, 2))
row += [strand([on.front(q, bend(q) + up * grit(q), 0.0025) for q in [0.0819 * math.sin(math.pi / 2 * (j / 8 - 1)) for j in range(17)]], [0.003, 0.0062, 0.003], lips if GRANNY else fold, 7, 2) for up in (1, -1)]
MOUTHS["MouthGrit"] = row
for name, pieces in MOUTHS.items():
    part(name, pieces, (0, -0.2, LINE), head)
if not GRANNY:  # a moustache of thick locks, which flutters when he snores
    locks = []
    for way in (1, -1):
        for i in range(8):
            t = i / 7
            path = [on.front(way * 0.006, 1.32 - 0.014 * t, 0.014 + 0.012 * (1 - t)), on.front(way * (0.062 + 0.01 * t), 1.318 - 0.03 * t, 0.034 - 0.008 * t),
                    on.front(way * (0.142 - 0.035 * t), 1.292 - 0.03 * t, 0.024), on.front(way * (0.198 - 0.078 * t), 1.305 - 0.068 * t, 0.03 + 0.008 * t) + Vector((0, 0, 0.012 * (1 - t)))]
            locks.append(strand(path, [0.012, 0.0245, 0.019, 0.004], gray if i % 3 == 1 else hair, 8, 5, 0.85))
    part("Moustache", locks, (0, -0.2, 1.335), head)
shade_ = material("LidBlue", (0.5, 0.62, 0.9), 0.5) if GRANNY else skin
for way, side in SIDES:
    at = EYES + Vector((way * 0.086, -0.152, 0))
    part("Eye" + side, [eye(at, EYE * (0.9 if UPPER > 0.5 else 1), eyes, iris, ink, shine, (0, 0))], at, head)
    dome = [lid(at, EYE * 1.075, shade_, fold)]
    if GRANNY:
        for a in (30, 52, 72):
            out = Vector((way * math.sin(math.radians(a)), -math.cos(math.radians(a)), 0))
            foot = at + out * EYE * 1.08
            dome.append(strand([foot, foot + out * 0.012 + Vector((0, 0, -0.002)), foot + out * 0.019 + Vector((way * 0.004, 0, 0.01))], [0.0042, 0.0034, 0.0008], ink, 6, 3))
    dome, under = join(dome), lid(at, EYE * 1.065, skin, fold)
    dome.data.transform(Matrix.Translation(at) @ Euler((UPPER, way * -0.14, 0)).to_matrix().to_4x4() @ Matrix.Translation(-at))
    under.data.transform(Matrix.Translation(at) @ Euler((math.pi + UNDER, 0, 0)).to_matrix().to_4x4() @ Matrix.Translation(-at))
    part("Lid" + side, [dome], at, head)
    part("Under" + side, [under], at, head)
    arch = (0.0, 0.026, 0.004) if GRANNY else (0.0, 0.02, -0.004)
    thick = 0.62 if GRANNY else 1.15
    brow = [on.front(way * x, 1.523 + z + d, 0.022) for x, z, d in ((0.026, arch[0], INNER), (0.09, arch[1], (INNER + OUTER) / 2), (0.162, arch[2], OUTER))]
    bushy = [strand(brow, [0.016 * thick, 0.022 * thick, 0.008], hair, 8, 5, 0.85)]
    if not GRANNY:
        bushy += [tuft(on.front(way * (0.035 + 0.02 * i), 1.524 + INNER + (OUTER - INNER) * i / 6 + 0.02 * math.sin(i * 0.55), 0.03), (way * (0.35 + 0.14 * i), -0.6, 0.42 - 0.1 * i), 0.058, 0.0145, gray if i % 3 == 1 else hair, (way * 0.01, 0, -0.014), 6) for i in range(7)]
    part("Brow" + side, bushy, brow[1], head)
# small round glasses low on the nose
rims = []
low_ = on.front(0, 1.392).y - 0.012
for way in (1, -1):
    middle = Vector((way * 0.078, low_ + 0.012, 1.386))
    ring_ = [middle + Vector((math.cos(a) * 0.05, 0.35 * (abs(way * 0.078 + math.cos(a) * 0.05) - 0.078) * 0.9, math.sin(a) * 0.037)) for a in [math.tau * i / 20 for i in range(21)]]
    rims += [strand(ring_, [0.0055] * 2, gold, 7, 1), strand([middle + Vector((way * 0.05, 0.015, 0.004)), (way * 0.225, -0.15, 1.425), (way * 0.24, 0.0, 1.462), (way * 0.244, 0.04, 1.45)], [0.005] * 2, gold, 6, 5)]
rims.append(strand([(-0.029, low_ + 0.008, 1.392), (0, low_, 1.404), (0.029, low_ + 0.008, 1.392)], [0.0055] * 2, gold, 7, 4))
part("Glasses", rims, (0, -0.3, 1.39), head)

# --- floppy nightcap with folds and a woolly bobble ---
if GRANNY:
    c = Sculpt((-0.31, -0.29, 1.4), (0.31, 0.33, 1.83), 0.0075)
    c.add(c.ellipse((0, 0.045, 1.55), (0.236, 0.215, 0.17)))
    for i in range(17):  # soft curls all round
        a = math.radians(-118 + 236 * i / 16 + 180)
        c.add(c.ellipse((math.sin(a) * 0.222, 0.035 - math.cos(a) * 0.2, 1.545 - 0.035 * (i % 2)), (0.052, 0.052, 0.056)), 0.018)
    pieces = [c.mesh(gray, 3200)]
    for y, z in ((-0.13, 1.655), (-0.02, 1.715), (0.105, 1.69), (0.2, 1.6)):
        for i in range(3):
            x = (i - 1) * 0.125
            at = Vector((x, y + 0.03 * abs(i - 1), z - 0.035 * abs(i - 1)))
            tilt = (i - 1) * 24
            roll = Matrix.Translation(at) @ Euler((0, math.radians(90 + tilt), 0)).to_matrix().to_4x4()
            tube_ = lathe([(0.03, -0.052), (0.042, -0.05), (0.042, 0.05), (0.03, 0.052), (0.028, 0.04), (0.028, -0.04), (0.03, -0.052)], curler, 18, (0, 0, 0))
            tube_.data.transform(roll)
            wrap = lathe([(0.043, -0.034), (0.049, -0.02), (0.05, 0.0), (0.049, 0.02), (0.043, 0.034)], hair, 18, (0, 0, 0))
            wrap.data.transform(roll)
            pieces += [tube_, wrap]
    part("Cap", pieces, (0, 0, 1.55), bpy.data.objects["Head"])
else:
    c = Sculpt((-0.27, -0.25, 1.556), (0.4, 0.28, 1.85), 0.0075)
    c.add(c.line([(0, 0.02, 1.56), (0.005, 0.03, 1.62), (0.035, 0.04, 1.69), (0.12, 0.05, 1.735), (0.22, 0.055, 1.715), (0.285, 0.055, 1.64), (0.295, 0.055, 1.58)], [0.192, 0.172, 0.12, 0.082, 0.058, 0.04, 0.028]))
    for points in ([(0.16, -0.09, 1.61), (0.07, -0.12, 1.67), (-0.03, -0.09, 1.7)], [(0.17, 0.02, 1.66), (0.12, -0.06, 1.7), (0.03, -0.06, 1.75)], [(-0.17, -0.08, 1.58), (-0.06, -0.16, 1.62), (0.06, -0.155, 1.61)], [(0.16, 0.13, 1.63), (0.05, 0.16, 1.66), (-0.05, 0.12, 1.69)]):
        c.fold(points, 0.013, 0.013)
    cap = c.mesh(blue, 2600)
    stripes(cap, white, 0.06, slant=(0.9, 0, 0))
    cuff = lathe(band(0.226, 1.545, 1.618, 0.16), white, 120, (0, 0.014, 0), (1, 0.97, 1), ribs=30, depth=0.012, turn=(3, 0, 0))
    part("Cap", [boxwrap(cap), boxwrap(cuff), fluff((0.295, 0.055, 1.545), 0.055, white, 120)], (0, 0, 1.55), bpy.data.objects["Head"])
    bpy.data.objects["Cap"].location.z += 0.018


# --- legs in pajama trousers, bunny slippers ---
for s, side in SIDES:
    x = s * 0.12
    c = Sculpt((x - 0.19, -0.17, 0.06), (x + 0.19, 0.17, 0.82), 0.0078)
    c.add(c.line([(s * 0.115, 0, 0.7), (x, 0, 0.4), (x, 0.006, 0.12)], [0.12, 0.103, 0.112]))
    c.wrinkles((x, 0, 0.34), (x, 0, 0.1), 0.016, 2.8, 1.5, 4 + s)
    c.wrinkles((x, 0, 0.6), (x, 0, 0.3), 0.009, 2.5, 2.2, 6 + s)
    leg = c.mesh(blue, 1900)
    stripes(leg, white, BAND)
    part("Leg" + side, [boxwrap(leg), boxwrap(lathe(band(0.13, 0.085, 0.13, 0.08), white, 40, (x, 0.006, 0)))], (s * 0.115, 0, 0.62))
    pieces = []
    b = Sculpt((x - 0.13, -0.25, 0.012), (x + 0.13, 0.13, 0.16), 0.0062)
    b.add(b.ellipse((x, -0.04, 0.05), (0.086, 0.13, 0.05)))
    b.add(b.ellipse((x, -0.125, 0.07), (0.085, 0.08, 0.062)), 0.03)
    b.field -= 0.0035 * np.sin(b.at[0] * 210 + 2 * np.sin(b.at[1] * 60)) * np.sin(b.at[1] * 190 + 2 * np.sin(b.at[2] * 80))
    b.field = np.maximum(b.field, 0.022 - b.at[2])
    pieces.append(b.mesh(pink, 1300))
    outline = [(x + math.sin(a) * (0.09 - 0.006 * math.cos(a)), -0.052 - math.cos(a) * 0.152) for a in [math.tau * i / 32 for i in range(32)]]
    pieces.append(shape([(px, py, z) for z in (0.0, 0.024) for px, py in outline], [tuple(range(32)), tuple(range(32, 64))] + [(i, (i + 1) % 32, 32 + (i + 1) % 32, 32 + i) for i in range(32)], sole))
    pieces.append(stitches([(px, py, 0.026) for px, py in outline + outline[:1]], cream, 0.011, 0.01, 0.0028))
    for e in (-1, 1):  # one ear stands, one flops
        droop = 0.05 if e == s else 0.0
        ear = [(x + e * 0.035, -0.11, 0.115), (x + e * 0.05, -0.1, 0.165), (x + e * (0.062 + droop), -0.095 - droop * 0.4, 0.205 - droop), (x + e * (0.064 + droop * 1.4), -0.095 - droop * 0.7, 0.228 - droop * 2)]
        pieces += [strand(ear, [0.016, 0.024, 0.024, 0.008], pink, 8, 5, 0.5), strand([Vector(p) + Vector((0, -0.0085, 0)) for p in ear], [0.006, 0.015, 0.015, 0.003], rose, 8, 5, 0.4)]
        pieces += [ball((x + e * 0.031, -0.193, 0.094), 0.0105, ink, detail=12), ball((x + e * 0.029, -0.202, 0.098), 0.003, shine, detail=8), ball((x + e * 0.016, -0.204, 0.062), (0.02, 0.014, 0.0155), cream, detail=12)]
    pieces += [ball((x, -0.215, 0.077), (0.01, 0.007, 0.0075), rose, detail=12), fluff((x, 0.098, 0.075), 0.03, cream, 50, 2)]
    pieces += [box((x + e * 0.0075, -0.212, 0.042), (0.013, 0.007, 0.02), cream) for e in (-1, 1)]
    part("Foot" + side, pieces, (x, 0, 0.1), bpy.data.objects["Leg" + side])


def big_hand(palm, fingers, thumb, mat=skin):
    """Palm, bent fingers and a thumb, given as lists of points."""
    low = [min(p[i] for f in fingers + [thumb, palm] for p in f) - 0.075 for i in range(3)]
    high = [max(p[i] for f in fingers + [thumb, palm] for p in f) + 0.075 for i in range(3)]
    h = Sculpt(low, high, 0.0042)
    h.add(h.line(palm, [0.036, 0.047, 0.045]))
    for f in fingers:
        h.add(h.line(f, [0.02, 0.0195, 0.0185, 0.0165]), 0.007)
    h.add(h.line(thumb, [0.025, 0.0215, 0.0185]), 0.012)
    return h.mesh(mat, 1700)


# --- left arm hangs ---
c = Sculpt((0.08, -0.17, 0.74), (0.42, 0.13, 1.26), 0.0068)
c.add(c.line([(0.17, 0, 1.12), (0.245, 0, 1.03), (0.29, -0.005, 0.93), (0.315, -0.03, 0.83)], [0.094, 0.086, 0.083, 0.096]))
c.wrinkles((0.24, 0, 1.03), (0.315, -0.03, 0.83), 0.013, 2.6, 1.6, 3)
sleeve = boxwrap(c.mesh(robe, 1500))
V = lambda *p: Vector(p)
wrist = V(0.32, -0.035, 0.8)
inner = boxwrap(lathe(band(0.076, -0.04, 0.012, 0.05), white, 40, wrist, turn=(-10, -8, 0)))
turned = boxwrap(lathe(band(0.108, -0.005, 0.045, 0.07), trim, 40, wrist, turn=(-10, -8, 0)))
hand = big_hand([wrist, V(0.325, -0.045, 0.745), V(0.327, -0.05, 0.715)],
                [[V(0.329, -0.092 + i * 0.03, 0.705), V(0.334, -0.098 + i * 0.031, 0.665), V(0.324, -0.102 + i * 0.031, 0.632 - 0.006 * (i in (1, 2))), V(0.304, -0.104 + i * 0.031, 0.614 - 0.008 * (i in (1, 2)))] for i in range(4)],
                [V(0.31, -0.08, 0.745), V(0.288, -0.112, 0.715), V(0.28, -0.12, 0.682)])
part("ArmL", [sleeve, inner, turned, hand], (0.2, 0, 1.12))

# --- right arm holds the flashlight out in front ---
c = Sculpt((-0.4, -0.36, 0.9), (-0.08, 0.13, 1.24), 0.0068)
c.add(c.line([(-0.17, 0, 1.12), (-0.25, -0.03, 1.045), (-0.262, -0.12, 1.02), (-0.25, -0.225, 1.03)], [0.094, 0.087, 0.083, 0.095]))
c.wrinkles((-0.255, -0.03, 1.03), (-0.25, -0.24, 1.03), 0.012, 2.4, 1.6, 5)
c.fold([(-0.25, -0.2, 0.94), (-0.25, -0.13, 0.93)], 0.012, 0.02)
sleeve = boxwrap(c.mesh(robe, 1500))
inner = boxwrap(lathe(band(0.074, -0.01, 0.045, 0.05), white, 40, (-0.25, -0.27, 1.035), turn=(90, 0, 0)))
turned = boxwrap(lathe(band(0.107, -0.02, 0.03, 0.07), trim, 40, (-0.25, -0.23, 1.032), turn=(90, 0, 0)))
curl = []
for i in range(4):  # fingers around the handle
    y = -0.415 + 0.031 * i
    curl.append([V(-0.297, y, 1.03), V(-0.29, y - 0.002, 0.999), V(-0.262, y - 0.003, 0.989), V(-0.228, y - 0.002, 1.005)])
hand = big_hand([V(-0.255, -0.29, 1.035), V(-0.277, -0.345, 1.035), V(-0.282, -0.385, 1.035)], curl, [V(-0.262, -0.335, 1.07), V(-0.243, -0.375, 1.09), V(-0.238, -0.415, 1.088)])
AXIS = (90, 0, 0)
torch = [lathe([(0.02, 0.27), (0.029, 0.275), (0.031, 0.285), (0.031, 0.42), (0.034, 0.43), (0.034, 0.44), (0.046, 0.468), (0.052, 0.47)], red, 40, (-0.25, 0, 1.045), turn=AXIS),
         lathe([(0.044, 0.464), (0.057, 0.466), (0.06, 0.474), (0.06, 0.492), (0.057, 0.502), (0.05, 0.503), (0.048, 0.49)], steel, 40, (-0.25, 0, 1.045), turn=AXIS),
         lathe([(0.049, 0.485), (0.049, 0.494), (0.03, 0.5), (0.002, 0.502)], glass, 32, (-0.25, 0, 1.045), turn=AXIS),
         lathe([(0.022, 0.262), (0.032, 0.264), (0.033, 0.28), (0.03, 0.285)], steel, 32, (-0.25, 0, 1.045), turn=AXIS), box((-0.25, -0.445, 1.084), (0.013, 0.024, 0.012), steel)]
for i in range(10):
    a = math.tau * i / 10
    torch.append(strand([(-0.25 + math.sin(a) * 0.0315, y, 1.045 + math.cos(a) * 0.0315) for y in (-0.29, -0.415)], [0.003] * 2, red, 5, 1))
part("ArmR", [sleeve, inner, turned, hand] + torch, (-0.2, 0, 1.12))

settle({"Body": 13500, "Head": 12000, "EyeL": 900, "EyeR": 900, "LidL": 420, "LidR": 420, "BrowL": 1500, "BrowR": 1500, "ArmL": 3400, "ArmR": 4200, "LegL": 2000, "LegR": 2000, "FootL": 3000, "FootR": 3000, "Glasses": 1500, "Cord": 1700, "MouthSmile": 500, "MouthOh": 700, "MouthWorry": 500, "MouthGrit": 1300} | ({} if GRANNY else {"Moustache": 1500}))
shade_corners(skip=("Lid", "Mouth"))
for s, side in SIDES:
    split("Leg" + side, "Shin" + side, (s * 0.12, 0, 0.37), (0, 0, -1), 0.099, blue)
split("ArmL", "ForeL", (0.29, -0.005, 0.93), (0.06, -0.02, -0.2), 0.079, robe)
count()
save(OUT)
SHOWN = {"asleep": "MouthOh", "awake": "MouthOh", "angry": "MouthGrit"}.get(MOOD, "MouthSmile")
for name in MOUTHS:
    bpy.data.objects[name].hide_render = name != SHOWN
if not MOOD:
    preview(PICTURE, (0, 0, 0.92), 3.9, 28, 0.35)
    shots(PICTURE, [("face", (0.02, 0, 1.47), 1.8, 20, 0.05), ("rear", (0, 0, 0.92), 3.9, 205, 0.4), ("low", (0, 0, 0.55), 2.6, -30, 0.35)])
