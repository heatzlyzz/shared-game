"""Colors and building blocks shared by street.py (houses) and street_props.py (everything around them)."""
import random

import bmesh

from mathutils import Matrix, Vector

from clay import *

COLORS = {
    # Names decide the surface: see RULES and OUTSIDE in world/textures/textures.gd (Clay = plaster, Trim = paint, Door = wood).
    "ClayCream": ((0.95, 0.87, 0.7), 0.85), "BrickPink": ((0.86, 0.45, 0.42), 0.85), "ClayLilac": ((0.62, 0.5, 0.82), 0.85), "StoneLight": ((0.82, 0.77, 0.7), 0.9), "Feather": ((0.95, 0.94, 0.9), 0.85), "CarBlue": ((0.2, 0.5, 0.62), 0.3), "Glass": ((0.08, 0.12, 0.2), 0.08), "Steel": ((0.6, 0.64, 0.68), 0.4),
    "TrimWhite": ((0.95, 0.94, 0.9), 0.6), "TrimRed": ((0.82, 0.2, 0.17), 0.6), "TrimBlue": ((0.2, 0.36, 0.62), 0.6), "TrimGreen": ((0.16, 0.42, 0.32), 0.6), "TrimBrown": ((0.42, 0.25, 0.15), 0.7),
    "DoorTeal": ((0.12, 0.52, 0.52), 0.6), "DoorMustard": ((0.93, 0.65, 0.17), 0.6), "DoorRed": ((0.82, 0.19, 0.16), 0.6), "DoorBlue": ((0.17, 0.33, 0.66), 0.6), "DoorPurple": ((0.42, 0.2, 0.56), 0.6),
    "Cream": ((0.93, 0.87, 0.74), 0.85), "Trim": ((0.96, 0.94, 0.88), 0.6), "Wood": ((0.45, 0.27, 0.15), 0.8), "Stone": ((0.55, 0.54, 0.55), 0.95),
    "Brick": ((0.63, 0.27, 0.2), 0.9), "Teal": ((0.18, 0.5, 0.5), 0.6), "Mustard": ((0.88, 0.63, 0.18), 0.7), "RedPaint": ((0.76, 0.18, 0.16), 0.6),
    "Pink": ((0.93, 0.6, 0.66), 0.8), "Lilac": ((0.6, 0.5, 0.78), 0.8), "Mint": ((0.62, 0.82, 0.7), 0.8), "White": ((0.94, 0.94, 0.92), 0.7),
    "ClayRoofRed": ((0.58, 0.2, 0.15), 0.85), "ClayRoofBlue": ((0.2, 0.28, 0.45), 0.8), "ClayRoofGreen": ((0.17, 0.36, 0.28), 0.8), "ClayRoofPurple": ((0.33, 0.2, 0.42), 0.8),
    "ClayRoofRed2": ((0.7, 0.3, 0.19), 0.85), "ClayRoofBlue2": ((0.28, 0.38, 0.58), 0.8), "ClayRoofGreen2": ((0.25, 0.46, 0.34), 0.8), "ClayRoofPurple2": ((0.44, 0.28, 0.55), 0.8),
    "Iron": ((0.09, 0.1, 0.12), 0.45), "Gold": ((1, 0.76, 0.25), 0.3, 0.6), "Leaf": ((0.2, 0.42, 0.2), 0.95), "LeafDark": ((0.1, 0.27, 0.17), 0.95),
    "LeafLight": ((0.45, 0.64, 0.26), 0.9), "PineLight": ((0.17, 0.4, 0.27), 0.95),
    "Bark": ((0.33, 0.21, 0.14), 0.95), "Rubber": ((0.07, 0.07, 0.08), 0.8), "Water": ((0.25, 0.55, 0.75), 0.08), "Petal": ((0.95, 0.4, 0.45), 0.7),
    "Orange": ((0.97, 0.55, 0.15), 0.6), "Violet": ((0.62, 0.42, 0.9), 0.7), "Zinc": ((0.56, 0.6, 0.64), 0.4, 0.55), "Cardboard": ((0.74, 0.55, 0.35), 0.9),
    "Rope": ((0.8, 0.68, 0.46), 0.95), "Fur": ((0.47, 0.46, 0.5), 0.95), "FurDark": ((0.13, 0.12, 0.15), 0.95), "Ginger": ((0.9, 0.52, 0.2), 0.95), "Owl": ((0.5, 0.36, 0.24), 0.95),
    "Skin": ((0.96, 0.75, 0.6), 0.7), "SignBlue": ((0.1, 0.3, 0.7), 0.4), "Sky": ((0.42, 0.66, 0.9), 0.8), "Soil": ((0.2, 0.13, 0.09), 1.0),
    "ClothRed": ((0.82, 0.22, 0.2), 0.95), "ClothWhite": ((0.95, 0.93, 0.88), 0.95), "ClothBlue": ((0.42, 0.6, 0.9), 0.95),
    "WindowGlow": ((1, 0.74, 0.36), 0.4, 0, 1.1), "LampGlow": ((1, 0.85, 0.55), 0.4, 0, 5), "WindowDark": ((0.13, 0.18, 0.3), 0.1), "EyeGlow": ((1, 0.86, 0.4), 0.2, 0, 1.2),
    "WindowRoom": ((1, 0.74, 0.36), 0.2, 0, 1.0), "PaperCream": ((0.95, 0.9, 0.76), 0.95), "PaperPink": ((0.95, 0.66, 0.62), 0.95), "PaperBlue": ((0.68, 0.8, 0.92), 0.95), "BirchBark": ((0.86, 0.85, 0.8), 0.9),
    "LeafPink": ((0.93, 0.56, 0.68), 0.95), "LeafPale": ((0.98, 0.78, 0.84), 0.95), "LeafGold": ((0.82, 0.66, 0.22), 0.95), "LeafBlue": ((0.13, 0.36, 0.34), 0.95), "Crust": ((0.8, 0.48, 0.2), 0.85), "CrustPale": ((0.95, 0.74, 0.42), 0.85),
    "Pickle": ((0.36, 0.55, 0.16), 0.45), "Plastic Yellow": ((1.0, 0.8, 0.12), 0.35), "BrickDark": ((0.46, 0.2, 0.17), 0.9), "BrickPale": ((0.95, 0.6, 0.5), 0.9), "ClothPillow": ((0.93, 0.9, 1.0), 0.95), "Ghost Paint": ((0.93, 0.85, 0.7), 1.0), "Ghost Ink": ((0.27, 0.16, 0.2), 1.0),
    # Things seen against the light of a window.
    "CurtainRed": ((0.78, 0.33, 0.22), 0.9, 0, 0.26), "CurtainCream": ((1.0, 0.8, 0.52), 0.9, 0, 0.8), "CurtainGreen": ((0.55, 0.62, 0.38), 0.9, 0, 0.26), "CurtainBlue": ((0.4, 0.52, 0.72), 0.9, 0, 0.26),
    "CurtainPurple": ((0.72, 0.42, 0.6), 0.9, 0, 0.26), "Shadowy": ((0.42, 0.22, 0.1), 0.9, 0, 0.25),
}
rng = random.Random(5)


