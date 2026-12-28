"""The roundabout: five house fronts, street furniture and trees.

Output path ending in all.glb builds everything next to it, or give <name>.glb for one piece.
Fronts face -Y (+Z in Godot). Every front door is at x = 0 on the front wall, at y = -depth / 2.
"""
import os
import random
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from clay import *

OUT, PICTURE = sys.argv[sys.argv.index("--") + 1:][:2]


def M(name):
    return material(name, *{
        "Cream": ((0.93, 0.87, 0.74), 0.85), "Trim": ((0.96, 0.94, 0.88), 0.6), "Wood": ((0.45, 0.27, 0.15), 0.8), "Stone": ((0.55, 0.54, 0.55), 0.95),
        "Brick": ((0.63, 0.27, 0.2), 0.9), "Teal": ((0.18, 0.5, 0.5), 0.6), "Mustard": ((0.88, 0.63, 0.18), 0.7), "RedPaint": ((0.76, 0.18, 0.16), 0.6),
        "Pink": ((0.93, 0.6, 0.66), 0.8), "Lilac": ((0.6, 0.5, 0.78), 0.8), "Mint": ((0.62, 0.82, 0.7), 0.8), "White": ((0.94, 0.94, 0.92), 0.7),
        "RoofRed": ((0.58, 0.2, 0.15), 0.85), "RoofBlue": ((0.2, 0.28, 0.45), 0.8), "RoofGreen": ((0.17, 0.36, 0.28), 0.8), "RoofPurple": ((0.33, 0.2, 0.42), 0.8),
        "Iron": ((0.09, 0.1, 0.12), 0.45), "Gold": ((1, 0.76, 0.25), 0.3, 0.6), "Leaf": ((0.2, 0.42, 0.2), 0.95), "LeafDark": ((0.12, 0.31, 0.2), 0.95),
        "Bark": ((0.33, 0.21, 0.14), 0.95), "Rubber": ((0.07, 0.07, 0.08), 0.8), "Water": ((0.25, 0.55, 0.75), 0.08), "Petal": ((0.95, 0.4, 0.45), 0.7),
        "Orange": ((0.97, 0.55, 0.15), 0.6),
        "WindowGlow": ((1, 0.74, 0.36), 0.4, 0, 1.6), "LampGlow": ((1, 0.85, 0.55), 0.4, 0, 5), "WindowDark": ((0.13, 0.18, 0.3), 0.1),
    }[name])


def block(at, size, mat, bevel=0.03, turn=(0, 0, 0)):
    bpy.ops.mesh.primitive_cube_add(size=1, location=at)
    obj = bpy.context.object
    obj.scale = size
    obj.rotation_euler = [math.radians(a) for a in turn]
    bpy.ops.object.transform_apply(location=False, rotation=True, scale=True)
    if bevel:
        mod = obj.modifiers.new("b", "BEVEL")
        mod.width = min(bevel, min(size) * 0.45)
        mod.segments = 2
        bpy.ops.object.modifier_apply(modifier="b")
    obj.data.materials.append(M(mat))
    bpy.ops.object.shade_auto_smooth()
    return obj


def drum(at, radius, height, mat, top=None, sides=32):
    bpy.ops.mesh.primitive_cone_add(vertices=sides, radius1=radius, radius2=radius if top is None else top, depth=height,
                                    location=(at[0], at[1], at[2] + height / 2))
    obj = bpy.context.object
    obj.data.materials.append(M(mat))
    bpy.ops.object.shade_auto_smooth()
    return obj


def prism(width, depth, height, z, mat, y=0.0):
    """Triangular end wall under a gable roof; the ridge runs front to back."""
    w, d = width / 2, depth / 2
    verts = [(-w, y - d, z), (w, y - d, z), (0, y - d, z + height), (-w, y + d, z), (w, y + d, z), (0, y + d, z + height)]
    mesh = bpy.data.meshes.new("gable")
    mesh.from_pydata(verts, [], [(0, 1, 2), (4, 3, 5), (0, 3, 4, 1), (1, 4, 5, 2), (3, 0, 2, 5)])
    obj = bpy.data.objects.new("gable", mesh)
    bpy.context.collection.objects.link(obj)
    mesh.materials.append(M(mat))
    return [obj]


