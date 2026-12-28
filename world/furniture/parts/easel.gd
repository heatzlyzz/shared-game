@tool
extends "res://world/lib/piece.gd"
## Easel with a painting that is almost finished, and a palette.


func _build() -> void:
	for s: float in [-1.0, 1.0]:
		kit.rod("wood", Vector3(s * 0.3, 0, 0.18), Vector3(s * 0.06, 1.62, -0.06), 0.018, OAK)
	kit.rod("wood", Vector3(0, 0, -0.34), Vector3(0, 1.45, -0.05), 0.018, OAK)
	kit.box("wood", Vector3(0.62, 0.035, 0.09), Vector3(0, 0.72, 0.11), OAK, 0.01)
	kit.box("cloth", Vector3(0.6, 0.72, 0.03), Vector3(0, 1.1, 0.055), CREAM, 0.006, Vector3(-8, 0, 0))
	kit.box("paper", Vector3(0.52, 0.34, 0.032), Vector3(0, 1.25, 0.036), Color("7fb6d8"), 0.0, Vector3(-8, 0, 0))
	kit.box("paper", Vector3(0.52, 0.26, 0.032), Vector3(0, 0.95, 0.078), Color("6da35a"), 0.0, Vector3(-8, 0, 0))
	kit.ball("paper", 0.06, Vector3(0.13, 1.3, 0.05), Color("f2c53d"), Vector3(1, 1, 0.15))
	kit.box("paper", Vector3(0.15, 0.12, 0.034), Vector3(-0.1, 1.07, 0.064), Color("d8553f"), 0.0, Vector3(-8, 0, 0))
	kit.cylinder("wood", 0.13, 0.13, 0.012, Vector3(0.2, 0.74, 0.14), Color("c48a52"), 20)
	for i in 5:
		kit.ball("gloss", 0.016, Vector3(0.2, 0.755, 0.14) + Vector3(0.085, 0, 0).rotated(Vector3.UP, i * 1.1), [Color("d8453e"), Color("3f78c8"), Color("f2c53d"), Color("58a35a"), CREAM][i])
