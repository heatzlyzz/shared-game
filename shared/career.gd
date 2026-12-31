class_name Career
extends RefCounted
## Everything the player keeps: money, upgrades, houses, clothes and settings. Saved on this computer.

const MAX_LEVEL := 3
const UPGRADES := {
	"camera": {"name": "Better camera", "info": "+1 second per room at every peek"},
	"memory": {"name": "Sharp memory", "info": "+1 extra peek at the photo"},
	"watch": {"name": "Silent watch", "info": "+15 seconds before sunrise"},
}
const SAVE_FILE := "user://save.cfg"
const SECTION := "career"

static var money := 0
static var round_number := 1
static var levels := {"camera": 1, "memory": 1, "watch": 1}
static var houses: Array = ["cottage"]
## Most stars earned in one night, for each house.
static var stars := {}
static var owned: Array = Wardrobe.FREE.duplicate()
static var look := Wardrobe.DEFAULT_LOOK.duplicate()
static var player_name := "Burglar"
static var volumes := {"Music": 0.7, "Sounds": 0.9, "Voice": 1.0}
## One of Voice.MODES. The microphone stays closed until the player changes this.
static var voice_mode := "off"
static var mic_gain := 1.0
## Whether talking out loud can wake people up. The one of the host counts.
static var voice_wakes := true
static var mouse_speed := 1.0
static var is_fullscreen := false
## Reflections, mist in the light and soft bounce light. Turned off by itself on slow computers.
static var is_fancy := true
## Things that jump at the camera, and noises in the dark. For whoever likes that.
static var has_scares := true
## Trophy id -> whether its money has been collected.
static var trophies := {}
static var geese := 0
## Learned at work, and never lost.
static var xp := 0
static var skills: Array = []
## From the burglar shop: things, and who works for you. Your current one is look["who"].
static var gear: Array = []
static var burglars: Array = [Burglars.ROOKIE]
## Burglar -> what they wear, for those who are not at work now.
static var looks := {}
## Three outfits put aside in the hideout. An empty place is {}.
static var outfits: Array = [{}, {}, {}]
static var seen_intro := false
## The best Long Night, and the job of the day (see LongNight and JobOfTheDay).
static var records := {}
## Where the truck is parked.
static var town := "snooze"
## Where this player last joined a friend.
static var last_address := ""
## For streamers: whose chat may vote, and whether addresses stay hidden.
static var stream_channel := ""
static var hides_address := false


## Starts over, but keeps the name and settings.
static func reset() -> void:
	money = 0
	round_number = 1
	levels = {"camera": 1, "memory": 1, "watch": 1}
	houses = ["cottage"]
	stars = {}
	trophies = {}
	xp = 0
	skills = []
	gear = []
	burglars = [Burglars.ROOKIE]
	looks = {}
	outfits = [{}, {}, {}]
	town = "snooze"
	records = {}
	geese = 0
	owned = Wardrobe.FREE.duplicate()
	look = Wardrobe.DEFAULT_LOOK.duplicate()
	save()


static func save() -> void:
	var file := ConfigFile.new()
	for key in ["money", "round_number", "levels", "houses", "stars", "owned", "look", "player_name", "volumes", "voice_mode", "mic_gain", "voice_wakes", "mouse_speed", "is_fullscreen", "is_fancy", "has_scares", "trophies", "geese", "seen_intro", "last_address", "town", "xp", "skills", "gear", "burglars", "looks", "outfits", "records", "stream_channel", "hides_address"]:
		file.set_value(SECTION, key, _values()[key])
	# First next to the old save, so a crash halfway never costs anything. The one before stays as a spare.
	var path := _path()
	if file.save(path + ".new") != OK:
		return
	if FileAccess.file_exists(path):
		DirAccess.rename_absolute(path, path + ".old")
	DirAccess.rename_absolute(path + ".new", path)


