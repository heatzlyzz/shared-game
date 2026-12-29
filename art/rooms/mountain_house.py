"""Writes the rooms of the houses on Mitten Peak: world/house/mountain/*.tscn.

Run from the project folder:  python art/rooms/mountain_house.py
Same outline, front door and outside windows as world/house/house.tscn, but another plan inside:
all six rooms form a loop, so there is always a second way out.
Yaw 0 has its back to the north wall, 90 to the west, 180 to the south, -90 to the east.
"""
import math
import re

OUT = "world/house/mountain/"
FURNITURE = "res://world/furniture/%s.tscn"
PART = "res://world/furniture/parts/%s.gd"


def num(v):
    return ("%.4f" % v).rstrip("0").rstrip(".") if abs(v) > 1e-4 else "0"


def place(x, y, z, yaw=0.0):
    c, s = math.cos(math.radians(yaw)), math.sin(math.radians(yaw))
    return "Transform3D(%s)" % ", ".join(num(v) for v in (c, 0, s, 0, 1, 0, -s, 0, c, x, y, z))


def aim(at, to):
    """A spotlight looks along its own -Z."""
    z = [a - b for a, b in zip(at, to)]
    size = math.sqrt(sum(v * v for v in z))
    z = [v / size for v in z]
    x = [z[2], 0, -z[0]]
    size = math.hypot(x[0], x[2])
    x = [v / size for v in x]
    y = [z[1] * x[2] - z[2] * x[1], z[2] * x[0] - z[0] * x[2], z[0] * x[1] - z[1] * x[0]]
    return "Transform3D(%s)" % ", ".join(num(v) for v in [axis[i] for i in range(3) for axis in (x, y, z)] + list(at))


def color(text):
    return "Color(%s, 1)" % ", ".join(num(int(text[i:i + 2], 16) / 255) for i in (0, 2, 4))