def gable(width, depth, height, z, wall, roof, y=0.0, x=0.0, over=0.4):
    out = prism(width, depth, height, z, wall, y)
    slope = math.hypot(width / 2, height)
    angle = math.degrees(math.atan2(height, width / 2))
    rows = max(4, round(slope / 0.42))
    for s in (-1, 1):
        for i in range(rows):  # overlapping rows of shingles
            t = (i + 0.5) / rows * (slope + over) - over
            cx, cz = s * (width / 2 - t * math.cos(math.radians(angle))), z + t * math.sin(math.radians(angle))
            out.append(block((cx, y, cz + 0.11), ((slope + over) / rows + 0.09, depth + over * 2, 0.09), roof, 0.03, (0, s * (angle + 5), 0)))
        out.append(block((s * (width / 4 + 0.05), y - depth / 2 - over, z + height / 2 + 0.02), (slope + over, 0.09, 0.2), "Trim", 0.02, (0, s * angle, 0)))
    out.append(block((0, y, z + height + 0.2), (0.24, depth + over * 2 + 0.06, 0.16), roof, 0.06))
    for obj in out:
        obj.location.x += x
    return out


def window(x, y, z, w=1.0, h=1.2, shutters=None, lit=True, box=True, side=0):
    """side 0 is on the front wall; 1 and -1 are the right and left walls."""
    out = [block((0, 0, 0), (w + 0.2, 0.14, h + 0.2), "Trim", 0.03), block((0, -0.055, 0), (w, 0.08, h), "WindowGlow" if lit else "WindowDark", 0.0),
           block((0, -0.1, 0), (0.05, 0.05, h), "Trim", 0.01), block((0, -0.1, 0.08), (w, 0.05, 0.05), "Trim", 0.01),
           block((0, -0.13, -h / 2 - 0.12), (w + 0.34, 0.26, 0.09), "Trim", 0.03)]
    if shutters:
        for s in (-1, 1):
            out.append(block((s * (w / 2 + 0.33), -0.05, 0), (0.4, 0.09, h + 0.1), shutters, 0.03))
            out += [block((s * (w / 2 + 0.33), -0.1, -h / 2 + 0.16 + i * (h - 0.2) / 5), (0.29, 0.04, 0.07), shutters, 0.015) for i in range(6)]
    if box:
        out.append(block((0, -0.27, -h / 2 - 0.02), (w, 0.24, 0.2), "Wood", 0.03))
        out += [ball((-w / 2 + 0.12 + i * (w - 0.24) / 5, -0.29, -h / 2 + 0.13 + (i % 2) * 0.04), 0.1, M(("Leaf", "Petal", "Mustard")[i % 3]), detail=12) for i in range(6)]
    obj = join(out)
    pivot(obj, (0, 0, 0))
    obj.rotation_euler.z = math.radians(90 * side)
    obj.location = (x, y, z)
    return [obj]


def door(y, color, z=0.3, arch=True):
    out = [block((0, y, z + 1.12), (1.36, 0.2, 2.34), "Trim", 0.04), block((0, y - 0.09, z + 1.06), (1.06, 0.1, 2.12), color, 0.03),
           ball((0.4, y - 0.18, z + 1.0), 0.055, M("Gold"), detail=12), ball((0, y - 0.15, z + 1.45), (0.09, 0.04, 0.1), M("Gold"), detail=12),
           block((0, y - 0.7, z / 2), (2.0, 1.4, z), "Stone", 0.05), block((0, y - 1.55, z / 4), (2.3, 0.6, z / 2), "Stone", 0.05),
           block((0, y - 0.62, z + 0.02), (0.95, 0.55, 0.035), "Mustard", 0.01)]
    for x in (-0.33, 0.33):
        for dz in (0.55, 1.6):
            if x or dz:
                out.append(block((x * 0.75, y - 0.15, z + dz), (0.34, 0.03, 0.62), color, 0.012))
    if arch:
        out += [ball((0, y - 0.04, z + 2.3), (0.72, 0.14, 0.42), M("Trim")), ball((0, y - 0.1, z + 2.32), (0.54, 0.12, 0.29), M("WindowGlow"))]
    for s in (-1, 1):
        out += [block((s * 0.95, y - 0.14, z + 1.75), (0.1, 0.16, 0.1), "Iron", 0.02), ball((s * 0.95, y - 0.24, z + 1.75), (0.09, 0.09, 0.13), M("LampGlow"), detail=14)]
    return out