def M(name):
    return material(name, *COLORS[name])


# Beginning of a material's name -> its surface in the street, as in OUTSIDE and RULES of world/textures/textures.gd.
SURFACES = [("cream", "siding"), ("pink", "siding"), ("mint", "siding"), ("lilac", "siding"), ("white", "siding"), ("teal", "painted"), ("mustard", "painted"), ("red", "painted"), ("sky", "painted"),
            ("snow", "plaster"), ("roof", "shingles"), ("brick", "brick"), ("wood", "wood"), ("bark", "bark"), ("door", "wood"), ("stone", "concrete"), ("soil", "soil"), ("clay", "plaster"),
            ("iron", "steel"), ("gold", "steel"), ("steel", "steel"), ("trim", "painted")]
ALIVE = ("Bulb", "Window", "Leaf", "Pine", "Ice", "Lamp", "Eye", "Curtain", "Shadowy", "Glass", "Water")


def gather(obj):
    """Paints the colors into the corners, so that a detailed model needs one material per surface ("Many wood") instead of forty."""
    paint = obj.data.color_attributes.new("Color", "FLOAT_COLOR", "CORNER")
    old, new, slot = list(obj.data.materials), [], []
    for mat in old:
        color, rough, metal, glow, *_ = (*COLORS[mat.name], 0, 0)
        name = mat.name
        if not name.startswith(ALIVE):
            name = "Many " + next((s for start, s in SURFACES if name.lower().startswith(start)), "metal" if metal > 0.25 else "plain")
        if name not in new:
            new.append(name)
        slot.append((new.index(name), (*[c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4 for c in color], 1.0)))
    into = [slot[p.material_index] for p in obj.data.polygons]
    obj.data.materials.clear()
    for name in new:
        if name.startswith("Many "):
            mat = material(name, (1, 1, 1), 0.4 if name == "Many metal" else 0.7, 0.55 if name == "Many metal" else 0.0)
            tree = mat.node_tree
            corner = tree.nodes.new("ShaderNodeVertexColor")
            corner.layer_name = "Color"
            tree.links.new(corner.outputs[0], next(n for n in tree.nodes if n.type == "BSDF_PRINCIPLED").inputs["Base Color"])
        else:
            mat = M(name)
        obj.data.materials.append(mat)
    for poly, (index, color) in zip(obj.data.polygons, into):
        poly.material_index = index
        for corner in poly.loop_indices:
            paint.data[corner].color = color
    return obj


