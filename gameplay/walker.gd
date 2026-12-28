class_name Walker
extends Node3D
## Moves a character along the floor around furniture.

const FLOOR_LIMIT := 0.3

var speed := 1.0
var is_moving := false
var walked := 0.0
## True on the computers of guests, where the host decides everything.
var is_puppet := false

var _path := PackedVector3Array()
var _target_position := Vector3.ZERO
var _target_yaw := 0.0


func walk_to(target: Vector3) -> void:
	var map := get_world_3d().navigation_map
	_path = NavigationServer3D.map_get_path(map, global_position, target, true)
	if not _path.is_empty():
		_path.remove_at(0)
	is_moving = not _path.is_empty()


func stop() -> void:
	_path.clear()
	is_moving = false


func turn_toward(at: Vector3, delta: float, turn_speed := 5.0) -> void:
	var direction := at - global_position
	direction.y = 0.0
	if direction.length() > 0.05:
		rotation.y = rotate_toward(rotation.y, atan2(direction.x, direction.z), turn_speed * delta)


## Any reachable point on the floor.
func random_floor_point() -> Vector3:
	var map := get_world_3d().navigation_map
	for attempt in 20:
		var point := NavigationServer3D.map_get_random_point(map, 1, true)
		if point.y < FLOOR_LIMIT and _can_reach(point):
			return point
	return global_position


func _can_reach(point: Vector3) -> bool:
	var path := NavigationServer3D.map_get_path(get_world_3d().navigation_map, global_position, point, true)
	return not path.is_empty() and path[-1].distance_to(point) < 0.3


func _follow_path(delta: float) -> void:
	if _path.is_empty():
		is_moving = false
		return
	var target := _path[0]
	target.y = 0.0
	turn_toward(target, delta)
	var before := global_position
	global_position = global_position.move_toward(target, speed * delta)
	walked += before.distance_to(global_position)
	if global_position.distance_to(target) < 0.05:
		_path.remove_at(0)


## Loads a model made by art/blender and moves its named parts under a parent.
func _take_parts(model: PackedScene, names: Array, parent: Node3D) -> Array[Node3D]:
	var source := model.instantiate()
	var parts: Array[Node3D] = []
	for part_name in names:
		var part := source.find_child(part_name, true, false) as Node3D
		part.owner = null
		part.get_parent().remove_child(part)
		parent.add_child(part)
		parts.append(part)
	source.free()
	return parts


func _speech_label(height: float) -> Label3D:
	var label := Label3D.new()
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.position.y = height
	label.font_size = 48
	label.outline_size = 14
	label.pixel_size = 0.004
	add_child(label)
	return label


## Moves smoothly to where the host says this character is.
func _follow_host(delta: float) -> void:
	var before := global_position
	var weight := minf(1.0, delta * 12.0)
	if global_position.distance_to(_target_position) > 3.0:
		weight = 1.0
	global_position = global_position.lerp(_target_position, weight)
	rotation.y = lerp_angle(rotation.y, _target_yaw, weight)
	if weight < 1.0:
		walked += before.distance_to(global_position)


## Paints the parts that use a named material.
static func _paint(parts: Array[Node3D], material_name: String, color: Color, keep_shades := false) -> void:
	for part in parts:
		for mesh: MeshInstance3D in part.find_children("*", "MeshInstance3D", true, false) + ([part] if part is MeshInstance3D else []):
			for i in mesh.mesh.get_surface_count():
				var material := mesh.mesh.surface_get_material(i) as StandardMaterial3D
				if material and material.resource_name.contains(material_name):
					var paint: StandardMaterial3D = material.duplicate()
					paint.albedo_color = material.albedo_color * color if keep_shades else color
					mesh.set_surface_override_material(i, paint)
