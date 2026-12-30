class_name NightTape
extends Node
## A security recorder without pictures: where everybody and everything was, ten times a second, for the last few minutes.
## Every computer keeps its own, in memory only. In the end the host picks the funniest moment and tells the others.

const LOOKS_PER_SECOND := 10.0
const MINUTES := 5
const LOOKS := MINUTES * 60 * int(LOOKS_PER_SECOND)
## Numbers for each burglar: place, turn, nod, a few yes or no answers, and which funny move.
const BURGLAR := 7
## Place, turn, state, and how sure he is of what he sees. For the dog the last one is never used.
const WALKER := 6
const ITEM := 7
const CLOCK := 0
const OWNER := 1
const DOG := OWNER + WALKER
const CREW := DOG + WALKER
const ITEMS := CREW + BURGLAR * Net.MAX_PLAYERS
const STRIDE := ITEMS + ITEM * Job.MAX_ITEMS
## Answers of a burglar.
const SNEAKS := 1
const SHINES := 2
const HOLDS := 4
const HIDES := 8
const IS_HERE := 16
## Moving further than this between two looks is not walking.
const JUMP := 1.2
## Louder than this, a dropped or thrown thing counts.
const LOUD := 2.5
const THROWN := 1.7
const CLOSE_CALL := 1.35
## Being caught ends the night, so the replay looks at the seconds just before.
const BEFORE_END := 0.6

var job: Job
## Seconds since the work began, as this computer saw it.
var clock := 0.0
## Host only: what happened, as {at, kind, who, place, what, points, item}.
var moments: Array[Dictionary] = []
## What Moments picked, with the camera, or empty.
var pick := {}
## Microseconds spent on looking, and how often. For measuring.
var spent := 0
var looks := 0

var _tape := PackedFloat32Array()
## Peer ids in the order in which they got a place on the tape, with their name and clothes.
var _ids: Array[int] = []
var _people := {}
## [clock, number, state] of every light and piece of loose furniture that changed.
var _changes := []
## Names of the funny moves seen so far. The tape has their number, counted from 1.
var _emotes: Array[String] = [""]
var _states := PackedInt32Array()
var _timer := 0.0
var _owner_was := Homeowner.State.ASLEEP
var _was_seen := false
var _was_close := {}


func _ready() -> void:
	_tape.resize(LOOKS * STRIDE)
	if not Net.is_host():
		return
	job.extras.dog.stole.connect(func(item: Grabbable): mark("steal", _closest(item.global_position), item.global_position, Houses.ALL[job.house_id]["dog"], 5.0))
	job.extras.dog.barked.connect(func(at): mark("bark", _closest(at), at, Houses.ALL[job.house_id]["dog"], 2.0))
	for item in job.items:
		item.noise_made.connect(_on_bump.bind(item))


func _physics_process(delta: float) -> void:
	if job.phase != Job.Phase.WORK:
		return
	clock += delta
	_timer -= delta
	if _timer > 0.0:
		return
	_timer += 1.0 / LOOKS_PER_SECOND
	var before := Time.get_ticks_usec()
	_look()
	if Net.is_host():
		_watch_owner()
	spent += Time.get_ticks_usec() - before


## Host only: something funny happened to somebody. "place" is where to look.
func mark(kind: String, who: int, place: Vector3, what := "", points := 3.0, item := -1) -> void:
	if Net.is_host() and job.phase == Job.Phase.WORK:
		moments.append({"at": clock, "kind": kind, "who": who, "place": place, "what": what, "points": points, "item": item})


func _look() -> void:
	var at := (looks % LOOKS) * STRIDE
	looks += 1
	_tape[at + CLOCK] = clock
	var owner_ := job.extras.homeowner
	_write_walker(at + OWNER, owner_, owner_.state, owner_.suspicion)
	_write_walker(at + DOG, job.extras.dog, job.extras.dog.state, 0.0)
	for i in Net.MAX_PLAYERS:
		_tape[at + CREW + i * BURGLAR + 5] = 0.0
	for somebody in job.crew.everyone():
		_write_burglar(at + CREW, somebody)
	for i in job.items.size():
		var to := at + ITEMS + i * ITEM
		var place := job.items[i].global_position
		var turn := job.items[i].global_basis.get_rotation_quaternion()
		_tape[to] = place.x
		_tape[to + 1] = place.y
		_tape[to + 2] = place.z
		_tape[to + 3] = turn.x
		_tape[to + 4] = turn.y
		_tape[to + 5] = turn.z
		_tape[to + 6] = turn.w
	_note_changes()


