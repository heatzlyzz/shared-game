"""Builds house scenes from short descriptions, and refuses plans that do not work.

A House gets rooms as rectangles in the garden's x and z, doors between them, windows, stairs and one line of text per
room for what stands where (see Room.furnish). write() makes the .tscn files; check() lists everything that is wrong:
overlapping furniture, blocked doors, stairs or windows, and places nobody can walk to.
Yaw 0 has its back to the north wall (-Z), 90 to the west, 180 to the south, -90 to the east.
"""
import json
import glob
import math
import os
import re

from mountain_house import Room as Scene, color, num, place

UP = 3.0
WALLS = "NESW"
YAW = {"N": 0, "W": 90, "S": 180, "E": -90}
FRONT_X, FRONT_Z = 3.95, 4.0
AGENT = 0.3  # how wide the people and the walking map are, from their middle
CELL = 0.1
REACH = 0.85  # how far from a free place an item may lie
PAPERS = "world/materials/paper_%s.tres"
# where items can lie on each piece: x, y, z of the piece itself
SPOTS = {
    "coffee_table": [(-.45, .45, 0), (.45, .45, 0)], "sofa": [(-.5, .45, .18), (.5, .45, .18)], "side_table": [(0, .6, 0)], "armchair": [(0, .42, .07)],
    "bookshelf": [(.3, .5, .04), (-.3, 1.05, .04)], "fireplace": [(-.65, 1.2, .16), (.65, 1.2, .16)], "console_table": [(-.42, .82, 0), (.42, .82, 0)],
    "half_cabinet": [(-.4, .95, 0), (.4, .95, 0)], "kitchen_sideboard": [(-.4, .95, 0), (.4, .95, 0)], "kitchen_counter": [(0, .92, .05)],
    "island": [(-.45, .92, 0), (.45, .92, 0)], "dining_table": [(-.4, .75, 0), (.4, .75, 0)], "low_bookcase": [(0, .95, 0)],
    "desk": [(-.55, .75, .03), (.55, .75, .03)], "filing_cabinet": [(0, 1.05, 0)], "pool_table": [(-.55, .81, 0), (.5, .81, 0)], "bath_stool": [(0, .48, .02)],
    "nightstand": [(0, .55, .05)], "toilet": [(0, .43, .15)], "washer": [(0, .86, 0)], "dresser": [(-.4, .9, 0), (.4, .9, 0)], "blanket_chest": [(0, .45, 0)],
    "tv_stand": [(-.66, .55, .05), (.66, .55, .05)], "settle": [(-.45, .46, .02), (.45, .46, .02)], "piano": [(-.4, 1.22, 0), (.4, 1.22, 0)],
    "sewing_table": [(-.2, .76, .17), (.25, .76, .17)], "long_table": [(-1.05, .765, .3), (-.45, .765, -.32), (.45, .765, .32), (1.05, .765, -.3)], "workbench": [(-.4, .88, .1), (.25, .88, .1), (.7, .88, .16)],
    "toy_shelf": [(-.45, .98, .06), (.35, .98, .06), (.45, .52, .08)], "shop_counter": [(-.6, .985, 0), (-.1, .985, 0)], "conveyor": [(-.45, .71, .02), (.8, .71, 0)], "chart_table": [(-.55, .872, .1), (.2, .872, .1)],
    "sauna_bench": [(-.6, .86, -.2), (0, .86, -.2), (-.3, .46, .22), (.6, .46, .22)], "ice_table": [(-.35, .46, 0), (.35, .46, 0)], "planter": [], "stool": [(0, .5, 0)], "iron_stove": [], "indoor_parcels": [], "indoor_boat": [],
    "piano_stool": [], "lifeboat_sofa": [(-.45, .46, .12), (.45, .46, .12)], "loot_bench": [(-1.2, .5, 0), (0, .5, 0), (1.2, .5, 0)],
}
LIGHTS = {"floor_lamp": (0, 1.5, 0, 1.7, 5.5), "table_lamp_fixed": (0, .45, 0, 1.6, 4.5), "big_lens": (0, 1.3, 0, 2.6, 7.0), "sauna_stove": (0, .5, .5, 1.6, 4.0), "iron_stove": (0, .6, .55, 1.4, 4.5), "fireplace": (0, .45, .6, 1.8, 5.0)}
FLAT = {"dog_bed": (.8, .6)}
CAMERAS = json.load(open("art/rooms/cameras.json")) if os.path.exists("art/rooms/cameras.json") else {}
FLUSH = ("kitchen_counter", "kitchen_sink", "stove", "fridge")
STREET = {}


def measure():
    """Furniture -> list of boxes (x0, x1, y0, y1, z0, z1) of its collision shapes."""
    found = {}
    for path in glob.glob("world/furniture/*.tscn"):
        text = open(path, encoding="utf-8").read()
        sizes = dict(re.findall(r'\[sub_resource type="BoxShape3D" id="([^"]+)"\]\nsize = Vector3\(([^)]*)\)', text))
        boxes = []
        for part in re.finditer(r'\[node name="Coll[^\n]*\n((?:[a-z_]+ = [^\n]*\n)*)', text):
            shape = re.search(r'SubResource\("([^"]+)"\)', part[1])
            if shape and shape[1] in sizes:
                s = [float(v) for v in sizes[shape[1]].split(",")]
                at = re.search(r"Transform3D\(([^)]*)\)", part[1])
                p = [float(v) for v in at[1].split(",")][9:] if at else [0, 0, 0]
                boxes.append(tuple(v for i in range(3) for v in (p[i] - s[i] / 2, p[i] + s[i] / 2)))
        name = os.path.basename(path)[:-5]
        found[name] = boxes or [(-.4, .4, 0, .1, -.3, .3)]
    return found


