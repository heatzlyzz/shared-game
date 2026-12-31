extends "res://art/sounds/music.gd"
## Fright Night: Great-Uncle Mortimer, what knocks in the wardrobe, and a tune for people who hear things.
## All of it is more silly than scary, and none of it is loud.

func names() -> Array:
	return ["ghost_hum", "ghost_boo", "ghost_squeal", "ghost_whisper", "ghost_knock", "ghost_sting", "spooky_music"]

func voiced(dur: float, fp: Array, cp: Array, ep: Array, vib := 5.0, vibd := 0.03) -> PackedFloat32Array:
	return reed(dur, fp, cp, 4.0, ep, vib, vibd)

func mk_ghost_hum() -> void: # wooooOOOooo, through a wall
	begin(3.0)
	mix(toot(2.6, [[0, 230], [1.2, 330], [2.6, 215]], [[0, 0], [0.7, 0.8], [1.7, 0.7], [2.6, 0]], 4.6, 0.022), 0.0, 0.6)
	mix(voiced(2.6, [[0, 115], [1.2, 165], [2.6, 108]], [[0, 340], [1.2, 620], [2.6, 320]], [[0, 0], [0.8, 0.8], [1.7, 0.6], [2.6, 0]], 4.6, 0.02), 0.0, 0.5)
	mix(hiss(2.6, 500, 1100, 2.0, 1, 0, 0, true), 0.0, 0.35)
	room(0.3, 0.72); save("ghost_hum", -22, 0.05, 0.3)

func mk_ghost_boo() -> void: # one good BOO, and a chuckle after it
	begin(2.1)
	mix(hiss(0.07, 300, 900, 0.8, 0, 0.004, 30), 0.0, 1.2)
	mix(voiced(0.85, [[0, 150], [0.1, 255], [0.6, 205], [0.85, 130]], [[0, 260], [0.09, 520], [0.5, 430], [0.85, 300]], [[0, 0], [0.03, 1], [0.5, 0.85], [0.85, 0]], 6.0, 0.03), 0.04, 1.1)
	mix(voiced(0.85, [[0, 226], [0.1, 384], [0.6, 306], [0.85, 196]], [[0, 300], [0.09, 760], [0.5, 560], [0.85, 320]], [[0, 0], [0.03, 1], [0.5, 0.7], [0.85, 0]], 6.4, 0.04), 0.045, 0.5)
	for i in 4:
		mix(voiced(0.13, [[0, 300 - i * 22], [0.13, 235 - i * 20]], [[0, 700], [0.05, 1250], [0.13, 600]], [[0, 0], [0.02, 0.9], [0.13, 0]], 0.0, 0.0), 1.08 + i * 0.17, 0.42)
	room(0.24, 0.62); save("ghost_boo", -16, 0.002, 0.3)

func mk_ghost_squeal() -> void: # a balloon that did not want to leave
	begin(1.5)
	mix(toot(1.05, [[0, 620], [0.16, 1050], [0.4, 900], [1.05, 1900]], [[0, 0], [0.03, 0.8], [0.7, 0.6], [1.05, 0]], 13.0, 0.05), 0.0, 0.6)
	mix(voiced(1.0, [[0, 310], [0.16, 520], [0.4, 450], [1.0, 900]], [[0, 700], [0.3, 1700], [1.0, 2400]], [[0, 0], [0.03, 0.8], [0.7, 0.5], [1.0, 0]], 13.0, 0.05), 0.0, 0.35)
	mix(hiss(0.5, 700, 3000, 0.8, 1, 0, 0, true), 0.8, 0.5)
	room(0.2, 0.55); save("ghost_squeal", -20, 0.004, 0.2)

func mk_ghost_whisper() -> void: # words, almost
	begin(2.2)
	var t := 0.04
	while t < 1.85:
		var long := rng.randf_range(0.07, 0.19)
		mix(hiss(long, rng.randf_range(900, 2600), rng.randf_range(900, 3000), 3.0, 1, 0, 0, true), t, 1.0)
		if rng.randf() < 0.45: mix(hiss(0.09, 5200, 4600, 1.2, 1, 0, 0, true), t + long * 0.7, 0.45)
		t += long * 0.85 + (0.02 if rng.randf() < 0.7 else 0.16)
	room(0.12, 0.5); save("ghost_whisper", -22, 0.02, 0.2)

