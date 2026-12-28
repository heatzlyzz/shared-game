"""A mounted rubber fish that sings when you walk past. Batteries included, sadly."""
import os
import random
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from shapes import *
import shapes

reset()
random.seed(2)
oak = wood("Oak", (0.4, 0.25, 0.14))
dark = wood("Dark oak", (0.2, 0.12, 0.08))
olive = plastic("Olive", (0.27, 0.32, 0.17))
back = plastic("Back", (0.13, 0.17, 0.11))
belly = plastic("Belly", (0.74, 0.69, 0.54))
fin = plastic("Fin", (0.4, 0.3, 0.16))
mouth = matte("Mouth", (0.5, 0.18, 0.16))
brass = metal()
ink = matte("Ink", INK)
red = plastic("Red", (0.62, 0.07, 0.06))

# A shield shaped plaque leaning back a little on a stand.
LEAN = -8
shape = curve_through([(-0.168, 0.0), (-0.176, 0.05), (-0.16, 0.085), (-0.1, 0.098), (0, 0.104), (0.1, 0.098), (0.16, 0.085), (0.176, 0.05), (0.168, 0.0), (0.174, -0.05), (0.158, -0.082), (0.1, -0.094), (0, -0.099), (-0.1, -0.094), (-0.158, -0.082), (-0.174, -0.05), (-0.168, 0.0)], 5)[:-1]
shape = [(p[0], p[1]) for p in shape][::-1]
P = Vector((0, 0.018, 0.129))
turned(join([board((0, 0.004, 0), shape, 0.014, dark, 0.003), board((0, -0.0055, 0), [(x * 0.93, z * 0.89) for x, z in shape], 0.011, oak, 0.0045, rounds=3)]), P, (LEAN, 0, 0))
slab((0, 0.008, 0.0095), (0.262, 0.108, 0.019), 0.003, dark)
for y in (-0.012, 0.0325):
    slab((0, y + (0.0 if y < 0 else 0.004), 0.0235), (0.236, 0.012, 0.0115), 0.002, oak)
for s in (-1, 1):
    slab((s * 0.07, 0.045, 0.075), (0.016, 0.01, 0.115), 0.002, dark, (LEAN - 4, 0, 0))

# The fish, built facing -Y. He looks out over his shoulder, mouth open for the chorus.
body = loft([(0.108, 0.0, 0.0065, 0.0135), (0.088, 0.0, 0.0095, 0.0165), (0.05, 0.001, 0.018, 0.0315), (0.005, 0.002, 0.0255, 0.0455), (-0.035, 0.002, 0.0275, 0.0475), (-0.07, 0.001, 0.0265, 0.0415), (-0.1, 0.002, 0.0225, 0.0315), (-0.12, 0.006, 0.0175, 0.02), (-0.135, 0.0095, 0.0105, 0.0095), (-0.139, 0.01, 0.003, 0.003)], olive, 72, 12)
dye(body, back, lambda x, y, z: z - (0.019 + 0.0035 * math.sin(y * 210) - abs(y) * 0.12))
dye(body, belly, lambda x, y, z: -0.013 + 0.0015 * math.sin(y * 170) + abs(y) * 0.12 - z)
fish = [body]
# The open lower jaw.
fish.append(loft([(-0.082, -0.021, 0.02, 0.014), (-0.108, -0.0265, 0.0165, 0.0095), (-0.128, -0.0305, 0.0115, 0.0055), (-0.1365, -0.0315, 0.003, 0.002)], belly, 28, 5))
fish.append(ball((0, -0.112, -0.0128), (0.0145, 0.02, 0.0085), mouth, (12, 0, 0), 16))
fish.append(ball((0, -0.117, -0.0215), (0.0085, 0.0155, 0.0032), plastic("Tongue", (0.62, 0.3, 0.28)), (12, 0, 0), 14))
fish.append(rope([(-0.0175, -0.1, -0.0035), (-0.0135, -0.122, 0.0), (0, -0.1385, 0.0035), (0.0135, -0.122, 0.0), (0.0175, -0.1, -0.0035)], [0.0018, 0.0026, 0.0028, 0.0026, 0.0018], fin, 10, 6))
fish.append(rope([(-0.0175, -0.1, -0.0205), (-0.0128, -0.12, -0.0255), (0, -0.1365, -0.0295), (0.0128, -0.12, -0.0255), (0.0175, -0.1, -0.0205)], [0.0015, 0.0022, 0.0024, 0.0022, 0.0015], fin, 10, 6))
for s in (-1, 1):
    fish.append(rope([(s * 0.0235, -0.0745, 0.026), (s * 0.0292, -0.066, 0.006), (s * 0.0265, -0.071, -0.016), (s * 0.017, -0.081, -0.0285)], [0.0012, 0.0024, 0.0022, 0.0012], back, 8, 6))
    fish.append(rope([(s * 0.0245, -0.086, 0.02), (s * 0.0272, -0.0805, 0.004), (s * 0.0235, -0.086, -0.012)], [0.0008, 0.0015, 0.0008], olive, 7, 5))
    fish.append(ball((s * 0.0198, -0.1045, 0.013), (0.0055, 0.0105, 0.0105), gloss("Yellow", (0.72, 0.58, 0.2)), detail=14))
    fish.append(ball((s * 0.0238, -0.1055, 0.013), (0.0034, 0.0066, 0.0066), gloss("Ink", INK), detail=10))
    fish.append(ball((s * 0.0095, -0.1295, 0.0145), (0.0011, 0.0016, 0.0011), ink, detail=8))
    # Rows of scales and dark blotches along the side.
    for row in range(8):
        for i in range(19):
            y, u = -0.058 + i * 0.0082 + (row % 2) * 0.0041, -0.62 + row * 0.18
            t = (y + 0.035) / (0.15 if y > 0 else 0.13)
            w, h = 0.0275 * max(0.0, 1 - t * t) ** 0.72, 0.047 * max(0.0, 1 - t * t) ** 0.66
            if w > 0.0085 and s > 0:
                fish.append(ring((s * w * math.sqrt(1 - u * u) * 0.985, y, u * h + 0.0015), 0.0049, 0.0007, back if u > 0.1 else olive, (0, 90 - s * math.degrees(math.asin(u)) * 0.75, 0), around=9, sides=3))
    if s > 0:
        for i in range(8):
            y = -0.05 + i * 0.019
            w = 0.0275 * max(0.0, 1 - (y / 0.135) ** 2) ** 0.75
            fish.append(ball((s * w * 0.975, y, 0.003 + 0.002 * (i % 2)), (0.0018, 0.0075, 0.0085 - i * 0.0006), back, (random.uniform(-20, 20), 0, 0), 10))