def chimney(x, y, z, height, mat="Brick"):
    return [block((x, y, z + height / 2), (0.75, 0.75, height), mat, 0.03), block((x, y, z + height), (0.92, 0.92, 0.18), "Stone", 0.03),
            drum((x, y, z + height + 0.08), 0.17, 0.34, "RoofRed", 0.14, 16)]


def shell(w, d, h, mat, base="Stone"):
    out = [block((0, 0, h / 2), (w, d, h), mat, 0.04), block((0, 0, 0.18), (w + 0.16, d + 0.16, 0.36), base, 0.05), block((0, 0, h - 0.08), (w + 0.18, d + 0.18, 0.2), "Trim", 0.04)]
    for sx in (-1, 1):
        for i in range(int(h / 0.42)):
            out.append(block((sx * (w / 2), -d / 2, 0.55 + i * 0.42), (0.42 if i % 2 else 0.3, 0.42 if i % 2 else 0.3, 0.32), "Trim", 0.04))
    return out


def cottage():
    w, d, h = 8.4, 6.4, 3.1
    out = shell(w, d, h, "Cream") + gable(w, d, 2.9, h, "Cream", "RoofRed") + door(-d / 2, "Teal") + chimney(2.6, 0.8, h + 0.6, 2.6)
    for x in (-2.7, 2.7):
        out += window(x, -d / 2, 1.65, 1.35, 1.25, "Teal")
    out += window(0, -d / 2, h + 1.25, 0.95, 0.95, "Teal")
    for s in (-1, 1):
        out += window(s * w / 2, 0, 1.65, 1.2, 1.2, "Teal", side=s)
    for s in (-1, 1):  # timber beams
        out.append(block((s * 1.75, -d / 2 - 0.02, h + 0.75), (0.16, 0.1, 1.7), "Wood", 0.02, (0, s * 32, 0)))
    out += [block((s * 1.15, -d / 2 - 1.15, 1.5), (0.16, 0.16, 2.5), "Wood", 0.03) for s in (-1, 1)]
    out += [block((s * 0.72, -d / 2 - 0.72, 3.02), (1.62, 1.6, 0.12), "RoofRed", 0.03, (0, s * 27, 0)) for s in (-1, 1)]
    return out


def townhouse():
    w, d, h = 6.4, 6.2, 7.2
    out = shell(w, d, h, "Pink", "Brick") + gable(w, d, 2.5, h, "Pink", "RoofBlue") + door(-d / 2, "Mustard") + chimney(-2.1, 1, h + 0.6, 2.3)
    for x in (-2.05, 2.05):
        out += window(x, -d / 2, 1.8, 1.0, 1.4, "White", box=True)
    for z in (4.5, 6.3):
        for x in (-2.05, 0, 2.05):
            out += window(x, -d / 2, z, 0.95, 1.15, "White" if x else None, lit=(x + z) % 2 < 1.2, box=z < 5)
    out += window(0, -d / 2, h + 1.05, 0.8, 0.8, None, box=False)
    for i in range(9):  # striped awning
        out.append(block((-1.44 + i * 0.36, -d / 2 - 0.62, 2.98), (0.36, 1.35, 0.08), "RedPaint" if i % 2 else "White", 0.02, (24, 0, 0)))
        out.append(ball((-1.44 + i * 0.36, -d / 2 - 1.22, 2.68), (0.18, 0.03, 0.13), M("RedPaint" if i % 2 else "White"), detail=12))
    out += [block((0, -d / 2 - 0.02, z), (w + 0.1, 0.14, 0.14), "White", 0.03) for z in (3.5, 5.4)]
    for s in (-1, 1):
        out += window(s * w / 2, 0, 4.5, 1.0, 1.2, "White", side=s) + window(s * w / 2, 0, 1.8, 1.0, 1.2, "White", side=s)
    return out


