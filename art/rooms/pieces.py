"""Writes the furniture scenes of the themed pieces: a model plus simple boxes to bump into.
Run from the project folder:  python art/rooms/pieces.py"""
import os
import re

# name: boxes as (width, height, depth, x, y of the bottom, z)
MADE = {
    "sewing_table": [(1.3, .76, .56, 0, 0, 0), (.44, .26, .18, .06, .76, -.05)],
    "dress_form": [(.5, 1.5, .5, 0, 0, 0)],
    "long_table": [(2.6, .765, 1.05, 0, 0, 0), (.3, .18, .3, 0, .765, 0)],
    "workbench": [(1.9, .88, .66, 0, 0, 0)],
    "toy_shelf": [(1.56, 1.75, .03, 0, 0, -.185), (.05, 1.75, .4, -.78, 0, 0), (.05, 1.75, .4, .78, 0, 0), (1.52, .52, .39, 0, 0, 0), (1.52, .035, .39, 0, .945, 0), (1.52, .035, .39, 0, 1.405, 0), (.9, .13, .12, -.2, .52, -.1)],
    "shop_counter": [(1.8, .985, .58, 0, 0, 0), (.4, .34, .36, .52, .985, -.05)],
    "conveyor": [(2.4, .71, .6, 0, 0, 0)],
    "chart_table": [(1.6, .872, .84, 0, 0, 0)],
    "big_lens": [(1.0, 2.1, 1.0, 0, 0, 0)],
    "sauna_bench": [(1.9, .46, .84, 0, 0, 0), (1.9, .4, .44, 0, .46, -.22)],
    "sauna_stove": [(.56, 1.0, .52, 0, 0, 0)],
    "ice_hole": [(1.2, .34, 1.2, 0, 0, 0)],
    "ice_table": [(1.2, .46, .72, 0, 0, 0)],
    "armor": [(.6, 1.9, .5, 0, 0, 0)],
    "column": [(.44, 2.8, .44, 0, 0, 0)],
    "harp": [(.34, 1.58, .86, 0, 0, 0)],
    "easel": [(.62, 1.6, .56, 0, 0, -.06)],
    "planter": [(1.56, .5, .5, 0, 0, 0)],
    "display_case": [(.6, 1.4, .6, 0, 0, 0)],
    "star_telescope": [(1.2, .62, 1.2, 0, 0, 0), (.84, .8, .5, 0, .62, 0), (.6, 1.2, 1.0, 0, 1.2, -.5)],
    "goose_nest": [(1.5, .36, 1.5, 0, 0, 0), (.95, .5, .8, 0, .3, 0)],
    "stool": [(.34, .5, .34, 0, 0, 0)],
    # jokes about who lives there
    "toy_hoard": [(1.04, .6, .72, 0, 0, 0)],
    "endless_scarf": [(.82, .5, .82, -.35, 0, -.1)],
    "ironing_board": [(1.16, .92, .42, .02, 0, 0)],
    "goose_throne": [(1.05, .7, .95, 0, 0, .05), (.86, 1.0, .2, 0, .7, -.32)],
    "goose_band": [(1.94, .95, .89, 0, 0, 0)],
    "egg_school": [(1.4, .55, .8, 0, 0, .04), (1.18, 1.25, .16, 0, 0, -.42)],
    "bottle_post": [(1.24, 1.27, .38, 0, 0, 0), (.32, .48, .32, .62, 0, .25)],
    "octopus_chest": [(.96, .9, .75, 0, 0, .04)],
    "captain_fish": [(1.02, 1.23, .54, 0, 0, 0)],
    "gold_dog": [(.8, 1.35, .8, 0, 0, 0)],
    "woof_table": [(.72, .5, .72, 0, 0, -.02)],
    "chip_vault": [(.8, 1.47, .62, 0, 0, 0), (.4, .95, .6, .5, 0, .6), (.55, .4, .3, -.18, 0, .46)],
    "glass_tower": [(.96, 1.4, .96, 0, 0, 0)],
    "jack_box": [(.64, 1.55, .66, 0, 0, 0)],
    "bear_hospital": [(1.22, .8, .72, 0, 0, 0)],
    "pizza_train": [(1.7, .36, 1.28, 0, 0, 0)],
    "penguin_queue": [(1.3, .75, .5, -.1, 0, .05), (.3, 1.24, .26, .72, 0, 0)],
    "snowball_stash": [(.92, .8, .66, 0, 0, 0), (.24, .5, .4, .68, 0, .02)],
    "warm_box": [(.72, 1.7, .66, 0, 0, .02)],
    "suitcase_alien": [(.92, .95, .74, 0, 0, -.06)],
    "washer_rocket": [(.78, 1.9, .78, 0, 0, 0)],
    "moon_cheese": [(.9, 1.3, .9, 0, 0, 0)],
    "sheep_hurdle": [(1.7, .75, .56, .02, 0, 0)],
    "clock_grave": [(.82, .7, .6, 0, 0, 0)],
    "cuckoo_break": [(.95, 1.15, .66, 0, 0, 0)],
    "strudel_sled": [(1.32, .65, .5, 0, 0, 0)],
    # Soggy Bottom: the houseboat
    "hammock": [(.8, 1.02, 2.8, 0, 0, 0)],
    "lifeboat_sofa": [(1.9, .45, .8, 0, 0, .04), (2.0, .85, .2, 0, 0, -.32), (.14, .85, .7, -1.02, 0, .07), (.14, .85, .7, 1.02, 0, .07)],
    "ship_engine": [(1.72, 1.05, .8, 0, 0, 0)],
    "ship_helm": [(.92, 1.24, .64, 0, 0, .02)],
    "parrot_perch": [(.5, 1.1, .4, 0, 0, 0), (.6, .55, .36, 0, 1.1, 0)],
    "bottle_boat": [(1.24, .61, .5, 0, 0, 0), (1.1, .46, .37, .03, .61, 0)],
    "land_patch": [(1.22, .4, .88, 0, 0, 0), (.4, .85, .45, -.3, .4, -.1), (.45, .45, .5, .28, .4, -.1)],
    "herring_barrel": [(.76, 1.0, .76, 0, 0, 0)],
    # Soggy Bottom: the submarine
    "sonar_console": [(1.5, .82, .68, 0, 0, 0), (1.44, .7, .26, 0, .82, -.17)],
    "periscope": [(.42, 2.8, .42, 0, 0, 0)],
    "torpedo_tube": [(1.3, 1.95, .74, 0, 0, -.03)],
    "torpedo_rack": [(2.3, .88, .78, 0, 0, 0)],
    "pickle_vat": [(.92, 1.28, .92, 0, 0, 0)],
}
# models from the street, indoors: size, where the model goes, boxes
STREET = {
    "bust": (.8, (0, 0, 0), [(.74, 1.66, .74, 0, 0, 0)]),
    "boat": (1.0, (-.1, .02, 0), [(1.2, .8, 2.5, 0, 0, 0)]),
    "anchor": (.95, (0, 0, .08), [(1.1, 1.35, .36, 0, 0, 0)]),
    "lobster_pot": (1.0, (-.2, 0, 0), [(1.16, .5, .5, 0, 0, 0)]),
    "nutcracker": (.9, (0, 0, 0), [(.62, 1.75, .56, 0, 0, 0)]),
    "snowman": (.8, (0, 0, 0), [(.8, 1.6, .76, 0, 0, 0)]),
    "topiary_goose": (.8, (0, 0, .05), [(.72, 1.55, 1.18, 0, 0, 0)]),
    "urn": (.8, (0, 0, 0), [(.62, .84, .56, 0, 0, 0)]),
    "parcels": (.9, (-.2, 0, 0), [(1.04, 1.0, .58, 0, 0, 0)]),
    "golden_toilet": (1.0, (0, 0, 0), [(.56, .9, .7, 0, 0, 0)]),
    "fountain": (.36, (0, 0, 0), [(1.84, .4, 1.84, 0, 0, 0), (.5, 1.3, .5, 0, 0, 0)]),
}
num = lambda v: ("%.4f" % v).rstrip("0").rstrip(".") if abs(v) > 1e-4 else "0"


