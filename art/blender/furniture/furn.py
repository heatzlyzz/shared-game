"""Furniture helpers on top of clay.py: rounded boxes, cushions, turned legs, cords, panels, sheets.

Units are meters, the front faces -Y (so +Z in Godot). Boxes are given as x0, x1, y0, y1, z0, z1.
Run a room script with blend.sh. The output name picks what is built: sofa.glb builds one piece,
all.glb builds every piece of that script into the same folder. The picture shows them side by side.
"""
import math
import os
import random
import sys

sys.dont_write_bytecode = True
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
import bmesh
import bpy
import numpy as np
from mathutils import Euler, Vector

import clay
from clay import join, material, pivot, reset, select

PALETTE = {
    "wood": ((0.60, 0.37, 0.21), 0.6), "wood_light": ((0.75, 0.52, 0.31), 0.6), "wood_dark": ((0.38, 0.22, 0.13), 0.55),
    "teal": ((0.27, 0.49, 0.49), 0.85), "teal_light": ((0.38, 0.60, 0.58), 0.85), "teal_dark": ((0.17, 0.33, 0.35), 0.8),
    "mustard": ((0.86, 0.62, 0.21), 0.85), "mustard_dark": ((0.70, 0.46, 0.13), 0.85),
    "red": ((0.68, 0.26, 0.22), 0.8), "red_dark": ((0.49, 0.17, 0.16), 0.8), "cream": ((0.95, 0.88, 0.75), 0.8),
    "white": ((0.95, 0.94, 0.90), 0.22), "steel": ((0.72, 0.74, 0.75), 0.3, 0.6), "brass": ((0.86, 0.65, 0.29), 0.35, 0.6),
    "steel_dark": ((0.5, 0.54, 0.6), 0.32, 0.6), "metal_copper": ((0.78, 0.44, 0.28), 0.32, 0.55),
    "iron": ((0.17, 0.16, 0.18), 0.55, 0.2), "black": ((0.07, 0.07, 0.08), 0.5), "glass": ((0.08, 0.12, 0.16), 0.08),
    "leaf": ((0.24, 0.46, 0.26), 0.55), "leaf_light": ((0.42, 0.62, 0.31), 0.55), "clay": ((0.76, 0.42, 0.28), 0.8),
    "soil": ((0.22, 0.14, 0.10), 1.0), "brick": ((0.63, 0.30, 0.23), 0.9), "brick_light": ((0.74, 0.41, 0.30), 0.9),
    "brick_dark": ((0.50, 0.22, 0.18), 0.9), "stone": ((0.62, 0.58, 0.53), 0.9), "soot": ((0.13, 0.10, 0.09), 1.0),
    "pink": ((0.91, 0.60, 0.58), 0.7), "orange": ((0.93, 0.50, 0.16), 0.5), "sky": ((0.55, 0.74, 0.80), 0.7),
    "glow": ((1.0, 0.80, 0.50), 0.8, 0.0, 1.6), "ember": ((1.0, 0.36, 0.08), 0.8, 0.0, 3.0), "led": ((0.95, 0.15, 0.1), 0.5, 0.0, 2.0),
    "clocklight": ((0.35, 0.95, 0.75), 0.5, 0.0, 1.5),
    # Smooth enamel and bakelite: no wood or cloth is laid over these.
    "enamel_red": ((0.76, 0.22, 0.19), 0.25), "enamel_mint": ((0.45, 0.72, 0.66), 0.28), "enamel_cream": ((0.95, 0.88, 0.73), 0.28),
    "enamel_dark": ((0.12, 0.13, 0.16), 0.35), "paper": ((0.94, 0.90, 0.80), 0.95), "paper_blue": ((0.45, 0.62, 0.72), 0.95), "ink": ((0.16, 0.14, 0.20), 0.9),
    "book_teal": ((0.16, 0.42, 0.45), 0.7), "book_night": ((0.15, 0.20, 0.36), 0.7), "book_mint": ((0.45, 0.68, 0.58), 0.7), "book_red": ((0.74, 0.22, 0.18), 0.7), "book_plum": ((0.44, 0.15, 0.27), 0.7),
    "book_gold": ((0.90, 0.64, 0.18), 0.7), "book_rust": ((0.70, 0.36, 0.16), 0.7), "book_cream": ((0.93, 0.85, 0.69), 0.75), "glaze_red": ((0.76, 0.22, 0.17), 0.2), "glaze_gold": ((0.92, 0.66, 0.2), 0.2),
    "pink_skin": ((0.93, 0.66, 0.58), 0.8), "glaze_blue": ((0.30, 0.55, 0.74), 0.15), "rubber": ((1.0, 0.80, 0.16), 0.35), "plastic_red": ((0.80, 0.24, 0.18), 0.4),
    "clay_brick": ((0.66, 0.31, 0.23), 0.9), "clay_brick_light": ((0.78, 0.45, 0.32), 0.9), "clay_brick_dark": ((0.48, 0.21, 0.18), 0.9),
}


