class_name NightLog
extends Node
## Remembers what everybody did all night. In the end the host tells everybody where things ended up,
## so the owner can complain about it, and who wins which award.

const LOOKS_PER_SECOND := 5.0
const HARD_DROP := 3.0

var job: Job
## Peer id -> {title, line}. Only with friends.
var awards := {}

## Item number -> room, "garden", "truck" or "hands".
var _places := PackedStringArray()
var _lying := ""
var _notes := {}
var _timer := 0.0


func _ready() -> void:
	for item in job.items:
		item.noise_made.connect(func(loudness, _at):
			if loudness > HARD_DROP and job.last_holder(item) != 0:
				note(job.last_holder(item))["drops"] += 1)


func note(id: int) -> Dictionary:
	if not _notes.has(id):
		_notes[id] = {"drops": 0, "hidden": 0.0, "sneaked": 0.0, "carried": {}, "knocks": 0, "strolled": 0.0, "catches": 0}
	return _notes[id]


func _physics_process(delta: float) -> void:
	_timer -= delta
	if not Net.is_host() or job.phase != Job.Phase.WORK or _timer > 0.0:
		return
	_timer = 1.0 / LOOKS_PER_SECOND
	for id: int in Net.players:
		var somebody := job.crew.find(id)
		if somebody:
			note(id)["hidden" if somebody.is_hidden else ("sneaked" if somebody.is_sneaking else "strolled")] += _timer
	for index: int in job.holders():
		note(job.holders()[index])["carried"][index] = true


## Host only, just before the end.
func publish() -> void:
	var places := PackedStringArray()
	for i in job.items.size():
		places.append(place_of(i))
	for id: int in Net.players:
		note(id)["knocks"] = job.tools.knocks.count.get(id, 0)
	_receive.rpc(places, lying(), NightAwards.pick(_notes, Net.players.keys()) if Net.players.size() > 1 else {})


## Furniture that was knocked over and still lies there.
func lying() -> String:
	var found := job.tools.knocks.things.filter(func(thing): return thing.is_lying() and not thing.is_painting)
	return found[0].what if not found.is_empty() else ""


## Where a thing is now: a room, "garden", "truck" or "hands".
func place_of(index: int) -> String:
	var at := job.items[index].global_position
	if job.holders().has(index):
		return "hands"
	var room := HousePlan.room_at(job.house_id, at)
	if room != "":
		return room
	return "truck" if at.distance_to(Yard.TRUCK_AT) < 3.6 else "garden"


@rpc("authority", "call_local", "reliable")
func _receive(places: PackedStringArray, fallen: String, prizes: Dictionary) -> void:
	_places = places
	_lying = fallen
	awards = prizes


## Everything the owner has to say about these results. Nothing when nothing is wrong.
func complaints(results: Array) -> Array:
	var lines := []
	for i in mini(results.size(), _places.size()):
		if results[i]["grade"] == "WRONG":
			var item := job.items[i]
			lines.append(OwnerNotes.about(item.kind, _places[i], HousePlan.room_at(job.house_id, item.home), job.night_seed() % 1000 + lines.size()))
	if not lines.is_empty() and _lying != "":
		lines.append(OwnerNotes.about_furniture(_lying, job.night_seed()))
	return lines
