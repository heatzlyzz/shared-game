extends MeshInstance3D
## A ghost of the held item standing exactly where it will land, with a ring under it.
## Green means there is room. Amber means it will bump into something.

const FREE := Color(0.5, 1.0, 0.72)
const TIGHT := Color(1.0, 0.68, 0.25)

var _ghost := MeshInstance3D.new()
var _ring := ShaderMaterial.new()
var _body := ShaderMaterial.new()
var _item: Grabbable
var _age := 0.0
var _color := FREE


func _ready() -> void:
	top_level = true
	mesh = PlaneMesh.new()
	_ring.shader = preload("res://shared/effects/marker.gdshader")
	material_override = _ring
	_body.shader = preload("res://shared/effects/ghost.gdshader")
	_ghost.material_override = _body
	_ghost.cast_shadow = SHADOW_CASTING_SETTING_OFF
	add_child(_ghost)


func hide_ghost() -> void:
	hide()
	_age = 0.0


func show_at(item: Grabbable, at: Vector3, yaw: float, delta: float) -> void:
	if item != _item:
		_item = item
		_ghost.mesh = item.get_node("Model").mesh
		var size: Vector3 = ItemKinds.ALL[item.kind]["size"]
		mesh.size = Vector2.ONE * (Vector2(size.x, size.z).length() + 0.09)
	show()
	_age += delta
	global_transform = Transform3D(Basis(Vector3.UP, yaw), at + Vector3.UP * 0.01)
	_color = _color.lerp(FREE if _has_room(item, at, yaw) else TIGHT, minf(1.0, delta * 14.0))
	for material: ShaderMaterial in [_ring, _body]:
		material.set_shader_parameter("tint", _color)
		material.set_shader_parameter("strength", smoothstep(0.0, 0.15, _age))


func _has_room(item: Grabbable, at: Vector3, yaw: float) -> bool:
	var size: Vector3 = ItemKinds.ALL[item.kind]["size"]
	var query := PhysicsShapeQueryParameters3D.new()
	query.shape = BoxShape3D.new()
	query.shape.size = size - Vector3(0.02, 0.05, 0.02)
	query.transform = Transform3D(Basis(Vector3.UP, yaw), at + Vector3.UP * (size.y / 2.0 + 0.02))
	query.exclude = [item.get_rid()]
	return get_world_3d().direct_space_state.intersect_shape(query, 1).is_empty()
