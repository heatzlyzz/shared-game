extends "res://art/sounds/gen.gd"
## The funny half of the sounds: nonsense voices, snores and slapstick.
## Every sound is a family: name_1, name_2 and so on. SoundBox picks one of them.

func names() -> Array:
	return ["voices", "snores", "pops", "balloon_rubs", "slides", "boings", "bonks", "wrongs", "fanfares", "honks", "sniffs", "tiptoes"]

# ---- voices ----
# A word is [letters, seconds for its vowels, pitch in half steps, pitch at its end].
# ~ is a sigh. Every letter is one mouth shape: three resonances, how much voice, how much breath, seconds.
const VOWELS := {"a": [730, 1150, 2440], "e": [530, 1800, 2480], "i": [290, 2250, 3000], "o": [520, 860, 2410], "u": [320, 800, 2240], "@": [480, 1300, 2400], "A": [680, 1650, 2450], "~": [620, 1250, 2400, 0.3, 0.9, 0.0]}
const SHAPES := {
	"m": [250, 1000, 2200, 0.4, 0.0, 0.075], "n": [260, 1600, 2500, 0.4, 0.0, 0.06], "l": [360, 1150, 2600, 0.6, 0.0, 0.05],
	"w": [300, 650, 2200, 0.55, 0.0, 0.05], "y": [280, 2200, 2900, 0.55, 0.0, 0.05], "r": [420, 1250, 1650, 0.6, 0.0, 0.06],
	"b": [250, 800, 2200, 0.05, 0.0, 0.05], "d": [250, 1700, 2600, 0.05, 0.0, 0.045], "g": [250, 2000, 2400, 0.05, 0.0, 0.05],
	"k": [400, 1900, 2500, 0.0, 0.5, 0.05], "h": [520, 1300, 2500, 0.0, 0.9, 0.08], "f": [900, 2600, 4200, 0.0, 0.5, 0.12],
	"s": [1700, 3300, 4800, 0.0, 0.5, 0.09], "B": [420, 900, 2100, 0.8, 0.3, 0.34], " ": [500, 1300, 2400, 0.0, 0.0, 0.09]}

