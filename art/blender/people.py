"""Extra tools for the characters: knit and cloth textures, patches, stitches, hair, eyes and joints."""
import bmesh
import bpy
import mathutils.noise
import openvdb
import math
import random

import numpy as np
from mathutils import Euler, Vector
from mathutils.bvhtree import BVHTree

from clay import ball, join, material, pivot, select


def cloth(mat, kind, strength):
    """Gives a material a repeating normal map: "knit" (4x4 stitches) or "weave" (8x8 threads)."""
    image = bpy.data.images.get(kind)
    if not image:
        size = 256
        v, u = np.mgrid[0:size, 0:size] / size
        if kind == "knit":
            side = np.abs((u * 4) % 1 * 2 - 1)
            along = (v * 4 + side * 0.55) % 1
            height = np.sqrt(np.sin(np.pi * along)) * np.sin(np.pi * np.clip(side * 0.92 + 0.04, 0, 1)) ** 0.5 * 9
        else:
            over = (np.floor(u * 8) + np.floor(v * 8)) % 2
            a, b = np.sin(np.pi * ((u * 8) % 1)), np.sin(np.pi * ((v * 8) % 1))
            height = np.where(over > 0, a ** 0.5 * (0.6 + 0.4 * b), b ** 0.5 * (0.6 + 0.4 * a)) * 5
        dx = (np.roll(height, -1, 1) - np.roll(height, 1, 1)) / 2
        dy = (np.roll(height, -1, 0) - np.roll(height, 1, 0)) / 2
        normal = np.dstack([-dx, -dy, np.ones_like(dx)])
        normal /= np.linalg.norm(normal, axis=2, keepdims=True)
        pixels = np.dstack([normal * 0.5 + 0.5, np.ones_like(dx)]).astype(np.float32)
        image = bpy.data.images.new(kind, size, size)
        image.colorspace_settings.name = "Non-Color"
        image.pixels.foreach_set(pixels.ravel())
        image.pack()
    nodes, links = mat.node_tree.nodes, mat.node_tree.links
    texture, bump = nodes.new("ShaderNodeTexImage"), nodes.new("ShaderNodeNormalMap")
    texture.image = image
    bump.inputs["Strength"].default_value = strength
    links.new(texture.outputs["Color"], bump.inputs["Color"])
    links.new(bump.outputs["Normal"], next(n for n in nodes if n.type == "BSDF_PRINCIPLED").inputs["Normal"])
    return mat


def _uv_layer(obj):
    layers = obj.data.uv_layers
    return layers.get("UVMap") or layers.new(name="UVMap")


def wrap(obj, start, end, around, size=0.017):
    """Wraps rows of stitches around the line from start to end. "around" is the number of stitches in a row."""
    layer = _uv_layer(obj).data
    start = Vector(start)
    axis = (Vector(end) - start).normalized()
    side = axis.cross(Vector((0, -1, 0.01))).normalized()
    front = side.cross(axis)
    turns = round(around / 4)
    for face in obj.data.polygons:
        first = None
        for i in face.loop_indices:
            at = obj.matrix_world @ obj.data.vertices[obj.data.loops[i].vertex_index].co - start
            turn = math.atan2(at.dot(side), -at.dot(front)) / math.tau
            first = turn if first is None else first
            turn -= round(turn - first)
            layer[i].uv = (turn * turns, at.dot(axis) / size / 4)
    return obj


def boxwrap(obj, size=0.03):
    """Lays cloth over an object from its six sides."""
    layer = _uv_layer(obj).data
    for face in obj.data.polygons:
        axis = max(range(3), key=lambda i: abs(face.normal[i]))
        a, b = [(1, 2), (0, 2), (0, 1)][axis]
        for i in face.loop_indices:
            at = obj.data.vertices[obj.data.loops[i].vertex_index].co
            layer[i].uv = (at[a] / size, at[b] / size)
    return obj


def shape(verts, faces, mat, smooth=True):
    mesh = bpy.data.meshes.new("shape")
    mesh.from_pydata(verts, [], faces)
    mesh.materials.append(mat)
    obj = bpy.data.objects.new("shape", mesh)
    bpy.context.collection.objects.link(obj)
    _uv_layer(obj)
    select(obj)
    bpy.ops.object.mode_set(mode="EDIT")
    bpy.ops.mesh.select_all(action="SELECT")
    bpy.ops.mesh.normals_make_consistent(inside=False)
    bpy.ops.object.mode_set(mode="OBJECT")
    if smooth:
        bpy.ops.object.shade_smooth()
    return obj


def curve(points, steps):
    """Smooth line through points."""
    points = [Vector(p) for p in points]
    if len(points) < 3:
        return [points[0].lerp(points[-1], i / steps) for i in range(steps + 1)]
    line = []
    for i in range(len(points) - 1):
        a, b, c, d = points[max(i - 1, 0)], points[i], points[i + 1], points[min(i + 2, len(points) - 1)]
        for j in range(steps):
            t = j / steps
            line.append(0.5 * (2 * b + (c - a) * t + (2 * a - 5 * b + 4 * c - d) * t * t + (3 * b - a - 3 * c + d) * t ** 3))
    return line + [points[-1]]


def _sweep(line, radii, sides, flat, verts, faces):
    """Adds a round-ended strand along a line to verts and faces."""
    first = len(verts)
    up = Vector((0.31, 0.2, 0.93))
    count = len(line)
    for i, at in enumerate(line):
        along = (line[min(i + 1, count - 1)] - line[max(i - 1, 0)]).normalized()
        a = along.cross(up)
        a = a.normalized() if a.length > 0.05 else along.orthogonal().normalized()
        b = a.cross(along)
        up = b
        t = i / (count - 1) * (len(radii) - 1)
        k = min(int(t), len(radii) - 2)
        r = radii[k] + (radii[k + 1] - radii[k]) * (t - k)
        for j in range(sides):
            turn = math.tau * j / sides
            verts.append(at + a * math.cos(turn) * r + b * math.sin(turn) * r * flat)
        if i:
            for j in range(sides):
                p, q = first + (i - 1) * sides, first + i * sides
                faces.append((p + j, p + (j + 1) % sides, q + (j + 1) % sides, q + j))
    for i, r in ((0, radii[0]), (count - 1, radii[-1])):
        other = line[1] if i == 0 else line[-2]
        verts.append(line[i] + (line[i] - other).normalized() * r * 0.7)
        tip, base = len(verts) - 1, first + i * sides
        for j in range(sides):
            faces.append((tip, base + j, base + (j + 1) % sides))