class Room:
    def __init__(self, name, file, size, layer, doors, windows=(), bare=(), **look):
        self.name, self.file, self.size, self.layer = name, file, size, layer
        self.loads, self.nodes = [], {"Furniture": [], "Decor": [], "Lights": [], "Spots": []}
        walls = lambda items: "Array[Vector3]([%s])" % ", ".join("Vector3(%s)" % ", ".join(num(v) for v in i) for i in items)
        self.shell = ["size = Vector2(%s, %s)" % (num(size[0]), num(size[1])), "doorways = " + walls(doors)]
        if windows:
            self.shell.append("windows = " + walls(windows))
        if bare:
            self.shell.append("bare = " + walls(bare))
        self.shell += ["%s = %s" % (key, value if isinstance(value, (int, bool)) and not isinstance(value, bool) else str(value).lower() if isinstance(value, bool) else value if value.startswith("Color") else '"%s"' % value) for key, value in look.items()]
        self.windows, self.markers = windows, []

    def load(self, path):
        if path not in self.loads:
            self.loads.append(path)
        return "ExtResource(\"%d\")" % (self.loads.index(path) + 1)

    def put(self, scene, x, z, yaw=0.0, y=0.0, name=None):
        base = name or "".join(part.title() for part in scene.split("_"))
        used, i = [n for n, _ in self.nodes["Furniture"]], 2
        full = base
        while full in used:
            full, i = base + str(i), i + 1
        self.nodes["Furniture"].append((full, '[node name="%s" parent="Furniture" instance=%s]\ntransform = %s\n' % (full, self.load(FURNITURE % scene), place(x, y, z, yaw))))

    def decor(self, name, part, x, y, z, yaw=0.0, **options):
        lines = ["%s = %s" % (key, ("true" if value else "false") if isinstance(value, bool) else value if isinstance(value, str) else "Vector2(%s, %s)" % value if isinstance(value, tuple) else num(value)) for key, value in options.items()]
        self.nodes["Decor"].append((name, '[node name="%s" type="Node3D" parent="Decor"]\ntransform = %s\nscript = %s\n%s' % (name, place(x, y, z, yaw), self.load(PART % part), "".join(line + "\n" for line in lines))))

    def lamp(self, name, x, y, z, energy, reach, shadow=False, tint="Color(1, 0.7, 0.4, 1)", fill=False):
        lines = ["light_color = " + tint, "light_energy = " + num(energy)]
        lines += ["shadow_enabled = true"] if shadow else ["light_specular = 0.0", "light_cull_mask = %d" % (1 + (1 << (self.layer - 1)))]
        lines += ["shadow_bias = 0.04", "shadow_blur = 1.6", "distance_fade_enabled = true", "distance_fade_begin = 12.0", "distance_fade_shadow = 12.0", "distance_fade_length = 3.0", "omni_range = " + num(reach), "omni_attenuation = 1.2"]
        self.nodes["Lights"].append((name, '[node name="%s" type="OmniLight3D" parent="Lights"]\ntransform = %s\n%s\n' % (name, place(x, y, z), "\n".join(lines))))

    def moon(self, energy=14.0):
        for i, (wall, middle, wide) in enumerate(self.windows):
            half = (self.size[1] if wall % 2 == 0 else self.size[0]) / 2
            way = [(0, -1), (1, 0), (0, 1), (-1, 0)][wall]
            base = [middle, way[1] * half] if wall % 2 == 0 else [way[0] * half, middle]
            at = (base[0] + way[0] * 4.1 + abs(way[1]) * 0.8, 4.7, base[1] + way[1] * 4.1 - abs(way[0]) * 0.8)
            to = (base[0] - way[0] * 1.2, 0.75, base[1] - way[1] * 1.2)
            self.nodes["Lights"].append(("Moonlight", '[node name="Moonlight%s" type="SpotLight3D" parent="Lights"]\ntransform = %s\nlight_color = Color(0.52, 0.68, 1, 1)\nlight_energy = %s\nshadow_enabled = true\nshadow_blur = 0.7\ndistance_fade_enabled = true\ndistance_fade_begin = 14.0\ndistance_fade_shadow = 14.0\ndistance_fade_length = 3.0\nspot_range = 14.5\nspot_attenuation = 0.6\nspot_angle = 18.0\nspot_angle_attenuation = 0.5\n' % (i or "", aim(at, to), num(energy))))

    def spot(self, name, x, y, z):
        self.nodes["Spots"].append((name, '[node name="%s" type="Marker3D" parent="Spots"]\ntransform = %s\ngizmo_extents = 0.15\n' % (name, place(x, y, z))))

    def marker(self, name, x, y, z):
        self.markers.append('[node name="%s" type="Marker3D" parent="."]\ntransform = %s\n' % (name, place(x, y, z)))

    def write(self):
        room, shell = self.load("res://world/lib/room.gd"), self.load("res://world/lib/room_shell.gd")
        text = ["[gd_scene format=3]\n"]
        body = ['[node name="%s" type="Node3D"]\nscript = %s\nrender_layer = %d\n' % (self.name, room, self.layer),
                '[node name="Shell" type="StaticBody3D" parent="."]\nscript = %s\n%s\n' % (shell, "\n".join(self.shell))]
        for group in ("Furniture", "Decor", "Lights", "Spots"):
            body.append('[node name="%s" type="Node3D" parent="."]\n' % group)
            if group == "Lights":
                body.append('[node name="Reflections" type="ReflectionProbe" parent="Lights"]\ntransform = %s\nintensity = 0.8\nmax_distance = 12.0\nsize = Vector3(%s, 2.8, %s)\norigin_offset = Vector3(0, 0.1, 0)\nbox_projection = true\ninterior = true\ncull_mask = %d\n' % (place(0, 1.4, 0), num(self.size[0]), num(self.size[1]), 1 << (self.layer - 1)))
            body += [node for _, node in self.nodes[group]]
        for i, path in enumerate(self.loads):
            text.append('[ext_resource type="%s" path="%s" id="%d"]' % ("Script" if path.endswith(".gd") else "PackedScene", path, i + 1))
        open(OUT + self.file + ".tscn", "w", newline="\n").write("\n".join(text) + "\n\n" + "\n".join(body + self.markers))