## B is a flapping lip, a space is a short rest.
func speak(words: Array, base: float, throat: float, tremble: float, speed := 1.0, swing := 1.0, breath := 0.06) -> PackedFloat32Array:
	var parts := [] # end time, mouth shape, pitch at start, pitch at end, is a flap
	var at := 0.0
	for word: Array in words:
		var vowels := 0
		for letter: String in word[0]: vowels += int(VOWELS.has(letter))
		var half: float = word[2]
		for letter: String in word[0]:
			var is_vowel := VOWELS.has(letter)
			var s: Array = (VOWELS[letter] + [1.0, 0.0, 0.0]).slice(0, 6) if is_vowel else SHAPES[letter]
			at += (float(word[1]) / vowels if is_vowel else float(s[5])) / speed
			var stop: float = (word[3] if word.size() > 3 else word[2]) if is_vowel else half
			parts.append([at, s, half * swing, stop * swing, letter == "B"])
			half = stop
	var n := int((at + 0.09) * SR); var g := PackedFloat32Array(); g.resize(n)
	var f1 := [500.0, 1300.0, 2400.0]; var c := [0.0, 0.0, 0.0]; var a := [0.0, 0.0, 0.0]; var b := [0.0, 0.0, 0.0]
	var gains := [1.0, 0.95, 0.6]; var widths := [95.0, 130.0, 190.0]; var k := [0.1, 0.1, 0.1]
	var voice := 0.0; var air := 0.0; var pitch: float = parts[0][2]; var ph := 0.0; var soft := 0.0; var drift := 0.0; var f := base
	var p := 0; var began := 0.0; var flap := 1.0; var cycle := 0; var last: float = parts[-2][0] if parts.size() > 1 else 0.0
	for i in n:
		var t := float(i) / SR
		while p < parts.size() and t >= parts[p][0]:
			began = parts[p][0]; p += 1
		if i % 8 == 0:
			var is_over := p >= parts.size()
			var part: Array = parts[mini(p, parts.size() - 1)]
			var s: Array = part[1]
			for j in 3:
				f1[j] = lerpf(f1[j], float(s[j]) * throat, 0.011)
				c[j] = tan(PI * minf(f1[j], 7000.0) / SR); k[j] = widths[j] / f1[j]
			var u := 1.0 if is_over else (t - began) / (float(part[0]) - began)
			# a push at the start of every vowel, and the last one dies away
			var push := (1.12 - 0.4 * u) if float(s[3]) >= 1.0 else 1.0
			if t > last: push *= 1.0 - 0.75 * smoothstep(0.35, 1.0, u)
			voice = lerpf(voice, 0.0 if is_over else float(s[3]) * push, 0.018)
			var puff := float(s[4]) * (1.0 - 0.8 * u if float(s[4]) >= 0.9 else 1.0)
			if u > 0.7 and s[3] == 0.05: puff = 1.3 # lips or tongue let go
			air = lerpf(air, 0.0 if is_over else puff + breath * float(s[3]), 0.03)
			pitch = lerpf(pitch, lerpf(part[2], part[3], u), 0.012)
			drift = lerpf(drift, rng.randf_range(-1, 1), 0.02)
			f = base * pow(2.0, (pitch + drift * 1.6 + tremble * sin(TAU * 5.6 * t)) / 12.0)
			flap = lerpf(flap, 0.12 if part[4] and not is_over and fmod((t - began) * 23.0, 1.0) > 0.5 else 1.0, 0.08)
		var dt := f / SR
		ph += dt
		if ph >= 1.0: ph -= 1.0; cycle += 1
		var v := 2.0 * ph - 1.0
		if ph < dt: var u := ph / dt; v -= u + u - u * u - 1.0
		elif ph > 1.0 - dt: var u := (ph - 1.0) / dt; v -= u * u + u + u + 1.0
		soft += 0.24 * (v - soft)
		# deep down an old voice creaks: every other beat is weak
		var creak := 1.0 - 0.6 * clampf((-pitch - 2.0) / 4.0, 0.0, 1.0) * float(cycle % 2)
		var x := soft * voice * flap * creak + rng.randf_range(-0.5, 0.5) * air
		var out := 0.0
		for j in 3:
			var cj: float = c[j]; var kj: float = k[j]
			var v3: float = x - b[j]
			var v1: float = (a[j] + cj * v3) / (1.0 + cj * (cj + kj)); var v2: float = b[j] + cj * v1
			a[j] = 2.0 * v1 - a[j]; b[j] = 2.0 * v2 - b[j]
			out += v1 * kj * gains[j]
		g[i] = out + soft * voice * 0.05
	return tail(g, 0.03)

