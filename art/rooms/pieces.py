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
    "ice_hole": [(1.2, .13, 1.2, 0, 0, 0)],
    "ice_table": [(1.2, .46, .72, 0, 0, 0)],
    "armor": [(.6, 1.9, .5, 0, 0, 0)],
    "column": [(.44, 2.8, .44, 0, 0, 0)],
    "harp": [(.34, 1.58, .86, 0, 0, 0)],
    "easel": [(.62, 1.6, .56, 0, 0, -.06)],
    "planter": [(1.56, .5, .5, 0, 0, 0)],
    "display_case": [(.6, 1.4, .6, 0, 0, 0)],
    "star_telescope": [(1.2, .62, 1.2, 0, 0, 0), (.84, .8, .5, 0, .62, 0), (.6, 1.2, 1.0, 0, 1.2, -.5)],
    "stool": [(.34, .5, .34, 0, 0, 0)],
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
    "sled": (.9, (0, .01, -.3), [(.56, .38, 1.76, 0, 0, 0)]),
    "bicycle": (1.0, (0, 0, 0), [(.6, 1.2, 1.74, 0, 0, 0)]),
    "fountain": (.36, (0, 0, 0), [(1.84, .4, 1.84, 0, 0, 0), (.5, 1.3, .5, 0, 0, 0)]),
    "logs": (.9, (-.3, 0, 0), [(1.8, .8, .82, 0, 0, 0)]),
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
