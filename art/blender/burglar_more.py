"""What the burglars from the shop wear: more parts named Hat_*, Face_* and Back_* for the burglar of burglar.py.

Same places as in burglar.py. Everything on the head is modeled large and made smaller at the end, like the head itself.
"""
import os
import random
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from clay import *
from people import *
from burglar_body import *
from burglar_faces import skull, EYE, EYE_AT
from mathutils import Matrix, Vector
import numpy as np

OUT, PICTURE = sys.argv[sys.argv.index("--") + 1:][:2]
reset()
rng = random.Random(4)
night = cloth(material("NightKnit", (0.09, 0.07, 0.13), 0.95), "knit", 0.8)
rose = material("EarPink", (0.93, 0.5, 0.56), 0.8)
cream = material("CreamKnit", (0.95, 0.91, 0.82), 0.9)
red = cloth(material("BandanaRed", (0.78, 0.1, 0.1), 0.9), "weave", 0.3)
white = material("SnowHair", (0.93, 0.92, 0.9), 0.75)
silver = material("SilverHair", (0.8, 0.8, 0.83), 0.75)
brown = material("BeardBrown", (0.09, 0.055, 0.04), 0.85)
brown_light = material("BeardLight", (0.17, 0.1, 0.07), 0.85)
gold = material("Gold", (1.0, 0.74, 0.22), 0.28, 0.75)
teal = material("PlumeTeal", (0.1, 0.62, 0.62), 0.7)
magenta = material("PlumePink", (0.85, 0.16, 0.45), 0.7)
gem = material("GemRed", (0.85, 0.08, 0.12), 0.1)
curler = material("CurlerPink", (0.96, 0.48, 0.66), 0.5)
curler_teal = material("CurlerMint", (0.45, 0.82, 0.74), 0.5)
lilac = material("HairLilac", (0.62, 0.58, 0.7), 0.8)
lilac_light = material("HairLilacLight", (0.76, 0.72, 0.84), 0.8)
wood = material("LadderWood", (0.62, 0.38, 0.18), 0.7)
paint = material("LadderRed", (0.8, 0.16, 0.13), 0.5)
twine = material("Twine", (0.86, 0.74, 0.5), 0.95)
leather = material("BagPlum", (0.42, 0.12, 0.24), 0.5)
shine = material("Shine", (1, 1, 1), 0.2, emission=0.8)

HEAD, BODY = [], []
on_top = Surface(jumper(None, 3200))
bpy.data.objects.remove(bpy.context.object)
STRAP = [on_top.front(x, z, 0.012, -1) for x, z in ((0.0, 0.66), (0.02, 0.74), (0.05, 0.82))] + strap(on_top) + [(-0.1, 0.26, 0.56)]


def wear(name, pieces, on=HEAD):
    on.append(part(name, pieces))


def around(a, r, z):
    """A spot on a ring round the head: a = 0 is the front, positive is their left."""
    return Vector((math.sin(a) * r, 0.012 - math.cos(a) * r * 0.95, z))


crown = [(0.24, 1.47), (0.256, 1.5), (0.256, 1.545), (0.244, 1.59), (0.214, 1.638), (0.17, 1.675), (0.112, 1.702), (0.05, 1.716), (0.008, 1.718)]

# --- cat ears on a knitted hood ---
hood = lathe([(r, z, 1 - i / 9) for i, (r, z) in enumerate(crown)], night, 96, (0, 0.012, 0), (1, 0.95, 1), ribs=24, depth=0.009)
cat = [hood, lathe(band(0.262, 1.462, 1.51, 0.215), cream, 96, (0, 0.012, 0), (1, 0.95, 1), ribs=32, depth=0.012)]
for s in (-1, 1):
    base, tip = Vector((s * 0.145, -0.01, 1.6)), Vector((s * 0.215, -0.025, 1.845))
    cat.append(strand([base, base.lerp(tip, 0.5) + Vector((s * 0.012, 0, 0)), base.lerp(tip, 0.85), tip], [0.098, 0.066, 0.026, 0.008], night, 20, 5, 0.5))
    front = Vector((0, -0.04, 0.006))
    cat.append(strand([base + front, base.lerp(tip, 0.5) + front * 0.85 + Vector((s * 0.01, 0, 0)), base.lerp(tip, 0.82) + front * 0.4], [0.06, 0.04, 0.012], rose, 16, 5, 0.32))
wear("Hat_cat", cat)

# --- bandana with a knot at the side ---
wrap_ = lathe([(0.246, 1.476), (0.26, 1.49), (0.258, 1.545), (0.244, 1.59), (0.212, 1.638), (0.168, 1.672), (0.11, 1.699), (0.05, 1.712), (0.008, 1.714)], red, 96, (0, 0.012, 0), (1, 0.95, 1))
tough = [wrap_, lathe(band(0.266, 1.476, 1.528, 0.22), red, 72, (0, 0.012, 0), (1, 0.95, 1))]
on = Surface(wrap_)
for ring_, dots, r in ((1.565, 11, 0.017), (1.622, 8, 0.016), (1.675, 5, 0.013)):
    for i in range(dots):
        a = math.tau * (i + (0.5 if dots == 8 else 0)) / dots
        out = Vector((math.sin(a), -math.cos(a), 0.35 if ring_ < 1.6 else 0.9)).normalized()
        spot = on.out((0, 0.012, ring_ - 0.06), out, 0.002)
        dot = ball((0, 0, 0), (r, r, 0.004), cream, detail=12)
        dot.rotation_euler = out.to_track_quat("Z", "Y").to_euler()
        dot.location = spot
        tough.append(dot)
knot = around(math.radians(118), 0.272, 1.5)
tough.append(ball(knot, (0.036, 0.034, 0.032), red, detail=16))
for dz, dy in ((-0.12, 0.09), (-0.16, 0.03)):
    tough.append(strand([knot, knot + Vector((0.045, dy * 0.6, dz * 0.35)), knot + Vector((0.05, dy, dz))], [0.012, 0.034, 0.03], red, 12, 5, 0.22))
wear("Hat_bandana", tough)

# --- hair full of ideas ---
wild = [fuse([ball((0, 0.03, 1.555), (0.222, 0.215, 0.13))] + [ball(around(math.radians(a), 0.196, 1.572 - 0.0002 * a * a / 9), (0.075, 0.062, 0.05)) for a in range(-60, 61, 15)] + [ball(around(a, 0.2, 1.5), (0.075, 0.07, 0.085)) for a in [math.radians(60 + i * 30) for i in range(9)]], white, 0.013, 4, 1100)]
for i in range(210):
    a = math.radians(rng.uniform(48, 312)) if i % 3 else rng.uniform(0, math.tau)
    low = rng.uniform(1.42, 1.62) if i % 3 else rng.uniform(1.62, 1.68)
    r = 0.225 * math.sqrt(max(0.05, 1 - ((low - 1.47) / 0.23) ** 2))
    base = around(a, r, low)
    out = Vector((math.sin(a), -math.cos(a), rng.uniform(0.15, 1.1) + (low - 1.5) * 4)).normalized()
    length = rng.uniform(0.08, 0.17)
    side = Vector((rng.uniform(-0.05, 0.05), rng.uniform(-0.05, 0.05), rng.uniform(-0.02, 0.05)))
    wild.append(strand([base, base + out * length * 0.5 + side * 0.4, base + out * length + side], [0.022, 0.017, 0.003], white if i % 4 else silver, 6, 3))