def living():
    r = Room("LivingRoom", "living_room", (5.8, 8), 2, [(1, 1, 1.2), (0, -1.8, 1.1)], [(3, -1, 1.9)], beams=True, wall_material="wallpaper_study", floor_material="floor_pale", trim_color=color("7a5234"))
    r.put("fireplace", 1.0, -3.63)
    r.put("chimney", 1.0, -4.0, y=1.2)
    r.put("sofa", -2.38, -0.6, 90)
    r.put("coffee_table", -0.8, -0.6, 90)
    r.put("armchair", 1.65, -1.55, -155)
    r.put("floor_lamp", 2.6, -2.35)
    r.put("side_table", -2.55, 0.86, 90)
    r.put("bookshelf", -2.66, 2.3, 90)
    r.put("piano", -1.0, 3.68, 180)
    r.put("piano_stool", -1.0, 3.1)
    r.put("grandfather_clock", 0.35, 3.77, 180)
    r.put("low_bookcase", 2.69, 2.55, -90)
    r.put("plant_large", 2.5, -3.55, 20)
    r.decor("Rug", "rug", -0.55, 0, -0.75, size=(3.4, 2.7), border=color("20304a"), field=color("7d2a25"), accent=color("d8a24a"))
    r.decor("RugFire", "rug", 1.0, 0, -2.75, size=(1.9, 0.8), medallion=False, border=color("4a2a1e"), field=color("d9cdb6"), accent=color("a8583a"))
    r.decor("Window", "window", -2.9, 1.65, -1, 90, curtain_color=color("3f6b58"))
    r.decor("PictureSunset", "picture_frame", -1.0, 1.75, 4, 180, size=(1.0, 0.6))
    r.decor("PictureCat", "picture_frame", 2.9, 1.7, 2.55, -90, painting=1, size=(0.55, 0.7))
    r.decor("PictureShapes", "picture_frame", 2.9, 1.7, -1.2, -90, painting=2, size=(0.8, 0.55))
    r.decor("LampPiano", "wall_lamp", -1.95, 1.75, 4, 180)
    r.decor("LampDoor", "wall_lamp", 2.9, 1.8, 0.05, -90)
    r.moon(15)
    r.lamp("FloorLampLight", 2.6, 1.5, -2.35, 1.7, 5.5, True)
    r.lamp("LampPianoLight", -1.95, 1.86, 3.72, 1.0, 4.2)
    r.lamp("LampDoorLight", 2.62, 1.9, 0.05, 0.9, 3.8)
    r.lamp("Fill", -0.3, 2.1, 0.3, 0.9, 7.0, tint="Color(0.72, 0.7, 0.85, 1)")
    for name, x, y, z in (("CoffeeTableNear", -0.8, 0.45, -0.15), ("CoffeeTableFar", -0.8, 0.45, -1.05), ("SofaLeft", -2.2, 0.45, -0.1), ("SofaRight", -2.2, 0.45, -1.1), ("SideTable", -2.55, 0.6, 0.86), ("Armchair", 1.62, 0.42, -1.62),
                          ("ShelfLow", -2.62, 0.5, 2.0), ("ShelfMiddle", -2.62, 1.05, 2.6), ("MantelLeft", 0.35, 1.2, -3.47), ("MantelRight", 1.65, 1.2, -3.47)):
        r.spot(name, x, y, z)
    r.marker("PhotoCamera", 2.6, 2.6, 3.65)
    r.marker("PhotoTarget", -0.7, 0.4, -1.2)
    r.write()


def hallway():
    r = Room("Hallway", "hallway", (4.6, 8), 4, [(2, 0.15, 0.98), (3, 1, 1.2), (1, 1, 1.2), (0, -1.5, 1.1)], bare=[(2, 0.15, 1.15)], wall_material="wallpaper_hall", floor_material="floor_dark", beams=True, trim_color=color("8a5f3d"))
    r.put("wardrobe", 0.35, -3.68)
    r.put("grandfather_clock", 1.6, -3.78)
    r.put("console_table", 2.1, -1.2, -90)
    r.put("half_cabinet", -2.1, -1.45, 90)
    r.put("settle", -1.35, 3.74, 180)
    r.put("side_table", 0.1, -1.3)
    r.put("plant_large", -2.0, 0.0, 30)
    r.put("dog_bed", 1.55, -2.65, -35)
    r.put("door", 0.64, 3.98, 92, name="FrontDoor")
    r.decor("DoorCasing", "door_casing", 0.15, 0, 4, 180, backing=False)
    r.decor("Rug", "rug", 0.1, 0, 1.2, size=(2.4, 4.2), border=color("5b2130"), field=color("26364f"), accent=color("d9a441"))
    r.decor("RugTable", "rug", 0.1, 0.004, -1.6, size=(1.9, 1.6), medallion=False, border=color("26364f"), field=color("8a4030"), accent=color("d9c08a"))
    r.decor("CoatRail", "coat_rail", -1.35, 1.75, 4, 180, width=1.6)
    r.decor("FoodBowl", "food_bowl", 2.0, 0, -3.35, -90)
    r.decor("Mirror", "mirror", 2.3, 1.7, -1.2, -90)
    r.decor("PictureSea", "picture_frame", -2.3, 1.7, -1.45, 90, painting=3, size=(0.9, 0.6))
    r.decor("PictureSunset", "picture_frame", 2.3, 1.7, 2.7, -90, size=(0.6, 0.75))
    r.decor("LampWest", "wall_lamp", -2.3, 1.75, 2.5, 90)
    r.decor("LampEast", "wall_lamp", 2.3, 1.75, -0.15, -90)
    r.decor("LampNorth", "wall_lamp", -0.65, 1.75, -4)
    r.lamp("LampWestLight", -2.02, 1.86, 2.5, 1.2, 4.8, True)
    r.lamp("LampEastLight", 2.02, 1.86, -0.15, 1.1, 4.5)
    r.lamp("LampNorthLight", -0.65, 1.86, -3.72, 1.1, 4.2)
    r.lamp("Fill", 0, 2.2, 0.5, 0.45, 6.0, tint="Color(0.8, 0.72, 0.8, 1)")
    for name, x, y, z in (("ConsoleLeft", 2.1, 0.82, -0.8), ("ConsoleRight", 2.1, 0.82, -1.62), ("CabinetLeft", -2.1, 0.95, -1.05), ("CabinetRight", -2.1, 0.95, -1.85), ("RoundTable", 0.1, 0.6, -1.3)):
        r.spot(name, x, y, z)
    r.marker("PhotoCamera", 2.05, 2.55, 3.6)
    r.marker("PhotoTarget", -0.5, 0.7, -1.4)
    r.write()


