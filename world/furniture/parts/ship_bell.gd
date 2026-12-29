@tool
extends "res://world/lib/joke.gd"
## The ship's bell on its bracket. It rings by itself when a big wave is coming. "Bell" is what swings.

var bell: Node3D


func _build() -> void:
	kit.box("wood", Vector3(0.24, 0.36, 0.03), Vector3(0, 0, 0.015), WALNUT, 0.012)
	kit.rod("metal", Vector3(0, 0.1, 0.03), Vector3(0, 0.15, 0.2), 0.013, BRASS, 10)
	kit.rod("metal", Vector3(0, -0.02, 0.03), Vector3(0, 0.14, 0.16), 0.009, BRASS, 8)
	for p: Vector2 in [Vector2(-0.09, 0.15), Vector2(0.09, 0.15), Vector2(-0.09, -0.15), Vector2(0.09, -0.15)]:
		kit.ball("metal", 0.012, Vector3(p.x, p.y, 0.031), BRASS, Vector3(1, 1, 0.5), 8)
	kit.box("metal", Vector3(0.2, 0.05, 0.006), Vector3(0, -0.125, 0.033), BRASS, 0.002)
	words("HOLD ON!", Vector3(0, -0.125, 0.0365), 0.036, DARK_WOOD)
	bell = Node3D.new()
	bell.name = "Bell"
	bell.position = Vector3(0, 0.145, 0.19)
	add_child(bell, false, Node.INTERNAL_MODE_BACK)
	_built.append(bell)
	var cast := MeshKit.new(2)
	cast.lathe("metal", PackedVector2Array([Vector2(0.112, -0.2), Vector2(0.118, -0.192), Vector2(0.09, -0.14), Vector2(0.072, -0.07), Vector2(0.045, -0.025), Vector2(0.012, -0.012), Vector2(0, -0.01)]), Vector3.ZERO, Color("e0ac4c"), 28)
	cast.lathe("metal", PackedVector2Array([Vector2(0, -0.03), Vector2(0.04, -0.035), Vector2(0.064, -0.075), Vector2(0.082, -0.14), Vector2(0.108, -0.2)]), Vector3.ZERO, Color("8a642c"), 28)
	cast.lathe("metal", PackedVector2Array([Vector2(0.079, 0), Vector2(0.084, 0.006), Vector2(0.077, 0.014)]), Vector3(0, -0.1, 0), BRASS.darkened(0.2), 28)
	cast.ball("metal", 0.02, Vector3(0, -0.2, 0), IRON, Vector3.ONE, 10)
	cast.rod("fabric", Vector3(0, -0.21, 0), Vector3(0, -0.36, 0), 0.008, CREAM, 6)
	cast.ball("fabric", 0.017, Vector3(0, -0.27, 0), RED, Vector3.ONE, 8)
	cast.ball("fabric", 0.02, Vector3(0, -0.36, 0), CREAM, Vector3.ONE, 8)
	cast.commit(bell)