const TALK := {
	"grandpa": {
		"sleepy": [
			[["mnyam", .15, 0], ["nyam", .17, -1], ["nyam", .24, -2, -4], ["  h~", .5, -4, -8]],
			[["hmmmm", .01, -1], ["blo", .17, 2], ["da", .1, 0], ["shlu", .15, 1], ["f@n", .36, -2, -6]],
			[["hwao", .85, 8, -5], ["mnyam", .15, -4], ["yam", .26, -5, -7]]],
		"dreaming": [
			[["lo", .16, 0], ["la", .13, 4], ["li", .17, 7], ["lum", .3, 4, 2], [" hi", .06, 6], ["hi", .06, 5], ["hi", .06, 4], ["hi", .1, 3]],
			[["bu", .12, 2], ["bi", .09, 5], ["no", .22, 3, 0], [" mo", .13, 2], ["na", .1, 3], ["bi", .12, 5], ["nooo", .42, 2, -4]],
			[["mi", .13, 5], ["mi", .13, 5], ["mo", .22, 2], ["w@", .1, 0], ["bl@", .1, 1], ["dam", .3, -1, -4], ["B", .1, -4]]],
		"surprised": [
			[["hwa", .15, 0, 9], ["wa", .1, 9], ["wo", .38, 11, 1]],
			[["A", .1, 6], [" wu", .09, 4], ["bi", .07, 6], ["di", .07, 8], ["wa", .32, 7, 14]],
			[["oi", .2, 9, 5], ["yoi", .18, 8, 4], ["yoi", .4, 10, -2]]],
		"angry": [
			[["hmmmf", .01, 1], [" ga", .08, 3], ["da", .08, 2], ["ba", .08, 3], ["gra", .15, 6], ["sak", .2, 7, 0]],
			[["ra", .1, 5], ["ba", .07, 3], ["da", .07, 4], ["ba", .07, 3], ["da", .1, 6], ["bA", .28, 8, 1], ["hmmf", .01, -2]],
			[["no", .09, 4], ["no", .09, 4], ["no", .17, 7, 3], [" ni", .07, 5], ["ga", .1, 4], ["du", .12, 2], ["B", .1, 1]]],
		"huh": [
			[["h@n", .3, -2, 10]],
			[["hA", .1, 1], [" hwA", .34, 2, 13]]]},
	"grandma": {
		"sleepy": [
			[["mmm", .01, 2], ["mi", .12, 3], ["mi", .12, 1], ["mu", .3, -1, -3], ["  h~", .45, 0, -6]],
			[["shu", .13, 0], ["shu", .13, 2], ["la", .15, 4], ["nyum", .16, 1], ["nyum", .3, -1, -4]],
			[["h~", .2, 2, 5], ["ao", .7, 9, -4], ["wi", .1, -2], ["bi", .24, -1, -5]]],
		"dreaming": [
			[["du", .13, 0], ["di", .13, 4], ["du", .13, 7], ["di", .13, 4], ["du", .13, 9], ["di", .3, 7, 5], [" hu", .06, 9], ["hu", .06, 8], ["hu", .1, 6]],
			[["o", .16, 5], ["no", .1, 3], ["no", .22, 6, 2], [" lu", .1, 2], ["li", .1, 4], ["bu", .1, 2], ["da", .28, 5, -1]],
			[["wi", .1, 7], ["wi", .1, 7], ["wo", .2, 3], ["mya", .13, 4], ["mya", .13, 2], ["mum", .28, 0, -3]]],
		"surprised": [
			[["u", .1, 3], ["hu", .1, 7], ["hu", .4, 12, 5]],
			[["i", .28, 3, 14], [" wa", .08, 9], ["da", .08, 8], ["da", .2, 10, 4]],
			[["mamma", .24, 5], ["mi", .2, 9, 11], ["lo", .34, 8, -1]]],
		"angry": [
			[["di", .07, 6], ["di", .07, 6], ["di", .16, 8, 5], [" wa", .08, 3], ["ga", .08, 4], ["ga", .08, 5], ["ni", .28, 8, 1]],
			[["hmmmf", .01, 3], [" o", .13, 6], ["yA", .1, 4], ["yA", .1, 5], ["yA", .1, 6], ["yak", .26, 9, 2]],
			[["shu", .1, 5], ["shu", .1, 6], ["shu", .1, 7], ["ba", .08, 4], ["da", .08, 5], ["ga", .08, 6], ["da", .3, 9, 0]]],
		"huh": [
			[["hu", .3, 1, 12]],
			[["hm", .01, 0], ["hA", .11, 6, 3], [" hA", .3, 4, 13]]]}}

func mk_voices() -> void:
	for who: String in TALK:
		for mood: String in TALK[who]:
			for take in TALK[who][mood].size():
				begin(0.1)
				var words: Array = TALK[who][mood][take]
				var g := speak(words, 100.0, 0.95, 0.18, 0.95, 1.05) if who == "grandpa" else speak(words, 205.0, 1.17, 0.42, 0.98, 1.05, 0.1)
				begin(g.size() / 44100.0 + 0.12)
				mix(g, 0.01)
				room(0.1, 0.4)
				save("%s_%s_%d" % [who, mood, take + 1], -22 if mood in ["sleepy", "dreaming"] else -18, 0.006, 0.05)

# ---- snores: the old one in gen.gd is number 4 ----
## The throat rattles low, and the nose rattles along further up.
func snort(d: float, fp: Array, cp: Array, ep: Array, growl: float) -> PackedFloat32Array:
	var g := reed(d, fp, cp, 4.0, ep, 0, 0, growl)
	var nose := reed(d, fp, [[0, 1250], [d * 0.6, 2300], [d, 1500]], 5.0, ep, 0, 0, minf(1.0, growl + 0.35))
	var air := hiss(d, 900, 2400, 1.6, 1, 0, 0, true)
	var beat := 0.0
	for i in g.size():
		beat += path(fp, float(i) / SR) / SR
		g[i] += nose[i] * 0.45 + air[i] * 0.55 * maxf(0.0, sin(TAU * beat)) # the breath flutters too
	return g
