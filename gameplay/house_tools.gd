class_name HouseTools
extends Node3D
## Everything in the house a burglar can use: windows, light switches, hiding spots, and creaky floorboards.
## Also knows how well somebody can be seen. The host decides; everybody shows the same.

const Shell := preload("res://world/lib/room_shell.gd")
const BOARDS := 6
## Firelight flickers and hides more than a lamp does.
const FIRE_SHARE := 0.35

var job: Job
var things: Array[Usable] = []
var boards: Array[CreakyBoard] = []
## What there is to mess with: washers, a television, the piano...
var gadgets: Array[Gadget] = []
## What E would work on now, or null.
var near: Usable
## What is special about this house, or null.
var quirk: Quirk
## The front door where it is locked at night, or null.
var door: FrontDoor

var _lights: Array[Light3D] = []
var _held := 0.0
var _is_spent := false
var _hud := UseHud.new()
var knocks := Knocks.new()


func _ready() -> void:
	add_child(_hud)
	Net.roster_changed.connect(_free_places)
	var keeper := ItemKeeper.new()
	keeper.job = job
	add_child(keeper)
	knocks.name = "Knocks"
	knocks.job = job
	knocks.tools = self
	add_child(knocks)
	var purple := PurpleFire.new()
	purple.job = job
	add_child(purple)
	# Furniture can only be felt out once the physics engine knows about it.
	for i in 2:
		await get_tree().physics_frame
	var skip: Array[RID] = [job.player.get_rid()]
	for item in job.items:
		skip.append(item.get_rid())
	for room: Node3D in job.house.get_node("Rooms").get_children():
		for node in room.find_children("*", "Node3D", true, false):
			if node is Shell:
				_add_windows(room, node, skip)
				_add_switch(room, node)
			elif HidingSpot.PLACES.has(node.scene_file_path.get_file().get_basename()) and node is StaticBody3D:
				_add_hiding_spot(node, skip)
			elif Gadget.kind_of(node) != "":
				_add_gadget(node)
	_add_boards(skip)
	_add_goose(skip)
	knocks.collect()
	things.append_array(knocks.things)
	_add_door()
	if job.night.has("power_cut"):
		for thing in things:
			if thing is LightSwitch:
				thing.is_dead = true
				thing.set_state(1)
	if Haunting.is_fright():
		for thing in things:
			if thing is LightSwitch:
				thing.set_state(1)
	for i in things.size():
		things[i].index = i
	for light in job.house.find_children("*", "Light3D", true, false) + job.yard.find_children("*", "Light3D", true, false):
		if not light is DirectionalLight3D:
			_lights.append(light)
	quirk = Quirk.make(job.house_id)
	if quirk:
		quirk.name = "Quirk"
		quirk.job = job
		quirk.tools = self
		quirk.random.seed = hash([job.night_seed(), "quirk"])
		add_child(quirk)
		quirk.begin(skip)


## The front door, and the zipline into the house that has one.
func _add_door() -> void:
	var kind: String = Houses.ALL[job.house_id].get("door", "")
	if kind == "":
		return
	door = FrontDoor.new()
	door.job = job
	var tree := job.yard.tree_house
	if tree:
		tree.crew = job.crew
		for thing in things:
			if thing is ClimbWindow and thing.is_upstairs() and thing.global_position.distance_to(tree.window_at) < 0.8:
				var ladder := TreeHouse.Ladder.new()
				ladder.tree = tree
				var line := TreeHouse.Line.new()
				line.tree = tree
				line.window = thing
				for part: Usable in [ladder, line]:
					add_child(part)
					things.append(part)
				door.has_tree_house = true
				break
	if door.has_tree_house:
		for thing in things:
			if thing is ClimbWindow and not thing.is_upstairs():
				thing.is_stuck = true
	add_child(door)
	things.append(door)


## Where somebody outside gets into the house from here.
func way_in(from: Vector3) -> Vector3:
	var front := Vector3(HousePlan.DOOR.x, 2.15, HousePlan.DOOR.y)
	if door == null or not door.is_locked():
		return front
	var best := front
	var nearest := INF
	for thing in things:
		var spot := Vector3.INF
		if thing is TreeHouse.Line and from.y > TreeHouse.FLOOR - 1.0:
			return thing.global_position + Vector3.UP * 0.5
		if thing is TreeHouse.Ladder:
			spot = thing.global_position + Vector3.UP * 1.3
		elif thing is ClimbWindow and not thing.is_upstairs() and (thing.is_open() or not thing.is_stuck):
			spot = thing.global_position + Vector3.UP * 0.75
		if spot.is_finite() and from.distance_to(spot) < nearest:
			nearest = from.distance_to(spot)
			best = spot
	return best