def kitchen():
    r = Room("Kitchen", "kitchen", (4.1, 8), 3, [(3, 1, 1.2), (0, -1.05, 1.1)], [(1, -2.02, 1.5)], [(0, 1.35, 1.7), (1, -2.0, 4.2)], wall_material="wallpaper_kitchen", floor_material="tiles_kitchen", beams=True, trim_color=color("8a5f3d"))
    r.put("stove", 0.78, -3.67)
    r.put("hood", 0.78, -4.0, y=1.5)
    r.put("kitchen_counter", 1.64, -3.69, name="CounterCorner")
    r.put("kitchen_counter", 1.74, -2.92, -90, name="CounterEast")
    r.put("kitchen_sink", 1.74, -2.02, -90)
    r.put("kitchen_counter", 1.74, -1.11, -90, name="CounterEnd")
    r.put("fridge", 1.65, -0.22, -90)
    r.put("wall_cabinet", 1.6, -3.82, y=1.48)
    r.put("island", -0.3, -1.6, 90)
    r.put("dining_table", 0.4, 2.55, 90)
    for x, z, yaw in ((-0.2, 2.15, 90), (-0.22, 2.95, 84), (1.0, 2.15, -90), (1.0, 2.95, -96)):
        r.put("dining_chair", x, z, yaw)
    r.put("kitchen_sideboard", -1.84, 2.9, 90)
    r.put("plant_large", 1.7, 3.6, 50)
    r.decor("Window", "window", 2.05, 1.65, -2.02, -90, width=1.5, curtain_color=color("c9583f"))
    r.decor("Pendant", "pendant", 0.4, 2.8, 2.55, drop=0.8)
    r.decor("PendantIsland", "pendant", -0.3, 2.8, -1.6, drop=0.75)
    r.decor("Rug", "rug", 0.75, 0, -2.4, 90, size=(1.9, 0.7), medallion=False, border=color("3f5b4a"), field=color("d8c9a4"), accent=color("b8573a"))
    r.decor("PictureShapes", "picture_frame", -2.05, 1.7, 2.9, 90, painting=2, size=(0.6, 0.5))
    r.decor("TeaTowel", "towel_rail", -2.05, 1.3, -0.4, 90, width=0.6, towel=color("c9583f"))
    r.moon(13)
    r.lamp("PendantLight", 0.4, 1.85, 2.55, 1.6, 5.0, True)
    r.lamp("PendantIslandLight", -0.3, 1.9, -1.6, 1.4, 4.8, True)
    r.lamp("Fill", 0, 2.2, -0.2, 0.45, 6.0, tint="Color(0.8, 0.8, 0.75, 1)")
    for name, x, y, z in (("CounterCorner", 1.55, 0.92, -3.55), ("CounterEnd", 1.7, 0.92, -1.05), ("IslandLeft", -0.3, 0.92, -1.15), ("IslandRight", -0.3, 0.92, -2.05), ("TableNear", 0.4, 0.75, 2.95), ("TableFar", 0.4, 0.75, 2.15)):
        r.spot(name, x, y, z)
    r.marker("PhotoCamera", -1.8, 2.6, 3.8)
    r.marker("PhotoTarget", 0.45, 0.7, -0.6)
    r.write()


