"""More shape helpers, for the stolen items. Builds on ../clay.py.

Units are meters. X is right, -Y is the front, Z is up. Every item stands on z = 0.
The first word of a material's name picks its finish in the game, see
shared/items/item_models.gd: Plush, Glaze, Plastic, Metal, Wood, Clay, Matte, Weathered, Gloss, Glass, Glow.
"""
import math
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
import bmesh
import clay
from clay import *
from mathutils.bvhtree import BVHTree
from mathutils import Vector

GOLD = (1.0, 0.74, 0.25)
INK = (0.05, 0.05, 0.07)
WHITE = (0.96, 0.95, 0.9)
CHROME = (0.8, 0.85, 0.92)
# Items are seen from very close, so round things get this many times the sides asked for.
FINE = 1.5


def ball(at, size, mat=None, rotation=(0, 0, 0), detail=22):
    if max(size if hasattr(size, "__len__") else (size,)) < 0.0028:  # Seeds and warts: too small to see corners on.
        return clay.ball(at, size, mat, rotation, 6)
    return clay.ball(at, size, mat, rotation, 2 * round(max(detail, 8) * FINE / 2))


import colorsys


def bright(color):
    """Cleaner and more cheerful than real life. Near black and near white stay as they are."""
    h, s, v = colorsys.rgb_to_hsv(*color)
    if v < 0.13 or color in (GOLD, WHITE, CHROME):
        return color
    return colorsys.hsv_to_rgb(h, min(1.0, s * 1.22), min(1.0, v ** 0.68))


def plush(name, color): return material("Plush " + name, bright(color), 1.0)
def glaze(name, color): return material("Glaze " + name, bright(color), 0.2)
def plastic(name, color): return material("Plastic " + name, bright(color), 0.32)
def metal(name="Gold", color=GOLD): return material("Metal " + name, bright(color), 0.25, 0.6)
def wood(name, color): return material("Wood " + name, bright(color), 0.45)
def rough(name, color): return material("Clay " + name, bright(color), 0.9)
def weathered(name, color): return material("Weathered " + name, bright(color), 0.85)
def gloss(name, color): return material("Gloss " + name, bright(color), 0.15)
def matte(name, color): return material("Matte " + name, bright(color), 0.85)
def glow(name, color, strength): return material("Glow " + name, bright(color), 0.9, emission=strength)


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
    sides = round(sides * FINE)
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
    sides = round(sides * FINE)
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


def _loops(obj, size, edge):
    """Cuts big flat sides into a grid, so shade and wear can be stored near the edges."""
    bm = bmesh.new()
    bm.from_mesh(obj.data)
    for axis in range(3):
        half = size[axis] / 2 - edge - 0.004
        if half < 0.003:
            continue
        count = max(1, round(half * 2 / 0.025))
        for i in range(count + 1):
            at, normal = Vector((0, 0, 0)), Vector((0, 0, 0))
            at[axis], normal[axis] = -half + 2 * half * i / count, 1
            bmesh.ops.bisect_plane(bm, geom=bm.verts[:] + bm.edges[:] + bm.faces[:], plane_co=at, plane_no=normal, dist=1e-5)
    bm.to_mesh(obj.data)
    bm.free()


def slab(at, size, radius, mat, rotation=(0, 0, 0), rounds=2):
    """A box with soft edges."""
    bpy.ops.mesh.primitive_cube_add(size=1, location=at)
    obj = bpy.context.object
    obj.scale = size
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    bevel = obj.modifiers.new("bevel", "BEVEL")
    bevel_width = min(radius * (1.7 if min(size) > 0.005 else 1.0), min(size) * 0.49)
    bevel.width = bevel_width
    bevel.segments = rounds
    bpy.ops.object.shade_smooth()
    for modifier in list(obj.modifiers):
        bpy.ops.object.modifier_apply(modifier=modifier.name)
    if min(size) > 0.02:
        _loops(obj, size, bevel_width)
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
    bpy.ops.mesh.primitive_torus_add(location=at, major_radius=radius, minor_radius=thickness, major_segments=round(around * FINE), minor_segments=round(sides * FINE))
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
    triangles *= 2.2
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
    ball(at, (size, size * 0.55, size), gloss("White", WHITE), face, 14)
    ball(at + out * size * 0.42, (size * 0.56, size * 0.25, size * 0.62), gloss("Ink", INK), face, 10)
    ball(at + out * size * 0.62 + right * size * 0.2 + Vector((0, 0, size * 0.25)), size * 0.17, glow("Shine", (1, 1, 1), 0.4), detail=6)


