"""The player's burglar. Cosmetics are separate parts named Hat_*, Face_* and Back_*.

Materials Shirt, Stripe, Pants and Glove are recolored in Godot by the chosen outfit.
Legs, arms and head are chains of parts, moved by shared/avatar.gd.
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from clay import *
from people import *
from burglar_body import *
from burglar_faces import *
from mathutils import Matrix
import numpy as np

OUT, PICTURE = sys.argv[sys.argv.index("--") + 1:][:2]
reset()
shirt = cloth(material("Shirt", (0.13, 0.13, 0.17), 0.95), "knit", 0.4)
stripe = cloth(material("Stripe", (0.94, 0.93, 0.9), 0.95), "knit", 0.4)
pants = cloth(material("Pants", (0.16, 0.18, 0.27), 0.95), "weave", 0.15)
glove = material("Glove", (0.96, 0.69, 0.13), 0.38)
skin = material("Skin", (0.95, 0.72, 0.57), 0.5)
fold = material("Fold", (0.8, 0.5, 0.4), 0.6)
blush = material("Blush", (0.95, 0.53, 0.45), 0.5)
white = material("White", (0.96, 0.95, 0.92), 0.35)
eyes = material("EyeWhite", (1, 1, 1), 0.12)
iris = material("Iris", (0.24, 0.5, 0.42), 0.15)
dark = material("Dark", (0.07, 0.07, 0.1), 0.65)
ink = material("Ink", (0.02, 0.02, 0.03), 0.08)
mouth = material("Mouth", (0.3, 0.06, 0.07), 0.5)
shine = material("Shine", (1, 1, 1), 0.2, emission=0.8)
hair = material("Hair", (0.55, 0.27, 0.12), 0.75)
hair_light = material("HairLight", (0.72, 0.38, 0.17), 0.7)
denim = cloth(material("Denim", (0.25, 0.42, 0.62), 0.9), "weave", 0.5)
red = material("Red", (0.82, 0.15, 0.15), 0.6)
wine = material("Wine", (0.5, 0.07, 0.12), 0.8)
gold = material("Gold", (1.0, 0.74, 0.22), 0.28, 0.75)
teal = material("Teal", (0.16, 0.58, 0.58), 0.55)
thread = material("Thread", (0.93, 0.85, 0.66), 0.9)
leather = material("Leather", (0.48, 0.28, 0.15), 0.6)
sack = cloth(material("Sack", (0.74, 0.56, 0.35), 0.98), "weave", 0.9)
sack_dark = cloth(material("SackPatch", (0.55, 0.38, 0.22), 0.98), "weave", 0.7)
twine = material("Twine", (0.86, 0.74, 0.5), 0.95)
felt = cloth(material("Felt", (0.09, 0.08, 0.11), 0.85), "weave", 0.12)
yellow = material("Yellow", (1.0, 0.78, 0.2), 0.55)
pink = material("Pink", (0.97, 0.42, 0.64), 0.5)
brown = material("Brown", (0.42, 0.24, 0.13), 0.9)
glass = material("Lens", (0.07, 0.07, 0.13), 0.05, 0.2)
BAND = 0.088
rng = random.Random(4)
shoe = cloth(material("Shoe", (0.82, 0.2, 0.15), 0.9), "weave", 0.4)

# --- body: a striped jumper over a proud belly, a collar to hide in and a ribbed hem ---
top = jumper(shirt, 3200)
skin_of_top = Surface(top)
stripes(top, stripe, BAND)
color(top, shirt, lambda x, y, z: 0.545 - z)  # no sliver of a stripe above the hem
wrap(top, (0, 0, 0), (0, 0, 1), 72)
collar = lathe(band(0.176, 0.9, 1.012, 0.09), shirt, 112, ribs=28, depth=0.014, stretch=(1, 0.95, 1), turn=(5, 3, 0))
under = lathe(band(0.166, 0.872, 0.935, 0.08), shirt, 112, ribs=28, depth=0.012, stretch=(1, 0.95, 1), turn=(0, -4, 0))
hem = lathe(band(0.247, 0.45, 0.515, 0.17), shirt, 168, ribs=42, depth=0.013, stretch=(1, 0.9, 1))
hips = boxwrap(fuse([ball((0, 0.005, 0.46), (0.222, 0.195, 0.085)), ball((FOOT, 0, 0.42), 0.104), ball((-FOOT, 0, 0.42), 0.104)], pants, 0.012, 6, 900))
body = [top, collar, under, hem, hips]
body = part("Body", body)

# --- head ---
head, on = make_head("rookie", body)

# --- legs: trousers with a turned-up end, and old sneakers for sneaking ---
rubber = material("Rubber", (0.93, 0.9, 0.82), 0.55)
grip = material("Grip", (0.6, 0.33, 0.2), 0.8)
for s, side in SIDES:
    x = s * FOOT
    knee, ankle = (x, -0.004, KNEE), (x, 0.004, ANKLE)
    c = Sculpt((x - 0.18, -0.19, 0.06), (x + 0.18, 0.19, 0.6), 0.0064)
    c.add(c.line([(s * 0.108, 0.004, 0.47), (x, -0.002, 0.37), knee, (x, 0.004, 0.2), (x, 0.004, 0.135)], [0.112, 0.104, 0.091, 0.094, 0.1]))
    c.fold([(x - 0.075, -0.066, 0.262), (x - 0.01, -0.1, 0.25), (x + 0.07, -0.07, 0.266)], 0.0085, 0.012)
    c.fold([(x - 0.07, -0.066, 0.214), (x + 0.02, -0.096, 0.202), (x + 0.075, -0.06, 0.22)], 0.0075, 0.012)
    c.fold([(x - 0.075, 0.066, 0.3), (x, 0.1, 0.284), (x + 0.07, 0.07, 0.302)], 0.008, 0.013)
    c.fold([(x + s * 0.104, 0.004, 0.44), (x + s * 0.1, 0.004, 0.28), (x + s * 0.097, 0.004, 0.17)], -0.005, 0.006)
    trouser = c.mesh(pants, 1500)
    on_leg = Surface(trouser)
    leg = part("Leg" + side, [boxwrap(trouser)], (x, 0, HIP))  # right above the knee, or the halves would not meet
    pieces = [boxwrap(lathe(band(0.112, 0.122, 0.176, 0.07), pants, 40, (x, 0.004, 0), turn=(0, s * 2, 0)))]
    shin = part("Shin" + side, pieces, knee, leg)
    # the shoe: a rubber sole, canvas over it, a toe cap, a tongue and laces that are nearly undone
    tip = x + s * 0.012
    outline = lambda k: [(tip, -0.178, 0), (x + s * 0.004, -0.07, 0), (x, 0.03, 0)]
    c = Sculpt((x - 0.16, -0.32, -0.01), (x + 0.16, 0.17, 0.22), 0.0058)
    c.add(c.ellipse((tip, -0.17, 0.052), (0.09, 0.1, 0.054)))
    c.add(c.line([(tip, -0.12, 0.058), (x, -0.045, 0.082), (x, 0.022, 0.1)], [0.066, 0.07, 0.074]), 0.05)
    c.add(c.line([(x, 0.03, 0.06), (x, 0.022, 0.108)], [0.08, 0.066]), 0.03)
    c.keep(lambda px, py, pz: pz - 0.022)
    upper = boxwrap(c.mesh(shoe, 1300))
    on_shoe = Surface(upper)
    def sole(low, high, grow, mat, triangles):
        k = Sculpt((x - 0.17, -0.33, -0.012), (x + 0.17, 0.18, 0.09), 0.0056)
        k.add(k.line([(p[0], p[1], 0.03) for p in outline(0)], [0.094 + grow, 0.078 + grow, 0.08 + grow]), 0.0)
        k.cut(-np.minimum(k.at[2] - low, high - k.at[2]), 0.008)
        return k.mesh(mat, triangles)
    pieces = [upper, sole(0.0, 0.017, 0.004, grip, 260), sole(0.012, 0.047, 0.008, rubber, 460), sole(0.026, 0.034, 0.0105, red, 260)]
    pieces.append(patch(upper, rubber, lambda px, py, pz: min(-0.2 - 0.9 * (px - tip) ** 2 / 0.09 - py, pz - 0.03), 0.001, 0.006, 2))
    top_of = lambda px, py, lift: on_shoe.out((x, py + 0.02, 0.06), (px - x, -0.02, 0.09), lift)
    for i, y in enumerate((-0.168, -0.146, -0.124)):  # laces
        r = 0.03 + 0.004 * i
        pieces.append(strand([top_of(x - r, y, 0.0045), top_of(x, y - 0.007, 0.008), top_of(x + r, y + 0.006, 0.0045)], [0.0056, 0.0064, 0.0056], white, 7, 4))
        for w in (-1, 1):
            pieces.append(ball(top_of(x + w * (r + 0.004), y, 0.002), 0.0075, white, detail=8))
    knot = top_of(x, -0.112, 0.011)
    pieces.append(ball(knot, 0.012, white, detail=12))
    for w in (-1, 1):
        pieces.append(strand([knot, knot + Vector((w * 0.034, -0.02, 0.006)), knot + Vector((w * 0.058, -0.026, -0.016)), knot + Vector((w * 0.032, -0.022, -0.012)), knot], [0.0056] * 2, white, 7, 4))
        pieces.append(strand([knot, knot + Vector((w * 0.022, -0.03, 0.0)), knot + Vector((w * 0.05, -0.046, -0.022))], [0.0052] * 2, white, 7, 3))
    pieces.append(box((x, 0.106, 0.084), (0.026, 0.012, 0.05), red))
    part("Foot" + side, pieces, ankle, shin)

# --- arms: sleeves in rubber gloves, because this burglar cleans up ---
SHOULDER, ELBOW, WRIST = (0.14, 0, 0.88), (0.235, 0.004, 0.735), (0.272, -0.035, 0.6)
flip = lambda p, s: Vector((p[0] * s, p[1], p[2]))
for s, side in SIDES:
    shoulder, elbow, wrist = (flip(p, s) for p in (SHOULDER, ELBOW, WRIST))
    c = Sculpt((s * 0.2 - 0.17, -0.15, 0.5), (s * 0.2 + 0.17, 0.13, 1.0), 0.006)
    c.add(c.line([(s * 0.115, 0, 0.885), (s * 0.19, 0.002, 0.815), elbow, (s * 0.262, -0.015, 0.66), wrist], [0.08, 0.073, 0.064, 0.063, 0.057]))
    c.wrinkles(elbow, wrist, 0.005, 1.3, 1.2, 3 + s)
    sleeve = c.mesh(shirt, 1300)
    stripes(sleeve, stripe, BAND * 0.8, slant=(s * -0.55, 0, 0))
    color(sleeve, shirt, lambda x, y, z: z - 0.55 * abs(x) > 0.795)  # dark where it grows out of the jumper
    wrap(sleeve, wrist, shoulder, 28)
    arm = part("Arm" + side, [sleeve], shoulder)
    # a glove with a palm, three fingers that do not stick together, and a thumb
    palm = flip((0.285, -0.058, 0.492), s)
    p = lambda a, b, d: Vector((palm.x + s * a, palm.y + b, palm.z + d))
    c = Sculpt((palm.x - 0.11, palm.y - 0.17, palm.z - 0.17), (palm.x + 0.11, palm.y + 0.13, palm.z + 0.16), 0.0042)
    c.add(c.block(tuple(palm), (0.036, 0.059, 0.05), 0.033, turn=(0, s * -5, 0)))
    c.add(c.line([wrist, tuple(p(-0.002, 0.004, 0.03))], [0.042, 0.043]), 0.03)
    for i, (y, long, r) in enumerate(((-0.045, 0.078, 0.0212), (0.0, 0.092, 0.0225), (0.044, 0.076, 0.0205))):
        fan = (i - 1) * 0.014
        c.add(c.line([p(0.004, y, -0.03), p(0.009, y + fan * 0.6, -0.03 - long * 0.5), p(-0.012, y + fan, -0.03 - long), ], [r * 1.02, r, r * 0.96]), 0.006)
    c.add(c.line([p(-0.008, -0.036, 0.022), p(-0.024, -0.082, 0.004), p(-0.03, -0.1, -0.032)], [0.027, 0.0245, 0.0225]), 0.012)
    for y in (-0.024, 0.022):  # seams on the back of the hand
        c.fold([p(0.036, y, 0.03), p(0.037, y * 1.05, -0.022)], 0.0055, 0.0055)
    hand = c.mesh(glove, 2300)
    on_hand = Surface(hand)
    # the flared rubber cuff with its rolled edge
    flare = lathe([(0.044, -0.05), (0.05, -0.05), (0.056, -0.028), (0.067, 0.008), (0.077, 0.034), (0.085, 0.038), (0.088, 0.047), (0.082, 0.055), (0.072, 0.05), (0.054, 0.02)], glove, 40, wrist, turn=(-14, s * -14, 0))
    part("Fore" + side, [flare, hand], elbow, arm)

# --- hats ---
def hat(name, pieces, parent=head):
    return part(name, pieces, (0, 0, 0), parent)


crown_shape = [(0.215, 1.5), (0.238, 1.535), (0.234, 1.575), (0.212, 1.62), (0.172, 1.66), (0.115, 1.69), (0.05, 1.705), (0.012, 1.708)]
knitted = lathe([(r, z, 1 - i / 8) for i, (r, z) in enumerate(crown_shape)], shirt, 128, ribs=32, depth=0.014, stretch=(1, 0.95, 1), at=(0, 0.012, 0))
less = knitted.modifiers.new("less", "DECIMATE")
less.ratio = 0.6
bpy.ops.object.modifier_apply(modifier="less")
wrap(knitted, (0, 0.012, 0), (0, 0.012, 1), 64)
cuff = wrap(lathe(band(0.254, 1.482, 1.56, 0.205), shirt, 168, ribs=42, depth=0.017, stretch=(1, 0.95, 1), at=(0, 0.012, 0), turn=(-4, 0, 0)), (0, 0, 0), (0, 0, 1), 72)
label = [box((0.104, -0.212, 1.521), (0.052, 0.014, 0.032), red, (0, 0, 23))]
beanie = hat("Hat_beanie", [knitted, cuff] + label)
part("Bobble", [fluff((0, 0.012, 1.752), 0.062, stripe)], (0, 0.012, 1.7), beanie)

cone = lathe([(0.15, 1.555), (0.152, 1.56), (0.1, 1.71), (0.05, 1.86), (0.008, 1.97)], pink, 48, (0, 0, 0))
stripes(cone, yellow, 0.055, slant=(0.7, 0, 0))
paper = [cone, lathe(band(0.166, 1.548, 1.578, 0.13), teal, 160, ribs=20, depth=0.016)]
for i in range(14):  # confetti dots
    a, z = i * 2.4, 1.6 + i * 0.022
    r = 0.152 - (z - 1.56) * 0.35
    paper.append(ball((math.sin(a) * r, -math.cos(a) * r, z), 0.0095, (teal, white, red)[i % 3], detail=8))
paper += [strand([(s * 0.15, -0.01, 1.56), (s * 0.247, -0.03, 1.42), (s * 0.2, -0.1, 1.27), (0, -0.125, 1.185)], [0.0028] * 2, white, 5, 6) for s in (-1, 1)]
party = hat("Hat_party", paper)
part("Streamers", [fluff((0, 0, 1.975), 0.038, yellow, 60, 3, 0.9)] + [strand([(0, 0, 1.97), (math.sin(a) * 0.05, math.cos(a) * 0.05, 2.0), (math.sin(a) * 0.085, math.cos(a) * 0.085, 1.955), (math.sin(a) * 0.075, math.cos(a) * 0.075, 1.9)],
     [0.006, 0.006, 0.005], (teal, red, pink)[i % 3], 5, 4, 0.4) for i, a in enumerate([math.tau * i / 9 for i in range(9)])], (0, 0, 1.95), party)

dome = [(0.238, 1.51), (0.246, 1.52), (0.244, 1.56), (0.225, 1.61), (0.183, 1.655), (0.12, 1.687), (0.05, 1.7), (0.008, 1.702)]
cap = lathe(dome, red, 96, (0, 0.012, 0), (1, 0.95, 1))
color(cap, yellow, lambda x, y, z: math.sin(math.atan2(x, -y + 0.012) * 3) * math.hypot(x, y - 0.012))
panels = [strand([(math.sin(a) * r * 1.004, 0.012 - math.cos(a) * r * 0.955, z + 0.001) for r, z in dome[1:]], [0.004] * 2, thread, 5, 3) for a in [math.tau * i / 6 for i in range(6)]]
peak = []
for row in range(7):
    for j in range(17):
        a, t = math.radians(-62 + 124 * j / 16), row / 6
        r = 0.23 + t * 0.12 * math.cos(a) ** 0.6
        peak.append((math.sin(a) * r, 0.012 - math.cos(a) * r * 0.95, 1.52 - 0.03 * t * t - 0.05 * math.sin(a) ** 2 * t))
peak = shape(peak, [(r * 17 + j, r * 17 + j + 1, r * 17 + j + 18, r * 17 + j + 17) for r in range(6) for j in range(16)], teal)
peak.modifiers.new("s", "SOLIDIFY").thickness = 0.012
select(peak)
bpy.ops.object.modifier_apply(modifier="s")
spin_cap = hat("Hat_propeller", [cap, peak, lathe(band(0.252, 1.505, 1.53, 0.22), teal, 64, (0, 0.012, 0), (1, 0.95, 1)), ball((0, 0.012, 1.704), (0.022, 0.022, 0.014), teal),
                                 strand([(0, 0.012, 1.7), (0, 0.012, 1.765)], [0.008, 0.006], gold, 10, 2)] + panels)
blades = [ball((0, 0.012, 1.772), (0.02, 0.02, 0.016), red)]
for s, mat in ((1, yellow), (-1, teal)):
    blades.append(ball((s * 0.09, 0.012, 1.772), (0.085, 0.032, 0.007), mat, (s * 24, 0, 0)))
part("Propeller", blades, (0, 0.012, 1.77), spin_cap)

tall = lathe([(0.17, 1.53), (0.176, 1.55), (0.172, 1.66), (0.18, 1.78), (0.192, 1.86), (0.19, 1.876), (0.18, 1.88), (0.03, 1.872)], felt, 64, (0, 0.012, 0))
brim = []
for r, z in ((0.17, 1.535), (0.2, 1.53), (0.25, 1.528), (0.292, 1.532), (0.3, 1.54), (0.292, 1.548), (0.25, 1.543), (0.2, 1.545), (0.17, 1.553)):
    for j in range(64):
        a = math.tau * j / 64
        brim.append((math.sin(a) * r, 0.012 - math.cos(a) * r * 0.95, z + max(0.0, r - 0.2) * 0.75 * math.sin(a) ** 2 * abs(math.sin(a)) ))
brim = shape(brim, [(k * 64 + j, k * 64 + (j + 1) % 64, k * 64 + 64 + (j + 1) % 64, k * 64 + 64 + j) for k in range(8) for j in range(64)], felt)
feather = [strand([(0.17, -0.03, 1.57), (0.205, -0.01, 1.7), (0.225, 0.03, 1.83), (0.2, 0.08, 1.93)], [0.004, 0.003, 0.002], thread, 5, 6)]
for i in range(16):
    t = i / 15
    at = curve([(0.17, -0.03, 1.57), (0.205, -0.01, 1.7), (0.225, 0.03, 1.83), (0.2, 0.08, 1.93)], 5)[min(3 + int(t * 12), 15)]
    for w in (-1, 1):
        feather.append(tuft(at, (0.15 * w, 0.75 * w, 0.8), 0.055 * math.sin(0.5 + t * 2.4), 0.011, teal if i % 5 else yellow, (0, 0, 0.008), 5))
card = [(-0.03, 0.0), (0.03, 0.0), (0.03, 0.085), (-0.03, 0.085)]
card = shape([(-0.13 + x * 0.83, -0.123 - x * 0.55 - (0.004 if k else 0), 1.575 + z) for k in (0, 1) for x, z in card], [(0, 1, 2, 3), (4, 5, 6, 7), (0, 1, 5, 4), (1, 2, 6, 5), (2, 3, 7, 6), (3, 0, 4, 7)], white, False)
hat("Hat_top", [boxwrap(tall), boxwrap(brim), lathe(band(0.184, 1.553, 1.603, 0.15), wine, 64, (0, 0.012, 0)), card, ball((-0.132, -0.131, 1.638), (0.011, 0.003, 0.013), red, (0, 45, 34), 10),
                ball((0.165, -0.055, 1.578), (0.02, 0.02, 0.02), gold)] + feather)

gems = [lathe(band(0.226, 1.5, 1.545, 0.19), white, 72, (0, 0.012, 0), (1, 0.95, 1))]
for i in range(16):  # fur trim with dark spots
    a = math.tau * i / 16
    gems.append(ball((math.sin(a) * 0.224, 0.012 - math.cos(a) * 0.214, 1.523 + 0.008 * (-1) ** i), (0.0065, 0.0065, 0.011), dark, detail=8))
metal = lathe([(0.19, 1.54), (0.2, 1.542), (0.204, 1.575), (0.2, 1.605), (0.19, 1.607)], gold, 72, (0, 0.012, 0), (1, 0.95, 1))
gems.append(metal)
for z in (1.553, 1.598):
    gems.append(ring((0, 0.012, z), 0.203, 0.0065, gold, stretch=(1, 0.95, 1)))
for i in range(8):
    a = math.tau * i / 8
    out = Vector((math.sin(a), -math.cos(a) * 0.95, 0))
    mid = Vector((0, 0.012, 0))
    tip = 0.105 if i % 2 == 0 else 0.07
    gems.append(strand([mid + out * 0.196 + Vector((0, 0, 1.59)), mid + out * 0.206 + Vector((0, 0, 1.59 + tip * 0.5)), mid + out * 0.226 + Vector((0, 0, 1.6 + tip))], [0.042, 0.032, 0.012], gold, 12, 4, 0.35))
    gems.append(ball(mid + out * 0.228 + Vector((0, 0, 1.612 + tip)), 0.017, gold if i % 2 else red, detail=16))
    gems.append(ball(mid + out * 0.205 + Vector((0, 0, 1.576)), (0.018, 0.018, 0.015), (red, teal)[i % 2], detail=14))
velvet = fuse([ball((math.sin(a) * 0.07, 0.012 + math.cos(a) * 0.07, 1.635), (0.098, 0.095, 0.075)) for a in [math.tau * i / 5 for i in range(5)]] + [ball((0, 0.012, 1.58), (0.18, 0.17, 0.07))], wine, 0.012, 3, 1100)
hat("Hat_crown", gems + [velvet, ball((0, 0.012, 1.715), 0.018, gold, detail=16)])

# a hen asleep on a nest
nest = [lathe([(0.19, 1.54), (0.21, 1.55), (0.205, 1.59), (0.18, 1.61), (0.1, 1.585)], leather, 40, (0, 0.02, 0))]
for i in range(70):
    a = rng.uniform(0, math.tau)
    z, r = rng.uniform(1.545, 1.615), rng.uniform(0.185, 0.215)
    b = a + rng.uniform(0.35, 0.6) * rng.choice((-1, 1))
    c = (a + b) / 2
    nest.append(strand([(math.sin(t) * r * k, 0.02 - math.cos(t) * r * k, z + dz) for t, k, dz in ((a, 1.05, rng.uniform(-0.02, 0.03)), (c, 1.03, 0), (b, 1.08, rng.uniform(-0.02, 0.025)))], [0.0045, 0.0045, 0.003], (thread, twine, yellow)[i % 3], 4, 2))
hen = fuse([ball((0, 0.05, 1.68), (0.142, 0.165, 0.1)), ball((0, -0.06, 1.71), (0.1, 0.09, 0.085)), ball((0, 0.19, 1.74), (0.062, 0.07, 0.07))], white, 0.0095, 5, 1800)
nest.append(hen)
for i in range(5):
    x = -0.05 + i * 0.025
    nest.append(strand([(x * 0.6, 0.2, 1.74), (x * 1.3, 0.26, 1.82), (x * 2.0, 0.285, 1.87)], [0.026, 0.024, 0.008], white, 8, 3))
for s in (-1, 1):
    for i in range(4):
        nest.append(strand([(s * 0.12, -0.03, 1.715 - i * 0.022), (s * (0.152 - i * 0.002), 0.06, 1.7 - i * 0.02), (s * 0.125, 0.15 + 0.02 * (3 - i), 1.72 - i * 0.022)], [0.006, 0.027, 0.008], white if i % 2 == 0 else thread, 8, 3, 0.9))
nest += [ball((-0.15, -0.09, 1.61), (0.026, 0.024, 0.032), thread, (0, -20, 0))]
nest = hat("Hat_chicken", nest)
hen_head = [fuse([ball((0, -0.09, 1.79), (0.06, 0.06, 0.062)), tube([(0, -0.055, 1.71), (0, -0.085, 1.79)], [0.07, 0.056])], white, 0.008, 4, 900),
            strand([(0, -0.142, 1.79), (0, -0.166, 1.785), (0, -0.188, 1.77)], [0.02, 0.016, 0.004], yellow, 10, 3, 0.7)]
hen_head += [ball((s * 0.011, -0.148, 1.757), (0.01, 0.01, 0.019), red, detail=12) for s in (-1, 1)]
hen_head += [ball((0, -0.12 + i * 0.03, 1.853 - (i - 1) ** 2 * 0.006), (0.0115, 0.019, 0.024 - (i - 1) ** 2 * 0.004), red, detail=14) for i in (0, 1, 2)]
hen_head += [strand([(s * 0.03, -0.142, 1.802), (s * 0.043, -0.138, 1.793), (s * 0.052, -0.122, 1.8)], [0.003, 0.0045, 0.003], dark, 6, 3) for s in (-1, 1)]
part("HenHead", hen_head, (0, -0.05, 1.72), nest)

# --- faces (the mask is in burglar_faces.py, cut for every head) ---
def glasses(mat, thick, outline, lens, front=0.292):
    """Rims, lenses, bridge and arms that hook behind the ears."""
    pieces = []
    for s in (-1, 1):
        edge = [Vector((s * (0.093 + x), -front + 0.55 * (0.093 + x) ** 2 * 2.2, 1.392 + z)) for x, z in outline]
        middle = sum(edge, Vector()) / len(edge)
        pieces.append(strand(edge + [edge[0]], [thick] * 2, mat, 8, 2))
        verts = [middle + Vector((0, -0.014, 0))] + [middle + (p - middle) * 0.55 + Vector((0, -0.010, 0)) for p in edge] + edge
        n = len(edge)
        pieces.append(shape(verts, [(0, 1 + i, 1 + (i + 1) % n) for i in range(n)] + [(1 + i, 1 + n + i, 1 + n + (i + 1) % n, 1 + (i + 1) % n) for i in range(n)], lens))
        far = max(edge, key=lambda p: p.x * s)
        pieces.append(strand([far, Vector((s * 0.243, -0.15, 1.405)), Vector((s * 0.262, 0.0, 1.402)), Vector((s * 0.258, 0.06, 1.37))], [thick * 1.1, thick, thick, thick * 1.2], mat, 8, 5))
        pieces.append(ball((s * 0.03, -front + 0.012, 1.365), (0.007, 0.01, 0.013), mat, detail=10))
    pieces.append(strand([(-0.024, -front, 1.402), (0, -front - 0.008, 1.413), (0.024, -front, 1.402)], [thick, thick * 1.2, thick], mat, 8, 4))
    return pieces


oval = [(math.cos(math.tau * i / 28), math.sin(math.tau * i / 28)) for i in range(28)]
cool = [(0.078 * abs(c) ** 0.75 * (1 if c > 0 else -1) * (1 + 0.06 * z), 0.056 * abs(z) ** 0.7 * (1 if z > 0 else -1) + 0.012 * c) for c, z in oval]
glare = []
for s in (-1, 1):
    for x, wide in ((0.055, 0.009), (0.08, 0.004)):
        spots = [Vector((s * 0.0 + (s * 0.093 - 0.093) + x + dx, 0, 1.392 + dz)) for dx, dz in ((0, -0.022), (0.026, 0.022))]
        glare.append(strand([p + Vector((0, -0.292 + 1.21 * p.x ** 2 - 0.0145, 0)) for p in spots], [wide, wide], shine, 6, 2, 0.12))
hat("Face_shades", glasses(gold, 0.0068, cool, glass) + glare)
star = []
for i in range(10):
    r = 0.093 if i % 2 == 0 else 0.053
    a, b = math.tau * i / 10, math.tau * (i + 1) / 10
    q = 0.053 if i % 2 == 0 else 0.093
    star += [(math.sin(a) * r, math.cos(a) * r), ((math.sin(a) * r + math.sin(b) * q) / 2, (math.cos(a) * r + math.cos(b) * q) / 2)]
tint = material("PinkLens", (0.55, 0.1, 0.4), 0.05, 0.3)
rims = glasses(pink, 0.0105, star, tint, 0.3)
rims += [ball((s * (0.093 + math.sin(a) * 0.093), -0.311 + 1.21 * (0.093 + math.sin(a) * 0.093) ** 2, 1.392 + math.cos(a) * 0.093), 0.0085, yellow, detail=10) for s in (-1, 1) for a in [math.tau * i / 5 for i in range(5)]]
hat("Face_stars", rims)
locks = []
for s in (-1, 1):
    for i in range(9):
        t = i / 8 - 0.5
        lift = t * 0.028
        path = [on.front(s * 0.004, 1.287 + lift, 0.012), on.front(s * 0.062, 1.27 + lift * 1.5, 0.03), on.front(s * 0.125, 1.262 + lift, 0.03), on.front(s * 0.172, 1.3 + lift * 0.6, 0.03)]
        path += [path[-1] + Vector((s * 0.022, -0.006, 0.034)), path[-1] + Vector((s * 0.0, -0.014, 0.05)), path[-1] + Vector((-s * 0.014, -0.014, 0.034))]
        locks.append(strand(path, [0.01, 0.0145, 0.0125, 0.009, 0.007, 0.006, 0.003], brown if i % 3 else leather, 6, 4))
hat("Face_mustache", locks)

# --- backs ---
def back(name, pieces):
    return part(name, pieces, (0, 0, 0), body)


center = Vector((0, 0.335, 0.8))
bag = fuse([ball(center, (0.225, 0.17, 0.215)), ball((0.09, 0.4, 0.7), (0.12, 0.11, 0.1)), ball((-0.1, 0.4, 0.75), (0.11, 0.11, 0.12)), ball((0.07, 0.41, 0.88), (0.1, 0.09, 0.09)),
            tube([(0, 0.32, 0.95), (0, 0.29, 1.07)], [0.13, 0.062])] + [tube([(math.sin(a) * 0.055, 0.29 + math.cos(a) * 0.05, 1.06), (math.sin(a) * 0.1, 0.3 + math.cos(a) * 0.085, 0.99), (math.sin(a) * 0.16, 0.32 + math.cos(a) * 0.12, 0.9)], [0.014, 0.02, 0.008])
            for a in [math.tau * i / 9 for i in range(9)]], sack, 0.0105, 3, 3600)
on_bag = Surface(bag)
frill = []
for k, (r, z) in enumerate(((0.05, 1.075), (0.07, 1.1), (0.095, 1.13), (0.108, 1.155), (0.095, 1.152), (0.06, 1.115), (0.03, 1.09))):
    for j in range(54):
        a = math.tau * j / 54
        q = r * (1 + 0.16 * math.sin(a * 9) * min(1, k / 2))
        frill.append((math.sin(a) * q, 0.285 + math.cos(a) * q * 0.9, z + 0.012 * math.sin(a * 5 + 1) * min(1, k / 3)))
frill = shape(frill, [(k * 54 + j, k * 54 + (j + 1) % 54, k * 54 + 54 + (j + 1) % 54, k * 54 + 54 + j) for k in range(6) for j in range(54)], sack)
loot = [boxwrap(bag, 0.045), boxwrap(frill, 0.045)]
loot += [rope([(math.sin(a) * 0.066, 0.29 + math.cos(a) * 0.061, z + i * 0.0006) for i, a in enumerate([math.tau * i / 12 for i in range(13)])], 0.0105, twine, steps=6) for z in (1.066, 1.083)]
tie = Vector((0.03, 0.35, 1.075))
loot += [ball(tie, 0.018, twine, detail=12), rope([tie, tie + Vector((0.03, 0.045, -0.03)), tie + Vector((0.035, 0.07, -0.1))], 0.009, twine), rope([tie, tie + Vector((-0.02, 0.05, -0.04)), tie + Vector((-0.045, 0.075, -0.085))], 0.009, twine)]
loot += [fluff(tie + Vector((0.035, 0.07, -0.108)), 0.013, twine, 24, 2), fluff(tie + Vector((-0.045, 0.075, -0.093)), 0.013, twine, 24, 5)]


def sewn(mat, x, z, wide, high, tilt):
    """A square patch with stitches on the back of the sack."""
    c, d = math.cos(math.radians(tilt)), math.sin(math.radians(tilt))
    local = lambda px, pz: ((px - x) * c + (pz - z) * d, -(px - x) * d + (pz - z) * c)
    pieces = [boxwrap(patch(bag, mat, lambda px, py, pz: min(wide - abs(local(px, pz)[0]), high - abs(local(px, pz)[1])) if py > 0.3 else -1, 0.002, 0.005), 0.04)]
    w, h = wide - 0.007, high - 0.007
    corners = [(-w, -h), (w, -h), (w, h), (-w, h), (-w, -h)]
    for (ax, az), (bx, bz) in zip(corners, corners[1:]):
        n = max(3, int((abs(bx - ax) + abs(bz - az)) / 0.018))
        for i in range(n):
            t = (i + 0.5) / n
            mx, mz = ax + (bx - ax) * t, az + (bz - az) * t
            nx, nz = (0.0, 0.011) if az == bz else (0.011, 0.0)
            ends = [on_bag.front(x + (mx + q * nx) * c - (mz + q * nz) * d, z + (mx + q * nx) * d + (mz + q * nz) * c, 0.007, -1) for q in (-1, 1)]
            pieces.append(strand(ends, [0.0028] * 2, thread, 5, 1))
    return pieces


loot += sewn(sack_dark, 0.125, 0.9, 0.05, 0.043, 14) + sewn(teal, -0.14, 0.67, 0.048, 0.042, -12)
# stamped on: an arrow that goes back home
arrow = lambda x, z: max(min(0.0125 - abs(math.hypot(x, z - 0.79) - 0.066), max(x, z - 0.79)), min(x + 0.062, -x * 1.0, 0.04 * (x + 0.062) / 0.062 - abs(z - 0.724)))
loot.append(patch(bag, dark, lambda px, py, pz: arrow(-px, pz) if py > 0.3 else -1, 0.0015, 0.0, 2))
strap_top = Vector((0.02, 0.32, 0.925))
sling = [rope([strap_top] + strap(skin_of_top) + [(-0.1, 0.26, 0.56)], 0.0145, twine)]
holder = back("Back_sack", sling)
part("SackBag", loot, (0, 0.27, 1.07), holder)

cape = []
ROWS, COLUMNS = 16, 40
for i in range(ROWS + 1):
    for j in range(COLUMNS + 1):
        u, v = j / COLUMNS * 2 - 1, i / ROWS
        width = 0.175 + 0.215 * v ** 0.8
        wave = math.sin(u * 13 + 0.6) * 0.03 * v ** 0.7 + math.sin(u * 6) * 0.012 * v
        cape.append((u * width, 0.125 + 0.06 * min(1, v * 4) + 0.17 * v - 0.13 * abs(u) ** 2.4 * (1 - 0.35 * v) + wave, 1.115 - 0.05 * u * u - 0.83 * v - 0.012 * math.cos(u * 13) * v))
wide = COLUMNS + 1
sheet = [(i * wide + j, i * wide + j + 1, i * wide + j + wide + 1, i * wide + j + wide) for i in range(ROWS) for j in range(COLUMNS)]
outer = shape(cape, sheet, red)
inner = shape([(x * 0.99, y - 0.011, z + 0.004) for x, y, z in cape], sheet, yellow)
trim = [strand([cape[i * wide + j] for i in range(ROWS + 1)], [0.009] * 2, gold, 6, 2) for j in (0, COLUMNS)] + [strand([cape[ROWS * wide + j] for j in range(0, wide, 1)], [0.009] * 2, gold, 6, 1)]
def star(x, y, z):
    """Above 0 inside a star with five points."""
    x, z = x / 0.095, (z - 0.8) / 0.095
    r, a = math.hypot(x, z), abs((math.atan2(x, z) / (math.tau / 5) + 0.5) % 1 - 0.5) * math.tau / 5
    return 0.095 * (0.309 / math.cos(a - math.radians(72)) - r) if y > 0 and r < 1.1 else -1


badge = [patch(outer, yellow, star, 0.003, 0.008, 3)]
top_hem = [Vector(p) + Vector((0, 0.004, -0.004)) for p in cape[:wide]]
trim.append(strand(top_hem, [0.019] * 2, red, 10, 1))  # rolled, so no rib of the collar comes through
neck = lathe(band(0.182, 0.9, 0.952, 0.11), red, 48, turn=(-3, 0, 0), stretch=(1, 0.95, 1))
holder = back("Back_cape", [neck, ball((0, -0.176, 0.915), (0.038, 0.016, 0.038), gold), ball((0, -0.19, 0.915), (0.016, 0.01, 0.016), teal)])
part("CapeCloth", [outer, inner] + trim + badge, (0, 0.13, 1.1), holder)

plush = cloth(material("Plush", (0.62, 0.4, 0.23), 1.0), "weave", 0.5)
bear = fuse([ball((0, 0.27, 0.83), (0.125, 0.105, 0.135)), ball((0, 0.275, 1.02), (0.115, 0.1, 0.1))] + [ball((s * 0.09, 0.27, 1.105), (0.042, 0.028, 0.042)) for s in (-1, 1)]
            + [tube([(s * 0.09, 0.27, 0.91), (s * 0.15, 0.2, 0.93), (s * 0.165, 0.1, 0.97)], [0.045, 0.042, 0.045]) for s in (-1, 1)]
            + [tube([(s * 0.075, 0.3, 0.74), (s * 0.12, 0.37, 0.7), (s * 0.125, 0.4, 0.69)], [0.05, 0.048, 0.05]) for s in (-1, 1)], plush, 0.0095, 4, 3000)
on_bear = Surface(bear)
teddy = [boxwrap(bear, 0.05), boxwrap(patch(bear, twine, lambda x, y, z: 1 - (x / 0.07) ** 2 - ((z - 0.82) / 0.085) ** 2 if y > 0.27 else -1, 0.001, 0.004), 0.05), ball((0, 0.365, 1.0), (0.05, 0.035, 0.04), twine), ball((0, 0.397, 1.015), (0.017, 0.011, 0.012), dark),
         stitches([on_bear.front(0, z, 0.002, -1) for z in (0.955, 0.93, 0.915)], thread), strand([(0, 0.4, 1.005), (0, 0.398, 0.99), (0.018, 0.392, 0.98)], [0.003] * 2, dark, 5, 3)]
for s in (-1, 1):
    teddy += [ball((s * 0.09, 0.295, 1.105), (0.027, 0.014, 0.027), twine), ball((s * 0.128, 0.445, 0.688), (0.034, 0.012, 0.034), twine)]
teddy += [ball(on_bear.front(-0.045, 1.05, 0.004, -1), 0.0145, ink, detail=14), ball(on_bear.front(-0.045, 1.05, 0.004, -1) + Vector((-0.004, 0.013, 0.005)), 0.004, shine, detail=8)]
button = on_bear.front(0.045, 1.05, 0.004, -1)  # the other eye is a button
teddy += [ball(button, (0.02, 0.008, 0.02), red, detail=16), strand([button + Vector((-0.008, 0.009, -0.008)), button + Vector((0.008, 0.009, 0.008))], [0.0028] * 2, thread, 5, 1), strand([button + Vector((0.008, 0.009, -0.008)), button + Vector((-0.008, 0.009, 0.008))], [0.0028] * 2, thread, 5, 1)]
teddy += [lathe(band(0.108, 0.925, 0.955, 0.06), red, 40, (0, 0.272, 0)), ball((0, 0.385, 0.935), (0.014, 0.012, 0.014), red, detail=12)] + [ball((s * 0.032, 0.385, 0.937), (0.03, 0.013, 0.021), red, (0, s * 16, 0)) for s in (-1, 1)]
teddy += [boxwrap(patch(bear, sack_dark, lambda x, y, z: min(0.026 - abs(x + 0.08), 0.024 - abs(z - 0.76)) if y > 0.3 else -1, 0.002, 0.004))]
holder = back("Back_teddy", [webbing(skin_of_top, (0, 0, 0.8), [(s * w, y, h) for w, y, h in ((0.35, 1, 0.75), (0.55, 0.5, 0.95), (0.55, -0.4, 0.95), (0.65, -1, 0.2), (0.8, -1, -0.5), (1, -0.4, -0.85), (1, 0.4, -0.85), (0.6, 1, -0.75))], 0.019, 0.0085, leather) for s in (-1, 1)])
part("Teddy", teddy, (0, 0.18, 0.95), holder)

for name, up in (("Hat_top", 0.035), ("Hat_party", 0.02), ("Streamers", 0.02)):  # above the hair
    bpy.data.objects[name].data.transform(Matrix.Translation((0, 0, up)))
# head, hats and faces were modeled large: this gives the body its proportions
for name in ("SackBag", "CapeCloth", "Teddy"):
    bpy.data.objects[name].location += BACK
shrink([head] + list(head.children_recursive))

settle({"Body": 6500, "Head": 6600, "Nose": 900, "Hair": 3000, "MouthSmile": 500, "MouthOh": 700, "MouthWorry": 400, "Hat_none": 2600, "EyeL": 2800, "EyeR": 2800, "LidL": 1300, "LidR": 1300, "UnderL": 900, "UnderR": 900, "BrowL": 420, "BrowR": 420,
         "ArmL": 5600, "ArmR": 5600, "LegL": 1900, "LegR": 1900, "FootL": 5400, "FootR": 5400, "Bobble": 1300, "Streamers": 1400, "Propeller": 500, "HenHead": 1800, "MaskTails": 500, "SackBag": 5200, "CapeCloth": 5200, "Teddy": 6000, "Hat_beanie": 3200, "Hat_party": 5000, "Hat_propeller": 5000, "Hat_top": 6000, "Hat_crown": 7000,
        "Hat_chicken": 8000, "Face_mask": 3500, "Face_shades": 2800, "Face_stars": 3000, "Face_mustache": 3500, "Back_sack": 1500, "Back_cape": 1200, "Back_teddy": 900})
shade_corners()
soften_sockets()
for s, side in SIDES:
    split("Leg" + side, "Shin" + side, (s * FOOT, -0.004, KNEE), (0, 0, -1), 0.092, pants)
    split("Arm" + side, "Fore" + side, flip(ELBOW, s), (s * 0.13, -0.04, -0.28), 0.0615, shirt)
count()
save(OUT)


LOOSE = {"Bobble": "Hat_beanie", "Streamers": "Hat_party", "Propeller": "Hat_propeller", "HenHead": "Hat_chicken", "MaskTails": "Face_mask", "SackBag": "Back_sack", "CapeCloth": "Back_cape", "Teddy": "Back_teddy"}


def wear(*names):
    names = names if any(n.startswith("Hat") for n in names) else names + ("Hat_none",)
    for obj in bpy.data.objects:
        name = LOOSE.get(obj.name, obj.name)
        if name.split("_")[0] in ("Hat", "Face", "Back"):
            obj.hide_render = name not in names
    for name in ("MouthOh", "MouthWorry"):
        bpy.data.objects[name].hide_render = True


wear("Hat_beanie", "Face_mask", "Back_sack")
preview(PICTURE, (0, 0, 0.88), 3.6, 25, 0.25)
shots(PICTURE, [("face", (0, 0, 1.42), 1.7, 20, 0.05), ("front", (0, 0, 0.88), 3.6, 0, 0.1), ("side", (0, 0, 0.88), 3.6, 90, 0.1), ("rear", (0, 0, 0.88), 3.6, 200, 0.3)])
montage(PICTURE.replace(".png", "_turn.png"), [PICTURE.replace(".png", "_%s.png" % n) for n in ("front", "side", "rear", "face")], 640, 4)
looks = [("Hat_party", "Face_stars"), ("Hat_propeller", "Face_mustache"), ("Hat_top", "Face_shades"), ("Hat_chicken", "Face_mask"), ("Hat_crown", "Face_mustache", "Back_cape"), ("Back_teddy",)]
files = []
for i, look in enumerate(looks):
    wear(*look)
    for name, angle in (("a", 25), ("b", 205)):
        shots(PICTURE, [("w%d%s" % (i, name), (0, 0, 0.98), 3.6, angle, 0.25)] if i > 3 else [("w%d%s" % (i, name), (0, 0, 1.5), 1.9, angle, 0.1)], 420)
        files.append(PICTURE.replace(".png", "_w%d%s.png" % (i, name)))
montage(PICTURE.replace(".png", "_wardrobe.png"), files, 420, 4)