def goose_figure(x, y, z, k=1.0, mat="White"):
    return [melt([ball((x, y + 0.1 * k, z + 0.35 * k), (0.2 * k, 0.32 * k, 0.21 * k)), ball((x, y + 0.42 * k, z + 0.45 * k), (0.08 * k, 0.14 * k, 0.08 * k)),
                  tube([(x, y - 0.12 * k, z + 0.42 * k), (x, y - 0.22 * k, z + 0.7 * k), (x, y - 0.18 * k, z + 0.95 * k)], [0.1 * k, 0.065 * k, 0.07 * k]),
                  ball((x, y - 0.2 * k, z + 0.99 * k), (0.085 * k, 0.11 * k, 0.085 * k))], M(mat), 0.022 * k, 4, 0.6),
            ball((x, y - 0.35 * k, z + 0.97 * k), (0.045 * k, 0.1 * k, 0.032 * k), M("Orange"), detail=12), drum((x, y + 0.05 * k, z), 0.05 * k, 0.2 * k, "Orange", sides=10)] \
        + [ball((x + s * 0.07 * k, y - 0.25 * k, z + 1.02 * k), 0.016 * k, M("Iron"), detail=8) for s in (-1, 1)]


def manor():
    w, d, h = 11.0, 6.6, 5.9
    out = shell(w, d, h, "Mint") + gable(w, d, 2.6, h, "Mint", "RoofGreen") + door(-d / 2, "RedPaint") + chimney(-3.6, 1, h + 0.4, 2.7) + chimney(3.6, 1, h + 0.4, 2.7)
    for x in (-4.0, -2.15, 2.15, 4.0):
        for z in (1.75, 4.45):
            out += window(x, -d / 2, z, 0.95, 1.4, "RoofGreen", lit=not (x == 4.0 and z > 2), box=z < 2)
    out += window(0, -d / 2, 4.45, 1.2, 1.4, None, box=False)
    for x in (-1.75, 1.75):
        out += [drum((x, -d / 2 - 1.25, 0.3), 0.19, 2.75, "Trim", 0.16), block((x, -d / 2 - 1.25, 0.28), (0.55, 0.55, 0.3), "Trim", 0.04), block((x, -d / 2 - 1.25, 3.05), (0.5, 0.5, 0.16), "Trim", 0.04)]
    out += [block((0, -d / 2 - 0.75, 3.28), (4.4, 1.6, 0.32), "Trim", 0.05)] + prism(4.3, 1.4, 0.95, 3.42, "Trim", -d / 2 - 0.75)
    out += goose_figure(0, -d / 2 - 1.0, h + 0.15 - 1.55, 0.0001)[:0]
    for s in (-1, 1):
        out += [block((s * 2.6, -d / 2 - 2.0, 0.4), (0.7, 0.7, 0.8), "Stone", 0.05)] + goose_figure(s * 2.6, -d / 2 - 2.0, 0.8, 0.95)
        out += window(s * w / 2, 0, 1.75, 1.0, 1.4, "RoofGreen", side=s) + window(s * w / 2, 0, 4.45, 1.0, 1.4, "RoofGreen", side=s)
    return out


def lighthouse():
    w, d, h = 6.6, 5.6, 3.0
    out = shell(w, d, h, "White") + gable(w, d, 2.0, h, "White", "RoofBlue") + door(-d / 2, "RoofBlue")
    for x in (-2.1, 2.1):
        out += window(x, -d / 2, 1.65, 1.0, 1.1, "RoofBlue")
    x0, y0 = 4.1, 0.9
    for i in range(7):
        r = 2.0 - i * 0.13
        out.append(drum((x0, y0, i * 1.35), r, 1.35, "RedPaint" if i % 2 else "White", r - 0.13, 40))
    out += [drum((x0, y0, 9.4), 1.6, 0.18, "Iron"), drum((x0, y0, 9.55), 0.72, 1.35, "LampGlow", sides=24), drum((x0, y0, 10.85), 1.05, 0.95, "RedPaint", 0.06, 32),
            ball((x0, y0, 11.85), 0.14, M("Gold"), detail=12), ring((x0, y0, 10.25), 1.5, 0.035, M("Iron")), ring((x0, y0, 9.95), 1.5, 0.025, M("Iron"))]
    for i in range(12):
        a = math.tau * i / 12
        out.append(block((x0 + math.cos(a) * 1.5, y0 + math.sin(a) * 1.5, 9.9), (0.05, 0.05, 0.75), "Iron", 0))
        if i % 3 == 0:
            out.append(block((x0 + math.cos(a) * 0.74, y0 + math.sin(a) * 0.74, 10.2), (0.08, 0.08, 1.35), "Iron", 0))
    for z in (3.6, 6.3):
        out += window(x0 - 0.02, y0 - 1.68 + (z - 3.6) * 0.1, z, 0.6, 0.85, None, box=False)
    out += [ring((-2.95, -d / 2 - 0.12, 1.0), 0.33, 0.09, M("RedPaint"), (90, 0, 0)), ring((0, -d / 2 - 0.1, h + 1.0), 0.45, 0.1, M("Mustard"), (90, 0, 0)), ball((0, -d / 2 - 0.02, h + 1.0), (0.42, 0.05, 0.42), M("WindowGlow"))]
    return out


