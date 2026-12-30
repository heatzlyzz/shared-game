"""A carved cuckoo clock whose cuckoo has come loose on its spring."""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from shapes import *

reset()
walnut = wood("Walnut", (0.33, 0.19, 0.11))
dark = wood("Dark oak", (0.17, 0.1, 0.07))
pale = wood("Lime wood", (0.6, 0.45, 0.29))
leaf = weathered("Leaves", (0.24, 0.34, 0.17))
berry = plastic("Berries", (0.55, 0.09, 0.08))
brass = metal()
iron = metal("Iron", (0.25, 0.23, 0.22))
ink = matte("Ink", INK)
night = matte("Hole", (0.05, 0.04, 0.05))

# A stand with two posts, so the pendulum can swing underneath.
slab((0, 0.008, 0.007), (0.236, 0.15, 0.014), 0.003, dark)
slab((0, 0.008, 0.0175), (0.214, 0.13, 0.007), 0.003, walnut)
for s in (-1, 1):
    lathe([(0.0, 0.02), (0.013, 0.02), (0.014, 0.026), (0.009, 0.03), (0.0085, 0.042), (0.013, 0.058), (0.0095, 0.076), (0.0085, 0.092), (0.014, 0.097), (0.014, 0.105), (0, 0.105)], walnut, (s * 0.078, 0.03, 0), 18, 3)
for s in (-1, 1):  # Two more at the back, joined by a rail, so nothing has to hang in the air.
    lathe([(0.0, 0.02), (0.011, 0.02), (0.012, 0.026), (0.008, 0.03), (0.0075, 0.042), (0.011, 0.058), (0.0085, 0.076), (0.0075, 0.092), (0.012, 0.097), (0.012, 0.106), (0, 0.106)], walnut, (s * 0.078, -0.022, 0), 18, 3)
    slab((s * 0.078, 0.004, 0.034), (0.008, 0.052, 0.008), 0.002, dark)
slab((0, 0.03, 0.034), (0.156, 0.008, 0.008), 0.002, dark)

# The case: planks, corner posts and a floor board.
FRONT = -0.04
slab((0, 0.015, 0.111), (0.206, 0.118, 0.012), 0.003, dark)
slab((0, 0.015, 0.195), (0.166, 0.094, 0.16), 0.0015, walnut, rounds=1)
for i in range(9):
    slab((-0.0715 + i * 0.0179, -0.0325, 0.195), (0.0172, 0.004, 0.158), 0.0012, walnut, rounds=1)
for s in (-1, 1):
    slab((s * 0.0835, -0.032, 0.195), (0.013, 0.013, 0.16), 0.002, dark)
    slab((s * 0.0835, 0.058, 0.195), (0.013, 0.013, 0.16), 0.002, dark)
    for i in range(4):
        slab((s * 0.0835, 0.013, 0.135 + i * 0.038), (0.004, 0.08, 0.034), 0.0012, walnut, rounds=1)
gable = [(-0.083, 0.27), (0.083, 0.27), (0.083, 0.279), (0, 0.37), (-0.083, 0.279)]
board((0, 0.013, 0), gable, 0.088, walnut, 0.0015)

# A shingled roof in five overlapping courses a side, with a carved barge board.
angle = math.degrees(math.atan2(0.091, 0.083))
for s in (-1, 1):
    for row in range(6):
        for i in range(6):
            t = (row + 0.5) / 6
            wobble = ((i * 7 + row * 5) % 5 - 2) * 0.35
            slab((s * (0.115 - t * 0.108), -0.046 + i * 0.0245, 0.2615 + t * 0.118 - 0.012), (0.029, 0.0235, 0.0035), 0.0008, dark if (i * 3 + row) % 4 else walnut, (wobble, s * (angle - 5), wobble), 1)
    scallop = []
    long = 0.152
    for k in range(9):
        scallop += arc(-long / 2 + (k + 0.5) * long / 9, -0.004, long / 18, 0.0075, 180, 360, 5)[(1 if k else 0):]
    trim = board((0, 0, 0), scallop + [(long / 2, 0.0065), (-long / 2, 0.0065)], 0.005, pale, 0.001, rounds=1)
    turned(trim, (s * 0.0575, -0.0605, 0.3185), (0, s * angle, 0))
slab((0, 0.012, 0.38), (0.024, 0.152, 0.014), 0.003, dark, (0, 0, 0))
lathe([(0, 0), (0.0065, 0), (0.0045, 0.005), (0.009, 0.013), (0.006, 0.021), (0, 0.029)], pale, (0, -0.058, 0.385), 14, 3)

