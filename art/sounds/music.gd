extends "res://art/sounds/gen.gd"
## The music: six loops for a very small and rather nosy orchestra. All tunes are our own.
## A tune is a list of bars, and a bar is a list of notes: [beat, note, beats long]. .67 is a swung eighth.
## SOUND_REPORT=1 prints how loud each instrument is and which notes do not fit their chord.

var B := 0.5 # seconds in a beat
var _kept := {}

func names() -> Array:
	return ["sneaky_music", "tension_music", "menu_music", "street_music", "mitten_music", "harbor_music"]

# ---- the orchestra ----
## Dry and nosy: the strongest tones sit around 480 and 1150 Hz, whatever the note.
func bassoon(f: float, d: float) -> PackedFloat32Array:
	var n := int(d * SR); var g := PackedFloat32Array(); g.resize(n); var ph := 0.0
	var loudness := PackedFloat32Array()
	for h in range(1, 15):
		var x := h * f
		loudness.append(exp(-pow((x - 480.0) / 260.0, 2.0)) + 0.4 * exp(-pow((x - 1150.0) / 330.0, 2.0)) + 0.16 / h)
	for i in n:
		var s := float(i) / SR
		ph += TAU * f * (1.0 - 0.03 * exp(-s * 55.0) + 0.005 * sin(TAU * 5.4 * s) * minf(1.0, s * 3.0)) / SR
		var v := 0.0
		for h in 14: v += loudness[h] * sin(ph * (h + 1) + h * h * 0.7)
		g[i] = v * minf(1.0, s / 0.014) * minf(1.0, (d - s) / 0.045) * (0.44 + 0.18 * exp(-s * 7.0))
	return g
func tuba(f: float, d: float) -> PackedFloat32Array:
	var n := int(d * SR); var g := PackedFloat32Array(); g.resize(n); var ph := 0.0
	for i in n:
		var s := float(i) / SR
		ph += TAU * f * (1.0 - 0.07 * exp(-s * 42.0)) / SR
		var open := exp(-s * 5.0)
		g[i] = (sin(ph) + 0.55 * sin(2.0 * ph) + 0.4 * open * sin(3.0 * ph) + 0.22 * open * sin(4.0 * ph) + 0.1 * open * sin(5.0 * ph)) * minf(1.0, s / 0.018) * minf(1.0, (d - s) / 0.05) * (0.55 + 0.45 * open)
	return g
## A trombone with a rubber plunger: wah.
func plunger(f: float, d: float, fall := 0.0) -> PackedFloat32Array:
	return reed(d, [[0, f * 0.95], [0.06, f], [d * 0.6, f], [d, f * pow(2.0, fall / 12.0)]], [[0, 480], [minf(0.16, d * 0.45), 2100], [d, 600]], 2.6, [[0, 0], [0.02, 1], [d * 0.75, 0.75], [d, 0]], 5.6, 0.007)
func xylo(f: float) -> PackedFloat32Array:
	return modal(0.34, [[f, 1.0, 13], [f * 3.0, 0.4, 30], [f * 6.1, 0.12, 60], [310, 0.2, 90]])
## A plucked string with a small wooden mallet on it.
func tiptoe(f: float) -> PackedFloat32Array:
	var g := string_pluck(f, 0.4, 0.55, 9.0); var m := modal(0.3, [[f, 0.7, 14], [f * 3.93, 0.12, 45]])
	for i in m.size(): g[i] += m[i]
	return g
func snap() -> PackedFloat32Array:
	if not _kept.has("snap"):
		var g := hiss(0.09, 2100, 1700, 3.2, 1, 0.0008, 55); var m := modal(0.06, [[1650, 0.35, 85], [2550, 0.22, 110]])
		for i in m.size(): g[i] += m[i]
		_kept["snap"] = g
	return _kept["snap"]
## Two notes very fast after each other, louder and louder.
func shake(t: float, notes: Array, count: int, step: float, amp: float, pan: float) -> void:
	for i in count: mix(xylo(hz(notes[i % notes.size()])), (t + i * step) * B, amp * (0.35 + 0.65 * i / count), pan)
func block(p := 1.0) -> PackedFloat32Array:
	return modal(0.09, [[930 * p, 1.0, 55], [1510 * p, 0.5, 75], [2700 * p, 0.2, 110]])

# ---- playing ----
func play(tune: Array, beats: int, amp: float, pan: float, how: Callable) -> void: # how(frequency, seconds)
	for bar in tune.size():
		for note: Array in tune[bar]:
			var push := (1.0 if note[0] == 0 else (0.94 if fmod(note[0], 1.0) == 0.0 else 0.82)) * [0.9, 0.97, 1.05, 1.0][bar % 4] as float
			mix(how.call(hz(note[1]), note[2] * B), (bar * beats + note[0]) * B + rng.randf_range(0.0, 0.006), amp * push, pan)