def mansion():
    w, d, h = 12.0, 7.0, 6.4
    out = shell(w, d, h, "Lilac") + gable(5.4, d + 1.0, 2.7, h, "Lilac", "RoofPurple", y=-0.5) + [block((0, -0.55, h / 2), (5.4, d + 0.9, h), "Lilac", 0.04)]
    front = -d / 2 - 1.0
    out += door(front, "RoofPurple") + [block((0, 0.3, h + 0.35), (w - 0.6, d - 0.8, 0.8), "RoofPurple", 0.2)]
    for s in (-1, 1):
        x = s * 6.0
        out += [drum((x, front + 1.3, 0), 1.55, 8.2, "Lilac", sides=40), drum((x, front + 1.3, 0), 1.7, 0.4, "Stone", sides=40), drum((x, front + 1.3, 8.05), 1.75, 0.3, "Gold", sides=40),
                drum((x, front + 1.3, 8.3), 1.95, 3.4, "RoofPurple", 0.05, 40), ball((x, front + 1.3, 11.8), 0.2, M("Gold"), detail=14),
                block((x + 0.42, front + 1.3, 12.35), (0.85, 0.04, 0.45), "Mustard", 0.01), drum((x, front + 1.3, 11.7), 0.035, 1.0, "Iron", sides=8)]
        for z in (1.9, 4.4, 6.9):
            out += window(x, front - 0.22, z, 0.75, 1.25, None, lit=z != 4.4, box=False)
        for z in (1.8, 4.6):
            out += window(s * 3.6, -d / 2, z, 1.2, 1.6, None, box=z < 2)
            out += window(s * 1.85, front, z, 0.85, 1.6, None, box=False)
        out += [block((s * 1.15, front - 0.62, 2.0), (0.22, 0.22, 3.4), "Gold", 0.05)]
    out += window(0, front, 4.75, 1.3, 1.7, None, box=False)
    out += [ring((0, front - 0.06, h + 1.05), 0.55, 0.08, M("Gold"), (90, 0, 0)), ball((0, front, h + 1.05), (0.53, 0.06, 0.53), M("White")),
            block((0, front - 0.09, h + 1.2), (0.05, 0.03, 0.34), "Iron", 0), block((0.12, front - 0.09, h + 1.05), (0.28, 0.03, 0.05), "Iron", 0), block((0, front - 0.75, 3.75), (3.0, 1.7, 0.22), "Gold", 0.06)]
    return out


def lamp_post():
    out = [drum((0, 0, 0), 0.2, 0.3, "Iron", 0.13), drum((0, 0, 0.3), 0.065, 2.7, "Iron", 0.05), ring((0, 0, 0.95), 0.07, 0.025, M("Iron")), ring((0, 0, 2.7), 0.075, 0.03, M("Iron")),
           drum((0, 0, 2.98), 0.13, 0.08, "Iron", 0.19), drum((0, 0, 3.05), 0.16, 0.45, "LampGlow", 0.22, 6), drum((0, 0, 3.5), 0.31, 0.22, "Iron", 0.04, 6), ball((0, 0, 3.75), 0.05, M("Iron"), detail=10)]
    return out + [block((math.cos(math.tau * i / 6) * 0.2, math.sin(math.tau * i / 6) * 0.2, 3.28), (0.03, 0.03, 0.48), "Iron", 0) for i in range(6)]


def tree():
    random.seed(4)
    trunk = tube([(0, 0, 0), (0.06, 0, 0.9), (0, 0.04, 1.9)], [0.24, 0.16, 0.13], M("Bark"))
    leaves = melt([ball((random.uniform(-0.75, 0.75), random.uniform(-0.75, 0.75), 2.7 + random.uniform(-0.5, 0.9)), random.uniform(0.6, 0.95), detail=16) for _ in range(11)], M("Leaf"), 0.09, 2, 0.6)
    return [trunk, leaves]


def pine():
    return [drum((0, 0, 0), 0.17, 0.8, "Bark")] + [melt([drum((0, 0, 0.55 + i * 0.75), 1.25 - i * 0.24, 1.25, "LeafDark", 0.1, 20)], M("LeafDark"), 0.06, 3, 0.6) for i in range(5)]


