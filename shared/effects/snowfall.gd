class_name Snowfall
extends MultiMeshInstance3D
## Snow that falls inside a box, by itself on the graphics card. `dry` is a part (seen from above) where it stays out.

const SHADER := preload("res://shared/effects/snowfall.gdshader")


func _init(box: AABB, count: int, dry := Rect2(), roof := 0.0) -> void:
	var random := RandomNumberGenerator.new()
	random.seed = count
	multimesh = MultiMesh.new()
	multimesh.transform_format = MultiMesh.TRANSFORM_3D
	multimesh.use_custom_data = true
	multimesh.mesh = QuadMesh.new()
	multimesh.mesh.size = Vector2.ONE * 0.075
	multimesh.instance_count = count
	for i in count:
		multimesh.set_instance_transform(i, Transform3D(Basis.IDENTITY, box.position + Vector3(random.randf(), 0, random.randf()) * box.size))
		multimesh.set_instance_custom_data(i, Color(random.randf(), random.randf(), random.randf(), random.randf()))
	material_override = ShaderMaterial.new()
	material_override.shader = SHADER
	material_override.set_shader_parameter("height", box.size.y)
	material_override.set_shader_parameter("dry", Vector4(dry.position.x, dry.position.y, dry.end.x, dry.end.y))
	material_override.set_shader_parameter("roof", roof)
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	custom_aabb = box.grow(2.0)
