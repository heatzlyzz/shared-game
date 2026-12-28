@tool
extends "res://world/lib/piece.gd"
## Iron stove with glowing coals and a heap of hot stones, plus the bucket and its ladle.


func _build() -> void:
	kit.box("metal", Vector3(0.5, 0.62, 0.46), Vector3(0, 0.4, 0), Color("33363d"), 0.03)
	for x: float in [-0.2, 0.2]:
		for z: float in [-0.17, 0.17]:
			kit.cylinder("metal", 0.025, 0.03, 0.1, Vector3(x, 0, z), IRON, 10)
	kit.box("glow", Vector3(0.24, 0.16, 0.012), Vector3(0, 0.36, 0.232), Color(1.0, 0.42, 0.12), 0.01)
	for i in 5:
		kit.rod("metal", Vector3(-0.1 + i * 0.05, 0.27, 0.245), Vector3(-0.1 + i * 0.05, 0.45, 0.245), 0.007, IRON, 6)
	kit.box("metal", Vector3(0.32, 0.03, 0.02), Vector3(0, 0.47, 0.24), BRASS, 0.006)
	kit.box("metal", Vector3(0.56, 0.1, 0.52), Vector3(0, 0.75, 0), Color("4a4e57"), 0.02)
	for i in 14:
		var way := Vector3(0.05 + 0.15 * (i % 3) / 2.0, 0, 0).rotated(Vector3.UP, i * 2.4)
		kit.ball("stone", 0.075 - 0.01 * (i % 3), way + Vector3(0, 0.82 + 0.05 * (1 - (i % 3) / 2.0), 0), Color("8c8f98").darkened(0.08 * (i % 4)), Vector3(1.2, 0.8, 1.0), 9)
	kit.rod("metal", Vector3(0, 0.8, -0.2), Vector3(0, 2.75, -0.2), 0.06, Color("33363d"), 16)
