"""A plumbing prize: a small porcelain toilet with a gold seat on a plinth."""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from shapes import *
import shapes

reset()
china = glaze("China", (0.88, 0.87, 0.83))
gold = metal()
mahogany = wood("Mahogany", (0.22, 0.11, 0.07))
ink = matte("Ink", (0.12, 0.07, 0.03))
paper = matte("Paper", (0.86, 0.84, 0.78))
velvet = plush("Velvet", (0.4, 0.07, 0.1))

slab((0, 0, 0.012), (0.212, 0.262, 0.024), 0.003, mahogany)
slab((0, 0, 0.028), (0.196, 0.246, 0.009), 0.0035, mahogany)
slab((0, 0, 0.055), (0.18, 0.23, 0.046), 0.0025, mahogany)
slab((0, 0, 0.081), (0.19, 0.24, 0.007), 0.0025, mahogany)
slab((0, 0, 0.0855), (0.172, 0.222, 0.003), 0.001, velvet, rounds=1)
plate((0, -0.1162, 0.0545), (0.156, 0.037), [("PLUMBER OF THE YEAR", 0.0088, 0.0085), ("1987   (RUNNER-UP)", 0.0066, -0.0075)], gold, ink)

# Pedestal, bowl and rim, each oval a little further forward than the last.
Y = -0.028


def oval(rows, mat, sides=40, crisp=50, close=False):
    """Stacked ovals: (half width, front, back, height), egg shaped with the point to the front."""
    points, faces = [], []
    line = curve_through(rows, 4)
    for w, front, back, z in line:
        for s in range(sides):
            a = math.tau * s / sides
            c, n = math.cos(a), math.sin(a)
            points.append((c * w, n * (back if n > 0 else front), z))
    for i in range(len(line) - 1):
        faces += [[i * sides + s, i * sides + (s + 1) % sides, (i + 1) * sides + (s + 1) % sides, (i + 1) * sides + s] for s in range(sides)]
    if close:
        faces += [list(range(sides))[::-1], [(len(line) - 1) * sides + s for s in range(sides)]]
    return shapes._mesh(points, faces, mat, at=(0, Y, 0), crisp=crisp)


oval([(0.047, 0.05, 0.085, 0.087), (0.0475, 0.0505, 0.0855, 0.094), (0.041, 0.042, 0.083, 0.1), (0.036, 0.034, 0.081, 0.125), (0.04, 0.042, 0.081, 0.15), (0.056, 0.064, 0.081, 0.176), (0.0665, 0.08, 0.08, 0.199), (0.0695, 0.0845, 0.08, 0.213),
      (0.069, 0.084, 0.0795, 0.2185), (0.064, 0.079, 0.074, 0.2205), (0.0555, 0.069, 0.06, 0.219), (0.0525, 0.066, 0.056, 0.212), (0.047, 0.056, 0.049, 0.192), (0.033, 0.034, 0.035, 0.168), (0.02, 0.018, 0.022, 0.157), (0.001, 0.001, 0.001, 0.155)], china)
ball((0, Y, 0.172), (0.0365, 0.0395, 0.0008), glow("Water", (0.3, 0.45, 0.5), 0.05), detail=18)
# The trap under the bowl shows through the side of the pedestal.
for s in (-1, 1):
    rope([(s * 0.031, -0.005, 0.158), (s * 0.034, 0.024, 0.136), (s * 0.033, 0.043, 0.152), (s * 0.031, 0.05, 0.12), (s * 0.03, 0.043, 0.1)], [0.0095, 0.0125, 0.0125, 0.0125, 0.0095], china, 16, 6)
    lathe([(0.0055, 0), (0.005, 0.003), (0, 0.0055)], china, (s * 0.038, 0.012, 0.0945), 14, 3)
# A gold seat, a raised lid and their hinge.
oval([(0.056, 0.07, 0.056, 0.2215), (0.071, 0.087, 0.074, 0.2215), (0.0735, 0.0895, 0.076, 0.2245), (0.0705, 0.0865, 0.0735, 0.2285), (0.0625, 0.078, 0.064, 0.2295), (0.055, 0.0695, 0.0555, 0.2275), (0.0535, 0.068, 0.0545, 0.2245), (0.056, 0.07, 0.056, 0.2215)], gold)
lid = oval([(0.02, 0.025, 0.02, 0.0), (0.066, 0.083, 0.064, 0.0), (0.0715, 0.0885, 0.069, 0.0025), (0.0705, 0.0875, 0.068, 0.0055), (0.062, 0.077, 0.06, 0.0075), (0.02, 0.025, 0.02, 0.009)], gold, close=True)
pivot(lid, (0, 0.041, 0))
lid.rotation_euler = (math.radians(-97), 0, 0)
lid.location = (0, 0.051, 0.232)
bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
turned(letters((0, 0, 0), "NO. 2", 0.026, ink), (0, 0.05, 0.302), (-7, 0, 0))
for s in (-1, 1):
    rope([(s * 0.02, 0.051, 0.23), (s * 0.034, 0.051, 0.23)], [0.0052, 0.0052], gold, 12)

# Cistern with a lid, a lever, a pipe and a spare roll.
slab((0, 0.0905, 0.297), (0.158, 0.044, 0.128), 0.009, china, rounds=4)
slab((0, 0.0905, 0.2325), (0.12, 0.038, 0.022), 0.008, china, rounds=3)
slab((0, 0.089, 0.3655), (0.168, 0.0545, 0.0125), 0.004, china, rounds=3)
slab((0, 0.089, 0.3735), (0.156, 0.046, 0.005), 0.002, china)
lathe([(0.0085, 0), (0.008, 0.0035), (0.004, 0.005), (0, 0.005)], gold, (-0.0685, 0.0688, 0.346), 16, 2, (90, 0, 0))
rope([(-0.0685, 0.062, 0.346), (-0.058, 0.0605, 0.3455), (-0.046, 0.062, 0.3425)], [0.0028, 0.0032, 0.0046], gold, 10, 4)
rope([(0.062, 0.095, 0.236), (0.064, 0.098, 0.2), (0.064, 0.1, 0.13), (0.064, 0.1, 0.088)], [0.0038] * 4, gold, 10, 4)
lathe([(0.008, 0), (0.0075, 0.003), (0.004, 0.004)], gold, (0.064, 0.1, 0.087), 14, 1)
R = Vector((0.034, 0.088, 0.376))
lathe([(0.0095, 0.0), (0.0215, 0.0), (0.0225, 0.001), (0.0225, 0.036), (0.0215, 0.037), (0.0095, 0.037), (0.009, 0.036), (0.009, 0.001)], paper, R, 30, 1)
for r in (0.0125, 0.0155, 0.0185):
    ring(R + Vector((0, 0, 0.0372)), r, 0.0004, matte("Card", (0.62, 0.52, 0.38)), around=28, sides=4)
# The loose sheet, folded to a point, as in good hotels.
board(R + Vector((0.0, -0.0235, 0.013)), [(-0.013, 0.023), (0.013, 0.023), (0.013, -0.014), (0, -0.026), (-0.013, -0.014)], 0.0008, paper, 0.0002, (3, 0, 0), 1)


def bend(p):
    if p.z > 0.225:
        return Vector((p.x * (0.94 + 0.3 * ease(0.225, 0.38, p.z)), p.y, p.z))
    fat = 1 + 0.14 * ease(0.13, 0.2, p.z)
    return Vector((p.x * fat, p.y * (1 + 0.06 * ease(0.13, 0.2, p.z)), p.z))


finish(bend)
