"""The heads of the burglars from the shop. shared/avatar.gd swaps them for the rookie's: Head_cat, BrowL_cat and so on."""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from clay import *
from people import *
from burglar_body import *
from burglar_faces import *

OUT, PICTURE = sys.argv[sys.argv.index("--") + 1:][:2]
reset()
SIZES = {"Head": 6600, "Nose": 900, "Hair": 3600, "MouthSmile": 700, "MouthOh": 700, "MouthWorry": 500, "UnderL": 900, "UnderR": 900, "LidL": 1500, "LidR": 1500, "BrowL": 420, "BrowR": 420, "Hat_none": 3000, "Face_mask": 3500}
others = [who for who in FACES if who != "rookie"]
for who in others:
    head, _ = make_head(who)
    shrink([head] + list(head.children_recursive))
settle({"%s_%s" % (name, who): most for who in others for name, most in {**SIZES, **({"Hat_none": 19000, "Hair": 7500} if who == "heat" else {})}.items()})
for who in others:  # one at a time, or they shade each other
    away = [o for o in bpy.data.objects if o.type == "MESH" and not o.name.endswith("_" + who)]
    mine = [o.name for o in bpy.data.objects if o.type == "MESH" and o.name.endswith("_" + who)]
    shade_corners(skip=tuple(o.name for o in away))
    soften_sockets("Head_" + who)
count()
save(OUT)
preview(PICTURE, (0, 0, 1.25), 2.4, 20, 0.05)
