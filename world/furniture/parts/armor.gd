@tool
extends "res://world/lib/piece.gd"
## An empty suit of armour on a base, guarding nothing in particular. 1.95 high.

@export var plume := Color("b8342f")


func _build() -> void:
	var steel := Color("aab6c0")
	kit.box("wood", Vector3(0.6, 0.1, 0.5), Vector3(0, 0.05, 0), DARK_WOOD, 0.02)
	for s: float in [-1.0, 1.0]:
		kit.box("metal", Vector3(0.1, 0.07, 0.24), Vector3(s * 0.1, 0.135, 0.04), steel, 0.03)
		kit.lathe("metal", PackedVector2Array([Vector2(0.055, 0.16), Vector2(0.075, 0.36), Vector2(0.06, 0.52), Vector2(0.085, 0.56), Vector2(0.06, 0.6), Vector2(0.09, 0.8), Vector2(0.095, 0.96)]), Vector3(s * 0.1, 0, 0), steel, 18)
		kit.ball("metal", 0.105, Vector3(s * 0.235, 1.42, 0), steel, Vector3(1.0, 0.8, 1.0))
		kit.rod("metal", Vector3(s * 0.26, 1.38, 0), Vector3(s * 0.3, 1.14, 0.03), 0.052, steel, 14)
		kit.rod("metal", Vector3(s * 0.3, 1.12, 0.03), Vector3(s * 0.2 if s < 0 else 0.27, 1.02, 0.2), 0.045, steel, 14)
		kit.ball("metal", 0.056, Vector3(s * 0.2 if s < 0 else 0.27, 1.02, 0.22), steel.darkened(0.2))
	kit.lathe("metal", PackedVector2Array([Vector2(0.21, 0.88), Vector2(0.16, 1.02), Vector2(0.15, 1.08), Vector2(0.2, 1.26), Vector2(0.19, 1.42), Vector2(0.08, 1.5), Vector2(0, 1.5)]), Vector3.ZERO, steel, 26)
	kit.lathe("metal", PackedVector2Array([Vector2(0.158, 1.02), Vector2(0.168, 1.05), Vector2(0.156, 1.08)]), Vector3.ZERO, BRASS, 26)
	kit.lathe("metal", PackedVector2Array([Vector2(0.09, 1.49), Vector2(0.115, 1.56), Vector2(0.115, 1.7), Vector2(0.08, 1.78), Vector2(0, 1.81)]), Vector3.ZERO, steel, 24)
	kit.box("paint", Vector3(0.16, 0.022, 0.02), Vector3(0, 1.665, 0.108), IRON, 0.006)
	for i in 3:
		kit.box("paint", Vector3(0.012, 0.05, 0.01), Vector3(-0.03 + i * 0.03, 1.6, 0.115), IRON, 0.003)
	for i in 6:
		kit.ball("fabric", 0.045 - 0.004 * i, Vector3(0, 1.83 + 0.05 * sin(i * 0.6), 0.02 - 0.05 * i), plume, Vector3(0.7, 1, 1.2), 10)
	kit.rod("wood", Vector3(0.27, 0.1, 0.24), Vector3(0.27, 1.75, 0.24), 0.016, WALNUT)
	kit.box("metal", Vector3(0.2, 0.17, 0.012), Vector3(0.33, 1.62, 0.24), steel, 0.004)
	kit.lathe("metal", PackedVector2Array([Vector2(0.025, 0), Vector2(0, 0.16)]), Vector3(0.27, 1.75, 0.24), steel, 8)
