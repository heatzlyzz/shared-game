@tool
extends "res://world/lib/piece.gd"
## Low table cut from one block of ice, with a fish frozen inside. Top at y = 0.46.


func _build() -> void:
	kit.box("gloss", Vector3(1.2, 0.09, 0.72), Vector3(0, 0.415, 0), Color("c4e6f2"), 0.03)
	for x: float in [-0.38, 0.38]:
		kit.box("gloss", Vector3(0.26, 0.38, 0.5), Vector3(x, 0.19, 0), Color("a5d5e8"), 0.04)
	kit.box("plaster", Vector3(1.28, 0.05, 0.8), Vector3(0, 0.02, 0), Color("eef6fb"), 0.024)
	kit.ball("gloss", 0.09, Vector3(0, 0.24, 0), Color("ef8a4a"), Vector3(1.6, 0.8, 0.5))
	for s: float in [-1.0, 1.0]:
		kit.box("gloss", Vector3(0.09, 0.05, 0.02), Vector3(-0.17, 0.24 + s * 0.035, 0), Color("ef8a4a"), 0.008, Vector3(0, 0, -s * 35))
	kit.ball("gloss", 0.014, Vector3(0.09, 0.26, 0.04), IRON)
	for i in 5:
		kit.box("gloss", Vector3(0.12, 0.002, 0.012), Vector3(-0.4 + i * 0.2, 0.461, 0.2 * sin(i * 2.0)), Color("f4fbff"), 0.0, Vector3(0, i * 37, 0))
