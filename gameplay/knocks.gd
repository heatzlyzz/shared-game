class_name Knocks
extends Node3D
## Slapstick. Whoever does not sneak bumps into loose furniture: the first time it wobbles, the second time it falls.
## With something tall in their hands they knock things over at once, and bonk against every doorway.
## Everybody feels their own bumps, the host decides what comes of them, and everybody sees the same.

## Straight into it, or only along it.
const HARD := 2.2
const SOFT := 0.9
## Something wobbly stays unsteady for so long.
const UNSTEADY_MSEC := 5000
const REST_MSEC := 700
const BONK_REST_MSEC := 5000
## From this size on, something is awkward to carry.
const TALL := 0.43
const BRUSH := 0.2
const WOBBLE_NOISE := 3.0
const BONK_NOISE := 5.0
const PAINTING_REACH := 6.5
const OWNER_REACH := 1.3
## Instead of a peer id: the owner did it himself, with the bat.
const OWNER := -1
const TIDY_LINES := ["Who put the %s to bed?", "Get up, %s. I am the only one who sleeps here.", "Even the %s is tired.", "Again, %s? Really?"]

var job: Job
var tools: HouseTools
var things: Array[Wobbly] = []
## Peer id -> how often they knocked something over or bonked.
var count := {}

var _by_body := {}
var _hit_at := {}
var _unsteady_until := {}
var _speed := Vector3.ZERO
var _room := ""
var _bonked_at := -BONK_REST_MSEC
var _tidied := 0


## Finds everything loose, in the same order on every computer.
func collect() -> void:
	var spots: Array[Vector3] = []
	for room in job.house.get_node("Rooms").get_children():
		for spot in room.get_node("Spots").get_children():
			spots.append(spot.global_position)
	for room: Node3D in job.house.get_node("Rooms").get_children():
		var nodes := room.find_children("*", "Node3D", true, false)
		for node: Node3D in nodes:
			var id := node.scene_file_path.get_file().get_basename()
			if node is StaticBody3D and Wobbly.THINGS.has(id):
				var thing := _add(node, Wobbly.THINGS[id])
				# Nothing that things stand on: they would hang in the air.
				if _holds_something(node, thing, nodes, spots):
					things.erase(thing)
					thing.queue_free()
				else:
					_by_body[node] = thing
			elif node.get_script() and node.get_script().resource_path.ends_with("/picture_frame.gd"):
				_add(node, ["painting", 0.0, "", true])


func _add(node: Node3D, info: Array) -> Wobbly:
	var thing := Wobbly.new()
	add_child(thing)
	thing.setup(node, info)
	things.append(thing)
	return thing


func _holds_something(node: Node3D, thing: Wobbly, nodes: Array[Node], spots: Array[Vector3]) -> bool:
	var above := func(at: Vector3) -> bool:
		var off := at - node.global_position
		return off.y > 0.15 and off.y < thing.height + 0.15 and Vector2(off.x, off.z).length() < 0.4
	return spots.any(above) or nodes.any(func(other): return other.scene_file_path != "" and not node.is_ancestor_of(other) and not other.is_ancestor_of(node) and above.call(other.global_position))


func _physics_process(_delta: float) -> void:
	if job.phase != Job.Phase.WORK:
		return
	_feel()
	if Net.is_host() and job.extras.homeowner.is_awake() and Engine.get_physics_frames() % 10 == 0:
		_let_owner_tidy()


## What this player walks into.
func _feel() -> void:
	var player := job.player
	var before := _speed
	_speed = player.velocity * Vector3(1, 0, 1)
	var room := HousePlan.room_at(job.house_id, player.global_position)
	var old_room := _room
	_room = room
	if not player.can_act or player.is_hidden or player.is_climbing or player.is_sneaking:
		return
	for i in player.get_slide_collision_count():
		var hit := player.get_slide_collision(i)
		var push := -hit.get_normal().dot(before)
		if _by_body.has(hit.get_collider()) and push > SOFT:
			_hit(_by_body[hit.get_collider()], before, push > HARD and _is_awkward())
	if not _is_awkward() or before.length() < HARD:
		return
	for body in _by_body:
		var thing: Wobbly = _by_body[body]
		var off := player.hold_position() - thing.global_position
		var side := Vector3(off.x, 0, off.z)
		if not thing.is_lying() and off.y > -0.5 and off.y < thing.height and side.length() < BRUSH + thing.reach(side.normalized()):
			_hit(thing, before, true)
	if room != old_room and room != "" and Time.get_ticks_msec() - _bonked_at > BONK_REST_MSEC and absf(player.velocity.y) < 0.5:
		_bonked_at = Time.get_ticks_msec()
		_ask_bonk.rpc_id(1, room)