# The dial: bone coloured numerals on a carved ring.
D = Vector((0, FRONT + 0.002, 0.193))
lathe([(0.054, 0), (0.054, 0.004), (0.05, 0.0075), (0.045, 0.0065), (0.0425, 0.0085), (0.031, 0.0085), (0.0295, 0.006), (0, 0.006)], dark, D, 40, 1, (90, 0, 0), crisp=30)
bone = matte("Bone", (0.8, 0.74, 0.6))
for i, word in enumerate(("XII", "I", "II", "III", "IIII", "V", "VI", "VII", "VIII", "IX", "X", "XI")):
    a = math.radians(30 * i)
    turned(letters((0, 0, 0), word, 0.0082, bone), D + Vector((math.sin(a) * 0.0368, -0.0088, math.cos(a) * 0.0368)), (0, 30 * i, 0))
for turn, long, drop in ((-62, 0.022, 0.0), (8, 0.036, 0.0014)):
    hand = [slab((0, 0, long * 0.4), (0.0022, 0.0012, long * 0.8), 0.0004, bone, rounds=1), cutout((0, 0, long * 0.72), [(0, -0.005), (0.0038, 0), (0, long * 0.3), (-0.0038, 0)], 0.0012, bone)]
    turned(join(hand), D + Vector((0, -0.0095 - drop, 0)), (0, turn, 0))
lathe([(0.0032, 0), (0.0025, 0.0025), (0, 0.003)], brass, D + Vector((0, -0.0095, 0)), 12, 1, (90, 0, 0))


def oak_leaf(at, size, turn, tilt=0.0):
    """A carved, lobed leaf with a raised rib."""
    half = [(0.05, 0.0), (0.2, 0.12), (0.12, 0.24), (0.3, 0.4), (0.18, 0.5), (0.28, 0.68), (0.14, 0.78), (0.0, 1.0)]
    shape = half + [(-x, z) for x, z in half[-2::-1]]
    parts = [board((0, 0, 0), [(x * size, z * size) for x, z in shape], 0.004, leaf, 0.0012, rounds=1), rope([(0, -0.0022, 0), (0, -0.0024, size * 0.92)], [0.0012, 0.0004], pale, 6)]
    for z in (0.3, 0.55):
        for s in (-1, 1):
            parts.append(rope([(0, -0.0021, z * size), (s * 0.18 * size, -0.0021, (z + 0.13) * size)], [0.0007, 0.0004], pale, 5))
    return turned(join(parts), at, (tilt, turn, 0))


for s in (-1, 1):
    oak_leaf((s * 0.044, -0.043, 0.138), 0.05, s * 74, 8)
    oak_leaf((s * 0.046, -0.044, 0.146), 0.045, s * 24, 6)
    oak_leaf((s * 0.022, -0.0445, 0.129), 0.042, s * 118, 10)
    oak_leaf((s * 0.05, -0.044, 0.234), 0.036, s * 38, 6)
    for i in range(3):
        ball((s * (0.043 + 0.0065 * (i % 2)), -0.0475, 0.133 + i * 0.0055), 0.0042, berry, detail=10)

# The little door in the gable, wide open, and the cuckoo on what is left of its spring.
B = Vector((0, -0.0315, 0.296))
board(B, [(-0.0165, -0.02), (0.0165, -0.02), (0.0165, 0.006)] + arc(0, 0.006, 0.0165, 0.0155, 0, 180, 12)[1:-1] + [(-0.0165, 0.006)], 0.003, night, 0.0005, rounds=1)
frame = [(-0.0185, 0, -0.02), (-0.0185, 0, 0.006)] + [(x, 0, z) for x, z in arc(0, 0.006, 0.0185, 0.0175, 180, 0, 8)[1:-1]] + [(0.0185, 0, 0.006), (0.0185, 0, -0.02)]
rope([B + Vector((x, -0.002, z)) for x, y, z in frame], [0.0026] * len(frame), pale, 8, 2)
for s in (-1, 1):
    turned(join([board((s * 0.0082, 0, 0), [(-0.008, -0.019), (0.008, -0.019), (0.008, 0.012 if s < 0 else 0.007), (0, 0.0185 if s > 0 else 0.0185), (-0.008, 0.007 if s < 0 else 0.012)], 0.0022, pale, 0.0006, rounds=1), ball((s * 0.0135, -0.002, -0.004), 0.0013, brass, detail=8)]),
           B + Vector((s * 0.0205, -0.003, 0)), (0, 0, s * -28 if s > 0 else 28))