## Who left the game no longer hides anywhere.
func _free_places() -> void:
	for thing in things:
		if Net.is_host() and thing is HidingSpot and thing.state != 0 and not Net.players.has(thing.state):
			_change.rpc(thing.index, 0)


## New lights that burglars can be seen in.
func add_lights(more: Array[Light3D]) -> void:
	_lights.append_array(more)


## 0 is hidden in the dark, 1 is in full light.
func visibility(somebody: Node3D) -> float:
	if somebody.is_light_on():
		return 1.0
	var at: Vector3 = somebody.global_position + Vector3.UP * (0.5 if somebody.is_sneaking else 1.1)
	var sum := 0.0
	var space := get_world_3d().direct_space_state
	for light in _lights:
		if not is_instance_valid(light) or not light.is_visible_in_tree():
			continue
		var reach: float = light.omni_range if light is OmniLight3D else light.spot_range
		var way := light.global_position - at
		var distance := way.length()
		if distance > reach:
			continue
		if light is SpotLight3D and rad_to_deg((-light.global_basis.z).angle_to(-way)) > light.spot_angle:
			continue
		# A flicker must not make somebody easier to see right after the lamp went off.
		var energy: float = light.steady_energy if "steady_energy" in light else light.light_energy
		var amount := energy * pow(1.0 - distance / reach, 1.5)
		if LightSwitch.is_fire(light):
			amount *= FIRE_SHARE
		if amount < 0.04:
			continue
		var query := PhysicsRayQueryParameters3D.create(at, light.global_position - way.normalized() * minf(0.35, distance * 0.5))
		query.exclude = [job.player.get_rid()]
		var hit := space.intersect_ray(query)
		if hit.is_empty() or hit["collider"] is Grabbable:
			sum += amount
		# The moon is so strong that a little of it through every wall would light up the whole house.
		elif not light is SpotLight3D or _is_in_room_of(light, at):
			sum += amount * 0.12
	return clampf(sum * 0.75, 0.0, 1.0) * (0.75 if somebody.is_sneaking else 1.0)


func _is_in_room_of(light: Light3D, at: Vector3) -> bool:
	var room := HousePlan.room_at(job.house_id, at)
	return room != "" and job.house.get_node("Rooms/" + room).is_ancestor_of(light)


func _physics_process(delta: float) -> void:
	var is_working := job.phase == Job.Phase.WORK
	_hud.visible = is_working and not job.hud.is_photo_visible() and not job.pc.is_open
	if not is_working:
		return
	_find_near()
	_use(delta)
	if Engine.get_physics_frames() % 6 == 0:
		_hud.light = visibility(job.player)
	_hud.is_hidden = job.player.is_hidden
	_hud.blink = job.player.slip_dark()
	_hud.show_prompt(near.prompt(job.player) if near else "", _held / maxf(0.01, near.hold_seconds(job.player)) if near and _held > 0.0 else 0.0)
	if Net.is_host():
		for board in boards:
			var loudness := board.step_noise(job.crew.everyone().filter(func(somebody): return not Gear.knows(job.crew.id_of(somebody), "oil_can")))
			if loudness > 0.0:
				job.play_for_all("creak", board.global_position, -2.0 if loudness > 5.0 else -16.0)
				_make_noise(loudness, board.global_position)


func _find_near() -> void:
	var player := job.player
	near = null
	if player.hauling or player.is_climbing or not player.can_act or player.slip < 1.0:
		return
	var best := Usable.REACH
	for thing in things:
		if player.is_hidden:
			if thing.state == Net.my_id() and thing is HidingSpot:
				near = thing
				return
			continue
		var distance := thing.distance_to(player)
		if distance > best or thing.prompt(player) == "":
			continue
		var way := thing.global_position - player.eye_position()
		way.y = 0.0
		if way.length() < 0.35 or way.normalized().dot(-player.global_basis.z) > 0.55:
			best = distance
			near = thing


