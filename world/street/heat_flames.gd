class_name HeatFlames
extends Node3D
## Purple flames that are gone after a while, and a skull and bones that rises out of them. The mark of HEAT_CAUTION.

const FLAME := preload("res://world/materials/violet_flame.gdshader")
const SKULL := preload("res://world/street/models/heat_skull.glb")
const VIOLET := Color(0.55, 0.25, 1.0)

## 0 to 1.
var _strength := 0.0
var _flame := MeshInstance3D.new()
var _light := OmniLight3D.new()
var _tween: Tween


func _init(size := 0.8, far := 5.0) -> void:
	var sheet := QuadMesh.new()
	sheet.size = Vector2(size * 0.95, size)
	sheet.center_offset.y = size * 0.5
	sheet.material = ShaderMaterial.new()
	sheet.material.shader = FLAME
	_flame.mesh = sheet
	_flame.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_flame)
	_light.light_color = VIOLET
	_light.omni_range = far
	_light.position.y = size * 0.6
	add_child(_light)
	_show(0.0)


func burn(seconds: float) -> void:
	if _tween:
		_tween.kill()
	_tween = create_tween()
	_tween.tween_method(_show, _strength, 1.0, 0.25)
	_tween.tween_interval(seconds)
	_tween.tween_method(_show, 1.0, 0.0, 1.2)


func _show(strength: float) -> void:
	_strength = strength
	visible = strength > 0.01
	_light.light_energy = 3.0 * strength
	_flame.scale = Vector3(0.4 + 0.6 * strength, maxf(0.01, strength), 1.0)
	_flame.mesh.material.set_shader_parameter("strength", strength)


## The skull jumps up, looks around once, and fades like smoke.
static func rise(parent: Node3D, at: Vector3, size := 0.32) -> void:
	var skull: Node3D = SKULL.instantiate()
	Textures.dress(skull, true)
	parent.add_child(skull)
	skull.position = at
	skull.scale = Vector3.ONE * 0.01
	for mesh: MeshInstance3D in skull.find_children("*", "MeshInstance3D", true, false):
		mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		for i in mesh.mesh.get_surface_count():
			var paint := mesh.get_active_material(i).duplicate() as StandardMaterial3D
			paint.vertex_color_use_as_albedo = true
			paint.emission_enabled = true
			paint.emission = VIOLET
			paint.emission_energy_multiplier = 0.22
			mesh.set_surface_override_material(i, paint)
	# it looks at whoever sees it
	var camera := parent.get_viewport().get_camera_3d()
	var turn := 0.0
	if camera:
		var way := camera.global_position - parent.to_global(at)
		turn = atan2(way.x, way.z) - parent.global_rotation.y
	skull.rotation.y = turn - PI
	var tween := skull.create_tween()
	tween.tween_property(skull, "scale", Vector3.ONE * size, 0.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.parallel().tween_property(skull, "rotation:y", turn, 0.7).set_ease(Tween.EASE_OUT)
	tween.parallel().tween_property(skull, "position:y", at.y + size * 1.6, 0.9).set_ease(Tween.EASE_OUT)
	tween.tween_property(skull, "rotation:z", 0.22, 0.3)
	tween.tween_property(skull, "rotation:z", -0.22, 0.45)
	tween.tween_property(skull, "rotation:z", 0.0, 0.3)
	tween.tween_property(skull, "scale", Vector3.ONE * 0.01, 0.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
	tween.tween_callback(func():
		Effects.puff(parent, skull.position, 0.5)
		skull.queue_free())
