@tool
extends "res://world/lib/piece.gd"
## Hanging lamp. The origin is on the ceiling.

@export var drop := 0.95


func _build() -> void:
	kit.cylinder("metal", 0.05, 0.05, 0.025, Vector3(0, -0.025, 0), BRASS)
	kit.rod("paint", Vector3(0, -drop, 0), Vector3.ZERO, 0.004, IRON, 6)
	kit.lathe("gloss", PackedVector2Array([Vector2(0.21, -0.17), Vector2(0.19, -0.1), Vector2(0.11, -0.03), Vector2(0.035, 0.0), Vector2(0.03, 0.05), Vector2(0, 0.055)]),
			Vector3(0, -drop, 0), Color("2f5a58"), 36)
	kit.lathe("shade", PackedVector2Array([Vector2(0.03, -0.005), Vector2(0.107, -0.034), Vector2(0.187, -0.103), Vector2(0.208, -0.17)]),
			Vector3(0, -drop, 0), Color("f0c890"), 36)
	kit.lathe("metal", PackedVector2Array([Vector2(0.209, -0.175), Vector2(0.215, -0.17), Vector2(0.209, -0.165)]), Vector3(0, -drop, 0), BRASS, 36)
	kit.ball("glow", 0.04, Vector3(0, -drop - 0.1, 0), Color(1.0, 0.78, 0.48))


## The light hangs inside the shade: its shadow would be a hard dark stripe around the whole room.
func _finish(mesh: MeshInstance3D) -> void:
	mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
