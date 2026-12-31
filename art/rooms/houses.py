"""The houses with a plan of their own. Run from the project folder:  python art/rooms/houses.py [house ...]
Writes world/house/<house>/, the wallpapers, and the plans in shared/house_plan.gd. Stops when something does not work."""
import os
import re
import sys

sys.path.insert(0, os.path.dirname(__file__))
from house_kit import House, floors, papers
from house_looks import LOOKS, PAPERS, PLANKS, TEXT, TILES

PLANS = {}


def plan(function):
    PLANS[function.__name__] = function
    return function


def start(id):
    house = House(id, LOOKS[id])
    text = TEXT.get(id, {})
    kept = house.room
    house.room = lambda name, x0, z0, x1, z1, look, story=0: kept(name, x0, z0, x1, z1, look, text.get(name, ""), story)
    return house


@plan
def townhouse():
    """Tall and narrow: the stairs go up right behind the front door."""
    h = start("townhouse")
    h.room("LivingRoom", -2.0, -4.0, 2.4, 4.0, "living")
    h.room("Hallway", 2.6, -4.0, 5.2, 4.0, "hall")
    h.room("Study", 5.4, -2.0, 9.6, 4.0, "study")
    h.room("Kitchen", -2.0, -8.8, 5.2, -4.2, "kitchen")
    h.room("DiningRoom", 5.4, -8.8, 9.6, -2.2, "dining")
    h.room("Landing", 2.6, -4.0, 5.2, 4.0, "hall", 1)
    h.room("Bedroom", 5.4, -3.2, 9.6, 4.0, "bedroom", 1)
    h.room("Bathroom", 5.4, -8.8, 9.6, -3.4, "bathroom", 1)
    h.room("SewingRoom", -2.0, -4.0, 2.4, 4.0, "sewing", 1)
    h.room("GuestRoom", -2.0, -8.8, 5.2, -4.2, "guest", 1)
    h.stair("Hallway", "Landing", 2.6, -3.0, 3.75, 1.2, "N", "E")
    for link in (("Hallway", "LivingRoom", 2.6), ("Hallway", "Study", 1.4), ("Hallway", "Kitchen", 4.5), ("LivingRoom", "Kitchen", .2), ("Kitchen", "DiningRoom", -6.4), ("DiningRoom", "Study", 7.4),
                 ("Landing", "GuestRoom", 4.5), ("Landing", "Bedroom", 2.4), ("Landing", "SewingRoom", 2.4), ("SewingRoom", "GuestRoom", .2), ("GuestRoom", "Bathroom", -6.4), ("Bathroom", "Bedroom", 7.4)):
        h.door(*link)
    for w in (("LivingRoom", "W", -.6, 1.6), ("Study", "E", 1.4), ("Kitchen", "W", -6.6), ("Kitchen", "N", 2.6), ("DiningRoom", "E", -5.6), ("SewingRoom", "W", .4, 1.6), ("GuestRoom", "W", -6.6), ("GuestRoom", "N", 2.8),
              ("Bathroom", "E", -5.8, 1.1), ("Bedroom", "E", 1.8), ("Bedroom", "S", 7.5), ("Landing", "S", 4.4, 1.0)):
        h.window(*w)
    h.markers(HallDoor=("Bedroom", -1.0, .6), DogBed=("Hallway", .6, -3.2), PlayerSpawn=("Hallway", .5, 2.2), Exit=("Hallway", .05, 3.3))
    return h


