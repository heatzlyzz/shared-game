extends "res://art/sounds/gen.gd"
## Scooping up snow, and a snowball that lands.
## Run: godot --headless --path . --script res://art/sounds/snowballs.gd

func _init() -> void:
	rng.seed = 77
	begin(0.4)
	for i in 6: mix(hiss(0.07, 1500 + i * 260, 900 + i * 150, 1.6, 1, 0.012, 32), 0.01 + i * 0.045 + rng.randf() * 0.01, 0.55 + 0.08 * i)
	mix(tone(0.05, 240, 170, [1.0, 0.3], 0.004, 50), 0.29, 0.5)
	save("snow_scoop", -20.0, 0.001, 0.05)
	for k in 3:
		begin(0.5)
		mix(tone(0.13, 170 - k * 14, 62, [1.0, 0.25], 0.002, 26), 0.004, 1.0)
		mix(hiss(0.17, 1900 + k * 300, 420, 0.8, 0, 0.0015, 26), 0.004, 1.3)
		mix(hiss(0.09, 4200, 1700, 0.9, 1, 0.001, 45), 0.006, 0.4)
		for i in 8: mix(hiss(0.03, rng.randf_range(1800, 4200), 1500, 1.3, 1, 0.002, 90), 0.09 + rng.randf() * 0.28, rng.randf_range(0.08, 0.26)) # crumbs
		save("snow_splat_%d" % (k + 1), -17.0, 0.001, 0.06)
	quit()