func pizz_bass(line: Array, step: float, amp: float, d := 0.42) -> void:
	for i in line.size():
		if line[i] == 0: continue
		var f := hz(line[i]); var t := i * step * B + rng.randf_range(0, 0.006); var a := amp * (1.0 if i % 2 == 0 else 0.8)
		mix(string_pluck(f, d, 0.32, 5.0), t, 0.85 * a, -0.08)
		mix(tone(d * 0.85, f, f, [0.5, 0.26, 0.12], 0.006, 7), t, 0.55 * a, -0.08)
func brushes(beats: int, amp: float, rests := []) -> void:
	for q in beats:
		if q in rests: continue
		mix(hiss(B * 0.95, 2200, 4200, 0.8, 1, 0, 0, true), q * B - 0.05, 0.1 * amp, -0.3)
		if q % 2 == 1:
			mix(hiss(0.13, 3600, 2200, 0.7, 1, 0.003, 32), q * B, 0.32 * amp, -0.3)
			mix(hiss(0.04, 5200, 5200, 0.8, 1, 0.002, 70), (q + 0.67) * B, 0.18 * amp, -0.3)

func mk_sneaky_music() -> void: # a bassoon tiptoes, a clarinet looks around the corner
	begin_loop(64 * 16000); B = 0.5
	var Dm := [2, 5, 9]; var Gm := [7, 10, 2]; var A7 := [9, 1, 4, 7]; var Bb := [10, 2, 5, 8]; var F := [5, 9, 0]; var C7 := [0, 4, 7, 10]
	var pcs := [Dm, Dm, Gm, A7, Dm, Dm, Bb, A7, F, C7, F, A7, Gm, Dm, Bb, Dm]
	pizz_bass([38,45,41,45, 38,45,36,41, 43,38,46,38, 45,40,37,40, 38,45,41,45, 38,37,36,35, 34,41,38,41, 33,0,0,0,
		41,36,45,36, 36,43,40,43, 41,45,48,45, 45,43,40,37, 43,38,46,38, 38,45,41,38, 34,41,33,37, 38,0,0,0], 1.0, 1.0)
	layer("bass")
	var hands := [[62,65,69],[62,65,69],[62,67,70],[61,64,67],[62,65,69],[62,65,69],[62,65,68],[],[60,65,69],[58,64,67],[60,65,69],[61,64,67],[62,67,70],[62,65,69],[62,65,68],[]]
	for b in range(2, 16): # the bassoon starts almost alone
		for q in [1, 3]:
			for i in hands[b].size():
				var note: int = [61, 64, 67][i] if b == 14 and q == 3 else hands[b][i]
				mix(string_pluck(hz(note), 0.16, 0.45, 20.0), (b * 4 + q) * B + i * 0.005, 0.5, 0.35)
	layer("plucks")
	var low := [[[0,50,.35],[.67,53,.25],[1,57,.35],[2,56,.35],[2.67,57,.25],[3,53,.45]], [[0,50,.35],[1.67,49,.25],[2,50,.4]],
		[[0,55,.35],[.67,58,.25],[1,62,.35],[2,61,.35],[2.67,62,.25],[3,58,.45]], [[0,57,.35],[1,55,.35],[1.67,52,.25],[2,49,.6]],
		[[0,50,.35],[.67,53,.25],[1,57,.35],[2,56,.35],[2.67,57,.25],[3,53,.45]], [[0,62,.35],[.67,60,.25],[1,57,.35],[1.67,56,.25],[2,57,.8]],
		[[0,58,.35],[.67,56,.25],[1,53,.35],[2,50,.35],[2.67,53,.25],[3,56,.45]], [[0,57,.5],[2,45,.3],[2.67,45,.2]],
		[], [], [], [], [], [], [], [[1,45,.25],[1.67,45,.2],[2,50,.35]]]
	fit("sneaky low", low, pcs)
	play(low, 4, 0.2, -0.12, bassoon)
	layer("bassoon")
	var high := [[], [[2.67,74,.25],[3,77,.35],[3.67,76,.25]], [], [[3,76,.3],[3.67,79,.3]], [], [[3,81,.25],[3.67,80,.25]], [], [],
		[[0,72,1.4],[1.67,74,.3],[2,77,1.3],[3.67,76,.3]], [[0,76,.6],[.67,79,.3],[1,76,.7],[2,72,1.0],[3,70,.9]],
		[[0,69,1.4],[1.67,72,.3],[2,77,.9],[3,81,.8]], [[0,79,.6],[.67,76,.3],[1,73,1.3],[2.67,76,.3],[3,79,.8]],
		[[0,82,1.4],[1.67,81,.3],[2,79,.6],[2.67,74,.3],[3,70,.8]], [[0,69,.6],[.67,74,.3],[1,77,1.3],[2.67,76,.3],[3,74,.8]],
		[[0,80,.6],[.67,77,.3],[1,74,.8],[2,73,.4],[2.67,76,.3],[3,79,.7]], [[0,81,.35]]]
	fit("sneaky high", high, pcs)
	play(high, 4, 0.25, 0.2, clarinet)
	layer("clarinet")
	# mallets shadow the bassoon the second time, and answer the clarinet
	for b in range(4, 7):
		for note: Array in low[b]: mix(xylo(hz(note[1] + 24)), (b * 4 + note[0]) * B, 0.2, 0.4)
	play([[], [], [], [], [], [], [], [[1,81,0],[1.33,79,0],[1.67,76,0]], [], [[3.33,84,0]], [], [[2,69,0],[2.33,73,0]], [], [[2,81,0],[2.33,86,0]], [], [[3,86,0],[3.33,81,0]]], 4, 0.3, 0.4, func(f, _d): return xylo(f))
	layer("mallets")
	shake(47.0, [81, 82], 8, 0.125, 0.22, 0.4)
	mix(plunger(hz(56), 0.62, -3.0), 30.0 * B, 0.2, -0.35) # waah: nobody there
	layer("jokes")
	brushes(64, 1.0, range(0, 16) + [29, 30, 31, 61, 62, 63])
	for b in 16:
		for q in ([1, 3] if b >= 8 and b < 15 else [3]):
			if b != 15: mix(snap(), (b * 4 + q) * B, 0.6 if b < 8 else 0.75, 0.5)
	for t in [28.0 + 3.0, 28.0 + 3.33, 60.0 + 3.67]: mix(block(1.0 if t < 31.2 else 1.25), t * B, 0.35, -0.4) # knock knock
	layer("snaps")
	room(0.26, 0.62); save("sneaky_music", -20)