SIZES = measure()


def span(scene):
    boxes = SIZES[scene]
    return [(min if i % 2 == 0 else max)(b[i] for b in boxes) for i in range(6)]


class Solid:
    """A turned rectangle seen from above, with its bottom and top."""

    def __init__(self, name, x, z, yaw, box, y=0.0):
        self.name, self.x, self.z, self.box = name, x, z, box
        self.c, self.s = math.cos(math.radians(yaw)), math.sin(math.radians(yaw))
        self.low, self.high = y + box[2], y + box[3]
        self.corners = [self.out(px, pz) for px, pz in ((box[0], box[4]), (box[1], box[4]), (box[1], box[5]), (box[0], box[5]))]

    def out(self, px, pz):
        return self.x + self.c * px + self.s * pz, self.z - self.s * px + self.c * pz

    def gap(self, x, z):
        """How far a point is from it. 0 is inside."""
        dx, dz = x - self.x, z - self.z
        px, pz = self.c * dx - self.s * dz, self.s * dx + self.c * dz
        b = self.box
        return math.hypot(max(b[0] - px, 0, px - b[1]), max(b[4] - pz, 0, pz - b[5]))

    def hits(self, other, slack=0.015):
        if self.low >= other.high - .01 or other.low >= self.high - .01:
            return False
        for a in (self, other):
            for axis in ((a.c, -a.s), (a.s, a.c)):
                one = [p[0] * axis[0] + p[1] * axis[1] for p in self.corners]
                two = [p[0] * axis[0] + p[1] * axis[1] for p in other.corners]
                if max(one) - slack <= min(two) or max(two) - slack <= min(one):
                    return False
        return True