def M(name):
    known = name in bpy.data.materials
    mat = material(name, *PALETTE[name])
    if not known:
        mat.use_backface_culling = not name.startswith("leaf")
    return mat


_own = random.Random(7)  # the look of single parts; must not disturb the dice the pieces throw


def grain(obj, straight=None):
    """Lays pictures on a part in metres, with the wood fibres along its longest side. Every part gets its own spot
    of the picture and its own tone, so that boards look sawn from different trees. straight: points before turning."""
    data = obj.data
    pts = [Vector(p) for p in straight] if straight else [v.co.copy() for v in data.vertices]
    size = [max(p[i] for p in pts) - min(p[i] for p in pts) for i in range(3)]
    long = max(range(3), key=lambda i: size[i])
    spot = (_own.random(), _own.random())
    while data.uv_layers:
        data.uv_layers.remove(data.uv_layers[0])
    uv = data.uv_layers.new(name="UVMap").data
    for face in data.polygons:
        ring = [pts[i] for i in face.vertices]
        out = sum((((a - ring[0]).cross(b - ring[0])) for a, b in zip(ring[1:], ring[2:])), Vector())
        flat = max(range(3), key=lambda i: abs(out[i]))
        u, v = (long, 3 - flat - long) if flat != long else ((flat + 1) % 3, (flat + 2) % 3)
        for loop, p in zip(face.loop_indices, ring):
            uv[loop].uv = (p[u] + spot[0], p[v] + spot[1])
    name = data.materials[0].name if data.materials else ""
    tone = _own.uniform(0.8, 1.0) if name.startswith("wood") else _own.uniform(0.93, 1.0)
    shade = data.color_attributes.new("Shade", "FLOAT_COLOR", "POINT").data
    for i in range(len(shade)):
        shade[i].color = (tone, tone, tone, 1)
    return obj


def mesh(verts, faces, mat, fix=True, straight=None):
    data = bpy.data.meshes.new("part")
    data.from_pydata([tuple(v) for v in verts], [], faces)
    if fix:
        bm = bmesh.new()
        bm.from_mesh(data)
        bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
        bm.to_mesh(data)
        bm.free()
    data.materials.append(M(mat))
    obj = bpy.data.objects.new("part", data)
    bpy.context.collection.objects.link(obj)
    return grain(obj, straight)


def place(verts, center, rot):
    turn = Euler([math.radians(a) for a in rot]).to_matrix()
    return [turn @ Vector(v) + Vector(center) for v in verts]


def box(x0, x1, y0, y1, z0, z1, mat, r=0.01, seg=1, bulge=(0, 0, 0), n=1, rot=(0, 0, 0), shape=None):
    """Rounded box. bulge puffs each pair of sides out, shape(x, y, z) bends it around its own center."""
    lo, hi = (min(x0, x1), min(y0, y1), min(z0, z1)), (max(x0, x1), max(y0, y1), max(z0, z1))
    center = [(a + b) / 2 for a, b in zip(lo, hi)]
    h = [(b - a) / 2 for a, b in zip(lo, hi)]
    r = min(r, min(h) * 0.96)
    inner = [a - r for a in h]
    grid = []
    if n == 1 and not any(bulge) and not shape and max(h) > 0.12:
        n = 0  # long sides get a cut near each end and some between, to hold soft shade
    for a in inner:
        side = [a + r * math.tan(math.pi / 4 * k / seg) for k in range(seg + 1)]
        between = [-a + 2 * a * k / n for k in range(1, n)]
        if n == 0 and a > 0.09:
            count = max(1, round((2 * a - 0.09) / 0.3))
            between = [-a + 0.045 + (2 * a - 0.09) * k / count for k in range(count + 1)]
        grid.append([-c for c in reversed(side)] + between + side)
    verts, faces, seen = [], [], {}

    def vert(p):
        key = tuple(round(c, 6) for c in p)
        if key not in seen:
            q = [max(-i, min(i, c)) for c, i in zip(p, inner)]
            d = [c - e for c, e in zip(p, q)]
            size = math.sqrt(sum(c * c for c in d))
            v = [e + c / size * r for e, c in zip(q, d)]
            if any(bulge):
                w = [min(1, abs(c) / a) for c, a in zip(v, h)]
                v = [c + math.copysign(bulge[i], c) * w[i] * (1 - w[i - 1] ** 2) * (1 - w[i - 2] ** 2) for i, c in enumerate(v)]
            seen[key] = len(verts)
            verts.append(shape(*v) if shape else v)
        return seen[key]

    for i in range(3):
        u, v = (i + 1) % 3, (i + 2) % 3
        for sign in (-1, 1):
            for a, b in zip(grid[u], grid[u][1:]):
                for c, d in zip(grid[v], grid[v][1:]):
                    quad = []
                    for s, t in ((a, c), (b, c), (b, d), (a, d)):
                        p = [0, 0, 0]
                        p[i], p[u], p[v] = sign * h[i], s, t
                        quad.append(vert(p))
                    faces.append(quad if sign > 0 else quad[::-1])
    return mesh(place(verts, center, rot), faces, mat, fix=False, straight=verts)


