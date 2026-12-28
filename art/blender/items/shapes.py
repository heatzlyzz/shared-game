"""More shape helpers, for the stolen items. Builds on ../clay.py.

Units are meters. X is right, -Y is the front, Z is up. Every item stands on z = 0.
The first word of a material's name picks its finish in the game, see
shared/items/item_models.gd: Plush, Glaze, Plastic, Metal, Wood, Clay, Matte, Glass, Glow.
"""
import math
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from clay import *
from mathutils import Vector

GOLD = (1.0, 0.72, 0.2)
INK = (0.05, 0.05, 0.07)
WHITE = (0.96, 0.96, 0.95)
CHROME = (0.82, 0.85, 0.9)


def plush(name, color): return material("Plush " + name, color, 1.0)
def glaze(name, color): return material("Glaze " + name, color, 0.2)
def plastic(name, color): return material("Plastic " + name, color, 0.32)
def metal(name="Gold", color=GOLD): return material("Metal " + name, color, 0.25, 0.6)
def wood(name, color): return material("Wood " + name, color, 0.45)
def rough(name, color): return material("Clay " + name, color, 0.9)
def matte(name, color): return material("Matte " + name, color, 0.85)
def glow(name, color, strength): return material("Glow " + name, color, 0.9, emission=strength)


def glass(name, color, alpha):
    mat = material("Glass " + name, color, 0.05)
    shader = next(n for n in mat.node_tree.nodes if n.type == "BSDF_PRINCIPLED")
    shader.inputs["Alpha"].default_value = alpha
    return mat


def _crisp(obj, angle):
    """Smooth shading, except across edges sharper than this angle."""
    select(obj)
    bpy.ops.object.shade_smooth_by_angle(angle=math.radians(angle))
    return obj


def _mesh(points, faces, mat, uvs=None, at=(0, 0, 0), rotation=(0, 0, 0), stretch=(1, 1, 1), crisp=42):
    mesh = bpy.data.meshes.new("shape")
    mesh.from_pydata(points, [], faces)
    if uvs:
        layer = mesh.uv_layers.new(name="UVMap")
        for i, uv in enumerate(uvs):
            layer.data[i].uv = uv
    mesh.validate()
    obj = bpy.data.objects.new("shape", mesh)
    bpy.context.collection.objects.link(obj)
    select(obj)
    obj.location = at
    obj.scale = stretch
    obj.rotation_euler = [math.radians(a) for a in rotation]
    bpy.ops.object.transform_apply(location=False, rotation=True, scale=True)
    obj.data.materials.append(mat)
    return _crisp(obj, crisp)


def curve_through(points, steps):
    """A smooth curve through points of any size."""
    points = [Vector(p) for p in points]
    result = []
    last = len(points) - 1
    for i in range(last):
        a, b, c, d = points[max(i - 1, 0)], points[i], points[i + 1], points[min(i + 2, last)]
        for s in range(steps):
            t = s / steps
            result.append(((b * 2) + (c - a) * t + (a * 2 - b * 5 + c * 4 - d) * t * t + (b * 3 - a - c * 3 + d) * t ** 3) / 2)
    return result + [points[last]]


def lathe(outline, mat, at=(0, 0, 0), sides=32, steps=4, rotation=(0, 0, 0), stretch=(1, 1, 1), ridges=0, depth=0.0, start=0.0, crisp=42):
    """Spins (radius, height) points around Z. steps=1 keeps corners, more rounds them off.

    List the outside from bottom to top. A list that runs the other way faces inward.
    start turns the seam, in degrees. Edges sharper than crisp degrees stay hard.
    """
    line = [(max(p[0], 0.0), p[1]) for p in (curve_through(outline, steps) if steps > 1 else outline)]
    lengths = [0.0]
    for a, b in zip(line, line[1:]):
        lengths.append(lengths[-1] + math.dist(a, b))
    points, faces, uvs, rows = [], [], [], []
    for radius, height in line:
        if radius < 1e-5:
            rows.append([len(points)] * (sides + 1))
            points.append((0, 0, height))
            continue
        first = len(points)
        for s in range(sides):
            angle = math.tau * s / sides + math.radians(start)
            r = radius * (1 + depth * math.cos(angle * ridges))
            points.append((math.sin(angle) * r, -math.cos(angle) * r, height))
        rows.append([first + s % sides for s in range(sides + 1)])
    for i in range(len(rows) - 1):
        for s in range(sides):
            corners = [(rows[i][s], s, i), (rows[i][s + 1], s + 1, i), (rows[i + 1][s + 1], s + 1, i + 1), (rows[i + 1][s], s, i + 1)]
            seen, kept = set(), []
            for corner in corners:
                if corner[0] not in seen:
                    seen.add(corner[0])
                    kept.append(corner)
            if len(kept) > 2:
                faces.append([c[0] for c in kept])
                uvs += [(c[1] / sides, lengths[c[2]] / lengths[-1]) for c in kept]
    return _mesh(points, faces, mat, uvs, at, rotation, stretch, crisp)


