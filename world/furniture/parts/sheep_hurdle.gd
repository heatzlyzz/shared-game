@tool
extends "res://world/lib/joke.gd"
## Gus got to eleven once. 0.85 high.


func _build() -> void:
	var sheep := func(asleep: bool):
		kit.box("fabric", Vector3(0.24, 0.24, 0.36), Vector3(0, 0.27, 0), Color("f0ead8"), 0.09)
		for i in 26:
			var y := 1.0 - 2.0 * (i + 0.5) / 26.0
			var way := Vector3(cos(i * 2.4) * sqrt(1.0 - y * y), y, sin(i * 2.4) * sqrt(1.0 - y * y))
			kit.box("fabric", Vector3(0.1, 0.1, 0.1), Vector3(0, 0.28, -0.01) + way * Vector3(0.12, 0.12, 0.18), Color("f6f1e2").darkened(0.04 * (i % 3)), 0.04, Vector3(i * 40.0, i * 70.0, 0))
		kit.box("fabric", Vector3(0.12, 0.15, 0.14), Vector3(0, 0.36, 0.23), Color("4a4048"), 0.05, Vector3(18, 0, 0))
		eyes(Vector3(0, 0.39, 0.295), 0.034, 0.02, asleep)
		for x: float in [-1.0, 1.0]:
			kit.box("fabric", Vector3(0.09, 0.035, 0.05), Vector3(x * 0.095, 0.4, 0.2), Color("4a4048"), 0.016, Vector3(0, 0, x * -18.0))
			for z: float in [-0.1, 0.11]:
				kit.rod("paint", Vector3(x * 0.07, 0.17, z), Vector3(x * 0.075, 0, z), 0.021, Color("4a4048"), 8)
		kit.box("paper", Vector3(0.012, 0.11, 0.13), Vector3(0.178, 0.28, -0.02), CREAM, 0.004)
	for z: float in [-0.24, 0.24]:
		kit.box("wood", Vector3(0.055, 0.46, 0.055), Vector3(0.02, 0.23, z), Color("e6dcc6"), 0.014)
	for y: float in [0.17, 0.34]:
		kit.box("wood", Vector3(0.03, 0.06, 0.6), Vector3(0.02, y, 0), Color("e6dcc6"), 0.01, Vector3(3, 0, 0))
	group(Vector3(-0.62, 0, 0.02), Vector3(0, 78, 0), 1.0, sheep.bind(false))
	group(Vector3(0.02, 0.4, 0.0), Vector3(-14, 90, 0), 1.0, sheep.bind(false))
	group(Vector3(0.66, 0.0, 0.06), Vector3(0, 64, -4), 1.0, sheep.bind(true))
	for i in 3:
		words("Z", Vector3(0.78 + i * 0.05, 0.56 + i * 0.1, 0.16), 0.09 + i * 0.035, BLUE, Vector3(0, 0, -10))
	sign_board("ZZZ... 12... ZZZ", Vector3(0.0, 0.06, 0.36), Vector2(0.5, 0.11), 0.06, Vector3(-10, 0, 1))