def tile(x0, x1, z0, z1, y, mat, deep=0.015, r=0.008, wall=None):
    """Cheap brick or tile on a front (-Y) wall, standing out from the wall at y.
    wall=(side, x) puts it on a side wall instead; x0 to x1 then run along y."""
    out = [(x0, y, z0), (x1, y, z0), (x1, y, z1), (x0, y, z1)]
    mid = [(a, y - deep + r, c) for a, _, c in out]
    top = [(x0 + r, y - deep, z0 + r), (x1 - r, y - deep, z0 + r), (x1 - r, y - deep, z1 - r), (x0 + r, y - deep, z1 - r)]
    faces = [(8, 9, 10, 11)]
    for a in range(4):
        b = (a + 1) % 4
        faces += [(a, b, b + 4, a + 4), (a + 4, b + 4, b + 8, a + 8)]
    verts = out + mid + top
    if wall:
        side, at = wall
        verts = [(at - side * (b - y), a, c) for a, b, c in verts]
        faces = [f[::side] for f in faces]
    return mesh(verts, faces, mat, fix=False)


def loft(rings, mat, caps=(True, True), closed=True, straight=None):
    """Skin over rings of points that all have the same count."""
    n = len(rings[0])
    verts = [p for ring in rings for p in ring]
    faces = [(i * n + a, i * n + (a + 1) % n, (i + 1) * n + (a + 1) % n, (i + 1) * n + a)
             for i in range(len(rings) - 1) for a in range(n)]
    if caps[0]:
        faces.append(tuple(range(n))[::-1])
    if caps[1]:
        faces.append(tuple(range((len(rings) - 1) * n, len(rings) * n)))
    return mesh(verts, faces, mat, straight=straight)


def oval(a, b, z, n=32, power=2.0, at=(0, 0)):
    """Ring from ellipse (power 2) to rounded rectangle (power 5 and up)."""
    pts = []
    for k in range(n):
        t = 2 * math.pi * k / n
        c, s = math.cos(t), math.sin(t)
        size = (abs(c) ** power + abs(s) ** power) ** (-1 / power)
        pts.append((at[0] + a * c * size, at[1] + b * s * size, z))
    return pts


def lathe(profile, at, mat, sides=20, rot=(0, 0, 0)):
    """Turned shape: profile is (radius, height) from bottom to top."""
    rings = [[(max(r, 1e-4) * math.cos(2 * math.pi * k / sides), max(r, 1e-4) * math.sin(2 * math.pi * k / sides), z)
              for k in range(sides)] for r, z in profile]
    return loft([place(ring, at, rot) for ring in rings], mat, straight=[p for ring in rings for p in ring])


def cyl(at, r, h, mat, b=0.005, sides=20, rot=(0, 0, 0), r2=None):
    r2 = r if r2 is None else r2
    b = min(b, r * 0.9, h * 0.45)
    c = b * 0.3
    return lathe([(r - b, 0), (r - c, c), (r, b), (r2, h - b), (r2 - c, h - c), (r2 - b, h)], at, mat, sides, rot)


def ball(at, size, mat, rot=(0, 0, 0), detail=14):
    s = size if isinstance(size, (tuple, list)) else (size,) * 3
    return clay.ball(at, s, M(mat), rot, detail)


def curve(points, n=6):
    """Smooth path through points."""
    pts = [Vector(p) for p in points]
    ext = [pts[0] * 2 - pts[1]] + pts + [pts[-1] * 2 - pts[-2]]
    out = []
    for a, b, c, d in zip(ext, ext[1:], ext[2:], ext[3:]):
        for k in range(n):
            t = k / n
            out.append(0.5 * ((2 * b) + (c - a) * t + (2 * a - 5 * b + 4 * c - d) * t * t + (3 * b - a - 3 * c + d) * t ** 3))
    return out + [pts[-1]]


def rope(points, r, mat, sides=6, closed=False):
    """Round cord along points; r is one radius or one per point."""
    pts = [Vector(p) for p in points]
    count = len(pts)
    radii = r if isinstance(r, (list, tuple)) else [r] * count
    rings, up = [], None
    for i, p in enumerate(pts):
        a = pts[i - 1] if i or closed else p
        b = pts[(i + 1) % count] if i < count - 1 or closed else p
        way = (b - a).normalized()
        if up is None:
            up = way.orthogonal().normalized()
        up = (up - way * up.dot(way)).normalized()
        side = way.cross(up)
        rings.append([p + (up * math.cos(2 * math.pi * k / sides) + side * math.sin(2 * math.pi * k / sides)) * radii[i]
                      for k in range(sides)])
    if closed:
        rings.append(rings[0])
    return loft(rings, mat, (not closed, not closed))


