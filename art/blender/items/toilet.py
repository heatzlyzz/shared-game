"""A toilet fit for a king."""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from shapes import *

reset()
china = glaze("China", WHITE)
gold = metal()
velvet = plush("Velvet", (0.75, 0.06, 0.12))
cushion = plush("Cushion", (0.55, 0.08, 0.3))
ruby = plastic("Ruby", (0.9, 0.05, 0.15))
sapphire = plastic("Sapphire", (0.1, 0.4, 0.95))
Y = -0.035
oval = (0.88, 1.06, 1)

# Bowl, pipe and foot flow into each other.
bowl = lathe([(0, 0), (0.07, 0), (0.075, 0.012), (0.057, 0.036), (0.05, 0.07), (0.068, 0.115), (0.093, 0.148), (0.098, 0.168), (0.092, 0.176), (0, 0.176)], china, (0, Y, 0), 28, 2, stretch=oval)
pipe = slab((0, 0.055, 0.085), (0.1, 0.12, 0.17), 0.03, china, rounds=3)
hollow = lathe([(0, 0.108), (0.05, 0.12), (0.07, 0.152), (0.08, 0.21), (0, 0.21)], china, (0, Y, 0), 28, 2, stretch=oval)
solid = fuse([bowl, pipe], china, 9000, 0.004, 5)
cut = solid.modifiers.new("hollow", "BOOLEAN")
cut.object = hollow
cut.operation = "DIFFERENCE"
reduce = solid.modifiers.new("reduce", "DECIMATE")
reduce.ratio = 0.17
select(solid)
for modifier in list(solid.modifiers):
    bpy.ops.object.modifier_apply(modifier=modifier.name)
bpy.data.objects.remove(hollow)
lathe([(0.066, 0), (0, 0)], glow("Water", (0.25, 0.65, 0.95), 0.25), (0, Y, 0.145), 20, 1, stretch=oval)
ring((0, Y, 0.182), 0.083, 0.0125, gold, stretch=(0.9, 1.07, 0.75), around=32, sides=8)

lathe([(0, -0.007), (0.066, -0.007), (0.075, -0.002), (0.075, 0.002), (0.066, 0.007), (0, 0.008)], gold, (0, 0.047, 0.258), 28, 1, (97, 0, 0), (1, 1.0, 1.0))
cutout((0, 0.036, 0.258), star(5, 0.034, 0.015), 0.006, ruby, (-7, 0, 0))
for s in (-1, 1):
    rope([(s * 0.026, 0.05, 0.188), (s * 0.046, 0.05, 0.188)], [0.0085, 0.0085], gold, 8)

slab((0, 0.096, 0.252), (0.212, 0.074, 0.17), 0.02, china, rounds=3)
slab((0, 0.094, 0.338), (0.23, 0.087, 0.025), 0.011, china, rounds=3)
lathe([(0.012, 0), (0.011, 0.01), (0, 0.012)], gold, (-0.086, 0.06, 0.305), 12, 1, (90, 0, 0))
rope([(-0.086, 0.047, 0.305), (-0.052, 0.044, 0.296)], [0.005, 0.0075], gold, 8)

T = Vector((0, 0.093, 0.35))
ball(T + Vector((0, 0, 0.006)), (0.06, 0.042, 0.013), cushion, detail=16)
ball(T + Vector((0, 0, 0.026)), (0.033, 0.033, 0.028), velvet, detail=14)
lathe([(0.036, 0.01), (0.04, 0.011), (0.041, 0.027), (0.037, 0.028)], gold, T, 24, 1)
for i in range(6):
    a = math.tau * i / 6
    out = Vector((math.sin(a), -math.cos(a), 0))
    cutout(T + out * 0.0375 + Vector((0, 0, 0.026)), [(-0.0195, 0), (0.0195, 0), (0.006, 0.016), (0, 0.031), (-0.006, 0.016)], 0.004, gold, (0, 0, math.degrees(a)))
    ball(T + out * 0.0375 + Vector((0, 0, 0.059)), 0.006, gold, detail=8)
    ball(T + out * 0.0405 + Vector((0, 0, 0.019)), 0.0062, ruby if i % 2 == 0 else sapphire, detail=6)
finish()
