"""Small helpers for making smooth, clay-like models in Blender.

Characters face -Y in Blender, which becomes +Z in Godot. Units are meters.
"""
import math

import bpy


def reset():
    bpy.ops.wm.read_factory_settings(use_empty=True)


def material(name, color, roughness=0.6, metallic=0.0, emission=0.0):
    mat = bpy.data.materials.get(name)
    if mat:
        return mat
    mat = bpy.data.materials.new(name)
    mat.use_nodes = True
    shader = next(n for n in mat.node_tree.nodes if n.type == "BSDF_PRINCIPLED")
    linear = [c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4 for c in color]
    shader.inputs["Base Color"].default_value = (*linear, 1.0)
    shader.inputs["Roughness"].default_value = roughness
    shader.inputs["Metallic"].default_value = metallic
    if emission:
        shader.inputs["Emission Color"].default_value = (*linear, 1.0)
        shader.inputs["Emission Strength"].default_value = emission
    return mat


def _finish(obj, mat, rotation=(0, 0, 0)):
    obj.rotation_euler = [math.radians(a) for a in rotation]
    bpy.ops.object.transform_apply(location=False, rotation=True, scale=True)
    if mat:
        obj.data.materials.clear()
        obj.data.materials.append(mat)
    bpy.ops.object.shade_smooth()
    return obj


