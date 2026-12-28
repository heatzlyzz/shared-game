class_name Heartbeat
extends MeshInstance3D
## A heart that beats where grandpa is, visible through the walls. For whoever has the stethoscope.

const REACH := 9.0

var _material := ShaderMaterial.new()
var _beat := 0.0


func _init() -> void:
	mesh = QuadMesh.new()
	mesh.size = Vector2(0.75, 0.75)
	_material.shader = preload("res://gameplay/heartbeat.gdshader")
	material_override = _material
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	hide()


## Slow while he sleeps, quick once he is up.
func listen(from: Vector3, to: Vector3, is_awake: bool, delta: float) -> void:
	var near := 1.0 - from.distance_to(to) / REACH
	visible = near > 0.0
	global_position = to + Vector3.UP * 1.15
	_beat = fposmod(_beat + delta * (1.9 if is_awake else 0.8), 1.0)
	_material.set_shader_parameter("beat", _beat)
	_material.set_shader_parameter("strength", smoothstep(0.0, 0.35, near))
	_material.set_shader_parameter("color", UiLook.CORAL if is_awake else UiLook.PINK)
