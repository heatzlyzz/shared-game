class_name HeavyLifting
extends Node
## Pianos and couches. One burglar can only drag them, slowly and loudly. A second one takes the other end, and up they go.
## The host moves them. Everybody knows who holds what. A part of the job, which friends reach by name.

const MOST_HANDS := 2
## Between the thing and the middle of whoever carries it.
const SPAN := 0.42
const LIFT := 0.2
const STRENGTH := 14.0
const FASTEST := 4.0
const TURN_STRENGTH := 10.0
const TURN_FASTEST := 4.5
## This much too far away for this long, and it slips out of the hands.
const TOO_FAR := 0.75
const TOO_LONG := 0.45
const REACH := 2.9
## Dragging makes a noise every so many meters.
const SCRAPE_STEP := 0.55
const SCRAPE_NOISE := 3.2
const SNEAKY_SCRAPE_NOISE := 0.8
const CRASH_NOISE := 20.0
const SET_DOWN_NOISE := 3.0
## A slope steeper than this, and it goes down by itself.
const STEEP := 0.12
const SLIDE_SPEED := 2.8
const SLIDE_NOISE := 11.0
const SLIDE_BANG_SECONDS := 0.32

var job: Job

## Item number -> peer ids of whoever holds it, in the order they came.
var _teams := {}
## Item number -> quarter turns between the thing and the line between its carriers.
var _turns := {}
var _dragged := {}
## Peer id -> how long they have been too far away.
var _away := {}
## Item number -> seconds since the last bang on the way down.
var _sliding := {}
## Things the local player let go of while standing in them.
var _leaving: Array[Grabbable] = []


func _ready() -> void:
	job.player.wants_to_haul.connect(func(item): _ask_lift.rpc_id(1, job.items.find(item)))
	job.player.wants_to_let_go.connect(func(): _ask_drop.rpc_id(1))
	Net.roster_changed.connect(_forget_who_left)


func hands_on(item: Grabbable) -> int:
	return _teams.get(job.items.find(item), []).size()


func is_hauling(id: int) -> bool:
	return _teams.values().any(func(team): return team.has(id))


func is_carried(item: Grabbable) -> bool:
	return hands_on(item) > 0


## Host only: nobody holds anything any more.
func drop_all() -> void:
	for index: int in _teams.keys():
		_let_go_of(index, [], false)


@rpc("any_peer", "call_local", "reliable")
func _ask_lift(index: int) -> void:
	var id := Net.sender()
	var somebody := job.crew.find(id)
	if not Net.is_host() or job.phase != Job.Phase.WORK or somebody == null or index < 0 or index >= job.items.size():
		return
	var item := job.items[index]
	var team: Array = _teams.get(index, [])
	if not item.is_big or team.size() >= MOST_HANDS or somebody.is_hidden or item.global_position.distance_to(somebody.global_position) > REACH:
		return
	if _teams.values().any(func(other): return other.has(id)):
		return
	team = team + [id]
	_sliding.erase(index)
	item.gravity_scale = 0.0
	item.sleeping = false
	item.is_dragged = true
	_show_team.rpc(index, team)
	_turns[index] = _best_turn(item, _line(item, team), team.size() == MOST_HANDS)
	job._last_holders[index] = id
	job.play_for_all(item.sound("lift"), item.global_position, 2.0)


@rpc("any_peer", "call_local", "reliable")
func _ask_drop() -> void:
	var id := Net.sender()
	if not Net.is_host():
		return
	for index: int in _teams.keys():
		if _teams[index].has(id):
			_let_go_of(index, _teams[index].filter(func(other): return other != id), true)


func _forget_who_left() -> void:
	if not Net.is_host():
		return
	for index: int in _teams.keys():
		var left: Array = _teams[index].filter(func(id): return Net.players.has(id))
		if left.size() < _teams[index].size():
			_let_go_of(index, left, true)