def strand(points, radii, mat, sides=8, steps=5, flat=1.0):
    """Cheap round strand: laces, hair, rope, wrinkles."""
    verts, faces = [], []
    _sweep(curve(points, steps), radii, sides, flat, verts, faces)
    return shape(verts, faces, mat)


def rope(points, radius, mat, twist=26.0, steps=10):
    """Two strands wound around each other."""
    line = curve(points, steps)
    verts, faces = [], []
    lengths = [0.0]
    for a, b in zip(line, line[1:]):
        lengths.append(lengths[-1] + (b - a).length)
    for start in (0, math.pi):
        wound = []
        for i, at in enumerate(line):
            along = (line[min(i + 1, len(line) - 1)] - line[max(i - 1, 0)]).normalized()
            a = along.cross(Vector((0.3, 0.2, 0.9))).normalized()
            turn = start + lengths[i] / radius / math.tau * twist / 9
            wound.append(at + (a * math.cos(turn) + a.cross(along) * math.sin(turn)) * radius * 0.5)
        _sweep(wound, [radius * 0.62] * 2, 6, 1.0, verts, faces)
    return shape(verts, faces, mat)


def webbing(on, center, ways, wide, thick, mat, lift=0.0):
    """A flat strap that lies on a surface: "ways" are the directions from the center it runs through."""
    verts, faces, last = [], [], None
    line = [on.out(center, way) for way in curve(ways, 7)]
    count = len(line)
    for i, at in enumerate(line):
        along = (line[min(i + 1, count - 1)] - line[max(i - 1, 0)]).normalized()
        _, out, _, _ = on.tree.find_nearest(at)
        out = (out if last is None else last.lerp(out, 0.4)).normalized()
        last = out
        side = along.cross(out).normalized()
        out = side.cross(along)
        # over every fold under it, not only the one in the middle
        up = max(0.0, max((on.out(center, at + side * wide * u - Vector(center)) - at).dot(out) for u in (-1, -0.5, 0.5, 1)))
        for u, h in ((-1, 0.15), (-0.85, 0.9), (0, 1.0), (0.85, 0.9), (1, 0.15), (0.9, -0.6), (-0.9, -0.6)):
            verts.append(at + side * wide * u + out * (lift + min(up, 0.012) + thick * h))
        if i:
            faces += [(i * 7 - 7 + j, i * 7 - 7 + (j + 1) % 7, i * 7 + (j + 1) % 7, i * 7 + j) for j in range(7)]
    return shape(verts, faces + [tuple(range(7)), tuple(range(count * 7 - 7, count * 7))], mat)


def stitches(points, mat, length=0.014, gap=0.012, thick=0.0028):
    """A dashed line of thread."""
    line = curve(points, 12)
    verts, faces = [], []
    walked, start = 0.0, None
    for a, b in zip(line, line[1:]):
        if start is None:
            start = a
        walked += (b - a).length
        if walked >= length:
            _sweep([start, (start + b) / 2, b], [thick * 0.7, thick, thick * 0.7], 5, 1.0, verts, faces)
            start, walked = None, -gap
        elif walked < 0:
            start = b
    return shape(verts, faces, mat)


def lathe(profile, mat, segments=48, at=(0, 0, 0), stretch=(1, 1, 1), ribs=0, depth=0.0, turn=(0, 0, 0)):
    """Spins (radius, height, rib strength) points around the up axis. Ribs make a knitted edge."""
    rotate = Euler([math.radians(a) for a in turn]).to_matrix()
    # small tilts turn around the middle, full turns around the start
    middle = Vector((0, 0, sum(p[1] for p in profile) / len(profile) * stretch[2])) if max(map(abs, turn)) < 30 else Vector()
    verts, faces = [], []
    for point in profile:
        for j in range(segments):
            angle = math.tau * j / segments
            r = point[0] + (depth * (abs(math.cos(ribs * angle / 2)) - 0.5) * (point[2] if len(point) > 2 else 1.0) if ribs else 0.0)
            verts.append(Vector(at) + middle + rotate @ (Vector((math.sin(angle) * r * stretch[0], -math.cos(angle) * r * stretch[1], point[1] * stretch[2])) - middle))
    for i in range(len(profile) - 1):
        for j in range(segments):
            a, b = i * segments, (i + 1) * segments
            faces.append((a + j, a + (j + 1) % segments, b + (j + 1) % segments, b + j))
    faces.append(tuple(range(segments)))
    faces.append(tuple(range((len(profile) - 1) * segments, len(profile) * segments)))
    return shape(verts, faces, mat)


def band(radius, low, high, inner):
    """Profile of a rolled band for lathe()."""
    middle, half = (low + high) / 2, (high - low) / 2
    points = [(inner, low + half * 0.3, 0.0)]
    for i in range(9):
        a = math.pi * (i / 8 - 0.5)
        points.append((inner + (radius - inner) * max(0.0, math.cos(a)) ** 0.45, middle + half * math.sin(a), max(0.0, math.cos(a)) ** 0.5))
    return points + [(inner, high - half * 0.3, 0.0)]


def fuse(objects, mat, voxel=0.01, smooth=8, triangles=4000):
    """Melts shapes into one smooth clay surface with a set number of triangles."""
    obj = join(objects)
    steps = [("REMESH", {"mode": "VOXEL", "voxel_size": voxel}), ("SMOOTH", {"iterations": smooth, "factor": 0.6}), ("TRIANGULATE", {})]
    for kind, settings in steps:
        modifier = obj.modifiers.new(kind, kind)
        for key, value in settings.items():
            setattr(modifier, key, value)
        bpy.ops.object.modifier_apply(modifier=kind)
    if len(obj.data.polygons) > triangles:
        obj.modifiers.new("less", "DECIMATE").ratio = triangles / len(obj.data.polygons)
        bpy.ops.object.modifier_apply(modifier="less")
    obj.data.materials.clear()
    if mat:
        obj.data.materials.append(mat)
    bpy.ops.object.shade_smooth()
    _uv_layer(obj)
    return obj


