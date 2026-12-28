class_name ClimbWindow
extends Usable
## A window to push up and climb through, from either side. Slowly is quiet, quickly is loud.

const QUIET_SECONDS := 1.5
const FAST_SECONDS := 0.45
const CLIMB_SECONDS := 0.95
const SILL := 1.0

## The window model, the invisible wall in the hole, and the way into the room.
var window: Node3D
var pane: CollisionShape3D
var inward := Vector3.FORWARD
var inside := Vector3.ZERO
var outside := Vector3.ZERO

var _tween: Tween


## Looks for a free place to land on both sides. Call once physics is running.
func find_landings(exclude: Array[RID]) -> void:
	var sill := Vector3(global_position.x, 0.03, global_position.z)
	outside = sill - inward * 0.75
	inside = sill + inward * 0.6
	var shape := CapsuleShape3D.new()
	shape.radius = 0.3
	shape.height = 1.5
	var query := PhysicsShapeQueryParameters3D.new()
	query.shape = shape
	query.exclude = exclude
	for step in 24:
		for aside: float in [0.0, 0.5, -0.5]:
			var at := sill + inward * (0.55 + step * 0.1) + inward.cross(Vector3.UP) * aside
			query.transform = Transform3D(Basis.IDENTITY, at + Vector3.UP * 0.82)
			if get_world_3d().direct_space_state.intersect_shape(query, 1).is_empty():
				inside = at
				return


func prompt(player: Player) -> String:
	if state == 1:
		return "[E] climb %s" % ("out" if _is_inside(player) else "in")
	return "[E] hold to slide it up quietly" if player.is_sneaking else "[E] hold to shove it open (loud!)"


func hold_seconds(player: Player) -> float:
	if state == 1:
		return 0.0
	return (QUIET_SECONDS if player.is_sneaking else FAST_SECONDS) * (0.5 if Skills.has("windows") else 1.0)


func wanted_state(_player_id: int) -> int:
	return 1 if state == 0 else -1


func sound() -> String:
	return "window"


func noise(is_sneaking: bool) -> float:
	return (1.0 if is_sneaking else 24.0) if state == 0 else (1.0 if is_sneaking else 6.0)


func used_by(player: Player) -> void:
	if state == 0:
		return
	Settings.win_trophy("window")
	var target := outside if _is_inside(player) else inside
	var sill := Vector3(global_position.x, SILL - 0.08, global_position.z)
	player.climb(PackedVector3Array([player.global_position, sill + (player.global_position - sill).slide(Vector3.UP).limit_length(0.45), sill, sill + (target - sill).slide(Vector3.UP).limit_length(0.45), target]), CLIMB_SECONDS * (0.5 if Skills.has("climber") else 1.0) * (Burglars.CLIMB if Burglars.mine() == "acrobat" else 1.0))


func set_state(value: int) -> void:
	super(value)
	pane.disabled = value == 1
	if _tween:
		_tween.kill()
	_tween = create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_tween.tween_property(window, "openness", float(value), 0.45)


func _is_inside(player: Player) -> bool:
	return (player.global_position - global_position).dot(inward) > 0.0


## Furniture can keep somebody away from the window itself, so where they land counts too.
func distance_to(player: Player) -> float:
	var nearest := super(player)
	for spot in [inside, outside]:
		nearest = minf(nearest, player.global_position.distance_to(spot) + 0.3)
	return nearest
