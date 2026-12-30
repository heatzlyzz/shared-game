"""A prize pickle, kept in its jar on a plinth since 1974."""
import os
import random
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from shapes import *
import shapes

reset()
random.seed(21)
oak = wood("Oak", (0.46, 0.31, 0.18))
brass = metal()
ink = matte("Ink", INK)
skin = glow("Pickle", (0.33, 0.4, 0.1), 0.12)
wart = glow("Warts", (0.46, 0.5, 0.18), 0.12)
dill = matte("Dill", (0.22, 0.32, 0.1))
seed = matte("Seeds", (0.62, 0.52, 0.28))
garlic = matte("Garlic", (0.8, 0.76, 0.62))
gingham = matte("Gingham", (0.72, 0.68, 0.6))
check = matte("Gingham red", (0.5, 0.12, 0.12))
blue = matte("Ribbon", (0.14, 0.23, 0.44))
silver = metal("Lid", (0.66, 0.6, 0.45))

# An eight sided plinth with a plate.
for low, high, r, bevel in ((0, 0.016, 0.121, 0.003), (0.016, 0.023, 0.112, 0.003), (0.023, 0.068, 0.103, 0.002), (0.068, 0.077, 0.112, 0.003)):
    corner = [(math.sin(math.tau * (i + 0.5) / 8) * r, math.cos(math.tau * (i + 0.5) / 8) * r) for i in range(8)]
    step = board((0, 0, 0), corner, high - low, oak, bevel, (90, 0, 0))
    step.location = (0, 0, (low + high) / 2)
plate((0, -0.0967, 0.0455), (0.074, 0.034), [("BIGGEST PICKLE", 0.0066, 0.0088), ("2ND PLACE", 0.0062, -0.0005), ("COUNTY FAIR 1974", 0.0045, -0.0095)], brass, ink)

# The jar, with a thick foot and a rounded shoulder.
Z = 0.077
lathe([(0, 0.001), (0.07, 0.001), (0.0775, 0.006), (0.0795, 0.014), (0.0795, 0.205), (0.0775, 0.222), (0.067, 0.238), (0.062, 0.243), (0.062, 0.262)], glass("Bowl", (0.86, 0.93, 0.88), 0.06), (0, 0, Z), 44, 2)
lathe([(0, 0.009), (0.068, 0.009), (0.0755, 0.016), (0.0755, 0.203), (0.0735, 0.2135), (0, 0.2135)], glass("Water", (0.55, 0.6, 0.2), 0.2), (0, 0, Z), 40, 1)
for z in (0.02, 0.2):
    ring((0, 0, Z + z), 0.0797, 0.0013, glass("Rim", (0.86, 0.93, 0.88), 0.35), around=44, sides=6)
# Lid under a gingham cloth, tied with a ribbon.
lathe([(0.064, 0.246), (0.0665, 0.247), (0.0665, 0.263), (0.0645, 0.266)], silver, (0, 0, Z), 60, 1, ridges=40, depth=0.012)
# A square of cloth, woven in checks, that folds down round the lid in pleats.
CELLS, FOLD = 22, 0.066
points, faces, checked = [], [], []
for i in range(CELLS * 2 + 1):
    for j in range(CELLS * 2 + 1):
        u, v = (i / CELLS - 1) * 0.094, (j / CELLS - 1) * 0.094
        flat, a = math.hypot(u, v), math.atan2(v, u)
        if flat < FOLD:
            points.append((u, v, Z + 0.2685 - 0.0015 * (flat / FOLD) ** 4))
        else:
            down = flat - FOLD
            pleat = math.sin(a * 13) * min(1, down / 0.018) * 0.0052
            wide = 0.0685 + pleat * (0.35 + down * 12) - 0.0035 * math.exp(-((down - 0.0125) / 0.005) ** 2) + max(0, down - 0.014) * 0.55
            points.append((math.cos(a) * wide, math.sin(a) * wide, Z + 0.267 - down * 0.86))
