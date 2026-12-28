"""A tilted globe on a turned wooden foot. The map is added in the game."""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from shapes import *

reset()
walnut = wood("Walnut", (0.52, 0.28, 0.14))
brass = metal()
C = Vector((0, 0, 0.243))
TILT = 23

lathe([(0, 0), (0.1, 0), (0.108, 0.006), (0.106, 0.017), (0.092, 0.024), (0.07, 0.027), (0.04, 0.037), (0.022, 0.05), (0.018, 0.064), (0.03, 0.075), (0.028, 0.088), (0, 0.096)], walnut, sides=36, steps=2)
ring((0, 0, 0.0235), 0.095, 0.0045, brass, around=36)
half = [(math.sin(math.radians(a)) * 0.122, -math.cos(math.radians(a)) * 0.122) for a in range(0, 181, 10)]
lathe(half, glaze("World", (0.1, 0.4, 0.75)), C, 44, 1, (0, TILT, 0), start=-130)
arm = [(-math.cos(math.radians(a)) * 0.137, 0, math.sin(math.radians(a)) * 0.137) for a in range(90, -91, -15)]
rope(arm, [0.0065] * len(arm), brass, 8, 2)
arm = bpy.context.object
arm.rotation_euler = (0, math.radians(TILT), 0)
arm.location = C
bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
pole = Vector((math.sin(math.radians(TILT)), 0, math.cos(math.radians(TILT))))
for end in (-1, 1):
    rope([C + pole * 0.118 * end, C + pole * 0.143 * end], [0.005, 0.005], brass, 8)
    ball(C + pole * 0.145 * end, 0.0105, brass, detail=12)
finish()