coil = []
for i in range(71):
    t = i / 70
    a = t * math.tau * 7
    mid = Vector((0.004 * t, -0.002 - 0.036 * t, 0.292 - 0.0 * t - 0.022 * t * t))
    coil.append(mid + Vector((math.cos(a) * 0.0062, 0, math.sin(a) * 0.0062)))
rope(coil, [0.0009] * len(coil), iron, 5, 1)
feather = weathered("Cuckoo", (0.34, 0.4, 0.46))
breast = weathered("Cuckoo breast", (0.76, 0.7, 0.58))
bird = [loft([(0.03, 0.01, 0.0045, 0.0015), (0.016, 0.0065, 0.006, 0.0045), (0.0, 0.0, 0.0105, 0.0115), (-0.012, 0.005, 0.0095, 0.0115), (-0.018, 0.0155, 0.0075, 0.0085), (-0.023, 0.021, 0.006, 0.0065), (-0.0285, 0.021, 0.002, 0.0022)], feather, 24, 5)]
paint(bird[0], breast, lambda x, y, z: z < 0.004 - y * 0.42 - 0.006 and y > -0.02)
bird += [lathe([(0.0032, 0), (0.0022, 0.005), (0, 0.0115)], pale, (0, -0.0265, 0.0218), 10, 1, (s, 0, 0)) for s in (72, 104)]
for s in (-1, 1):
    bird.append(ball((s * 0.0101, 0.004, 0.0035), (0.0022, 0.013, 0.0066), feather, (14, 0, s * 9), 12))
    bird.append(ball((s * 0.0052, -0.0232, 0.0242), (0.0012, 0.0018, 0.0018), gloss("Ink", INK), detail=8))
for i, lean in enumerate((-22, 4, 30)):
    bird.append(turned(ball((0, 0, 0.004), (0.0011, 0.0006, 0.0052), feather, detail=8), (0, -0.0195, 0.0262), (lean - 10, 0, 0)))
turned(join(bird), (0.0045, -0.045, 0.267), (24, 13, 16))

# Pendulum, weights shaped like pine cones, and chains.
rope([(0.0, 0.0, 0.108), (0.016, 0.0, 0.05)], [0.0013, 0.0013], brass, 6)
turned(join([lathe([(0, -0.003), (0.0145, -0.002), (0.0155, 0), (0.0145, 0.002), (0, 0.0035)], brass, (0, 0, 0), 24, 1, (90, 0, 0)), ring((0, -0.0025, 0), 0.0105, 0.0007, brass, (90, 0, 0), around=24)]), (0.0175, 0, 0.045), (0, -15, 0))
for x, low in ((-0.036, 0.052), (0.047, 0.076)):
    links = int((0.105 - low - 0.022) / 0.0042)
    for i in range(links):
        ring((x, -0.018, 0.105 - i * 0.0042), 0.002, 0.0005, iron, (90, 0, 90 * (i % 2)), (1, 1, 1.35), 8, 4)
    lathe([(0, -0.006), (0.0065, 0), (0.0085, 0.008), (0.0065, 0.017), (0.002, 0.0225), (0, 0.023)], iron, (x, -0.018, low), 12, 2)
    for row in range(6):
        for i in range(8):
            a = math.tau * (i + 0.5 * (row % 2)) / 8
            r = (0.0062, 0.0082, 0.0088, 0.0078, 0.0058, 0.0034)[row]
            ball((x + math.sin(a) * r, -0.018 - math.cos(a) * r, low + row * 0.0036), (0.0032, 0.0015, 0.0028), iron, (-24, 0, math.degrees(a)), 8)
plate((0, -0.0672, 0.0072), (0.082, 0.0105), [("STILL UNDER WARRANTY", 0.0048, 0)], brass, ink)


def bend(p):
    """Narrow at the waist, wide at the eaves, and a roof with a sag in it."""
    wide = 0.86 + 0.22 * ease(0.09, 0.3, p.z) if p.z > 0.03 else 1.0
    sag = 0.014 * math.sin(math.pi * min(1, abs(p.x) / 0.11)) * ease(0.25, 0.3, p.z)
    return Vector((p.x * wide + 0.014 * math.sin(p.z * 9), p.y, p.z - sag))


finish(bend)