func mk_tension_music() -> void: # slippers coming down the stairs
	begin_loop(64 * 12800); B = 0.4
	var Dm := [2, 5, 9]; var Gm := [7, 10, 2]; var Bb := [10, 2, 5, 8]; var A := [9, 1, 4, 7, 10]
	var pcs := [Dm, Dm, Gm, Dm, Bb, A, Dm, A, Gm, Gm, Dm, Dm, Bb, Bb, A, A]
	var root := [38, 38, 43, 38, 34, 33, 38, 33, 43, 43, 38, 38, 34, 34, 33, 33]
	var line := []
	for b in 16:
		for q in 8: line.append(root[b] + [0, 12, 7, 12, 0, 12, 7, 1 if b % 2 == 1 and b < 14 else 12][q])
	pizz_bass(line, 0.5, 0.7, 0.22)
	for b in 16:
		for q in [0, 2]: mix(tuba(hz(root[b] + (7 if q == 2 and b % 2 == 0 else 0)), 0.3), (b * 4 + q) * B, 0.24, -0.1)
	layer("bass")
	for h in 32: # heartbeat: lub-dub
		for p in [[0.0, 1.0], [0.2, 0.65]]: mix(tone(0.18, 105, 52, [1.0, 0.45, 0.15], 0.004, 16), h * 2 * B + p[0], 0.5 * p[1])
	layer("heartbeat")
	var run := [[[0,74,0],[.5,77,0],[1,81,0],[1.5,77,0],[2,80,0],[2.5,81,0],[3,77,0]], [[0,74,0],[.5,77,0],[1,81,0],[1.5,86,0],[2,81,0],[3,77,0],[3.5,78,0]],
		[[0,79,0],[.5,82,0],[1,86,0],[1.5,82,0],[2,85,0],[2.5,86,0],[3,82,0]], [[0,81,0],[.5,77,0],[1,74,0],[2,81,0],[2.5,80,0],[3,81,0]],
		[[0,80,0],[.5,77,0],[1,74,0],[1.5,77,0],[2,80,0],[2.5,82,0],[3,80,0]], [[0,79,0],[.5,76,0],[1,73,0],[1.5,76,0],[2,79,0],[2.5,82,0],[3,79,0]],
		[[0,77,0],[.5,74,0],[1,69,0],[1.5,74,0],[2,77,0],[3,81,0]], [[0,73,0],[1,76,0],[2,79,0],[2.5,81,0],[3,85,0]],
		[], [[3,79,0],[3.25,82,0],[3.5,86,0]], [], [[3,77,0],[3.25,81,0],[3.5,86,0]], [[0,80,0],[1,82,0],[2,80,0],[3,77,0]], [[0,74,0],[1,77,0],[2,80,0],[3,82,0]],
		[[0,81,0]], [[0,69,0],[.5,73,0],[1,76,0],[1.5,79,0],[2,81,0],[2.25,82,0],[2.5,81,0],[2.75,82,0],[3,85,0]]]
	fit("tension run", run, pcs)
	play(run, 4, 0.5, 0.25, func(f, _d): return xylo(f))
	play(run, 4, 0.5, 0.25, func(f, _d): return string_pluck(f, 0.25, 0.5, 11.0))
	layer("mallets")
	var chase := [[], [], [], [], [], [], [], [],
		[[0,55,.8],[1,58,.8],[2,62,1.3],[3.5,61,.4]], [[0,62,.8],[1,58,.8],[2,55,.9]], [[0,53,.8],[1,57,.8],[2,62,1.3],[3.5,61,.4]], [[0,62,.8],[1,57,.8],[2,53,.9]],
		[[0,56,.4],[.5,58,.4],[1,62,.8],[2,65,.8],[3,62,.8]], [[0,58,.4],[.5,62,.4],[1,65,.8],[2,68,.8],[3,65,.8]], [[0,64,.8],[1,61,.8],[2,57,1.6]], [[0,45,.35],[1,45,.35],[2,45,.35]]]
	fit("tension chase", chase, pcs)
	play(chase, 4, 0.27, -0.2, bassoon)
	layer("bassoon")
	var squeal := [[[3.5,86,.3]], [], [[3.5,91,.3]], [], [], [], [], [], [[1.5,86,.2],[3.5,86,.2]], [[1.5,86,.2]], [[1.5,86,.2],[3.5,86,.2]], [[1.5,86,.2]],
		[[0,80,.4],[.5,82,.4],[1,80,.4],[1.5,77,.4],[2,80,.4],[2.5,82,.4],[3,80,.4],[3.5,77,.4]], [[0,74,.4],[.5,77,.4],[1,74,.4],[1.5,70,.4],[2,74,.4],[2.5,77,.4],[3,80,.4],[3.5,82,.4]],
		[[0,81,1.7],[2,79,.4],[2.5,76,.4],[3,73,.4],[3.5,76,.4]], []]
	fit("tension squeal", squeal, pcs)
	play(squeal, 4, 0.23, 0.1, clarinet)
	layer("clarinet")
	for t in [15.0, 31.0]: mix(plunger(hz(69 if t < 20.0 else 61), 0.34, -5.0), t * B, 0.24, -0.35) # whoops
	mix(hiss(0.9, 6800, 4800, 0.7, 1, 0.002, 5), 0.0, 0.3, 0.3); mix(hiss(0.9, 6800, 4800, 0.7, 1, 0.002, 5), 32 * B, 0.3, 0.3) # cymbal
	for q in 64:
		mix(block(1.0 if q % 2 == 0 else 0.8), q * B, 0.16, 0.45) # clock
		mix(hiss(0.05, 4200, 3200, 0.8, 1, 0.002, 70), (q + 0.5) * B, 0.4, -0.35)
		if q % 2 == 1 and q > 15: mix(hiss(0.1, 3000, 1900, 0.7, 1, 0.002, 38), q * B, 0.6, -0.2)
	for i in 8: mix(hiss(0.05, 3000, 2000, 0.7, 1, 0.002, 60), (62.0 + i * 0.25) * B, 0.25 + 0.07 * i, -0.2) # drum roll into the start
	layer("drums")
	room(0.18, 0.55); save("tension_music", -19)

