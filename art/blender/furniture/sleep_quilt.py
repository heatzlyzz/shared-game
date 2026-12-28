"""The blanket over whoever sleeps in the bed. Blender drops a real cloth over a simple body, so it folds by itself.
Shapes: asleep (basis), "Up" when they sit up, "Empty" when they left, and "Breath"."""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import furn
from furn import *

WIDE, LONG, STEP = 88, 57, 0.025
LEFT, FOOT = -1.12, -0.985
# Stretch, bending, damping and friction of the cloth. The name of the picture can pick another set to try.
KINDS = {"a": (40, 12, 4.0, 8), "b": (60, 40, 6.0, 30), "c": (60, 40, 10.0, 60)}
MID, AXIS, FEET = -0.38, 0.74, -0.79  # where the sleeper lies, see Sleeper.PLACE
HIP = FEET + 0.62
COLORS = ["teal", "cream", "mustard", "sky", "red", "cream", "teal_light", "mustard"]
SETTLED, SAT, STILL, GONE, END = 70, 95, 120, 123, 160


KIND = KINDS.get(sys.argv[-3][-5:-4] if sys.argv[-3][-6:-5] == "_" else "b", KINDS["b"])


def solid_for_cloth(obj, outer=0.012):
    obj.modifiers.new("hit", "COLLISION")
    obj.collision.thickness_outer = outer
    obj.collision.cloth_friction = KIND[3]
    return obj


def blob(x, up, front, size):
    """Part of the body. "up" is the height when standing, "front" is towards the nose."""
    bpy.ops.mesh.primitive_uv_sphere_add(segments=20, ring_count=12, location=(MID + x, FEET + up, AXIS + front))
    obj = bpy.context.object
    obj.scale = (size[0], size[1], size[2])
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    return solid_for_cloth(obj)


def simulate():
    scene = bpy.context.scene
    scene.frame_start, scene.frame_end = 1, END
    bpy.ops.mesh.primitive_cube_add(size=1, location=(0, 0, 0.48))
    mattress = bpy.context.object
    mattress.scale = (1.70, 1.98, 0.37)
    bpy.ops.object.transform_apply(scale=True)
    soft = mattress.modifiers.new("round", "BEVEL")
    soft.width, soft.segments = 0.06, 4
    bpy.ops.object.modifier_apply(modifier="round")
    solid_for_cloth(mattress)
    top = [blob(0, 0.80, 0.02, (0.27, 0.24, 0.25)), blob(0, 1.0, 0.0, (0.22, 0.2, 0.19)), blob(-0.27, 0.98, -0.03, (0.09, 0.2, 0.09)), blob(0.27, 0.98, -0.03, (0.09, 0.18, 0.09)), blob(0, 1.42, 0.0, (0.2, 0.2, 0.2))]
    legs = [blob(0, 0.6, 0.0, (0.24, 0.16, 0.2))]
    for s in (-1, 1):
        legs += [blob(s * 0.12, 0.42, -0.01, (0.12, 0.24, 0.13)), blob(s * 0.12, 0.2, -0.02, (0.1, 0.22, 0.115)), blob(s * 0.13, 0.06, 0.09, (0.085, 0.075, 0.17))]
    hinge = bpy.data.objects.new("hinge", None)
    scene.collection.objects.link(hinge)
    hinge.location = (0, HIP, AXIS)
    bpy.context.view_layer.update()
    for obj in top:
        obj.parent = hinge
        obj.matrix_parent_inverse = hinge.matrix_world.inverted()
    for frame, bend in ((1, 0), (SETTLED, 0), (SAT, 1.15), (STILL, 1.15)):
        hinge.rotation_euler.x = bend
        hinge.keyframe_insert("rotation_euler", frame=frame)
    for obj in legs + [hinge]:
        base = obj.location.z
        for frame, down in ((1, 0), (STILL, 0), (GONE, 2.5)):
            obj.location.z = base - down
            obj.keyframe_insert("location", frame=frame)
    verts = [(LEFT + i * STEP, FOOT + j * STEP, 1.075) for j in range(LONG + 1) for i in range(WIDE + 1)]
    w = WIDE + 1
    cloth = mesh(verts, [(j * w + i, j * w + i + 1, (j + 1) * w + i + 1, (j + 1) * w + i) for j in range(LONG) for i in range(WIDE)], "teal", fix=False)
    sim = cloth.modifiers.new("cloth", "CLOTH")
    s = sim.settings
    stretch, bend, damp, _ = KIND
    s.quality, s.mass, s.air_damping = 8, 0.5, damp
    s.tension_stiffness = s.compression_stiffness = stretch
    s.shear_stiffness, s.bending_stiffness = stretch / 3, bend
    s.bending_damping = 2.0
    s.tension_damping = s.compression_damping = 12
    sim.collision_settings.collision_quality = 3
    sim.collision_settings.distance_min = 0.012
    sim.collision_settings.use_self_collision = False
    sim.point_cache.frame_start, sim.point_cache.frame_end = 1, END
    found = {}
    for frame in range(1, END + 1):
        scene.frame_set(frame)
        if frame in (SETTLED, STILL, END):
            shape = cloth.evaluated_get(bpy.context.evaluated_depsgraph_get()).data
            found[frame] = [v.co.copy() for v in shape.vertices]
            print("line  top edge", " ".join("%.2f/%.2f" % (found[frame][LONG * w + i].y, found[frame][LONG * w + i].z) for i in range(10, WIDE, 9)))
            print("line  frame", frame, "highest %.3f" % max(v.z for v in found[frame]))
    for obj in top + legs + [hinge, mattress, cloth]:
        bpy.data.objects.remove(obj)
    return found[SETTLED], found[STILL], found[END]