func mk_snores() -> void:
	begin(2.5) # 1: a chainsaw that will not start, then does
	for i in 3:
		mix(snort(0.24, shaky([[0, 70], [0.24, 52]], 0.24, 0.06), [[0, 500], [0.24, 800]], [[0, 0], [0.05, 0.8], [0.24, 0]], 0.5), 0.03 + i * 0.27, 0.22 + 0.05 * i)
	mix(snort(0.85, shaky([[0, 50], [0.5, 78], [0.85, 60]], 0.85, 0.07), [[0, 450], [0.5, 1300], [0.85, 600]], [[0, 0], [0.4, 1], [0.7, 0.8], [0.85, 0]], 0.45), 0.84, 0.36)
	mix(hiss(0.95, 500, 1300, 1.4, 1, 0, 0, true), 0.8, 0.3)
	mix(hiss(0.7, 1300, 700, 1.1, 1, 0, 0, true), 1.75, 0.25)
	save("snore_1", -23, 0.01, 0.06)
	begin(2.5) # 2: in through the nose, out through flapping lips
	mix(snort(0.9, shaky([[0, 44], [0.6, 60], [0.9, 52]], 0.9, 0.06), [[0, 380], [0.6, 900], [0.9, 500]], [[0, 0], [0.55, 1], [0.9, 0]], 0.3), 0.02, 0.3)
	mix(hiss(0.9, 450, 1000, 1.5, 1, 0, 0, true), 0.02, 0.35)
	var t := 1.12
	for i in 13:
		var a := 1.0 - i / 14.0
		mix(modal(0.06, [[190 - i * 4, 1.0, 55], [410 - i * 6, 0.5, 75]]), t, 0.5 * a)
		mix(hiss(0.05, 900, 500, 0.9, 1, 0.004, 70), t, 0.8 * a)
		t += 0.052 + i * 0.0055
	save("snore_2", -23, 0.01, 0.06)
	begin(2.9) # 3: the long one with a slide whistle at the end
	mix(snort(1.05, shaky([[0, 46], [0.7, 72], [1.05, 60]], 1.05, 0.06), [[0, 420], [0.7, 1050], [1.05, 600]], [[0, 0], [0.7, 1], [0.95, 0.7], [1.05, 0]], 0.35), 0.02, 0.32)
	mix(hiss(1.05, 500, 1200, 1.5, 1, 0, 0, true), 0.02, 0.35)
	mix(toot(1.25, [[0, 620], [0.45, 1350], [0.6, 1280], [1.25, 480]], [[0, 0], [0.2, 0.8], [0.7, 1], [1.25, 0]], 6.0, 0.02), 1.35, 0.2)
	mix(hiss(1.2, 1200, 2000, 1.2, 1, 0, 0, true), 1.35, 0.14)
	mix(modal(0.05, [[700, 1.0, 80], [1200, 0.4, 110]]), 2.62, 0.4) # lips close
	save("snore_3", -23, 0.01, 0.06)

# ---- slapstick ----
func bang(size: float) -> void:
	mix(hiss(0.13, 6500 * size, 900, 0.6, 0, 0.0004, 42), 0, 1.6)
	mix(modal(0.12, [[260 * size, 1.0, 45], [540 * size, 0.6, 60], [1250 * size, 0.4, 85]]), 0, 0.9)
