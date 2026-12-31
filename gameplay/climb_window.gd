class_name ClimbWindow
extends Usable
## A window to push up and climb through, from either side. Slowly is quiet, quickly is loud.
## Upstairs it takes a ladder against the wall. Anybody can climb it, but only its owner can put it there.

const QUIET_SECONDS := 1.5
const FAST_SECONDS := 0.45
const LADDER_SECONDS := 1.1
const CLIMB_SECONDS := 0.95
const HIGH_CLIMB_SECONDS := 2.6
const SILL := 1.0
## Out of a window upstairs without a ladder: holding E this long, and then a push away from the wall.
const JUMP_SECONDS := 0.6
const JUMP_CLIMB := 0.7
const JUMP := 1.7
## Parts of the state.
const OPEN := 1
const LADDER := 2

## The window model, the invisible wall in the hole, and the way into the room.
var window: Node3D
var pane: CollisionShape3D
var inward := Vector3.FORWARD
var inside := Vector3.ZERO
var outside := Vector3.ZERO
## Height of the floor in the room.
var floor_y := 0.0
## Host only: the peer id of whoever put the ladder here.
var ladder_owner := 0

## Painted shut: it only opens from the inside.
var is_stuck := false

var _foot := Vector3.ZERO
var _ladder: LadderProp
var _tween: Tween
var _is_placing := false


func is_upstairs() -> bool:
	return floor_y > 1.0


func is_open() -> bool:
	return state & OPEN


func has_ladder() -> bool:
	return state & LADDER


## Looks for a free place to land on both sides. Call once physics is running. "leads_out" tells whether
## somebody can walk from a place to a door, so nobody ends up locked in behind a bed. Returns false if there is no way in.
func find_landings(exclude: Array[RID], leads_out: Callable) -> bool:
	floor_y = HousePlan.UPSTAIRS * HousePlan.story_at(global_position.y)
	var sill := Vector3(global_position.x, floor_y + 0.03, global_position.z)
	outside = sill - inward * 0.75
	inside = sill + inward * 0.6
	var is_found := false
	for step in 24:
		for aside: float in [0.0, 0.5, -0.5]:
			var at := sill + inward * (0.55 + step * 0.1) + inward.cross(Vector3.UP) * aside
			if not is_found and _is_free(at, exclude) and leads_out.call(at):
				inside = at
				is_found = true
		if is_found:
			break
	if not is_found:
		return false
	if not is_upstairs():
		return true
	if HouseOutside.is_above_porch(get_tree().get_first_node_in_group("job").house_id, global_position):
		return false
	for step: float in [1.55, 1.4, 1.7, 1.25]:
		_foot = Vector3(sill.x, 0.02, sill.z) - inward * step
		outside = _foot - inward * 0.45 + Vector3.UP * 0.01
		# The roof of a lower part of the house can be in the way.
		var ray := PhysicsRayQueryParameters3D.create(_foot + Vector3.UP * 4.0, _foot + Vector3.UP * 0.3)
		ray.exclude = exclude
		if _is_free(outside, exclude) and get_world_3d().direct_space_state.intersect_ray(ray).is_empty():
			return true
	return false


func prompt(player: Player) -> String:
	if is_stuck and not is_open() and not _is_inside(player):
		return "Painted shut. There must be another way in..."
	if not is_upstairs():
		if is_open():
			return "[E] climb %s" % ("out" if _is_inside(player) else "in")
		return "[E] hold to slide it up quietly" if player.is_sneaking else "[E] hold to shove it open (loud!)"
	if _is_inside(player):
		if not is_open():
			return "[E] hold to slide it up quietly" if player.is_sneaking else "[E] hold to shove it open (loud!)"
		if has_ladder():
			return "[E] climb down the ladder"
		return "[E] hold to jump out. You do not mind" if Burglars.mine() == "heat" else "[E] hold to jump out. This WILL hurt"
	if not has_ladder():
		return "[E] hold to put your ladder here" if Gear.has("ladder") else "That window is upstairs. The burglar shop sells ladders."
	if is_open():
		return "[E] climb up the ladder"
	return "[E] hold to climb up and open it quietly" if player.is_sneaking else "[E] hold to climb up and shove it open (loud!)"


func can_use(player: Player) -> bool:
	if is_stuck and not is_open() and not _is_inside(player):
		return false
	if not is_upstairs() or has_ladder():
		return true
	return _is_inside(player) or Gear.has("ladder")


func hold_seconds(player: Player) -> float:
	if is_upstairs() and not has_ladder() and not _is_inside(player):
		return LADDER_SECONDS
	if is_open():
		return JUMP_SECONDS if is_upstairs() and not has_ladder() else 0.0
	return (QUIET_SECONDS if player.is_sneaking else FAST_SECONDS) * (0.5 if Skills.has("windows") else 1.0)