func _write_walker(at: int, walker: Walker, state: int, sure: float) -> void:
	var place := walker.global_position
	_tape[at] = place.x
	_tape[at + 1] = place.y
	_tape[at + 2] = place.z
	_tape[at + 3] = walker.rotation.y
	_tape[at + 4] = state
	_tape[at + 5] = sure


func _write_burglar(crew_at: int, somebody: Node3D) -> void:
	var id := job.crew.id_of(somebody)
	var slot := _ids.find(id)
	if slot < 0:
		if _ids.size() >= Net.MAX_PLAYERS or not Net.players.has(id):
			return
		slot = _ids.size()
		_ids.append(id)
		_people[id] = {"name": Net.players[id]["name"], "look": Net.players[id]["look"]}
	var is_me := somebody == job.player
	if not is_me and not Net.moves.has(id):
		return # just left
	var at := crew_at + slot * BURGLAR
	var place := somebody.global_position
	_tape[at] = place.x
	_tape[at + 1] = place.y
	_tape[at + 2] = place.z
	_tape[at + 3] = somebody.rotation.y
	_tape[at + 4] = job.player.camera.rotation.x if is_me else somebody.pitch
	var holds: bool = job.player.held_item != null if is_me else bool(Net.moves[id][5])
	_tape[at + 5] = IS_HERE + (SNEAKS if somebody.is_sneaking else 0) + (SHINES if somebody.is_light_on() else 0) + (HOLDS if holds else 0) + (HIDES if somebody.is_hidden else 0)
	# Without the funny moves in the game there is simply never one.
	var emote = somebody.get("emote")
	if emote is String and not _emotes.has(emote):
		_emotes.append(emote)
	_tape[at + 6] = maxi(0, _emotes.find(emote)) if emote is String else 0


func _note_changes() -> void:
	var things := job.tools.things
	if _states.size() != things.size():
		var known := _states.size()
		_states.resize(things.size())
		for i in range(known, things.size()):
			_states[i] = things[i].state
			_changes.append([0.0, i, things[i].state])
	for i in things.size():
		if things[i].state != _states[i]:
			_states[i] = things[i].state
			_changes.append([clock, i, things[i].state])


# --- what the host finds funny ---

func _watch_owner() -> void:
	var owner_ := job.extras.homeowner
	var state := owner_.state
	if state == Homeowner.State.WAKING and _owner_was == Homeowner.State.ASLEEP:
		mark("wake", _closest(owner_._noise_at), job.extras._sleeper.head(), owner_.info["grandpa"], 3.0)
	elif state == Homeowner.State.SEARCHING and _owner_was == Homeowner.State.SLEEPWALKING:
		mark("sleepwalker", _closest(owner_.global_position), owner_.global_position, owner_.info["grandpa"], 6.0)
	_owner_was = state
	var sees := owner_.suspicion > 0.0 and is_instance_valid(owner_.watched)
	if sees and not _was_seen:
		mark("seen", job.crew.id_of(owner_.watched), owner_.watched.global_position, owner_.info["grandpa"], 2.0)
	_was_seen = sees
	if not owner_.visible or not owner_.is_awake():
		return
	for somebody in job.crew.everyone():
		var id := job.crew.id_of(somebody)
		var is_close: bool = somebody.is_hidden and somebody.global_position.distance_to(owner_.global_position) < CLOSE_CALL
		if is_close and not _was_close.get(id, false):
			mark("close", id, somebody.global_position, owner_.info["grandpa"], 4.0)
		_was_close[id] = is_close


func _on_bump(loudness: float, at: Vector3, item: Grabbable) -> void:
	var id := job.last_holder(item)
	var somebody := job.crew.find(id)
	if loudness < LOUD or somebody == null or job.holders().has(job.items.find(item)):
		return
	var actor := ""
	if at.distance_to(job.extras.dog.global_position) < 0.6:
		actor = Houses.ALL[job.house_id]["dog"]
	elif job.extras.homeowner.visible and at.distance_to(job.extras.homeowner.global_position + Vector3.UP * 0.8) < 1.0:
		actor = job.extras.homeowner.info["grandpa"]
	var flew := Vector2(at.x - somebody.global_position.x, at.z - somebody.global_position.z).length() > THROWN
	if actor != "":
		mark("hit", id, at, actor, 6.0, job.items.find(item))
	else:
		mark("throw" if flew else "drop", id, at, item.item_name, 4.0 if flew else 2.0, job.items.find(item))


func _closest(at: Vector3) -> int:
	var best: Node3D = job.player
	for somebody in job.crew.everyone():
		if somebody.global_position.distance_to(at) < best.global_position.distance_to(at):
			best = somebody
	return job.crew.id_of(best)


