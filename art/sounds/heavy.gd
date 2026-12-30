extends "res://art/sounds/gen.gd"
## What pianos and couches sound like when they are moved by burglars.
## Run: godot --headless --path . --script res://art/sounds/heavy.gd

func names() -> Array:
	return ["piano_crashes", "drags", "couch_bumps"]

func mk_piano_crashes() -> void: # a thud, and every string at once
	var chords := [[36, 43, 49, 54, 61, 66], [33, 40, 46, 53, 58, 68], [38, 44, 45, 51, 57, 63, 70]]
	for k in 3:
		begin(1.7)
		mix(tone(0.3, 140, 55, [1.0, 0.3], 0.002, 13), 0, 1.0)
		mix(hiss(0.1, 2600, 500, 0.7, 0, 0.0008, 40), 0, 0.9)
		for i in chords[k].size():
			mix(string_pluck(hz(chords[k][i]), 1.6, 0.6, 2.6), 0.004 * i, 0.42)
			mix(string_pluck(hz(chords[k][i]) * 1.006, 1.4, 0.5, 3.0), 0.01 + 0.006 * i, 0.22)
		mix(string_pluck(hz(84 + k * 2), 0.6, 0.8, 7.0), 0.32 + 0.05 * k, 0.4) # one key has the last word
		room(0.12, 0.45); save("piano_crash_%d" % (k + 1), -14, 0.001, 0.2)

func mk_drags() -> void: # wood that does not want to
	for k in 3:
		begin(0.5)
		mix(hiss(0.46, 420 + 60 * k, 300, 1.2, 1, 0, 0, true), 0, 1.3)
		var p := [0.0, 0.05, 0.11, 0.16, 0.24, 0.29, 0.37]
		for i in p.size():
			mix(modal(0.09, [[210 + 25.0 * ((i + k) % 3), 0.9, 40], [470 + 40.0 * (i % 2), 0.5, 55]]), p[i] + 0.006 * k, 0.55)
		mix(reed(0.3, [[0, 190 + 20 * k], [0.15, 260 + 25 * k], [0.3, 170]], [[0, 700], [0.3, 500]], 2.0, [[0, 0], [0.05, 0.5], [0.3, 0]], 9.0, 0.6), 0.08, 0.3)
		save("drag_%d" % (k + 1), -22, 0.01, 0.06)

func mk_couch_bumps() -> void: # a soft thump, and the spring that has had enough
	for k in 3:
		begin(0.95)
		mix(tone(0.22, 120, 60, [1.0, 0.4], 0.004, 15), 0, 1.1)
		mix(hiss(0.12, 700, 220, 0.7, 0, 0.004, 32), 0, 1.0)
		var f := 330.0 + 55.0 * k
		mix(tone(0.8, f, f * 1.5, [1.0, 0.45, 0.3, 0.12], 0.004, 5.0, 17.0 - k * 2.0, 1.6), 0.05, 0.42)
		save("couch_bump_%d" % (k + 1), -17, 0.001, 0.08)