func mk_menu_music() -> void: # a strut: tuba, ukulele, and a clarinet that thinks it is famous
	begin_loop(64 * 17000); B = 17000.0 / 32000.0
	var F := [5, 9, 0]; var D7 := [2, 6, 9, 0]; var G7 := [7, 11, 2, 5]; var C7 := [0, 4, 7, 10]; var Bb := [10, 2, 5]; var Bd := [11, 2, 5, 8]
	var pcs := [F, D7, G7, C7, F, D7, G7 + C7, F, Bb, Bd, F, D7, G7, C7, F, C7]
	var oom := [[41,36],[38,45],[43,38],[36,43],[41,36],[38,42],[43,36],[41,36],[34,41],[35,41],[36,41],[38,42],[43,38],[36,40],[41,36],[]]
	for b in 16:
		for k in oom[b].size():
			mix(tuba(hz(oom[b][k]), 0.42), (b * 4 + k * 2) * B, 0.34, -0.1); mix(string_pluck(hz(oom[b][k]), 0.5, 0.3, 4.0), (b * 4 + k * 2) * B, 0.4, -0.1)
	play([[], [], [], [[3,38,.3],[3.67,40,.3]], [], [], [], [[3,38,.3],[3.67,36,.3]], [], [], [], [], [], [[3,38,.3],[3.67,40,.3]], [], [[0,36,.5],[1,40,.5],[2,43,.5],[3,46,.5]]], 4, 0.32, -0.1, tuba)
	layer("tuba")
	var uke := [[65,69,72],[66,69,72],[65,67,71],[64,67,70],[65,69,72],[66,69,72],[65,67,71],[65,69,72],[65,70,74],[65,68,71],[65,69,72],[66,69,72],[65,67,71],[64,67,70],[65,69,72],[]]
	for b in 16:
		for q: float in [1.0, 1.67, 3.0]:
			for i in uke[b].size():
				var note: int = [64, 67, 70][i] if b == 6 and q == 3.0 else uke[b][i]
				mix(string_pluck(hz(note), 0.26, 0.6, 14.0), (b * 4 + q) * B + (i if q != 1.67 else 2 - i) * 0.011, 0.36 if q == 1.67 else 0.66, 0.38)
	layer("ukulele")
	var lead := [[[0,72,.6],[.67,69,.3],[1,72,.9],[2,77,.6],[2.67,76,.3],[3,72,.8]], [[0,74,1.4],[1.67,72,.3],[2,69,.6],[2.67,66,.3],[3,69,.8]],
		[[0,71,.6],[.67,74,.3],[1,77,.9],[2,74,.6],[2.67,71,.3],[3,67,.8]], [[0,70,1.1]],
		[[0,72,.6],[.67,69,.3],[1,72,.9],[2,81,.6],[2.67,79,.3],[3,77,.8]], [[0,78,1.4],[1.67,74,.3],[2,72,.6],[2.67,69,.3],[3,66,.8]],
		[[0,67,.6],[.67,71,.3],[1,74,.6],[1.67,77,.3],[2,76,.6],[2.67,72,.3],[3,70,.8]], [[0,69,.9],[1.67,65,.3],[2,65,.6]],
		[], [], [], [], [[0,74,.6],[.67,71,.3],[1,74,.6],[1.67,77,.3],[2,79,.9],[3,77,.8]], [[0,76,.6],[.67,72,.3],[1,76,.6],[1.67,79,.3],[2,82,.9],[3,79,.8]],
		[[0,81,.6],[.67,77,.3],[1,72,.6],[2,69,.4],[3,65,.4]], []]
	fit("menu lead", lead, pcs)
	play(lead, 4, 0.27, 0.12, clarinet)
	layer("clarinet")
	var slide := [[], [], [], [[1.67,58,.3],[2,60,.5],[2.67,58,.3],[3,55,.8]], [], [], [], [[3,57,.3],[3.67,60,.3]],
		[[0,58,.6],[.67,62,.3],[1,65,1.7],[3,62,.8]], [[0,59,.6],[.67,62,.3],[1,65,1.7],[3,68,.8]],
		[[0,69,1.5],[1.67,67,.3],[2,65,.6],[2.67,60,.3],[3,57,.8]], [[0,54,.6],[.67,57,.3],[1,60,.9],[2,62,1.8]], [], [], [], []]
	fit("menu trombone", slide, pcs)
	play(slide, 4, 0.21, -0.25, plunger)
	layer("trombone")
	play([[], [], [], [], [], [], [], [[1,89,0],[1.33,84,0]], [[2,82,0],[2.33,86,0],[2.67,89,0]], [[2,83,0],[2.33,86,0],[2.67,89,0]], [], [[2.67,84,0],[3,81,0],[3.33,78,0]], [], [], [[1.67,84,0],[2.67,81,0],[3.67,77,0]],
		[[.67,76,0],[1.67,79,0],[2.67,82,0],[3.33,84,0],[3.67,88,0]]], 4, 0.3, 0.42, func(f, _d): return xylo(f))
	layer("mallets")
	shake(46.5, [78, 81], 9, 0.167, 0.24, 0.42)
	brushes(64, 1.1, range(32, 40) + [61, 62, 63])
	for t in [0.0, 32.0, 48.0]: mix(hiss(0.8, 6800, 4800, 0.7, 1, 0.002, 6), t * B, 0.2, 0.3) # cymbal
	for q in 60:
		if q % 2 == 1: mix(snap(), q * B, 0.8, 0.5)
	for t in [15.67, 31.67, 63.0, 63.67]: mix(block(1.2), t * B, 0.35, -0.45)
	layer("snaps")
	room(0.26, 0.62); save("menu_music", -20)