def ball(at, size, mat=None, rotation=(0, 0, 0), detail=24):
    bpy.ops.mesh.primitive_uv_sphere_add(segments=detail, ring_count=detail // 2, location=at)
    obj = bpy.context.object
    obj.scale = size if isinstance(size, (tuple, list)) else (size,) * 3
    return _finish(obj, mat, rotation)


def tube(points, radii, mat=None, sides=20):
    """Rounded tube through points, with a radius at each point."""
    curve = bpy.data.curves.new("tube", "CURVE")
    curve.dimensions = "3D"
    curve.bevel_depth = 1.0
    curve.bevel_resolution = sides // 4
    curve.resolution_u = 8
    curve.use_fill_caps = True
    spline = curve.splines.new("BEZIER")
    spline.bezier_points.add(len(points) - 1)
    for bez, at, radius in zip(spline.bezier_points, points, radii):
        bez.co = at
        bez.radius = radius
        bez.handle_left_type = bez.handle_right_type = "AUTO"
    obj = bpy.data.objects.new("tube", curve)
    bpy.context.collection.objects.link(obj)
    select(obj)
    bpy.ops.object.convert(target="MESH")
    obj = bpy.context.object
    if mat:
        obj.data.materials.clear()
        obj.data.materials.append(mat)
    bpy.ops.object.shade_smooth()
    return obj


def ring(at, radius, thickness, mat, rotation=(0, 0, 0), stretch=(1, 1, 1)):
    bpy.ops.mesh.primitive_torus_add(location=at, major_radius=radius, minor_radius=thickness,
                                     major_segments=40, minor_segments=12)
    obj = bpy.context.object
    obj.scale = stretch
    return _finish(obj, mat, rotation)


def select(*objects):
    bpy.ops.object.select_all(action="DESELECT")
    for obj in objects:
        obj.select_set(True)
    bpy.context.view_layer.objects.active = objects[0]


def join(objects, name=None):
    select(*objects)
    if len(objects) > 1:
        bpy.ops.object.join()
    obj = bpy.context.object
    if name:
        obj.name = name
    return obj


def melt(objects, mat, voxel=0.012, smooth=8, keep=0.35):
    """Fuses shapes into one smooth clay surface."""
    obj = join(objects)
    remesh = obj.modifiers.new("remesh", "REMESH")
    remesh.mode = "VOXEL"
    remesh.voxel_size = voxel
    relax = obj.modifiers.new("smooth", "SMOOTH")
    relax.iterations = smooth
    relax.factor = 0.6
    reduce = obj.modifiers.new("reduce", "DECIMATE")
    reduce.ratio = keep
    for modifier in list(obj.modifiers):
        bpy.ops.object.modifier_apply(modifier=modifier.name)
    obj.data.materials.clear()
    obj.data.materials.append(mat)
    bpy.ops.object.shade_smooth()
    return obj


def paint(obj, mat, test):
    """Gives faces whose center passes test(x, y, z) another material."""
    obj.data.materials.append(mat)
    index = len(obj.data.materials) - 1
    for face in obj.data.polygons:
        if test(*(obj.matrix_world @ face.center)):
            face.material_index = index


def pivot(obj, at):
    """Moves the origin, so the part swings around that point."""
    bpy.context.scene.cursor.location = at
    select(obj)
    bpy.ops.object.origin_set(type="ORIGIN_CURSOR")


def export(path):
    bpy.ops.export_scene.gltf(filepath=path, export_format="GLB", export_yup=True, export_apply=True)
    print("SAVED", path, "triangles", sum(len(o.data.loop_triangles) or sum(len(p.vertices) - 2 for p in o.data.polygons)
                                         for o in bpy.data.objects if o.type == "MESH"))


def preview(path, target=(0, 0, 0.5), distance=3.0, angle=28, height=0.5):
    """Quick lit picture, to check a model by eye."""
    scene = bpy.context.scene
    for engine in ("BLENDER_EEVEE", "BLENDER_EEVEE_NEXT", "BLENDER_WORKBENCH"):
        try:
            scene.render.engine = engine
            break
        except TypeError:
            continue
    world = bpy.data.worlds.new("preview")
    scene.world = world
    world.use_nodes = True
    for node in world.node_tree.nodes:
        if node.type == "BACKGROUND":
            node.inputs[0].default_value = (0.12, 0.14, 0.2, 1)
    a = math.radians(angle)
    cam = bpy.data.objects.new("cam", bpy.data.cameras.new("cam"))
    cam.data.lens = 60
    cam.location = (target[0] + math.sin(a) * distance, target[1] - math.cos(a) * distance, target[2] + height)
    aim = bpy.data.objects.new("aim", None)
    aim.location = target
    for obj in (cam, aim):
        scene.collection.objects.link(obj)
    track = cam.constraints.new("TRACK_TO")
    track.target = aim
    scene.camera = cam
    for at, energy, color in (((2, -3, 3), 220, (1, .86, .7)), ((-3, -1, 2), 90, (.6, .75, 1)), ((0, 3, 3), 150, (1, 1, 1))):
        light = bpy.data.objects.new("light", bpy.data.lights.new("light", "AREA"))
        light.data.energy = energy
        light.data.size = 2
        light.data.color = color
        light.location = at
        scene.collection.objects.link(light)
        look = light.constraints.new("TRACK_TO")
        look.target = aim
    scene.render.resolution_x = scene.render.resolution_y = 640
    scene.render.filepath = path
    bpy.ops.render.render(write_still=True)


def stripes(obj, mat, step, axis=2, slant=(0, 0, 0)):
    """Cuts the surface into even bands along an axis and paints every other one."""
    import bmesh
    from mathutils import Vector
    normal = Vector([1.0 if i == axis else 0.0 for i in range(3)]) + Vector(slant)
    normal.normalize()
    bm = bmesh.new()
    bm.from_mesh(obj.data)
    to_world = obj.matrix_world
    heights = [normal.dot(to_world @ v.co) for v in bm.verts]
    index = math.floor(min(heights) / step)
    while index * step < max(heights):
        at = to_world.inverted() @ (normal * index * step)
        bmesh.ops.bisect_plane(bm, geom=bm.verts[:] + bm.edges[:] + bm.faces[:], plane_co=at, plane_no=normal, dist=1e-5)
        index += 1
    bm.to_mesh(obj.data)
    bm.free()
    paint(obj, mat, lambda x, y, z: math.floor(normal.dot(Vector((x, y, z))) / step) % 2 == 0)
    select(obj)
    bpy.ops.object.shade_smooth()
