extends "res://art/sounds/gen.gd"
## Grandpa's baseball bat: lifted, swung through the air, and on a woolly hat. And grandma's frying pan.
## Run: godot --headless --path . --script res://art/sounds/bat.gd

func _init() -> void:
	rng.seed = 61
	begin(0.5)
	mix(hiss(0.22, 700, 1500, 1.4, 1, 0.09, 9, true), 0.0, 0.7)
	mix(tone(0.06, 520, 430, [1.0, 0.4], 0.002, 60), 0.2, 0.5)
	save("bat_lift", -21.0, 0.002, 0.06)
	begin(0.55)
	mix(hiss(0.34, 420, 1700, 1.8, 1, 0.13, 7, true), 0.0, 1.0)
	mix(hiss(0.26, 240, 700, 1.2, 1, 0.11, 8, true), 0.03, 0.8)
	save("bat_swing", -15.0, 0.002, 0.08)
	for k in 3:
		begin(0.7)
		mix(modal(0.22, [[410 - k * 26, 1.0, 26], [905 - k * 40, 0.55, 38], [1480 - k * 70, 0.25, 55]]), 0.004, 1.0)
		mix(tone(0.13, 190, 74, [1.0, 0.3], 0.001, 22), 0.004, 0.8)
		mix(hiss(0.03, 3400, 1500, 0.9, 1, 0.001, 90), 0.003, 0.5)
		mix(tone(0.3, 620 + k * 40, 940 + k * 60, [1.0, 0.2], 0.02, 9, 13.0, 0.05), 0.11, 0.22)
		room(0.12, 0.4)
		save("bat_bonk_%d" % (k + 1), -14.0, 0.001, 0.08)
	for k in 2:
		begin(1.0)
		mix(modal(0.8, [[523 + k * 40, 1.0, 6], [1240 + k * 70, 0.6, 8], [2110 + k * 90, 0.35, 11], [3270, 0.18, 16]]), 0.004, 1.0)
		mix(tone(0.12, 200, 90, [1.0, 0.3], 0.001, 24), 0.004, 0.7)
		room(0.12, 0.4)
		save("pan_bonk_%d" % (k + 1), -16.0, 0.001, 0.2)
	quit()
