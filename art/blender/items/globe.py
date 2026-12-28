"""A tilted globe on a turned wooden foot, with a pin where the treasure is. The map is shared/items/world.png."""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from shapes import *

reset()
walnut = wood("Walnut", (0.36, 0.2, 0.11))
brass = metal()
C = Vector((0, 0, 0.243))
TILT = 23

lathe([(0, 0), (0.1, 0), (0.108, 0.006), (0.107, 0.014), (0.1, 0.0195), (0.093, 0.0205), (0.088, 0.0265), (0.07, 0.029), (0.04, 0.037), (0.022, 0.05), (0.018, 0.062), (0.026, 0.069), (0.0315, 0.078), (0.027, 0.088), (0.016, 0.093), (0.0135, 0.1), (0, 0.101)], walnut, sides=44, steps=4)
ring((0, 0, 0.0215), 0.0955, 0.004, brass, around=48, sides=8)
ring((0, 0, 0.0655), 0.0215, 0.003, brass, around=28, sides=8)
half = [(math.sin(math.radians(a)) * 0.122, -math.cos(math.radians(a)) * 0.122) for a in range(0, 181, 6)]
lathe(half, glaze("World", (0.1, 0.4, 0.75)), C, 48, 1, (0, TILT, 0), start=-130)

# A flat brass half ring holds both poles and reaches round to the post underneath.
points, faces = [], []
stops = list(range(92, -126, -6))
for a in stops:
    out = Vector((-math.cos(math.radians(a)), 0, math.sin(math.radians(a))))
    for r, y in ((0.1315, -0.0095), (0.1325, -0.0115), (0.1425, -0.0115), (0.1445, -0.0095), (0.1445, 0.0095), (0.1425, 0.0115), (0.1325, 0.0115), (0.1315, 0.0095)):
        points.append(tuple(out * r + Vector((0, y, 0))))
for i in range(len(stops) - 1):
    faces += [[i * 8 + s, i * 8 + (s + 1) % 8, (i + 1) * 8 + (s + 1) % 8, (i + 1) * 8 + s] for s in range(8)]
faces += [list(range(7, -1, -1)), [(len(stops) - 1) * 8 + s for s in range(8)]]

import shapes
arm = shapes._mesh(points, faces, brass, at=C, rotation=(0, TILT, 0), crisp=30)
select(arm)
bpy.ops.object.mode_set(mode="EDIT")
bpy.ops.mesh.select_all(action="SELECT")
bpy.ops.mesh.normals_make_consistent(inside=False)
bpy.ops.object.mode_set(mode="OBJECT")
ink = matte("Ink", INK)
for a in range(80, -81, -10):
    b = math.radians(a)
    spot = Vector((-math.cos(b), 0, math.sin(b))) * 0.1365
    t = math.radians(TILT)
    slab(C + Vector((spot.x * math.cos(t) + spot.z * math.sin(t), -0.0116, -spot.x * math.sin(t) + spot.z * math.cos(t))), (0.0055 if a % 30 else 0.0085, 0.0008, 0.0011), 0.0002, ink, (0, TILT + a, 0), 1)

pole = Vector((math.sin(math.radians(TILT)), 0, math.cos(math.radians(TILT))))
for end in (-1, 1):
    rope([C + pole * 0.118 * end, C + pole * 0.143 * end], [0.0045, 0.0045], brass, 8)
    ball(C + pole * 0.1465 * end, 0.0095, brass, detail=14)
ring(C + pole * 0.1225, 0.012, 0.0025, brass, (0, TILT, 0), around=20, sides=8)

# A pin with a flag, stuck right in the good spot.
out = Vector((0.32, -0.84, 0.42)).normalized()
foot = C + out * 0.121
rope([foot, foot + out * 0.032], [0.0012, 0.0012], metal("Steel", CHROME), 6)
ball(foot + out * 0.032, 0.0085, plastic("Red", (0.7, 0.1, 0.09)), detail=12)
finish()
