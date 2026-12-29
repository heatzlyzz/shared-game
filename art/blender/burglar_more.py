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
from burglar_faces import skull
from mathutils import Matrix, Vector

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
chin = Surface(skull("muscle", None, 4500, False))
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

bpy.context.view_layer.update()
smaller = BIG
for obj in HEAD + BODY:
    obj.data.transform((smaller if obj in HEAD else Matrix()) @ obj.matrix_world)
    obj.matrix_world = Matrix()
    if len(obj.data.polygons) > 5000:
        slim(obj, 7000)
shade_corners()
count()
save(OUT)