def rrect(a0, a1, b0, b1, r, n=3):
    """Rounded rectangle as 2D points, counterclockwise."""
    out = []
    for ca, cb, start in ((a1 - r, b1 - r, 0), (a0 + r, b1 - r, 90), (a0 + r, b0 + r, 180), (a1 - r, b0 + r, 270)):
        for k in range(n + 1):
            t = math.radians(start + 90 * k / n)
            out.append((ca + r * math.cos(t), cb + r * math.sin(t)))
    return out


def slab(points, y0, y1, mat):
    """Flat cut-out shape, points are (x, z), front at y0."""
    return loft([[(x, y1, z) for x, z in points], [(x, y0, z) for x, z in points]], mat)


def disc(x, z, a, b, y0, y1, mat, n=20, tilt=0):
    t = math.radians(tilt)
    pts = [(a * math.cos(2 * math.pi * k / n), b * math.sin(2 * math.pi * k / n)) for k in range(n)]
    return slab([(x + p * math.cos(t) - q * math.sin(t), z + p * math.sin(t) + q * math.cos(t)) for p, q in pts], y0, y1, mat)


def ribbon(path, y0, y1, mat, thick=0.012):
    """Cloth strip: path is (x, z) along its length, y0 to y1 is its width."""
    pts = [Vector((x, 0, z)) for x, z in path]
    rings = []
    for i, p in enumerate(pts):
        way = (pts[min(i + 1, len(pts) - 1)] - pts[max(i - 1, 0)]).normalized()
        out = Vector((-way.z, 0, way.x)) * thick / 2
        rings.append([p + out + Vector((0, y0, 0)), p + out + Vector((0, y1, 0)), p - out + Vector((0, y1, 0)), p - out + Vector((0, y0, 0))])
    return loft(rings, mat)


def leg(x, y, h, mat="wood_dark", r=0.028, top=None, lean=0.0):
    """Tapered round leg on a brass shoe; lean moves its foot outward."""
    top = top or r * 1.5
    s, t = math.copysign(lean, x), math.copysign(lean, y)

    def ring(rad, z):
        f = 1 - z / h
        return [(x + s * f + rad * math.cos(a), y + t * f + rad * math.sin(a), z) for a in [2 * math.pi * i / 14 for i in range(14)]]
    shoe = min(0.03, h * 0.24)
    parts = loft([ring(r * 0.8, 0), ring(r, 0.006), ring(r + (top - r) * shoe / h, shoe), ring(r * 0.6, shoe + 0.003)], "brass")
    wood = loft([ring(r * 0.9, shoe - 0.002), ring((r + (top - r) * shoe / h) * 0.95, shoe + 0.004), ring(top, h)], mat)
    return [parts, wood]


def knob(x, y, z, mat="brass", r=0.017):
    """Turned knob on a little round plate."""
    return lathe([(r * 1.25, 0), (r * 1.2, 0.002), (r * 0.55, 0.0035), (r * 0.5, 0.008), (r * 0.8, 0.011), (r, 0.015), (r, 0.02), (r * 0.8, 0.0245), (r * 0.35, 0.026)], (x, y, z), mat, 14, (90, 0, 0))


def pull(x, y, z, w=0.12, mat="brass", upright=False, out=0.026, r=0.007):
    """Bar handle on two round feet, standing out from a front at y."""
    def at(a, d):
        return (x, y - d, z + a) if upright else (x + a, y - d, z)
    bar = curve([at(-w / 2, -0.002), at(-w / 2, out * 0.55), at(-w / 2 + 0.014, out - r), at(0, out - r + 0.002), at(w / 2 - 0.014, out - r), at(w / 2, out * 0.55), at(w / 2, -0.002)], 2)
    return [rope(bar, [r * (1.0 if 2 < i < len(bar) - 3 else 0.8) for i in range(len(bar))], mat, 8)] + [
        lathe([(r * 1.9, 0), (r * 1.8, 0.002), (r * 1.0, 0.005)], at(s * w / 2, 0), mat, 10, (90, 0, 0)) for s in (-1, 1)]


def panel(x0, x1, z0, z1, y, mat, inner=None, frame=0.055, thick=0.02):
    """Framed cabinet door standing out from the front at y, its corners held by wooden pegs."""
    f, m = y - thick, y - thick * 0.45
    parts = [box(x0, x0 + frame, f, y, z0, z1, mat, 0.006), box(x1 - frame, x1, f, y, z0, z1, mat, 0.006),
             box(x0 + frame + 0.0008, x1 - frame - 0.0008, f + 0.001, y, z1 - frame, z1, mat, 0.004),
             box(x0 + frame + 0.0008, x1 - frame - 0.0008, f + 0.001, y, z0, z0 + frame, mat, 0.004),
             box(x0 + frame - 0.01, x1 - frame + 0.01, m, y + 0.004, z0 + frame - 0.01, z1 - frame + 0.01, inner or mat, 0.004),
             box(x0 + frame + 0.022, x1 - frame - 0.022, m - 0.007, m + 0.004, z0 + frame + 0.022, z1 - frame - 0.022, inner or mat, 0.0065)]
    for x in (x0 + frame * 0.5, x1 - frame * 0.5):
        parts += [cyl((x, f + 0.001, z), 0.0045, 0.0022, "wood_dark" if mat.startswith("wood") else mat, 0.001, 8, (90, 0, 0)) for z in (z0 + frame * 0.5, z1 - frame * 0.5)]
    return parts