## Somebody lets go, and "left" still hold on.
func _let_go_of(index: int, left: Array, is_gentle: bool) -> void:
	var item := job.items[index]
	_show_team.rpc(index, left)
	if not left.is_empty():
		_turns[index] = _best_turn(item, _line(item, left), false)
		_bang(item, CRASH_NOISE * 0.4 if is_gentle else CRASH_NOISE)
		return
	_dragged.erase(index)
	item.gravity_scale = 1.0
	item.is_dragged = false
	if _slope(item).length() > STEEP:
		_sliding[index] = 0.0
		return
	if not is_gentle:
		_bang(item, CRASH_NOISE)
	var way := item.global_basis.x
	var floor_at := _floor(item.global_position, item.global_position.y)
	await get_tree().physics_frame
	if not _teams.has(index) and item.is_inside_tree():
		item.set_down(Vector3(item.global_position.x, floor_at, item.global_position.z), atan2(-way.z, way.x))
		if is_gentle:
			job.play_for_all(item.sound("set"), item.global_position, 3.0)
			_make_noise(SET_DOWN_NOISE, item)


@rpc("authority", "call_local", "reliable")
func _show_team(index: int, team: Array) -> void:
	var item := job.items[index]
	var player := job.player
	if team.is_empty():
		_teams.erase(index)
	else:
		_teams[index] = team
	if team.has(Net.my_id()):
		player.hauling = item
		player.haul_hands = team.size()
		player.haul_reach = item.half_length() if team.size() == MOST_HANDS else 0.0
		player.add_collision_exception_with(item)
		player.ray.add_exception(item)
		_leaving.erase(item)
	elif player.hauling == item:
		player.hauling = null
		player.ray.remove_exception(item)
		_leaving.append(item)


func _physics_process(delta: float) -> void:
	for item in _leaving.duplicate():
		if not is_instance_valid(item) or not item.is_around(job.player.global_position, 0.33):
			_leaving.erase(item)
			if is_instance_valid(item):
				job.player.remove_collision_exception_with(item)
	if not Net.is_host() or job.phase != Job.Phase.WORK:
		return
	for index: int in _teams.keys():
		_carry(index, delta)
	for index: int in _sliding.keys():
		_slide(index, delta)


func _carry(index: int, delta: float) -> void:
	var item := job.items[index]
	var team: Array = _teams[index]
	for id: int in team:
		var somebody := job.crew.find(id)
		if somebody == null or somebody.is_hidden:
			_let_go_of(index, team.filter(func(other): return other != id), true)
			return
	var line := _line(item, team)
	var is_team := team.size() == MOST_HANDS
	var turn: int = _turns[index]
	var half := item.half_length() if turn % 2 == 0 else item.half_depth()
	var feet: Vector3 = job.crew.find(team[0]).global_position
	var goal := feet + line * (half + SPAN)
	if is_team:
		goal = (feet + job.crew.find(team[1]).global_position) / 2.0
	for id: int in team:
		var way: Vector3 = job.crew.find(id).global_position - item.global_position
		var off := absf(Vector2(way.x, way.z).length() - half - SPAN)
		_away[id] = _away.get(id, 0.0) + delta if off > TOO_FAR or absf(way.y) > 2.0 else 0.0
		if _away[id] > TOO_LONG:
			_away.erase(id)
			job.extras.tell(id, "The %s slipped out of your hands!" % item.item_name)
			_let_go_of(index, team.filter(func(other): return other != id), false)
			return
	var near := _floor(goal - line * half * 0.9, goal.y) + (LIFT if is_team else 0.09)
	var far := _floor(goal + line * half * 0.9, goal.y) + (LIFT if is_team else 0.015)
	goal.y = (near + far) / 2.0
	var x := (line * half * 1.8 + Vector3.UP * (far - near)).normalized()
	var z := x.cross(Vector3.UP).normalized()
	var wanted := Basis(x, z.cross(x), z) * Basis(Vector3.UP, turn * PI / 2.0)
	var before := item.linear_velocity
	item.linear_velocity = ((goal - item.global_position) * STRENGTH).limit_length(FASTEST)
	var spin := (wanted * item.global_basis.orthonormalized().inverse()).get_rotation_quaternion().normalized()
	if spin.w < 0.0:
		spin = -spin
	var angle := spin.get_angle()
	item.angular_velocity = spin.get_axis() * minf(angle * TURN_STRENGTH, TURN_FASTEST) if angle > 0.002 else Vector3.ZERO
	if is_team:
		item.is_dragged = false
		return
	item.is_dragged = true
	_dragged[index] = _dragged.get(index, 0.0) + Vector2(before.x, before.z).length() * delta
	if _dragged[index] > SCRAPE_STEP:
		_dragged[index] = 0.0
		var is_sneaking: bool = job.crew.find(team[0]).is_sneaking
		job.play_for_all("drag", item.global_position, -15.0 if is_sneaking else -3.0)
		_make_noise((SNEAKY_SCRAPE_NOISE if is_sneaking else SCRAPE_NOISE) * (0.5 if Burglars.of(team[0]) == "muscle" else 1.0), item)