func mk_street_music() -> void: # somebody walks home whistling, with the hands in the pockets
	begin_loop(48 * 24000); B = 0.75
	var Fm := [5, 9, 0, 4]; var Dm := [2, 5, 9, 0]; var Gm := [7, 10, 2, 5]; var C7 := [0, 4, 7, 10]; var Am := [9, 0, 4, 7]; var Bb := [10, 2, 5, 9]
	var pcs := [Fm, Dm, Gm, C7, Am, Dm, Gm, C7, Bb, Am, Gm, C7]
	pizz_bass([41,0,48,45, 38,0,45,41, 43,0,38,46, 36,0,43,40, 45,0,40,43, 38,0,45,41, 43,0,38,41, 36,43,40,36, 34,0,41,38, 45,0,40,43, 43,0,38,41, 36,40,43,40], 1.0, 0.8, 0.9)
	layer("bass")
	var soft := [[60,64,69],[60,65,69],[58,62,65],[58,64,67],[60,64,67],[60,65,69],[58,62,65],[58,64,67],[62,65,69],[60,64,67],[58,62,65],[58,64,67]]
	for b in 12:
		for i in 3: mix(vibes(hz(soft[b][i]), 2.6, 1.5), (b * 4 + 1.0 + i * 0.03) * B, 0.11, -0.4)
		for i in 2: mix(string_pluck(hz(soft[b][i + 1]), 0.5, 0.35, 8.0), (b * 4 + 3.0 + i * 0.02) * B, 0.24, 0.35)
	layer("chords")
	var tune := [[[0,72,1.4],[1.5,69,.5],[2,76,1.8]], [[0,74,1.4],[1.5,72,.5],[2,69,1.8]], [[0,70,1.4],[1.5,74,.5],[2,77,1.4],[3.5,74,.5]], [[0,76,1.9],[2,72,.9],[3,70,.9]],
		[[0,72,1.4],[1.5,76,.5],[2,79,1.8]], [[0,77,1.4],[1.5,74,.5],[2,69,1.8]], [[0,70,.9],[1,74,.9],[2,77,.9],[3,79,.9]], [[0,76,2.8]],
		[[0,74,1.4],[1.5,77,.5],[2,81,1.8]], [[0,79,1.4],[1.5,76,.5],[2,72,1.8]], [[0,74,.9],[1,70,.9],[2,67,1.4],[3.5,70,.5]], [[0,72,1.9],[2,64,.9],[3,67,.9]]]
	fit("street tune", tune, pcs)
	play(tune.slice(0, 4), 4, 0.2, 0.1, clarinet)
	layer("clarinet")
	var answer := [[], [], [], []]; answer.append_array(tune.slice(4, 8)); play(answer, 4, 0.4, 0.2, func(f, _d): return vibes(f, 2.6, 1.6))
	layer("vibes")
	var home := [[], [], [], [], [], [], [], [[2.67,79,.3],[3,81,.3],[3.5,79,.45]]]; home.append_array(tune.slice(8, 12))
	play(home, 4, 0.12, -0.15, func(f, d): return toot(d, [[0, f * 1.88], [0.07, f * 2.0], [d, f * 1.995]], [[0, 0], [0.05, 1], [maxf(0.06, d - 0.09), 0.8], [d, 0]], 5.5, 0.008))
	layer("whistle")
	play([[], [[3,53,.5]], [], [[3.33,48,.25],[3.67,52,.25]], [], [[3,57,.4],[3.5,53,.4]], [], [[1,48,.3],[1.5,48,.3]], [[3,58,.5]], [[3,57,.5]], [], [[1,55,.3],[1.5,52,.3]]], 4, 0.17, -0.3, bassoon)
	layer("bassoon")
	for q in 48:
		mix(hiss(0.06, 1500, 900, 0.9, 1, 0.004, 55), (q + 0.02) * B, 0.8, 0.12 if q % 2 == 0 else -0.12) # his shoes
		if q % 4 == 3: mix(snap(), q * B, 0.45, 0.5)
	for t in [[14.0, 392.0], [15.0, 392.0], [38.0, 392.0]]: # an owl with an opinion
		mix(toot(0.5, [[0, t[1] * 0.93], [0.12, t[1]], [0.5, t[1] * 0.9]], [[0, 0], [0.1, 1], [0.35, 0.7], [0.5, 0]]), t[0] * B + 0.2, 0.09, 0.75)
	layer("steps")
	room(0.4, 0.74); save("street_music", -23)

