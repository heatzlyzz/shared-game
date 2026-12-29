class_name GuideArrow
extends Node3D
## A chunky red arrow that bounces above the place to go to. Only for the very first job.

const BOUNCE := 0.14

## Global positions. The tip hovers over the closest one, or the arrow hides when there are none.
var spots: Array[Vector3] = []
## Seen through walls.
var is_on_top := false

var _time := 0.0
var _shown := 0.0
var _model := Node3D.new()


func _ready() -> void:
	top_level = true
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	add_child(_model)
	_add_layer(1.18, UiLook.INK, 1)
	_add_layer(1.0, UiLook.CORAL, 2)
	hide()


## Points at the closest of these from where somebody stands.
func lead(from: Vector3, to: Array[Vector3]) -> void:
	spots = to
	if to.is_empty():
		return
	var best := to[0]
	for spot in to:
		if spot.distance_squared_to(from) < best.distance_squared_to(from):
			best = spot
	global_position = best


func _process(delta: float) -> void:
	_time += delta
	_shown = move_toward(_shown, 0.0 if spots.is_empty() else 1.0, delta * 4.0)
	visible = _shown > 0.0
	_model.position.y = 0.12 + BOUNCE * absf(sin(_time * 3.4))
	_model.rotation.y = _time * 1.5
	_model.scale = Vector3.ONE * maxf(0.01, smoothstep(0.0, 1.0, _shown))


## A flat arrow with its tip at zero. The dark one is a bit bigger and drawn first, as an outline.
func _add_layer(size: float, color: Color, order: int) -> void:
	var look := StandardMaterial3D.new()
	look.albedo_color = color
	look.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	look.no_depth_test = is_on_top
	look.render_priority = order
	if order == 1:
		look.cull_mode = BaseMaterial3D.CULL_FRONT
	look.disable_fog = true
	if is_on_top:
		look.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	var head := PrismMesh.new()
	head.size = Vector3(0.34, 0.24, 0.12) + Vector3.ONE * (size - 1.0) * 0.3
	var shaft := BoxMesh.new()
	shaft.size = Vector3(0.14, 0.2, 0.12) + Vector3.ONE * (size - 1.0) * 0.3
	for part: Array in [[head, 0.12, PI], [shaft, 0.32, 0.0]]:
		var piece := MeshInstance3D.new()
		piece.mesh = part[0]
		piece.material_override = look
		piece.position.y = part[1]
		piece.rotation.z = part[2]
		piece.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_model.add_child(piece)