func mk_pops() -> void:
	begin(0.75) # 1: and the rag flaps away
	bang(1.0)
	for i in 9: mix(hiss(0.035, 1500 - i * 90, 700, 1.3, 1, 0.003, 80), 0.1 + i * (0.034 + i * 0.0022), 0.5 * (1.0 - i / 10.0))
	mix(reed(0.4, shaky([[0, 210], [0.4, 95]], 0.4, 0.06), [[0, 1500], [0.4, 500]], 2.5, [[0, 0], [0.03, 1], [0.4, 0]], 0, 0, 0.7), 0.09, 0.2)
	save("pop_1", -15, 0.0005, 0.06)
	begin(0.95) # 2: with a squeal of the last air
	bang(1.18)
	mix(reed(0.62, shaky([[0, 900], [0.15, 1350], [0.62, 420]], 0.62, 0.035), [[0, 2600], [0.62, 1200]], 2.0, [[0, 0], [0.04, 1], [0.4, 0.7], [0.62, 0]], 27.0, 0.05), 0.12, 0.2)
	save("pop_2", -15, 0.0005, 0.06)
	begin(0.6) # 3: a fat one, and the string slaps the floor
	bang(0.8); mix(tone(0.16, 190, 70, [1.0, 0.3], 0.002, 18), 0, 0.8)
	for t in [0.3, 0.37]: mix(hiss(0.03, 1900, 900, 1.2, 1, 0.001, 110), t, 0.35)
	save("pop_3", -15, 0.0005, 0.06)
func mk_balloon_rubs() -> void: # rubber that sticks and slips
	var takes := [[[0, 520], [0.12, 780], [0.3, 640], [0.46, 980]], [[0, 900], [0.1, 1180], [0.22, 760], [0.4, 700]], [[0, 430], [0.2, 610], [0.3, 1050], [0.5, 1240]]]
	for k in 3:
		var d: float = takes[k][-1][0]
		begin(d + 0.1)
		var g := reed(d, shaky(takes[k], d, 0.05), [[0, 1800], [d, 2600]], 3.0, [[0, 0], [0.03, 0.8], [d * 0.7, 1], [d, 0]])
		for i in g.size(): g[i] *= 0.55 + 0.45 * sin(TAU * (19.0 + 5.0 * k) * i / SR + 2.0 * sin(TAU * 4.0 * i / SR))
		mix(g, 0.01, 0.4); mix(hiss(d, 2200, 3200, 1.2, 1, 0, 0, true), 0.01, 0.1)
		save("balloon_rub_%d" % (k + 1), -23, 0.004, 0.04)
func mk_slides() -> void: # the old one is number 3
	begin(1.0) # 1: feet go up, and so does the whistle
	mix(hiss(0.5, 700, 3200, 1.3, 1, 0, 0, true), 0.0, 0.6)
	mix(toot(0.6, [[0, 420], [0.42, 1750], [0.6, 1900]], [[0, 0], [0.05, 0.9], [0.45, 0.8], [0.6, 0]], 9.0, 0.012), 0.1, 0.4)
	mix(hiss(0.3, 1500, 600, 1.0, 1, 0, 0, true), 0.66, 0.4)
	save("slide_1", -20, 0.004, 0.08)
	begin(1.1) # 2: shoes scrabble on the spot, then away
	for i in 7: mix(tone(0.07, 900 + 130 * (i % 2), 1250 + 90 * (i % 2), [1.0, 0.4, 0.2], 0.006, 14.0), i * 0.066, 0.42)
	mix(toot(0.52, [[0, 1500], [0.1, 1650], [0.52, 430]], [[0, 0], [0.04, 0.9], [0.52, 0]], 8.0, 0.015), 0.5, 0.42)
	mix(hiss(0.55, 2600, 800, 1.2, 1, 0, 0, true), 0.48, 0.5)
	save("slide_2", -20, 0.004, 0.08)
func mk_boings() -> void:
	for k in 2:
		var d: float = [0.95, 0.6][k]; var f: float = [88.0, 150.0][k]
		begin(d + 0.15)
		var fp := []; var cp := []
		for i in int(d / 0.008) + 1: # the wobble slows down as the spring calms
			var t := i * 0.008; var turn := sin(TAU * (15.0 * t - 5.5 * t * t))
			fp.append([t, f * (1.0 + 0.3 * exp(-t * 5.0)) * (1.0 + 0.13 * turn * exp(-t * 1.6))]); cp.append([t, 750.0 + 520.0 * turn])
		mix(reed(d, fp, cp, 7.0, [[0, 0], [0.004, 1], [0.12, 0.7], [d, 0]]), 0.0, 0.4)
		mix(modal(0.1, [[f * 4.3, 0.8, 50], [f * 7.7, 0.4, 70]]), 0, 0.7)
		room(0.12, 0.4); save("boing_%d" % (k + 1), -18, 0.001, 0.08)
