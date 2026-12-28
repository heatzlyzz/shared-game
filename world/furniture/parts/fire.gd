@tool
extends "res://world/lib/piece.gd"
## Logs, embers and flames for inside a fireplace. Origin on the hearth, back at z = 0.

func _build() -> void:
	for x: float in [-0.3, -0.1, 0.1, 0.3]:
		kit.rod("paint", Vector3(x, 0.13, 0.12), Vector3(x, 0.13, 0.4), 0.009, IRON)
	for x: float in [-0.38, 0.38]:
		kit.rod("paint", Vector3(x, 0.05, 0.41), Vector3(x, 0.3, 0.42), 0.012, IRON)
		kit.ball("metal", 0.026, Vector3(x, 0.31, 0.42), BRASS)
		kit.rod("paint", Vector3(x, 0.13, 0.42), Vector3(x, 0.13, 0.1), 0.009, IRON)
	var bark := Color("5a3a26")
	kit.rod("ember", Vector3(-0.32, 0.19, 0.2), Vector3(0.31, 0.18, 0.23), 0.05, Color(0.8, 0.4, 0.2), 12)
	kit.rod("ember", Vector3(-0.29, 0.18, 0.34), Vector3(0.33, 0.19, 0.31), 0.045, bark, 12)
	kit.rod("ember", Vector3(-0.26, 0.23, 0.35), Vector3(0.2, 0.31, 0.2), 0.042, bark, 12)
	kit.rod("ember", Vector3(0.28, 0.24, 0.35), Vector3(-0.12, 0.31, 0.17), 0.036, Color(0.7, 0.4, 0.2), 12)
	var rng := RandomNumberGenerator.new()
	rng.seed = 4
	for i in 34:
		var at := Vector3(rng.randf_range(-0.33, 0.33), 0.07, rng.randf_range(0.12, 0.4))
		kit.ball("ember", rng.randf_range(0.014, 0.034), at, Color(1.0, 0.5, 0.3), Vector3(1.2, 0.8, 1), 7)
	# each flame: x, z, width, height, seed
	for f: Array in [[-0.13, 0.18, 0.5, 0.52, 0.1], [0.12, 0.22, 0.55, 0.62, 0.45], [0.0, 0.28, 0.66, 0.5, 0.8],
			[-0.2, 0.33, 0.34, 0.34, 0.3], [0.2, 0.34, 0.32, 0.3, 0.65]]:
		kit.quad("flame", Vector2(f[2], f[3]), Vector3(f[0], 0.17 + f[3] / 2, f[1]), Color(f[4], 1, 1),
				Vector3(0, 12 - f[4] * 30, 0))


