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
	town = "snooze"
	records = {}
	geese = 0
	owned = Wardrobe.FREE.duplicate()
	look = Wardrobe.DEFAULT_LOOK.duplicate()
	save()


static func save() -> void:
	var file := ConfigFile.new()
	for key in ["money", "round_number", "levels", "houses", "stars", "owned", "look", "player_name", "volumes", "voice_mode", "mic_gain", "voice_wakes", "mouse_speed", "is_fullscreen", "is_fancy", "trophies", "geese", "seen_intro", "last_address", "town", "xp", "skills", "gear", "burglars", "looks", "records", "stream_channel", "hides_address"]:
		file.set_value(SECTION, key, _values()[key])
	file.save(_path())


static func load_save() -> void:
	var file := ConfigFile.new()
	if file.load(_path()) != OK:
		return
	money = maxi(0, int(file.get_value(SECTION, "money", money)))
	round_number = maxi(1, int(file.get_value(SECTION, "round_number", round_number)))
	player_name = str(file.get_value(SECTION, "player_name", player_name))
	_merge(levels, file.get_value(SECTION, "levels", {}))
	_merge(volumes, file.get_value(SECTION, "volumes", {}))
	mouse_speed = clampf(float(file.get_value(SECTION, "mouse_speed", 1.0)), 0.2, 3.0)
	voice_mode = str(file.get_value(SECTION, "voice_mode", "off"))
	if voice_mode not in ["push", "open"]:
		voice_mode = "off"
	mic_gain = clampf(float(file.get_value(SECTION, "mic_gain", 1.0)), 0.3, 4.0)
	voice_wakes = bool(file.get_value(SECTION, "voice_wakes", true))
	is_fullscreen = bool(file.get_value(SECTION, "is_fullscreen", false))
	is_fancy = bool(file.get_value(SECTION, "is_fancy", true))
	seen_intro = bool(file.get_value(SECTION, "seen_intro", false))
	geese = maxi(0, int(file.get_value(SECTION, "geese", 0)))
	records = _clean_records(file.get_value(SECTION, "records", {}))
	last_address = str(file.get_value(SECTION, "last_address", "")).left(64)
	stream_channel = StreamChat.clean(str(file.get_value(SECTION, "stream_channel", "")))
	hides_address = bool(file.get_value(SECTION, "hides_address", false))
	town = str(file.get_value(SECTION, "town", town))
	xp = maxi(0, int(file.get_value(SECTION, "xp", xp)))
	skills = Skills.clean(file.get_value(SECTION, "skills", []))
	if Skills.points() < 0:
		skills = []
	if not Towns.ALL.has(town):
		town = "snooze"
	var won: Dictionary = file.get_value(SECTION, "trophies", {})
	for id in won:
		if Trophies.ALL.has(id):
			trophies[id] = bool(won[id])
	for id in file.get_value(SECTION, "houses", []):
		if Houses.ALL.has(id) and not houses.has(id):
			houses.append(id)
	var kept: Dictionary = file.get_value(SECTION, "stars", {})
	for id in kept:
		if Houses.ALL.has(id):
			stars[id] = clampi(int(kept[id]), 0, 3)
	for id in file.get_value(SECTION, "owned", []):
		if not owned.has(id):
			owned.append(id)
	look = Wardrobe.clean(file.get_value(SECTION, "look", look))
	gear = Gear.clean(file.get_value(SECTION, "gear", []))
	for id in file.get_value(SECTION, "burglars", []):
		if Burglars.ALL.has(id) and not burglars.has(id):
			burglars.append(id)
	var worn: Dictionary = file.get_value(SECTION, "looks", {})
	for id in worn:
		if Burglars.ALL.has(id):
			looks[id] = Wardrobe.clean(worn[id])
			looks[id]["who"] = id
	if not burglars.has(look["who"]):
		look["who"] = Burglars.ROOKIE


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
	return 75.0 + 15.0 * levels["watch"] + (15.0 if Skills.crew_knows("early") else 0.0)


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
		"mouse_speed": mouse_speed, "is_fullscreen": is_fullscreen, "is_fancy": is_fancy, "trophies": trophies, "geese": geese, "seen_intro": seen_intro, "last_address": last_address, "town": town, "xp": xp, "skills": skills, "gear": gear, "burglars": burglars, "looks": looks, "records": records,
		"stream_channel": stream_channel, "hides_address": hides_address}


static func _clean_records(from: Variant) -> Dictionary:
	var found := {}
	var numbers := {"long_night": {"houses": 0, "money": 0, "rank": ""}, "daily": {"day": "", "score": 0, "streak": 0, "best": 0, "best_day": ""}}
	if from is Dictionary:
		for kind: String in numbers:
			if from.get(kind) is Dictionary and not from[kind].is_empty():
				found[kind] = numbers[kind].duplicate()
				for key: String in found[kind]:
					if typeof(from[kind].get(key)) == typeof(found[kind][key]):
						found[kind][key] = from[kind][key]
	return found


static func _merge(into: Dictionary, from: Dictionary) -> void:
	for key in into:
		if from.has(key):
			into[key] = from[key]


## Tests point this somewhere else, so they never touch a real save.
static func _path() -> String:
	var other := OS.get_environment("UNBURGLARS_SAVE")
	return other if other != "" else SAVE_FILE
