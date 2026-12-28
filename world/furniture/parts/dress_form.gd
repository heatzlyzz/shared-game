@tool
extends "res://world/lib/piece.gd"
## Tailor's dummy on a stand, in a gown that is nearly done. 1.55 high.

@export var gown := Color("3f9a9a")


func _build() -> void:
	for i in 3:
		kit.rod("wood", Vector3(0, 0.14, 0), Vector3(0, 0.02, 0) + Vector3(0.24, 0, 0).rotated(Vector3.UP, i * TAU / 3.0 + 0.5), 0.018, WALNUT)
	kit.rod("wood", Vector3(0, 0.1, 0), Vector3(0, 0.8, 0), 0.02, WALNUT)
	var flat := func(points: Array) -> PackedVector2Array:
		return PackedVector2Array(points)
	kit.lathe("fabric", flat.call([Vector2(0.0, 0.9), Vector2(0.15, 0.9), Vector2(0.165, 0.96), Vector2(0.115, 1.12), Vector2(0.16, 1.3), Vector2(0.14, 1.4), Vector2(0.05, 1.45), Vector2(0.045, 1.5), Vector2(0, 1.51)]), Vector3.ZERO, CREAM, 28)
	kit.ball("wood", 0.032, Vector3(0, 1.535, 0), OAK)
	var skirt := func(u: float, v: float) -> Vector3:
		var r := lerpf(0.122, 0.3, pow(v, 0.7)) * (1.0 + 0.09 * v * sin(u * TAU * 9.0))
		return Vector3(cos(u * TAU) * r, lerpf(1.12, 0.36, v), -sin(u * TAU) * r)
	kit.sheet("fabric", 72, 12, skirt, gown)
	kit.lathe("fabric", flat.call([Vector2(0.121, 1.08), Vector2(0.123, 1.12), Vector2(0.168, 1.29), Vector2(0.15, 1.345)]), Vector3.ZERO, gown.darkened(0.12), 28)
	kit.lathe("fabric", flat.call([Vector2(0.126, 1.08), Vector2(0.136, 1.1), Vector2(0.126, 1.13)]), Vector3.ZERO, Color("e8b23a"), 28)
	for i in 5:
		kit.rod("metal", Vector3(-0.05, 1.19 + i * 0.03, 0.12), Vector3(0.05, 1.2 + i * 0.03, 0.17), 0.002, BRASS, 5)