def hedge():
    random.seed(2)
    bush = melt([block((0, 0, 0.42), (2.0, 0.5, 0.8), "Leaf", 0.12)] + [ball((-0.9 + i * 0.2, random.uniform(-0.12, 0.12), random.uniform(0.55, 0.8)), 0.24, detail=12) for i in range(10)], M("Leaf"), 0.05, 3, 0.5)
    return [bush] + [ball((random.uniform(-0.9, 0.9), -0.27, random.uniform(0.3, 0.8)), 0.045, M("Petal"), detail=8) for _ in range(9)]


def mailbox():
    return [block((0, 0, 0.5), (0.1, 0.1, 1.0), "Wood", 0.02), block((0, 0, 1.12), (0.28, 0.5, 0.2), "RedPaint", 0.04), tube([(0, -0.25, 1.2), (0, 0.25, 1.2)], [0.14, 0.14], M("RedPaint")),
            block((0.17, 0.05, 1.32), (0.03, 0.05, 0.3), "Mustard", 0.01), block((0.17, 0, 1.44), (0.03, 0.15, 0.1), "Mustard", 0.01)]


def fountain():
    out = [drum((0, 0, 0), 2.5, 0.55, "Stone", 2.35, 48), drum((0, 0, 0.5), 2.12, 0.09, "Water", sides=48), ring((0, 0, 0.56), 2.32, 0.16, M("Stone")), drum((0, 0, 0.3), 0.6, 1.05, "Stone", 0.4),
           drum((0, 0, 1.3), 0.35, 0.3, "Stone", 1.0), drum((0, 0, 1.56), 0.9, 0.05, "Water"), drum((0, 0, 1.4), 0.3, 0.5, "Stone", 0.24)]
    out += goose_figure(0, 0.05, 1.88, 1.35, "Gold")
    out += [drum((0, 0.05 - 0.26, 1.88 + 1.42), 0.2, 0.03, "Iron"), drum((0, 0.05 - 0.26, 1.88 + 1.42), 0.13, 0.28, "Iron")]
    return out