## Host only, just before the end.
func publish(caught: bool) -> void:
	if caught:
		var who := job.extras.homeowner.watched
		var id := job.crew.id_of(who) if is_instance_valid(who) else Net.my_id()
		if job.crew.find(id):
			mark("caught", id, job.crew.find(id).global_position, job.extras.homeowner.info["grandpa"], 5.0)
			moments[-1]["at"] = maxf(0.0, clock - BEFORE_END)
	_look()
	_receive.rpc(Moments.best(self), clock)


## The host's clock comes along, because everybody started theirs a moment apart.
@rpc("authority", "call_local", "reliable")
func _receive(best: Dictionary, host_clock: float) -> void:
	pick = best
	if not Net.is_host():
		_look()
		var late := host_clock - clock
		for i in mini(looks, LOOKS):
			_tape[i * STRIDE + CLOCK] += late
		for change in _changes:
			if change[0] > 0.0:
				change[0] += late
		clock = host_clock


# --- playing it back ---

func first_clock() -> float:
	return _tape[(0 if looks <= LOOKS else looks % LOOKS) * STRIDE] if looks > 0 else 0.0


func person(id: int) -> Dictionary:
	return _people.get(id, {})


## Everything at one moment: {"owner", "dog"}: {place, turn, state, sure}, "crew": id -> {place, turn, nod, flags}, "items": transforms.
func read(at: float) -> Dictionary:
	var pair := _around(at)
	var a := pair.x * STRIDE
	var b := pair.y * STRIDE
	var part := clampf(inverse_lerp(_tape[a], _tape[b], at), 0.0, 1.0) if _tape[b] > _tape[a] else 0.0
	var crew := {}
	for slot in _ids.size():
		var from := a + CREW + slot * BURGLAR
		var to := b + CREW + slot * BURGLAR
		if int(_tape[from + 5]) & IS_HERE and int(_tape[to + 5]) & IS_HERE:
			crew[_ids[slot]] = {"place": _place(from, to, part), "turn": lerp_angle(_tape[from + 3], _tape[to + 3], part),
				"nod": lerpf(_tape[from + 4], _tape[to + 4], part), "flags": int(_tape[from + 5]), "emote": _emotes[int(_tape[from + 6])]}
	var things: Array[Transform3D] = []
	for i in job.items.size():
		var from := a + ITEMS + i * ITEM
		var to := b + ITEMS + i * ITEM
		var turn := _turn(from + 3).slerp(_turn(to + 3), part)
		things.append(Transform3D(Basis(turn), _place(from, to, part)))
	return {"owner": _walker(a + OWNER, b + OWNER, part), "dog": _walker(a + DOG, b + DOG, part), "crew": crew, "items": things}


## The state something had at that moment, and since when.
func state_of(index: int, at: float) -> Array:
	var found := [0, -100.0, 0]
	for change: Array in _changes:
		if change[1] == index and change[0] <= at:
			found = [change[2], change[0], found[0]]
	return found


## Numbers of everything that changed between two moments, or was changed after them.
func changed_since(at: float) -> Array[int]:
	var found: Array[int] = []
	for change: Array in _changes:
		if change[0] >= at and change[0] > 0.0 and not found.has(change[1]):
			found.append(change[1])
	return found


## The looks just before and just after a moment.
func _around(at: float) -> Vector2i:
	var count := mini(looks, LOOKS)
	var oldest := 0 if looks <= LOOKS else looks % LOOKS
	var low := 0
	var high := maxi(0, count - 1)
	while high - low > 1:
		var middle := floori((low + high) / 2.0)
		if _tape[((oldest + middle) % LOOKS) * STRIDE] <= at:
			low = middle
		else:
			high = middle
	return Vector2i((oldest + low) % LOOKS, (oldest + high) % LOOKS)


func _vector(at: int) -> Vector3:
	return Vector3(_tape[at], _tape[at + 1], _tape[at + 2])


func _turn(at: int) -> Quaternion:
	return Quaternion(_tape[at], _tape[at + 1], _tape[at + 2], _tape[at + 3]).normalized()


func _place(from: int, to: int, part: float) -> Vector3:
	var a := _vector(from)
	var b := _vector(to)
	return (a if part < 0.5 else b) if a.distance_to(b) > JUMP else a.lerp(b, part)


func _walker(from: int, to: int, part: float) -> Dictionary:
	return {"place": _place(from, to, part), "turn": lerp_angle(_tape[from + 3], _tape[to + 3], part), "state": int(_tape[from + 4]), "sure": lerpf(_tape[from + 5], _tape[to + 5], part)}