def bead_eye(at, size):
    at = Vector(at)
    ball(at, (size, size * 0.6, size * 1.15), gloss("Ink", INK), detail=10)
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


def outward(obj):
    """Makes every face point out of the shape."""
    select(obj)
    bpy.ops.object.mode_set(mode="EDIT")
    bpy.ops.mesh.select_all(action="SELECT")
    bpy.ops.mesh.normals_make_consistent(inside=False)
    bpy.ops.object.mode_set(mode="OBJECT")
    return obj


def turned(obj, at=(0, 0, 0), rotation=(0, 0, 0)):
    """Turns a shape around the origin and then moves it."""
    pivot(obj, (0, 0, 0))
    obj.rotation_euler = [math.radians(a) for a in rotation]
    obj.location = at
    bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
    return obj


def loft(stations, mat, sides=28, steps=5, power=2.0, crisp=50):
    """A body along the Y axis. Each station is (y, z, half width, half height); a higher power is boxier."""
    line = curve_through(stations, steps) if steps > 1 else [Vector(p) for p in stations]
    points, faces = [], []
    for i, (y, z, w, h) in enumerate(line):
        a, b = line[max(i - 1, 0)], line[min(i + 1, len(line) - 1)]
        ahead = Vector((0, b[0] - a[0], b[1] - a[1])).normalized()
        up = Vector((0, ahead.z, -ahead.y))
        for s in range(sides):
            t = math.tau * s / sides
            c, n = math.cos(t), math.sin(t)
            c, n = math.copysign(abs(c) ** (2 / power), c), math.copysign(abs(n) ** (2 / power), n)
            points.append(tuple(Vector((c * max(w, 0.0004), y, z)) + up * n * max(h, 0.0004)))
    for i in range(len(line) - 1):
        faces += [[i * sides + s, i * sides + (s + 1) % sides, (i + 1) * sides + (s + 1) % sides, (i + 1) * sides + s] for s in range(sides)]
    faces += [list(range(sides)), [(len(line) - 1) * sides + s for s in range(sides)]]
    return outward(_mesh(points, faces, mat, crisp=crisp))


def board(at, shape, thick, mat, bevel=0.002, rotation=(0, 0, 0), rounds=2):
    """A sawn board: a flat (x, z) outline with a small bevel round it."""
    obj = outward(cutout((0, 0, 0), shape, thick, mat))
    edge = obj.modifiers.new("bevel", "BEVEL")
    edge.width = bevel * 1.5
    edge.segments = rounds
    edge.limit_method = "ANGLE"
    edge.angle_limit = math.radians(30)
    select(obj)
    bpy.ops.object.modifier_apply(modifier="bevel")
    turned(obj, at, rotation)
    return _crisp(obj, 35)


def arc(cx, cz, rx, rz, start, end, count):
    return [(cx + math.cos(math.radians(start + (end - start) * i / count)) * rx, cz + math.sin(math.radians(start + (end - start) * i / count)) * rz) for i in range(count + 1)]


