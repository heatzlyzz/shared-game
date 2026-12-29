"""A plastic lawn flamingo on wire legs, still holding on to its bit of lawn."""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from shapes import *

reset()
import random
random.seed(4)
pink = weathered("Pink", (0.74, 0.3, 0.36))
deep = weathered("Deep pink", (0.6, 0.18, 0.26))
soil = rough("Soil", (0.2, 0.14, 0.1))
grass = matte("Grass", (0.25, 0.36, 0.14))
dry = matte("Dry grass", (0.45, 0.42, 0.2))
steel = metal("Steel", (0.45, 0.42, 0.4))
black = weathered("Black", (0.1, 0.1, 0.1))
ink = matte("Ink", INK)

# A square of turf, cut out with a spade.
outline = [(-0.125, -0.087), (-0.04, -0.092), (0.05, -0.086), (0.126, -0.09), (0.131, -0.02), (0.125, 0.05), (0.129, 0.088), (0.03, 0.092), (-0.06, 0.087), (-0.128, 0.09), (-0.123, 0.02), (-0.13, -0.03)]
turf = board((0, 0, 0), [(x, y) for x, y in outline], 0.028, soil, 0.004, (90, 0, 0), 2)
turf.location = (0, 0, 0.014)
turf = board((0, 0, 0), [(x * 1.01, y * 1.01) for x, y in outline], 0.008, grass, 0.003, (90, 0, 0), 2)
turf.location = (0, 0, 0.029)
points, faces, old_points, old_faces = [], [], [], []
for i in range(1500):
    x, y = random.uniform(-0.126, 0.126), random.uniform(-0.088, 0.088)
    a, tall, lean = random.uniform(0, math.tau), random.uniform(0.012, 0.032), random.uniform(0.003, 0.013)
    side, tip = Vector((math.cos(a), math.sin(a), 0)) * 0.0012, Vector((math.sin(a) * lean, -math.cos(a) * lean, tall))
    p, f = (points, faces) if i % 6 else (old_points, old_faces)
    n, root = len(p), Vector((x, y, 0.031))
    p += [tuple(root - side), tuple(root + side), tuple(root + side * 0.7 + tip * 0.55), tuple(root - side * 0.7 + tip * 0.55), tuple(root + tip + Vector((tip.x, tip.y, 0)) * 0.6)]
    p += p[n:n + 5]
    f += [[n, n + 1, n + 2, n + 3], [n + 3, n + 2, n + 4], [n + 8, n + 7, n + 6, n + 5], [n + 9, n + 7, n + 8]]
import shapes
for p, f, mat in ((points, faces, grass), (old_points, old_faces, dry)):
    shapes._mesh(p, f, mat, crisp=180).data.normals_split_custom_set([(0, -0.2, 1.0)] * sum(len(q) for q in f))
for i in range(12):
    a = random.uniform(0, math.tau)
    slab((random.uniform(-0.1, 0.1), random.choice((-0.088, 0.088)), random.uniform(0.006, 0.02)), (0.009, 0.006, 0.006), 0.002, rough("Pebble", (0.5, 0.47, 0.42)), (20 * i, 15 * i, 0), 1)

# Wire legs, bent where someone tripped over them.
rope([(-0.018, 0.012, 0.02), (-0.017, 0.012, 0.13), (-0.01, 0.01, 0.262)], [0.0052] * 3, steel, 8, 3)
rope([(0.026, -0.012, 0.02), (0.034, -0.012, 0.115), (0.024, -0.012, 0.165), (0.02, -0.01, 0.262)], [0.0052] * 4, steel, 8, 4)