func _is_awkward() -> bool:
	var item := job.player.held_item
	if item == null:
		return false
	var size: Vector3 = ItemKinds.ALL[item.kind]["size"]
	return maxf(size.x, size.y) >= TALL


func _hit(thing: Wobbly, way: Vector3, is_hard: bool) -> void:
	var now := Time.get_ticks_msec()
	if thing.is_lying() or now - _hit_at.get(thing, -REST_MSEC) < REST_MSEC:
		return
	_hit_at[thing] = now
	_ask_knock.rpc_id(1, thing.index, atan2(way.x, way.z), is_hard)


@rpc("any_peer", "call_local", "reliable")
func _ask_knock(index: int, angle: float, is_hard: bool) -> void:
	var id := Net.sender()
	var somebody := job.crew.find(id)
	if not Net.is_host() or job.phase != Job.Phase.WORK or somebody == null or index < 0 or index >= tools.things.size() or not is_finite(angle):
		return
	var thing := tools.things[index] as Wobbly
	if thing == null or thing.is_painting or thing.is_lying() or thing.global_position.distance_to(somebody.global_position) > 3.0:
		return
	var now := Time.get_ticks_msec()
	var way := _free_way(thing, angle) if is_hard or now < _unsteady_until.get(index, 0) else 0
	_unsteady_until[index] = now + UNSTEADY_MSEC
	if way > 0:
		count[id] = count.get(id, 0) + 1
		job.tape.mark("fall", id, thing.global_position, thing.what, 3.0 + thing.loudness / 7.0)
	_show_knock.rpc(index, way, angle, id)
	tools._make_noise(thing.loudness if way > 0 else WOBBLE_NOISE, thing.global_position)


## The way it can fall that is closest to where it was pushed, counted from 1. 0 when there is no room.
func _free_way(thing: Wobbly, angle: float) -> int:
	var first := roundi(angle / TAU * Wobbly.WAYS)
	var shape := BoxShape3D.new()
	var query := PhysicsShapeQueryParameters3D.new()
	query.shape = shape
	var skip: Array[RID] = [_by_body.find_key(thing).get_rid(), job.player.get_rid()]
	for item in job.items:
		skip.append(item.get_rid())
	query.exclude = skip
	for turn: int in [0, 1, -1, 2, -2, 3, -3]:
		var number := posmod(first + turn, Wobbly.WAYS)
		var box := thing.lying_box(Wobbly.way_of(number))
		shape.size = (box.basis.get_scale() - Vector3(0.06, 0.14, 0.02)).maxf(0.05)
		query.transform = Transform3D(box.basis.orthonormalized(), box.origin + Vector3.UP * 0.02)
		if not get_world_3d().direct_space_state.intersect_shape(query, 1).is_empty():
			continue
		var tip := box.origin + box.basis.z * 0.5
		if not tools.has_floor(Vector3(tip.x, thing.global_position.y, tip.z), 0.1):
			continue
		# Never on top of somebody.
		if job.crew.everyone().any(func(somebody): return AABB(-Vector3.ONE * 0.5, Vector3.ONE).grow(0.0).intersects(_around(box, somebody.global_position))):
			continue
		return number + 1
	return 0


## Somebody's body, measured in this box.
func _around(box: Transform3D, feet: Vector3) -> AABB:
	var middle := box.affine_inverse() * (feet + Vector3.UP * 0.3)
	var wide := Vector3(0.3, 0.3, 0.3) / box.basis.get_scale()
	return AABB(middle - wide, wide * 2.0)