@plan
def manor():
    """A great hall with a library, a dining room and a glass conservatory. The stairs go up to the eggs."""
    h = start("manor")
    h.room("LivingRoom", -4.5, -2.4, 1.4, 4.0, "living")
    h.room("Hallway", 1.6, -6.0, 6.4, 4.0, "hall")
    h.room("Study", -4.5, -10.6, 1.4, -2.6, "study")
    h.room("Kitchen", 6.6, -1.2, 11.2, 4.0, "kitchen")
    h.room("Conservatory", 6.6, -6.0, 11.2, -1.4, "garden")
    h.room("Bathroom", 1.6, -10.6, 4.4, -6.2, "bathroom")
    h.room("DiningRoom", 4.6, -10.6, 11.2, -6.2, "dining")
    h.room("Gallery", 1.6, -6.0, 6.4, 4.0, "hall", 1)
    h.room("Bedroom", -4.5, -2.4, 1.4, 4.0, "bedroom", 1)
    h.room("EggRoom", -4.5, -10.6, 1.4, -2.6, "eggs", 1)
    h.room("MusicRoom", 6.6, -1.2, 11.2, 4.0, "music", 1)
    h.stair("Hallway", "Gallery", 1.6, -3.55, 2.9, .65, "N", "E")
    for link in (("Hallway", "LivingRoom", 1.4, 1.3), ("Hallway", "Study", -4.4), ("Hallway", "Kitchen", 1.4), ("Hallway", "Conservatory", -3.8, 1.3), ("Hallway", "Bathroom", 2.7), ("Hallway", "DiningRoom", 5.5),
                 ("LivingRoom", "Study", -2.6), ("Kitchen", "Conservatory", 8.0), ("Conservatory", "DiningRoom", 8.0),
                 ("Gallery", "Bedroom", 2.3), ("Gallery", "EggRoom", -4.4), ("Gallery", "MusicRoom", 1.4), ("Bedroom", "EggRoom", -2.6)):
        h.door(*link)
    for w in (("LivingRoom", "W", .8, 1.6), ("Study", "W", -5.4), ("Study", "N", -1.6, 1.6), ("Kitchen", "E", 1.4), ("Conservatory", "E", -4.8, 1.4), ("Conservatory", "E", -2.6, 1.4), ("DiningRoom", "N", 8.6), ("Bathroom", "N", 3.0, 1.0),
              ("Bedroom", "W", .8, 1.6), ("Bedroom", "S", -1.6), ("EggRoom", "W", -5.4), ("EggRoom", "N", -1.6, 1.6), ("Gallery", "S", 4.0, 1.6), ("Gallery", "E", -3.8), ("MusicRoom", "E", 1.4), ("MusicRoom", "S", 8.9)):
        h.window(*w)
    h.markers(HallDoor=("Bedroom", 1.7, .2), DogBed=("Hallway", 1.2, .9), PlayerSpawn=("Hallway", 0, 3.3), Exit=("Hallway", -.05, 4.2))
    return h


@plan
def lighthouse():
    """You walk straight into the living room. Behind it runs a corridor with the stairs up to the lamp."""
    h = start("lighthouse")
    h.room("LivingRoom", 1.2, -2.4, 9.0, 4.0, "living")
    h.room("Kitchen", -2.4, -2.4, 1.0, 4.0, "kitchen")
    h.room("Hallway", -2.4, -5.2, 9.0, -2.6, "hall")
    h.room("Study", -2.4, -10.2, 2.4, -5.4, "study")
    h.room("Bathroom", 2.6, -10.2, 5.6, -5.4, "bathroom")
    h.room("BoatRoom", 5.8, -10.2, 9.0, -5.4, "boat")
    h.room("Landing", 1.2, -5.2, 9.0, -2.6, "hall", 1)
    h.room("Bedroom", 1.2, -2.4, 5.0, 4.0, "bedroom", 1)
    h.room("LampRoom", 5.2, -2.4, 9.0, 4.0, "lamp", 1)
    h.stair("Hallway", "Landing", 2.0, -5.2, 6.2, -4.05, "E", "S")
    for link in (("LivingRoom", "Kitchen", 1.4), ("LivingRoom", "Hallway", 2.2), ("LivingRoom", "Hallway", 7.8), ("Kitchen", "Hallway", -.7), ("Hallway", "Study", .3), ("Hallway", "BoatRoom", 7.6), ("Study", "Bathroom", -6.6), ("Bathroom", "BoatRoom", -6.6),
                 ("Landing", "Bedroom", 2.2), ("Landing", "LampRoom", 7.6), ("Bedroom", "LampRoom", 2.4)):
        h.door(*link)
    for w in (("LivingRoom", "E", 1.0, 1.6), ("Kitchen", "W", 1.0), ("Study", "W", -7.6), ("Study", "N", .4), ("Bathroom", "N", 4.1, 1.0), ("BoatRoom", "E", -7.6), ("LampRoom", "E", .6, 1.9), ("LampRoom", "S", 7.1, 1.6), ("Bedroom", "W", .8), ("Landing", "E", -3.7, 1.1)):
        h.window(*w)
    h.markers(HallDoor=("Bedroom", -.9, -1.2), DogBed=("Hallway", 5.0, -.6), PlayerSpawn=("LivingRoom", -1.2, 2.2), Exit=("LivingRoom", -1.15, 2.4))
    return h


