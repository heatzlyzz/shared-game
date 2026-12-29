@tool
extends "res://world/lib/joke.gd"
## Steering wheel and compass. The boat has been tied up for thirty years, so somebody added a few comforts.
## "Wheel" turns by itself when the boat rocks.

var wheel: Node3D


func _build() -> void:
	kit.box("wood", Vector3(0.86, 0.08, 0.6), Vector3(0, 0.04, 0), WALNUT, 0.02)
	kit.box("wood", Vector3(0.5, 0.86, 0.3), Vector3(0, 0.5, -0.12), OAK, 0.035)
	for y: float in [0.16, 0.84]:
		kit.box("metal", Vector3(0.515, 0.045, 0.315), Vector3(0, y, -0.12), BRASS, 0.012)
	for x: float in [-0.17, 0.17]:
		kit.box("wood", Vector3(0.025, 0.6, 0.31), Vector3(x, 0.5, -0.12), WALNUT, 0.006)
	# the compass knows only one direction
	kit.lathe("metal", PackedVector2Array([Vector2(0.17, 0), Vector2(0.18, 0.05), Vector2(0.15, 0.11), Vector2(0.14, 0.1)]), Vector3(0, 0.93, -0.14), BRASS, 28)
	kit.lathe("paint", PackedVector2Array([Vector2(0.145, 0.09), Vector2(0, 0.095)]), Vector3(0, 0.93, -0.14), Color("fff6df"), 28)
	kit.box("paint", Vector3(0.022, 0.006, 0.2), Vector3(0, 1.03, -0.14), RED, 0.002, Vector3(0, 32, 0))
	words("HOME", Vector3(0, 1.031, -0.055), 0.05, DARK_WOOD, Vector3(-90, 0, 0))
	# the throttle: three speeds
	kit.lathe("metal", PackedVector2Array([Vector2(0.05, 0), Vector2(0.03, 0.03), Vector2(0.024, 0.26), Vector2(0, 0.26)]), Vector3(0.36, 0.08, -0.12), BRASS, 16)
	kit.lathe("metal", PackedVector2Array([Vector2(0.05, 0), Vector2(0.03, 0.03), Vector2(0.024, 0.78), Vector2(0, 0.78)]), Vector3(0.36, 0.08, -0.12), BRASS, 16)
	kit.lathe_at("metal", PackedVector2Array([Vector2(0, -0.05), Vector2(0.14, -0.05), Vector2(0.15, 0), Vector2(0.14, 0.05), Vector2(0, 0.05)]), Transform3D(Basis(Vector3.RIGHT, PI / 2), Vector3(0.36, 0.98, -0.12)), BRASS, 28)
	kit.lathe_at("paint", PackedVector2Array([Vector2(0.125, 0.052), Vector2(0, 0.0525)]), Transform3D(Basis(Vector3.RIGHT, PI / 2), Vector3(0.36, 0.98, -0.12)), Color("fff6df"), 28)
	for i in 3:
		words(["NAP", "SNACK", "STOP"][i], Vector3(0.36, 1.035 - i * 0.055, -0.0655), 0.036, [TEAL, DARK_WOOD, RED][i])
	kit.rod("metal", Vector3(0.44, 1.05, -0.055), Vector3(0.5, 1.13, -0.05), 0.011, IRON, 8)
	kit.ball("gloss", 0.03, Vector3(0.505, 1.14, -0.05), RED, Vector3.ONE, 12)
	# a bicycle horn, a cup holder with a mug, and a little pine tree against the smell
	kit.lathe_at("metal", PackedVector2Array([Vector2(0.012, 0), Vector2(0.018, 0.1), Vector2(0.06, 0.18), Vector2(0.064, 0.18), Vector2(0.02, 0.09)]), Transform3D(Basis(Vector3.RIGHT, PI / 2), Vector3(-0.31, 0.9, -0.12)), BRASS, 18)
	kit.ball("leather", 0.05, Vector3(-0.31, 0.9, -0.15), IRON, Vector3(1, 1, 1.25), 12)
	kit.cylinder("gloss", 0.05, 0.055, 0.12, Vector3(-0.31, 0.62, -0.02), TEAL, 18)
	kit.lathe("metal", PackedVector2Array([Vector2(0.058, 0), Vector2(0.066, 0.01), Vector2(0.058, 0.02)]), Vector3(-0.31, 0.64, -0.02), BRASS, 18)
	kit.box("metal", Vector3(0.05, 0.015, 0.03), Vector3(-0.26, 0.65, -0.05), BRASS, 0.004)
	sign_board("PLEASE DO NOT\nSTEER THE HOUSE", Vector3(0, 0.18, 0.3), Vector2(0.44, 0.17), 0.042, Vector3(-14, 0, -2))
	wheel = Node3D.new()
	wheel.name = "Wheel"
	wheel.position = Vector3(0, 0.98, 0.16)
	add_child(wheel, false, Node.INTERNAL_MODE_BACK)
	_built.append(wheel)
	kit.rod("metal", Vector3(0, 0.78, 0.0), Vector3(0, 0.78, 0.0) + Vector3(0, 0.0, 0.17), 0.03, BRASS, 12)
	wheel.position.y = 0.78
	var round_kit := MeshKit.new(3)
	var flat := Transform3D(Basis(Vector3.RIGHT, PI / 2), Vector3.ZERO)
	round_kit.lathe_at("wood", PackedVector2Array([Vector2(0.27, -0.025), Vector2(0.33, -0.025), Vector2(0.34, 0), Vector2(0.33, 0.025), Vector2(0.27, 0.025), Vector2(0.26, 0), Vector2(0.27, -0.025)]), flat, WALNUT, 40)
	round_kit.lathe_at("metal", PackedVector2Array([Vector2(0.285, 0.027), Vector2(0.315, 0.027)]), flat, BRASS, 40)
	round_kit.lathe_at("metal", PackedVector2Array([Vector2(0, -0.03), Vector2(0.07, -0.03), Vector2(0.075, 0), Vector2(0.06, 0.035), Vector2(0, 0.045)]), flat, BRASS, 20)
	for i in 8:
		var a := TAU * i / 8.0
		var way := Vector3(sin(a), cos(a), 0)
		round_kit.rod("wood", way * 0.05, way * 0.4, 0.017, OAK, 10)
		round_kit.rod("wood", way * 0.35, way * 0.45, 0.022, OAK, 10, 0.026)
		round_kit.ball("wood", 0.027, way * 0.455, OAK, Vector3.ONE, 10)
	round_kit.commit(wheel)
