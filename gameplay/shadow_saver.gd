class_name ShadowSaver
extends Node
## Anything that moves makes every lamp around it draw all its shadows again, and that was most of the work of a frame.
## So only those who walk around near the camera cast a shadow, and lamps on the other floor rest while nobody can see them.
## A lamp also leaves out the furniture of the rooms next door, which it hardly reaches. Walls always stop it.
## This changes the picture only. Whoever asks a lamp whether it is on still gets the true answer.

const CHECK_SECONDS := 0.2
const NEAR := 7.0
## Dogs, geese and toys.
const SMALL_NEAR := 4.0
## Friends stand still more often, right in front of you.
const FRIEND_NEAR := 4.0
## Somebody who stops keeps their shadow this long.
const REST_SECONDS := 1.5
const STEP := 0.03
## Besides the layer of their room, walls are on this one.
const WALLS := 1 << 18
const EVERYBODY := 1

var job: Job

var _left := 0.0
## Who -> [where they last moved, seconds since then, casts a shadow].
var _movers := {}
## Lamps in rooms that cannot be seen from the other floor: [light, story].
var _lamps: Array[Array] = []
var _is_saving := true
## The rooms the stairs begin and end in.
var _stair_rooms: Array[String] = []


func _ready() -> void:
	for room in job.house.get_node("Rooms").get_children():
		_keep_to_itself(room)
	for stairs: Dictionary in HousePlan.of(job.house_id)["stairs"]:
		for end: Vector3 in [stairs["bottom"], stairs["top"]]:
			_stair_rooms.append(HousePlan.room_at(job.house_id, end + Vector3.UP * 0.1))
	if not _stair_rooms.is_empty():
		for room in job.house.get_node("Rooms").get_children():
			if not _stair_rooms.has(String(room.name)):
				for light: Light3D in room.find_children("*", "Light3D", true, false):
					_lamps.append([light, HousePlan.story_at(room.global_position.y)])
	# The photo afterwards shows another room.
	job.finished.connect(func(_results, _pay):
		_is_saving = false
		_rest_lamps(-1))


func _keep_to_itself(room: Node3D) -> void:
	var own: int = 1 << (room.render_layer - 1)
	for child in room.get_children(true):
		if child.name not in [&"Furniture", &"Decor"]:
			for mesh: GeometryInstance3D in child.find_children("*", "GeometryInstance3D", true, false) + ([child] if child is GeometryInstance3D else []):
				mesh.layers |= WALLS
	for light: Light3D in room.find_children("*", "Light3D", true, false):
		light.shadow_caster_mask = own | WALLS | EVERYBODY


func _process(delta: float) -> void:
	_left -= delta
	if _left > 0.0 or not _is_saving or job.phase != Job.Phase.WORK:
		return
	_left = CHECK_SECONDS
	var eyes := job.player.camera.global_position
	for who in _who():
		_check(who, eyes)
	for who: Variant in _movers.keys():
		if not is_instance_valid(who):
			_movers.erase(who)
	var room := HousePlan.room_at(job.house_id, job.player.global_position)
	_rest_lamps(-1 if room == "" or _stair_rooms.has(room) else 1 - HousePlan.story_at(job.player.global_position.y))


func _who() -> Array[Node3D]:
	var all: Array[Node3D] = [job.extras.homeowner, job.extras.dog]
	for child in job.extras.get_children():
		if child is Sleeper:
			all.append(child)
	if job.tools.quirk:
		for child in job.tools.quirk.get_children():
			if child is Walker:
				all.append(child)
	for tool in job.tools.get_children():
		if tool is GoldenGoose:
			all.append(tool)
	for friend in job.crew.everyone():
		if friend != job.player:
			all.append(friend)
	return all


func _check(who: Node3D, eyes: Vector3) -> void:
	var at := who.global_position
	var known: Array = _movers.get_or_add(who, [at, REST_SECONDS, true])
	known[1] += CHECK_SECONDS
	if known[0].distance_to(at) > STEP:
		known[0] = at
		known[1] = 0.0
	var away := at.distance_to(eyes)
	var casts: bool = away < (NEAR if who is Homeowner or who is RemotePlayer else SMALL_NEAR) and known[1] < REST_SECONDS or who is RemotePlayer and away < FRIEND_NEAR
	if casts == known[2]:
		return
	known[2] = casts
	for mesh: GeometryInstance3D in who.find_children("*", "GeometryInstance3D", true, false):
		if not mesh.has_meta(&"no_shadow"):
			if not casts and mesh.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF:
				mesh.set_meta(&"no_shadow", true)
				continue
			mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if casts else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


## Puts the lamps of one story to rest, or none for -1.
func _rest_lamps(story: int) -> void:
	for lamp in _lamps:
		if is_instance_valid(lamp[0]) and lamp[0].is_visible_in_tree():
			RenderingServer.instance_set_visible(lamp[0].get_instance(), lamp[1] != story)
