extends "res://art/sounds/gen.gd"
## Glass balls and little bells that knock against each other, quietly.
## Run: godot --headless --path . --script res://art/sounds/xmas.gd

func _init() -> void:
	rng.seed = 24
	for k in 3:
		begin(1.3)
		for i in 9:
			var f: float = [1568.0, 1760.0, 2093.0, 2349.0, 2637.0, 3136.0][(i * 5 + k * 2) % 6] * rng.randf_range(0.995, 1.005)
			mix(modal(0.6, [[f, 1.0, 9.0], [f * 2.76, 0.28, 16.0], [f * 5.4, 0.08, 30.0]]), 0.02 + 0.075 * i + rng.randf() * 0.05, 0.55 * exp(-i * 0.22))
		save("jingle_%d" % (k + 1), -24.0, 0.001, 0.2)
	quit()