def block(at, size, mat, bevel=0.03, turn=(0, 0, 0)):
    bpy.ops.mesh.primitive_cube_add(size=1, location=at)
    obj = bpy.context.object
    obj.scale = size
    obj.rotation_euler = [math.radians(a) for a in turn]
    bpy.ops.object.transform_apply(location=False, rotation=True, scale=True)
    if bevel:
        mod = obj.modifiers.new("b", "BEVEL")
        mod.width = min(bevel, min(size) * 0.45)
        mod.segments = 2 if min(size) > 0.2 else 1
        bpy.ops.object.modifier_apply(modifier="b")
    obj.data.materials.append(M(mat))
    bpy.ops.object.shade_auto_smooth()
    return obj


def pane(x, y, z, w, h, seed=None, kind=0):
    """Window glass with a room behind it, drawn by window_room.gdshader: UVMap holds meters from the middle, Room (seed, kind).
    Kind 0 is a home, 1 a shop, 2 a dark room."""
    seed = rng.random() if seed is None else seed
    obj = solid([(x + a * w / 2, y, z + b * h / 2) for a, b in ((-1, -1), (1, -1), (1, 1), (-1, 1))], [(0, 1, 2, 3)], "WindowRoom", smooth=False)
    for name, spots in (("UVMap", [(a * w / 2, 1 - b * h / 2) for a, b in ((-1, -1), (1, -1), (1, 1), (-1, 1))]), ("Room", [(seed, 1 - kind)] * 4)):
        layer = obj.data.uv_layers.new(name=name)
        for loop, spot in zip(layer.data, spots):
            loop.uv = spot
    return obj


def drum(at, radius, height, mat, top=None, sides=32):
    bpy.ops.mesh.primitive_cone_add(vertices=sides, radius1=radius, radius2=radius if top is None else top, depth=height,
                                    location=(at[0], at[1], at[2] + height / 2))
    obj = bpy.context.object
    obj.data.materials.append(M(mat))
    bpy.ops.object.shade_auto_smooth()
    return obj


def solid(verts, faces, mat, smooth=True, outward=False):
    """Any shape from points and faces; mat may be a list with one name per face."""
    mesh = bpy.data.meshes.new("solid")
    mesh.from_pydata(verts, [], faces)
    if outward:
        bm = bmesh.new()
        bm.from_mesh(mesh)
        bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
        bm.to_mesh(mesh)
        bm.free()
    obj = bpy.data.objects.new("solid", mesh)
    bpy.context.collection.objects.link(obj)
    names = [mat] if isinstance(mat, str) else sorted(set(mat))
    for name in names:
        mesh.materials.append(M(name))
    if not isinstance(mat, str):
        for face, name in zip(mesh.polygons, mat):
            face.material_index = names.index(name)
    if smooth:
        select(obj)
        bpy.ops.object.shade_auto_smooth()
    return obj


