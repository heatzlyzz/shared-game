"""A lawn flamingo, seen from its best side."""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from shapes import *

reset()
pink = plastic("Pink", (1.0, 0.32, 0.52))
hot = plastic("Hot pink", (0.93, 0.14, 0.4))
grass = matte("Grass", (0.3, 0.66, 0.22))
leg = metal("Leg", (0.95, 0.5, 0.45))

lathe([(0, 0), (0.1, 0), (0.106, 0.01), (0.088, 0.025), (0.04, 0.034), (0, 0.036)], grass, sides=20, steps=2)
for i in range(40):
    a = i * 2.4
    reach = 0.0155 * math.sqrt(i + 0.5)
    foot = Vector((math.sin(a) * reach, -math.cos(a) * reach, 0.027 - reach * 0.08))
    tip = foot + Vector((math.sin(a * 3) * 0.014, math.cos(a * 3) * 0.014, 0.024 + 0.01 * (i % 3)))
    side = Vector((math.cos(a), math.sin(a), 0)) * 0.005
    back = Vector((-math.sin(a), math.cos(a), 0)) * 0.004
    mesh = bpy.data.meshes.new("blade")
    mesh.from_pydata([foot - side, foot + side, foot + back, tip], [], [(0, 1, 3), (1, 2, 3), (2, 0, 3)])
    mesh.materials.append(grass)
    bpy.context.collection.objects.link(bpy.data.objects.new("blade", mesh))
daisy((0.062, -0.062, 0.04), 0.017, matte("White", (1, 0.98, 0.93)), (-50, 0, 20), 7)
daisy((-0.05, -0.074, 0.039), 0.014, matte("Yellow", (1.0, 0.85, 0.3)), (-50, 0, -10), 7)

rope([(-0.02, 0, 0.02), (-0.02, 0, 0.12), (-0.02, 0, 0.2)], [0.007, 0.0105, 0.007], leg, 10, 4)
rope([(0.0, -0.02, 0.2), (0.05, -0.025, 0.14)], [0.007, 0.008], leg, 10)
ball((0.05, -0.025, 0.14), 0.0112, leg, detail=10)
rope([(0.05, -0.025, 0.14), (-0.012, -0.022, 0.113)], [0.008, 0.006], leg, 10)

body = rope([(0.07, 0, 0.245), (0.025, 0, 0.234), (-0.045, 0, 0.24), (-0.11, 0, 0.266), (-0.162, 0, 0.3)], [0.038, 0.06, 0.064, 0.036, 0.007], pink, 20, 6)
neck = rope([(0.055, 0, 0.24), (0.112, 0, 0.262), (0.124, 0, 0.312), (0.088, 0, 0.35), (0.066, 0, 0.392), (0.092, 0, 0.425)], [0.045, 0.029, 0.0195, 0.0165, 0.0165, 0.02], pink, 16, 6)
fuse([body, neck, ball((0.1, 0, 0.424), (0.037, 0.028, 0.029)), ball((0.123, 0, 0.421), (0.02, 0.017, 0.017))], pink, 1150, 0.0036, 4)

rope([(0.125, 0, 0.422), (0.148, 0, 0.417), (0.16, 0, 0.399)], [0.0165, 0.0145, 0.0115], plastic("Bill", (0.97, 0.92, 0.8)), 12, 4)
rope([(0.159, 0, 0.402), (0.163, 0, 0.387), (0.155, 0, 0.371)], [0.0122, 0.0095, 0.003], plastic("Ink", INK), 12, 4)
for s in (-1, 1):
    googly((0.106, s * 0.0235, 0.434), 0.0125, 0 if s < 0 else 180)
    # Four long feathers, each tucked under the one in front.
    for i in range(4):
        ball((-0.012 - i * 0.027, s * (0.063 - i * 0.0075), 0.25 + i * 0.007), (0.062 - i * 0.005, 0.0135, 0.031 - i * 0.002),
             hot if i % 2 == 0 else pink, (0, 16 + i * 5, s * 10), 13)
finish()
