@tool
extends "res://world/lib/joke.gd"
## A round window onto the harbor at night. "Sea" is the picture in it; it tilts when the boat does.

const SEA := preload("res://world/furniture/parts/porthole.gdshader")

var sea: MeshInstance3D


func _build() -> void:
	var out := Transform3D(Basis(Vector3.RIGHT, PI / 2), Vector3.ZERO)
	kit.lathe_at("metal", PackedVector2Array([Vector2(0.24, 0.02), Vector2(0.25, 0.055), Vector2(0.285, 0.065), Vector2(0.33, 0.05), Vector2(0.345, 0.0)]), out, BRASS, 40)
	for i in 8:
		var a := TAU * (i + 0.5) / 8.0
		kit.ball("metal", 0.018, Vector3(cos(a) * 0.303, sin(a) * 0.303, 0.06), BRASS.lightened(0.1), Vector3(1, 1, 0.6), 10)
	kit.box("metal", Vector3(0.05, 0.13, 0.04), Vector3(-0.335, 0, 0.04), BRASS, 0.012)
	kit.rod("metal", Vector3(0.33, 0, 0.05), Vector3(0.33, 0, 0.12), 0.012, BRASS, 8)
	kit.box("metal", Vector3(0.03, 0.12, 0.02), Vector3(0.33, 0, 0.12), BRASS, 0.008, Vector3(0, 0, 20))
	sea = MeshInstance3D.new()
	sea.name = "Sea"
	sea.mesh = QuadMesh.new()
	sea.mesh.size = Vector2(0.52, 0.52)
	sea.material_override = ShaderMaterial.new()
	sea.material_override.shader = SEA
	sea.set_instance_shader_parameter("dice", fposmod(global_position.x * 0.37 + global_position.z * 0.61, 1.0) if is_inside_tree() else 0.3)
	sea.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	sea.position.z = 0.024
	add_child(sea, false, Node.INTERNAL_MODE_BACK)
	_built.append(sea)