def drawer(x0, x1, z0, z1, y, mat, handles=1, thick=0.02, kind="knob"):
    """Drawer front with a raised field, standing out from the front at y."""
    parts = [box(x0, x1, y - thick, y, z0, z1, mat, 0.008)]
    rim = min(0.026, (z1 - z0) * 0.22)
    # a routed line round the field: dark groove, then the raised middle
    parts += [box(x0 + rim - 0.005, x1 - rim + 0.005, y - thick - 0.0008, y - thick + 0.002, z0 + rim - 0.005, z1 - rim + 0.005, "wood_dark" if mat.startswith("wood") else "teal_dark" if mat == "teal" else mat, 0.0007),
              box(x0 + rim, x1 - rim, y - thick - 0.005, y - thick + 0.004, z0 + rim, z1 - rim, mat, 0.0045)]
    for k in range(handles):
        x = x0 + (x1 - x0) * (k + 1) / (handles + 1) if handles < 2 else x0 + (x1 - x0) * (0.22 + 0.56 * k)
        parts.append(knob(x, y - thick - 0.004, (z0 + z1) / 2) if kind == "knob" else pull(x, y - thick - 0.004, (z0 + z1) / 2))
    return parts


def planks(x0, x1, y0, y1, z0, z1, count, mats=("wood", "wood_light"), r=0.008, along="x"):
    """Board made of planks with small grooves and dark plugs over the screws; the top stays flat."""
    out = []
    a0, a1 = (y0, y1) if along == "x" else (x0, x1)
    step = (a1 - a0) / count
    for k in range(count):
        a, b = a0 + step * k + (0.0008 if k else 0), a0 + step * (k + 1) - (0.0008 if k < count - 1 else 0)
        area = (x0, x1, a, b) if along == "x" else (a, b, y0, y1)
        out.append(box(*area, z0, z1, mats[k % len(mats)], min(r, 0.005) if 0 < k < count - 1 else r))
        if k and r > 0.004:  # shallow dark seam, so small things do not tip into the groove
            seam = (x0 + r, x1 - r, a - r, a + r) if along == "x" else (a - r, a + r, y0 + r, y1 - r)
            out.append(box(*seam, (z0 + z1) / 2, z1 - 0.0015, "wood_dark", 0.001))
        if r > 0.006 and step > 0.05:
            c = (a + b) / 2
            for end in ((x0, x1) if along == "x" else (y0, y1)):
                e = end + math.copysign(0.05, (x0 + x1 if along == "x" else y0 + y1) / 2 - end)
                out.append(cyl((e, c, z1 - 0.003) if along == "x" else (c, e, z1 - 0.003), 0.0065, 0.0034, "wood_dark", 0.0006, 8))
    return out


def book(x, y0, z, w, h, d, mat, lean=0):
    """Standing book, spine to the front; x is its left side. Two boards, a round spine and real pages between them."""
    cx, cy, cz = x + w / 2, y0 + d / 2, z + h / 2
    mat = {"teal": "book_teal", "teal_dark": "book_night", "teal_light": "book_mint", "red": "book_red", "red_dark": "book_plum", "mustard": "book_gold", "mustard_dark": "book_rust", "cream": "book_cream", "wood_light": "book_rust"}.get(mat, mat)
    trim = "book_plum" if mat in ("book_cream", "book_gold") else "brass" if random.Random(x * 991).random() < 0.4 else "book_cream"
    t = min(0.004, w * 0.16)
    spine = [(w / 2 * math.cos(a), -0.007 * math.sin(a)) for a in [math.pi * k / 6 for k in range(7)]]
    ring = [(cx + p, y0 + 0.007 + q) for p, q in spine] + [(x, y0 + 0.012), (x + w, y0 + 0.012)]
    def block(x0, x1, a, b, c, e, m):
        return loft([[(x0, a, k), (x1, a, k), (x1, b, k), (x0, b, k)] for k in (c, e)], m)
    parts = [block(x, x + t, y0 + 0.009, y0 + d, z, z + h, mat), block(x + w - t, x + w, y0 + 0.009, y0 + d, z, z + h, mat),
             loft([[(p, q, a) for p, q in ring] for a in (z, z + h)], mat),
             block(x + t * 0.7, x + w - t * 0.7, y0 + 0.008, y0 + d - 0.006, z + 0.004, z + h - 0.005, "paper")]
    kind = int(x * 1733 + z * 77) % 4
    for p, tall in (((0.14, 0.006), (0.80, 0.006), (0.83, 0.003)) if kind < 2 else ((0.12, 0.03), (0.72, 0.004)) if kind == 2 else ((0.3, 0.003), (0.5, 0.003), (0.7, 0.003), (0.88, 0.003))):
        parts.append(loft([[(cx + (a - cx) * 1.02, b - 0.0009, c) for a, b in ring[:7]] + [(x, y0 + 0.010, c), (x + w, y0 + 0.010, c)] for c in (z + h * p, z + h * p + tall)], trim))
    if w > 0.036 and kind != 3:  # a title nobody can read
        parts += [block(cx - w * 0.16 + k * 0.007, cx - w * 0.16 + k * 0.007 + 0.0035, y0 - 0.0012, y0 + 0.004, z + h * 0.42, z + h * (0.62 + 0.04 * k), trim) for k in range(2)]
    if lean:
        for part in parts:
            turn = Euler((0, math.radians(lean), 0)).to_matrix()
            for v in part.data.vertices:
                v.co = turn @ (v.co - Vector((cx, cy, cz))) + Vector((cx, cy, cz))
    return parts