def _cut(bm, matrix, test):
    """Cuts a triangle mesh along the line where test(x, y, z) is 0."""
    bmesh.ops.triangulate(bm, faces=bm.faces[:])
    value = {}
    for v in bm.verts:
        value[v] = test(*(matrix @ v.co)) or 1e-6
    fresh = set()
    for edge in bm.edges[:]:
        a, b = edge.verts
        if value[a] * value[b] < 0:
            part = min(0.98, max(0.02, value[a] / (value[a] - value[b])))
            fresh.add(bmesh.utils.edge_split(edge, a, part)[1])
    for face in bm.faces[:]:
        on = [v for v in face.verts if v in fresh]
        if len(on) == 2:
            bmesh.utils.face_split(face, on[0], on[1])
    return lambda face: sum(value.get(v, 0.0) for v in face.verts) > 0


def color(obj, mat, test):
    """Paints the area where test(x, y, z) is above 0, with a clean edge."""
    obj.data.materials.append(mat)
    bm = bmesh.new()
    bm.from_mesh(obj.data)
    inside = _cut(bm, obj.matrix_world, test)
    for face in bm.faces:
        if inside(face):
            face.material_index = len(obj.data.materials) - 1
    bmesh.ops.triangulate(bm, faces=bm.faces[:])
    bm.to_mesh(obj.data)
    bm.free()


def patch(obj, mat, test, lift=0.004, thick=0.006, finer=1):
    """A layer on top of an object, where test(x, y, z) is above 0: mask, patches, hair."""
    bm = bmesh.new()
    bm.from_mesh(obj.data)
    for i in range(finer):
        near = [f for f in bm.faces if max(test(*(obj.matrix_world @ v.co)) for v in f.verts) > -0.012]
        bmesh.ops.subdivide_edges(bm, edges=list({e for f in near for e in f.edges}), cuts=1, use_grid_fill=True)
        bmesh.ops.triangulate(bm, faces=bm.faces[:])
    inside = _cut(bm, obj.matrix_world, test)
    bmesh.ops.delete(bm, geom=[f for f in bm.faces if not inside(f)], context="FACES")
    bmesh.ops.smooth_vert(bm, verts=bm.verts[:], factor=0.4, use_axis_x=True, use_axis_y=True, use_axis_z=True)
    bm.normal_update()
    for v in bm.verts:
        v.co += v.normal * lift
    mesh = bpy.data.meshes.new("patch")
    bm.to_mesh(mesh)
    bm.free()
    mesh.materials.append(mat)
    new = bpy.data.objects.new("patch", mesh)
    new.matrix_world = obj.matrix_world
    bpy.context.collection.objects.link(new)
    select(new)
    if thick:
        solid = new.modifiers.new("s", "SOLIDIFY")
        solid.thickness = thick
        solid.offset = 1.0
        bpy.ops.object.modifier_apply(modifier="s")
    bpy.ops.object.shade_smooth()
    _uv_layer(new)
    return new


class Sculpt:
    """Models smooth shapes as a distance field: add and cut forms, press in folds, then turn it into a mesh."""

    def __init__(self, low, high, step):
        self.low, self.step = Vector(low), step
        axes = [np.arange(a, b, step, dtype=np.float32) for a, b in zip(low, high)]
        self.at = np.stack(np.meshgrid(*axes, indexing="ij"))
        self.mirrored = np.stack([np.abs(self.at[0]), self.at[1], self.at[2]])
        self.field = np.full(self.at.shape[1:], 9.0, np.float32)

    def _place(self, center, sym, turn=None):
        p = (self.mirrored if sym else self.at) - np.array(center, np.float32)[:, None, None, None]
        if turn:
            m = np.array(Euler([math.radians(a) for a in turn]).to_matrix().transposed(), np.float32)
            p = np.einsum("ij,jabc->iabc", m, p)
        return p

    def ellipse(self, center, radii, sym=False, turn=None):
        p = self._place(center, sym, turn)
        r = np.array(radii, np.float32)[:, None, None, None]
        a = np.sqrt(((p / r) ** 2).sum(0))
        return a * (a - 1) / np.maximum(np.sqrt(((p / r ** 2) ** 2).sum(0)), 1e-6)

    def line(self, points, radii, sym=False, flat=None):
        """Rounded limb through points. flat squeezes it along x, y and z."""
        result = None
        squeeze = np.array(flat or (1, 1, 1), np.float32)[:, None, None, None]
        for a, b, ra, rb in zip(points, points[1:], radii, radii[1:]):
            p = self._place(a, sym) / squeeze
            d = (np.array(b, np.float32) - np.array(a, np.float32))[:, None, None, None] / squeeze
            t = np.clip((p * d).sum(0) / (d * d).sum(), 0, 1)
            part_ = np.sqrt(((p - d * t) ** 2).sum(0)) - (ra + (rb - ra) * t)
            result = part_ if result is None else np.minimum(result, part_)
        return result * float(min(flat or (1, 1, 1)))

    def block(self, center, half, edge, sym=False, turn=None):
        q = np.abs(self._place(center, sym, turn)) - (np.array(half, np.float32) - edge)[:, None, None, None]
        return np.sqrt((np.maximum(q, 0) ** 2).sum(0)) + np.minimum(q.max(0), 0) - edge

    def add(self, form, soft=0.01):
        h = np.maximum(soft - np.abs(self.field - form), 0) / soft
        self.field = np.minimum(self.field, form) - h * h * soft / 4

    def cut(self, form, soft=0.01):
        h = np.maximum(soft - np.abs(self.field + form), 0) / soft
        self.field = np.maximum(self.field, -form) + h * h * soft / 4

    def fold(self, points, height, width, sym=False):
        """Raised crease along a line (negative height presses it in)."""
        line = curve(points, 5)
        distance = self.line(line, [0.0] * len(line), sym)
        ends = np.clip(np.minimum(np.linalg.norm(self._place(points[0], sym), axis=0), np.linalg.norm(self._place(points[-1], sym), axis=0)) / (width * 2.5), 0.15, 1)
        self.field -= height * np.exp(-(distance / width) ** 2) * ends

    def wrinkles(self, start, end, height, rows, slant=1.5, seed=0, sym=False, mask=None):
        """Uneven cloth creases around a sleeve or leg."""
        rng = random.Random(seed)
        p = self._place(start, sym)
        d = Vector(end) - Vector(start)
        t = sum(p[i] * d[i] for i in range(3)) / d.length_squared
        side = d.cross(Vector((0, 1, 0.01))).normalized()
        other = d.cross(side).normalized()
        angle = np.arctan2(sum(p[i] * side[i] for i in range(3)), sum(p[i] * other[i] for i in range(3)))
        a, b, c = [rng.uniform(0, 6.28) for _ in range(3)]
        wave = np.sin(t * rows * math.tau + slant * np.sin(angle + a) + 0.9 * np.sin(2 * angle + b + t * 5))
        wave = (0.5 + 0.5 * wave) ** 2.2 * (0.55 + 0.45 * np.sin(angle * 1 + c + t * 7))
        fade = np.clip(np.minimum(t, 1 - t) * 6, 0, 1) if mask is None else mask(t)
        self.field -= height * wave * fade

    def keep(self, test):
        """Keeps only where test(x, y, z) is above 0."""
        self.field = np.maximum(self.field, -test(*self.at))

    def mesh(self, mat, triangles):
        grid = openvdb.FloatGrid(9.0)
        grid.copyFromArray(self.field.astype(np.float32))
        points, quads = grid.convertToQuads(0.0)
        points = points * self.step + np.array(self.low)
        data = bpy.data.meshes.new("sculpt")
        data.from_pydata(points.tolist(), [], quads.tolist())
        obj = bpy.data.objects.new("sculpt", data)
        bpy.context.collection.objects.link(obj)
        select(obj)
        obj.modifiers.new("tri", "TRIANGULATE")
        bpy.ops.object.modifier_apply(modifier="tri")
        bm = bmesh.new()
        bm.from_mesh(data)
        bmesh.ops.recalc_face_normals(bm, faces=bm.faces[:])
        bm.to_mesh(data)
        bm.free()
        if len(data.polygons) > triangles:
            obj.modifiers.new("less", "DECIMATE").ratio = triangles / len(data.polygons)
            bpy.ops.object.modifier_apply(modifier="less")
        if mat:
            data.materials.append(mat)
        bpy.ops.object.shade_smooth()
        _uv_layer(obj)
        return obj