func mk_mitten_music() -> void: # a music box waltz for people in thick socks
	begin_loop(72 * 14500); B = 14500.0 / 32000.0
	var C := [0, 4, 7]; var Am := [9, 0, 4]; var F := [5, 9, 0]; var G7 := [7, 11, 2, 5]; var Dm := [2, 5, 9]; var E7 := [4, 8, 11, 2]; var Fm := [5, 8, 0]; var C7 := [0, 4, 7, 10]; var D7 := [2, 6, 9, 0]
	var pcs := [C, Am, F, G7, C, Am, Dm, G7, C, E7, F, Fm, C, G7, C, C7, F, F, C, C, D7, D7, G7, G7]
	var root := [48, 45, 41, 43, 48, 45, 38, 43, 48, 40, 41, 41, 43, 43, 48, 46, 41, 45, 43, 40, 38, 42, 43, 43]
	var hands := [[64,67],[60,64],[60,65],[59,65],[64,67],[60,64],[57,65],[59,65],[64,67],[59,62],[60,65],[60,65],[60,64],[59,65],[60,64],[60,64],[60,65],[60,65],[60,64],[60,64],[60,66],[60,66],[59,65],[59,65]]
	for b in 24:
		mix(tuba(hz(root[b]), 0.4), b * 3 * B, 0.24, -0.12); mix(string_pluck(hz(root[b]), 1.1, 0.35, 5.0), b * 3 * B, 0.6, -0.12)
		if b == 23: continue
		for k in 2:
			for i in 2: mix(string_pluck(hz(hands[b][i]), 0.45, 0.45, 10.0), (b * 3 + k + 1) * B + i * 0.008, 0.46, 0.32 if i == 0 else -0.35)
	layer("oompah")
	var tune := [[[0,79,1],[1,76,1],[2,79,1]], [[0,81,2],[2,76,1]], [[0,77,1],[1,81,1],[2,77,1]], [[0,74,2]], [[0,76,1],[1,79,1],[2,84,1]], [[0,81,2],[2,84,1]], [[0,77,1],[1,74,1],[2,69,1]], [[0,71,1],[1,74,1],[2,77,1]],
		[[0,79,1],[1,76,1],[2,79,1]], [[0,80,2],[2,76,1]], [[0,81,1],[1,84,1],[2,81,1]], [[0,80,2],[2,77,1]], [[0,79,1],[1,84,1],[2,76,1]], [[0,74,1],[1,77,1],[2,71,1]], [[0,72,2]], [[1,70,1],[2,76,1]]]
	fit("mitten tune", tune, pcs)
	play(tune, 3, 0.3, 0.12, func(f, _d): return bell(f, 1.8, 3.6))
	play(tune, 3, 0.06, -0.3, func(f, _d): return bell(f * 2.0, 0.9, 6.5))
	layer("music box")
	var second := [[[0,69,1.9],[2,72,.9]], [[0,77,2.6]], [[0,76,1.9],[2,72,.9]], [[0,67,2.6]], [[0,69,1.9],[2,74,.9]], [[0,78,1.9],[2,72,.9]], [[0,71,.9],[1,74,.9],[2,77,.9]], [[0,83,.9]]]
	var bars := []; bars.resize(16); bars.fill([]); bars.append_array(second)
	fit("mitten clarinet", bars, pcs)
	play(bars, 3, 0.23, 0.15, clarinet)
	layer("clarinet")
	# the bassoon has the hiccups
	play([[], [], [], [[1,55,.3],[2,43,.35]], [], [], [], [], [], [], [], [], [], [], [[1,60,.3],[2,48,.35]], [], [], [[1,53,.3],[2,57,.3]], [], [[1,52,.3],[2,55,.3]], [], [], [], [[1,55,.25],[1.5,53,.25],[2,43,.4]]], 3, 0.22, -0.25, bassoon)
	layer("bassoon")
	for b in 24: # louder in the second half
		for k in 6: mix(hiss(0.07, 7200, 6400, 3.0, 1, 0.002, 55), (b * 3 + k * 0.5) * B, (0.34 if k % 2 == 0 else 0.17) * (0.6 if b < 8 else 1.1), 0.5)
		if b % 4 == 3: mix(block(1.1), (b * 3 + 2) * B, 0.22, -0.4)
	layer("sleigh bells")
	room(0.26, 0.7); save("mitten_music", -20)