class Room(Scene):
    def __init__(self, house, name, rect, story, look, text):
        self.house, self.rect, self.story, self.look, self.text = house, rect, story, look, text
        self.cx, self.cz = (rect[0] + rect[2]) / 2, (rect[1] + rect[3]) / 2
        self.solids, self.wallspace, self.spots, self.lights = [], [], [], 0
        self.wide, self.deep = rect[2] - rect[0], rect[3] - rect[1]
        super().__init__(name, re.sub(r"(?<!^)([A-Z])", r"_\1", name).lower(), (self.wide, self.deep), 2 + len(house.rooms), [])
        self.doors, self.holes, self.bare, self.windows = [], [], [], []

    def wall_at(self, wall, along, out, yaw_only=False):
        half = {"N": (along, -self.deep / 2 + out), "S": (along, self.deep / 2 - out), "W": (-self.wide / 2 + out, along), "E": (self.wide / 2 - out, along)}
        return half[wall]

    def add(self, scene, x, z, yaw=0.0, y=0.0, name=None):
        self.put(scene, x, z, yaw, y, name)
        full = self.nodes["Furniture"][-1][0]
        if scene not in FLAT:
            for box in SIZES[scene]:
                self.solids.append(Solid(full, x, z, yaw, box, y))
        for i, (px, py, pz) in enumerate(SPOTS.get(scene, [])):
            c, s = math.cos(math.radians(yaw)), math.sin(math.radians(yaw))
            self.spots.append((full + "ABCD"[i], x + c * px + s * pz, y + py, z - s * px + c * pz, full))
        if scene in LIGHTS:
            lx, ly, lz, energy, reach = LIGHTS[scene]
            self.shine(full, x + lx, y + ly, z + lz, energy, reach)
        return full

    def shine(self, name, x, y, z, energy, reach, shadow=None):
        # every room has one or two lamps that throw shadows, the rest only adds light
        self.lamp(name + "Light", x, y, z, energy * self.look.get("bright", 1.0), reach, self.lights < (2 if self.wide * self.deep > 26 else 1) if shadow is None else shadow, self.look.get("tint", "Color(1, 0.7, 0.4, 1)"))
        self.lights += 1

    def furnish(self):
        """One thing per ";".  "N sofa 1.2" stands against the north wall, 1.2 to the right of its middle ("+0.1" further out,
        "y1.5" higher, "a20" turned).  "@ globe 1 2 a30" stands free.  "N:lamp 1", "N:picture3 0 1.0x0.6" and other decor hang on a wall.
        "pendant 0 1 d0.8" hangs from the ceiling.  "rug 0 1 3x2 a90" lies on the floor."""
        look = self.look
        rugs = 0
        for item in [part.strip() for part in self.text.replace("\n", " ").split(";") if part.strip()]:
            words = item.split()
            plain, options, sizes = [], {}, None
            for word in words[1:]:
                if re.fullmatch(r"-?\d*\.?\d+", word):
                    plain.append(float(word))
                elif re.fullmatch(r"\d*\.?\d+x\d*\.?\d+", word):
                    sizes = tuple(float(v) for v in word.split("x"))
                elif re.fullmatch(r"[ayd+]-?\d*\.?\d+", word):
                    options[word[0]] = float(word[1:])
                else:
                    plain.append(word)
            head = words[0]
            if head in WALLS and len(head) == 1:
                scene, along = plain[0], plain[1]
                yaw, box = YAW[head], span(scene)
                gap = 0.0 if scene in FLUSH else .035 if scene in ("bookshelf", "toy_shelf") else .02
                x, z = self.wall_at(head, along, options.get("+", 0) + gap - min(box[4], 0) if box[4] < 0 else options.get("+", 0) + gap)
                turned = Solid(scene, x, z, yaw + options.get("a", 0), box)
                into = {"N": (0, 1), "S": (0, -1), "W": (1, 0), "E": (-1, 0)}[head]  # a turned piece moves off the wall by itself
                deep = options.get("+", 0) + max(.02 - (cx * into[0] + cz * into[1] + (self.deep if head in "NS" else self.wide) / 2) for cx, cz in turned.corners) if options.get("a") else 0
                x, z = x + into[0] * deep, z + into[1] * deep
                self.add(scene, x, z, yaw + options.get("a", 0), options.get("y", 0))
                if scene in FLUSH:
                    self.bare.append((WALLS.index(head), along, box[1] - box[0] + .02))
                if box[2] + options.get("y", 0) < 1.6 and box[3] + options.get("y", 0) > 1.0:
                    self.wallspace.append((head, along + box[0], along + box[1], options.get("y", 0), options.get("y", 0) + box[3], scene))
            elif head == "@":
                self.add(plain[0], plain[1], plain[2], options.get("a", 0), options.get("y", 0))
            elif head == "rug":
                border, field, accent = look["rug"][rugs % len(look["rug"])]
                rugs += 1
                self.decor("Rug%s" % (rugs if rugs > 1 else ""), "rug", plain[0], .001 + .002 * rugs, plain[1], options.get("a", 0), size=sizes, medallion=sizes[0] * sizes[1] > 3.5, border=color(border), field=color(field), accent=color(accent))
            elif head == "washing":
                self.decor("Washing" + str(len(self.nodes["Decor"])), "sock_line", plain[0], 2.8, plain[1], options.get("a", 0), width=plain[2])
            elif head in ("pendant", "chandelier", "planets", "lantern"):
                drop = options.get("d", {"pendant": .8, "chandelier": .75, "planets": .6, "lantern": .55}[head])
                self.decor(head.title() + str(len(self.nodes["Decor"])), head, plain[0], 2.8, plain[1], drop=drop)
                self.shine(head.title() + str(self.lights), plain[0], 2.6 - drop, plain[1], {"pendant": 1.7, "chandelier": 2.3, "planets": 1.0, "lantern": 1.6}[head], {"pendant": 5.0, "chandelier": 7.0, "planets": 4.5, "lantern": 5.0}[head])
            elif len(head) > 2 and head[1] == ":":
                self.hang(head[0], head[2:], plain, sizes, options)
            else:
                raise SystemExit("%s %s: what is '%s'?" % (self.house.id, self.name, item))

    def hang(self, wall, kind, plain, sizes, options):
        along, x, z = plain[0], *self.wall_at(wall, plain[0], 0)
        number = str(len(self.nodes["Decor"]))
        half, low, high = .15, 1.6, 2.0
        if kind == "lamp":
            y = options.get("y", 1.75)
            self.decor("Lamp" + number, "wall_lamp", x, y, z, YAW[wall])
            lx, lz = self.wall_at(wall, along, .3)
            self.shine("Lamp" + number, lx, y + .11, lz, 1.15, 4.6)
        elif kind.startswith("picture"):
            sizes = sizes or (.7, .55)
            y = options.get("y", 1.7)
            half, low, high = sizes[0] / 2 + .04, y - sizes[1] / 2, y + sizes[1] / 2
            self.decor("Picture" + number, "picture_frame", x, y, z, YAW[wall], painting=int(kind[7:] or 0), size=sizes)
        else:
            wide, y, half, low, high, extra = {"mirror": (0, 1.7, .32, 1.3, 2.1, {}), "coat_rail": (1.5, 1.75, .8, 1.2, 1.9, {}), "towel_rail": (.8, 1.4, .45, 1.0, 1.5, {"towel": color(self.look["curtain"])}), "food_bowl": (0, 0, .2, 0, .1, {}),
                "ship_wheel": (0, 1.75, .48, 1.3, 2.2, {}), "life_ring": (0, 1.75, .4, 1.4, 2.1, {}), "chalkboard": (1.6, 1.6, .85, 1.1, 2.1, {}), "bunting": (2.4, 2.45, 0, 2.3, 2.5, {}), "shield": (0, 1.8, .35, 1.4, 2.2, {}),
                "pegboard": (1.6, 1.55, .85, 1.1, 2.0, {}), "star_chart": (1.5, 1.65, .8, 1.15, 2.15, {}), "cuckoo": (0, 1.8, .2, 1.4, 2.1, {}), "net": (1.6, 1.8, .85, 1.2, 2.3, {}), "porthole": (0, 1.65, .36, 1.3, 2.0, {}), "pipes": (2.4, 2.52, 1.2, 2.3, 2.75, {}), "gauges": (0, 1.75, .55, 1.5, 2.0, {}), "ship_bell": (0, 1.95, .16, 1.55, 2.15, {})}[kind]
            if wide:
                wide = plain[1] if len(plain) > 1 else wide
                half = 0 if kind == "bunting" else wide / 2 + .05
                extra = dict(extra, width=wide)
            y = options.get("y", y)
            self.decor(kind.title().replace("_", "") + number, kind, x, y, z, YAW[wall], **extra)
            if kind == "food_bowl":
                return
        if half:
            self.wallspace.append((wall, along - half, along + half, low, high, kind))

    def finish(self):
        look = self.look
        n = self.windows
        self.shell = ["size = Vector2(%s, %s)" % (num(self.wide), num(self.deep))]
        lists = lambda items: "Array[Vector3]([%s])" % ", ".join("Vector3(%s)" % ", ".join(num(v) for v in i) for i in items)
        self.shell.append("doorways = " + lists(self.doors))
        if n:
            self.shell.append("windows = " + lists(n))
        if self.bare:
            self.shell.append("bare = " + lists(self.bare))
        for key in ("holes", "ceiling_holes"):
            rects = [r for k, r in self.holes if k == key]
            if rects:
                self.shell.append("%s = Array[Rect2]([%s])" % (key, ", ".join("Rect2(%s)" % ", ".join(num(v) for v in r) for r in rects)))
        if self.house.stories > 1:
            self.shell.append("floor_thick = 0.1" if self.story else "ceiling_thick = 0.1")
        for key, value in {"wall_material": "paper_" + look["paper"] if "paper" in look else look["wall"], "floor_material": look["floor"], "tile_material": look.get("tiles")}.items():
            if value:
                self.shell.append('%s = "%s"' % (key, value))
        self.shell.append("lower_wall = %d" % look.get("lower", 1))
        self.shell.append("trim_color = " + color(look["trim"]))
        self.shell.append("ceiling_color = " + color(look.get("ceiling", "cbbfa9")))
        if look.get("beams"):
            self.shell.append("beams = true")
        for i, (wall, middle, wide) in enumerate(self.windows):
            x, z = self.wall_at(WALLS[wall], middle, 0)
            self.decor("Window%s" % (i + 1 if i else ""), "window", x, 1.65, z, YAW[WALLS[wall]], width=wide, curtain_color=color(look["curtain"]), valance=look.get("valance", True))
        self.moon(14)
        self.lamp("Fill", 0, 2.1, 0, look.get("fill", .6) * (.7 + self.wide * self.deep / 60), max(5.0, max(self.wide, self.deep) * .95), tint=look.get("fill_tint", "Color(0.78, 0.76, 0.85, 1)"))

    def photo(self):
        """The corner that sees the most, looking at the middle of what lies there."""
        best = None
        for sx in (-1, 1):
            for sz in (-1, 1):
                x, z = sx * (self.wide / 2 - .3), sz * (self.deep / 2 - .3)
                if any(s.high > 1.9 and s.gap(x, z) < (1.3 if s.name == "FrontDoor" else .25) for s in self.solids):
                    continue
                tx, tz = -sx * self.wide * .12, -sz * self.deep * .12
                way = math.atan2(tz - z, tx - x)
                seen = 0
                for _, px, py, pz, _ in self.spots:
                    turn = abs((math.atan2(pz - z, px - x) - way + math.pi) % (2 * math.pi) - math.pi)
                    far = math.hypot(px - x, pz - z)
                    blocked = any(s.high > py + .15 and s.high > 1.2 and any(s.gap(x + (px - x) * t / 20, z + (pz - z) * t / 20) == 0 and 2.55 + (py + .15 - 2.55) * t / 20 < s.high for t in range(1, 18)) for s in self.solids)
                    seen += (turn < .62 and far > 1.0) and not blocked
                # big things and lamps right in front of the lens
                near = sum(1 for s in self.solids if s.high > 1.5 and any(s.gap(x + math.cos(way + turn) * far, z + math.sin(way + turn) * far) == 0 for turn in (-.6, -.3, 0, .3, .6) for far in (.4, .7, 1.0, 1.3)))
                for w, lo, hi, low, high, _ in self.wallspace:
                    ox, oz = self.wall_at(w, (lo + hi) / 2, .1)
                    near += .5 * (high > 1.4 and .2 < math.hypot(ox - x, oz - z) < 1.1)
                near += 2 * any(s.name == "Stairs" and s.gap(x, z) < 2.1 for s in self.solids)  # not behind the stairs
                for wall, middle, _ in self.doors:
                    ox, oz = self.wall_at(WALLS[wall], middle, 0)
                    near += .5 * (math.hypot(ox - x, oz - z) < 1.15)
                if best is None or seen - near * 2 > best[5]:
                    best = (seen, x, z, tx, tz, seen - near * 2)
        # house_check.gd found something better by looking through the finished house
        found = CAMERAS.get(self.house.id, {}).get(self.name)
        if found:
            lost = [s for s in self.spots if s[0] in found["hidden"]]
            least = 4 if self.name == "LivingRoom" else 3
            while lost and len(self.spots) > least:
                self.spots.remove(lost.pop())
            self.seen = len(self.spots) - len(lost)
            self.marker("PhotoCamera", *found["camera"])
            self.marker("PhotoTarget", *found["target"])
            return
        if best is None:
            raise SystemExit("%s %s: no corner for the camera" % (self.house.id, self.name))
        self.seen = best[0]
        self.marker("PhotoCamera", best[1], 2.55, best[2])
        self.marker("PhotoTarget", best[3], .5, best[4])

    def write(self, folder):
        import mountain_house
        mountain_house.OUT, kept = folder, mountain_house.OUT
        super().write()
        mountain_house.OUT = kept


