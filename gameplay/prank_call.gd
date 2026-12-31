class_name PrankCall
extends Node3D
## The computer in the truck can ring the cordless phone of the house, in whatever room is on the screen.
## The owner gets up, or stops searching, and goes to answer it. On the way he still sees burglars. While he talks he sees
## nobody, but a loud noise or bumping into him ends the call. The host decides everything.

const MODEL := preload("res://gameplay/models/cordless.glb")
const CALLS := 2
const RING_EVERY := 2.1
const TALK_LINE := 3.1
## Somebody this close to him ends the call, and so does a noise like this.
const BUMP := 0.8
const LOUD := 17.0
## Where the hand goes: the handset stands in the cradle.
const IN_CRADLE := Vector3(0, 0.168, -0.008)
const TALKS := [
	["Hello? ...Who is this?", "Nine hundred ducks?!", "I did NOT order nine hundred ducks.", "...How much per duck?", "No. NO. Good night!"],
	["Hello? Barbara?", "You are not Barbara.", "Then how do you know my shoe size?", "...Fine. Eleven.", "Never call again. Bye, Barbara."],
	["Hello? ...A survey? NOW?", "Question one. Go on.", "Yes. No. Only on Tuesdays.", "That is a very personal question.", "Did I win something? ...Hello?"],
	["Hello? ...What about the moon?", "It is WHERE?", "Let me look. ...Yes. Still there.", "You called me for that?!", "Unbelievable. Good night."],
	["Hello? ...Speaking.", "The warranty on my WHAT?", "I never owned a submarine.", "...Does it come in blue?", "Send me a brochure. Good night."],
	["Hello? ...Pizza? Now?", "I did not order a pizza.", "...What is on it?", "Pineapple?! Shame on you.", "Leave it on the porch. Good night."],
]

var job: Job
## Calls left tonight. The same for the whole crew.
var left := CALLS
var is_ringing := false
## Where he has to stand to pick it up.
var stand := Vector3.ZERO

var _cradle: Node3D
var _handset: Node3D
var _lamp := OmniLight3D.new()
var _next_ring := 0.0
var _shake := 0.0
var _caller := 0
var _is_talking := false


func _ready() -> void:
	var source := MODEL.instantiate()
	_cradle = source.get_node("Cradle")
	_handset = source.get_node("Handset")
	add_child(source)
	_handset.position = IN_CRADLE
	_lamp.light_color = Color("ff5a48")
	_lamp.omni_range = 1.6
	_lamp.light_energy = 0.0
	_lamp.position = Vector3(0, 0.3, 0.12)
	add_child(_lamp)
	hide()


## "" when it can ring now, or else why not.
func trouble() -> String:
	var state := job.extras.homeowner.state
	if Modes.now() == "relaxed":
		return "Everybody took a sleeping pill"
	if is_ringing:
		return "Ringing..."
	if state == Homeowner.State.ON_PHONE:
		return "On the phone!"
	if left <= 0:
		return "They blocked your number"
	if state not in [Homeowner.State.ASLEEP, Homeowner.State.SEARCHING, Homeowner.State.LEAVING] or job.extras.homeowner.suspicion > 0.0:
		return "Not now"
	return ""


## Any computer: rings in the room with this number.
func dial(room: int) -> void:
	_ask.rpc_id(1, room)


@rpc("any_peer", "call_local", "reliable")
func _ask(room: int) -> void:
	var rooms := job.house.get_node("Rooms").get_children()
	if not Net.is_host() or not job.extras.is_active or room < 0 or room >= rooms.size() or trouble() != "":
		return
	var spot := _find_spot(rooms[room])
	if spot.is_empty():
		job.extras.tell(Net.sender(), "No phone in that room. Try another one!")
		return
	_caller = Net.sender()
	stand = spot[1]
	var way: Vector3 = stand - spot[0]
	_ring.rpc(spot[0], atan2(way.x, way.z), left - 1)
	job.extras.say_to_all("The phone rings in the %s!" % Job.room_name(rooms[room]).to_lower())
	job.extras.homeowner.answer()