for i in range(CELLS * 2):
    for j in range(CELLS * 2):
        n = i * (CELLS * 2 + 1) + j
        faces.append([n, n + CELLS * 2 + 1, n + CELLS * 2 + 2, n + 1])
        checked.append((i // 2 + j // 2) % 2)
cloth = shapes._mesh(points, faces, gingham, crisp=80)
cloth.data.materials.append(check)
for face, on in zip(cloth.data.polygons, checked):
    face.material_index = on
thick = cloth.modifiers.new("thick", "SOLIDIFY")
thick.thickness = 0.0009
select(cloth)
bpy.ops.object.modifier_apply(modifier="thick")
ring((0, 0, Z + 0.2545), 0.0675, 0.0026, blue, around=48, sides=8, stretch=(1, 1, 1.4))
K = Vector((0.018, -0.0685, Z + 0.2545))
for s in (-1, 1):
    turned(loft([(0, 0, 0.0025, 0.0012), (-0.014, 0.003, 0.0065, 0.0013), (-0.026, 0.001, 0.0072, 0.0015), (-0.029, -0.003, 0.006, 0.001)], blue, 12, 4), K + Vector((0, -0.002, 0)), (0, s * 14, s * 72))
    turned(cutout((0, 0, 0), [(-0.0035, 0), (0.0035, 0), (0.0055, -0.034), (0.0, -0.029), (-0.0055, -0.034)], 0.001, blue), K + Vector((0, -0.0035, 0)), (5, s * -19, 0))
slab(K + Vector((0, -0.003, 0)), (0.0085, 0.006, 0.0095), 0.002, blue)

# The champion himself: slightly curved, with ridges and warts all over.
path = [(0.012, 0.0, 0.022), (0.004, 0.0, 0.035), (-0.008, 0.0, 0.075), (-0.009, 0.0, 0.12), (0.002, 0.0, 0.165), (0.014, 0.0, 0.19), (0.019, 0.0, 0.199)]
radii = [0.008, 0.024, 0.0355, 0.0375, 0.0325, 0.019, 0.006]
rope([(x, y, z + Z) for x, y, z in path], radii, skin, 40, 7, 9, 0.028)
line = curve_through([(*p, r) for p, r in zip(path, radii)], 9)
for i in range(120):
    p = line[random.randrange(4, len(line) - 4)]
    a = random.uniform(0, math.tau)
    out = Vector((math.cos(a), math.sin(a), 0))
    size = random.uniform(0.0011, 0.0026)
    ball(Vector((p[0], p[1], p[2] + Z)) + out * p[3] * 0.94, (size, size, size * 1.2), wart, detail=8)
rope([(0.019, 0, Z + 0.198), (0.024, 0.002, Z + 0.2065), (0.031, 0.003, Z + 0.2085)], [0.0036, 0.0026, 0.0032], dill, 10, 3)
# Dill, garlic and mustard seeds.
for x, y, turn in ((0.052, 0.012, 14), (-0.052, -0.02, -10), (-0.03, 0.05, 6)):
    stem = [Vector((x, y, Z + 0.02)), Vector((x + turn * 0.0004, y, Z + 0.09)), Vector((x - turn * 0.0004, y, Z + 0.175))]
    rope(stem, [0.0013, 0.0011, 0.0006], dill, 5, 4)
    for i in range(34):
        t = 0.25 + 0.75 * i / 33
        at = stem[1].lerp(stem[2], (t - 0.5) * 2) if t > 0.5 else stem[0].lerp(stem[1], t * 2)
        a = i * 2.4
        rope([at, at + Vector((math.cos(a) * 0.009, math.sin(a) * 0.009, 0.008)), at + Vector((math.cos(a) * 0.014, math.sin(a) * 0.014, 0.017))], [0.0006, 0.0005, 0.0003], dill, 4, 1)
for x, y, turn in ((0.045, -0.035, 30), (-0.045, 0.025, 200), (0.03, 0.05, 110)):
    turned(lathe([(0, 0), (0.0075, 0.002), (0.0095, 0.008), (0.006, 0.016), (0.0012, 0.021), (0, 0.022)], garlic, sides=14, steps=3, stretch=(1, 0.7, 1)), (x, y, Z + 0.0115), (12, 20, turn))
for i in range(70):
    a, r = i * 2.4, 0.0085 * math.sqrt(i)
    ball((math.sin(a) * min(r, 0.066), math.cos(a) * min(r, 0.066), Z + 0.0115 + (i % 3) * 0.0012), 0.0021, seed, detail=8)


# A paper label that follows the glass, with a blue ribbon printed on it.
def on_glass(half, low, high, out, mat):
    points, faces = [], []
    for k in range(17):
        a = -half + 2 * half * k / 16
        for z in (low, high):
            points.append((math.sin(a) * (0.0802 + out), -math.cos(a) * (0.0802 + out), Z + z))
    for k in range(16):
        faces.append([k * 2, k * 2 + 2, k * 2 + 3, k * 2 + 1])
    return shapes._mesh(points, faces, mat, crisp=80)


on_glass(0.62, 0.082, 0.146, 0.0006, matte("Label", (0.93, 0.88, 0.74)))
for low, high in ((0.085, 0.0885), (0.1395, 0.143)):
    on_glass(0.6, low, high, 0.0011, matte("Label green", (0.16, 0.34, 0.14)))
for word, size, z in (("PRIZE", 0.0125, 0.127), ("PICKLE", 0.0165, 0.1105), ("DO NOT EAT", 0.0062, 0.096)):
    wide = [0.0] * len(word)
    for k, letter in enumerate(word):
        if letter == " ":
            continue
        a = (k - (len(word) - 1) / 2) * size * 0.8 / 0.081
        turned(letters((0, 0, 0), letter, size, ink), (math.sin(a) * 0.0815, -math.cos(a) * 0.0815, Z + z), (0, 0, math.degrees(a)))


def bend(p):
    belly = 1 + 0.13 * math.sin(math.pi * ease(0.075, 0.3, p.z)) if p.z > 0.075 else 1
    return Vector((p.x * belly, p.y * belly, p.z))


finish(bend)