func mk_bonks() -> void:
	for k in 3:
		begin([0.4, 0.4, 1.35][k])
		var f: float = [430.0, 330.0, 385.0][k]
		mix(modal(0.32, [[f, 1.0, 21], [f * 2.31, 0.45, 38], [f * 4.1, 0.2, 60]]), 0)
		mix(tone(0.12, f * 0.75, f * 0.4, [1.0, 0.3], 0.001, 24), 0, 0.9)
		mix(hiss(0.03, 2600, 1200, 0.8, 1, 0.0005, 130), 0, 0.5)
		if k == 2: # little birds around the head
			for i in 6: mix(toot(0.075, [[0, 2300 + 260 * (i % 3)], [0.035, 3150 + 200 * (i % 2)], [0.075, 2500]], [[0, 0], [0.012, 1], [0.075, 0]]), 0.34 + i * 0.145 + 0.03 * (i % 2), 0.17 * (1.0 - i * 0.1))
		room(0.12, 0.4); save("bonk_%d" % (k + 1), -17, 0.0008, 0.06)
## A tiny trombone with a rubber plunger.
func plunger(t: float, m0: float, m1: float, d: float, amp := 0.5, vib := 0.0) -> void:
	mix(reed(d, [[0, hz(m0 - 0.8)], [0.05, hz(m0)], [d * 0.45, hz(m0)], [d, hz(m1)]], [[0, 420], [d * 0.4, 2300], [d, 430]], 3.6, [[0, 0], [0.02, 1], [d * 0.7, 0.8], [d, 0]], 6.2, vib), t, amp)
func mk_wrongs() -> void: # the old one is number 3
	begin(1.15) # 1: wah waaah
	plunger(0.0, 62, 61.6, 0.3); plunger(0.32, 61, 57.5, 0.72, 0.55, 0.025)
	room(0.2, 0.55); save("wrong_1", -17, 0.002, 0.1)
	begin(1.3) # 2: wah wah, and somebody sits on the mouthpiece
	plunger(0.0, 65, 64.6, 0.2); plunger(0.21, 64, 63.6, 0.2); plunger(0.43, 63, 56, 0.42, 0.55)
	mix(reed(0.32, shaky([[0, 105], [0.32, 62]], 0.32, 0.05), [[0, 700], [0.32, 400]], 2.5, [[0, 0], [0.02, 1], [0.2, 0.8], [0.32, 0]], 0, 0, 0.75), 0.88, 0.42)
	room(0.18, 0.5); save("wrong_2", -17, 0.002, 0.1)
func brass(t: float, d: float, notes: Array, amp: float) -> void:
	for m: float in notes:
		mix(reed(d, [[0, hz(m - 0.5)], [0.03, hz(m)], [d, hz(m)]], [[0, 800], [0.05, 3000], [d, 1500]], 1.0, [[0, 0], [0.012, 1], [d * 0.8, 0.75], [d, 0]], 5.8, 0.005), t, amp)
func mk_fanfares() -> void: # perfect: the old one is number 3
	begin(1.7) # 1: ta-ta-ta TAAA, and a cymbal
	for i in 3: brass(i * 0.105, 0.09, [65, 69, 72], 0.24)
	brass(0.34, 0.2, [67, 72, 76], 0.25); brass(0.57, 0.8, [53, 65, 72, 77, 81], 0.24)
	for i in 5: mix(bell(hz([89, 93, 96, 101, 105][i]), 0.7, 7), 0.6 + i * 0.06, 0.13)
	mix(hiss(0.9, 7000, 5000, 0.7, 1, 0.002, 5), 0.57, 0.16)
	for t in [0.0, 0.34, 0.57]: mix(tone(0.2, 140, 70, [1.0, 0.2], 0.003, 16), t, 0.5)
	room(0.3, 0.6); save("perfect_1", -17, 0.002, 0.2)
	begin(1.7) # 2: a drum roll, and a very small band
	for i in 9: mix(hiss(0.045, 3000, 2200, 0.8, 1, 0.001, 75), i * 0.034, 0.25 + i * 0.05)
	brass(0.33, 0.13, [72, 76], 0.28); brass(0.48, 0.08, [74], 0.28); brass(0.58, 0.08, [76], 0.28); brass(0.68, 0.7, [60, 67, 76, 79, 84], 0.23)
	mix(toot(0.5, [[0, hz(96)], [0.5, hz(96)]], [[0, 0], [0.03, 1], [0.35, 0.8], [0.5, 0]], 13.0, 0.03), 0.72, 0.1)
	for i in 3: mix(bell(hz([96, 100, 103][i]), 0.6, 8), 0.95 + i * 0.07, 0.15)
	mix(tone(0.25, 130, 65, [1.0, 0.2], 0.003, 14), 0.68, 0.6)
	room(0.3, 0.6); save("perfect_2", -17, 0.002, 0.2)