def study():
    r = Room("Study", "study", (5.6, 6.4), 7, [(2, -1.7, 1.1), (1, 2.1, 1.1)], [(3, -1.3, 1.4)], wall_material="wallpaper_living", floor_material="floor_dark", trim_color=color("6b4a33"), ceiling_color=color("a89a80"), beams=True)
    r.put("bookshelf", -1.45, -2.96)
    r.put("bookshelf", 0.47, -2.96)
    r.put("desk", 0.2, -0.85, 180)
    r.put("office_chair", 0.2, -1.55, 12)
    r.put("table_lamp_fixed", 0.2, -0.8, y=0.75, name="DeskLamp")
    r.put("pool_table", 0.35, 1.15)
    r.put("armchair", -2.2, 0.25, 62)
    r.put("filing_cabinet", 2.5, -1.9, -90)
    r.put("globe", 2.42, -1.05)
    r.put("low_bookcase", 2.59, 0.2, -90)
    r.put("plant_large", 2.4, -2.8, 40)
    r.decor("Rug", "rug", 0.2, 0, -0.9, size=(3.0, 2.0), border=color("2c2340"), field=color("294a45"), accent=color("c9973e"))
    r.decor("Window", "window", -2.8, 1.65, -1.3, 90, width=1.4, curtain_color=color("5a3b6b"))
    r.decor("PendantPool", "pendant", 0.35, 2.8, 1.15, drop=0.85)
    r.decor("PictureSunset", "picture_frame", 2.8, 1.75, 0.2, -90, size=(0.9, 0.6))
    r.decor("PictureSea", "picture_frame", 0.5, 1.65, 3.2, 180, painting=3, size=(1.0, 0.65))
    r.decor("WallLamp", "wall_lamp", -2.8, 1.7, 1.0, 90)
    r.moon(13)
    r.lamp("DeskLampLight", 0.2, 1.2, -0.8, 1.6, 4.5, True, "Color(1, 0.74, 0.42, 1)")
    r.lamp("PendantPoolLight", 0.35, 1.8, 1.15, 1.5, 4.6, True)
    r.lamp("WallLampLight", -2.52, 1.8, 1.0, 0.8, 3.6)
    r.lamp("Fill", 0, 2.2, 0, 0.5, 6.0, tint="Color(0.75, 0.85, 0.6, 1)")
    for name, x, y, z in (("DeskLeft", -0.35, 0.75, -0.82), ("DeskRight", 0.75, 0.75, -0.82), ("LowBookcase", 2.59, 0.95, 0.2), ("ShelfLow", -1.15, 0.5, -2.92), ("ShelfMiddle", -1.75, 1.05, -2.92), ("ShelfRight", 0.75, 1.05, -2.92), ("Armchair", -2.13, 0.42, 0.28), ("FilingCabinet", 2.5, 1.05, -1.9), ("PoolLeft", -0.2, 0.81, 1.15), ("PoolRight", 0.85, 0.81, 1.15)):
        r.spot(name, x, y, z)
    r.marker("PhotoCamera", 2.5, 2.6, 2.95)
    r.marker("PhotoTarget", -0.4, 0.5, -0.8)
    r.write()