def tint(obj, shade):
    """Multiplies the color at each point with shade(x, y, z), a gray value or (r, g, b)."""
    colors = _colors(obj)
    for v, c in zip(obj.data.vertices, colors.data):
        s = shade(*(obj.matrix_world @ v.co))
        s = s if isinstance(s, tuple) else (s, s, s)
        c.color = (c.color[0] * s[0], c.color[1] * s[1], c.color[2] * s[2], 1.0)
    return obj


def _colors(obj):
    layer = obj.data.color_attributes.get("Col")
    if not layer:
        layer = obj.data.color_attributes.new("Col", "BYTE_COLOR", "POINT")
        for c in layer.data:
            c.color = (1, 1, 1, 1)
    return layer


def shade_corners(strength=0.55, reach=0.1, rays=28, skip=()):
    """Darkens creases and places where parts touch (baked ambient occlusion)."""
    rng = random.Random(7)
    directions = []
    for i in range(rays):
        z = 1 - 2 * (i + 0.5) / rays
        a = i * 2.39996
        directions.append(Vector((math.cos(a) * math.sqrt(1 - z * z), math.sin(a) * math.sqrt(1 - z * z), z)))
    bpy.context.view_layer.update()
    for obj in [o for o in bpy.data.objects if o.type == "MESH"]:
        if obj.name.startswith(skip):
            continue
        around, up = [obj], obj.parent
        while up:
            around.append(up)
            up = up.parent
        tree = Surface(*around).tree
        colors = _colors(obj)
        matrix = obj.matrix_world
        for v, c in zip(obj.data.vertices, colors.data):
            at, normal = matrix @ v.co, v.normal
            hits = total = 0.0
            for d in directions:
                facing = d.dot(normal)
                if facing < 0.12:
                    continue
                total += facing
                found = tree.ray_cast(at + normal * 0.0012 + d * 0.0008, d, reach)
                if found[0]:
                    hits += facing * (1 - found[3] / reach)
            light = 1 - strength * min(1.0, hits / max(total, 0.01) * 1.25)
            c.color = (c.color[0] * light, c.color[1] * light, c.color[2] * light, 1.0)


def noise(x, y, z, size):
    return mathutils.noise.noise(Vector((x, y, z)) / size)


class Surface:
    """Finds points on objects, to lay details on them."""

    def __init__(self, *objects):
        verts, faces = [], []
        for obj in objects:
            if obj.type != "MESH":
                continue
            first = len(verts)
            verts += [obj.matrix_world @ v.co for v in obj.data.vertices]
            faces += [[first + i for i in p.vertices] for p in obj.data.polygons]
        self.tree = BVHTree.FromPolygons(verts, faces)

    def front(self, x, z, lift=0.0, way=1):
        """Point seen from the front (or from behind, with way -1)."""
        at, normal, _, _ = self.tree.ray_cast(Vector((x, -2 * way, z)), Vector((0, way, 0)))
        if at is None:
            at, normal, _, _ = self.tree.find_nearest(Vector((x, -0.3 * way, z)))
        return at + normal * lift

    def out(self, center, toward, lift=0.0):
        """Point on the surface in a direction from a center inside it."""
        toward = Vector(toward).normalized()
        at, normal, _, _ = self.tree.ray_cast(Vector(center) + toward * 2, -toward)
        return at + normal * lift if at else Vector(center) + toward * 0.2


