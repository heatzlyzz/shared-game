"""Hair, noses and brows anybody can choose (shared/looks.gd). shared/avatar.gd swaps them for the burglar's own: Hair_afro, Nose_hook and so on."""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from clay import *
from people import *
from burglar_body import *
from burglar_faces import *

OUT, PICTURE = sys.argv[sys.argv.index("--") + 1:][:2]
reset()
hair, light = material("Hair", (0.55, 0.27, 0.12), 0.75), material("HairLight", (0.72, 0.38, 0.17), 0.7)
bald = skull("rookie", None, 4500, False, False)
on = Surface(bald)
made, sizes = [], {}


def add(name, pieces, at, triangles):
    made.append(part(name, pieces, at))
    sizes[name] = triangles


for kind in HAIRS:
    low, high = hair_of(kind, bald, hair, light)
    add("Hair_" + kind, low, (0, 0, 1.13), 3600)
    add("Hat_none_" + kind, high, (0, 0, 1.13), 4200)
for kind in NOSES:
    add("Nose_" + kind, [nose_of(kind)], (0, -0.2, 1.36), 800)
for kind in ("thin", "thick", "angry", "one"):
    root = part("root", [ball((0, 0, 1.3), 0.01)])
    brows_of(kind, on, hair, light, lambda name: name + "_" + kind, root)
    for side in "LR":
        brow = bpy.data.objects["Brow%s_%s" % (side, kind)]
        place = brow.matrix_world.copy()
        brow.parent = None
        brow.matrix_world = place
        made.append(brow)
        sizes[brow.name] = 420
    bpy.data.objects.remove(root)
bpy.data.objects.remove(bald)
shrink(made)
settle(sizes)
for obj in made:  # one at a time, or they shade each other
    shade_corners(skip=tuple(o.name for o in made if o != obj))
count()
save(OUT)
preview(PICTURE, (0, 0, 1.3), 2.0, 20, 0.05)
files = []
for obj in made:
    if obj.name.startswith("H"):
        for other in made:
            other.hide_render = other.name.replace("Hat_none", "Hair") != obj.name.replace("Hat_none", "Hair")
        if obj.name.startswith("Hair"):
            shots(PICTURE, [(obj.name, (0, 0, 1.3), 1.9, 30, 0.15)], 420)
            files.append(PICTURE.replace(".png", "_%s.png" % obj.name))
montage(PICTURE, files, 420, 4)