@plan
def mansion():
    """The biggest one: a grand staircase, a dining hall, and a ballroom upstairs."""
    h = start("mansion")
    h.room("LivingRoom", -4.5, -5.0, .8, 4.0, "living")
    h.room("Hallway", 1.0, -5.0, 7.0, 4.0, "hall")
    h.room("Kitchen", 7.2, -5.0, 11.2, 4.0, "kitchen")
    h.room("Study", -4.5, -10.6, 3.2, -5.2, "study")
    h.room("DiningRoom", 3.4, -10.6, 11.2, -5.2, "dining")
    h.room("Gallery", 1.0, -5.0, 7.0, 4.0, "hall", 1)
    h.room("Bedroom", -4.5, -5.0, .8, 4.0, "bedroom", 1)
    h.room("GuestRoom", 7.2, -5.0, 11.2, 4.0, "guest", 1)
    h.room("Bathroom", -4.5, -10.6, 1.4, -5.2, "bathroom", 1)
    h.room("Ballroom", 1.6, -10.6, 11.2, -5.2, "ball", 1)
    h.stair("Hallway", "Gallery", 5.5, -2.9, 7.0, 1.4, "N", "W")
    for link in (("Hallway", "LivingRoom", 1.6, 1.5), ("Hallway", "Kitchen", 2.8), ("Hallway", "Kitchen", -4.0), ("Hallway", "Study", 2.1), ("Hallway", "DiningRoom", 5.4, 1.3), ("LivingRoom", "Study", -2.2), ("Kitchen", "DiningRoom", 9.0), ("Study", "DiningRoom", -8.0),
                 ("Gallery", "Bedroom", 1.6, 1.3), ("Gallery", "GuestRoom", -4.0), ("Gallery", "Ballroom", 3.2, 1.5), ("Bedroom", "Bathroom", -2.2), ("GuestRoom", "Ballroom", 9.0), ("Bathroom", "Ballroom", -8.0)):
        h.door(*link)
    for w in (("LivingRoom", "W", -1.6), ("LivingRoom", "W", 1.6), ("Kitchen", "E", .4), ("Study", "W", -7.6), ("Study", "N", -.6, 1.6), ("DiningRoom", "N", 5.4), ("DiningRoom", "N", 9.2), ("Bedroom", "W", .8, 1.6), ("Bedroom", "S", -2.0), ("GuestRoom", "E", .6), ("GuestRoom", "S", 9.2),
              ("Bathroom", "N", -1.6, 1.1), ("Ballroom", "N", 4.4, 1.6), ("Ballroom", "N", 8.4, 1.6), ("Ballroom", "E", -7.8), ("Gallery", "S", 3.0, 1.6)):
        h.window(*w)
    h.markers(HallDoor=("Bedroom", 1.2, .4), DogBed=("Hallway", -1.8, -1.0), PlayerSpawn=("Hallway", -.4, 2.8), Exit=("Hallway", -.05, 3.7))
    return h