pencil = around(math.radians(98), 0.262, 1.47)
wild += [strand([pencil + Vector((0, -0.14, -0.035)), pencil + Vector((0, 0.08, 0.02))], [0.0105] * 2, gold, 8, 1), strand([pencil + Vector((0, -0.14, -0.035)), pencil + Vector((0, -0.17, -0.0425))], [0.0105, 0.001], cream, 8, 1), ball(pencil + Vector((0, 0.088, 0.022)), 0.012, curler, detail=10)]
for i in range(26):  # combed up from the forehead, more or less
    a = math.radians(-52 + 104 * (i % 13) / 12 + rng.uniform(-3, 3))
    z = 1.55 + 0.042 * (i // 13)
    base = around(a, 0.262 - 0.012 * (i // 13), z)
    out = Vector((math.sin(a), -math.cos(a), 0))
    wild.append(strand([base - out * 0.02, base + out * 0.006 + Vector((0, 0, 0.045)), base + out * rng.uniform(0.0, 0.03) + Vector((rng.uniform(-0.02, 0.02), 0, rng.uniform(0.085, 0.12)))], [0.02, 0.021, 0.003], silver if i % 5 == 2 else white, 6, 3))
wear("Hat_wild", wild)

# --- circus feathers ---
star = [lathe(band(0.262, 1.505, 1.55, 0.225), gold, 72, (0, 0.012, 0), (1, 0.95, 1))]
star += [ball(around(math.radians(-60 + i * 20), 0.268, 1.528), 0.012, magenta if i % 2 else teal, detail=10) for i in range(7) if i != 3]
star += [ball(around(0, 0.268, 1.545), (0.036, 0.016, 0.044), gold, detail=20), ball(around(0, 0.28, 1.545), (0.025, 0.014, 0.031), gem, detail=16)]
for lean, tall, mat, other in ((0, 0.44, magenta, gold), (-0.42, 0.35, teal, cream), (0.42, 0.35, teal, cream)):
    foot = around(0, 0.245, 1.55)
    stem = curve([foot, foot + Vector((lean * 0.18, -0.01, tall * 0.45)), foot + Vector((lean * 0.42, 0.03, tall * 0.85)), foot + Vector((lean * 0.62, 0.12, tall))], 8)
    star.append(strand(stem, [0.0065, 0.003], cream, 6, 1))
    steps = len(stem)
    for i in range(1, steps):
        t = i / (steps - 1)
        along = (stem[min(i + 1, steps - 1)] - stem[i - 1]).normalized()
        for w in (-1, 1):
            across = Vector((w, 0.12 * w, 0)) + along * 0.8
            size = 0.085 * math.sin(0.35 + t * 2.45)
            star.append(tuft(stem[i], across, size, 0.017, mat if i % 4 else other, (0, 0.01, -0.012), 5))
wear("Hat_plume", star)

# --- curlers in grey hair ---
rolls = [fuse([ball((0, 0.02, 1.54), (0.238, 0.225, 0.145)), ball((0, -0.12, 1.6), (0.16, 0.1, 0.07))] + [ball(around(a, 0.21, 1.46), (0.062, 0.062, 0.08)) for a in [math.radians(75 + i * 30) for i in range(8)]], lilac, 0.013, 4, 1200)]


def roll(at, along, up, mat):
    """A curler with hair wound round it."""
    along, up = Vector(along).normalized(), Vector(up).normalized()
    at = Vector(at)
    a, b = at - along * 0.05, at + along * 0.05
    out = [strand([a, b], [0.031] * 2, lilac_light, 14, 1)]
    out += [strand([p - along * 0.007 * s, p + along * 0.011 * s], [0.037] * 2, mat, 14, 1) for p, s in ((a, -1), (b, 1))]
    return out + [strand([a + up * 0.032, at + up * 0.035, b + up * 0.032], [0.0045] * 2, mat, 6, 2)]


for i, x in enumerate((-0.12, 0.0, 0.12)):
    rolls += roll((x, -0.17 + abs(x) * 0.45, 1.632 - abs(x) * 0.25), (1, abs(x) * 0, -x * 1.4), (0, -0.5, 1), curler if i % 2 == 0 else curler_teal)
    rolls += roll((x, -0.05, 1.692 - abs(x) * 0.38), (1, 0, -x * 2.6), (0, 0, 1), curler if i % 2 else curler_teal)
    rolls += roll((x, 0.09, 1.675 - abs(x) * 0.38), (1, 0, -x * 2.6), (0, 0.4, 1), curler if i % 2 == 0 else curler_teal)
for s in (-1, 1):
    rolls += roll((s * 0.238, 0.0, 1.53), (0, 1, 0), (s, 0, 0.2), curler) + roll((s * 0.226, 0.03, 1.44), (0, 1, 0), (s, 0, 0), curler_teal)
for i in range(13):  # combed over the top
    x = -0.21 + 0.035 * i
    side = math.sqrt(max(0.0, 1 - (x / 0.243) ** 2))
    rolls.append(strand([(x, 0.02 + math.cos(b) * 0.226 * side, 1.545 + math.sin(b) * 0.148 * side) for b in [math.radians(-6 + 21 * k) for k in range(8)]], [0.012, 0.021, 0.021, 0.021, 0.012], lilac_light if i % 3 == 1 else lilac, 7, 3))
wear("Hat_curlers", rolls)

# --- a beard to be proud of ---
chin = Surface(skull("muscle", None, 4500, False, False))
bpy.data.objects.remove(bpy.context.object)
out = lambda a, z, lift: chin.out((0, 0, z), (math.sin(a), -math.cos(a), 0), lift)
hairs = [fuse([ball(out(a, 1.27 - 0.045 * math.cos(a), -0.022), (0.056, 0.05, 0.075)) for a in [math.radians(-88 + i * 11) for i in range(17)]] + [ball((0, -0.15, 1.165), (0.13, 0.075, 0.06))], brown, 0.011, 4, 1500)]
for i in range(85):
    a = math.radians(rng.uniform(-84, 84))
    z = rng.uniform(1.16, 1.3)
    base = out(a, z, 0.014)
    down = Vector((math.sin(a) * 0.35 + rng.uniform(-0.2, 0.2), -0.35 * math.cos(a), -1)).normalized()
    hairs.append(strand([base, base + down * 0.05 + Vector((0, -0.012 * math.cos(a), 0)), base + down * rng.uniform(0.08, 0.125)], [0.019, 0.017, 0.003], brown_light if i % 4 == 0 else brown, 6, 3))
for s in (-1, 1):
    for k in range(4):
        hairs.append(strand([(s * 0.006, -0.292, 1.3 - k * 0.007), (s * 0.055, -0.296, 1.292 - k * 0.012), (s * 0.11, -0.262, 1.262 - k * 0.013), (s * 0.13, -0.235, 1.225 - k * 0.008)], [0.012, 0.017, 0.013, 0.003], brown_light if k == 1 else brown, 8, 4))
wear("Face_beard", hairs)

# --- reading glasses ---
rims = []
for s in (-1, 1):
    middle = Vector((s * 0.093, 0, 1.392))
    edge = [Vector((middle.x + math.cos(a) * 0.076, 0, middle.z + math.sin(a) * 0.076)) for a in [math.tau * i / 28 for i in range(29)]]
    for p in edge:
        p.y = -0.298 + 1.21 * p.x ** 2
    rims.append(strand(edge, [0.0068] * 2, gold, 8, 1))
    rims.append(strand([Vector((s * 0.169, -0.262, 1.4)), Vector((s * 0.243, -0.15, 1.405)), Vector((s * 0.262, 0.0, 1.402)), Vector((s * 0.258, 0.06, 1.37))], [0.006] * 4, gold, 8, 5))
    rims.append(strand([Vector((s * 0.093 - 0.045, -0.302 + 1.21 * (s * 0.093 - 0.045) ** 2, 1.418)), Vector((s * 0.093 - 0.025, -0.302 + 1.21 * (s * 0.093 - 0.025) ** 2, 1.44))], [0.0045] * 2, shine, 6, 1))
rims.append(strand([(-0.02, -0.296, 1.4), (0, -0.306, 1.412), (0.02, -0.296, 1.4)], [0.0065] * 3, gold, 8, 4))
wear("Face_specs", rims)

# --- tail ---
path = curve([(0, 0.16, 0.6), (0.02, 0.29, 0.52), (0.09, 0.42, 0.6), (0.13, 0.44, 0.78), (0.06, 0.41, 0.93), (-0.03, 0.42, 1.02), (0.0, 0.45, 1.1)], 7)
cut = int(len(path) * 0.84)
tail = [strand(path[:cut + 1], [0.032, 0.035, 0.035], night, 16, 1), strand(path[cut:], [0.036, 0.035, 0.008], cream, 16, 1)]
for piece in tail:
    piece.location += BACK
wear("Back_tail", tail, BODY)

# --- ladder on a rope ---
lean = Matrix.Translation((0, 0.265, 0.92)) @ Matrix.Rotation(math.radians(24), 4, "Y")
rungs = []
for s in (-1, 1):
    rungs += [strand([lean @ Vector((s * 0.085, dy, -0.5)), lean @ Vector((s * 0.085, dy, 0.5))], [0.018] * 2, wood, 8, 1) for dy in (0, 0.048)]
    rungs += [strand([lean @ Vector((s * 0.085, 0.024, z)), lean @ Vector((s * 0.085, 0.024, z + 0.055))], [0.034] * 2, paint, 10, 1) for z in (-0.53, 0.475)]
for i in range(8):
    rungs.append(strand([lean @ Vector((-0.085, 0.024 * (i % 2) * 2, -0.41 + i * 0.117)), lean @ Vector((0.085, 0.024 * (i % 2) * 2, -0.41 + i * 0.117))], [0.0125] * 2, wood, 8, 1))
for piece in rungs:
    piece.location += BACK
rungs.append(rope(STRAP, 0.0125, twine))
wear("Back_ladder", rungs, BODY)

# --- handbag, heavier than it looks ---
bag = [fuse([ball((-0.05, 0.3, 0.68), (0.17, 0.075, 0.12)), ball((-0.05, 0.3, 0.64), (0.18, 0.085, 0.09))], leather, 0.011, 4, 1200)]
bag += [strand([(-0.205, 0.3, 0.765), (-0.05, 0.3, 0.797), (0.105, 0.3, 0.765)], [0.017] * 3, gold, 10, 6), ball((-0.066, 0.3, 0.822), 0.018, gold, detail=14), ball((-0.034, 0.3, 0.822), 0.018, gold, detail=14)]
bag += [strand([(-0.17, 0.3, 0.77), (-0.14, 0.31, 0.88), (-0.05, 0.31, 0.92), (0.04, 0.31, 0.88), (0.07, 0.3, 0.77)], [0.011] * 5, leather, 8, 6)]
flower = Vector((0.03, 0.385, 0.67))
bag += [ball(flower + Vector((math.sin(a) * 0.026, 0, math.cos(a) * 0.026)), (0.018, 0.008, 0.018), curler, detail=10) for a in [math.tau * i / 5 for i in range(5)]] + [ball(flower + Vector((0, 0.005, 0)), 0.012, gold, detail=10)]
for piece in bag:
    piece.location += BACK
bag.append(strand(STRAP[:-1] + [(-0.17, 0.325, 0.6)], [0.013] * 2, leather, 8, 5, 0.4))
wear("Back_handbag", bag, BODY)

# --- Rollo's baker's hat, risen a little too much on one side ---
flour = cloth(material("ChefWhite", (0.95, 0.93, 0.89), 0.95), "weave", 0.25)
puffs = [ball((0.03, 0.012, 1.79), (0.2, 0.19, 0.12))] + [ball((0.03 + math.sin(a) * 0.165, 0.012 + math.cos(a) * 0.155, 1.775 + 0.035 * math.sin(a + 0.4)), 0.1 + 0.014 * math.sin(3 * a)) for a in [math.tau * i / 8 for i in range(8)]]
wear("Hat_chef", [lathe([(0.246, 1.475), (0.258, 1.478), (0.262, 1.55), (0.262, 1.64), (0.25, 1.72), (0.17, 1.76)], flour, 96, (0, 0.012, 0), (1, 0.95, 1), ribs=16, depth=0.006),
                  fuse(puffs, flour, 0.012, 5, 2600), ball((0.26, -0.02, 1.86), (0.03, 0.03, 0.028), red, detail=16), strand([(0.262, -0.02, 1.88), (0.275, -0.01, 1.92), (0.3, 0.0, 1.935)], [0.004] * 3, brown, 6, 3)])

# --- Dot's glasses, thick as jam jars ---
jars = []
glass = material("JarGlass", (0.72, 0.88, 0.9), 0.15)
for s in (-1, 1):
    at = Vector((s * 0.097, -0.285, 1.4))
    jars += [ring(at, 0.086, 0.017, red, (90, 0, s * 10)), ring(at + Vector((s * 0.002, -0.014, 0)), 0.071, 0.005, glass, (90, 0, s * 10))]
    jars.append(strand([at + Vector((s * 0.085, 0.02, 0.01)), Vector((s * 0.25, -0.13, 1.41)), Vector((s * 0.265, 0.01, 1.402)), Vector((s * 0.258, 0.06, 1.37))], [0.011] * 4, red, 8, 5))
jars += [strand([(-0.025, -0.292, 1.412), (0, -0.304, 1.42), (0.025, -0.292, 1.412)], [0.012] * 3, red, 8, 4), ball((0.012, -0.306, 1.42), (0.017, 0.01, 0.022), cream, (0, 24, 0), 12)]
wear("Face_jars", jars)

# --- a rolling pin on a string, and overdue books ---
dough = material("PinWood", (0.8, 0.58, 0.34), 0.75)
tilt = Matrix.Translation((0, 0.285, 0.9)) @ Matrix.Rotation(math.radians(58), 4, "Y")
pin = [strand([tilt @ Vector((0, 0, a)), tilt @ Vector((0, 0, b))], [r] * 2, m, 16, 1) for a, b, r, m in ((-0.22, 0.22, 0.062, dough), (-0.27, 0.27, 0.021, dough), (-0.38, -0.26, 0.033, red), (0.26, 0.38, 0.033, red))]
for piece in pin:
    piece.location += BACK
wear("Back_pin", pin + [rope(STRAP, 0.0125, twine)], BODY)
paper = material("BookPaper", (0.94, 0.89, 0.76), 0.95)
pile = []
for i, (w, h, turn, tone) in enumerate(((0.3, 0.07, 4, (0.62, 0.17, 0.14)), (0.26, 0.052, -9, (0.16, 0.4, 0.42)), (0.28, 0.082, 7, (0.87, 0.6, 0.16)), (0.21, 0.045, -14, (0.36, 0.24, 0.5)), (0.25, 0.06, 5, (0.25, 0.42, 0.24)))):
    z = 0.6 + sum((0.07, 0.052, 0.082, 0.045, 0.06)[:i]) + h / 2
    at, cover = (0.006 * (-1) ** i, 0.3, z), material("Book%d" % i, tone, 0.8)
    pile += [box(at, (w * 0.95, 0.165, h * 0.72), paper, (0, 0, turn))]
    pile += [box((at[0], at[1], z + s * h * 0.42), (w, 0.185, h * 0.17), cover, (0, 0, turn)) for s in (-1, 1)]
    a = math.radians(turn)
    pile.append(box((at[0] - math.sin(a) * 0.09, at[1] + math.cos(a) * 0.09, z), (w, 0.016, h), cover, (0, 0, turn)))
pile += [strand([(s, 0.2, 0.6), (s, 0.2, 0.92), (s, 0.41, 0.92), (s, 0.41, 0.6)], [0.009] * 4, twine, 7, 1) for s in (-0.05, 0.05)]
pile.append(strand([(0.05, 0.4, 0.75), (0.07, 0.425, 0.7), (0.09, 0.425, 0.62)], [0.02, 0.022, 0.02], red, 8, 3, 0.25))
for piece in pile:
    piece.location += BACK
for s in (-1, 1):
    pile.append(webbing(on_top, (0, 0, 0.8), [(s * 0.8, 1, -0.3), (s * 0.75, 0.5, 0.5), (s * 0.7, 0, 0.8), (s * 0.75, -0.6, 0.4), (s * 0.95, -0.6, -0.5), (s * 1, 0.1, -0.7)], 0.02, 0.01, leather, 0.004))
wear("Back_books", pile, BODY)

# --- what makes an outfit theirs: Front_* hides under a beard and Rear_* under a cape, Outfit_* is always there ---
neck_at = lambda a, r, z: Vector((math.sin(a) * r, -math.cos(a) * r * 0.95, z))
SEAM = math.radians(86)
HALVES = (("Front_", -SEAM, SEAM), ("Rear_", SEAM, math.tau - SEAM))


def arc(start, end, steps):
    return [start + (end - start) * i / steps for i in range(steps + 1)]


bell = neck_at(0, 0.2, 0.875)
for half, start, end in HALVES:
    pieces = [strand([neck_at(a, 0.183, 0.9) for a in arc(start, end, 20)], [0.0155] * 2, rose, 10, 1)]
    if half == "Front_":
        pieces += [ball(bell, 0.034, gold, detail=20), ring(bell, 0.034, 0.0045, gold), ball(bell + Vector((0, -0.028, -0.016)), (0.006, 0.01, 0.014), night, detail=8)]
    wear(half + "cat", pieces, BODY)
medal = on_top.front(0, 0.74, 0.012)
wear("Outfit_muscle", [strand([neck_at(math.radians(w * 40), 0.176, 0.9), on_top.front(w * 0.05, 0.82, 0.008), medal], [0.02] * 2, teal, 8, 4, 0.25) for w in (1, -1)]
     + [ball(medal, (0.05, 0.012, 0.05), gold, detail=24), ring(medal, 0.05, 0.0065, gold, (90, 0, 0)), ball(medal + Vector((-0.012, -0.012, 0)), (0.012, 0.007, 0.012), red), ball(medal + Vector((0.012, -0.012, 0)), (0.012, 0.007, 0.012), red), ball(medal + Vector((0, -0.012, -0.013)), (0.012, 0.007, 0.012), red)], BODY)
tie = neck_at(0, 0.212, 0.925)
wear("Front_professor", [ball(tie, (0.021, 0.018, 0.024), red, detail=14)] + [ball(tie + Vector((w * 0.052, 0.004, 0)), (0.047, 0.02, 0.04), red, (0, w * 8, w * 10), 20) for w in (1, -1)]
     + [ball(tie + Vector((w * x, -0.014, z)), (0.007, 0.004, 0.007), cream, detail=8) for w in (1, -1) for x, z in ((0.05, 0.012), (0.075, -0.012))], BODY)
for half, start, end in HALVES:
    rows = [[neck_at(a, r, z + math.sin(a * 13) * wave) for a in arc(start, end, 52)] for r, z, wave in ((0.15, 0.9, 0.0), (0.21, 0.905, 0.012), (0.275, 0.895, 0.026))]
    sheet = shape([p for row in rows for p in row], [(k * 53 + j, k * 53 + j + 1, k * 53 + 54 + j, k * 53 + 53 + j) for k in range(2) for j in range(52)], cream)
    sheet.modifiers.new("s", "SOLIDIFY").thickness = 0.007
    select(sheet)
    bpy.ops.object.modifier_apply(modifier="s")
    wear(half + "acrobat", [sheet, strand(rows[2], [0.0065] * 2, gold, 6, 1)], BODY)
pearl = material("Pearl", (0.97, 0.95, 0.9), 0.15)
for half, start, end in HALVES:
    pieces = [ball(neck_at(a, 0.186, 0.9 - 0.02 * math.cos(a)), 0.0165, pearl, detail=10) for a in arc(start + 0.09, end - 0.09, 13)]
    if half == "Front_":
        pieces += [ball(on_top.front(0.02 * math.sin(i), 0.842 - 0.027 * i, 0.012), 0.0165, pearl, detail=10) for i in range(5)] + [ball(on_top.front(-0.09, 0.8, 0.008), (0.03, 0.012, 0.022), gem, detail=16)]
    wear(half + "granny", pieces, BODY)

# --- the two newest: a baker's scarf, a librarian's collar ---
for half, start, end in HALVES:
    wear(half + "baker", [strand([neck_at(a, 0.188, 0.9 + 0.012 * math.sin(5 * a)) for a in arc(start, end, 20)], [0.03] * 2, red, 12, 1, 0.8)]
         + ([ball(neck_at(0.25, 0.215, 0.885), 0.032, red, detail=14)] + [strand([neck_at(0.25, 0.215, 0.885), neck_at(0.25 + w * 0.12, 0.24, 0.82), neck_at(0.25 + w * 0.3, 0.235, 0.74 + w * 0.02)], [0.018, 0.045, 0.03], red, 10, 4, 0.3) for w in (1, -1)] if half == "Front_" else []), BODY)
    rows = [[neck_at(a, r, z - drop * math.exp(-(a / 0.5) ** 2) * (start < 0)) for a in arc(start, end, 40)] for r, z, drop in ((0.16, 0.925, 0.0), (0.2, 0.905, 0.02), (0.235, 0.855, 0.05))]
    collar_ = shape([p for row in rows for p in row], [(k * 41 + j, k * 41 + j + 1, k * 41 + 42 + j, k * 41 + 41 + j) for k in range(2) for j in range(40)], cream)
    collar_.modifiers.new("s", "SOLIDIFY").thickness = 0.01
    select(collar_)
    bpy.ops.object.modifier_apply(modifier="s")
    wear(half + "dot", [collar_] + ([ball(neck_at(0, 0.235, 0.86), 0.026, teal, detail=14)] if half == "Front_" else []), BODY)

# --- clothes with a cut of their own. They lie on the jumper, so they bend with every body. "Shirt", "Stripe" and "Pants" take the dyes ---
base = jumper(None, 3600)
shirt, pants = cloth(material("Shirt", (0.2, 0.2, 0.3), 0.95), "knit", 0.8), cloth(material("Pants", (0.2, 0.2, 0.3), 0.9), "weave", 0.5)
stripe_ = material("Stripe", (0.9, 0.9, 0.85), 0.95)
black = material("SatinBlack", (0.06, 0.06, 0.08), 0.45)


def skirt(mat, rows, split_=0.0, thick=0.012, waves=9, depth=0.012):
    """A coat below the belt. rows are radius and height, split_ is how far it stands open in front at the lowest row."""
    grid = []
    for k, (r, z) in enumerate(rows):
        gap = 0.03 + split_ * k / (len(rows) - 1) if split_ else 0.0
        for j in range(61):
            a = gap + (math.tau - 2 * gap) * j / 60
            w = r + depth * k / (len(rows) - 1) * math.sin(a * waves)
            grid.append(Vector((math.sin(a) * w, -0.008 - math.cos(a) * w * 0.94, z)))
    new = shape(grid, [(k * 61 + j, k * 61 + 61 + j, k * 61 + 62 + j, k * 61 + 1 + j) for k in range(len(rows) - 1) for j in range(60)], mat)
    new.modifiers.new("s", "SOLIDIFY").thickness = thick
    select(new)
    bpy.ops.object.modifier_apply(modifier="s")
    boxwrap(new)
    return new


def buttons(spots, r, mat, lift=0.016):
    return [ball(on_top.front(x, z, lift), (r, r * 0.45, r), mat, detail=12) for x, z in spots]


def collar_roll(start, end, r, z, thick, mat, flat=1.0):
    return strand([neck_at(a, r, z) for a in arc(start, end, 24)], [thick] * 2, mat, 12, 1, flat)


# hoodie: a hood that hangs like a sack, a pocket for both hands, strings of unequal length
wear("Rear_hoodie", [boxwrap(fuse([ball(neck_at(a, 0.2, 0.9 - 0.05 * math.cos(a - math.pi) * 0), (0.062, 0.062, 0.055)) for a in arc(1.2, math.tau - 1.2, 18)] + [ball((0, 0.215, 0.83), (0.15, 0.075, 0.12)), ball((0, 0.24, 0.755), (0.08, 0.055, 0.08))], shirt, 0.011, 4, 1800))], BODY)
wear("Front_hoodie", [boxwrap(fuse([ball(neck_at(a, 0.2, 0.9 - 0.05 * math.exp(-(a / 0.5) ** 2)), 0.045) for a in arc(-1.5, 1.5, 18)], shirt, 0.011, 4, 900))]
     + [strand([on_top.front(x, z, lift) for z, lift in ((0.845, 0.045), (0.79, 0.02), (end, 0.014))], [0.0085] * 3, cream, 7, 4) for x, end in ((0.05, 0.69), (-0.045, 0.735))]
     + [ball(on_top.front(x, z, 0.014), 0.014, gold, detail=10) for x, z in ((0.05, 0.69), (-0.045, 0.735))], BODY)
pouch = lambda x, y, z: min(0.14 - abs(x) - max(0.0, z - 0.56) * 0.75, z - 0.505, 0.665 - z) if y < 0 else -1
wear("Outfit_hoodie", [boxwrap(patch(base, shirt, pouch, 0.004, 0.022))], BODY)

# overalls: a bib with a pocket, and one strap that will not stay up
bib = lambda x, y, z: max(0.57 - z, min(0.125 - abs(x), 0.775 - z) if y < 0 else -1, min(0.09 - abs(x), 0.66 - z) if y > 0 else -1)
denims = [boxwrap(patch(base, pants, bib, 0.004, 0.013))]
denims.append(webbing(on_top, (0, 0, 0.76), [(0.42, -1, 0.02), (0.6, -0.55, 0.75), (0.6, 0.0, 1.0), (0.45, 0.6, 0.6), (0.2, 1, -0.35), (0.1, 1, -0.7)], 0.024, 0.013, pants, 0.004))
denims.append(webbing(on_top, (0, 0, 0.72), [(-0.42, -1, 0.2), (-0.95, -0.7, 0.5), (-1, 0.0, 0.42), (-0.6, 0.7, 0.2), (-0.2, 1, -0.2)], 0.024, 0.013, pants, 0.012))
denims += buttons(((0.1, 0.752), (-0.1, 0.752)), 0.023, gold, 0.03)
denims.append(boxwrap(patch(base, pants, lambda x, y, z: min(0.06 - abs(x), z - 0.62, 0.72 - z) if y < 0 else -1, 0.018, 0.01)))
denims.append(strand([on_top.front(0.03, 0.705, 0.03), on_top.front(0.034, 0.79, 0.034)], [0.011] * 2, material("PencilYellow", (0.95, 0.7, 0.15), 0.6), 6, 1))
wear("Outfit_overalls", denims, BODY)

# pajamas: a big soft collar, buttons one hole off, a moon on the pocket
piping = [strand([on_top.front(0.012, z, 0.008) for z in (0.84, 0.76, 0.68, 0.6, 0.53, 0.47)], [0.007] * 2, stripe_, 7, 3)] + buttons(((0.0, 0.79), (-0.004, 0.7), (0.004, 0.61), (0.0, 0.52)), 0.021, stripe_, 0.012)
piping += [boxwrap(patch(base, shirt, lambda x, y, z: min(0.05 - abs(x - 0.1), z - 0.67, 0.765 - z) if y < 0 else -1, 0.004, 0.012)), strand([on_top.front(x, 0.76, 0.02) for x in (0.055, 0.1, 0.145)], [0.008] * 2, stripe_, 7, 2)]
moon = [(0.1 + math.cos(t) * r + 0.004, 0.715 + math.sin(t) * r) for t, r in [(1.0 + 4.3 * i / 8, 0.024) for i in range(9)]]
piping.append(strand([on_top.front(x, z, 0.02) for x, z in moon], [0.002, 0.008, 0.011, 0.008, 0.002], gold, 7, 1))
piping.append(boxwrap(skirt(shirt, ((0.243, 0.5), (0.268, 0.43), (0.285, 0.37)), 0.16)))
wear("Outfit_pajamas", piping, BODY)
for half, start, end in HALVES:
    flaps = [strand([neck_at(a, 0.2, 0.895) for a in arc(max(start, 0.2) if start > 0 else 0.22, end, 16)], [0.042] * 2, stripe_, 12, 1, 0.45)]
    if half == "Front_":
        flaps.append(strand([neck_at(a, 0.2, 0.895) for a in arc(start, -0.22, 16)], [0.042] * 2, stripe_, 12, 1, 0.45))
        flaps += [strand([neck_at(w * 0.35, 0.2, 0.9), neck_at(w * 0.28, 0.235, 0.84), neck_at(w * 0.36, 0.245, 0.785)], [0.04, 0.045, 0.006], stripe_, 10, 4, 0.35) for w in (1, -1)]
    wear(half + "pajamas", flaps, BODY)

# tuxedo: black jacket, white front, bow tie, tails and somebody else's flower
front_open = lambda x, y, z: abs(x) - max(0.0, (z - 0.56) * 0.42) if y < 0 else 1
jacket = [boxwrap(patch(base, pants, lambda x, y, z: min(front_open(x, y, z), z - 0.465, 0.885 - z), 0.004, 0.013))]
for w in (1, -1):
    lapel = [(0.012, 0.575), (0.05, 0.66), (0.1, 0.75), (0.125, 0.82)]
    jacket.append(strand([on_top.front(w * x, z, 0.02) for x, z in lapel], [0.008, 0.03, 0.044, 0.02], black, 10, 4, 0.3))
    jacket.append(boxwrap(strand([(w * 0.09, 0.19, 0.53), (w * 0.095, 0.235, 0.42), (w * 0.085, 0.25, 0.3), (w * 0.07, 0.262, 0.235)], [0.09, 0.085, 0.07, 0.012], pants, 12, 5, 0.2)))
jacket += buttons(((0.0, 0.8), (0.0, 0.73), (0.0, 0.66)), 0.012, black, 0.006) + buttons(((0.028, 0.55), (0.03, 0.49)), 0.019, gold, 0.024)
bloom = on_top.front(0.125, 0.765, 0.04)
jacket += [ball(bloom + Vector((math.sin(a) * 0.021, -0.004, math.cos(a) * 0.021)), (0.016, 0.009, 0.016), red, detail=10) for a in [math.tau * i / 6 for i in range(6)]] + [ball(bloom + Vector((0, -0.01, 0)), 0.012, gold, detail=10)]
wear("Outfit_tuxedo", jacket, BODY)
wear("Front_tuxedo", [ball(tie, (0.022, 0.018, 0.026), black, detail=14)] + [ball(tie + Vector((w * 0.058, 0.004, 0)), (0.052, 0.02, 0.046), black, (0, w * 8, w * 10), 20) for w in (1, -1)], BODY)

# raincoat: a yellow bell with toggles
coat = [boxwrap(patch(base, shirt, lambda x, y, z: min(z - 0.47, 0.9 - z), 0.004, 0.014)), skirt(shirt, ((0.252, 0.52), (0.275, 0.44), (0.31, 0.35), (0.335, 0.28)), 0.1, waves=7, depth=0.02)]
coat.append(strand([on_top.front(0.022, z, 0.02) for z in (0.86, 0.78, 0.7, 0.62, 0.55, 0.49)], [0.014] * 2, shirt, 8, 3, 0.6))
for z in (0.79, 0.68, 0.57):
    coat += [strand([on_top.front(-0.035, z, 0.026), on_top.front(0.055, z, 0.032)], [0.007] * 2, twine, 7, 3), strand([on_top.front(0.035, z - 0.018, 0.036), on_top.front(0.035, z + 0.018, 0.036)], [0.012] * 2, dough, 8, 1)]
coat += [boxwrap(patch(base, shirt, lambda x, y, z: min(0.05 - abs(abs(x) - 0.13), z - 0.53, 0.6 - z) if y < 0 else -1, 0.019, 0.012))]
wear("Outfit_raincoat", coat, BODY)
for half, start, end in HALVES:
    wear(half + "raincoat", [boxwrap(collar_roll(start, end, 0.19, 0.9, 0.047, shirt, 0.7))], BODY)

# bathrobe: fluffy collar, a belt tied in a hurry
robe = [boxwrap(patch(base, shirt, lambda x, y, z: min(front_open(x, y, z) + (0.02 if z < 0.6 else 0.0), z - 0.47, 0.9 - z), 0.004, 0.016)), skirt(shirt, ((0.252, 0.53), (0.268, 0.45), (0.288, 0.36), (0.3, 0.26)), 0.22, 0.016)]
for w in (1, -1):
    robe.append(strand([on_top.front(w * x, z, 0.024) for x, z in ((0.0, 0.555), (0.045, 0.66), (0.09, 0.76), (0.125, 0.84))], [0.03, 0.036, 0.042, 0.045], stripe_, 12, 4, 0.7))
belt = [on_top.out((0, 0, 0.555), (math.sin(a), -math.cos(a), 0), 0.026) for a in [math.tau * i / 30 for i in range(31)]]
knot_ = on_top.front(0.02, 0.555, 0.045)
robe += [strand(belt, [0.022] * 2, stripe_, 10, 1, 0.6), ball(knot_, 0.034, stripe_, detail=14)]
robe += [strand([knot_, knot_ + Vector((w * 0.05, -0.02, -0.06)), knot_ + Vector((w * 0.07, 0.0, long))], [0.018, 0.02, 0.022], stripe_, 9, 4, 0.6) for w, long in ((1, -0.2), (-1, -0.15))]
wear("Outfit_bathrobe", robe, BODY)
for half, start, end in HALVES:
    wear(half + "bathrobe", [collar_roll(start, end, 0.19, 0.895, 0.05, stripe_)], BODY)
# --- HEAT_CAUTION: a beanie with a little skull, half a skull for a mask, crossed bones and a vest full of pockets ---
bone = material("Bone", (0.93, 0.89, 0.97), 0.55)
violet, deep_violet = material("HeatViolet", (0.36, 0.13, 0.82), 0.7), material("HeatDark", (0.075, 0.045, 0.15), 0.8)
glow = material("HeatGlow", (0.62, 0.42, 1.0), 0.5, emission=0.35)


def a_bone(start, end, thick):
    start, end = Vector(start), Vector(end)
    way = (end - start).normalized()
    wide = way.cross(Vector((0, 1, 0))).normalized()
    pieces = [ball(at + wide * s * thick * 0.95 + side * thick * 0.35, thick * 1.12) for at, side in ((start, -way), (end, way)) for s in (-1, 1)]
    return fuse(pieces + [strand([start, start.lerp(end, 0.5), end], [thick * 0.95, thick * 0.66, thick * 0.95], bone, 14, 4)], bone, thick * 0.14, 5, 1500)


def small_skull(at, size, out):
    """Our own: a round head, two holes and three teeth, on two little bones."""
    turn = Vector(out).to_track_quat("-Y", "Z").to_matrix().to_4x4()
    q = lambda x, y, z: (x * size, y * size, z * size)
    s = Sculpt((-1.2 * size, -0.7 * size, -1.2 * size), (1.2 * size, 0.7 * size, 1.1 * size), size * 0.045)
    s.add(s.ellipse(q(0, 0, 0.16), q(0.72, 0.42, 0.62)))
    s.add(s.block(q(0, -0.02, -0.5), q(0.4, 0.3, 0.26), 0.1 * size), 0.16 * size)
    s.cut(s.ellipse(q(0.29, -0.42, 0.08), q(0.2, 0.3, 0.23), True, (0, -14, 0)), 0.03 * size)
    s.cut(s.ellipse(q(0, -0.42, -0.24), q(0.08, 0.2, 0.11)), 0.03 * size)
    for x in (-0.2, 0.0, 0.2):
        s.cut(s.line([q(x - 0.0, -0.34, -0.52), q(x, -0.34, -0.9)], [0.032 * size] * 2), 0.02 * size)
    head_ = s.mesh(bone, 1300)
    pieces = [head_, ball(q(0, -0.02, 0.05), q(0.6, 0.27, 0.45), deep_violet, detail=16)] + [a_bone(q(-w * 1.05, 0.1, -0.62), q(w * 1.05, 0.1, 0.72), 0.13 * size) for w in (1, -1)]
    for piece in pieces:
        piece.data.transform(Matrix.Translation(at) @ turn @ piece.matrix_world)
        piece.matrix_world = Matrix()
    return pieces


# a knitted ski mask over the whole head, with a jaw printed on it, and a headset on top
wool, wool_violet = cloth(material("SkiBlack", (0.028, 0.02, 0.05), 0.95), "knit", 0.8), cloth(material("SkiViolet", (0.34, 0.09, 0.78), 0.9), "knit", 0.7)
rubber, print_ = material("BootRubber", (0.055, 0.05, 0.07), 0.6), material("SkiPrint", (0.93, 0.89, 0.97), 0.8)
under = skull("heat", None, 5200, True, False)
hole = lambda dx, dz, rx, rz: (math.hypot(dx / rx, dz / rz) - 1) * min(rx, rz)
sees = lambda x, z: min(hole(abs(x) - EYE_AT[1].x, z - 1.405, 0.104, 0.099), max(abs(z - 1.425) - 0.05, abs(x) - 0.05))
talks = lambda x, z: hole(x - 0.006, z - 1.259, 0.092, 0.053)
front_ = lambda y, d: d if y < 0.03 else 1.0
knitted_ = patch(under, wool, lambda x, y, z: front_(y, min(sees(x, z), talks(x, z))), 0.003, 0.01, 1)
slim(knitted_, 9000)
hot = [boxwrap(knitted_)]
rim = lambda d, at, wide: min(d - at, at + wide - d)
hot += [patch(under, wool_violet, lambda x, y, z: front_(y, 1) * 0 + (rim(sees(x, z), -0.004, 0.02) if y < 0.03 and talks(x, z) > 0.004 else -1), 0.009, 0.009, 3),
        patch(under, wool_violet, lambda x, y, z: rim(talks(x, z), -0.004, 0.017) if y < 0.03 and sees(x, z) > 0.006 else -1, 0.009, 0.009, 3)]
hot += [patch(under, print_, lambda x, y, z: min(rim(talks(x, z), 0.021, 0.028), 0.0098 - abs((x + 0.006) % 0.026 - 0.013), 0.095 - abs(x), 1.245 - z) if y < 0.0 else -1, 0.0125, 0.003, 4)]
hot += [patch(under, wool_violet, lambda x, y, z: min(z - 1.532, 1.556 - z), 0.0115, 0.004, 3), patch(under, wool_violet, lambda x, y, z: min(z - 1.568, 1.578 - z), 0.0115, 0.004, 3)]
hot += small_skull(tuple(Surface(under).front(0, 1.538, 0.034)), 0.045, (0, -1, 0.55))
for w in (1, -1):
    cup = Vector((w * 0.258, 0.014, 1.378))
    hot += [ball(cup, (0.03, 0.06, 0.068), rubber, detail=24), ball(cup + Vector((w * 0.02, 0, 0)), (0.022, 0.05, 0.057), violet, detail=24), ball(cup + Vector((w * 0.036, 0, 0)), (0.012, 0.028, 0.032), rubber, detail=18)]
    hot += [strand([cup + Vector((w * 0.014, 0, 0.04)), cup + Vector((w * 0.018, 0, 0.1)), cup + Vector((w * 0.008, 0, 0.14))], [0.0125, 0.0125, 0.0125], rubber, 10, 4)]
bow_ = [Vector((math.cos(a) * 0.266, 0.014, 1.46 + math.sin(a) * 0.17)) for a in arc(0, math.pi, 24)]
hot += [strand(bow_, [0.017, 0.021, 0.021, 0.017], rubber, 14, 1, 1.0), strand([p + (p - Vector((0, 0.014, 1.46))).normalized() * 0.009 for p in bow_[4:-4]], [0.0135] * 2, violet, 12, 1)]
cup = Vector((-0.258, 0.014, 1.378))
hot += [strand([cup + Vector((-0.024, -0.03, -0.04)), Vector((-0.275, -0.12, 1.275)), Vector((-0.2, -0.235, 1.216)), Vector((-0.128, -0.282, 1.208))], [0.008, 0.007, 0.007, 0.007], rubber, 8, 6), ball((-0.122, -0.284, 1.208), (0.025, 0.018, 0.018), rubber, detail=14), ball((-0.142, -0.276, 1.208), (0.009, 0.0195, 0.0195), violet, detail=14)]
bpy.data.objects.remove(under)
wear("Hat_heat", hot)

faced = skull("heat", None, 5200, True, False)
round_hole = lambda x, y, z, r: min(math.hypot(x - s * EYE_AT[1].x, z - EYE_AT[1].z) for s in (-1, 1)) - EYE * r
# cheekbones, with a row of broken teeth below them, and a crack over one eye
edge = lambda x: 1.31 + 0.045 * math.exp(-(x / 0.045) ** 2) + 0.075 * max(0.0, abs(x) - 0.15) + 0.011 * (1 if abs(x) * 38 % 1.0 < 0.2 and abs(x) > 0.1 else 0)
socket = lambda x, z: math.hypot((abs(x) - EYE_AT[1].x - 0.002) / 1.1, (z - EYE_AT[1].z + 0.004) - 0.22 * (abs(x) - EYE_AT[1].x)) - EYE * 1.27  # slanted: it looks cross
zig = lambda z: 0.012 * abs((z * 34) % 2.0 - 1.0)
crack = lambda x, z: max(abs(x + 0.118 - zig(z) - 0.3 * (z - 1.5)) - 0.0045 * min(1.0, max(-0.5, (z - 1.455) / 0.03)), 1.474 - z if x < -0.4 else -1)
inside = lambda x, y, z, grow: min(1.507 + grow - z, z - edge(x) + grow, -0.075 + grow - y)
half = [patch(faced, deep_violet, lambda x, y, z: min(inside(x, y, z, 0.006), round_hole(x, y, z, 0.88) if y < 0 else 1), 0.002, 0.009, 2),
        patch(faced, bone, lambda x, y, z: min(inside(x, y, z, 0.0), socket(x, z) if y < 0 else 1, crack(x, z)), 0.009, 0.008, 3),
        patch(faced, deep_violet, lambda x, y, z: min(1.43 - z, z - 1.392, y + 0.08), 0.001, 0.005, 1)]
wear("Face_skull", half)
bpy.data.objects.remove(faced)

crossed = [a_bone((w * 0.26, 0.29 + 0.03 * w, 0.5), (-w * 0.3, 0.25 + 0.03 * w, 1.13), 0.043) for w in (1, -1)]
crossed += [strand([(-0.06, 0.25, 0.75), (0.0, 0.33, 0.84), (0.06, 0.25, 0.9)], [0.02] * 3, violet, 10, 4, 0.6), strand([(0.06, 0.25, 0.75), (0.0, 0.345, 0.82), (-0.06, 0.25, 0.9)], [0.02] * 3, violet, 10, 4, 0.6)]
for piece in crossed:
    piece.location += BACK
wear("Back_bones", crossed, BODY)

# --- his night gear: a vest full of pockets, and Kit_ parts that sit on the arms and legs (shared/avatar.gd) ---
armor, web = cloth(material("VestCloth", (0.1, 0.02, 0.25), 0.85), "weave", 0.6), material("VestWeb", (0.42, 0.13, 0.86), 0.7)
boot_ = material("BootPurple", (0.06, 0.014, 0.15), 0.5)
rubber_, plate = material("BootRubber", (0.055, 0.05, 0.07), 0.6), material("PadShell", (0.33, 0.08, 0.72), 0.38)


def slab(at, half, edge_, mat, turn=0.0, triangles=420):
    """A soft box, turned around the up axis so that it lies against the body."""
    s = Sculpt(tuple(-h - 0.012 for h in half), tuple(h + 0.012 for h in half), min(half) * 0.28 + 0.0012)
    s.add(s.block((0, 0, 0), half, min(edge_, min(half) * 0.95)))
    made_ = s.mesh(mat, triangles)
    made_.data.transform(Matrix.Translation(at) @ Matrix.Rotation(turn, 4, "Z"))
    return made_


def lettering(text, at, size, mat, turn=0.0):
    data = bpy.data.curves.new(text, "FONT")
    data.body, data.size, data.extrude, data.align_x, data.align_y = text, size, 0.0022, "CENTER", "CENTER"
    data.resolution_u = 2
    word = bpy.data.objects.new(text, data)
    bpy.context.collection.objects.link(word)
    select(word)
    bpy.ops.object.convert(target="MESH")
    word = bpy.context.object
    word.data.materials.clear()
    word.data.materials.append(mat)
    word.data.transform(Matrix.Translation(at) @ Matrix.Rotation(turn, 4, "Z") @ Matrix.Rotation(math.pi / 2, 4, "X"))
    word.data.uv_layers.new(name="UVMap") if not word.data.uv_layers else None
    return word


arms_out = lambda x, y, z: 0.142 - abs(x) + max(0.0, 0.76 - z) * 2.2
vest = lambda x, y, z: min(z - 0.572, 0.857 - z + 0.4 * max(0.0, abs(x) - 0.06), arms_out(x, y, z), max(abs(x) - 0.045, 0.835 - z))
kit = [boxwrap(patch(base, armor, vest, 0.006, 0.02, 2))]
over = Surface(kit[0])
for z in (0.6, 0.66, 0.775):  # rows of webbing to hang things on
    kit.append(patch(base, web, lambda x, y, z_, h=z: min(0.0085 - abs(z_ - h), vest(x, y, z_) - 0.006), 0.026, 0.004, 2))
for x, wide in ((-0.105, 0.033), (-0.022, 0.033), (0.061, 0.033)):  # pouches with flaps and snaps
    at = over.front(x, 0.632)
    lean_ = x * 3.6
    out_ = Vector((math.sin(lean_), -math.cos(lean_), 0))
    kit += [slab(at + out_ * 0.014, (wide, 0.022, 0.047), 0.012, armor, lean_), slab(at + out_ * 0.02 + Vector((0, 0, 0.032)), (wide + 0.003, 0.0215, 0.018), 0.008, web, lean_),
            ball(at + out_ * 0.043 + Vector((0, 0, 0.024)), 0.0075, violet, detail=10)]
at = over.front(-0.062, 0.735)
kit += [slab(at + Vector((-0.004, -0.004, 0)), (0.058, 0.007, 0.0205), 0.005, rubber_, -0.2), lettering("HEAT", at + Vector((-0.006, -0.0125, 0)), 0.04, glow, -0.2)]
at = over.front(0.075, 0.742)
kit += small_skull(tuple(at + Vector((0, -0.008, -0.004))), 0.033, (0.22, -1, 0.05))
kit += [ball(at + Vector((0.004 + s * 0.015, -0.016, 0.03)), (0.021, 0.019, 0.017), violet, detail=14) for s in (-1, 1)]  # with a bandana
# a radio on the shoulder strap, with an aerial that is always in the way
at = over.front(0.098, 0.832)
kit += [slab(at + Vector((0.004, -0.012, 0.0)), (0.02, 0.014, 0.034), 0.006, rubber_, 0.35), strand([at + Vector((0.016, -0.01, 0.03)), at + Vector((0.02, -0.008, 0.085)), at + Vector((0.026, -0.002, 0.13))], [0.006, 0.0045, 0.004], rubber_, 8, 3), ball(at + Vector((0.026, -0.002, 0.13)), 0.0075, violet, detail=10)]
kit += [box(at + Vector((0.002, -0.0265, 0.006 - 0.009 * i)), (0.02, 0.003, 0.004), web, (0, 0, 20)) for i in range(3)]
for s in (-1, 1):  # side buckles
    at = over.out((0, 0, 0.655), (s, -0.25, 0))
    kit += [slab(at + Vector((s * 0.004, 0, 0)), (0.007, 0.024, 0.017), 0.005, violet, s * 0.2, 200)]
kit.append(strand([over.out((0, 0, 0.575), (math.sin(a), -math.cos(a), 0), 0.004) for a in arc(0, math.tau, 40)], [0.0085] * 2, web, 8, 1))
back_ = over.front(0, 0.755, 0.0, -1)
kit += [slab(back_ + Vector((0, 0.003, 0)), (0.105, 0.007, 0.024), 0.005, rubber_), lettering("CAUTION", back_ + Vector((0, 0.0115, 0)), 0.041, glow, math.pi)]
wear("Outfit_heat", kit, BODY)
KIT = []


def gear(name, pieces, at):
    KIT.append(part("Kit_heat_" + name, pieces, at))


for s, side in ((1, "L"), (-1, "R")):
    x = s * FOOT
    knee, ankle = (x, -0.004, KNEE), (x, 0.004, ANKLE)
    # knee pads
    c = Sculpt((x - 0.12, -0.2, 0.17), (x + 0.12, -0.02, 0.38), 0.0058)
    c.add(c.ellipse((x, -0.078, 0.28), (0.072, 0.036, 0.066)))
    c.add(c.block((x, -0.105, 0.286), (0.058, 0.026, 0.052), 0.02), 0.01)
    c.fold([(x - 0.045, -0.131, 0.268), (x, -0.133, 0.262), (x + 0.045, -0.131, 0.268)], -0.006, 0.0055)
    c.fold([(x - 0.045, -0.131, 0.306), (x, -0.133, 0.311), (x + 0.045, -0.131, 0.306)], -0.006, 0.0055)
    cushion = Sculpt((x - 0.12, -0.2, 0.17), (x + 0.12, -0.02, 0.38), 0.0058)
    cushion.add(cushion.block((x, -0.082, 0.283), (0.076, 0.026, 0.07), 0.024))
    pads = [c.mesh(plate, 700), cushion.mesh(rubber_, 500)] + [lathe(band(0.103, z - 0.009, z + 0.009, 0.085), web, 32, (x, 0, 0)) for z in (0.254,)]
    # the boot's shaft goes over the trousers, laced up in violet
    shaft = lathe([(0.1, 0.085), (0.112, 0.092), (0.119, 0.12), (0.121, 0.165), (0.124, 0.19), (0.12, 0.2), (0.108, 0.2), (0.1, 0.18)], boot_, 40, (x, 0.004, 0))
    pads += [shaft, lathe(band(0.127, 0.184, 0.2, 0.1), web, 40, (x, 0.004, 0))]
    for z in (0.108, 0.13, 0.152, 0.174):
        pads.append(strand([(x - 0.032, -0.111, z - 0.007), (x, -0.124, z), (x + 0.032, -0.111, z + 0.007)], [0.0058] * 2, violet, 7, 3))
    gear("Shin" + side, pads, knee)
    # chunky boots
    tip = x + s * 0.012
    c = Sculpt((x - 0.17, -0.33, -0.01), (x + 0.17, 0.18, 0.2), 0.006)
    c.add(c.ellipse((tip, -0.165, 0.062), (0.1, 0.105, 0.062)))
    c.add(c.line([(tip, -0.12, 0.068), (x, -0.045, 0.092), (x, 0.022, 0.1)], [0.076, 0.08, 0.086]), 0.05)
    c.add(c.line([(x, 0.03, 0.06), (x, 0.022, 0.115)], [0.09, 0.084]), 0.03)
    c.keep(lambda px, py, pz: pz - 0.03)
    boot = c.mesh(boot_, 1300)
    on_boot = Surface(boot)
    c = Sculpt((x - 0.18, -0.34, -0.012), (x + 0.18, 0.19, 0.07), 0.0058)
    c.add(c.line([(tip, -0.172, 0.03), (x + s * 0.004, -0.07, 0.03), (x, 0.03, 0.03)], [0.11, 0.096, 0.1]), 0.001)
    c.cut(np.minimum(c.at[2] - 0.0, 0.046 - c.at[2]), 0.008)
    for i in range(9):  # lugs
        for w in (-1, 1):
            c.cut(c.block((x + w * 0.105, -0.25 + i * 0.043, 0.0), (0.028, 0.008, 0.016), 0.003), 0.004)
    boots = [boot, c.mesh(rubber_, 1500), patch(boot, plate, lambda px, py, pz: min(-0.2 - 0.8 * (px - tip) ** 2 / 0.09 - py, pz - 0.04), 0.001, 0.008, 2)]
    for i, y in enumerate((-0.165, -0.138)):
        r = 0.032
        top_of = lambda px, py, lift: on_boot.out((x, py + 0.02, 0.06), (px - x, -0.02, 0.09), lift)
        boots.append(strand([top_of(x - r, y, 0.005), top_of(x, y - 0.006, 0.009), top_of(x + r, y + 0.006, 0.005)], [0.006] * 2, violet, 7, 4))
    boots.append(box((x, 0.118, 0.1), (0.028, 0.014, 0.05), violet))
    gear("Foot" + side, boots, ankle)
    # gloves with hard knuckles, a strap at the wrist and a pad on the elbow
    elbow, wrist, palm = Vector((s * 0.235, 0.004, 0.735)), Vector((s * 0.272, -0.035, 0.6)), Vector((s * 0.285, -0.058, 0.492))
    p = lambda a, b, d: Vector((palm.x + s * a, palm.y + b, palm.z + d))
    hand = [slab(p(0.036, 0.0, 0.008), (0.009, 0.044, 0.024), 0.008, rubber_, 0, 260)]
    hand += [ball(p(0.034, y, -0.032), (0.0145, 0.0165, 0.0155), rubber_, detail=12) for y in (-0.045, 0.0, 0.044)]
    hand += [lathe(band(0.0625, -0.034, -0.012, 0.045), web, 32, wrist, turn=(-14, s * -14, 0)), slab(wrist + Vector((s * 0.066, -0.006, -0.026)), (0.006, 0.014, 0.012), 0.004, violet, 0, 160)]
    c = Sculpt((elbow.x - 0.12, elbow.y - 0.02, elbow.z - 0.11), (elbow.x + 0.12, elbow.y + 0.13, elbow.z + 0.1), 0.0055)
    c.add(c.ellipse((elbow.x + s * 0.018, elbow.y + 0.05, elbow.z - 0.018), (0.052, 0.03, 0.055)))
    hand += [c.mesh(plate, 420)]
    gear("Fore" + side, hand, elbow)
for s, side in ((1, "L"), (-1, "R")):  # hard shoulders: they make him wide
    at = Vector((s * 0.15, 0.004, 0.875))
    c = Sculpt((at.x - 0.15, -0.14, 0.74), (at.x + 0.15, 0.15, 1.0), 0.0062)
    c.add(c.ellipse((at.x + s * 0.03, 0.004, 0.868), (0.088, 0.094, 0.078), False, (0, s * 28, 0)))
    c.cut(c.ellipse((at.x + s * 0.0, 0.004, 0.835), (0.082, 0.086, 0.074), False, (0, s * 28, 0)), 0.006)
    c.keep(lambda px, py, pz: pz - 0.81 + 0.2 * (py - 0.004) ** 2 / 0.01 * 0.1)
    c.keep(lambda px, py, pz: s * px - 0.105)
    pad_ = c.mesh(plate, 900)
    c = Sculpt((at.x - 0.15, -0.16, 0.7), (at.x + 0.16, 0.17, 0.95), 0.0062)
    c.add(c.ellipse((at.x + s * 0.052, 0.004, 0.815), (0.074, 0.087, 0.078), False, (0, s * 32, 0)))
    c.keep(lambda px, py, pz: pz - 0.772)
    c.keep(lambda px, py, pz: s * px - 0.125)
    gear("Arm" + side, [pad_, c.mesh(rubber_, 700)], (s * 0.14, 0, 0.88))
# a torch in a holster on one leg, a big pocket on the other
x = -FOOT
hold = [lathe(band(0.1125, z - 0.008, z + 0.008, 0.09), web, 32, (x, 0, 0)) for z in (0.385,)]
hold += [slab((x - 0.112, 0.0, 0.37), (0.02, 0.036, 0.05), 0.012, rubber_), strand([(x - 0.118, 0.0, 0.36), (x - 0.118, 0.0, 0.43)], [0.021] * 2, plate, 14, 1), strand([(x - 0.118, 0.0, 0.43), (x - 0.118, 0.0, 0.452)], [0.028] * 2, violet, 14, 1)]
gear("LegR", hold, (x, 0, HIP))
x = FOOT
gear("LegL", [slab((x + 0.106, 0.002, 0.365), (0.018, 0.05, 0.052), 0.012, armor), slab((x + 0.112, 0.002, 0.4), (0.018, 0.053, 0.019), 0.008, web), ball((x + 0.131, 0.002, 0.391), 0.0075, violet, detail=10)], (x, 0, HIP))
bpy.data.objects.remove(base)

bpy.context.view_layer.update()
smaller = BIG
for obj in HEAD + BODY:
    obj.data.transform((smaller if obj in HEAD else Matrix()) @ obj.matrix_world)
    obj.matrix_world = Matrix()
    most = 7000 if obj in HEAD or obj.name.startswith("Back_") else 3600
    most = 26000 if obj.name == "Hat_heat" else 9500 if obj.name in ("Face_skull", "Outfit_heat") else most
    if len(obj.data.polygons) > most * 0.8:
        slim(obj, most)
for obj in KIT:
    slim(obj, 4200)
shade_corners()
count()
save(OUT)