func _use(delta: float) -> void:
	# One press does one thing: whoever comes out of a wardrobe must let go of E before they can hide again.
	# A quick tap can be over again before the next step of a slow computer.
	if not Input.is_action_pressed("finish") and not Input.is_action_just_pressed("finish"):
		_held = 0.0
		_is_spent = false
		return
	if near == null or not near.can_use(job.player):
		_held = 0.0
		return
	if _is_spent:
		return
	_held += delta
	if _held >= near.hold_seconds(job.player):
		_is_spent = true
		_held = 0.0
		var used := near
		var is_soft := job.player.is_sneaking
		# Upstairs windows look at how things were before.
		if used is ClimbWindow and used.is_upstairs():
			used.used_by(job.player)
			_ask.rpc_id(1, used.index, is_soft)
		else:
			_ask.rpc_id(1, used.index, is_soft)
			used.used_by(job.player)


@rpc("any_peer", "call_local", "reliable")
func _ask(index: int, is_sneaking: bool) -> void:
	var id := Net.sender()
	var somebody := job.crew.find(id)
	if not Net.is_host() or job.phase != Job.Phase.WORK or somebody == null or index < 0 or index >= things.size():
		return
	var thing := things[index]
	if thing.distance_to(somebody) > Usable.REACH + 2.5:
		return
	if thing is Gadget and not thing.is_ready():
		return
	var wanted := thing.wanted_state(id)
	if thing is HidingSpot and wanted == id and job.extras.is_watching(somebody):
		job.extras.tell(id, "You are being watched! No hiding now.")
		return
	var is_soft := thing is ClimbWindow and Skills.knows(id, "windows")
	var is_secret := thing is LightSwitch and Skills.knows(id, "fuse")
	if thing is Gadget: # makes its own sounds
		_make_noise(thing.noise(is_sneaking), thing.global_position)
	elif not is_secret:
		job.play_for_all(thing.sound(), thing.global_position, -14.0 if is_sneaking or is_soft else -2.0)
		_make_noise(thing.noise(is_sneaking) * (0.2 if is_soft else 1.0), thing.global_position)
	if wanted >= 0:
		if thing is ClimbWindow and wanted & ClimbWindow.LADDER and not thing.has_ladder():
			_move_ladder(id, thing)
		_change.rpc(index, wanted)
	if thing is Gadget:
		thing.was_used(id)
	if thing is LightSwitch and not is_secret:
		job.extras.lights_changed(thing.global_position)


## Everybody has only one ladder, so it leaves the window where it was.
func _move_ladder(id: int, to: ClimbWindow) -> void:
	for other in things:
		if other is ClimbWindow and other.has_ladder() and other.ladder_owner == id:
			_change.rpc(other.index, other.state & ~ClimbWindow.LADDER)
	to.ladder_owner = id


@rpc("authority", "call_local", "reliable")
func _change(index: int, state: int) -> void:
	things[index].set_state(state)


func _make_noise(amount: float, at: Vector3) -> void:
	job.extras.add_noise(amount, at, true)


func _add_windows(room: Node3D, shell: Node3D, skip: Array[RID]) -> void:
	for i in shell.windows.size():
		var hole: Vector3 = shell.windows[i]
		var thing := ClimbWindow.new()
		thing.pane = shell.panes[i]
		add_child(thing)
		thing.global_position = thing.pane.global_position
		thing.inward = [Vector3.BACK, Vector3.LEFT, Vector3.FORWARD, Vector3.RIGHT][int(hole.x)]
		for part in room.find_children("*", "Node3D", true, false):
			if "openness" in part and part.global_position.distance_to(thing.global_position) < 0.6:
				thing.window = part
		if thing.window == null:
			thing.queue_free()
			continue
		if thing.find_landings(skip, _leads_out.bind(shell, skip)):
			things.append(thing)
		else:
			thing.queue_free()


## On the wall beside the first doorway, inside the room.
func _add_switch(room: Node3D, shell: Node3D) -> void:
	if shell.doorways.is_empty():
		return
	var switch := LightSwitch.new()
	switch.room = room
	var space := get_world_3d().direct_space_state
	for door: Vector3 in shell.doorways:
		for side: float in [1.0, -1.0]:
			var wall := int(door.x)
			var at: Vector3 = shell._point(wall, door.y + side * (door.z / 2.0 + 0.24), 1.2, 0.012)
			var out: Vector3 = [Vector3.BACK, Vector3.LEFT, Vector3.FORWARD, Vector3.RIGHT][wall]
			var from := shell.to_global(at)
			if absf(shell._point(wall, door.y + side * (door.z / 2.0 + 0.4), 0, 0)[0 if wall % 2 == 0 else 2]) > shell._length(wall) / 2.0:
				continue
			if not space.intersect_ray(PhysicsRayQueryParameters3D.create(from + out * 0.7, from + out * 0.05)).is_empty():
				continue
			add_child(switch)
			switch.global_position = from
			switch.rotation.y = atan2(out.x, out.z)
			switch.collect()
			if switch.has_lights():
				things.append(switch)
			else:
				switch.queue_free()
			return
	switch.free()