@plan
def toyworks():
    """A toy shop in front, the big workshop behind it."""
    h = start("toyworks")
    h.room("LivingRoom", -4.5, -1.6, 1.0, 4.0, "living")
    h.room("Hallway", 1.2, -1.6, 7.0, 4.0, "hall")
    h.room("Kitchen", 7.2, -1.6, 11.2, 4.0, "kitchen")
    h.room("Workshop", -4.5, -9.4, 3.0, -1.8, "work")
    h.room("Study", 3.2, -5.4, 7.4, -1.8, "study")
    h.room("Bathroom", 3.2, -9.4, 7.4, -5.6, "bathroom")
    h.room("Bedroom", 7.6, -9.4, 11.2, -1.8, "bedroom")
    for link in (("Hallway", "LivingRoom", 1.0), ("Hallway", "Kitchen", 1.0), ("Hallway", "Workshop", 2.1), ("Hallway", "Study", 5.2), ("LivingRoom", "Workshop", -2.6), ("Workshop", "Study", -3.4), ("Workshop", "Bathroom", -7.0), ("Bathroom", "Bedroom", -7.0), ("Study", "Bedroom", -3.0), ("Kitchen", "Bedroom", 9.0)):
        h.door(*link)
    for w in (("LivingRoom", "W", 1.2, 1.6), ("Kitchen", "E", 1.6), ("Workshop", "W", -5.6, 1.9), ("Workshop", "N", -.6, 1.9), ("Bathroom", "N", 4.4, 1.1), ("Bedroom", "E", -5.4), ("Bedroom", "N", 9.8, 1.2)):
        h.window(*w)
    h.markers(HallDoor=("Bedroom", -.9, .6), DogBed=("Hallway", -1.7, 1.4), PlayerSpawn=("Hallway", -.2, 1.4), Exit=("Hallway", -.15, 2.1))
    return h


@plan
def igloo():
    """A snow tunnel leads into one big round-feeling room in the middle. Everything else lies around it."""
    h = start("igloo")
    h.room("LivingRoom", .4, -5.6, 7.6, .4, "living")
    h.room("Hallway", 2.8, .6, 5.2, 4.0, "hall")
    h.room("Pantry", .4, .6, 2.6, 4.0, "pantry")
    h.room("Sauna", 5.4, .6, 7.6, 4.0, "sauna")
    h.room("Kitchen", -4.2, -4.2, .2, 4.0, "kitchen")
    h.room("Study", -4.2, -9.6, .2, -4.4, "study")
    h.room("FishingRoom", .4, -9.6, 7.6, -5.8, "fish")
    h.room("Bathroom", 7.8, -2.0, 11.4, 4.0, "bathroom")
    h.room("Bedroom", 7.8, -9.6, 11.4, -2.2, "bedroom")
    for link in (("Hallway", "LivingRoom", 4.0, 1.4), ("Hallway", "Pantry", 1.6), ("Hallway", "Sauna", 1.6), ("Pantry", "Kitchen", 1.6), ("Sauna", "Bathroom", 1.6), ("LivingRoom", "Kitchen", -2.2), ("LivingRoom", "Bathroom", -.9), ("LivingRoom", "Bedroom", -3.6),
                 ("LivingRoom", "FishingRoom", 4.0, 1.4), ("FishingRoom", "Study", -7.0), ("FishingRoom", "Bedroom", -7.0), ("Kitchen", "Study", -2.8)):
        h.door(*link)
    for w in (("Kitchen", "W", .4, 1.6), ("Study", "W", -7.0), ("Study", "N", -2.4), ("FishingRoom", "N", 2.2, 1.6), ("FishingRoom", "N", 5.8, 1.6), ("Bedroom", "E", -5.0), ("Bathroom", "E", .8, 1.1)):
        h.window(*w)
    h.markers(HallDoor=("Bedroom", -.9, 1.4), DogBed=("LivingRoom", 2.4, 2.2), PlayerSpawn=("Hallway", -.2, 0), Exit=("Hallway", -.05, 1.0))
    return h