## A squeezebox: two reeds that do not quite agree, and a hand that leans on the bellows.
func squeezebox(f: float, d: float) -> PackedFloat32Array:
	var n := int(d * SR); var g := PackedFloat32Array(); g.resize(n); var one := 0.0; var two := 0.0
	for i in n:
		var s := float(i) / SR
		one += TAU * f * 0.9975 / SR; two += TAU * f * 1.0035 / SR
		var v := 0.0
		for h: Array in [[1, 0.5], [2, 0.42], [3, 0.3], [4, 0.16], [5, 0.12], [7, 0.05]]: v += h[1] * (sin(one * h[0]) + sin(two * h[0] + 0.6))
		g[i] = v * minf(1.0, s / 0.03) * minf(1.0, (d - s) / 0.05) * (0.42 + 0.1 * sin(PI * s / d))
	return g
func mk_harbor_music() -> void: # a shanty that has been to sea and did not like it
	begin_loop(96 * 11600); B = 11600.0 / 32000.0
	var Dm := [2, 5, 9]; var C := [0, 4, 7]; var F := [5, 9, 0]; var Gm := [7, 10, 2]; var A7 := [9, 1, 4, 7]; var Bb := [10, 2, 5]
	var pcs := [Dm, Dm, C, C, Dm, F, A7, Dm, Dm, Dm, C, C, Bb, A7, Dm, Dm, F, F, C, C, Gm, Dm, A7, A7, F, C, Bb, F, Gm, A7, Dm, Dm]
	var root := [38, 45, 36, 43, 38, 41, 45, 38, 38, 45, 36, 43, 34, 33, 38, 38, 41, 48, 36, 43, 43, 38, 45, 33, 41, 36, 34, 41, 43, 33, 38, 38]
	for b in 32:
		mix(tuba(hz(root[b]), 0.36), b * 3 * B, 0.27, -0.1); mix(string_pluck(hz(root[b]), 0.9, 0.35, 5.0), b * 3 * B, 0.5, -0.1)
		if b == 31: continue
		var hand := []
		for pitch: int in range(57, 69):
			if pitch % 12 in pcs[b]: hand.append(pitch)
		for i in mini(2, hand.size()): mix(squeezebox(hz(hand[i]), 0.2), (b * 3 + 2) * B + i * 0.006, 0.13, 0.35)
	layer("oompah")
	var tune := [[[0,69,1.8],[2,74,.8]], [[0,74,1.8],[2,77,.8]], [[0,76,.9],[1,74,.9],[2,72,.8]], [[0,67,2.4]], [[0,69,1.8],[2,74,.8]], [[0,77,.9],[1,81,.9],[2,77,.8]], [[0,76,.9],[1,73,.9],[2,76,.8]], [[0,74,2.4]],
		[[0,81,1.8],[2,81,.8]], [[0,77,.9],[1,81,.9],[2,77,.8]], [[0,79,1.8],[2,76,.8]], [[0,72,2.4]], [[0,74,.9],[1,77,.9],[2,82,.8]], [[0,81,.9],[1,79,.9],[2,76,.8]], [[0,74,2.6]], [[1,69,.7],[2,74,.8]]]
	fit("harbor tune", tune, pcs)
	play(tune, 3, 0.15, 0.1, squeezebox)
	layer("squeezebox")
	var home := []; home.resize(16); home.fill([])
	home.append_array([[[0,72,1.8],[2,77,.8]], [[0,81,2.4]], [[0,79,1.8],[2,76,.8]], [[0,72,2.4]], [[0,74,.9],[1,79,.9],[2,82,.8]], [[0,81,.9],[1,77,.9],[2,74,.8]], [[0,73,1.8],[2,76,.8]], [[0,69,1.6],[2,69,.8]],
		[[0,77,1.8],[2,81,.8]], [[0,79,.9],[1,76,.9],[2,72,.8]], [[0,74,1.8],[2,70,.8]], [[0,72,2.4]], [[0,82,.9],[1,79,.9],[2,74,.8]], [[0,76,.9],[1,73,.9],[2,69,.8]], [[0,74,2.6]], []])
	fit("harbor answer", home, pcs)
	play(home, 3, 0.12, -0.12, func(f, d): return toot(d, [[0, f * 0.95], [0.07, f], [d, f]], [[0, 0], [0.05, 1], [maxf(0.06, d - 0.09), 0.8], [d, 0]], 5.5, 0.008))
	play(home, 3, 0.16, 0.1, clarinet)
	layer("whistle")
	play([[], [], [], [[1,55,.35],[2,48,.35]], [], [], [], [[1,57,.35],[2,50,.35]], [], [], [], [[1,55,.35],[2,48,.35]], [], [], [[2,50,.35]], [], [], [[1,53,.35],[2,57,.35]], [], [[1,52,.35],[2,55,.35]], [], [], [], [[1,57,.3],[2,45,.5]], [], [], [], [[1,53,.35],[2,57,.35]], [], [], [[2,45,.3]], [[0,50,.4],[1,45,.4],[2,38,.6]]], 3, 0.22, -0.3, bassoon)
	layer("bassoon")
	for b in 32: # boots on a deck
		mix(block(0.55), b * 3 * B, 0.3, -0.35)
		if b >= 8: mix(hiss(0.07, 3000, 1900, 0.8, 1, 0.002, 45), (b * 3 + 2) * B, 0.4, 0.4)
	for t in [45.0, 46.0]: mix(bell(hz(81), 1.4, 3.0), t * B, 0.16, 0.6) # somebody's ship bell
	layer("deck")
	room(0.3, 0.7); save("harbor_music", -21)