def tufts(obj, count, length, mat, down=0.5, width=0.0011, test=None, seed=3):
    """Short hairs all over a surface, so its outline looks furry."""
    import random
    random.seed(seed)
    select(obj)
    bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
    mesh = obj.data
    polygons = [p for p in mesh.polygons if test is None or test(*(obj.matrix_world @ p.center))]
    picks = random.choices(polygons, [p.area for p in polygons], k=count)
    points, faces = [], []
    for p in picks:
        mix = [random.random() for _ in p.vertices]
        root = sum((mesh.vertices[v].co * m for v, m in zip(p.vertices, mix)), Vector()) / sum(mix)
        out = (p.normal + Vector((random.uniform(-0.5, 0.5), random.uniform(-0.5, 0.5), random.uniform(-0.5, 0.5) - down))).normalized()
        side = out.cross(p.normal + Vector((0.01, 0.02, 0))).normalized() * width
        tall = length * random.uniform(0.6, 1.2)
        n = len(points)
        points += [tuple(root - side - p.normal * 0.001), tuple(root + side - p.normal * 0.001), tuple(root + out * tall + p.normal * tall * 0.3)]
        faces.append([n, n + 1, n + 2])
    hair = _mesh(points, faces, mat, crisp=180)
    # Hairs are lit like the skin they grow from.
    normals = [n for p in picks for n in [tuple(p.normal)] * 3]
    hair.data.normals_split_custom_set(normals)
    return hair


def plate(at, size, lines, metal_mat, ink, rotation=(0, 0, 0)):
    """An engraved plate held by two screws. lines: (words, height, offset from the middle)."""
    parts = [slab((0, 0, 0), (size[0], 0.0035, size[1]), 0.0012, metal_mat, rounds=2)]
    parts += [letters((0, -0.002, z), words, height, ink) for words, height, z in lines]
    for s in (-1, 1):
        parts.append(lathe([(0.0021, 0), (0.0019, 0.0009), (0, 0.0012)], metal_mat, (s * (size[0] / 2 - 0.0045), -0.0016, 0), 8, 1, (90, 0, 0)))
        parts.append(slab((s * (size[0] / 2 - 0.0045), -0.0029, 0), (0.0032, 0.0004, 0.0006), 0.0001, ink, (0, 40 * s, 0), 1))
    return turned(join(parts), at, rotation)


def tag(at, words, mat, ink, size=(0.05, 0.026), rotation=(0, 0, 0), height=0.011):
    """A little sign or label with words on it, facing the front."""
    card = slab((0, 0, 0), (size[0], 0.003, size[1]), 0.0013, mat, rounds=1)
    text = letters((0, -0.0018, 0), words, height, ink)
    both = join([card, text])
    pivot(both, (0, 0, 0))
    both.rotation_euler = [math.radians(a) for a in rotation]
    both.location = at
    bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
    return both


def _shade(obj):
    """Stores shade in creases (red) and sharp edges (green) in the vertex colors."""
    mesh = obj.data
    clear = {i for i, m in enumerate(mesh.materials) if m.name.startswith("Glass") or m.name.split()[1] in ("Shade", "Bulb", "Face", "Windows", "Hair")}
    points = [v.co.copy() for v in mesh.vertices]
    solid = [list(p.vertices) for p in mesh.polygons if p.material_index not in clear]
    low = [(-1, -1, -0.001), (1, -1, -0.001), (1, 1, -0.001), (-1, 1, -0.001)]
    n = len(points)
    tree = BVHTree.FromPolygons(points + [Vector(p) for p in low], solid + [[n, n + 1, n + 2, n + 3]])
    REACH, RAYS = 0.09, 40
    rays = []
    for i in range(RAYS):
        z = 1 - (i + 0.5) / RAYS
        r = math.sqrt(1 - z * z)
        rays.append(Vector((math.cos(i * 2.39996) * r, math.sin(i * 2.39996) * r, z)))
    normals = [v.normal.copy() for v in mesh.vertices]
    bend = [[0.0, 0.0, 0] for _ in points]
    for edge in mesh.edges:
        a, b = edge.vertices
        way = points[b] - points[a]
        long = way.length or 1e-9
        for v, sign in ((a, 1), (b, -1)):
            bend[v][0] -= normals[v].dot(way) * sign / long
            bend[v][1] += long
            bend[v][2] += 1
    values = []
    for i, at in enumerate(points):
        out = normals[i]
        if out.length < 0.5:
            values.append((1.0, 0.0))
            continue
        side = out.orthogonal().normalized()
        other = out.cross(side)
        light = total = 0.0
        for ray in rays:
            weight = 0.35 + ray.z
            total += weight
            hit = tree.ray_cast(at + out * 0.0012, side * ray.x + other * ray.y + out * ray.z, REACH)
            light += weight * (1.0 if hit[0] is None else min(hit[3] / REACH, 1.0) ** 0.7 * 0.8)
        curve, long, count = bend[i]
        sharp = max(0.0, curve / count) / (long / count) if count else 0.0
        values.append((min(1.0, 0.16 + 1.0 * light / total), min(1.0, max(0.0, sharp * 0.0085 - 0.35))))
    colors = mesh.color_attributes.new("Shade", "FLOAT_COLOR", "POINT")
    for i, (open_air, sharp) in enumerate(values):
        colors.data[i].color = (open_air, sharp, 0, 1)
    mesh.color_attributes.active_color = colors


