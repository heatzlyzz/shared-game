@tool
extends "res://world/lib/piece.gd"
## Chalkboard with a plan nobody else understands.

@export var width := 1.6


func _build() -> void:
	kit.box("wood", Vector3(width, 0.92, 0.035), Vector3(0, 0, 0.018), OAK, 0.012)
	kit.box("plaster", Vector3(width - 0.1, 0.82, 0.01), Vector3(0, 0, 0.036), Color("2f4f45"), 0.0)
	kit.box("wood", Vector3(width * 0.8, 0.025, 0.07), Vector3(0, -0.46, 0.05), OAK, 0.008)
	var chalk := Color("eef2ea")
	var z := 0.044
	for ring: Array in [[-0.42, 0.06, 0.1, 0.0], [-0.42, 0.06, 0.2, 0.0], [-0.42, 0.06, 0.29, 0.0]]:
		for i in 26:
			var a := i * TAU / 26.0
			var b := (i + 0.7) * TAU / 26.0
			kit.rod("paper", Vector3(ring[0] + cos(a) * ring[2], ring[1] + sin(a) * ring[2], z), Vector3(ring[0] + cos(b) * ring[2], ring[1] + sin(b) * ring[2], z), 0.004, chalk, 4)
	for i in 3:
		kit.ball("paper", 0.03, Vector3(-0.42, 0.06, z) + Vector3(0.1 * (i + 1) - 0.005, 0, 0).rotated(Vector3.BACK, i * 2.0 + 0.6), [Color("f2c53d"), Color("e88a8a"), Color("8ac4e8")][i], Vector3(1, 1, 0.2))
	for i in 5:
		for k in 6 - i:
			kit.box("paper", Vector3(0.05, 0.009, 0.004), Vector3(0.12 + k * 0.075, 0.28 - i * 0.12, z), chalk, 0.0, Vector3(0, 0, [0, 60, -50, 90, 20, 0][(i + k) % 6]))
	kit.box("paper", Vector3(0.09, 0.02, 0.02), Vector3(0.3, -0.44, 0.06), chalk, 0.006)
	kit.box("fabric", Vector3(0.13, 0.04, 0.05), Vector3(-0.2, -0.43, 0.055), Color("c9483c"), 0.01)