func mk_ghost_knock() -> void: # a knuckle on old wood
	begin(0.7)
	mix(modal(0.3, [[142, 1.0, 17], [268, 0.6, 24], [430, 0.35, 34], [905, 0.14, 60]]), 0.0, 1.0)
	mix(hiss(0.025, 1500, 700, 0.9, 1, 0.0005, 150), 0.0, 0.5)
	room(0.2, 0.6); save("ghost_knock", -18, 0.0005, 0.2)

func mk_ghost_sting() -> void: # the strings all get goosebumps at once
	begin(1.7)
	for i in 5:
		var f := hz([63, 64, 69, 70, 75][i])
		mix(reed(1.2, [[0, f * 0.97], [0.05, f], [1.2, f * 0.985]], [[0, 900], [0.05, 3000], [1.2, 900]], 0.9, [[0, 0], [0.012, 1], [0.25, 0.42], [1.2, 0]], 7.0 + i * 0.4, 0.014), 0.0, 0.3)
	mix(tone(0.9, hz(33), hz(31), [1.0, 0.6, 0.35], 0.004, 4.0), 0.0, 0.7)
	room(0.24, 0.65); save("ghost_sting", -18, 0.003, 0.3)

# ---- the tune ----
func theremin(f: float, d: float) -> PackedFloat32Array:
	return toot(d, [[0, f * 0.94], [0.12, f], [d, f]], [[0, 0], [0.1, 0.8], [d * 0.75, 0.7], [d, 0]], 5.6, 0.014)
func celesta(f: float, _d: float) -> PackedFloat32Array:
	return modal(1.1, [[f, 1.0, 4.5], [f * 2.0, 0.25, 7], [f * 4.0, 0.12, 16], [f * 6.0, 0.05, 30]])

func mk_spooky_music() -> void: # a slow waltz in A minor for somebody without feet
	begin_loop(48 * 20000); B = 0.625
	var Am := [9, 0, 4]; var Dm := [2, 5, 9]; var E7 := [4, 8, 11, 2]; var F := [5, 9, 0]; var Bb := [10, 2, 5]
	var pcs := [Am, Am, Dm, Am, F, Bb, E7, E7, Am, Am, Dm, Am, F, Bb, E7, Am]
	var roots := [33, 33, 38, 33, 41, 34, 40, 40, 33, 33, 38, 33, 41, 34, 40, 33]
	var chords := [[57,60,64],[57,60,64],[57,62,65],[57,60,64],[57,60,65],[58,62,65],[56,59,62],[56,59,62]]
	for b in 16:
		var line := [roots[b], 0, 0]
		for q in 3:
			if line[q] > 0:
				mix(string_pluck(hz(line[q] + 12), 1.2, 0.3, 2.5), (b * 3 + q) * B, 0.9, -0.1); mix(tone(1.0, hz(line[q]), hz(line[q]), [0.6, 0.4, 0.15], 0.008, 3.5), (b * 3 + q) * B, 0.5, -0.1)
			else:
				var chord: Array = chords[7] if b == 14 else (chords[0] if b == 15 else chords[b % 8])
				for i in chord.size(): mix(string_pluck(hz(chord[i]), 0.22, 0.4, 16.0), (b * 3 + q) * B + i * 0.006, 0.4, 0.3)
	layer("plucks")
	var bells := [[[0,76,1],[1,72,1],[2,69,1]], [[0,71,.5],[.5,72,2]], [[0,77,1],[1,74,1],[2,69,1]], [[0,76,2]], [[0,77,1],[1,72,1],[2,69,1]], [[0,74,1],[1,70,1],[2,74,1]], [[0,71,1],[1,68,1],[2,64,1]], [[0,68,1],[1,71,1.5]],
		[], [[1.5,84,.5],[2,81,1]], [], [[1.5,81,.5],[2,76,1]], [], [[1,82,1],[2,77,1]], [], [[1,81,1],[2,88,1]]]
	fit("spooky bells", bells, pcs); play(bells, 3, 0.3, 0.25, celesta); layer("celesta")
	var voice := [[], [], [], [], [], [], [], [], [[0,69,2],[2,72,1]], [[0,76,3]], [[0,77,1.5],[1.5,76,.5],[2,74,1]], [[0,72,3]], [[0,69,1],[1,72,1],[2,77,1]], [[0,74,3]], [[0,71,1],[1,74,1],[2,68,1]], [[0,69,2.6]]]
	fit("spooky voice", voice, pcs); play(voice, 3, 0.26, -0.25, theremin); layer("theremin")
	for b in [3, 7, 11, 15]: mix(block(0.7), (b * 3 + 2) * B, 0.18, 0.5); mix(block(0.62), (b * 3 + 2.5) * B, 0.13, 0.5)
	room(0.3, 0.7); save("spooky_music", -21)