def dye(obj, mat, inside):
    """Paints where inside(x, y, z) is above 0, with a clean edge: the faces are cut along the line."""
    import bmesh
    if mat.name not in [m.name for m in obj.data.materials]:
        obj.data.materials.append(mat)
    number = [m.name for m in obj.data.materials].index(mat.name)
    bm = bmesh.new()
    bm.from_mesh(obj.data)
    world = obj.matrix_world
    value = {v: inside(*(world @ v.co)) for v in bm.verts}
    new = set()
    for e in [e for e in bm.edges if value[e.verts[0]] * value[e.verts[1]] < 0]:
        a, b = e.verts
        if value[a] * value[b] >= 0:  # A corner that was moved onto the line just now.
            continue
        t = value[a] / (value[a] - value[b])
        if t < 0.12 or t > 0.88:  # Close to a corner: that corner moves onto the line instead.
            corner = a if t < 0.12 else b
            value[corner] = 0.0
            new.add(corner)
            continue
        v = bmesh.utils.edge_split(e, a, t)[1]
        value[v] = 0.0
        new.add(v)
    for f in list(bm.faces):
        ends = [v for v in f.verts if value[v] == 0.0 and v in new]
        if len(ends) == 2 and not any(e.other_vert(ends[0]) == ends[1] for e in ends[0].link_edges):
            bmesh.utils.face_split(f, ends[0], ends[1])
    for f in bm.faces:
        if sum(value[v] for v in f.verts) > 0:
            f.material_index = number
    bm.to_mesh(obj.data)
    bm.free()


def ease(low, high, value):
    """0 below low, 1 above high, smooth in between."""
    t = max(0.0, min(1.0, (value - low) / (high - low)))
    return t * t * (3 - 2 * t)


def grow(p, middle, amount):
    """Moves a point away from the middle: how heads and other fun parts get bigger."""
    middle = Vector(middle)
    return middle + (p - middle) * (1 + amount)


def _bend(obj, bend):
    """Exaggerates the finished model, then squeezes it back into the box it had."""
    def box():
        return [max(abs(v.co[i]) for v in obj.data.vertices) for i in range(3)]
    before = box()
    for v in obj.data.vertices:
        v.co = bend(v.co.copy())
    after = box()
    for v in obj.data.vertices:
        v.co = [v.co[i] * min(1.0, before[i] / after[i]) for i in range(3)]
    obj.data.update()


def finish(bend=None):
    """Joins every shape, bends the result if asked, exports it and takes a picture. Always call this last."""
    out, picture = sys.argv[sys.argv.index("--") + 1:][:2]
    obj = join([o for o in bpy.data.objects if o.type == "MESH"], "Item")
    pivot(obj, (0, 0, 0))
    bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
    if bend:
        _bend(obj, bend)
    corners = [obj.matrix_world @ v.co for v in obj.data.vertices]
    print("SAVED from", [round(min(c[i] for c in corners), 3) for i in range(3)], "to", [round(max(c[i] for c in corners), 3) for i in range(3)],
          "materials", len(obj.data.materials))
    _shade(obj)
    bpy.ops.export_scene.gltf(filepath=out, export_format="GLB", export_yup=True, export_apply=True, export_vertex_color="ACTIVE", export_all_vertex_colors=False)
    print("SAVED", out)
    if picture != "none":
        preview(picture, (0, 0, 0.21), 1.05, 24, 0.25)