func goose(t: float, d: float, fp: Array, amp := 1.0, rasp := 0.4) -> void:
	var f := shaky(fp, d, 0.02); var e := [[0, 0], [0.014, 1], [d * 0.7, 0.85], [d, 0]]
	mix(reed(d, f, [[0, 700], [d * 0.3, 1250], [d, 800]], 4.0, e, 0, 0, rasp), t, 0.42 * amp)
	mix(reed(d, f, [[0, 1900], [d * 0.3, 2700], [d, 2000]], 4.0, e, 0, 0, rasp), t, 0.2 * amp)
	mix(hiss(d, 1800, 1300, 1.5, 1, 0.01, 8), t, 0.12 * amp)
func mk_honks() -> void: # the old one is number 4
	begin(0.7) # 1: excuse me?!
	goose(0.0, 0.14, [[0, 300], [0.14, 330]], 0.8); goose(0.2, 0.36, [[0, 300], [0.14, 420], [0.36, 560]])
	room(0.12, 0.35); save("honk_1", -17, 0.003, 0.05)
	begin(0.95) # 2: and another thing
	for i in 3: goose(i * 0.15, 0.11, [[0, 340 + i * 25], [0.11, 310 + i * 25]], 0.75 + i * 0.08)
	goose(0.47, 0.34, [[0, 400], [0.1, 470], [0.34, 300]])
	room(0.12, 0.35); save("honk_2", -17, 0.003, 0.05)
	begin(1.25) # 3: one long complaint and a hiss
	goose(0.0, 0.6, [[0, 280], [0.12, 390], [0.4, 370], [0.6, 235]], 1.0, 0.65)
	mix(hiss(0.5, 3000, 5200, 1.0, 1, 0, 0, true), 0.66, 0.42)
	room(0.12, 0.35); save("honk_3", -17, 0.003, 0.05)
func mk_sniffs() -> void:
	var takes := [[0.0, 0.17, 0.34], [0.0, 0.11, 0.22, 0.33, 0.62], [0.0, 0.14, 0.42, 0.53, 0.64]]
	for k in 3:
		begin(takes[k][-1] + 0.32)
		for i in takes[k].size():
			var is_last: bool = i == takes[k].size() - 1
			mix(hiss(0.22 if is_last else 0.1, 1300 + 200 * (i % 2), 2700, 1.6, 1, 0, 0, true), takes[k][i], 0.9 if is_last else 0.6)
			mix(hiss(0.09, 500, 750, 2.0, 1, 0, 0, true), takes[k][i], 0.35)
		if k == 2: mix(tone(0.05, 420, 300, [1.0, 0.4], 0.004, 30), 0.85, 0.35) # wet nose
		save("dog_sniff_%d" % (k + 1), -24, 0.004, 0.04)
func mk_tiptoes() -> void: # D minor like the music, so every step fits
	var notes := [62, 65, 69, 65, 68, 69, 74, 57]
	for k in 8:
		begin(0.34)
		mix(string_pluck(hz(notes[k]), 0.32, 0.5, 11.0), 0, 0.9)
		mix(modal(0.2, [[hz(notes[k]), 0.5, 18], [hz(notes[k]) * 3.93, 0.08, 50]]), 0, 0.6)
		save("tiptoe_%d" % (k + 1), -27, 0.001, 0.05)