def eye(at, size, white, iris, dark, shine, look=(0, 0), glints=((0.17, 0.2, 0.15), (-0.17, -0.2, 0.07))):
    """Eyeball that can turn around its center."""
    at = Vector(at)
    turn = Euler((math.radians(look[1]), 0, math.radians(look[0]))).to_matrix()
    parts = [ball(at, size, white, detail=28)]
    for radius, mat, lift in ((0.6, iris, 1.02), (0.44, dark, 1.034)):
        points, faces = [at + turn @ Vector((0, -lift, 0)) * size], []
        for i in range(1, 5):
            r = radius * i / 4
            for j in range(24):
                a = math.tau * j / 24
                points.append(at + turn @ Vector((math.cos(a) * r, -math.sqrt(1 - r * r) * lift, math.sin(a) * r)) * size)
        faces = [(0, 1 + j, 1 + (j + 1) % 24) for j in range(24)]
        for i in range(3):
            for j in range(24):
                p, q = 1 + i * 24, 25 + i * 24
                faces.append((p + j, q + j, q + (j + 1) % 24, p + (j + 1) % 24))
        disc = shape(points, faces, mat)
        if disc.data.polygons[0].normal.y > 0:
            disc.data.flip_normals()
        parts.append(disc)
    for x, z, r in glints:  # flat, so they stay behind a shut lid
        points = [at + turn @ Vector((x, -math.sqrt(1 - x * x - z * z) * 1.045, z)) * size] + [at + turn @ Vector((x + math.cos(a) * r, -math.sqrt(max(0.0, 1 - (x + math.cos(a) * r) ** 2 - (z + math.sin(a) * r) ** 2)) * 1.043, z + math.sin(a) * r)) * size for a in [math.tau * j / 12 for j in range(12)]]
        spot = shape(points, [(0, 1 + j, 1 + (j + 1) % 12) for j in range(12)], shine)
        if spot.data.polygons[0].normal.y > 0:
            spot.data.flip_normals()
        parts.append(spot)
    return join(parts)


def lid(at, size, mat, crease=None):
    """Upper half shell over an eye. Turning it forward closes the eye."""
    profile = [(size * 0.93, 0.0)] + [(max(math.cos(a) * size, 0.0004), math.sin(a) * size) for a in [math.pi / 2 * i / 8 for i in range(9)]]
    dome = lathe(profile, mat, 28, at)
    if not crease:
        return dome
    edge = [Vector(at) + Vector((math.sin(a) * size, -math.cos(a) * size, 0.0)) for a in [math.pi * (i / 8 - 0.5) for i in range(9)]]
    return join([dome, strand(edge, [size * 0.03, size * 0.07, size * 0.03], crease, 6, 2)])


def box(at, size, mat, rotation=(0, 0, 0)):
    bpy.ops.mesh.primitive_cube_add(size=1, location=at)
    obj = bpy.context.object
    obj.scale = size
    obj.rotation_euler = [math.radians(a) for a in rotation]
    bpy.ops.object.transform_apply(location=False, rotation=True, scale=True)
    obj.data.materials.append(mat)
    return obj


def tuft(at, along, length, radius, mat, bend=(0, 0, 0), sides=7):
    """A pointed lock of hair."""
    at, along = Vector(at), Vector(along).normalized() * length
    return strand([at, at + along * 0.5 + Vector(bend) * 0.35, at + along + Vector(bend)], [radius * 0.7, radius, radius * 0.6, radius * 0.08], mat, sides, 4)


def fluff(at, size, mat, count=130, seed=1, spread=0.32):
    """Woolly bobble."""
    rng = random.Random(seed)
    at = Vector(at)
    verts, faces = [], []
    for i in range(count):
        z = 1 - 2 * (i + 0.5) / count
        a = i * 2.39996
        out = Vector((math.cos(a) * math.sqrt(1 - z * z), math.sin(a) * math.sqrt(1 - z * z), z))
        lean = Vector([rng.uniform(-spread, spread) for _ in range(3)])
        reach = size * rng.uniform(0.92, 1.12)
        _sweep([at + out * size * 0.55, at + out * reach * 0.85, at + (out + lean * 0.35).normalized() * reach], [size * 0.16, size * 0.17, size * 0.07], 5, 1.0, verts, faces)
    return join([ball(at, size * 0.8, mat, detail=12), shape(verts, faces, mat)])


def part(name, pieces, at=(0, 0, 0), parent=None):
    """One movable piece that turns around "at" and follows its parent."""
    for piece in pieces:  # those without shades would turn black next to one that has them
        if piece.type == "MESH":
            _colors(piece)
    obj = join(pieces, name)
    pivot(obj, at)
    obj["at"] = tuple(at)
    if parent:
        obj.parent = parent
        obj.location = Vector(at) - Vector(parent["at"])
    return obj


def count():
    """Triangles per part."""
    for obj in sorted((o for o in bpy.data.objects if o.type == "MESH"), key=lambda o: o.name):
        print("  %-14s %6d" % (obj.name, sum(len(p.vertices) - 2 for p in obj.data.polygons)))