def bathroom():
    r = Room("Bathroom", "bathroom", (4.8, 5.6), 6, [(2, -1.4, 1.1), (1, 1.7, 1.1), (3, 1.7, 1.1)], [(0, -1.3, 1.1)], wall_material="wallpaper_bathroom", floor_material="tiles_bath_floor", lower_wall=2, tile_material="tiles_bath_wall", trim_color=color("e8dfca"))
    r.put("hot_tub", -1.4, -1.8)
    r.put("bath_stool", 0.0, -2.45)
    r.put("bathroom_sink", 1.0, -2.52)
    r.put("nightstand", 1.95, -2.55, name="TowelCabinet")
    r.put("half_cabinet", -1.68, -0.55)
    r.put("toilet", -2.05, 0.25, 90)
    r.put("washer", 2.08, -1.3, -90)
    r.put("laundry_basket", 2.12, -0.6)
    r.put("dresser", 0.55, 2.53, 180)
    r.put("plant_large", 0.45, -0.1, 15)
    r.decor("Window", "window", -1.3, 1.65, -2.8, width=1.1, curtain_color=color("dfe6de"), valance=False)
    r.decor("Mirror", "mirror", 1.0, 1.65, -2.8)
    r.decor("Towels", "towel_rail", 0.55, 1.45, 2.8, 180, width=0.9, towel=color("d98a5c"))
    r.decor("BathMat", "rug", -0.25, 0, -1.2, 90, size=(1.4, 0.75), medallion=False, border=color("2f6a70"), field=color("dcd2bf"), accent=color("d98a5c"))
    r.decor("PictureSea", "picture_frame", 2.4, 1.7, -0.2, -90, painting=3, size=(0.6, 0.5))
    r.decor("LampMirror", "wall_lamp", 1.55, 1.7, -2.8)
    r.decor("LampSouth", "wall_lamp", -0.4, 1.75, 2.8, 180)
    r.moon(12)
    r.lamp("LampMirrorLight", 1.55, 1.8, -2.5, 1.3, 4.6, True)
    r.lamp("LampSouthLight", -0.4, 1.86, 2.5, 1.0, 4.4)
    r.lamp("Fill", 0, 2.2, -0.2, 0.5, 5.5, tint="Color(0.7, 0.85, 0.9, 1)")
    for name, x, y, z in (("Stool", 0.0, 0.48, -2.42), ("TowelCabinet", 1.95, 0.55, -2.5), ("DividerLeft", -2.08, 0.95, -0.55), ("DividerRight", -1.28, 0.95, -0.55), ("ToiletLid", -1.9, 0.43, 0.25), ("Washer", 2.08, 0.86, -1.3)):
        r.spot(name, x, y, z)
    r.marker("PhotoCamera", 2.1, 2.6, 2.55)
    r.marker("PhotoTarget", -0.6, 0.45, -1.0)
    r.write()


def bedroom():
    """Grandpa sleeps in the same place in every house, so his room is a copy with other doors and colours."""
    text = open("world/house/rooms/bedroom.tscn").read()
    text = re.sub(r"doorways = .*", "doorways = Array[Vector3]([Vector3(3, 1.6, 1.1), Vector3(2, -1.5, 1.1)])", text)
    text = re.sub(r" unique_id=\d+", "", text)
    text = re.sub(r"\[gd_scene.*?\]", "[gd_scene format=3]", text, count=1)
    text = re.sub(r'(\[node name="Wardrobe"[^\n]*\n)transform = .*', lambda m: m[1] + "transform = " + place(-2.19, 0, -0.55, 90), text)
    text = text.replace('floor_material = "floor_pale"', 'floor_material = "floor_oak"\nbeams = true')
    text = re.sub(r'(\[node name="Bedside"[^\n]*\n)transform = .*', lambda m: m[1] + "transform = " + place(-1.25, 0, 0.75), text)
    open(OUT + "bedroom.tscn", "w", newline="\n").write(text)


def house():
    text = open("world/house/house.tscn").read().replace("house/rooms/", "house/mountain/")
    text = re.sub(r" unique_id=\d+", "", text)
    spots = {"LivingRoom": (-1.6, 0, 0), "Kitchen": (8.35, 0, 0), "Hallway": (3.8, 0, 0), "Bedroom": (8.8, 0, -6.9), "Bathroom": (3.7, 0, -7.0), "Study": (-1.7, 0, -7.4),
             "LootStart": (3.8, 0.5, 2.6), "Exit": (3.95, 0, 3.3), "PlayerSpawn": (3.9, 0.05, 2.2), "HallDoor": (7.3, 0, -4.1), "DogBed": (5.35, 0, -2.65)}
    for name, at in spots.items():
        text = re.sub(r'(\[node name="%s"[^\n]*\n)(transform = [^\n]*\n)?' % name, lambda m: m[1] + "transform = " + place(*at) + "\n", text)
    # corners kept free for what makes each house special (Houses.THINGS)
    text = text.replace('[node name="WorldEnvironment"', "".join('[node name="Corner%d" type="Marker3D" parent="."]\ntransform = %s\n\n' % (i, place(*at)) for i, at in enumerate([(-0.15, 0, 3.4, 180), (5.55, 0, 2.75, -90), (-3.95, 0, -5.75, 90)])) + '[node name="WorldEnvironment"')
    open("world/house/mountain/house.tscn", "w", newline="\n").write(text)


if __name__ == "__main__":
    living(), hallway(), kitchen(), study(), bathroom(), bedroom(), house()
    import cameras
    cameras.place("chalet", OUT)