def truck():
    """The un-burglars' box truck. The open back faces +Y; shelves along both sides, a computer desk at the front end.

    Cargo floor is at 0.5, shelf tops at 1.05, desk top at 1.25. The inside is 2.3 wide, from y = -1.9 to 3.0.
    """
    out = [block((0, 0.55, 0.43), (2.46, 4.9, 0.14), "Wood", 0.02), block((0, 0.55, 2.86), (2.5, 5.0, 0.12), "Mustard", 0.05), block((0, -1.93, 1.65), (2.46, 0.08, 2.4), "Mustard", 0.02)]
    for s in (-1, 1):
        out += [block((s * 1.2, 0.55, 1.65), (0.1, 4.95, 2.42), "Mustard", 0.03), block((s * 1.265, 0.55, 1.75), (0.03, 3.6, 0.95), "Trim", 0.01), block((s * 1.285, 0.55, 1.75), (0.02, 3.2, 0.14), "RedPaint", 0.005),
                block((s * 1.285, 0.55, 1.45), (0.02, 2.2, 0.08), "Teal", 0.005), block((s * 1.285, 0.55, 2.03), (0.02, 2.2, 0.08), "Teal", 0.005),
                block((s * 0.93, 1.0, 1.02), (0.46, 3.3, 0.06), "Wood", 0.015), block((s * 0.715, 1.0, 1.0), (0.03, 3.3, 0.09), "Trim", 0.01),
                block((s * 1.2, 3.02, 1.65), (0.16, 0.08, 2.5), "Iron", 0.02), block((s * 0.85, 3.07, 0.62), (0.22, 0.05, 0.12), "RedPaint", 0.02)]
        out += [block((s * 0.93, y, 0.75), (0.42, 0.06, 0.5), "Wood", 0.01) for y in (-0.55, 1.0, 2.55)]
        out += [block((s * 0.93, y, 0.68), (0.36, 0.55, 0.34), m, 0.03) for y, m in ((0.2, "Cream"), (1.75, "Teal"))]
        out += [block((s * 1.02, -2.32, 1.5), (0.04, 0.55, 0.5), "WindowDark", 0.01), ball((s * 0.72, -3.42, 0.86), (0.17, 0.07, 0.17), M("LampGlow"), detail=16), block((s * 1.16, -2.75, 1.45), (0.16, 0.06, 0.34), "Iron", 0.02)]
        for y in (-2.55, 1.75):
            out += [tube([(s * 0.86, y, 0.4), (s * 1.12, y, 0.4)], [0.38, 0.38], M("Rubber"), 24), ball((s * 1.14, y, 0.4), (0.03, 0.18, 0.18), M("Trim"), detail=14)]
    out += [block((0, -2.72, 0.85), (2.08, 1.45, 0.95), "RedPaint", 0.18), block((0, -2.42, 1.55), (2.0, 0.95, 0.75), "RedPaint", 0.16), block((0, -2.915, 1.55), (1.74, 0.04, 0.52), "WindowDark", 0.02),
            block((0, -3.46, 0.5), (2.1, 0.14, 0.24), "Trim", 0.05), block((0, -3.44, 0.92), (0.9, 0.05, 0.24), "Iron", 0.02), block((0, 3.02, 2.82), (2.5, 0.1, 0.2), "Iron", 0.03)]
    # ramp down to the ground behind the truck
    out.append(block((0, 3.88, 0.225), (1.3, 1.86, 0.06), "Iron", 0.01, (-15.6, 0, 0)))
    # desk, computer, keyboard, mug and a cork board
    out += [block((0, -1.62, 1.22), (1.5, 0.54, 0.06), "Trim", 0.015), block((-0.68, -1.62, 0.85), (0.06, 0.5, 0.7), "Wood", 0.01), block((0.68, -1.62, 0.85), (0.06, 0.5, 0.7), "Wood", 0.01),
            block((0, -1.74, 1.56), (0.78, 0.07, 0.5), "Iron", 0.03), block((0, -1.74, 1.29), (0.08, 0.06, 0.14), "Iron", 0), block((0, -1.7, 1.26), (0.3, 0.18, 0.025), "Iron", 0.01),
            block((0, -1.47, 1.262), (0.46, 0.15, 0.02), "Iron", 0.008), block((0.34, -1.48, 1.262), (0.06, 0.1, 0.025), "Iron", 0.01), drum((-0.5, -1.5, 1.25), 0.045, 0.1, "RedPaint"),
            block((0.62, -1.7, 1.45), (0.2, 0.34, 0.4), "Iron", 0.02), block((0, -1.87, 2.25), (1.7, 0.03, 0.6), "Mustard", 0.01)]
    out += [block((x, -1.845, z), (0.24, 0.01, 0.18), m, 0, (0, t, 0)) for x, z, m, t in ((-0.55, 2.32, "White", 6), (-0.2, 2.2, "Mint", -5), (0.2, 2.33, "White", 3), (0.56, 2.2, "Pink", -8))]
    out += [ball((0, 0.5, 2.78), (0.16, 0.5, 0.04), M("LampGlow"), detail=14)]
    return out


def padlock():
    return [block((0, 0, 0.32), (0.62, 0.22, 0.52), "Gold", 0.09), ring((0, 0, 0.6), 0.2, 0.05, M("Stone"), (90, 0, 0), (1, 1, 1)), ball((0, -0.12, 0.36), (0.07, 0.03, 0.07), M("Iron"), detail=12), block((0, -0.12, 0.25), (0.05, 0.05, 0.16), "Iron", 0.01)]


PIECES = dict(cottage=cottage, townhouse=townhouse, manor=manor, lighthouse=lighthouse, mansion=mansion, lamp_post=lamp_post, tree=tree, pine=pine, hedge=hedge,
              mailbox=mailbox, fountain=fountain, truck=truck, padlock=padlock)
folder, only = os.path.dirname(OUT), os.path.splitext(os.path.basename(OUT))[0]
names = list(PIECES) if only == "all" else only.split("+")
for name in names:
    reset()
    pivot(join(PIECES[name](), name.title().replace("_", "")), (0, 0, 0))
    export(os.path.join(folder, name + ".glb"))
    if name in ("cottage", "townhouse", "manor", "lighthouse", "mansion", "truck"):
        preview(PICTURE.replace(".png", "_" + name + ".png"), (0, 0, 3.6 if name != "truck" else 1.3), {"truck": 13, "cottage": 24, "townhouse": 24}.get(name, 32), 24 if name != "truck" else 155, 2.5)