@rpc("authority", "call_local", "reliable")
func _show_knock(index: int, way: int, angle: float, id: int) -> void:
	var thing := tools.things[index] as Wobbly
	var top := thing.global_position + Vector3.UP * (thing.height * 0.8 + 0.15)
	if way == 0:
		thing.wobble(Vector3.BACK.rotated(Vector3.UP, angle))
		job.sounds.play_at("boing", top, -6.0, 0.1)
		return
	Wobbly.shout(job, "CLONK!" if thing.loudness < 20.0 else "CLANG!", top)
	thing.set_state(way)
	job.sounds.play_at("bonk", top, 0.0, 0.1)
	if id == OWNER:
		job.extras.hud.say("He hit his own %s!" % thing.what if job.extras.homeowner.info.get("who", "grandpa") == "grandpa" else "She hit her own %s!" % thing.what)
	else:
		job.extras.hud.say(thing.sorry if id == Net.my_id() else "%s lost a fight against a %s." % [_name_of(id), thing.what])
	await get_tree().create_timer(Wobbly.FALL_SECONDS * 0.4).timeout
	if is_instance_valid(thing):
		job.sounds.play_at("bump_hard", thing.global_position, 0.0, 0.1)
		Effects.puff(job, thing.global_position, 0.5)
		Effects.stars(job, thing.global_position + Vector3.UP * 0.4)


## Through a doorway with something tall, and not carefully. "room" is the one they came into.
@rpc("any_peer", "call_local", "reliable")
func _ask_bonk(room: String) -> void:
	var id := Net.sender()
	var somebody := job.crew.find(id)
	if not Net.is_host() or job.phase != Job.Phase.WORK or somebody == null:
		return
	count[id] = count.get(id, 0) + 1
	job.tape.mark("bonk", id, somebody.global_position, "doorway", 4.0)
	var at: Vector3 = somebody.eye_position() + Vector3.UP * 0.25
	var painting: Wobbly = null
	for thing in things:
		if thing.is_painting and not thing.is_lying() and HousePlan.room_at(job.house_id, thing.global_position) == room and thing.global_position.distance_to(at) < (painting.global_position.distance_to(at) if painting else PAINTING_REACH):
			painting = thing
	_show_bonk.rpc(at, painting.index if painting else -1, 1 + count[id] % 2)
	tools._make_noise(BONK_NOISE, somebody.global_position)


@rpc("authority", "call_local", "reliable")
func _show_bonk(at: Vector3, painting: int, turn: int) -> void:
	job.sounds.play_at("bonk", at, -2.0, 0.12)
	Wobbly.shout(job, "BONK!", at, UiLook.CORAL)
	if painting >= 0:
		tools.things[painting].set_state(turn)
		job.sounds.play_at("squeak", tools.things[painting].global_position, -14.0)


## When the owner is up and comes past, he grumbles and puts it right.
func _let_owner_tidy() -> void:
	var owner_ := job.extras.homeowner
	if owner_.suspicion > 0.0 or not owner_.is_moving or owner_.state == Homeowner.State.CHASING:
		return
	for thing in things:
		if thing.is_lying() and thing.global_position.distance_to(owner_.global_position) < OWNER_REACH + (0.9 if thing.is_painting else 0.0) and not _is_in_the_way(thing):
			tools._change.rpc(thing.index, 0)
			job.play_for_all(owner_.voice("huh"), owner_.global_position + Vector3.UP * 1.4)
			job.play_for_all("put_down", thing.global_position)
			job.extras._say.rpc("%s: %s" % [owner_.info["grandpa"], TIDY_LINES[_tidied % TIDY_LINES.size()] % thing.what])
			_tidied += 1
			return


func _is_in_the_way(thing: Wobbly) -> bool:
	return not thing.is_painting and job.crew.everyone().any(func(somebody): return thing._base.distance_to(somebody.global_position) < 0.7)


func _name_of(id: int) -> String:
	return Net.players[id]["name"] if Net.players.has(id) else "Somebody"