def towel(x0, x1, y, z, long, back=0.10, mats=("cream", "red", "cream")):
    """Dish towel folded over a bar at y, z."""
    parts, w = [], (x1 - x0) / 7
    path = [(y + 0.013, z - back), (y + 0.013, z - 0.004), (y + 0.008, z + 0.009), (y, z + 0.013), (y - 0.008, z + 0.009), (y - 0.013, z - 0.004), (y - 0.015, z - long * 0.5), (y - 0.017, z - long)]
    for k in range(7):
        rings = []
        for i, (a, c) in enumerate(path):
            wave = [0.0035 * math.sin(j * 1.7) * max(0, i - 4) / 3 for j in (k, k + 1)]
            way = Vector(path[min(i + 1, 7)]) - Vector(path[max(i - 1, 0)])
            oy, oz = -way.y / way.length * 0.003, way.x / way.length * 0.003
            xa, xb = x0 + w * k, x0 + w * (k + 1)
            rings.append([(xa, a + oy - wave[0], c + oz), (xb, a + oy - wave[1], c + oz), (xb, a - oy - wave[1], c - oz), (xa, a - oy - wave[0], c - oz)])
        parts.append(loft(rings, mats[k % len(mats)] if k in (1, 5) else mats[0]))
    return parts


def flat(items):
    out = []
    for item in items:
        out += flat(item) if isinstance(item, (list, tuple)) else [item]
    return out


def merge(items, name):
    """One object with clean soft edges and flat faces."""
    items = flat(items)
    for item in items:
        if "Shade" not in item.data.color_attributes:
            grain(item)
    obj = join(items, name)
    bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
    bpy.ops.object.shade_smooth_by_angle(angle=math.radians(50))
    fix = obj.modifiers.new("normals", "WEIGHTED_NORMAL")
    fix.keep_sharp = True
    bpy.ops.object.modifier_apply(modifier=fix.name)
    return obj


def shadows(objects, floor=True, reach=0.22, rays=28):
    """Bakes soft shade into corners and a little light onto worn edges, as vertex colours."""
    from mathutils.bvhtree import BVHTree
    points, faces = [], []
    for obj in objects:
        first = len(points)
        points += [obj.matrix_world @ v.co for v in obj.data.vertices]
        faces += [[first + i for i in p.vertices] for p in obj.data.polygons if not p.id_data.materials[p.material_index].name.startswith(("glow", "ember"))]
    if floor:
        n = len(points)
        points += [Vector((x, y, -0.002)) for x, y in ((-4, -4), (4, -4), (4, 4), (-4, 4))]
        faces.append([n, n + 1, n + 2, n + 3])
    tree = BVHTree.FromPolygons(points, faces)
    ways = []
    for i in range(rays):
        z = 1 - (i + 0.5) / rays
        r = math.sqrt(1 - z * z)
        ways.append(Vector((math.cos(i * 2.39996) * r, math.sin(i * 2.39996) * r, z)))
    for obj in objects:
        data = obj.data
        edge = [0.0] * len(data.vertices)
        for e in data.edges:
            a, b = e.vertices
            way = (data.vertices[b].co - data.vertices[a].co).normalized()
            for v, sign in ((a, 1), (b, -1)):
                edge[v] = max(edge[v], -data.vertices[v].normal.dot(way) * sign)
        shade = data.color_attributes["Shade"].data
        for i, vert in enumerate(data.vertices):
            out = vert.normal
            if out.length < 0.5:
                continue
            side = out.orthogonal().normalized()
            other = out.cross(side)
            at, light, total = obj.matrix_world @ vert.co + out * 0.002, 0.0, 0.0
            for way in ways:
                weight = 0.3 + way.z
                hit = tree.ray_cast(at, side * way.x + other * way.y + out * way.z, reach)
                light += weight * (1 if hit[0] is None else 0.75 * hit[3] / reach)
                total += weight
            open_air = min(1.0, light / total * 1.12)
            k = (0.34 + 0.6 * open_air ** 1.1) * (1 + 0.12 * edge[i] * open_air)
            tone = shade[i].color[0] * k
            shade[i].color = (tone, tone * (0.97 + 0.03 * open_air), tone * (0.95 + 0.05 * open_air), 1)
        data.color_attributes.active_color = data.color_attributes["Shade"]