static func load_save() -> void:
	var file := _open_save()
	if file == null:
		return
	money = maxi(0, int(_read(file, "money", money)))
	round_number = maxi(1, int(_read(file, "round_number", round_number)))
	player_name = str(_read(file, "player_name", player_name))
	_merge(levels, _read(file, "levels", {}), MAX_LEVEL)
	_merge(volumes, _read(file, "volumes", {}), 1.0)
	mouse_speed = clampf(float(_read(file, "mouse_speed", 1.0)), 0.2, 3.0)
	voice_mode = str(_read(file, "voice_mode", "off"))
	if voice_mode not in ["push", "open"]:
		voice_mode = "off"
	mic_gain = clampf(float(_read(file, "mic_gain", 1.0)), 0.3, 4.0)
	voice_wakes = bool(_read(file, "voice_wakes", true))
	is_fullscreen = bool(_read(file, "is_fullscreen", false))
	is_fancy = bool(_read(file, "is_fancy", true))
	has_scares = bool(_read(file, "has_scares", true))
	seen_intro = bool(_read(file, "seen_intro", false))
	geese = maxi(0, int(_read(file, "geese", 0)))
	records = _clean_records(_read(file, "records", {}))
	last_address = str(_read(file, "last_address", "")).left(64)
	stream_channel = StreamChat.clean(str(_read(file, "stream_channel", "")))
	hides_address = bool(_read(file, "hides_address", false))
	town = str(_read(file, "town", town))
	xp = maxi(0, int(_read(file, "xp", xp)))
	skills = Skills.clean(_read(file, "skills", []))
	if Skills.points() < 0:
		skills = []
	if not Towns.ALL.has(town):
		town = "snooze"
	var won: Dictionary = _read(file, "trophies", {})
	for id in won:
		if Trophies.ALL.has(id):
			trophies[id] = bool(_same_kind(won[id], false))
	for id in _read(file, "houses", []):
		if Houses.ALL.has(id) and not houses.has(id):
			houses.append(id)
	var kept: Dictionary = _read(file, "stars", {})
	for id in kept:
		if Houses.ALL.has(id):
			stars[id] = clampi(int(_same_kind(kept[id], 0)), 0, 3)
	for id in _read(file, "owned", []):
		if id is String and not owned.has(id):
			owned.append(id)
	look = Wardrobe.clean(_read(file, "look", look))
	gear = Gear.clean(_read(file, "gear", []))
	for id in _read(file, "burglars", []):
		if Burglars.ALL.has(id) and not burglars.has(id):
			burglars.append(id)
	var worn: Dictionary = _read(file, "looks", {})
	for id in worn:
		if Burglars.ALL.has(id):
			looks[id] = Wardrobe.clean(worn[id])
			looks[id]["who"] = id
	var aside: Array = file.get_value(SECTION, "outfits", [])
	for i in mini(aside.size(), outfits.size()):
		outfits[i] = Wardrobe.clean(aside[i]) if aside[i] is Dictionary and not aside[i].is_empty() else {}
	if not burglars.has(look["who"]):
		look["who"] = Burglars.ROOKIE


## The save, or the spare when that one is broken. Null when there is nothing to read.
static func _open_save() -> ConfigFile:
	var path := _path()
	for place: String in [path, path + ".old"]:
		var file := ConfigFile.new()
		if FileAccess.file_exists(place) and file.load(place) == OK and file.has_section_key(SECTION, "money"):
			return file
		if place == path and FileAccess.file_exists(path):
			# Out of the way, or it would take the place of the good spare.
			DirAccess.rename_absolute(path, path + ".broken")
	return null


## One value of the save, or the usual one if somebody wrote something else there.
static func _read(file: ConfigFile, key: String, usual: Variant) -> Variant:
	return _same_kind(file.get_value(SECTION, key, usual), usual)


static func _same_kind(value: Variant, usual: Variant) -> Variant:
	if typeof(usual) in [TYPE_BOOL, TYPE_INT, TYPE_FLOAT]:
		return value if typeof(value) in [TYPE_BOOL, TYPE_INT, TYPE_FLOAT] and is_finite(value) else usual
	return value if typeof(value) == typeof(usual) else usual


static func star_count() -> int:
	var sum := 0
	for id in stars:
		sum += stars[id]
	return sum


static func photo_seconds() -> float:
	return 7.0 + 3.0 * levels["camera"] + (3.0 if Skills.crew_knows("focus") else 0.0) + (Burglars.PHOTO_SECONDS if Burglars.crew_has("professor") else 0.0)


## How long every room can be looked at when the photos come out again.
static func look_seconds() -> float:
	return 5.0 + levels["camera"] + (2.0 if Skills.crew_knows("focus") else 0.0) + (Burglars.PHOTO_SECONDS if Burglars.crew_has("professor") else 0.0)


static func peeks() -> int:
	return levels["memory"] + int(Skills.has("memory")) + int(Skills.has("recall")) + int(Burglars.mine() == "professor")


static func round_seconds() -> float:
	return 60.0 + 15.0 * levels["watch"] + (15.0 if Skills.crew_knows("early") else 0.0)


static func cost(id: String) -> int:
	return roundi(50 * (levels[id] + 1) * (0.8 if Skills.has("bargain") else 1.0))


static func can_buy(id: String) -> bool:
	return levels[id] < MAX_LEVEL and money >= cost(id)


static func buy(id: String) -> bool:
	if not can_buy(id):
		return false
	money -= cost(id)
	levels[id] += 1
	save()
	return true


## Some houses cost nothing: their door is simply open.
static func owns(id: String) -> bool:
	return houses.has(id) or Houses.ALL[id]["cost"] == 0 and Towns.is_open(Towns.of(id))


