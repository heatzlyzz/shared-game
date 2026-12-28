"""A twin bell alarm clock."""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from shapes import *

reset()
enamel = plastic("Teal", (0.1, 0.62, 0.66))
brass = metal()
ink = matte("Ink", INK)
red = plastic("Red", (0.9, 0.15, 0.1))
C = 0.162
face = (90, 0, 0)

lathe([(0, -0.062), (0.085, -0.062), (0.118, -0.048), (0.129, -0.005), (0.128, 0.04), (0.122, 0.06), (0.112, 0.065), (0.104, 0.052)], enamel, (0, 0, C), 36, 2, face)
lathe([(0.106, 0), (0, 0)], glow("Face", (0.96, 0.93, 0.8), 0.12), (0, -0.053, C), 32, 1, face)
ring((0, -0.058, C), 0.105, 0.0045, brass, face, around=36)
for i in range(12):
    a = math.radians(30 * i)
    at = (math.sin(a) * 0.08, -0.0545, C + math.cos(a) * 0.08)
    if i % 3 == 0:
        letters((at[0], at[1], at[2]), ("12", "3", "6", "9")[i // 3], 0.024, ink)
    else:
        slab((math.sin(a) * 0.088, -0.0545, C + math.cos(a) * 0.088), (0.005, 0.003, 0.014), 0.001, ink, (0, 30 * i, 0), 1)
for turn, long, wide, mat in ((-55, 0.05, 0.011, ink), (55, 0.07, 0.008, ink), (180, 0.055, 0.003, red)):
    a = math.radians(turn)
    slab((math.sin(a) * long * 0.45, -0.059 - (0.002 if mat == red else 0), C + math.cos(a) * long * 0.45), (wide, 0.003, long + 0.012), 0.0014, mat, (0, turn, 0), 1)
ball((0, -0.062, C), (0.009, 0.005, 0.009), brass, detail=10)

for s in (-1, 1):
    lean = s * 33
    out = Vector((math.sin(math.radians(lean)), 0, math.cos(math.radians(lean))))
    mid = Vector((0, 0, C))
    rope([mid + out * 0.115, mid + out * 0.155], [0.009, 0.007], brass, 8)
    lathe([(0, 0.022), (0.046, 0.012), (0.053, 0), (0.057, 0.0), (0.055, 0.012), (0.044, 0.034), (0.022, 0.047), (0, 0.05)], brass, mid + out * 0.143, 20, 2, (0, lean, 0))
    ball(mid + out * 0.198, 0.0095, brass, detail=10)
    lathe([(0, 0), (0.009, 0.001), (0.012, 0.01), (0.01, 0.025), (0.014, 0.06), (0.0, 0.065)], brass, (s * 0.1, 0, 0), 12, 2, (0, s * -28, 0))
rope([(0, 0, C + 0.12), (0, 0, C + 0.18)], [0.005, 0.004], brass, 8)
rope([(-0.013, 0, C + 0.183), (0.013, 0, C + 0.183)], [0.012, 0.012], brass, 12)
# Winding keys on the back.
ring((0, 0.068, C + 0.035), 0.017, 0.005, brass, (90, 0, 0), around=14)
ring((0, 0.068, C - 0.035), 0.012, 0.005, brass, (90, 0, 0), around=14)
finish()
