"""A heavy dial telephone with only one number on it."""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from shapes import *
import shapes

reset()
shell = plastic("Bakelite", (0.15, 0.3, 0.29))
black = plastic("Black", (0.07, 0.065, 0.07))
chrome = metal("Chrome", CHROME)
brass = metal()
bone = matte("Bone", (0.82, 0.77, 0.64))
ink = matte("Ink", INK)
flex = matte("Flex", (0.1, 0.08, 0.08))


def prism(rows, mat, bevel):
    """Stacked rectangles: (half width, front y, back y, height), with their edges rounded over."""
    points = [p for w, f, b, z in rows for p in ((-w, f, z), (w, f, z), (w, b, z), (-w, b, z))]
    faces = [[0, 3, 2, 1], [len(points) - 4 + i for i in range(4)]] + [[i * 4 + s, i * 4 + (s + 1) % 4, (i + 1) * 4 + (s + 1) % 4, (i + 1) * 4 + s] for i in range(len(rows) - 1) for s in range(4)]
    obj = outward(shapes._mesh(points, faces, mat))
    edge = obj.modifiers.new("bevel", "BEVEL")
    edge.width, edge.segments, edge.limit_method, edge.angle_limit = bevel, 5, "ANGLE", math.radians(20)
    select(obj)
    bpy.ops.object.modifier_apply(modifier="bevel")
    return shapes._crisp(obj, 40)


# The body: a wide foot, a sloping front for the dial and a saddle for the handset.
prism([(0.118, -0.102, 0.094, 0.006), (0.118, -0.102, 0.094, 0.016)], black, 0.004)
prism([(0.113, -0.097, 0.09, 0.014), (0.111, -0.095, 0.088, 0.034), (0.082, -0.022, 0.066, 0.128), (0.074, -0.006, 0.054, 0.144)], shell, 0.011)
for x in (-0.095, 0.095):
    for y in (-0.08, 0.072):
        lathe([(0, 0), (0.009, 0), (0.0095, 0.007), (0, 0.007)], black, (x, y, 0), 14, 1)
# Ribs down both sides.
for s in (-1, 1):
    for i in range(6):
        y = -0.012 + i * 0.0145
        rope([(s * 0.109, y * 1.05, 0.043), (s * 0.0885, y * 0.9 + 0.004, 0.109)], [0.0026, 0.0026], shell, 8)

# The dial lies on the slope: normal tilted back by TILT degrees.
TILT = 52
C = Vector((0, -0.0615, 0.0815))
parts = [lathe([(0.0635, -0.004), (0.0635, 0.003), (0.0605, 0.0065), (0.057, 0.0055), (0.0555, 0.0035), (0, 0.0035)], chrome, sides=44, steps=1, crisp=30),
         lathe([(0.0555, 0.0037), (0, 0.0038)], bone, sides=40, steps=1)]
for i, (number, word) in enumerate(zip("1234567890", ("", "ABC", "DEF", "GHI", "JKL", "MNO", "PRS", "TUV", "WXY", "MUM"))):
    a = math.radians(58 - i * 29.5)
    at = Vector((math.sin(a) * 0.0415, math.cos(a) * 0.0415, 0.0042))
    parts.append(turned(letters((0, 0, 0), number, 0.0085, ink), at + Vector((0, 0.0022 if word else 0, 0)), (-90, 0, 0)))
    if word:
        parts.append(turned(letters((0, 0, 0), word, 0.0032, matte("Red ink", (0.55, 0.1, 0.09))), at + Vector((0, -0.0052, 0)), (-90, 0, 0)))
# The finger wheel has ten real holes.
wheel = lathe([(0, 0.0085), (0.053, 0.0085), (0.0545, 0.0095), (0.0535, 0.0112), (0, 0.0118)], chrome, sides=48, steps=1)
drills = []
for i in range(10):
    a = math.radians(58 - i * 29.5)
    drills.append(lathe([(0, 0), (0.0088, 0), (0.0088, 0.02), (0, 0.02)], chrome, (math.sin(a) * 0.0415, math.cos(a) * 0.0415, 0), 16, 1))
drill = join(drills)
cut = wheel.modifiers.new("holes", "BOOLEAN")
cut.object, cut.operation = drill, "DIFFERENCE"
select(wheel)
bpy.ops.object.modifier_apply(modifier="holes")
bpy.data.objects.remove(drill)
parts.append(shapes._crisp(wheel, 30))
for i in range(10):
    a = math.radians(58 - i * 29.5)
    parts.append(ring((math.sin(a) * 0.0415, math.cos(a) * 0.0415, 0.0112), 0.0091, 0.0009, chrome, around=18, sides=5))