class House:
    def __init__(self, id, looks):
        self.id, self.looks, self.rooms, self.links, self.stairs, self.errors = id, looks, {}, [], [], []
        self.stories = 1

    def room(self, name, x0, z0, x1, z1, look, text="", story=0):
        self.rooms[name] = Room(self, name, (x0, z0, x1, z1), story, self.looks[look] if isinstance(look, str) else look, text)
        self.stories = max(self.stories, story + 1)

    def door(self, a, b, along, wide=1.1):
        a, b = self.rooms[a], self.rooms[b]
        for wall, i, j in (("E", 2, 0), ("W", 0, 2), ("S", 3, 1), ("N", 1, 3)):
            if abs(abs(a.rect[i] - b.rect[j]) - .2) < .01:
                side = WALLS.index(wall)
                flat = side % 2
                lo, hi = (max(a.rect[1], b.rect[1]), min(a.rect[3], b.rect[3])) if flat else (max(a.rect[0], b.rect[0]), min(a.rect[2], b.rect[2]))
                if along - wide / 2 - .09 >= lo - .001 and along + wide / 2 + .09 <= hi + .001:
                    a.doors.append((side, along - (a.cz if flat else a.cx), wide))
                    b.doors.append(((side + 2) % 4, along - (b.cz if flat else b.cx), wide))
                    self.links.append((a, b, side, along, wide))
                    return
        self.errors.append("no wall for the door %s-%s at %s" % (a.name, b.name, along))

    def window(self, room, wall, along, wide=1.4):
        r = self.rooms[room]
        r.windows.append((WALLS.index(wall), along - (r.cz if wall in "EW" else r.cx), wide))

    def stair(self, below, above, x0, z0, x1, z1, toward, open_sides):
        """Fills this rectangle. Goes up toward N, E, S or W. open_sides: the sides that need a railing."""
        a, b = self.rooms[below], self.rooms[above]
        middle = ((x0 + x1) / 2, (z0 + z1) / 2)
        run = z1 - z0 if toward in "NS" else x1 - x0
        wide = x1 - x0 if toward in "NS" else z1 - z0
        way = {"N": (0, -1), "S": (0, 1), "E": (1, 0), "W": (-1, 0)}[toward]
        foot = (middle[0] - way[0] * run / 2, middle[1] - way[1] * run / 2)
        head = (middle[0] + way[0] * run / 2, middle[1] + way[1] * run / 2)
        yaw = {"N": 0, "W": 90, "S": 180, "E": -90}[toward]
        slope = math.degrees(math.atan2(UP, run))
        if slope > 37 or wide < 1.1:
            self.errors.append("stairs too steep or narrow: %.1f degrees, %.2f wide" % (slope, wide))
        # seen while walking up: which sides are open
        left = {"N": "W", "W": "S", "S": "E", "E": "N"}[toward]
        right = {"N": "E", "E": "S", "S": "W", "W": "N"}[toward]
        script = a.load("res://world/furniture/parts/staircase.gd")
        a.nodes["Furniture"].append(("Stairs", '[node name="Stairs" type="StaticBody3D" parent="Furniture"]\ntransform = %s\nscript = %s\nrun = %s\nwidth = %s\nopen_left = %s\nopen_right = %s\ncarpet = %s\n' % (
            place(foot[0] - a.cx, 0, foot[1] - a.cz, yaw), script, num(run), num(wide), str(left in open_sides).lower(), str(right in open_sides).lower(), color(a.look["rug"][0][1]))))
        a.holes.append(("ceiling_holes", (x0 - a.cx, z0 - a.cz, x1 - x0, z1 - z0)))
        b.holes.append(("holes", (x0 - b.cx, z0 - b.cz, x1 - x0, z1 - z0)))
        a.solids.append(Solid("Stairs", middle[0] - a.cx, middle[1] - a.cz, 0, (x0 - middle[0], x1 - middle[0], 0, 2.8, z0 - middle[1], z1 - middle[1])))
        # upstairs: railings around the hole, except where the stairs arrive
        back = {"N": "S", "S": "N", "E": "W", "W": "E"}[toward]
        script = b.load("res://world/furniture/parts/balustrade.gd")
        for side in open_sides + back:
            sx, sz = {"N": (middle[0], z0), "S": (middle[0], z1), "W": (x0, middle[1]), "E": (x1, middle[1])}[side]
            ox, oz = {"N": (0, -.05), "S": (0, .05), "W": (-.05, 0), "E": (.05, 0)}[side]
            long = (x1 - x0 if side in "NS" else z1 - z0)
            b.nodes["Furniture"].append(("Balustrade" + side, '[node name="Balustrade%s" type="StaticBody3D" parent="Furniture"]\ntransform = %s\nscript = %s\nlength = %s\n' % (side, place(sx + ox - b.cx, 0, sz + oz - b.cz, YAW[side]), script, num(long + (.1 if side == back and open_sides else 0)))))
            b.solids.append(Solid("Balustrade", sx + ox - b.cx, sz + oz - b.cz, YAW[side], (-long / 2, long / 2, 0, 1, -.05, .05)))
        b.solids.append(Solid("Stairwell", middle[0] - b.cx, middle[1] - b.cz, 0, (x0 - middle[0], x1 - middle[0], -3, .02, z0 - middle[1], z1 - middle[1])))
        self.stairs.append(((x0, z0, x1 - x0, z1 - z0), foot, head, a, b))

    def markers(self, **places):
        self.places = places

    def build(self):
        front = next(r for r in self.rooms.values() if r.story == 0 and r.rect[0] < FRONT_X < r.rect[2] and abs(r.rect[3] - FRONT_Z) < .01)
        x = FRONT_X - front.cx
        front.doors.append((2, x, .98))
        front.bare.append((2, x, 1.15))
        front.put("door", x + .49, front.deep / 2 - .02, 92, name="FrontDoor")
        front.solids.append(Solid("FrontDoor", x + .49, front.deep / 2 - .02, 92, (0, .95, 0, 2.1, -.03, .03)))
        front.decor("DoorCasing", "door_casing", x, 0, front.deep / 2, 180, backing=False)
        for r in self.rooms.values():
            r.furnish()
            r.finish()

    # --- does it work? ---

    def check(self):
        wrong = list(self.errors)
        say = lambda r, text: wrong.append("%s %s: %s" % (self.id, r.name, text))
        for r in self.rooms.values():
            for i, a in enumerate(r.solids):
                for corner in a.corners:
                    if abs(corner[0]) > r.wide / 2 + .01 or abs(corner[1]) > r.deep / 2 + .01:
                        if a.name not in ("FrontDoor", "Balustrade"):
                            say(r, "%s sticks through a wall" % a.name)
                            break
                for b in r.solids[i + 1:]:
                    if a.name != b.name and "Stairwell" not in (a.name, b.name) and a.hits(b):
                        say(r, "%s and %s overlap" % (a.name, b.name))
            for wall, middle, wide in r.doors:
                x, z = r.wall_at(WALLS[wall], middle, .3)
                zone = Solid("door", x, z, 0, (-wide / 2, wide / 2, .05, 2, -.3, .3) if wall % 2 == 0 else (-.3, .3, .05, 2, -wide / 2, wide / 2))
                for s in r.solids:
                    if s.name != "FrontDoor" and s.low < 2 and s.hits(zone):
                        say(r, "%s is in the doorway %s" % (s.name, WALLS[wall]))
                for w, lo, hi, _, _, what in r.wallspace:
                    if w == WALLS[wall] and lo < middle + wide / 2 + .1 and hi > middle - wide / 2 - .1 and what not in ("bunting", "pipes"):
                        say(r, "%s hangs in the doorway %s" % (what, w))
            for wall, middle, wide in r.windows:
                for w, lo, hi, _, top, what in r.wallspace:
                    if w == WALLS[wall] and lo < middle + wide / 2 + .1 and hi > middle - wide / 2 - .1:
                        say(r, "%s covers the window %s" % (what, w))
                for wall2, middle2, wide2 in r.doors:
                    if wall == wall2 and abs(middle - middle2) < (wide + wide2) / 2 + .15:
                        say(r, "window and door share a place")
            for i, (w, lo, hi, low, high, what) in enumerate(r.wallspace):
                for w2, lo2, hi2, low2, high2, what2 in r.wallspace[i + 1:]:
                    if w == w2 and lo < hi2 - .01 and lo2 < hi - .01 and low < high2 and low2 < high:
                        say(r, "%s and %s share the wall %s" % (what, what2, w))
        # walk through the whole house from the front door
        free, grids = {}, {}
        for r in self.rooms.values():
            nx, nz = int(r.wide / CELL), int(r.deep / CELL)
            low = [s for s in r.solids if s.low < 1.6 and s.name not in ("Stairwell",)] + [s for s in r.solids if s.name == "Stairwell"]
            for i in range(nx + 1):
                for k in range(nz + 1):
                    x, z = -r.wide / 2 + i * CELL, -r.deep / 2 + k * CELL
                    inside = abs(x) <= r.wide / 2 - AGENT and abs(z) <= r.deep / 2 - AGENT
                    in_door = any((abs((x if w % 2 == 0 else z) - m) <= wide / 2 - AGENT) and ((z, x, z, x)[w] * (-1, 1, 1, -1)[w]) > 0 for w, m, wide in r.doors)
                    if (inside or in_door) and all(s.gap(x, z) >= (AGENT if s.high > .1 else .05) for s in low):
                        free[(r.name, i, k)] = False
            grids[r.name] = (nx, nz)
        front = next(r for r in self.rooms.values() if any(s.name == "FrontDoor" for s in r.solids))
        cell = lambda r, x, z: (r.name, round((x + r.wide / 2) / CELL), round((z + r.deep / 2) / CELL))
        start = min((c for c in free if c[0] == front.name), key=lambda c: math.hypot(-front.wide / 2 + c[1] * CELL - (FRONT_X - front.cx), -front.deep / 2 + c[2] * CELL - (front.deep / 2 - .3)))
        jumps = {}
        def join(r, x, z, r2, x2, z2):
            a = [c for c in free if c[0] == r.name and math.hypot(-r.wide / 2 + c[1] * CELL - x, -r.deep / 2 + c[2] * CELL - z) < .25]
            b = [c for c in free if c[0] == r2.name and math.hypot(-r2.wide / 2 + c[1] * CELL - x2, -r2.deep / 2 + c[2] * CELL - z2) < .25]
            for c in a:
                jumps.setdefault(c, []).extend(b)
            for c in b:
                jumps.setdefault(c, []).extend(a)
        for a, b, side, along, _ in self.links:
            x, z = a.wall_at(WALLS[side], along - (a.cz if side % 2 else a.cx), 0)
            x2, z2 = b.wall_at(WALLS[(side + 2) % 4], along - (b.cz if side % 2 else b.cx), 0)
            join(a, x, z, b, x2, z2)
        for _, foot, head, a, b in self.stairs:
            dx, dz = head[0] - foot[0], head[1] - foot[1]
            size = math.hypot(dx, dz)
            dx, dz = dx / size * .45, dz / size * .45
            join(a, foot[0] - dx - a.cx, foot[1] - dz - a.cz, b, head[0] + dx - b.cx, head[1] + dz - b.cz)
        todo, seen = [start], {start}
        while todo:
            c = todo.pop()
            for n in [(c[0], c[1] + dx, c[2] + dz) for dx, dz in ((1, 0), (-1, 0), (0, 1), (0, -1))] + jumps.get(c, []):
                if n in free and n not in seen:
                    seen.add(n)
                    todo.append(n)
        if os.environ.get("MAP") in self.rooms:  # look at one room: . reached, x not, blank blocked
            r = self.rooms[os.environ["MAP"]]
            for k in range(int(r.deep / CELL) + 1):
                print("".join(" " if (r.name, i, k) not in free else "." if (r.name, i, k) in seen else "x" for i in range(int(r.wide / CELL) + 1)) + "|")
        for r in self.rooms.values():
            mine = [(-r.wide / 2 + c[1] * CELL, -r.deep / 2 + c[2] * CELL) for c in seen if c[0] == r.name]
            total = sum(1 for c in free if c[0] == r.name)
            if not mine:
                say(r, "nobody can get in")
                continue
            if len(mine) < total * .93:
                say(r, "only %d of %d places can be reached" % (len(mine), total))
            for wall, middle, _ in r.doors:
                x, z = r.wall_at(WALLS[wall], middle, .15)
                if not any(math.hypot(x - a, z - b) < .3 for a, b in mine):
                    say(r, "the doorway %s %.1f is cut off" % (WALLS[wall], middle))
            kept = []
            for name, x, y, z, owner in r.spots:
                near = min(math.hypot(x - a, z - b) for a, b in mine)
                covered = [s.name for s in r.solids if s.name != owner and s.low < y + .3 and s.high > y + .02 and s.gap(x, z) < .16]
                own = [s for s in r.solids if s.name == owner and s.high > y + .05 and s.low < y + .3 and s.gap(x, z) < .1 and "Shelf" not in owner and "shelf" not in owner]
                if near <= REACH + (.05 if r.name == "Hallway" else 0) and not covered:
                    kept.append((name, x, y, z, owner))
                elif os.environ.get("TALK"):
                    print("   ", self.id, r.name, "drops", name, "near %.2f" % near, covered)
            r.spots = kept
            if len(kept) < (5 if r.name == "LivingRoom" else 3) and r.text:
                say(r, "only %d places for items" % len(kept))
            r.climb = sum(1 for wall, middle, wide in r.windows if any(math.hypot(a - r.wall_at(WALLS[wall], middle, .5)[0], b - r.wall_at(WALLS[wall], middle, .5)[1]) < .3 for a, b in mine))
        for story in range(self.stories):
            if sum(r.climb for r in self.rooms.values() if r.story == story and hasattr(r, "climb")) < 2:
                wrong.append("%s: fewer than two windows to climb through on story %d" % (self.id, story))
            if not any(n.startswith(("Wardrobe", "Bed", "Desk", "HerringBarrel", "TorpedoTube")) for r in self.rooms.values() if r.story == story for n, _ in r.nodes["Furniture"]):
                wrong.append("%s: nowhere to hide on story %d" % (self.id, story))
        for name in ("HallDoor", "DogBed", "PlayerSpawn", "Exit"):
            room, x, z = self.places[name]
            r = self.rooms[room]
            if not any(math.hypot(x - a, z - b) < .2 for a, b in [(-r.wide / 2 + c[1] * CELL, -r.deep / 2 + c[2] * CELL) for c in seen if c[0] == room]):
                wrong.append("%s: %s is not on free floor" % (self.id, name))
        return wrong

    def write(self):
        folder = "world/house/%s/" % self.id
        os.makedirs(folder, exist_ok=True)
        text = ["[gd_scene format=3]\n"]
        body = ['[node name="House" type="Node3D"]\n', '[node name="Rooms" type="Node3D" parent="."]\n']
        for i, r in enumerate(self.rooms.values()):
            r.photo()
            for name, x, y, z, _ in r.spots:
                r.spot(name, x, y, z)
            r.write(folder)
            text.append('[ext_resource type="PackedScene" path="res://%s%s.tscn" id="%d"]' % (folder, r.file, i + 1))
            body.append('[node name="%s" parent="Rooms" instance=ExtResource("%d")]\ntransform = %s\n' % (r.name, i + 1, place(r.cx, UP * r.story, r.cz)))
        spots = {"LootStart": (FRONT_X, .5, 2.6), "Exit": None, "PlayerSpawn": None, "HallDoor": None, "DogBed": None}
        for name, at in spots.items():
            if at is None:
                room, x, z = self.places[name]
                r = self.rooms[room]
                at = (r.cx + x, UP * r.story + (.05 if name == "PlayerSpawn" else 0), r.cz + z)
            body.append('[node name="%s" type="Marker3D" parent="."]\ntransform = %s\n' % (name, place(*at)))
        old = open("world/house/house.tscn", encoding="utf-8").read()
        text += [m[0] for m in re.finditer(r'\[ext_resource (?![^\n]*PackedScene)[^\n]*\]', old)]
        subs = "\n\n".join(m[0].strip() for m in re.finditer(r'\[sub_resource .*?(?=\n\[)', old, re.S))
        sky = re.search(r'\[node name="WorldEnvironment".*?(?=\n\[|\Z)', old, re.S)[0]
        body.append(re.sub(r" unique_id=\d+", "", sky).strip() + "\n")
        open(folder + "house.tscn", "w", newline="\n").write("\n".join(text) + "\n\n" + subs + "\n\n" + "\n".join(body))

    def plan(self):
        rooms = ",\n".join('\t\t"%s": [Rect2(%s), %d]' % (r.name, ", ".join(num(v) for v in (r.rect[0], r.rect[1], r.wide, r.deep)), r.story) for r in self.rooms.values())
        stairs = ", ".join('{"rect": Rect2(%s), "bottom": Vector3(%s, 0, %s), "top": Vector3(%s, 3, %s)}' % (", ".join(num(v) for v in rect), num(foot[0]), num(foot[1]), num(head[0]), num(head[1])) for rect, foot, head, _, _ in self.stairs)
        return 'const %s := {\n\t"scene": "res://world/house/%s/house.tscn",\n\t"rooms": {\n%s},\n\t"stairs": [%s],\n}\n' % (self.id.upper(), self.id, rooms, stairs)