func wanted_state(player_id: int) -> int:
	var somebody: Node3D = get_tree().get_first_node_in_group("job").crew.find(player_id)
	_is_placing = is_upstairs() and not has_ladder() and somebody != null and not _is_inside(somebody)
	if _is_placing:
		return state | LADDER if Gear.knows(player_id, "ladder") else -1
	return -1 if is_open() else state | OPEN


func sound() -> String:
	return "put_down" if _is_placing else "window"


func noise(is_sneaking: bool) -> float:
	if _is_placing:
		return 1.0 if is_sneaking else 5.0
	return (1.0 if is_sneaking else 24.0) if not is_open() else (1.0 if is_sneaking else 6.0)


func used_by(player: Player) -> void:
	var is_leaving := _is_inside(player)
	if is_upstairs():
		if has_ladder() and (is_open() or not is_leaving):
			_climb_ladder(player, is_leaving)
		elif is_open() and is_leaving:
			_jump_out(player)
		return
	if not is_open():
		return
	Settings.win_trophy("window")
	var target := outside if is_leaving else inside
	var sill := Vector3(global_position.x, SILL - 0.08, global_position.z)
	player.climb(PackedVector3Array([player.global_position, sill + (player.global_position - sill).slide(Vector3.UP).limit_length(0.45), sill, sill + (target - sill).slide(Vector3.UP).limit_length(0.45), target]), CLIMB_SECONDS * _haste())


## The acrobat is quicker, and so is somebody with the climbing skill.
func _haste() -> float:
	return (0.5 if Skills.has("climber") else 1.0) * {"acrobat": Burglars.CLIMB, "dot": Burglars.SHORT_LEGS}.get(Burglars.mine(), 1.0)


func _climb_ladder(player: Player, is_leaving: bool) -> void:
	Settings.win_trophy("window")
	var sill := Vector3(global_position.x, floor_y + SILL - 0.08, global_position.z)
	# In front of the rungs all the way up, then over the sill.
	var points := PackedVector3Array([outside, _foot - inward * 0.32 + Vector3.UP * 0.15, sill - inward * 0.62 + Vector3.DOWN * 0.75, sill, sill + (inside - sill).slide(Vector3.UP).limit_length(0.45), inside])
	if is_leaving:
		points.reverse()
	points[0] = player.global_position
	player.climb(points, HIGH_CLIMB_SECONDS * _haste())


## Over the sill, and down into the garden. See Player.landed.
func _jump_out(player: Player) -> void:
	var sill := Vector3(global_position.x, floor_y + SILL - 0.08, global_position.z)
	player.climb(PackedVector3Array([player.global_position, sill + inward * 0.35, sill, sill - inward * 0.6]), JUMP_CLIMB * _haste(), -inward * JUMP)


func set_state(value: int) -> void:
	var was_open := is_open()
	super(value)
	if has_ladder() and _ladder == null:
		_ladder = LadderProp.new()
		add_child(_ladder)
		_ladder.lean(_foot, Vector3(global_position.x, floor_y + SILL + 0.05, global_position.z) - inward * 0.34)
		# It slides out until it reaches the sill.
		_ladder.scale_object_local(Vector3(1.0, _foot.distance_to(Vector3(global_position.x, floor_y + SILL + 0.15, global_position.z) - inward * 0.34) / LadderProp.HEIGHT, 1.0))
	elif not has_ladder() and _ladder:
		_ladder.queue_free()
		_ladder = null
	if is_open() == was_open:
		return
	pane.disabled = is_open()
	if _tween:
		_tween.kill()
	_tween = create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_tween.tween_property(window, "openness", float(is_open()), 0.45)


func _is_inside(somebody: Node3D) -> bool:
	return (somebody.global_position - global_position).dot(inward) > 0.0


## Furniture can keep somebody away from the window itself, so where they land counts too.
func distance_to(somebody: Node3D) -> float:
	var nearest := super(somebody)
	for spot in [inside, outside]:
		nearest = minf(nearest, somebody.global_position.distance_to(spot) + 0.3)
	return nearest


func _is_free(at: Vector3, exclude: Array[RID]) -> bool:
	var shape := CapsuleShape3D.new()
	shape.radius = 0.3
	shape.height = 1.5
	var query := PhysicsShapeQueryParameters3D.new()
	query.shape = shape
	query.exclude = exclude
	query.transform = Transform3D(Basis.IDENTITY, at + Vector3.UP * 0.82)
	return get_world_3d().direct_space_state.intersect_shape(query, 1).is_empty()