func _add_hiding_spot(furniture: Node3D, skip: Array[RID]) -> void:
	var place: Array = HidingSpot.PLACES[furniture.scene_file_path.get_file().get_basename()]
	var spot := HidingSpot.new()
	spot.eyes = place[0]
	spot.words = place[1]
	spot.inside = place[2]
	add_child(spot)
	if spot.settle(furniture, skip):
		things.append(spot)
	else:
		spot.queue_free()


func _add_gadget(node: Node3D) -> void:
	var kind := Gadget.kind_of(node)
	if Gadget.KINDS[kind].has("is_only") and gadgets.any(func(other): return other.kind == kind):
		return
	var gadget := Gadget.new()
	add_child(gadget)
	gadget.setup(node, job)
	gadgets.append(gadget)
	things.append(gadget)


## Host only. Something that runs and that the owner can hear, or null.
func running() -> Gadget:
	for gadget in gadgets:
		if gadget.is_on():
			return gadget
	return null


## Host only.
func switch_off(gadget: Gadget) -> void:
	if gadget.is_on():
		_change.rpc(gadget.index, gadget.state + 1)


## How much of somebody's footsteps can be heard next to a running washer.
func cover(at: Vector3) -> float:
	return Gadget.COVER if gadgets.any(func(gadget): return gadget.kind == "washer" and gadget.is_on() and gadget.global_position.distance_to(at) < Gadget.COVER_DISTANCE) else 1.0


## In the same places on every computer, on free floor.
func _add_boards(skip: Array[RID]) -> void:
	var random := RandomNumberGenerator.new()
	random.seed = hash(job.house_id) + job.items.size()
	var shape := BoxShape3D.new()
	shape.size = Vector3(1.2, 0.5, 0.7)
	var query := PhysicsShapeQueryParameters3D.new()
	query.shape = shape
	query.exclude = skip
	var rooms := job.house.get_node("Rooms").get_children().filter(func(room): return not room.name in ["Kitchen", "Bathroom"])
	for attempt in 120:
		if boards.size() >= BOARDS * (2 if job.night.has("creaky") else 1):
			break
		var room: Node3D = rooms[attempt % rooms.size()]
		var size: Vector2 = room.get_node("Shell").size
		var at := room.global_position + Vector3(random.randf_range(-0.42, 0.42) * size.x, 0.0, random.randf_range(-0.42, 0.42) * size.y)
		query.transform = Transform3D(Basis.IDENTITY, at + Vector3.UP * 0.32)
		if not get_world_3d().direct_space_state.intersect_shape(query, 1).is_empty():
			continue
		if not has_floor(at):
			continue
		if boards.any(func(other): return other.global_position.distance_to(at) < 1.6):
			continue
		var board := CreakyBoard.new()
		board.position = at
		add_child(board)
		boards.append(board)


## Somewhere else every night, but in the same place on every computer.
func _add_goose(skip: Array[RID]) -> void:
	var random := RandomNumberGenerator.new()
	random.seed = hash([job.night_seed(), "goose"])
	var walkable := {}
	var shape := BoxShape3D.new()
	shape.size = Vector3(0.5, 0.5, 0.5)
	var query := PhysicsShapeQueryParameters3D.new()
	query.shape = shape
	query.exclude = skip
	var rooms := job.house.get_node("Rooms").get_children()
	for attempt in 200:
		var room: Node3D = rooms[random.randi() % rooms.size()]
		var size: Vector2 = room.get_node("Shell").size
		# Along a wall, where nobody trips over her.
		var spot := Vector2(random.randf_range(-0.5, 0.5) * (size.x - 0.9), (size.y - 0.9) / 2.0 * (1.0 if random.randf() < 0.5 else -1.0))
		if random.randf() < 0.5:
			spot = Vector2((size.x - 0.9) / 2.0 * (1.0 if random.randf() < 0.5 else -1.0), random.randf_range(-0.5, 0.5) * (size.y - 0.9))
		var at := room.global_position + Vector3(spot.x, 0.0, spot.y)
		query.transform = Transform3D(Basis.IDENTITY, at + Vector3.UP * 0.3)
		if not get_world_3d().direct_space_state.intersect_shape(query, 1).is_empty() or _blocks_doorway(room, at) or not has_floor(at):
			continue
		# Not where somebody climbs in, or petting her gets in the way of climbing out.
		if things.any(func(thing): return thing is ClimbWindow and thing.inside.distance_to(at) < 1.3):
			continue
		if not walkable.has(room):
			walkable[room] = _walkable_spots(room, skip)
		if not walkable[room].any(func(place): return place.distance_to(at) < 0.95):
			continue
		var goose := GoldenGoose.new()
		goose.position = at
		goose.rotation.y = random.randf() * TAU
		add_child(goose)
		things.append(goose)
		return