def cartoon_face(s, at, nose=1.0, chin=1.0, old=0.0, ears=True):
    """Sculpts a big expressive head with planes: brow, cheekbones, nose, jaw and ears. "at" is between the eyes."""
    p = lambda x, y, z: (at[0] + x, at[1] + y, at[2] + z)
    n = nose
    s.add(s.ellipse(p(0, 0.015, 0.02), (0.212, 0.205, 0.18)))
    s.add(s.ellipse(p(0, -0.035, -0.075), (0.175, 0.165, 0.145)), 0.06)
    s.add(s.line([p(0.155, 0.005, -0.085), p(0.128, -0.035, -0.155), p(0.05, -0.135, -0.2)], [0.045, 0.045 * chin, 0.04 * chin], True), 0.05)
    s.add(s.ellipse(p(0, -0.165, -0.2), (0.062 * chin, 0.04, 0.036)), 0.04)
    s.add(s.line([p(0.025, -0.2, 0.062), p(0.09, -0.192, 0.074), p(0.152, -0.135, 0.056)], [0.018, 0.021, 0.015], True), 0.035)
    s.add(s.ellipse(p(0.128, -0.128, -0.082), (0.055, 0.05, 0.036), True, (0, 16, 0)), 0.045)
    s.cut(s.ellipse(p(0.084, -0.245, 0.0), (0.062, 0.052, 0.05), True), 0.035)
    s.cut(s.ellipse(p(0.158, -0.14, -0.142), (0.03, 0.05, 0.035), True), 0.05)
    s.add(s.line([p(0, -0.2, 0.035), p(0, -0.235, -0.03), p(0, -0.262, -0.072)], [0.017, 0.022 * n, 0.03 * n]), 0.03)
    s.add(s.ellipse(p(0, -0.268, -0.082), (0.039 * n, 0.038 * n, 0.032 * n)), 0.018)
    s.add(s.ellipse(p(0.037 * n, -0.232, -0.09), (0.022 * n, 0.03 * n, 0.021 * n), True), 0.012)
    s.cut(s.ellipse(p(0.02 * n, -0.255, -0.118 - 0.006 * (n - 1)), (0.0115 * n, 0.018, 0.013), True), 0.008)
    s.add(s.ellipse(p(0, -0.165, -0.145), (0.095, 0.05, 0.05)), 0.04)
    s.fold([p(0.06, -0.22, -0.085), p(0.098, -0.19, -0.115), p(0.112, -0.17, -0.155)], -0.005 - 0.006 * old, 0.011, True)
    s.add(s.line([p(0, 0.02, -0.1), p(0, 0.012, -0.29)], [0.095, 0.098]), 0.03)
    if ears:
        s.add(s.ellipse(p(0.222, 0.03, -0.035), (0.022, 0.044, 0.062), True, (8, 14, -28)), 0.014)
        s.cut(s.ellipse(p(0.252, 0.008, -0.032), (0.018, 0.024, 0.036), True, (8, 0, -28)), 0.01)
        s.add(s.line([p(0.215, -0.008, -0.01), p(0.232, -0.012, 0.022), p(0.252, 0.025, 0.036), p(0.262, 0.058, 0.008), p(0.246, 0.052, -0.04), p(0.224, 0.015, -0.085)], [0.008, 0.0095, 0.0105, 0.0105, 0.009, 0.0135], True), 0.007)
    if old:
        for z, y in ((0.098, -0.178), (0.122, -0.166)):
            s.fold([p(0, y, z), p(0.05, y + 0.004, z + 0.008), p(0.11, y + 0.045, z)], -0.0055 * old, 0.0065, True)
        for dz in (0.018, 0.0, -0.018):
            s.fold([p(0.152, -0.142, 0.004 + dz * 0.4), p(0.18, -0.1, 0.004 + dz * 1.7)], -0.005 * old, 0.0055, True)
        s.add(s.ellipse(p(0.088, -0.18, -0.054), (0.044, 0.03, 0.02), True), 0.015)
        s.fold([p(0.05, -0.215, -0.062), p(0.09, -0.21, -0.082), p(0.13, -0.175, -0.066)], -0.006 * old, 0.007, True)
        s.add(s.ellipse(p(0.12, -0.08, -0.175), (0.05, 0.06, 0.045), True), 0.04)


HEAD = {"jaw": 1.0, "chin": 1.0, "drop": 0.0, "cheeks": 1.0, "brow": 1.0, "ears": 1.0, "nose": [((0, -0.262, -0.072), 0.036), ((0, -0.27, -0.082), 0.044)], "wings": 0.024, "old": 0.0}


def cartoon_head(s, at, look, ears=True):
    """Sculpts a round, friendly head: apple cheeks, a big nose and simple ears. "at" is between the eyes, look changes HEAD."""
    look = {**HEAD, **look}
    p = lambda x, y, z: (at[0] + x, at[1] + y, at[2] + z)
    jaw, chin, drop, cheeks, old = look["jaw"], look["chin"], look["drop"], look["cheeks"], look["old"]
    s.add(s.ellipse(p(0, 0.015, 0.02), (0.212, 0.205, 0.18)))
    s.add(s.ellipse(p(0, -0.012, -0.105 - drop * 0.5), (0.232 * jaw, 0.2, 0.142)), 0.1)
    s.add(s.ellipse(p(0, -0.15, -0.2 - drop), (0.066 * chin, 0.05, 0.036)), 0.06)
    s.add(s.ellipse(p(0.128 * jaw, -0.14, -0.092 - 0.016 * old), (0.062 * cheeks, 0.05 * cheeks, 0.052 * cheeks), True), 0.05)
    s.cut(s.ellipse(p(0.086, -0.25, 0.0), (0.074, 0.045, 0.07), True), 0.05)
    s.add(s.ellipse(p(0, -0.158, -0.14), (0.11, 0.06, 0.06)), 0.06)
    nose = look["nose"]
    s.add(s.line([p(0, -0.198, 0.032), p(0, -0.226, -0.03)] + [p(*q) for q, _ in nose], [0.017, 0.022] + [r for _, r in nose]), 0.03)
    if look["wings"]:
        (x, y, z), r = nose[-1]
        w = look["wings"]
        s.add(s.ellipse(p(x + r * 0.9, y + 0.034, z - r * 0.12), (w, w * 1.3, w * 0.9), True), 0.014)
        s.cut(s.ellipse(p(x + r * 0.5, y + 0.006, z - r * 0.95), (w * 0.5, w * 0.7, w * 0.45), True), 0.008)
    s.add(s.line([p(0, 0.02, -0.1), p(0, 0.012, -0.29)], [0.095, 0.098]), 0.03)
    if ears:  # simple, with one dent
        e = look["ears"]
        q = lambda x, y, z: p(0.218 + (x - 0.2) * e, 0.03 + y * e, -0.035 + z * e)
        s.add(s.ellipse(q(0.234, 0.01, 0.002), (0.024 * e, 0.05 * e, 0.068 * e), True, (8, 12, -30)), 0.018)
        s.cut(s.ellipse(q(0.264, -0.012, 0.006), (0.021 * e, 0.027 * e, 0.042 * e), True, (8, 0, -30)), 0.01)
    if old:
        for z, y in ((0.102, -0.18), (0.126, -0.168)):
            s.fold([p(0.012, y, z - 0.004), p(0.05, y + 0.004, z + 0.007), p(0.115, y + 0.045, z)], -0.0065 * old, 0.0065, True)
        for dz in (0.02, 0.0, -0.02):
            s.fold([p(0.152, -0.142, 0.004 + dz * 0.4), p(0.182, -0.098, 0.004 + dz * 1.8)], -0.0055 * old, 0.0055, True)
        s.add(s.ellipse(p(0.088, -0.188, -0.05), (0.046, 0.03, 0.019), True), 0.014)
        s.add(s.ellipse(p(0.128, -0.09, -0.16), (0.05, 0.06, 0.05), True), 0.045)