def lathe(at, profile, mat, sides=28):
    """Spins (radius, height) points around the vertical axis."""
    verts = [(at[0] + r * math.cos(math.tau * i / sides), at[1] + r * math.sin(math.tau * i / sides), at[2] + h) for r, h in profile for i in range(sides)]
    faces = [(k * sides + i, k * sides + (i + 1) % sides, (k + 1) * sides + (i + 1) % sides, (k + 1) * sides + i) for k in range(len(profile) - 1) for i in range(sides)]
    return solid(verts, faces, mat, outward=True)


def plate(at, outline, depth, mat, turn=(0, 0, 0)):
    """Flat cut-out standing up (outline in x and z), `depth` thick along y."""
    n = len(outline)
    verts = [(x, -depth / 2, z) for x, z in outline] + [(x, depth / 2, z) for x, z in outline]
    faces = [tuple(range(n)), tuple(range(2 * n - 1, n - 1, -1))] + [(i + n, (i + 1) % n + n, (i + 1) % n, i) for i in range(n)]
    obj = solid(verts, faces, mat, outward=True)
    obj.location = at
    obj.rotation_euler = [math.radians(a) for a in turn]
    return obj


def arc(radius, start, end, steps=12, squash=1.0):
    return [(math.cos(math.radians(start + (end - start) * i / steps)) * radius, math.sin(math.radians(start + (end - start) * i / steps)) * radius * squash) for i in range(steps + 1)]


def leaves(targets, count, size, mats=("Leaf", "LeafLight"), lift=0.02):
    """Little folded leaves all over the given shapes, so round bushes get a leafy edge."""
    verts, faces, names = [], [], []
    spots = []
    for obj in targets:
        for face in obj.data.polygons:
            spots.append((face.area, obj.matrix_world @ face.center, (obj.matrix_world.to_3x3() @ face.normal).normalized()))
    total = [s[0] for s in spots]
    for _, at, normal in rng.choices(spots, total, k=count):
        side = normal.cross(Vector((rng.uniform(-1, 1), rng.uniform(-1, 1), rng.uniform(-1, 1)))).normalized()
        along = (side + normal * rng.uniform(0.25, 0.9)).normalized()
        across = along.cross(normal).normalized()
        k = size * rng.uniform(0.7, 1.3)
        base = at + normal * lift + side * rng.uniform(-1, 1) * size
        n = len(verts)
        verts += [base, base + along * k * 0.5 + across * k * 0.3 + normal * k * 0.12, base + along * k, base + along * k * 0.5 - across * k * 0.3 + normal * k * 0.12]
        for face in ((0, 1, 2), (0, 2, 3)):
            faces.append(tuple(n + i for i in face))
        names += [rng.choice(mats)] * 2
    return [solid(verts, faces, names, smooth=False)]


def blossoms(spots, size=0.07, mats=("Petal", "Mustard", "Feather")):
    """Five-petal flowers at (position, direction) spots."""
    verts, faces, names = [], [], []
    for at, out in spots:
        out = Vector(out).normalized()
        a = out.cross(Vector((0.3, 0.2, 1.0))).normalized()
        b = out.cross(a)
        k = size * rng.uniform(0.8, 1.2)
        mat = rng.choice(mats)
        n = len(verts)
        at = Vector(at)
        verts.append(at)
        for i in range(10):
            angle = math.tau * i / 10
            r = k if i % 2 == 0 else k * 0.52
            verts.append(at + (a * math.cos(angle) + b * math.sin(angle)) * r + out * k * (0.3 if i % 2 == 0 else 0.16))
        for i in range(10):
            faces.append((n, n + 1 + i, n + 1 + (i + 1) % 10))
            names.append(mat)
        n = len(verts)
        verts += [at + a * k * 0.22 + out * k * 0.2, at + b * k * 0.22 + out * k * 0.2, at - a * k * 0.22 + out * k * 0.2, at - b * k * 0.22 + out * k * 0.2, at + out * k * 0.36]
        for i in range(4):
            faces.append((n + i, n + (i + 1) % 4, n + 4))
            names.append("Orange" if mat != "Mustard" else "Wood")
    return [solid(verts, faces, names, smooth=False)]