@plan
def observatory():
    """A wide ground floor, and a tower in the middle with the maps and the big telescope."""
    h = start("observatory")
    h.room("LivingRoom", -3.8, -3.4, 1.2, 4.0, "living")
    h.room("Hallway", 1.4, -3.4, 6.6, 4.0, "hall")
    h.room("Kitchen", 6.8, -3.4, 10.8, 4.0, "kitchen")
    h.room("Study", -3.8, -9.4, 3.4, -3.6, "study")
    h.room("Bathroom", 3.6, -9.4, 6.6, -3.6, "bathroom")
    h.room("Bedroom", 6.8, -9.4, 10.8, -3.6, "bedroom")
    h.room("MapRoom", 1.4, -3.4, 6.6, 4.0, "map", 1)
    h.room("StarRoom", 1.4, -9.4, 6.6, -3.6, "star", 1)
    h.stair("Hallway", "MapRoom", 1.4, -2.4, 2.6, 1.8, "N", "E")
    for link in (("Hallway", "LivingRoom", 2.75), ("Hallway", "Kitchen", .4), ("Hallway", "Study", 2.5), ("Hallway", "Bathroom", 5.2), ("LivingRoom", "Study", -1.6), ("Study", "Bathroom", -6.4), ("Bathroom", "Bedroom", -6.4), ("Kitchen", "Bedroom", 8.4), ("MapRoom", "StarRoom", 4.4, 1.4)):
        h.door(*link)
    for w in (("LivingRoom", "W", .6, 1.6), ("Kitchen", "E", .6), ("Study", "W", -6.6), ("Study", "N", .6, 1.6), ("Bathroom", "N", 5.0, 1.0), ("Bedroom", "E", -6.4), ("MapRoom", "E", .8), ("MapRoom", "S", 3.6, 1.6), ("StarRoom", "E", -6.5, 1.6), ("StarRoom", "W", -6.5, 1.6)):
        h.window(*w)
    h.markers(HallDoor=("Bedroom", -1.0, .6), DogBed=("Hallway", 1.6, -2.2), PlayerSpawn=("Hallway", .2, 2.2), Exit=("Hallway", -.05, 3.0))
    return h


@plan
def houseboat():
    """Long and low like a boat: a promenade along the side, the cabins behind it in a row, and the wheelhouse in the bow."""
    h = start("houseboat")
    h.room("LivingRoom", 2.4, -5.2, 8.0, 1.8, "saloon")
    h.room("Hallway", -5.4, 2.0, 8.0, 4.0, "deck")
    h.room("Kitchen", -1.4, -1.8, 2.2, 1.8, "galley")
    h.room("EngineRoom", -5.4, -1.4, -1.6, 1.8, "engine")
    h.room("Bedroom", -5.4, -5.2, -1.6, -1.6, "cabin")
    h.room("Bathroom", -1.4, -5.2, 2.2, -2.0, "bathroom")
    h.room("Wheelhouse", 8.2, -4.0, 11.8, 4.0, "wheel")
    for link in (("Hallway", "EngineRoom", -3.0), ("Hallway", "Kitchen", .9), ("Hallway", "LivingRoom", 4.9, 1.4), ("Hallway", "Wheelhouse", 3.0), ("EngineRoom", "Bedroom", -2.3),
                 ("Bedroom", "Bathroom", -3.6), ("Bathroom", "Kitchen", 1.5, 1.0), ("Bathroom", "LivingRoom", -2.7), ("Kitchen", "LivingRoom", -.9), ("LivingRoom", "Wheelhouse", -.6)):
        h.door(*link)
    for w in (("LivingRoom", "N", 6.6, 1.6), ("Hallway", "S", -3.6), ("Hallway", "S", 0), ("Hallway", "S", 7.0), ("Bedroom", "W", -3.4, 1.1), ("Bathroom", "N", 1.3, 1.0), ("Wheelhouse", "E", -1.9, 1.9), ("Wheelhouse", "E", 1.4, 1.9), ("Wheelhouse", "N", 10.0, 1.6)):
        h.window(*w)
    h.markers(HallDoor=("Bedroom", 1.2, .9), DogBed=("Hallway", 5.4, .35), PlayerSpawn=("Hallway", 2.6, -.4), Exit=("Hallway", 2.6, .2))
    return h