def screw(x, y, z, r=0.006, mat="brass", rot=(90, 0, 0), turn=35):
    """Slotted screw head. rot (90, 0, 0) faces the front."""
    head = lathe([(r, 0), (r, r * 0.25), (r * 0.7, r * 0.55), (0, r * 0.65)], (x, y, z), mat, 10, rot)
    slot = box(-r * 0.75, r * 0.75, -r * 0.13, r * 0.13, r * 0.5, r * 0.72, "ink", 0.0002, rot=(0, 0, turn))
    for v in slot.data.vertices:
        v.co = place([v.co], (x, y, z), rot)[0]
    return [head, slot]


def hinge(x, z, y, side, h=0.05, mat="brass"):
    """Little butt hinge on the edge of a cabinet door; side -1 has the door to its right."""
    return [box(x - 0.004, x + 0.004, y - 0.004, y + 0.003, z - h / 2, z + h / 2, mat, 0.002), cyl((x, y - 0.004, z - h / 2 - 0.004), 0.0042, h + 0.008, mat, 0.002, 8),
            box(min(x, x - side * 0.02), max(x, x - side * 0.02), y - 0.0025, y + 0.002, z - h * 0.42, z + h * 0.42, mat, 0.001)] + screw(x - side * 0.013, y - 0.0025, z + h * 0.24, 0.003, mat) + screw(x - side * 0.013, y - 0.0025, z - h * 0.24, 0.003, mat, turn=100)


def note(x0, x1, z0, z1, y, mat="paper", lines=0, tape=None, rot=0):
    """A bit of paper on a front, with scribbled lines."""
    parts = [box(x0, x1, y - 0.0016, y + 0.001, z0, z1, mat, 0.0008)]
    wide, high = x1 - x0, z1 - z0
    for k in range(lines):
        z = z1 - high * (k + 1) / (lines + 1)
        parts.append(rope([(x0 + wide * 0.12 + wide * (0.62 + 0.12 * math.sin(k * 5)) * i / 10, y - 0.002, z + high * 0.02 * math.sin(i * 2.1 + k)) for i in range(11)], min(0.0012, high * 0.012), "ink", 4))
    if tape:
        parts.append(box((x0 + x1) / 2 - 0.016, (x0 + x1) / 2 + 0.016, y - 0.0028, y, z1 - 0.007, z1 + 0.009, tape, 0.0006))
    if rot:
        mid = Vector(((x0 + x1) / 2, y, (z0 + z1) / 2))
        turn = Euler((0, math.radians(rot), 0)).to_matrix()
        for part in parts:
            for v in part.data.vertices:
                v.co = turn @ (v.co - mid) + mid
    return parts


def words(text, x, y, z, high, mat="ink", rot=(90, 0, 0)):
    """Raised letters; rot (90, 0, 0) faces the front."""
    bpy.ops.object.text_add(location=(x, y, z))
    obj = bpy.context.object
    obj.data.body, obj.data.size, obj.data.extrude, obj.data.resolution_u = text, high * 1.4, 0.0006, 1
    obj.data.align_x = obj.data.align_y = "CENTER"
    obj.data.offset = high * 0.02
    obj.rotation_euler = [math.radians(a) for a in rot]
    bpy.ops.object.convert(target="MESH")
    obj = bpy.context.object
    bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
    obj.data.materials.clear()
    obj.data.materials.append(M(mat))
    return obj


def bounds(objects):
    pts = [o.matrix_world @ v.co for o in objects for v in o.data.vertices]
    return [min(p[i] for p in pts) for i in range(3)], [max(p[i] for p in pts) for i in range(3)]


def _shoot(size, path, angle):
    scene = bpy.context.scene
    scene.render.engine = "BLENDER_EEVEE"
    scene.view_settings.view_transform = "Standard"
    world = bpy.data.worlds.new("preview")
    scene.world = world
    world.use_nodes = True
    for node in world.node_tree.nodes:
        if node.type == "BACKGROUND":
            node.inputs[0].default_value = (0.32, 0.36, 0.45, 1)
            node.inputs[1].default_value = 0.8
    lo, hi = size
    mid = Vector([(a + b) / 2 for a, b in zip(lo, hi)])
    reach = (Vector(hi) - Vector(lo)).length
    a = math.radians(angle)
    cam = bpy.data.objects.new("cam", bpy.data.cameras.new("cam"))
    cam.data.lens = 60
    cam.location = mid + Vector((math.sin(a), -math.cos(a), 0.55)).normalized() * reach * 1.75
    cam.rotation_euler = (mid - cam.location).to_track_quat("-Z", "Y").to_euler()
    scene.collection.objects.link(cam)
    scene.camera = cam
    for turn, energy, color in (((50, 0, 35), 3.2, (1, .92, .8)), ((60, 0, -60), 1.0, (.7, .82, 1))):
        sun = bpy.data.objects.new("sun", bpy.data.lights.new("sun", "SUN"))
        sun.data.energy, sun.data.color, sun.data.angle = energy, color, 0.1
        sun.rotation_euler = [math.radians(t) for t in turn]
        scene.collection.objects.link(sun)
    scene.render.resolution_x = scene.render.resolution_y = 520
    scene.render.filepath = path
    bpy.ops.render.render(write_still=True)


