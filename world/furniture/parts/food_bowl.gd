@tool
extends "res://world/lib/piece.gd"
## Dog bowl with kibble, and a water bowl beside it. No collision.


func _build() -> void:
	kit.box("fabric", Vector3(0.56, 0.008, 0.3), Vector3(0, 0.004, 0), Color("5b6f73"), 0.003)
	for i in 2:
		var at := Vector3(-0.13 + i * 0.26, 0.008, 0)
		var c := Color("b5402f") if i == 0 else Color("3f6f86")
		kit.lathe("gloss", PackedVector2Array([Vector2(0, 0), Vector2(0.115, 0), Vector2(0.095, 0.06), Vector2(0.082, 0.06), Vector2(0.07, 0.03), Vector2(0, 0.03)]), at, c, 28)
		if i == 1:
			kit.cylinder("gloss", 0.078, 0.078, 0.006, at + Vector3(0, 0.042, 0), Color("5f86a0"), 24)
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	for i in 46:
		var a := rng.randf() * TAU
		var r := sqrt(rng.randf()) * 0.066
		kit.ball("paint", 0.012, Vector3(-0.13 + cos(a) * r, 0.055 + (0.066 - r) * 0.25, sin(a) * r), Color("8a5a34"), Vector3(1, 0.7, 1), 7)
