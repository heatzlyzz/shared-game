@tool
extends "res://world/lib/joke.gd"
## The sonar: a round green screen that shows who moves, a horn that says PING, and a cup of tea much too close to it.
## Sonar (the challenge of the submarine) draws the dots on "screen".

const SCREEN := preload("res://world/furniture/parts/sonar_screen.gdshader")
const BODY := Color("5d7f63")

var screen: MeshInstance3D


func _build() -> void:
	kit.box("paint", Vector3(1.5, 0.1, 0.66), Vector3(0, 0.05, 0), IRON.lightened(0.1), 0.02)
	kit.box("paint", Vector3(1.44, 0.68, 0.6), Vector3(0, 0.44, 0), BODY, 0.05)
	kit.box("paint", Vector3(1.5, 0.05, 0.68), Vector3(0, 0.8, 0.0), BODY.darkened(0.25), 0.018)
	kit.box("paint", Vector3(1.44, 0.72, 0.24), Vector3(0, 1.17, -0.17), BODY, 0.06)
	for x: float in [-0.66, 0.66]: # rivets
		for i in 4:
			kit.ball("metal", 0.015, Vector3(x, 0.2 + i * 0.16, 0.302), BRASS, Vector3(1, 1, 0.5), 8)
	for i in 2: # little doors with vents
		var x := -0.34 + i * 0.68
		kit.box("paint", Vector3(0.58, 0.5, 0.02), Vector3(x, 0.44, 0.305), BODY.lightened(0.08), 0.02)
		for k in 4:
			kit.box("paint", Vector3(0.34, 0.022, 0.02), Vector3(x, 0.34 + k * 0.05, 0.316), IRON, 0.006)
		kit.rod("metal", Vector3(x - 0.06, 0.61, 0.33), Vector3(x + 0.06, 0.61, 0.33), 0.012, BRASS, 8)
	# the round screen in its brass ring
	var out := Transform3D(Basis(Vector3.RIGHT, PI / 2), Vector3(0, 1.19, -0.05))
	kit.lathe_at("metal", PackedVector2Array([Vector2(0.27, 0.0), Vector2(0.275, 0.05), Vector2(0.3, 0.066), Vector2(0.335, 0.05), Vector2(0.345, 0.0)]), out, BRASS, 44)
	for i in 10:
		var a := TAU * i / 10.0
		kit.ball("metal", 0.013, Vector3(cos(a) * 0.315, 1.19 + sin(a) * 0.315, 0.012), BRASS.lightened(0.15), Vector3(1, 1, 0.6), 8)
	screen = MeshInstance3D.new()
	screen.name = "SonarScreen"
	screen.mesh = QuadMesh.new()
	screen.mesh.size = Vector2(0.56, 0.56)
	screen.material_override = ShaderMaterial.new()
	screen.material_override.shader = SCREEN
	screen.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	screen.position = Vector3(0, 1.19, -0.02)
	add_child(screen, false, Node.INTERNAL_MODE_BACK)
	_built.append(screen)
	# dials on the left, lamps and switches on the right
	for i in 2:
		_dial(Vector3(-0.53, 1.34 - i * 0.27, -0.05), 0.1, -50.0 + i * 85.0)
	for row in 3:
		for k in 3:
			var at := Vector3(0.43 + k * 0.095, 1.42 - row * 0.085, -0.045)
			kit.lathe_at("metal", PackedVector2Array([Vector2(0.026, 0), Vector2(0.026, 0.012), Vector2(0.02, 0.014)]), Transform3D(Basis(Vector3.RIGHT, PI / 2), at), IRON, 12)
			kit.ball("glow" if (row * 3 + k) % 4 == 1 else "gloss", 0.019, at + Vector3(0, 0, 0.012), [RED, Color("8fe07a"), YELLOW][(row + k) % 3], Vector3(1, 1, 0.7), 10)
	for k in 3:
		kit.box("metal", Vector3(0.05, 0.09, 0.012), Vector3(0.43 + k * 0.095, 1.08, -0.045), IRON, 0.004)
		kit.rod("metal", Vector3(0.43 + k * 0.095, 1.08, -0.04), Vector3(0.43 + k * 0.095, 1.105 - 0.05 * (k % 2), 0.0), 0.008, BRASS, 8)
		kit.ball("gloss", 0.014, Vector3(0.43 + k * 0.095, 1.107 - 0.052 * (k % 2), 0.004), CREAM, Vector3.ONE, 8)
	words("PING", Vector3(0.525, 0.97, -0.046), 0.06, CREAM)
	# knobs along the desk
	for k in 5:
		var at := Vector3(-0.3 + k * 0.15, 0.826, 0.2)
		kit.lathe("gloss", PackedVector2Array([Vector2(0.036, 0), Vector2(0.034, 0.02), Vector2(0.026, 0.034), Vector2(0, 0.036)]), at, [RED, CREAM, TEAL, CREAM, YELLOW][k], 16)
		kit.box("paint", Vector3(0.006, 0.004, 0.026), at + Vector3(0, 0.037, 0), IRON, 0.0, Vector3(0, k * 47, 0))
	# the horn
	group(Vector3(-0.5, 1.53, -0.17), Vector3(-90, 0, 0), 1.0, func():
		kit.lathe("metal", PackedVector2Array([Vector2(0.03, -0.12), Vector2(0.035, 0), Vector2(0.06, 0.1), Vector2(0.13, 0.2), Vector2(0.15, 0.22), Vector2(0.12, 0.2), Vector2(0.03, 0.06), Vector2(0, 0.05)]), Vector3.ZERO, BRASS, 28))
	# a teapot wearing a woolly hat, and the cup that goes too near the wires
	group(Vector3(0.52, 1.53, -0.17), Vector3(0, -25, 0), 1.0, func():
		kit.lathe("gloss", PackedVector2Array([Vector2(0, 0), Vector2(0.07, 0), Vector2(0.095, 0.05), Vector2(0.085, 0.11), Vector2(0.05, 0.135), Vector2(0, 0.14)]), Vector3.ZERO, BLUE, 22)
		kit.rod("gloss", Vector3(0.08, 0.05, 0), Vector3(0.16, 0.12, 0), 0.018, BLUE, 10, 0.01)
		for band in 4:
			kit.lathe("cloth", PackedVector2Array([Vector2(0.1 - band * 0.012, 0), Vector2(0.106 - band * 0.012, 0.012), Vector2(0.098 - band * 0.013, 0.026)]), Vector3(0, 0.045 + band * 0.025, 0), RED if band % 2 else CREAM, 20)
		kit.ball("cloth", 0.026, Vector3(0, 0.165, 0), RED, Vector3.ONE, 10))
	kit.lathe("gloss", PackedVector2Array([Vector2(0, 0), Vector2(0.03, 0), Vector2(0.042, 0.06), Vector2(0.04, 0.062), Vector2(0.032, 0.03), Vector2(0, 0.045)]), Vector3(0.55, 0.826, 0.2), CREAM, 18)
	# headphones on a hook at the side
	for k in 10:
		var a := PI * k / 10.0
		var b := PI * (k + 1) / 10.0
		kit.rod("leather", Vector3(-0.75, 0.55 + sin(a) * 0.1, cos(a) * 0.09), Vector3(-0.75, 0.55 + sin(b) * 0.1, cos(b) * 0.09), 0.011, IRON, 8)
	for side: float in [-1.0, 1.0]:
		kit.ball("leather", 0.042, Vector3(-0.75, 0.535, side * 0.09), RED.darkened(0.2), Vector3(0.6, 1.1, 0.9), 12)
	sign_board("IF IT MOVES\nIT IS A FISH", Vector3(-0.34, 0.57, 0.33), Vector2(0.36, 0.15), 0.045, Vector3(0, 0, -3))


func _dial(at: Vector3, size: float, turned: float) -> void:
	var out := Transform3D(Basis(Vector3.RIGHT, PI / 2), at)
	kit.lathe_at("metal", PackedVector2Array([Vector2(size * 0.84, 0), Vector2(size, 0.015), Vector2(size * 0.9, 0.03), Vector2(size * 0.8, 0.02)]), out, BRASS, 24)
	kit.lathe_at("paint", PackedVector2Array([Vector2(size * 0.86, 0.012), Vector2(0, 0.0125)]), out, Color("fff6df"), 24)
	for k in 7:
		var a := deg_to_rad(-120.0 + k * 40.0)
		kit.box("paint", Vector3(0.006, size * 0.16, 0.003), at + Vector3(sin(a) * size * 0.66, cos(a) * size * 0.66, 0.015), RED if k == 6 else IRON, 0.0, Vector3(0, 0, -rad_to_deg(a)))
	var way := deg_to_rad(turned)
	kit.box("paint", Vector3(0.008, size * 0.62, 0.004), at + Vector3(sin(way), cos(way), 0) * size * 0.25 + Vector3(0, 0, 0.018), RED, 0.0, Vector3(0, 0, -turned))
