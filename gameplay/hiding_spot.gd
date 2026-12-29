class_name HidingSpot
extends Usable
## A wardrobe, bed or desk to disappear in. Its state is the id of whoever is inside, 0 when free.

## Model name -> eye height inside, what to call it, and what it looks like from in there.
const PLACES := {
	"wardrobe": [1.3, "in the wardrobe", preload("res://world/furniture/models/hide_wardrobe.glb")],
	"bed": [0.24, "under the bed", preload("res://world/furniture/models/hide_bed.glb")],
	"desk": [0.42, "under the desk", preload("res://world/furniture/models/hide_desk.glb")],
	"herring_barrel": [0.62, "in the herring barrel", preload("res://world/furniture/models/hide_herring.tscn")],
}

## Closer than this, a wall fills the whole view.
const NEAREST_WALL := 1.3

var words := ""
var eyes := 1.0
## The inside, as only the one who hides here sees it.
var inside: PackedScene
## Where the player lies or stands, looking at -Z, and where they come out again.
var view := Transform3D.IDENTITY
var way_out := Vector3.ZERO

var _around: Node3D
var _job: Job


## Picks the side of the furniture with room in front of it. Returns false if there is none.
func settle(furniture: Node3D, exclude: Array[RID]) -> bool:
	var collision: CollisionShape3D = furniture.find_children("*", "CollisionShape3D", true, false)[0]
	var half: Vector3 = (collision.shape as BoxShape3D).size / 2.0 if collision.shape is BoxShape3D else Vector3(0.8, 0.5, 0.5)
	var shape := CapsuleShape3D.new()
	shape.radius = 0.3
	shape.height = 1.5
	var query := PhysicsShapeQueryParameters3D.new()
	query.shape = shape
	query.exclude = exclude
	var space := get_world_3d().direct_space_state
	var best := 0.0
	var floor_y := HousePlan.UPSTAIRS * HousePlan.story_at(furniture.global_position.y)
	for side: Vector3 in [Vector3.BACK, Vector3.RIGHT, Vector3.LEFT, Vector3.FORWARD]:
		if words.contains("wardrobe") and side != Vector3.BACK:
			continue
		var out := (furniture.global_basis * side).normalized()
		var edge := collision.global_position + out * (absf(side.x) * half.x + absf(side.z) * half.z)
		edge.y = floor_y + 0.03
		var from := edge + out * 0.05 + Vector3.UP * eyes
		var ray := PhysicsRayQueryParameters3D.create(from, from + out * 6.0)
		ray.exclude = exclude
		var hit := space.intersect_ray(ray)
		var sight: float = 6.0 if hit.is_empty() else from.distance_to(hit["position"])
		# Nobody wants to stare at a wall, and under a bed one looks out from the long side.
		if sight < NEAREST_WALL:
			sight *= 0.2
		elif words.contains("bed") and side.x == 0.0:
			sight *= 0.4
		if sight <= best:
			continue
		for step in 5:
			var at := edge + out * (0.4 + 0.12 * step)
			query.transform = Transform3D(Basis.IDENTITY, at + Vector3.UP * 0.82)
			if space.intersect_shape(query, 1).is_empty():
				best = sight
				way_out = at
				view = Transform3D(Basis.looking_at(out), edge + out * 0.04)
				global_position = edge
				break
	if best > 0.0:
		_build_inside()
	return best > 0.0


## The inside appears and disappears while it is dark, see Player.slip.
func _process(_delta: float) -> void:
	if _job == null:
		_job = get_tree().get_first_node_in_group("job") as Job
		return
	var is_mine := state == Net.my_id() and _job.phase == Job.Phase.WORK
	if _around.visible != is_mine and (_job.player.slip >= 0.5 or _job.phase != Job.Phase.WORK):
		_around.visible = is_mine


func prompt(player: Player) -> String:
	if state == Net.my_id():
		return "[E] come out"
	if state != 0 or player.is_hidden:
		return ""
	return "[E] hide %s" % words if player.held_item == null else "Your hands are full. Put it down to hide."


func can_use(player: Player) -> bool:
	return player.is_hidden or player.held_item == null


func wanted_state(player_id: int) -> int:
	return player_id if state == 0 else (0 if state == player_id else -1)


func noise(is_sneaking: bool) -> float:
	return 1.0 if is_sneaking else 4.0


func set_state(value: int) -> void:
	var before := state
	super(value)
	var job := get_tree().get_first_node_in_group("job") as Job
	if job == null:
		return
	if value == Net.my_id():
		if job.extras.homeowner.state != Homeowner.State.ASLEEP:
			Settings.win_trophy("hide")
		job.player.hide_in(view, eyes)
	elif before == Net.my_id():
		job.player.come_out(way_out)


## Made at the start of the night, so that nothing stutters when somebody hides.
func _build_inside() -> void:
	_around = inside.instantiate()
	Textures.dress(_around)
	for part: MeshInstance3D in _around.find_children("*", "MeshInstance3D", true, false):
		part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_around.hide()
	add_child(_around)
	# The model looks the other way.
	_around.global_transform = view * Transform3D(Basis(Vector3.UP, PI), Vector3.ZERO)
