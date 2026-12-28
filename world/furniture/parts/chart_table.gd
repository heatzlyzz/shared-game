@tool
extends "res://world/lib/piece.gd"
## Slanted table with a sea chart or a star map, a compass and a ruler. Edge at y = 0.86.

@export var paper := Color("e9d7a8")
@export var sea := Color("7fb0b8")


func _build() -> void:
	for x: float in [-0.68, 0.68]:
		kit.box("wood", Vector3(0.07, 0.8, 0.6), Vector3(x, 0.4, 0), WALNUT, 0.012)
		kit.box("wood", Vector3(0.1, 0.05, 0.74), Vector3(x, 0.025, 0), WALNUT, 0.012)
	kit.box("wood", Vector3(1.32, 0.12, 0.03), Vector3(0, 0.3, 0), WALNUT, 0.008)
	kit.box("wood", Vector3(1.6, 0.05, 0.84), Vector3(0, 0.84, 0), OAK, 0.014)
	kit.box("wood", Vector3(1.5, 0.12, 0.6), Vector3(0, 0.76, 0), WALNUT, 0.01)
	for i in 3:
		kit.box("metal", Vector3(0.1, 0.02, 0.02), Vector3(-0.48 + i * 0.48, 0.76, 0.31), BRASS, 0.006)
	kit.box("paper", Vector3(1.0, 0.005, 0.62), Vector3(-0.16, 0.868, -0.02), paper, 0.0, Vector3(0, 3, 0))
	kit.box("paper", Vector3(0.9, 0.006, 0.52), Vector3(-0.16, 0.869, -0.02), sea, 0.0, Vector3(0, 3, 0))
	for land: Array in [[-0.42, -0.12, 0.09], [-0.34, 0.04, 0.06], [0.08, -0.1, 0.1], [0.14, 0.1, 0.05]]:
		kit.cylinder("paper", land[2], land[2] * 0.9, 0.004, Vector3(land[0], 0.871, land[1]), paper, 9)
	for i in 6:
		kit.box("paper", Vector3(0.045, 0.004, 0.008), Vector3(-0.32 + i * 0.07, 0.874, 0.02 - 0.05 * sin(i * 0.8)), Color("c9483c"), 0.0, Vector3(0, 30 * cos(i * 0.8), 0))
	kit.cylinder("metal", 0.055, 0.055, 0.03, Vector3(0.6, 0.865, 0.24), BRASS, 24)
	kit.cylinder("paper", 0.046, 0.046, 0.004, Vector3(0.6, 0.895, 0.24), CREAM, 24)
	kit.box("paint", Vector3(0.012, 0.004, 0.07), Vector3(0.6, 0.901, 0.24), Color("c9483c"), 0.0, Vector3(0, 35, 0))
	kit.box("wood", Vector3(0.5, 0.008, 0.04), Vector3(-0.2, 0.876, 0.33), Color("d9b27c"), 0.002, Vector3(0, -6, 0))
	for i in 3:
		kit.rod("paper", Vector3(0.42, 0.89 + 0.03 * (i / 2), -0.3 + 0.055 * i), Vector3(0.76, 0.89 + 0.03 * (i / 2), -0.28 + 0.055 * i), 0.024, [paper, CREAM, paper][i])