parts.append(lathe([(0.0225, 0.0112), (0.0225, 0.0135), (0.021, 0.0145), (0, 0.0145)], brass, sides=30, steps=1))
parts.append(lathe([(0.0195, 0.0146), (0, 0.0148)], bone, sides=28, steps=1))
for z, word, high in ((0.0052, "WRONG", 0.0066), (-0.0048, "NUMBER", 0.0066)):
    parts.append(turned(letters((0, 0, 0), word, high, ink), (0, z, 0.0152), (-90, 0, 0)))
a = math.radians(122)
parts.append(turned(board((0, 0, 0), [(-0.0025, -0.0135), (0.0025, -0.0135), (0.0035, 0.006), (-0.0035, 0.006)], 0.0022, chrome, 0.0008, rounds=1), (math.sin(a) * 0.0545, math.cos(a) * 0.0545, 0.0142), (90, 0, 122)))
turned(join(parts), C, (TILT, 0, 0))

# The cradle: four prongs and two plungers.
for s in (-1, 1):
    slab((s * 0.0545, 0.024, 0.146), (0.022, 0.054, 0.009), 0.003, shell)
    for y in (0.001, 0.047):
        rope([(s * 0.0545, y, 0.147), (s * 0.0545, y + (0.004 if y > 0.02 else -0.004), 0.161), (s * 0.0545, y + (0.006 if y > 0.02 else -0.006), 0.17)], [0.0065, 0.0055, 0.004], shell, 12, 3)
    lathe([(0.0055, 0), (0.0055, 0.008), (0.004, 0.0095), (0, 0.0095)], chrome, (s * 0.054, 0.024, 0.15), 14, 1)

# The handset, a boxy bar with two cups that face down.
H = Vector((0, 0.024, 0.17))
bar = turned(loft([(0.093, 0.002, 0.0135, 0.0115), (0.072, 0.0135, 0.0125, 0.0115), (0.045, 0.0185, 0.0115, 0.0095), (0, 0.02, 0.0112, 0.009), (-0.045, 0.0185, 0.0115, 0.0095), (-0.072, 0.0135, 0.0125, 0.0115), (-0.093, 0.002, 0.0135, 0.0115)], shell, 24, 5, 3.2), H, (0, 0, 90))
for s in (-1, 1):
    cup = [lathe([(0, -0.0265), (0.026, -0.0265), (0.0282, -0.024), (0.0278, -0.0135), (0.0265, -0.0125), (0.0265, -0.0105), (0.025, -0.006), (0.0185, 0.004), (0.01, 0.0105), (0, 0.0118)], shell, sides=34, steps=1, crisp=30),
           ring((0, 0, -0.0125), 0.0268, 0.0008, black, around=34, sides=5), lathe([(0, -0.0272), (0.021, -0.0272), (0.0215, -0.0262)], black, sides=26, steps=1)]
    for i in range(18):
        r = 0.0044 * math.sqrt(i)
        cup.append(ball((math.sin(i * 2.4) * r, math.cos(i * 2.4) * r, -0.0274), (0.0011, 0.0011, 0.0004), bone, detail=8))
    turned(join(cup), H + Vector((s * 0.1, 0, 0.0005)), (0, s * 13, 0))
turned(letters((0, 0, 0), "PROPERTY OF SOMEBODY ELSE", 0.0048, bone), H + Vector((0, -0.0112, 0.0205)), (0, 0, 0))

# A curly cord that nobody ever untangled.
coil, turns = [], 26
route = curve_through([(-0.108, 0.026, 0.148), (-0.132, 0.02, 0.115), (-0.1385, 0.012, 0.062), (-0.139, 0.01, 0.022), (-0.136, 0.035, 0.0095), (-0.129, 0.068, 0.0095), (-0.112, 0.086, 0.0165)], 60)
for i, p in enumerate(route):
    ahead = (route[min(i + 1, len(route) - 1)] - route[max(i - 1, 0)]).normalized()
    side = ahead.cross(Vector((0.2, 1, 0.1))).normalized()
    a = math.tau * turns * i / (len(route) - 1)
    loose = min(1, i / 12, (len(route) - 1 - i) / 12)
    coil.append(p + (side * math.cos(a) + ahead.cross(side) * math.sin(a)) * 0.0062 * loose)
rope(coil, [0.0019] * len(coil), flex, 5, 1)


def bend(p):
    """A heavy handset on a pinched body."""
    waist = 1 - 0.1 * math.sin(math.pi * ease(0.02, 0.155, p.z))
    p = Vector((p.x * waist if p.x > -0.115 else p.x, p.y, p.z))
    if p.x > -0.13:
        up = ease(0.143, 0.165, p.z)
        p = grow(p, (0, 0.024, 0.155), 0.18 * up)
        p.z += 0.01 * math.cos(p.x * 14) * up
    return p


finish(bend)