## Is there a floor to put something on, away from the stairs and the hole above them?
func has_floor(at: Vector3, space_around := 0.55) -> bool:
	for stairs: Dictionary in HousePlan.of(job.house_id)["stairs"]:
		if stairs["rect"].grow(space_around).has_point(Vector2(at.x, at.z)):
			return false
	return not get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(at + Vector3.UP * 0.1, at + Vector3.DOWN * 0.1)).is_empty()


## Can somebody walk from here to a door of the same room? Feels its way toward the closest one.
func _leads_out(from: Vector3, shell: Node3D, skip: Array[RID]) -> bool:
	const STEP := 0.2
	var shape := CapsuleShape3D.new()
	shape.radius = 0.31
	shape.height = 1.5
	var query := PhysicsShapeQueryParameters3D.new()
	query.shape = shape
	query.exclude = skip
	var doors: Array = shell.doorways.map(func(door: Vector3): return shell.to_global(shell._point(int(door.x), door.y, 0.0, 0.3)))
	var next := {Vector2i.ZERO: 0.0} # places to try -> how far they are from a door
	var seen := {}
	while not next.is_empty() and seen.size() < 700:
		var cell: Vector2i = next.keys()[0]
		for other: Vector2i in next:
			if next[other] < next[cell]:
				cell = other
		next.erase(cell)
		seen[cell] = true
		var place := from + Vector3(cell.x * STEP, 0.0, cell.y * STEP)
		query.transform = Transform3D(Basis.IDENTITY, place + Vector3.UP * 0.85)
		if cell != Vector2i.ZERO and not get_world_3d().direct_space_state.intersect_shape(query, 1).is_empty():
			continue
		for way: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
			var beside := cell + way
			var at := from + Vector3(beside.x * STEP, 0.0, beside.y * STEP)
			var shortest := INF
			for door: Vector3 in doors:
				shortest = minf(shortest, Vector2(door.x - at.x, door.z - at.z).length())
			if shortest < 0.3:
				return true
			if not seen.has(beside):
				next[beside] = shortest
	return doors.is_empty()


## Where somebody can get to in this room from its doorways, around the furniture. The same on every computer.
func _walkable_spots(room: Node3D, skip: Array[RID]) -> Array[Vector3]:
	const STEP := 0.3
	var shape := CapsuleShape3D.new()
	shape.radius = 0.36
	shape.height = 1.5
	var query := PhysicsShapeQueryParameters3D.new()
	query.shape = shape
	query.exclude = skip
	var shell: Node3D = room.get_node("Shell")
	var half: Vector2 = shell.size / 2.0
	var next: Array[Vector2i] = []
	for door: Vector3 in shell.doorways:
		var at: Vector3 = shell._point(int(door.x), door.y, 0.0, 0.45)
		next.append(Vector2i(roundi(at.x / STEP), roundi(at.z / STEP)))
	var seen := {}
	var found: Array[Vector3] = []
	while not next.is_empty():
		var cell: Vector2i = next.pop_back()
		if seen.has(cell) or absf(cell.x * STEP) > half.x or absf(cell.y * STEP) > half.y:
			continue
		seen[cell] = true
		var place := shell.to_global(Vector3(cell.x * STEP, 0.0, cell.y * STEP))
		query.transform = Transform3D(Basis.IDENTITY, place + Vector3.UP * 0.85)
		if not get_world_3d().direct_space_state.intersect_shape(query, 1).is_empty():
			continue
		found.append(place)
		for way: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
			next.append(cell + way)
	return found


func _blocks_doorway(room: Node3D, at: Vector3) -> bool:
	for shell in room.find_children("*", "Node3D", true, false):
		if shell is Shell:
			for door: Vector3 in shell.doorways:
				var middle: Vector3 = shell.to_global(shell._point(int(door.x), door.y, 0.0, 0.0))
				if Vector2(middle.x - at.x, middle.z - at.z).length() < door.z / 2.0 + 0.6:
					return true
	return false