@plan
def submarine():
    """A long tube from stern to bow with rooms on both sides, the control room behind the front door, and the tower on top of it."""
    h = start("submarine")
    h.room("LivingRoom", .6, -1.8, 8.0, 4.0, "control")
    h.room("Hallway", -5.4, -3.8, 11.8, -2.0, "tube")
    h.room("EngineRoom", -5.4, -1.8, .4, 3.0, "engine")
    h.room("TorpedoRoom", 8.2, -1.8, 11.8, 3.0, "torpedo")
    h.room("PickleRoom", -5.4, -6.8, -1.8, -4.0, "pickles")
    h.room("Kitchen", -1.6, -6.8, 3.2, -4.0, "galley")
    h.room("Bathroom", 3.4, -6.8, 7.0, -4.0, "bathroom")
    h.room("Lookout", .6, -1.8, 4.2, 4.0, "lookout", 1)
    h.room("Bedroom", 4.4, -1.8, 8.0, 4.0, "cabin", 1)
    for link in (("Hallway", "LivingRoom", 2.8), ("Hallway", "LivingRoom", 5.4, 1.3), ("Hallway", "EngineRoom", -3.6), ("Hallway", "TorpedoRoom", 10.0), ("Hallway", "PickleRoom", -3.6),
                 ("Hallway", "Kitchen", .6), ("Hallway", "Bathroom", 5.2), ("LivingRoom", "TorpedoRoom", 1.9), ("PickleRoom", "Kitchen", -5.4, 1.0), ("Kitchen", "Bathroom", -5.4, 1.0), ("Lookout", "Bedroom", 2.6)):
        h.door(*link)
    h.stair("LivingRoom", "Lookout", .6, -.85, 1.85, 3.2, "N", "E")
    for w in (("LivingRoom", "S", 6.6, 1.4), ("EngineRoom", "W", .6, 1.3), ("EngineRoom", "S", -2.6, 1.3), ("TorpedoRoom", "E", 1.5, 1.2), ("Hallway", "N", 9.4, 1.3), ("Hallway", "E", -2.9, 1.0),
              ("Bathroom", "N", 6.3, 1.0), ("Lookout", "N", 3.1, 1.2), ("Bedroom", "S", 6.9, 1.3), ("Bedroom", "E", .75, 1.4)):
        h.window(*w)
    h.markers(HallDoor=("Bedroom", -1.1, 1.5), DogBed=("Hallway", 5.6, .4), PlayerSpawn=("LivingRoom", -.35, 1.3), Exit=("LivingRoom", -.35, 2.0))
    return h


if __name__ == "__main__":
    papers(PAPERS)
    floors(PLANKS, TILES)
    wrong, texts, wanted = [], [], sys.argv[1:]
    for id, make in PLANS.items():
        h = make()
        texts.append(h.plan())
        if wanted and id not in wanted:
            continue
        h.build()
        wrong += h.check()
        h.write()
        places = [len(r.spots) for r in h.rooms.values()]
        print("%-12s %d rooms, %d places for items, windows to climb %s, the camera sees %s" % (id, len(h.rooms), sum(places), [r.climb for r in h.rooms.values()], ["%d/%d" % (r.seen, len(r.spots)) for r in h.rooms.values()]))
    file = "shared/house_plan.gd"
    text = open(file, encoding="utf-8").read()
    block = "# --- written by art/rooms/houses.py ---\n" + "".join(texts) + "# --- up to here ---\n"
    if "# --- written by" in text:
        text = re.sub(r"# --- written by.*?# --- up to here ---\n", lambda m: block, text, flags=re.S)
    else:
        text = text.replace("## House -> its plan.", block + "## House -> its plan.")
    text = re.sub(r"(## House -> its plan\.)[^\n]*\nconst ALL := \{.*?\}\n", lambda m: m[1] + "\nconst ALL := {\"cottage\": COTTAGE, \"chalet\": CHALET, " + ", ".join('"%s": %s' % (id, id.upper()) for id in PLANS) + "}\n", text, flags=re.S)
    open(file, "w", newline="\n", encoding="utf-8").write(text)
    print("\n".join(wrong) or "everything works")
    sys.exit(1 if wrong else 0)