def thick(flat):
    """A padded blanket out of one flat cloth: the top bulges in every patch, and the hem is round."""
    w = WIDE + 1
    grid = np.array([tuple(v) for v in flat]).reshape(LONG + 1, w, 3)
    for _ in range(3):  # irons out the smallest creases
        soft = grid.copy()
        soft[1:-1, 1:-1] = grid[1:-1, 1:-1] * 0.5 + (grid[:-2, 1:-1] + grid[2:, 1:-1] + grid[1:-1, :-2] + grid[1:-1, 2:]) * 0.125
        grid = soft
    normal = np.cross(np.gradient(grid, axis=1), np.gradient(grid, axis=0))
    normal /= np.maximum(np.linalg.norm(normal, axis=2, keepdims=True), 1e-6)
    i, j = np.meshgrid(np.arange(w), np.arange(LONG + 1))
    puff = np.abs(np.sin(i / 8 * np.pi) * np.sin(j / 8 * np.pi)) ** 0.45
    rim = np.minimum(np.minimum(i, WIDE - i), np.minimum(j, LONG - j)) == 0
    top = grid + normal * np.where(rim, 0.006, 0.010 + 0.016 * puff)[..., None]
    under = grid - normal * np.where(rim, 0.006, 0.010)[..., None]
    return [Vector(p) for p in top.reshape(-1, 3)] + [Vector(p) for p in under.reshape(-1, 3)], grid, normal


def build():
    asleep, up, empty = (thick(shape) for shape in simulate())
    w, base = WIDE + 1, (WIDE + 1) * (LONG + 1)
    faces, tags = [], []
    for j in range(LONG):
        for i in range(WIDE):
            a = j * w + i
            pi, pj = i // 8, j // 8
            seam = i % 8 in (0, 7) and False
            faces += [(a, a + 1, a + 1 + w, a + w), (base + a, base + a + w, base + a + 1 + w, base + a + 1)]
            # The last rows are the sheet, folded back over the blanket.
            tags += ["white" if j >= LONG - 5 else COLORS[(pi * 3 + pj * 5 + pi * pj % 3) % len(COLORS)], "cream"]
    rim = list(range(w)) + [j * w + WIDE for j in range(1, LONG + 1)] + [LONG * w + i for i in range(WIDE - 1, -1, -1)] + [j * w for j in range(LONG - 1, 0, -1)]
    for a, b in zip(rim, rim[1:] + rim[:1]):
        faces.append((a, base + a, base + b, b))
        tags.append("red" if a < LONG * w - 5 * w else "white")
    obj = mesh(asleep[0], faces, "teal", fix=False)
    names = ["teal"]
    for tag in tags:
        if tag not in names:
            names.append(tag)
            obj.data.materials.append(M(tag))
    for face, tag in zip(obj.data.polygons, tags):
        face.material_index = names.index(tag)
        face.use_smooth = True
    obj.name = "Quilt"
    uv = obj.data.uv_layers.new(name="UVMap")
    for loop in obj.data.loops:
        k = loop.vertex_index % base
        uv.data[loop.index].uv = (k % w * STEP, k // w * STEP)
    obj.shape_key_add(name="Basis")
    middle = Vector((MID, FEET + 0.86, 0))
    for name, points in (("Up", up[0]), ("Empty", empty[0]), ("Breath", [p + Vector((0, 0, 0.035 * math.exp(-((p.x - middle.x) / 0.3) ** 2 - ((p.y - middle.y) / 0.3) ** 2))) for p in asleep[0]])):
        key = obj.shape_key_add(name=name)
        key.value = 0.0
        for point, at in zip(key.data, points):
            point.co = at
    return obj


out, picture = sys.argv[sys.argv.index("--") + 1:][:2]
reset()
quilt = build()
select(quilt)
bpy.ops.export_scene.gltf(filepath=out, use_selection=True, export_apply=False, export_morph=True, export_morph_normal=True, export_animations=False)
print("SAVED", out, "verts", len(quilt.data.vertices))
size = bounds([quilt])
furn._shoot(size, picture, 40)
scene = bpy.context.scene
scene.render.resolution_x, scene.render.resolution_y = 760, 480
scene.camera.location = (-2.1, -1.5, 1.9)
scene.camera.rotation_euler = (Vector((-0.1, -0.3, 0.65)) - scene.camera.location).to_track_quat("-Z", "Y").to_euler()
scene.camera.data.lens = 40
bpy.ops.render.render(write_still=True)
for i, name in enumerate(("Up", "Empty")):
    quilt.data.shape_keys.key_blocks["Up"].value = 1.0 if name == "Up" else 0.0
    quilt.data.shape_keys.key_blocks["Empty"].value = 1.0 if name == "Empty" else 0.0
    bpy.context.scene.render.filepath = picture.replace(".png", "_%s.png" % name)
    bpy.ops.render.render(write_still=True)
