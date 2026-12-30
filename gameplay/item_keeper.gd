class_name ItemKeeper
extends Node
## Looks after the stolen things, so that none of them can get lost. HouseTools makes one.

const CHECK_SECONDS := 0.5
## Stuck for this many checks in a row, and it goes back to the truck.
const PATIENCE := 4
## Resting against a wall is fine. This much of it has to be inside.
const DEPTH := 0.055
## This close to where it belongs, nobody wants it taken away again.
const HOME_DISTANCE := 0.35
const LOWEST := -0.4
const GARDEN := Rect2(-9.0, -15.0, 24.6, 33.0)

var job: Job

var _timer := 0.0
## Item -> how many checks it has been stuck.
var _stuck := {}


func _ready() -> void:
	if not Net.is_host():
		# Their copies follow the host, so what a friend carries must not push somebody into a wall.
		for item in job.items:
			if not item.is_big:
				job.player.add_collision_exception_with(item)
		job.player.released.connect(func(item: Grabbable): job.player.add_collision_exception_with(item))


func _physics_process(delta: float) -> void:
	if not Net.is_host() or job.phase != Job.Phase.WORK:
		return
	_timer -= delta
	if _timer > 0.0:
		return
	_timer = CHECK_SECONDS
	for i in job.items.size():
		var item := job.items[i]
		if item == job.player.held_item or is_zero_approx(item.gravity_scale) or not is_lost(item):
			_stuck.erase(item)
			continue
		_stuck[item] = _stuck.get(item, 0) + 1
		if _stuck[item] >= PATIENCE or item.global_position.y < LOWEST:
			_stuck.erase(item)
			var spot := job.truck_spot(i)
			item.set_down(spot.origin, spot.basis.get_euler().y)
			job.extras.say_to_all("The %s got stuck. It is back in the truck." % item.item_name)


## Under the floor, out of the garden, or wedged into a wall or a cupboard?
func is_lost(item: Grabbable) -> bool:
	var at := item.global_position
	if at.y < LOWEST or not GARDEN.has_point(Vector2(at.x, at.z)):
		return true
	if at.distance_to(item.home) < HOME_DISTANCE:
		return false
	var shape: CollisionShape3D = item.get_node("Shape")
	var core := BoxShape3D.new()
	core.size = ((shape.shape as BoxShape3D).size - Vector3.ONE * DEPTH * 2.0).max(Vector3.ONE * 0.02)
	var query := PhysicsShapeQueryParameters3D.new()
	query.shape = core
	query.transform = shape.global_transform
	query.collision_mask = 1
	for hit in item.get_world_3d().direct_space_state.intersect_shape(query, 8):
		if hit["collider"] is StaticBody3D:
			return true
	return false
