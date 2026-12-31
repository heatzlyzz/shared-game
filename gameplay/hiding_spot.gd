class_name HidingSpot
extends Usable
## A wardrobe, bed or desk to disappear in. Its state is the id of whoever is inside, 0 when free.
## The owner of the house also locks burglars up in it. Then only a friend gets them out, see BatFight.

## Model name -> eye height inside, what to call it, and what it looks like from in there.
const PLACES := {
	"wardrobe": [1.3, "in the wardrobe", preload("res://world/furniture/models/hide_wardrobe.glb")],
	"bed": [0.24, "under the bed", preload("res://world/furniture/models/hide_bed.glb")],
	"desk": [0.42, "under the desk", preload("res://world/furniture/models/hide_desk.glb")],
	"herring_barrel": [0.62, "in the herring barrel", preload("res://world/furniture/models/hide_herring.tscn")],
	"torpedo_tube": [0.55, "in the torpedo tube", preload("res://world/furniture/models/hide_torpedo.tscn")],
}

## Closer than this, a wall fills the whole view.
const NEAREST_WALL := 1.3
const PICK_SECONDS := 1.4

var words := ""
var eyes := 1.0
## The inside, as only the one who hides here sees it.
var inside: PackedScene
## Where the player lies or stands, looking at -Z, and where they come out again.
var view := Transform3D.IDENTITY
var way_out := Vector3.ZERO

## Whoever is inside did not go in by themself.
var is_locked := false:
	set(value):
		is_locked = value
		_show_lock()
## Host only: who picked the lock.
var freed_by := 0

var _padlock: Node3D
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
	if is_locked:
		return _job.fight.locked_words() if state == Net.my_id() else "Hold [E] to pick the lock"
	if state == Net.my_id():
		return "[E] come out"
	if state != 0 or player.is_hidden:
		return ""
	return "[E] hide %s" % words if player.held_item == null else "Your hands are full. Put it down to hide."


func can_use(player: Player) -> bool:
	return is_locked or player.is_hidden or player.held_item == null


func hold_seconds(player: Player) -> float:
	return PICK_SECONDS if is_locked and state != Net.my_id() and not player.is_hidden else 0.0


func sound() -> String:
	return "locked" if is_locked else super()


func used_by(_player: Player) -> void:
	if is_locked and state == Net.my_id():
		_job.fight.rattle(index)


func wanted_state(player_id: int) -> int:
	if is_locked:
		if state == player_id:
			return -1
		freed_by = player_id
		return 0
	return player_id if state == 0 else (0 if state == player_id else -1)


func noise(is_sneaking: bool) -> float:
	if is_locked:
		return 1.5
	return 1.0 if is_sneaking else 4.0


func set_state(value: int) -> void:
	var before := state
	super(value)
	var job := get_tree().get_first_node_in_group("job") as Job
	if job == null:
		return
	if value == Net.my_id():
		if not is_locked and job.extras.homeowner.state != Homeowner.State.ASLEEP:
			Settings.win_trophy("hide")
		job.player.hide_in(view, eyes)
	elif before == Net.my_id():
		job.player.come_out(_free_way_out(job))
	if value == 0 and is_locked:
		is_locked = false
		job.fight.was_freed(before, freed_by)
		freed_by = 0


## Not into the friend who just opened it: a step to the side then.
func _free_way_out(job: Job) -> Vector3:
	var friends := job.crew.everyone().filter(func(one: Node3D) -> bool: return one != job.player)
	var out := -view.basis.z
	var side := view.basis.x
	var query := PhysicsShapeQueryParameters3D.new()
	var shape := CapsuleShape3D.new()
	shape.radius = 0.3
	shape.height = 1.5
	query.shape = shape
	query.exclude = [job.player.get_rid()]
	for way: Vector3 in [Vector3.ZERO, side * 0.85, -side * 0.85, out * 0.9, side * 0.7 + out * 0.6, -side * 0.7 + out * 0.6]:
		var at := way_out + way
		if friends.any(func(one: Node3D) -> bool: return one.global_position.distance_to(at) < 0.75):
			continue
		query.transform = Transform3D(Basis.IDENTITY, at + Vector3.UP * 0.82)
		var line := PhysicsRayQueryParameters3D.create(way_out + Vector3.UP * 0.9, at + Vector3.UP * 0.9)
		line.exclude = query.exclude
		var space := get_world_3d().direct_space_state
		if way == Vector3.ZERO or (space.intersect_shape(query, 1).is_empty() and space.intersect_ray(line).is_empty()):
			return at
	return way_out


## A fat brass padlock on the front. Whoever is inside does not see it.
func _show_lock() -> void:
	if _padlock:
		_padlock.queue_free()
		_padlock = null
	if not is_locked or state == Net.my_id():
		return
	_padlock = Node3D.new()
	add_child(_padlock)
	_padlock.global_transform = view * Transform3D(Basis(Vector3.UP, PI), Vector3(0, maxf(0.3, eyes * 0.75), -0.05))
	var body := BoxMesh.new()
	body.size = Vector3(0.17, 0.14, 0.06)
	var bow := TorusMesh.new()
	bow.inner_radius = 0.045
	bow.outer_radius = 0.068
	var hole := CylinderMesh.new()
	hole.top_radius = 0.016
	hole.bottom_radius = 0.016
	hole.height = 0.012
	var slot := BoxMesh.new()
	slot.size = Vector3(0.012, 0.05, 0.012)
	for piece: Array in [[bow, Vector3(0, 0.075, 0), Color("aab2bf")], [body, Vector3.ZERO, Bat.BRASS], [hole, Vector3(0, 0.012, 0.028), Color("2b2433")], [slot, Vector3(0, -0.018, 0.028), Color("2b2433")]]:
		var part := MeshInstance3D.new()
		part.mesh = piece[0]
		part.position = piece[1]
		if piece[0] == bow or piece[0] == hole:
			part.rotation.x = PI / 2.0
		var paint := StandardMaterial3D.new()
		paint.albedo_color = piece[2]
		paint.roughness = 0.4
		paint.metallic = 0.3 if piece[0] != hole and piece[0] != slot else 0.0
		part.material_override = paint
		_padlock.add_child(part)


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