# Body and neck are two moulded halves that meet in a seam. Built facing -Y, then turned to the side.
bird = [loft([(0.165, 0.318, 0.002, 0.003), (0.14, 0.312, 0.017, 0.01), (0.1, 0.3, 0.035, 0.025), (0.045, 0.281, 0.0495, 0.0455), (-0.015, 0.271, 0.053, 0.052), (-0.06, 0.277, 0.041, 0.041), (-0.085, 0.291, 0.0265, 0.0265), (-0.105, 0.314, 0.0175, 0.018), (-0.111, 0.343, 0.0138, 0.0142), (-0.098, 0.371, 0.0125, 0.0125), (-0.08, 0.393, 0.012, 0.012), (-0.073, 0.414, 0.0125, 0.0128), (-0.083, 0.4335, 0.0145, 0.015), (-0.1, 0.438, 0.0158, 0.0165), (-0.118, 0.4335, 0.0128, 0.0135), (-0.126, 0.43, 0.0085, 0.009)], pink, 34, 6)]
bill = [loft([(-0.122, 0.4315, 0.0092, 0.0092), (-0.14, 0.426, 0.0075, 0.0082), (-0.152, 0.413, 0.0062, 0.0072), (-0.156, 0.397, 0.0042, 0.0048), (-0.154, 0.384, 0.001, 0.0012)], weathered("Bill", (0.78, 0.72, 0.58)), 18, 6)]
dye(bill[0], black, lambda x, y, z: 0.411 - z)
bird += bill
for s in (-1, 1):
    bird.append(rope([(s * 0.0088, -0.127, 0.4265), (s * 0.0072, -0.142, 0.4195), (s * 0.0055, -0.1515, 0.408)], [0.0006] * 3, ink, 5, 4))
    bird.append(ball((s * 0.0146, -0.1035, 0.4405), (0.0032, 0.0062, 0.0062), weathered("Eye", (0.85, 0.78, 0.4)), detail=12))
    bird.append(ball((s * 0.0172, -0.1041, 0.4405), (0.002, 0.0038, 0.0038), ink, detail=8))
    # Overlapping moulded feathers, longest at the back.
    for row in range(4):
        for i in range(5 - row // 2):
            y, z = -0.035 + i * 0.026 + row * 0.011, 0.304 - row * 0.0135 + i * 0.0052
            wide = 0.053 * math.sqrt(max(0.04, 1 - ((y - 0.0) / 0.14) ** 2 - ((z - (0.273 + max(0, y) * 0.28)) / 0.056) ** 2))
            bird.append(ball((s * (wide + 0.0004), y + 0.014, z), (0.0028, 0.026, 0.0092), deep if (row * 2 + i) % 5 == 0 else pink, (7, s * -20, s * -5), 16))
    bird.append(rope([(0.0, -0.06, 0.2355), (0, -0.015, 0.2185), (0, 0.045, 0.2345), (0, 0.1, 0.2745)], [0.0009] * 4, deep, 5, 5))
# Heart shaped sunglasses. On holiday since 1987.
frame, lens = plastic("Frame", (0.9, 0.8, 0.3)), gloss("Lens", (0.07, 0.05, 0.12))
heart = [(math.sin(a) ** 3 * 16, 13 * math.cos(a) - 5 * math.cos(2 * a) - 2 * math.cos(3 * a) - math.cos(4 * a)) for a in (math.tau * i / 30 for i in range(30))]
for s in (-1, 1):
    for size, out, thick, mat in ((0.00096, 0.0185, 0.003, frame), (0.00074, 0.0196, 0.0024, lens)):
        bird.append(turned(board((0, 0, 0), [(x * size, z * size) for x, z in heart], thick, mat, 0.0006, rounds=1), (s * out, -0.1045, 0.441), (0, 0, 90)))
    bird.append(rope([(s * 0.0185, -0.094, 0.443), (s * 0.0165, -0.083, 0.442), (s * 0.0125, -0.072, 0.436)], [0.0013] * 3, frame, 6, 4))
    bird.append(rope([(s * 0.0185, -0.114, 0.444), (s * 0.011, -0.1205, 0.4455), (0, -0.1225, 0.4465)], [0.0013] * 3, frame, 6, 4))
turned(join(bird), (0.004, 0, 0), (0, 0, 90))


def bend(p):
    head = max(ease(0.375, 0.415, p.z), ease(0.115, 0.13, p.x) * ease(0.35, 0.385, p.z))
    p = grow(p, (0.085, 0, 0.385), 0.42 * head)
    return Vector((p.x, p.y * (1 + 0.16 * ease(0.2, 0.25, p.z) * (1 - head)), p.z))


finish(bend)