def run(pieces, angle=28, columns=3):
    """pieces: name -> (width, height, depth, build). build returns parts, or a dict of node name -> (parts, pivot)."""
    out, picture = sys.argv[sys.argv.index("--") + 1:][:2]
    wanted = os.path.splitext(os.path.basename(out))[0]
    names = [wanted] if wanted in pieces else list(pieces)
    shots = []
    for name in names:
        width, height, depth, build = pieces[name][:4]
        origin = pieces[name][4] if len(pieces[name]) > 4 else "floor"
        reset()
        random.seed(name)
        made = build()
        if not isinstance(made, dict):
            made = {name: (made, None)}
        objects = {node: merge(parts, node) for node, (parts, _) in made.items()}
        # Stretch the last few millimeters in x and y, so the outer size is exact.
        core = [o for n, o in objects.items() if n != "Tap"]
        lo, hi = bounds(core)
        sx, sy = width / (hi[0] - lo[0]), depth / (hi[1] - lo[1])
        cx, cy = (hi[0] + lo[0]) / 2, (hi[1] + lo[1]) / 2
        home = (width / 2 if origin == "hinge" else 0)
        for obj in objects.values():
            for v in obj.data.vertices:
                v.co.x, v.co.y = (v.co.x - cx) * sx + home, (v.co.y - cy) * sy
        floor = -height / 2 if origin == "center" else 0
        for node, (_, at) in made.items():
            if at:
                pivot(objects[node], ((at[0] - cx) * sx + home, (at[1] - cy) * sy, at[2]))
        note = "" if abs(sx - 1) < 0.035 and abs(sy - 1) < 0.035 and abs(lo[2] - floor) < 0.002 and abs(hi[2] - floor - height) < 0.004 else "  <-- LOOK, line "
        print("SIZE line  %-18s stretch %.3f %.3f  z %.3f..%.3f of %.2f%s" % (name, sx, sy, lo[2], hi[2], height, note))
        shadows(list(objects.values()), origin != "center")
        path = os.path.join(os.path.dirname(out), name + ".glb")
        bpy.ops.export_scene.gltf(filepath=path, export_format="GLB", export_yup=True, export_apply=True, export_vertex_color="ACTIVE", export_all_vertex_colors=False)
        print("SAVED", name, "triangles", sum(len(p.vertices) - 2 for o in objects.values() for p in o.data.polygons))
        shot = "%s_%s.png" % (os.path.splitext(picture)[0], name)
        _shoot(bounds(list(objects.values())), shot, angle)
        shots.append(shot)
    if len(shots) == 1:
        os.replace(shots[0], picture)
        return
    columns = min(columns, len(shots))
    size = 520
    rows = (len(shots) + columns - 1) // columns
    sheet = np.zeros((rows * size, columns * size, 4), np.float32)
    sheet[..., 3] = 1
    for k, shot in enumerate(shots):
        image = bpy.data.images.load(shot)
        pixels = np.empty(size * size * 4, np.float32)
        image.pixels.foreach_get(pixels)
        r, c = rows - 1 - k // columns, k % columns
        sheet[r * size:(r + 1) * size, c * size:(c + 1) * size] = pixels.reshape(size, size, 4)
        os.remove(shot)
    image = bpy.data.images.new("sheet", columns * size, rows * size)
    image.pixels.foreach_set(sheet.ravel())
    image.filepath_raw, image.file_format = picture, "PNG"
    image.save()


def carcass(x0, x1, y0, y1, z0, z1, mat, inner=None, frame=0.05):
    """Cabinet body whose sides are real frames with a sunken panel, instead of one block."""
    parts = [box(x0 + 0.009, x1 - 0.009, y0, y1, z0, z1, mat, 0.006)]
    for s, x in ((-1, x0), (1, x1)):
        a, b = sorted((x, x - s * 0.02))
        parts += [box(a, b, y0, y0 + frame, z0, z1, mat, 0.005), box(a, b, y1 - frame, y1, z0, z1, mat, 0.005)]
        parts += [box(a, b, y0 + frame + 0.0008, y1 - frame - 0.0008, z, z + frame, mat, 0.005) for z in (z0, z1 - frame)]
        a, b = sorted((x - s * 0.004, x - s * 0.02))
        parts.append(box(a, b, y0 + frame + 0.016, y1 - frame - 0.016, z0 + frame + 0.016, z1 - frame - 0.016, inner or mat, 0.0055))
        parts += [cyl((x - s * 0.001, y, z), 0.0045, 0.0022, "wood_dark", 0.001, 8, (0, s * 90, 0)) for y in (y0 + frame / 2, y1 - frame / 2) for z in (z0 + frame / 2, z1 - frame / 2)]
    return parts