def decal(on, x0, x1, low, high, mat, lift=0.002, columns=28, rows=5):
    """A thin painted shape laid on the front of a Surface, between the lines low(x) and high(x)."""
    points = []
    for i in range(columns + 1):
        # closer together at the ends, where it is round
        x = (x0 + x1) / 2 - (x1 - x0) / 2 * math.cos(math.pi * i / columns)
        a, b = low(x), high(x)
        points += [on.front(x, a + (b - a) * j / rows, lift) for j in range(rows + 1)]
    n = rows + 1
    new = shape(points, [(i * n + j, i * n + n + j, i * n + n + j + 1, i * n + j + 1) for i in range(columns) for j in range(rows)], mat)
    if sum(f.normal.y for f in new.data.polygons) > 0:
        new.data.flip_normals()
    return new


def mouth_of(on, mats, z=1.25, x=0.0, wide=0.085, opened=0.04, curve_=0.03, tilt=0.0, lips=None, teeth=((-0.55, 0.55),), gold=None, tongue=True):
    """A smiling mouth lying on the face. mats: inside, teeth, lip line, tongue, gold. Closed when "opened" is 0."""
    inside, white, line, red, golden = mats
    middle = lambda q: z + curve_ * ((q - x) / wide) ** 2 + tilt * (q - x) / wide
    tall = lambda q: opened * max(0.0, 1 - ((q - x) / wide) ** 2) ** 0.5 * (1 + 0.25 * (q - x) / wide)
    high, low = (lambda q: middle(q) + tall(q) * 0.3), (lambda q: middle(q) - tall(q) * 0.7)
    a, b = x - wide, x + wide
    steps = [a + (b - a) * i / 14 for i in range(15)]
    pieces = []
    if opened:
        pieces.append(decal(on, a + 0.001, b - 0.001, low, high, inside, 0.0015))
        if tongue:
            pieces.append(decal(on, x - wide * 0.42, x + wide * 0.5, lambda q: low(q) + 0.001, lambda q: low(q) + opened * 0.42 * max(0.0, 1 - ((q - x - wide * 0.04) / (wide * 0.46)) ** 2) ** 0.5, red, 0.003, 14, 3))
        for i, (p, q) in enumerate(teeth):  # each a separate row or tooth, hanging from the upper lip
            deep = lambda v: high(v) - min(tall(v) * 0.42, opened * 0.4)
            pieces.append(decal(on, x + wide * p, x + wide * q, deep, high, golden if i == gold else white, 0.0042, 10, 2))
        for edge in (high, low):
            pieces.append(strand([on.front(q, edge(q), 0.0025) for q in steps], [0.0025] + [lips[1] if lips else 0.0042] * 4 + [0.0025], lips[0] if lips else line, 7, 2))
    else:
        if lips:
            for d in (0.55, -0.6):
                pieces.append(strand([on.front(x + (q - x) * 0.72, middle(x + (q - x) * 0.72) + d * lips[1], 0.001) for q in steps], [0.002] + [lips[1]] * 5 + [0.002], lips[0], 7, 2))
        pieces.append(strand([on.front(q, middle(q), 0.0035 if lips else 0.001) for q in steps], [0.002, 0.0045, 0.005, 0.0045, 0.002], inside, 7, 2))
    for end, way in ((a, -1), (b, 1)):  # dimples at the corners
        pieces.append(strand([on.front(end + way * dx, middle(end) + dz, 0.0) for dx, dz in ((0.004, 0.013), (0.0085, 0.002), (0.004, -0.011))], [0.0015, 0.0042, 0.0015], line, 6, 3))
    return pieces


def mouth_oh(on, mats, z=1.247, x=0.012, size=1.0, lips=None):
    """The round mouth of a fright."""
    inside, white, line, red, _ = mats
    w, h = 0.036 * size, 0.043 * size
    round_ = lambda q: h * max(0.0, 1 - ((q - x) / w) ** 2) ** 0.5
    ring_ = [on.front(x + math.sin(a) * w, z + math.cos(a) * h, 0.002) for a in [math.tau * i / 20 for i in range(21)]]
    return [decal(on, x - w, x + w, lambda q: z - round_(q), lambda q: z + round_(q), inside, 0.0015, 16, 5),
            decal(on, x - w * 0.62, x + w * 0.62, lambda q: z - round_(q) + 0.002, lambda q: z - h * 0.72 + h * 0.45 * max(0.0, 1 - ((q - x) / (w * 0.63)) ** 2) ** 0.5, red, 0.003, 10, 3),
            decal(on, x - w * 0.62, x + w * 0.62, lambda q: z + round_(q) - h * 0.32, lambda q: z + round_(q), white, 0.0035, 10, 2),
            strand(ring_, [lips[1] if lips else 0.0052] * 2, lips[0] if lips else line, 7, 2)]


def mouth_worry(on, mats, z=1.25, x=0.012, wide=0.056, lips=None):
    """A wobbly shut mouth."""
    line = [on.front(x + wide * u, z - 0.014 * u * u + 0.0055 * math.sin(u * 8.5), 0.0012) for u in [i / 10 - 1 for i in range(21)]]
    pieces = [strand(line, [0.0025, 0.0055, 0.0055, 0.0055, 0.0025], mats[0], 7, 2)]
    pieces.append(strand([on.front(x + u, z - 0.03 - 9 * u * u, 0.0) for u in (-0.024, -0.01, 0.01, 0.024)], [0.0015, 0.0042, 0.0015], mats[2], 6, 3))
    if lips:
        pieces.append(strand([p + Vector((0, 0.001, -lips[1])) for p in line[4:-4]], [0.002, lips[1] * 0.8, 0.002], lips[0], 7, 2))
    return pieces


