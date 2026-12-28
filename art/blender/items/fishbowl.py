"""A goldfish wondering where everybody is taking him."""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from shapes import *

reset()
scales = glow("Scales", (1.0, 0.3, 0.0), 0.3)
fins = glow("Fins", (1.0, 0.52, 0.06), 0.35)
weed = matte("Weed", (0.12, 0.62, 0.3))
stone = rough("Stone", (0.72, 0.68, 0.8))
roof = matte("Roof", (0.75, 0.2, 0.45))

bowl = [(0, 0.004), (0.075, 0.004), (0.115, 0.045), (0.134, 0.115), (0.122, 0.185), (0.09, 0.232), (0.092, 0.25), (0.104, 0.262)]
lathe(bowl, glass("Bowl", (0.85, 0.97, 1.0), 0.09), sides=32, steps=2)
ring((0, 0, 0.262), 0.104, 0.0055, glass("Rim", (0.85, 0.97, 1.0), 0.6), around=32)
lathe([(0, 0.01), (0.072, 0.01), (0.111, 0.047), (0.13, 0.115), (0.12, 0.182), (0.109, 0.2), (0, 0.2)], glass("Water", (0.05, 0.5, 0.9), 0.17), sides=28, steps=1)

lathe([(0, 0.01), (0.072, 0.01), (0.1, 0.034), (0.06, 0.041), (0, 0.044)], rough("Sand", (0.85, 0.65, 0.42)), sides=20, steps=1)
colors = [plastic("Pebble %d" % i, c) for i, c in enumerate([(0.95, 0.45, 0.6), (0.35, 0.75, 0.9), (0.98, 0.85, 0.5), (0.75, 0.55, 0.9)])]
for i in range(26):
    reach = 0.0178 * math.sqrt(i + 0.3)
    ball((math.sin(i * 2.4) * reach, -math.cos(i * 2.4) * reach, 0.044 - reach * 0.07), (0.013, 0.011, 0.008), colors[(i * 7) % 4], (0, 0, i * 40), 6)
for i in range(3):
    x, y, top = 0.055 + 0.012 * (i % 2), 0.04 - 0.018 * i, 0.1 + 0.022 * ((i * 2) % 3)
    rope([(x, y, 0.035), (x + 0.013, y, 0.035 + top * 0.35), (x - 0.009, y, 0.035 + top * 0.7), (x + 0.006, y, 0.035 + top)], [0.005, 0.0065, 0.005, 0.001], weed, 6, 4)
for x, y, tall in ((-0.066, 0.03, 0.07), (-0.028, 0.052, 0.058)):
    lathe([(0.02, 0.035), (0.016, 0.04 + tall), (0.02, 0.041 + tall), (0.02, 0.047 + tall), (0, 0.047 + tall)], stone, (x, y, 0), 10, 1)
    lathe([(0.023, 0.046 + tall), (0, 0.084 + tall)], roof, (x, y, 0), 12, 1)

F = Vector((0.0, -0.03, 0.128))
body = [rope([F + Vector((-0.056, 0, 0.003)), F + Vector((-0.032, 0, 0)), F + Vector((0.004, 0, 0)), F + Vector((0.036, 0, 0)), F + Vector((0.054, 0, -0.002))],
             [0.007, 0.021, 0.0385, 0.032, 0.014], scales, 16), ball(F + Vector((0.006, 0, -0.008)), (0.036, 0.034, 0.034))]
fuse(body, scales, 480, 0.0035, 4)
tail = [ball(F + Vector((-0.074, 0, 0.017)), (0.031, 0.0045, 0.015), None, (0, 38, 0), 10), ball(F + Vector((-0.074, 0, -0.013)), (0.031, 0.0045, 0.015), None, (0, -38, 0), 10)]
fuse(tail, fins, 180, 0.0028, 2)
fuse([ball(F + Vector((-0.018 + i * 0.011, 0, 0.037 + i * 0.002)), (0.02, 0.004, 0.01), None, (0, 40, 0), 10) for i in range(3)], fins, 200, 0.0028, 2)
for s in (-1, 1):
    ball(F + Vector((-0.006, s * 0.038, -0.01)), (0.02, 0.004, 0.011), fins, (0, -28, s * 28), 10)
    googly(F + Vector((0.036, s * 0.026, 0.012)), 0.0145, 25 if s < 0 else 155)
ball(F + Vector((-0.004, 0, -0.041)), (0.015, 0.004, 0.01), fins, (0, 35, 0), 8)
ring(F + Vector((0.066, 0, -0.003)), 0.0065, 0.0034, fins, (0, 90, 0), around=12)
for i in range(4):
    ball((0.078 + 0.005 * (i % 2), -0.03, 0.13 + i * 0.017), 0.004 + 0.0012 * i, glass("Bubbles", (0.9, 1.0, 1.0), 0.5), detail=8)
finish()
