"""A cast iron gumball machine that has kept its last customer waiting."""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from shapes import *

reset()
import random
random.seed(7)
red = plastic("Enamel", (0.48, 0.06, 0.06))
chrome = metal("Chrome", CHROME)
brass = metal()
ink = matte("Ink", INK)
paper = matte("Paper", (0.82, 0.78, 0.66))
tape = matte("Tape", (0.72, 0.68, 0.5))

lathe([(0, 0), (0.104, 0), (0.108, 0.003), (0.108, 0.011), (0.103, 0.015), (0.099, 0.0155), (0.096, 0.021), (0.082, 0.03), (0.07, 0.044), (0.0645, 0.058)], red, sides=40, steps=3)
# An eight sided cast body with raised panels.
lathe([(0.066, 0.052), (0.0675, 0.056), (0.0735, 0.155), (0.079, 0.16), (0.0865, 0.166), (0.0865, 0.172), (0.072, 0.1745)], red, sides=16 / 3, steps=1, start=22.5, crisp=25)
for i in range(8):
    if i:
        a = math.tau * i / 8
        turned(join([board((0, 0, 0), [(-0.0195, -0.036), (0.0195, -0.036), (0.0215, 0.036), (-0.0215, 0.036)], 0.004, red, 0.0014), ball((0, -0.002, 0), (0.0065, 0.0025, 0.0065), red, detail=10),
                     board((0, -0.0012, 0), [(x * 1.0, z) for x, z in star(4, 0.0205, 0.0062)], 0.003, red, 0.0006, (0, 0, 0), 1)]), (math.sin(a) * 0.0645, -math.cos(a) * 0.0645, 0.105), (3.5, 0, math.degrees(a)))
ring((0, 0, 0.1765), 0.0765, 0.0055, chrome, around=44, sides=8)
lathe([(0.074, 0.178), (0.071, 0.186), (0.066, 0.189)], chrome, sides=40, steps=2)

M = Vector((0, 0, 0.279))
colors = [gloss("Gum %d" % i, c) for i, c in enumerate([(0.66, 0.12, 0.12), (0.8, 0.6, 0.14), (0.16, 0.34, 0.56), (0.2, 0.45, 0.24), (0.76, 0.42, 0.5), (0.78, 0.38, 0.12), (0.82, 0.8, 0.74)])]
gum = []
for i in range(128):
    up = 1 - 2 * (i + 0.5) / 128
    a, flat = i * 2.39996, math.sqrt(1 - up * up)
    if up < 0.4:
        gum.append(Vector((math.cos(a) * flat, math.sin(a) * flat, up)) * random.uniform(0.0865, 0.0915))
for i in range(34):
    r = math.sqrt((i + 0.5) / 34) * 0.08
    gum.append(Vector((math.cos(i * 2.4) * r, math.sin(i * 2.4) * r, 0.034 + random.random() * 0.011)))
for spot in gum:
    clay.ball(M + spot, 0.0152, random.choice(colors), detail=12)
lathe([(math.sin(math.radians(a)) * 0.1115, -math.cos(math.radians(a)) * 0.1115) for a in range(36, 146, 5)], glass("Bowl", (0.85, 0.93, 0.95), 0.05), M, 44, 1)

lathe([(0.066, 0.3695), (0.0705, 0.371), (0.0715, 0.377), (0.068, 0.38), (0.0655, 0.381), (0.063, 0.389), (0.046, 0.402), (0.026, 0.4095), (0.018, 0.411), (0.0175, 0.4145), (0, 0.4155)], red, sides=40, steps=3)
ring((0, 0, 0.3705), 0.068, 0.0036, chrome, around=44, sides=8)
lathe([(0.013, 0.414), (0.0135, 0.42), (0.0125, 0.427), (0, 0.4285)], brass, sides=20, steps=2)
slab((0, 0, 0.4285), (0.0028, 0.008, 0.001), 0.0003, ink, rounds=1)

# Coin mechanism.
P = Vector((0, -0.0665, 0.11))
board(P, [(-0.034, -0.049), (0.034, -0.049), (0.034, 0.03)] + arc(0, 0.03, 0.034, 0.02, 0, 180, 12)[1:-1] + [(-0.034, 0.03)], 0.014, chrome, 0.002, (3, 0, 0))
for x, z in ((-0.028, -0.043), (0.028, -0.043), (-0.028, 0.03), (0.028, 0.03)):
    lathe([(0.0032, 0), (0.0026, 0.0014), (0, 0.0018)], brass, P + Vector((x, -0.0068 + z * 0.04, z)), 10, 1, (90, 0, 0))
K = P + Vector((0, -0.007, 0.0115))
lathe([(0.0225, 0), (0.0225, 0.003), (0.0195, 0.0045), (0.0085, 0.0045), (0.0085, 0.012), (0, 0.012)], chrome, K, 28, 1, (90, 0, 0))
turned(join([board((0, 0, 0), [(-0.0045, -0.021), (0.0045, -0.021), (0.006, 0), (0.0045, 0.021), (-0.0045, 0.021), (-0.006, 0)], 0.007, chrome, 0.0018), ball((0, -0.004, 0), (0.0035, 0.002, 0.0035), brass, detail=10)]), K + Vector((0, -0.0125, 0)), (0, 62, 0))
slab(K + Vector((0, -0.0002, 0.029)), (0.0155, 0.004, 0.0062), 0.001, brass, rounds=1)
slab(K + Vector((0, -0.0022, 0.029)), (0.011, 0.001, 0.0016), 0.0002, ink, rounds=1)
letters(K + Vector((-0.0265, 0.0008, 0.0235)), "1c", 0.009, ink)
slab(P + Vector((0, -0.0066, -0.029)), (0.034, 0.004, 0.027), 0.001, ink, rounds=1)
turned(join([board((0, 0, 0), [(-0.0165, -0.012), (0.0165, -0.012), (0.0165, 0.012), (-0.0165, 0.012)], 0.0025, chrome, 0.0008), letters((0, -0.0014, 0), "PUSH", 0.0062, ink)]), P + Vector((0, -0.0165, -0.0225)), (-46, 0, 0))
slab(P + Vector((0, -0.018, -0.0445)), (0.041, 0.026, 0.0035), 0.001, chrome)
clay.ball(P + Vector((0.005, -0.021, -0.0295)), 0.0128, colors[2], detail=16)
# A note somebody taped to the glass.
notes = [board((0, 0, 0), [(-0.032, -0.0165), (0.031, -0.018), (0.032, 0.0165), (-0.031, 0.0175)], 0.0008, paper, 0.0002, rounds=1)]
notes += [letters((0, -0.0006, z), w, 0.0068, matte("Pen", (0.12, 0.16, 0.36))) for w, z in (("IT ATE", 0.0062), ("MY COIN", -0.0062))]
notes += [turned(slab((0, 0, 0), (0.017, 0.0008, 0.008), 0.0002, tape, rounds=1), (x, -0.0006, 0.0165), (0, x * 1100, 0)) for x in (-0.029, 0.029)]
turned(join(notes), (-0.034, -0.1085, 0.312), (-15, -7, -17))
finish(lambda p: Vector((p.x, p.y, 0)) * (1 + 0.1 * ease(0.04, 0.0, p.z) if p.z < 0.04 else 1 - 0.07 * math.sin(math.pi * ease(0.04, 0.17, p.z))) + Vector((0.05 * max(0, p.z - 0.17), 0, p.z)))