def slim(obj, triangles):
    """Drops the triangles that matter least."""
    now = sum(len(p.vertices) - 2 for p in obj.data.polygons)
    if now > triangles:
        select(obj)
        # stripes and patches keep their clean edges
        paint, border = {}, set()
        for face_ in obj.data.polygons:
            for edge in face_.edge_keys:
                if paint.setdefault(edge, face_.material_index) != face_.material_index:
                    border.update(edge)
        group = obj.vertex_groups.new(name="free")
        group.add([v.index for v in obj.data.vertices if v.index not in border], 1.0, "REPLACE")
        less = obj.modifiers.new("less", "DECIMATE")
        less.ratio = triangles / now
        less.vertex_group = "free"
        bpy.ops.object.modifier_apply(modifier="less")
        obj.vertex_groups.clear()


def settle(names):
    """Melts all smaller parts into the named ones and slims those to the given number of triangles."""
    bpy.context.view_layer.update()
    children = {name: [] for name in names}
    for obj in [o for o in bpy.data.objects if o.type == "MESH" and o.name not in names]:
        up = obj
        while up.name not in names:
            up = up.parent
        children[up.name].append(obj)
    for obj in [o for o in bpy.data.objects if o.type == "MESH"]:
        _colors(obj)
        select(obj)
        bpy.ops.object.parent_clear(type="CLEAR_KEEP_TRANSFORM")
    for name, triangles in names.items():
        obj = bpy.data.objects[name]
        if children[name]:
            select(obj, *children[name])
            bpy.ops.object.join()
        slim(obj, triangles)


def split(name, new_name, joint, along, radius, mat):
    """Cuts a limb in two at a joint, so it can bend. "along" points from the upper to the lower half; a ball fills the joint."""
    upper, joint, along = bpy.data.objects[name], Vector(joint), Vector(along).normalized()
    whole = _smooth(upper)
    lower = upper.copy()
    lower.data = upper.data.copy()
    bpy.context.collection.objects.link(lower)
    for obj, side in ((upper, "clear_outer"), (lower, "clear_inner")):
        bm = bmesh.new()
        bm.from_mesh(obj.data)
        bmesh.ops.bisect_plane(bm, geom=bm.verts[:] + bm.edges[:] + bm.faces[:], plane_co=joint - obj.location, plane_no=along, **{side: True})
        bm.to_mesh(obj.data)
        bm.free()
    lower.name = new_name + "Half"
    middle = ball(joint, (radius,) * 3, mat, detail=16)
    _colors(middle)
    lower = join([lower, middle], new_name)
    pivot(lower, joint)
    for obj in (upper, lower):
        _match(obj, whole)


def _smooth(obj):
    """The surface of an object with its soft normals, to give back after cutting it."""
    obj.data.calc_loop_triangles()
    points = [obj.matrix_world @ v.co for v in obj.data.vertices]
    triangles = [tuple(t.vertices) for t in obj.data.loop_triangles]
    return BVHTree.FromPolygons(points, triangles), points, triangles, [v.normal.copy() for v in obj.data.vertices]


def _match(obj, whole):
    """Hides a cut: points on the old surface get the normals from before it."""
    from mathutils.interpolate import poly_3d_calc
    tree, points, triangles, normals = whole
    bpy.context.view_layer.update()
    wanted = []
    for v in obj.data.vertices:
        at = obj.matrix_world @ v.co
        near, _, index, distance = tree.find_nearest(at)
        if distance is None or distance > 0.0004:
            wanted.append(v.normal.copy())
            continue
        corners = triangles[index]
        weights = poly_3d_calc([points[i] for i in corners], near)
        wanted.append(sum((normals[i] * w for i, w in zip(corners, weights)), Vector()).normalized())
    obj.data.normals_split_custom_set_from_vertices(wanted)


def shots(path, views, size=640, lens=70):
    """More pictures next to the first: (name, target, distance, angle, height)."""
    scene = bpy.context.scene
    cam, aim = scene.camera, bpy.data.objects["aim"]
    cam.data.lens = lens
    scene.render.resolution_x = scene.render.resolution_y = size
    for name, target, distance, angle, height in views:
        a = math.radians(angle)
        aim.location = target
        cam.location = (target[0] + math.sin(a) * distance, target[1] - math.cos(a) * distance, target[2] + height)
        scene.render.filepath = path.replace(".png", "_%s.png" % name)
        bpy.ops.render.render(write_still=True)


def montage(path, files, size, columns):
    """Puts pictures side by side."""
    rows = math.ceil(len(files) / columns)
    big = np.ones((rows * size, columns * size, 4), np.float32)
    for i, file in enumerate(files):
        image = bpy.data.images.load(file)
        pixels = np.empty(size * size * 4, np.float32)
        image.pixels.foreach_get(pixels)
        r, c = rows - 1 - i // columns, i % columns
        big[r * size:(r + 1) * size, c * size:(c + 1) * size] = pixels.reshape(size, size, 4)
    out = bpy.data.images.new("sheet", columns * size, rows * size)
    out.pixels.foreach_set(big.ravel())
    out.filepath_raw = path
    out.file_format = "PNG"
    out.save()


def save(path):
    """Exports with the tints and shaded corners, and without what the game never sees."""
    for obj in [o for o in bpy.data.objects if o.type == "MESH"]:
        data = obj.data
        colors = _colors(obj)
        data.color_attributes.active_color = colors
        data.color_attributes.render_color_index = list(data.color_attributes).index(colors)
        # Without a picture the place on the picture does not matter, and one place for all needs far fewer points.
        plain = [not m or not any(n.type == "TEX_IMAGE" for n in m.node_tree.nodes) for m in data.materials] or [True]
        layer = _uv_layer(obj).data
        for face in data.polygons:
            if plain[min(face.material_index, len(plain) - 1)]:
                for i in face.loop_indices:
                    layer[i].uv = (0, 0)
    bpy.ops.export_scene.gltf(filepath=path, export_format="GLB", export_yup=True, export_apply=True, export_vertex_color="ACTIVE", export_all_vertex_colors=False)
    print("SAVED", path)