## Down the stairs, one bang after the other.
func _slide(index: int, delta: float) -> void:
	var item := job.items[index]
	var down := _slope(item)
	if down.length() <= STEEP * 0.6:
		_sliding.erase(index)
		_bang(item, CRASH_NOISE)
		return
	item.linear_velocity = Vector3(down.x, 0, down.z).normalized() * SLIDE_SPEED + Vector3.UP * item.linear_velocity.y
	_sliding[index] += delta
	if _sliding[index] > SLIDE_BANG_SECONDS:
		_sliding[index] = 0.0
		_bang(item, SLIDE_NOISE)


func _bang(item: Grabbable, amount: float) -> void:
	job.play_for_all("piano_crash" if item.kind == "piano" else "couch_bump", item.global_position, 3.0)
	_make_noise(amount, item)


func _make_noise(amount: float, item: Grabbable) -> void:
	job.extras.add_noise(amount, item.global_position)


## From the first carrier to the second, or from the only one to the thing.
func _line(item: Grabbable, team: Array) -> Vector3:
	var from: Vector3 = job.crew.find(team[0]).global_position
	var to: Vector3 = job.crew.find(team[1]).global_position if team.size() == MOST_HANDS else item.global_position
	var way := (to - from) * Vector3(1, 0, 1)
	if way.length() < 0.25:
		way = item.global_basis.x * Vector3(1, 0, 1)
	return way.normalized()


## The quarter turn that needs the least turning. Two people always take the short ends, or it would not fit through a door.
func _best_turn(item: Grabbable, line: Vector3, is_team: bool) -> int:
	var z := line.cross(Vector3.UP).normalized()
	var straight := Basis(line, Vector3.UP, z)
	var best := 0
	var best_fit := -INF
	for turn: int in ([0, 2] if is_team else [0, 1, 2, 3]):
		var fit := (straight * Basis(Vector3.UP, turn * PI / 2.0)).x.dot(item.global_basis.x)
		if fit > best_fit:
			best = turn
			best_fit = fit
	return best


## How high the floor is here, seen from about this height.
func _floor(at: Vector3, height: float) -> float:
	var query := PhysicsRayQueryParameters3D.create(Vector3(at.x, height + 0.75, at.z), Vector3(at.x, height - 1.2, at.z), 1)
	var skip: Array[RID] = [job.player.get_rid()]
	for item in job.items:
		skip.append(item.get_rid())
	query.exclude = skip
	var hit := job.get_world_3d().direct_space_state.intersect_ray(query)
	# On top of a table is not where a couch goes.
	return hit["position"].y if not hit.is_empty() and hit["position"].y < height + 0.45 else height


## Which way is down, and how steep.
func _slope(item: Grabbable) -> Vector3:
	var at := item.global_position
	var way := Vector3.ZERO
	for side: Vector3 in [Vector3.RIGHT, Vector3.BACK]:
		way -= side * (_floor(at + side * 0.3, at.y) - _floor(at - side * 0.3, at.y)) / 0.6
	return way