def papers(all):
    """Name -> (base, motif, gold, pattern) as wallpaper files."""
    for name, (base, motif, gold, pattern) in all.items():
        flat = lambda text: ", ".join("%.3f" % (int(text[i:i + 2], 16) / 255) for i in (0, 2, 4)) + ", 1"
        open(PAPERS % name, "w", newline="\n").write('[gd_resource type="ShaderMaterial" load_steps=3 format=3]\n\n[ext_resource type="Shader" path="res://world/materials/wallpaper.gdshader" id="1"]\n[ext_resource type="Texture2D" path="res://world/materials/noise.tres" id="2"]\n\n[resource]\nshader = ExtResource("1")\nshader_parameter/noise_tex = ExtResource("2")\nshader_parameter/base_color = Color(%s)\nshader_parameter/motif_color = Color(%s)\nshader_parameter/gold_color = Color(%s)\nshader_parameter/pattern = %d\n' % (flat(base), flat(motif), flat(gold), pattern))


def flat(text):
    return ", ".join("%.3f" % (int(text[i:i + 2], 16) / 255) for i in (0, 2, 4)) + ", 1"


def floors(planks, tiles):
    """Name -> tint of the planks; name -> (colour, colour, size, chessboard, shift of every other row) of the tiles."""
    base = open("world/materials/floor_oak.tres", encoding="utf-8").read()
    head = lambda text: re.sub(r' uid="uid://[a-z0-9]+"', "", text, count=1)
    for name, tint in planks.items():
        text = re.sub(r"shader_parameter/tint = [^\n]*", "shader_parameter/tint = Color(%s, 1)" % ", ".join(num(v) for v in tint), head(base))
        open("world/materials/planks_%s.tres" % name, "w", newline="\n").write(text)
    for name, (one, two, size, checker, shift) in tiles.items():
        size = size if isinstance(size, tuple) else (size, size)
        grout = {"pine": "6e4526", "iceblocks": "8fbfd6", "icefloor": "e8f6fc", "star": "c9a55a", "plates": "4a6048", "rustplates": "7a4a34", "blueplates": "3e5a68", "grating": "2f3436"}.get(name, "a89f90")
        rough = {"pine": .75, "iceblocks": .3, "icefloor": .12, "slate": .6, "plates": .42, "rustplates": .5, "blueplates": .42, "grating": .5}.get(name, .22)
        open("world/materials/tiles_%s.tres" % name, "w", newline="\n").write(TILE % (flat(one), flat(two), flat(grout), num(size[0]), num(size[1]), checker, num(shift), num(rough)) + ("shader_parameter/rivets = 0.17\n" if name.endswith("plates") else ""))


TILE = """[gd_resource type="ShaderMaterial" load_steps=3 format=3]

[ext_resource type="Shader" path="res://world/materials/tiles.gdshader" id="1"]
[ext_resource type="Texture2D" path="res://world/materials/noise.tres" id="2"]

[resource]
shader = ExtResource("1")
shader_parameter/noise_tex = ExtResource("2")
shader_parameter/color_a = Color(%s)
shader_parameter/color_b = Color(%s)
shader_parameter/grout = Color(%s)
shader_parameter/tile = Vector2(%s, %s)
shader_parameter/checker = %s
shader_parameter/brick_offset = %s
shader_parameter/roughness = %s
"""