## A place on the furniture that he can reach from the floor, or on the floor when there is none: [the place, where he stands].
func _find_spot(room: Node3D) -> Array:
	var rect: Rect2 = HousePlan.of(job.house_id)["rooms"][String(room.name)][0].grow(-0.25)
	var ground := HousePlan.UPSTAIRS * HousePlan.story_at(room.global_position.y)
	var map := get_world_3d().navigation_map
	for attempt in 260:
		var is_high := attempt < 200
		var at := Vector3(randf_range(rect.position.x, rect.end.x), ground, randf_range(rect.position.y, rect.end.y))
		var top := _top(at + Vector3.UP * 1.35)
		if is_high != (top > ground + 0.4) or top < ground - 0.1 or top > ground + 1.15:
			continue
		at.y = top
		if not _is_free(at):
			continue
		var beside := NavigationServer3D.map_get_closest_point(map, Vector3(at.x, ground, at.z))
		var away := Vector2(beside.x - at.x, beside.z - at.z).length()
		beside.y = ground
		if away > 0.75 or not is_high and away > 0.1 or HousePlan.room_at(job.house_id, beside) != String(room.name):
			continue
		if not is_high: # not under his own feet
			beside = NavigationServer3D.map_get_closest_point(map, beside + Vector3(0.45, 0, 0).rotated(Vector3.UP, randf() * TAU))
			beside.y = ground
		if _is_way_to(beside):
			return [at, beside]
	return []


## From beside his bed, or from where he is now.
func _is_way_to(at: Vector3) -> bool:
	var owner_ := job.extras.homeowner
	var from := owner_.global_position if owner_.visible else owner_.bedroom
	var path := NavigationServer3D.map_get_path(get_world_3d().navigation_map, from, at, true)
	return not path.is_empty() and path[-1].distance_to(at) < 0.35


## How high the furniture or the floor is under this point.
func _top(from: Vector3) -> float:
	var hit := get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(from, from + Vector3.DOWN * 1.6))
	return hit["position"].y if not hit.is_empty() and hit["collider"] is StaticBody3D and hit["normal"].y > 0.95 else -INF


## Flat all around, nothing in the way above it, and not where one of the things belongs.
func _is_free(at: Vector3) -> bool:
	for side in 6:
		var edge := at + Vector3(0.1, 0, 0).rotated(Vector3.UP, side * TAU / 6.0)
		if absf(_top(edge + Vector3.UP * 0.4) - at.y) > 0.015:
			return false
	for item in job.items:
		if Vector2(item.home.x - at.x, item.home.z - at.z).length() < 0.4 and absf(item.home.y - at.y) < 0.6:
			return false
	var query := PhysicsShapeQueryParameters3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(0.2, 0.34, 0.2)
	query.shape = box
	query.transform.origin = at + Vector3.UP * 0.2
	return get_world_3d().direct_space_state.intersect_shape(query, 1).is_empty()


@rpc("authority", "call_local", "reliable")
func _ring(at: Vector3, yaw: float, calls_left: int) -> void:
	left = calls_left
	global_position = at
	rotation.y = yaw
	_handset.show()
	is_ringing = true
	_next_ring = 0.0
	show()


@rpc("authority", "call_local", "reliable")
func _set_talking(is_talking: bool) -> void:
	is_ringing = false
	_handset.visible = not is_talking


@rpc("authority", "call_local", "reliable")
func _won() -> void:
	Settings.win_trophy("prank")


func _process(delta: float) -> void:
	if not visible:
		return
	_shake = maxf(0.0, _shake - delta)
	var buzz := minf(1.0, _shake * 3.0) if is_ringing else 0.0
	_handset.position = IN_CRADLE + Vector3.UP * 0.012 * absf(sin(_shake * 46.0)) * buzz
	_handset.rotation.z = 0.07 * sin(_shake * 60.0) * buzz
	_lamp.light_energy = 1.4 * buzz
	if is_ringing and job.phase == Job.Phase.WORK:
		_next_ring -= delta
		if _next_ring <= 0.0:
			_next_ring = RING_EVERY
			_shake = 1.2
			job.sounds.play_at("phone", global_position, -3.0)


## On the game's own clock, so that a slow computer does not notice late.
func _physics_process(_delta: float) -> void:
	if visible and Net.is_host():
		_watch()


## He may pick it up, but he may also find a burglar first.
func _watch() -> void:
	var state := job.extras.homeowner.state
	if is_ringing and state == Homeowner.State.ON_PHONE:
		_is_talking = true
		_set_talking.rpc(true)
		job.tape.mark("call", _caller, global_position, job.extras.homeowner.info["grandpa"], 4.0)
		if Net.players.has(_caller):
			_won.rpc_id(_caller)
	elif is_ringing and state not in [Homeowner.State.WAKING, Homeowner.State.ANSWERING]:
		_set_talking.rpc(false)
	elif _is_talking and state != Homeowner.State.ON_PHONE:
		_is_talking = false
		_set_talking.rpc(false)