def scene(name, resource, model, boxes):
    title = "".join(p.title() for p in name.split("_"))
    text = ["[gd_scene format=3]\n", resource + "\n"]
    body = ['[node name="%s" type="StaticBody3D"]\n' % title, model]
    for i, (w, h, d, x, y, z) in enumerate(boxes):
        text.append('[sub_resource type="BoxShape3D" id="Box%d"]\nsize = Vector3(%s, %s, %s)\n' % (i, num(w), num(h), num(d)))
        body.append('[node name="Collision%s" type="CollisionShape3D" parent="."]\ntransform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, %s, %s, %s)\nshape = SubResource("Box%d")\n' % (i + 1 if i else "", num(x), num(y + h / 2), num(z), i))
    open("world/furniture/%s.tscn" % name, "w", newline="\n").write("\n".join(text + body))


for name, boxes in MADE.items():
    scene(name, '[ext_resource type="Script" path="res://world/furniture/parts/%s.gd" id="1"]' % name, '[node name="Model" type="Node3D" parent="."]\nscript = ExtResource("1")\n', boxes)
for name, (size, at, boxes) in STREET.items():
    scene("indoor_" + name, '[ext_resource type="PackedScene" path="res://world/street/models/%s.glb" id="1"]' % name, '[node name="Model" parent="." instance=ExtResource("1")]\ntransform = Transform3D(%s, 0, 0, 0, %s, 0, 0, 0, %s, %s)\n' % (num(size), num(size), num(size), ", ".join(num(v) for v in at)), boxes)