def web(root, tips, wide=0.0011):
    """A moulded fin: rays with a thin skin between them."""
    parts, points, faces = [], [], []
    for a, tip in zip(root, tips):
        a, tip = Vector(a), Vector(tip)
        points += [tuple(a), tuple((a + tip) / 2), tuple(tip)]
        parts.append(rope([a, (a + tip) / 2, tip], [wide * 1.5, wide * 1.1, wide * 0.5], back, 6, 1))
    n = len(points)
    points += points[:]
    for i in range(len(root) - 1):
        k = i * 3
        faces += [[k, k + 1, k + 4, k + 3], [k + 1, k + 2, k + 5, k + 4], [n + k + 3, n + k + 4, n + k + 1, n + k], [n + k + 4, n + k + 5, n + k + 2, n + k + 1]]
    return parts + [shapes._mesh(points, faces, fin, crisp=180)]


fish += web([(0, -0.045 + i * 0.0098, 0.0465 - i * 0.0009) for i in range(8)], [(0, -0.03 + i * 0.011, 0.0745 - i * 0.0035) for i in range(8)])
fish += web([(0, 0.04 + i * 0.0072, 0.0355 - i * 0.0025) for i in range(6)], [(0, 0.057 + i * 0.0075, 0.0595 - i * 0.0045) for i in range(6)])
fish += web([(0, 0.035 + i * 0.0072, -0.0335 + i * 0.0025) for i in range(6)], [(0, 0.05 + i * 0.0072, -0.0575 + i * 0.0048) for i in range(6)])
fish += web([(0.0015 * (i % 2), 0.107, -0.0115 + i * 0.0029) for i in range(9)], [(0.006 + 0.004 * math.sin(i), 0.145 - 0.0105 * math.sin(math.pi * i / 8), -0.036 + i * 0.009) for i in range(9)])
fish += web([(0.0262, -0.058, -0.008 - i * 0.0022) for i in range(6)], [(0.043 - i * 0.001, -0.024 - i * 0.003, 0.0 - i * 0.0075) for i in range(6)])
fish += web([(0.014, -0.02 + i * 0.0025, -0.041) for i in range(5)], [(0.022, -0.002 + i * 0.005, -0.063 + i * 0.0035) for i in range(5)])
# The side he shows is +X, so turn him to face left with that side to the front.
whole = join(fish)
for v in whole.data.vertices:
    v.co = grow(v.co.copy(), (0, -0.06, 0), 0.26 * (1 - ease(-0.07, 0.0, v.co.y)))  # All mouth.
turned(whole, P + Vector((0.004, -0.0335, 0.012)), (LEAN, 0, -90))
for x in (-0.05, 0.045):
    rope([P + Vector((x, -0.006, 0.01)), P + Vector((x, -0.03, 0.012))], [0.006, 0.006], dark, 10)

# Plate, button and a speaker grille, all lying on the leaning board.
def lean(x, y, z):
    a = math.radians(LEAN)
    return P + Vector((x, y * math.cos(a) - z * math.sin(a), y * math.sin(a) + z * math.cos(a)))


plate(lean(-0.012, -0.012, -0.0665), (0.118, 0.0195), [("HE KNOWS ONE SONG", 0.0072, 0)], brass, ink, (LEAN, 0, 0))
B = lean(0.088, -0.0105, -0.0665)
turned(join([lathe([(0.0125, 0), (0.012, 0.004), (0.0095, 0.005), (0.0092, 0.003)], brass, sides=22, steps=1, rotation=(90, 0, 0)), lathe([(0.0088, 0.002), (0.0085, 0.008), (0.006, 0.0095), (0, 0.01)], red, sides=20, steps=1, rotation=(90, 0, 0))]), B, (LEAN, 0, 0))
turned(letters((0, 0, 0), "DO NOT", 0.0058, brass), lean(0.122, -0.0116, -0.0625), (LEAN, 0, 0))
turned(letters((0, 0, 0), "PRESS", 0.0058, brass), lean(0.122, -0.0116, -0.0715), (LEAN, 0, 0))
for i in range(5):
    slab(lean(-0.112, -0.0115, -0.0555 - i * 0.0045), (0.026 - abs(i - 2) * 0.004, 0.002, 0.0018), 0.0005, ink, (LEAN, 0, 0), 1)
finish()