def flower_heap(at, size, count, blossom=0.07, mats=("Petal", "Mustard", "Feather")):
    """Low cushion of leaves with flowers on top."""
    w, d, h = size
    n = max(2, round(w / max(d, 0.12)))
    green = [ball((at[0] - w / 2 + (i + 0.5) * w / n, at[1], at[2] + rng.uniform(0, h * 0.2)), (w / n * 0.72, d * 0.55, h * 0.6), M("LeafDark"), detail=8) for i in range(n)]
    spots = [((at[0] + rng.uniform(-0.47, 0.47) * w, at[1] + rng.uniform(-0.45, 0.3) * d, at[2] + h * rng.uniform(0.45, 0.75)), (rng.uniform(-0.4, 0.4), rng.uniform(-1.0, -0.1), 0.8)) for _ in range(count)]
    return green + leaves(green, count * 8, blossom * 1.35) + blossoms(spots, blossom, mats)


def goose(at=(0, 0, 0), k=1.0, mat="Feather", turn=0.0, brows=True, asleep=False):
    """Stands on `at`, faces -Y. The brows say all you need to know about it."""
    beak = "Orange" if mat != "Gold" else mat
    if asleep:
        neck = [tube([(0, -0.2, 0.3), (0, -0.3, 0.5), (0.08, -0.1, 0.56), (0.12, 0.1, 0.45)], [0.09, 0.07, 0.07, 0.07]), ball((0.13, 0.12, 0.45), (0.08, 0.11, 0.08))]
        out = [melt([ball((0, 0.05, 0.2), (0.25, 0.4, 0.2)), ball((0, 0.44, 0.27), (0.08, 0.13, 0.07))] + neck, M(mat), 0.022, 4, 0.5)]
        out += [ball((s * 0.19, 0.12, 0.24), (0.08, 0.3, 0.14), M(mat), (0, s * -12, 0), 14) for s in (-1, 1)]
    else:
        out = [melt([ball((0, 0.1, 0.38), (0.21, 0.33, 0.21)), ball((0, 0.45, 0.5), (0.09, 0.16, 0.07), rotation=(28, 0, 0)), tube([(0, -0.12, 0.45), (0, -0.23, 0.72), (0, -0.18, 0.97)], [0.115, 0.065, 0.068]),
                     ball((0, -0.2, 1.01), (0.085, 0.115, 0.088))], M(mat), 0.022, 4, 0.5)]
        out += [ball((s * 0.19, 0.16, 0.42), (0.06, 0.28, 0.15), M(mat), (-14, s * -8, 0), 14) for s in (-1, 1)]
        out += [ball((0, -0.35, 0.985), (0.045, 0.1, 0.03), M(beak), detail=12), ball((0, -0.33, 0.965), (0.035, 0.07, 0.022), M(beak), detail=10)]
        for s in (-1, 1):
            out += [ball((s * 0.066, -0.265, 1.045), 0.02, M("Iron"), detail=8), tube([(s * 0.09, 0.08, 0.22), (s * 0.09, 0.06, 0.04)], [0.022, 0.02], M(beak), 8),
                    solid([(s * 0.09, 0.1, 0.03), (s * 0.09 - 0.07, -0.08, 0.012), (s * 0.09, -0.11, 0.02), (s * 0.09 + 0.07, -0.08, 0.012)], [(0, 1, 2, 3), (3, 2, 1, 0)], beak)]
            if brows:
                out.append(block((s * 0.06, -0.285, 1.083), (0.06, 0.02, 0.014), "Iron" if mat != "Gold" else mat, 0, (0, s * -28, 0)))
    obj = join(out)
    pivot(obj, (0, 0, 0))
    obj.scale = (k, k, k)
    obj.rotation_euler.z = math.radians(turn)
    obj.location = at
    select(obj)
    bpy.ops.object.transform_apply()
    return [obj]