def rope(path, radii, mat, sides=12, steps=5, ridges=0, depth=0.0):
    """A tube with rounded ends. Give one radius per point."""
    if len(path) == 2:
        steps = 1
    line = curve_through([(*p, r) for p, r in zip(path, radii)], steps) if steps > 1 else [Vector((*p, r)) for p, r in zip(path, radii)]
    spots = [Vector(p[:3]) for p in line]
    widths = [max(p[3], 0.0003) for p in line]
    rings = []
    side = None
    for i, spot in enumerate(spots):
        ahead = (spots[min(i + 1, len(spots) - 1)] - spots[max(i - 1, 0)]).normalized()
        if side is None:
            side = ahead.orthogonal()
        side = (side - ahead * side.dot(ahead)).normalized()
        up = ahead.cross(side)
        caps = [(0, 1)]
        if i == 0:
            caps = [(-math.cos(a), math.sin(a)) for a in (0.35, 0.95)] + caps
        elif i == len(spots) - 1:
            caps = caps + [(math.cos(a), math.sin(a)) for a in (0.95, 0.35)]
        for along, wide in caps:
            rings.append([spot + ahead * along * widths[i] + (side * math.cos(math.tau * s / sides) + up * math.sin(math.tau * s / sides))
                          * widths[i] * wide * (1 + depth * math.cos(math.tau * s / sides * ridges)) for s in range(sides)])
    points = [tuple(p) for r in rings for p in r]
    faces = [[i * sides + s, i * sides + (s + 1) % sides, (i + 1) * sides + (s + 1) % sides, (i + 1) * sides + s]
             for i in range(len(rings) - 1) for s in range(sides)]
    faces += [list(range(sides)), [(len(rings) - 1) * sides + s for s in range(sides)]]
    return _mesh(points, faces, mat)


def slab(at, size, radius, mat, rotation=(0, 0, 0), rounds=2):
    """A box with soft edges."""
    bpy.ops.mesh.primitive_cube_add(size=1, location=at)
    obj = bpy.context.object
    obj.scale = size
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    bevel = obj.modifiers.new("bevel", "BEVEL")
    bevel.width = min(radius, min(size) * 0.49)
    bevel.segments = rounds
    bpy.ops.object.shade_smooth()
    for modifier in list(obj.modifiers):
        bpy.ops.object.modifier_apply(modifier=modifier.name)
    obj.rotation_euler = [math.radians(a) for a in rotation]
    bpy.ops.object.transform_apply(location=False, rotation=True, scale=True)
    obj.data.materials.append(mat)
    return _crisp(obj, 50 if rounds > 1 else 30)


def cutout(at, shape, thick, mat, rotation=(0, 0, 0)):
    """A flat (x, z) shape facing the front."""
    n = len(shape)
    points = [(x, -thick / 2, z) for x, z in shape] + [(x, thick / 2, z) for x, z in shape]
    faces = [list(range(n)), list(range(2 * n - 1, n - 1, -1))] + [[(i + 1) % n, i, n + i, n + (i + 1) % n] for i in range(n)]
    return _mesh(points, faces, mat, at=at, rotation=rotation, crisp=25)


def ring(at, radius, thickness, mat, rotation=(0, 0, 0), stretch=(1, 1, 1), around=28, sides=6):
    """A lighter ring than the one in clay.py."""
    bpy.ops.mesh.primitive_torus_add(location=at, major_radius=radius, minor_radius=thickness, major_segments=around, minor_segments=sides)
    obj = bpy.context.object
    obj.scale = stretch
    obj.rotation_euler = [math.radians(a) for a in rotation]
    bpy.ops.object.transform_apply(location=False, rotation=True, scale=True)
    obj.data.materials.append(mat)
    bpy.ops.object.shade_smooth()
    return obj