static func house_count() -> int:
	return Houses.ALL.keys().filter(owns).size()


static func owns_all(town_id: String) -> bool:
	return Towns.houses(town_id).all(owns)


static func buy_house(id: String) -> bool:
	if owns(id) or money < Houses.ALL[id]["cost"]:
		return false
	money -= Houses.ALL[id]["cost"]
	houses.append(id)
	save()
	if owns_all("snooze"):
		Settings.win_trophy("houses")
	if owns_all("mitten"):
		Settings.win_trophy("peak_houses")
	return true


## Pays out the reward of a trophy, once.
static func collect(id: String) -> bool:
	if trophies.get(id, true):
		return false
	trophies[id] = true
	money += Trophies.ALL[id]["pay"]
	save()
	return true


## Clothes are stored as "hat/crown".
static func buy_clothes(slot: String, id: String) -> bool:
	var key := slot + "/" + id
	var price: int = Wardrobe.ITEMS[slot][id]["cost"]
	if owned.has(key) or money < price or Wardrobe.ITEMS[slot][id].has("from"):
		return false
	money -= price
	owned.append(key)
	save()
	return true


static func buy_gear(id: String) -> bool:
	if gear.has(id) or money < Gear.ALL[id]["cost"]:
		return false
	money -= Gear.ALL[id]["cost"]
	gear.append(id)
	save()
	return true


## Hires somebody, with everything they wear, and sends them to work.
static func hire(id: String) -> bool:
	if burglars.has(id) or money < Burglars.ALL[id]["cost"]:
		return false
	money -= Burglars.ALL[id]["cost"]
	burglars.append(id)
	var clothes := Burglars.first_look(id)
	for slot: String in Wardrobe.ITEMS:
		if not owned.has(slot + "/" + clothes[slot]):
			owned.append(slot + "/" + clothes[slot])
	become(id)
	return true


## Everybody keeps their own clothes while somebody else is at work.
static func become(id: String) -> void:
	if not burglars.has(id) or look["who"] == id:
		return
	looks[look["who"]] = look
	look = looks.get(id, Burglars.first_look(id))
	looks.erase(id)
	save()


## Lowers one random upgrade. Returns its id, or "" if there is nothing left to lose.
static func downgrade() -> String:
	var kept := levels.keys().filter(func(id): return levels[id] > 0)
	if kept.is_empty():
		return ""
	var id: String = kept.pick_random()
	levels[id] -= 1
	return id


static func _values() -> Dictionary:
	return {"money": money, "round_number": round_number, "levels": levels, "houses": houses, "stars": stars, "owned": owned,
		"look": look, "player_name": player_name, "volumes": volumes, "voice_mode": voice_mode, "mic_gain": mic_gain, "voice_wakes": voice_wakes,
		"mouse_speed": mouse_speed, "is_fullscreen": is_fullscreen, "is_fancy": is_fancy, "has_scares": has_scares, "trophies": trophies, "geese": geese, "seen_intro": seen_intro, "last_address": last_address, "town": town, "xp": xp, "skills": skills, "gear": gear, "burglars": burglars, "looks": looks, "outfits": outfits, "records": records,
		"stream_channel": stream_channel, "hides_address": hides_address}


static func _clean_records(from: Variant) -> Dictionary:
	var found := {}
	var numbers := {"long_night": {"houses": 0, "money": 0, "rank": ""}, "daily": {"day": "", "score": 0, "streak": 0, "best": 0, "best_day": ""},
		"secrets": {"sign": 0, "crate": 0, "cake": 0, "flight": 0, "fire": 0, "word": 0},
		"mode": {"id": "classic"}, "mode_best": {"classic": 0, "moving": 0, "witness": 0, "rush": 0, "chaos": 0, "relaxed": 0}}
	if from is Dictionary:
		for kind: String in numbers:
			if from.get(kind) is Dictionary and not from[kind].is_empty():
				found[kind] = numbers[kind].duplicate()
				for key: String in found[kind]:
					if typeof(from[kind].get(key)) == typeof(found[kind][key]):
						found[kind][key] = from[kind][key]
		# plain counters, on the way to a trophy
		for kind: String in ["naughty", "dares"]:
			if from.get(kind) is int and from[kind] > 0:
				found[kind] = from[kind]
	return found


static func _merge(into: Dictionary, from: Dictionary, most: float) -> void:
	for key in into:
		var value: float = clampf(_same_kind(from.get(key), into[key]), 0.0, most)
		into[key] = int(value) if into[key] is int else value


## Tests point this somewhere else, so they never touch a real save.
static func _path() -> String:
	var other := OS.get_environment("UNBURGLARS_SAVE")
	return other if other != "" else SAVE_FILE