def star(points, outer, inner):
    return [((outer if i % 2 == 0 else inner) * math.cos(math.pi / 2 + math.pi * i / points),
             (outer if i % 2 == 0 else inner) * math.sin(math.pi / 2 + math.pi * i / points)) for i in range(points * 2)]


def letters(at, words, height, mat, rotation=(0, 0, 0)):
    """Raised, slightly bold lettering that faces the front."""
    bpy.ops.object.text_add(location=at)
    obj = bpy.context.object
    obj.data.body = words
    obj.data.size = height * 1.45
    obj.data.align_x = "CENTER"
    obj.data.align_y = "CENTER"
    obj.data.extrude = 0.0008
    obj.data.offset = height * 0.025
    obj.data.resolution_u = 2 if height > 0.02 else 1
    bpy.ops.object.convert(target="MESH")
    obj = bpy.context.object
    obj.rotation_euler = [math.radians(a) for a in (90 + rotation[0], rotation[1], rotation[2])]
    bpy.ops.object.transform_apply(location=False, rotation=True, scale=True)
    obj.data.materials.clear()
    obj.data.materials.append(mat)
    return _crisp(obj, 40)


def fuse(objects, mat, triangles, voxel=0.004, smooth=8):
    """Melts shapes into one soft surface with about this many triangles."""
    obj = melt(objects, mat, voxel, smooth, 1.0)
    now = sum(len(p.vertices) - 2 for p in obj.data.polygons)
    if now > triangles:
        reduce = obj.modifiers.new("reduce", "DECIMATE")
        reduce.ratio = triangles / now
        select(obj)
        bpy.ops.object.modifier_apply(modifier="reduce")
    bpy.ops.object.shade_smooth()
    return obj


def googly(at, size, turn=0.0, lift=0.0):
    """A wide white eye. turn swings it around Z, in degrees."""
    a, b = math.radians(turn), math.radians(lift)
    out = Vector((math.sin(a) * math.cos(b), -math.cos(a) * math.cos(b), math.sin(b)))
    right = Vector((math.cos(a), math.sin(a), 0))
    at = Vector(at)
    face = (-lift, 0, turn)
    ball(at, (size, size * 0.55, size), plastic("White", WHITE), face, 14)
    ball(at + out * size * 0.42, (size * 0.56, size * 0.25, size * 0.62), plastic("Ink", INK), face, 10)
    ball(at + out * size * 0.62 + right * size * 0.2 + Vector((0, 0, size * 0.25)), size * 0.17, glow("Shine", (1, 1, 1), 0.4), detail=6)


def bead_eye(at, size):
    at = Vector(at)
    ball(at, (size, size * 0.6, size * 1.15), plastic("Ink", INK), detail=10)
    ball(at + Vector((size * 0.35, -size * 0.45, size * 0.45)), size * 0.3, glow("Shine", (1, 1, 1), 0.4), detail=6)


def daisy(at, radius, mat, rotation=(0, 0, 0), petals=9):
    parts = []
    for i in range(petals):
        a = math.tau * i / petals
        parts.append(ball((math.cos(a) * radius * 0.62, 0, math.sin(a) * radius * 0.62), (radius * 0.42, radius * 0.1, radius * 0.2),
                          mat, (0, -math.degrees(a), 0), 6))
    parts.append(ball((0, -radius * 0.08, 0), (radius * 0.32, radius * 0.2, radius * 0.32), matte("Pollen", (1, 0.7, 0.1)), detail=8))
    flower = join(parts)
    pivot(flower, (0, 0, 0))
    flower.rotation_euler = [math.radians(a) for a in rotation]
    flower.location = at
    bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
    return flower


def finish():
    """Joins every shape in the scene, exports it and takes a picture. Always call this last."""
    out, picture = sys.argv[sys.argv.index("--") + 1:][:2]
    obj = join([o for o in bpy.data.objects if o.type == "MESH"], "Item")
    pivot(obj, (0, 0, 0))
    bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
    corners = [obj.matrix_world @ v.co for v in obj.data.vertices]
    print("SAVED from", [round(min(c[i] for c in corners), 3) for i in range(3)], "to", [round(max(c[i] for c in corners), 3) for i in range(3)],
          "materials", len(obj.data.materials))
    export(out)
    preview(picture, (0, 0, 0.21), 1.05, 24, 0.25)
