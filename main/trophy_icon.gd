class_name TrophyIcon
extends Control
## The sticker of a trophy. Every trophy has its own picture. Until it is won, there is only a pale print in the album.
## Drawn on a field of 64 by 64 with the middle at zero.

## Trophy -> shape of the sticker, its color.
const LOOKS := {
	"first_job": ["seal", Color("ffb93b")], "window": ["square", Color("7cc4f2")], "treat": ["shield", Color("f2885e")],
	"goose": ["seal", Color("7fd3a0")], "hide": ["square", Color("a98be0")], "perfect": ["shield", Color("63cfe0")],
	"storm": ["six", Color("6f86d6")], "dark": ["seal", Color("5c5aa6")], "ghost": ["six", Color("c59bee")],
	"geese": ["shield", Color("4fb389")], "houses": ["square", Color("f59a4c")], "stars": ["seal", Color("ff8fb0")],
	"peak": ["six", Color("8ed3ea")], "clock": ["shield", Color("e0a05a")], "slide": ["seal", Color("6fc3ff")],
	"peak_houses": ["six", Color("9fc96b")], "peak_stars": ["shield", Color("7d8fe8")], "skills": ["square", Color("f0c04a")],
	"harbor": ["six", Color("5fa8c8")], "sonar": ["seal", Color("4fb38a")], "harbor_stars": ["shield", Color("e8935a")],
	"nosy": ["square", Color("8f7fd8")], "secrets": ["shield", Color("3a2466")],
	"gary": ["shield", Color("e58ad0")], "naughty": ["seal", Color("8fd06a")], "dares": ["six", Color("ff9a5c")],
	"excuse": ["square", Color("f08a7a")], "catch": ["seal", Color("5fc0b5")], "weave": ["six", Color("e8c05a")], "beaned": ["shield", Color("b58be8")], "jailbreak": ["square", Color("7fb2f0")], "fetch": ["seal", Color("f2a65e")], "prank": ["six", Color("7fd0c4")], "concert": ["square", Color("8fa6f0")],
	"shoo": ["seal", Color("5a62c8")], "family": ["shield", Color("9a86e0")], "mop": ["square", Color("7cc9b8")], "fright": ["six", Color("4a3f8f")],
}
const WHITE := Color("fffdf6")
const INK := UiLook.INK
const GOLD := UiLook.SUN

var id := ""
var is_won := false
## Won, but its money is still waiting: it shines.
var is_fresh := false:
	set(value):
		is_fresh = value
		queue_redraw()


func _init(won: bool, wide := 46.0, fresh := false, which := "first_job") -> void:
	id = which
	is_won = won
	is_fresh = fresh
	custom_minimum_size = Vector2(wide, wide)
	size = custom_minimum_size
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _process(_delta: float) -> void:
	if is_fresh and is_visible_in_tree():
		queue_redraw()


func _draw() -> void:
	var look: Array = LOOKS.get(id, LOOKS["first_job"])
	var time := Time.get_ticks_msec() / 1000.0
	var turn := sin(hash(id) * 0.13) * 0.1 + (0.06 * sin(time * 5.0) if is_fresh else 0.0)
	draw_set_transform(size / 2.0, turn, Vector2.ONE * size.y / 64.0)
	var shape := _outline(look[0])
	# In the album there is a pale print of it until it is won.
	self_modulate = Color.WHITE if is_won else Color(0.62, 0.5, 0.38, 0.42)
	if not is_won:
		draw_colored_polygon(shape, Color(1, 1, 1, 0.5))
		for i in shape.size() / 2:
			var from := shape[i * 2]
			draw_line(from, from.lerp(shape[(i * 2 + 1) % shape.size()], 0.95), INK, 2.2, true)
		_picture()
		draw_set_transform(Vector2.ZERO)
		return
	if is_fresh:
		for i in 10:
			var way := Vector2.from_angle(TAU * i / 10.0 + time * 0.5)
			draw_colored_polygon(PackedVector2Array([way.rotated(-0.13) * 26.0, way * (38.0 + 2.0 * sin(time * 4.0 + i)), way.rotated(0.13) * 26.0]), Color(GOLD, 0.95))
	draw_colored_polygon(Transform2D(0.0, Vector2(1.0, 3.2)) * shape, Color(0.05, 0.03, 0.1, 0.34))
	_closed(shape, WHITE, 1.4, Color("a89a80"))
	var inside := Transform2D(0.0, Vector2.ONE * 0.86, 0.0, Vector2.ZERO) * shape
	_closed(inside, look[1], 2.0, INK)
	# light from above
	var light := PackedVector2Array()
	for at in inside:
		light.append(Vector2(at.x * 0.9, minf(at.y * 0.9, -at.x * 0.25 - 4.0)))
	draw_colored_polygon(light, Color(1, 1, 1, 0.2))
	_picture()
	draw_set_transform(Vector2.ZERO)


func _outline(kind: String) -> PackedVector2Array:
	var points := PackedVector2Array()
	match kind:
		"seal": # a scalloped edge
			for i in 60:
				points.append(Vector2.from_angle(TAU * i / 60.0) * (28.6 + 1.9 * cos(TAU * i / 60.0 * 12.0)))
		"square":
			_corners(points, [-26, -25, 27, -27, 26, 27, -27, 26], 7.0)
		"shield":
			_corners(points, [-26, -27, 0, -30, 26, -27, 27, 6, 0, 31, -27, 6], 6.0)
		_:
			_corners(points, [0, -31, 27, -16, 27, 16, 0, 31, -27, 16, -27, -16], 7.0)
	return points


## Goes from corner to corner and rounds each one.
func _corners(points: PackedVector2Array, numbers: Array, soft: float) -> void:
	var count := numbers.size() / 2
	for i in count:
		var at := func(j: int) -> Vector2: return Vector2(numbers[posmod(j, count) * 2], numbers[posmod(j, count) * 2 + 1])
		var middle: Vector2 = at.call(i)
		var before: Vector2 = middle + (at.call(i - 1) - middle).normalized() * soft
		var after: Vector2 = middle + (at.call(i + 1) - middle).normalized() * soft
		for step in 4:
			points.append(before.bezier_interpolate(before.lerp(middle, 0.66), after.lerp(middle, 0.66), after, step / 3.0))
		points.append(after.lerp(at.call(i + 1), 0.4))


func _picture() -> void:
	match id:
		"first_job": # home again
			_shape([-13, -3, 13, -3, 13, 17, -13, 17], UiLook.PAPER)
			_shape([-19, -1, 0, -18, 19, -1], Color("d9503f"))
			_shape([-4, 5, 4, 5, 4, 17, -4, 17], Color("8a5a34"))
			_line([3, 8, 9, 14, 20, -1], INK, 7.5)
			_line([3, 8, 9, 14, 20, -1], Color("6fe39a"), 4.0)
		"window":
			_shape([-15, -18, 15, -18, 15, 11, -15, 11], WHITE)
			_shape([-11, -14, 11, -14, 11, 7, -11, 7], Color("2b3a78"))
			_ball(5, -8, 3, GOLD, 0.0)
			_shape([-19, 11, 19, 11, 19, 16, -19, 16], WHITE)
			_shape([-8, -2, 0, -4, 3, 10, 9, 14, 9, 19, -6, 19, -7, 8], Color("8a5a34")) # a boot climbing in
			_line([-6, 16, 9, 16], WHITE, 2.0)
		"treat":
			for side: float in [-1.0, 1.0]:
				for up: float in [-1.0, 1.0]:
					draw_circle(Vector2(side * 13 - up * 2.4, up * 4.6 - side * 5), 7.0, INK, true, -1.0, true)
			_line([-13, 5, 13, -5], INK, 13.0)
			for side: float in [-1.0, 1.0]:
				for up: float in [-1.0, 1.0]:
					draw_circle(Vector2(side * 13 - up * 2.4, up * 4.6 - side * 5), 5.0, WHITE, true, -1.0, true)
			_line([-13, 5, 13, -5], WHITE, 9.0)
			_heart(Vector2(0, -14), 5.5)
		"goose": _goose(Vector2(0, 2), 1.0)
		"hide": # somebody in the wardrobe
			_shape([-16, -20, 16, -20, 16, 18, -16, 18], Color("9a6338"))
			_shape([-12, -16, 12, -16, 12, 14, -12, 14], Color("1c1838"))
			_shape([2, -16, 16, -20, 19, 21, 3, 15], Color("b97a48"))
			_ball(6.5, -1, 1.4, GOLD)
			for x: float in [-8.0, -1.6]:
				_ball(x, -4, 3.2, WHITE, 0.0)
				draw_circle(Vector2(x + 0.9, -4), 1.5, INK)
		"perfect": # just like on the photo
			_shape([-15, -20, 16, -18, 14, 19, -17, 17], WHITE)
			_shape([-11, -16, 12, -14.5, 11, 6, -12, 5], Color("ffd9a0"))
			_shape([-4, -9, 4, -9, 3, -5, 7, 0, 4, 5, -4, 5, -7, 0, -3, -5], Color("d9503f"))
			_line([-1, 10, 5, 17, 18, 1], INK, 7.5)
			_line([-1, 10, 5, 17, 18, 1], Color("6fe39a"), 4.0)
		"storm":
			_shape([2, 2, 11, 2, 5, 10, 11, 10, -4, 24, 0, 13, -6, 13], GOLD)
			for layer: Array in [[2.0, INK], [0.0, Color("e8eefc")]]:
				for puff: Array in [[-10, -5, 8.5], [0, -11, 10.5], [11, -5, 8.0], [0, -3, 8.0]]:
					draw_circle(Vector2(puff[0], puff[1]), puff[2] + layer[0], layer[1], true, -1.0, true)
			_sleepy(Vector2(0, -6), 1.0)
		"dark":
			_shape([6, -7, 21, -13, 21, 13, 6, 7], Color(1, 0.93, 0.6, 0.85), 0.0)
			_shape([-20, -4, -2, -4, 5, -9, 5, 9, -2, 4, -20, 4], Color("d9503f"))
			_line([-2, -4, -2, 4], INK, 2.0)
			_shape([5, -9, 8, -9, 8, 9, 5, 9], WHITE)
			_line([-13, -4, -9, -4], INK, 4.5)
			StarRow.star(self, Vector2(-9, -15), 4.5, WHITE)
			StarRow.star(self, Vector2(-15, 14), 3.4, WHITE)
		"shoo": # caught in the beam
			_shape([-9, 6, 22, -20, 22, 14, -7, 13], Color(1, 0.93, 0.6, 0.9), 0.0)
			_shape([-22, 11, -13, 3, -5, 11, -14, 20], Color("d9503f"))
			_line([-18, 11, -14, 7], WHITE, 2.4)
			_bedsheet(Vector2(8, -2), 0.72)
		"family": # Mortimer and a slipper in full flight
			_bedsheet(Vector2(-8, -3), 0.86)
			_shape([4, 9, 12, 6, 21, 10, 21, 16, 4, 16], Color("7fa8e8"))
			_shape([4, 9, 5, 3, 12, 3, 12, 8], WHITE)
			for y: float in [-9.0, -3.0, 3.0]:
				_line([13, y, 21, y - 2], INK, 2.4)
		"mop":
			_line([-16, -18, 6, 6], INK, 6.5)
			_line([-16, -18, 6, 6], Color("b98352"), 3.2)
			for i in 6:
				var tip := Vector2(2 + i * 3.4, 21 - i * 3.3)
				_line([6, 6, tip.x, tip.y], INK, 6.6)
			for i in 6:
				var tip := Vector2(2 + i * 3.4, 21 - i * 3.3)
				_line([6, 6, tip.x, tip.y], WHITE, 3.6)
			_shape([0, 4, 5, -1, 11, 5, 6, 10], Color("d9503f"))
		"fright": # one house, no lamps on
			_ball(12, -13, 7.0, Color("ffe9a8"), 0.0)
			_shape([-16, -2, 10, -2, 10, 18, -16, 18], Color("6b5bb0"))
			_shape([-20, 0, -3, -17, 14, 0], Color("2b2355"))
			_shape([-11, 4, -5, 4, -5, 11, -11, 11], Color("1c1838"))
			_shape([0, 5, 6, 5, 6, 18, 0, 18], Color("1c1838"))
			_bedsheet(Vector2(13, 9), 0.5)
		"ghost":
			var sheet := [-13, 18]
			for i in 13:
				sheet.append_array([cos(PI + PI * i / 12.0) * 13.0, -5 + sin(PI + PI * i / 12.0) * 13.0])
			sheet.append_array([13, 18, 8, 13, 4, 19, 0, 14, -4, 19, -8, 13])
			_shape(sheet, WHITE)
			for s: float in [-1.0, 1.0]:
				draw_colored_polygon(_oval(Vector2(s * 4.6, -5), Vector2(2.4, 3.6)), INK)
				draw_circle(Vector2(s * 8.4, 0.5), 2.0, Color("ff9cc0"))
			draw_colored_polygon(_oval(Vector2(0, 3), Vector2(2.6, 3.4)), INK)
		"geese":
			_goose(Vector2(-8, -1), 0.7)
			_goose(Vector2(10, -2), 0.7)
			_goose(Vector2(1, 5), 0.84)
		"houses":
			for layer: Array in [[4.2, INK], [0.0, GOLD]]:
				draw_arc(Vector2(-7, -9), 7.5, 0, TAU, 26, layer[1], 5.0 + layer[0], true)
				_line([-2, -4, 15, 14], layer[1], 5.0 + layer[0])
				_line([9, 8, 14, 3], layer[1], 4.0 + layer[0])
				_line([14, 13, 18.6, 8.6], layer[1], 4.0 + layer[0])
			_shape([-20, 5, -9, 3, -6, 14, -17, 17], WHITE)
			_line([-15, 9, -11, 8.4], INK, 2.0)
			_line([-14, 13, -10, 12.2], INK, 2.0)
		"stars":
			StarRow.star(self, Vector2(0, 1), 23, INK)
			StarRow.star(self, Vector2(0, 1), 19.8, GOLD)
			_sleepy(Vector2(0, 0), 1.15)
		"gary": # top hat, long nose, mustache
			_ball(0, 4, 12.5, Color("efb795"))
			_shape([-11, -22, 11, -22, 10, -7, -10, -7], Color("4a2470"))
			_shape([-17, -8, 17, -8, 17, -4, -17, -4], Color("4a2470"))
			_line([-9, -10.5, 9, -10.5], GOLD, 3.0)
			for s: float in [-1.0, 1.0]:
				_ball(s * 5, 0.5, 2.9, WHITE, 1.2)
				draw_circle(Vector2(s * 5 + 1, 0.5), 1.4, INK)
				_shape([0, 9, s * 7, 7, s * 15, 11, s * 8, 14], INK, 1.0)
			_shape([-2, 1, 2, 1, 5, 8, 0, 10, -3, 8], Color("e89a7c"), 1.5)
		"naughty": # a duck that is up to something
			_shape([-17, 3, -8, 1, 5, 2, 15, -3, 17, 6, 9, 17, -9, 17, -16, 11], Color("a8683a"))
			_ball(-6, -6, 9.5, Color("3f8f5e"))
			_shape([-14, -5, -24, -2, -14, 1], GOLD, 1.6)
			draw_circle(Vector2(-8, -8), 1.8, INK, true, -1.0, true)
			for x: float in [6.0, 12.0, 18.0]:
				_line([x, -16, x + 2, -20 + x * 0.2], INK, 1.8)
		"excuse": # a speech bubble that says yes
			_shape([-19, -16, 19, -16, 19, 9, 0, 9, -10, 19, -9, 9, -19, 9], WHITE)
			_line([-9, -4, -2, 3, 11, -10], INK, 8.0)
			_line([-9, -4, -2, 3, 11, -10], Color("3fae74"), 4.6)
		"weave": # a bat, and the air it hit
			_line([-15, 16, -8, 9], INK, 7.6)
			_line([-15, 16, -8, 9], Color("33406e"), 4.2)
			_shape([-9, 6, 9, -17, 16, -19, 19, -16, 17, -9, -6, 9], Color("d9a05b"))
			for at: Vector2 in [Vector2(-17, -5), Vector2(-12, -13), Vector2(8, 14), Vector2(15, 7)]:
				_line([at.x, at.y, at.x + 5, at.y - 6], INK, 2.6)
		"prank": # the cordless phone, ringing
			_line([5, -8, 5, -21], INK, 3.4)
			_shape([-7, -12, 8, -12, 7, 2, 8, 19, -8, 19, -7, 2], Color("f3e4c0"))
			_shape([-4, -8, 5, -8, 5, -3, -4, -3], Color("7fdc78"))
			for i in 6:
				_ball(-3.0 + i % 3 * 3.6, 3.0 + floorf(i / 3.0) * 5.0, 1.3, INK, 0.0)
			for s: float in [-1.0, 1.0]:
				_line([s * 13, -8, s * 16, 0, s * 13, 8], INK, 2.6)
		"concert": # piano keys and a note
			_shape([-18, 2, 18, 2, 18, 18, -18, 18], WHITE)
			for i in 4:
				_line([-10.8 + i * 7.2, 3, -10.8 + i * 7.2, 17], INK, 1.8)
				if i != 1:
					_line([-10.8 + i * 7.2, 3, -10.8 + i * 7.2, 10], INK, 4.6)
			_line([2, -5, 2, -20, 11, -17], INK, 3.0)
			_ball(-1.5, -5, 4.2, INK, 0.0)
		"fetch": # a big paw print
			for at: Array in [[-14, -4, 5.0], [-5, -13, 5.6], [6, -13, 5.6], [15, -4, 5.0]]:
				_ball(at[0], at[1], at[2], Color("8a5636"))
			_shape([0, -3, 8, 2, 13, 10, 10, 17, 3, 15, -3, 15, -10, 17, -13, 10, -8, 2], Color("8a5636"))
		"jailbreak": # an open padlock
			for wide: float in [8.0, 4.4]:
				_line([-8, 0, -8, -11, -4, -17, 3, -17, 7, -12, 7, -9], INK if wide > 5.0 else Color("aab2bf"), wide)
			_shape([-16, -1, 16, -1, 16, 19, -16, 19], GOLD)
			_ball(0, 6, 3.4, INK)
			_line([0, 7, 0, 13], INK, 3.4)
		"beaned": # a nightcap, a flying boot and stars
			_shape([-17, 14, -14, 1, -4, -7, 7, -5, 13, 3, 14, 14], Color("5b8fe0"))
			_shape([-20, 11, 17, 11, 17, 18, -20, 18], WHITE)
			_shape([-3, -22, 6, -22, 6, -14, 16, -11, 16, -6, -3, -6], Color("a8683a"))
			StarRow.star(self, Vector2(-15, -11), 6.0, GOLD)
			StarRow.star(self, Vector2(17, 2), 4.5, GOLD)
		"catch": # a vase, and the two gloves waiting for it
			for x: float in [-9.0, 0.0, 9.0]:
				_line([x, -22, x, -16], INK, 2.4)
			_shape([-4, -11, 4, -11, 3, -6, 8, 0, 5, 8, -5, 8, -8, 0, -3, -6], Color("4f8fd0"))
			for side: float in [-1.0, 1.0]: # open gloves, thumbs up, seen from the front
				for finger: Array in [[20, 4, 20, -8], [15, 5, 15.5, -6]]:
					_line([side * finger[0], finger[1], side * finger[2], finger[3]], INK, 8.0)
					_line([side * finger[0], finger[1], side * finger[2], finger[3]], Color("f0a93a"), 4.6)
				_shape([side * 23, 2, side * 20, 15, side * 5, 19, side * 2, 13, side * 11, 9, side * 13, 2], Color("f0a93a"))
		"dares": # two dice
			_shape([-20, -8, -4, -14, 3, 2, -13, 9], WHITE)
			_shape([0, 0, 17, -2, 19, 15, 2, 17], Color("d9503f"))
			for at: Vector2 in [Vector2(-13, -5), Vector2(-8.5, -2.4), Vector2(-4, 0.2)]:
				draw_circle(at, 1.9, INK, true, -1.0, true)
			for at: Vector2 in [Vector2(5, 4), Vector2(13.4, 3), Vector2(6, 12.4), Vector2(14.6, 11.4)]:
				draw_circle(at, 1.9, WHITE, true, -1.0, true)
			StarRow.star(self, Vector2(11, -14), 5.0, GOLD)
		"peak":
			draw_circle(Vector2.ZERO, 19.5, INK, true, -1.0, true)
			for i in 14:
				_line([cos(TAU * i / 14.0) * 17, sin(TAU * i / 14.0) * 17, cos(TAU * i / 14.0) * 21.5, sin(TAU * i / 14.0) * 21.5], INK, 4.4)
			draw_circle(Vector2.ZERO, 16.0, Color("454d72"), true, -1.0, true)
			_ball(0, 0, 11, WHITE)
			for i in 6:
				var way := Vector2.from_angle(TAU * i / 6.0 + 0.5)
				draw_line(Vector2.ZERO, way * 9.0, Color("3f8fd0"), 2.0, true)
				for s: float in [-0.6, 0.6]:
					draw_line(way * 5.0, way * 5.0 + way.rotated(s) * 3.4, Color("3f8fd0"), 1.7, true)
		"clock":
			for s: float in [-1.0, 1.0]:
				draw_line(Vector2(s * 6, 13), Vector2(s * 6, 22 + s * 2), INK, 1.6, true)
				_ball(s * 6, 22 + s * 2, 2.6, Color("6b4a26"))
			_shape([-13, -7, 13, -7, 13, 14, -13, 14], Color("a8683a"))
			_shape([-18, -4, 0, -21, 18, -4, 14, -1, 0, -13, -14, -1], Color("6f9a4a"))
			_ball(0, 4.6, 7.8, WHITE)
			_line([0, 4.6, 0, 0], INK, 2.0)
			_line([0, 4.6, 3.6, 6.4], INK, 2.0)
			_shape([-3, -9, 2, -12, 5, -9, 9, -8, 5, -6, 0, -5], GOLD, 1.4)
		"slide":
			_shape([-13, -18, 1, -19, 2, -5, 12, 1, 17, 6, 16, 12, -14, 12], WHITE)
			_shape([-13, -18, 1, -19, 1.4, -13, -13, -12], Color("d9503f"))
			for i in 3:
				_line([1 + i * 3.4, -7 + i * 3.0, -4 + i * 3.4, -4 + i * 3.0], INK, 2.0)
			_line([-9, 12, -9, 18], INK, 2.6)
			_line([11, 12, 11, 18], INK, 2.6)
			_line([-16, 18, 15, 18, 20, 14], INK, 4.6)
			_line([-15, 17.6, 14.6, 17.6], Color("d8e4f4"), 1.8)
		"peak_houses": # a goat
			for s: float in [-1.0, 1.0]:
				_line([s * 5, -10, s * 10, -19, s * 17, -19, s * 18, -13], INK, 7.0)
				_line([s * 5, -10, s * 10, -19, s * 17, -19, s * 18, -13], Color("c99a5c"), 3.8)
				_shape([s * 9, -7, s * 21, -4, s * 19, 1, s * 9, -1], Color("e8dcc6"))
			_shape([-10, -11, 0, -14, 10, -11, 10, 3, 6, 13, -6, 13, -10, 3], WHITE)
			_shape([-4, 13, 4, 13, 1, 22, -2, 21], Color("e8dcc6"))
			for s: float in [-1.0, 1.0]:
				draw_circle(Vector2(s * 5, -3), 2.2, INK, true, -1.0, true)
				draw_circle(Vector2(s * 2.2, 7), 1.1, INK)
			_line([-3, 10, 0, 11.4, 4, 9.4], INK, 1.7)
		"peak_stars":
			_shape([-24, 15, -10, -4, -4, 3, 6, -10, 23, 15], Color("5d6aa8"))
			_shape([-10, -4, -4, 3, -9, 3, -12, 6, -15.4, 3.4], WHITE, 1.5)
			_shape([6, -10, 13.5, 1.4, 9, 0, 6, 4, 2, 0, -1.4, 0.2], WHITE, 1.5)
			StarRow.star(self, Vector2(-8, -14), 10.5, INK)
			StarRow.star(self, Vector2(-8, -14), 8.0, GOLD)
		"harbor": # an anchor
			_line([0, -10, 0, 17], INK, 7.0)
			_line([-9, -6, 9, -6], INK, 7.0)
			_line([-16, 6, -13, 14, 0, 19, 13, 14, 16, 6], INK, 7.6)
			_ball(0, -15, 5.6, WHITE)
			_ball(0, -15, 2.4, Color("5fa8c8"), 1.4)
			_line([0, -9, 0, 17], WHITE, 3.4)
			_line([-8.6, -6, 8.6, -6], WHITE, 3.4)
			_line([-16, 6, -13, 14, 0, 19, 13, 14, 16, 6], WHITE, 3.8)
			_line([3, -13, 9, -4, 3, 4, -5, 9, 2, 15], Color("c98a4a"), 2.4)
		"sonar": # the screen, and one dot that is certainly a fish
			_ball(0, 0, 20.5, GOLD)
			_ball(0, 0, 16.5, Color("16463c"), 1.6)
			for wide: float in [5.5, 11.0]:
				draw_arc(Vector2.ZERO, wide, 0.0, TAU, 40, Color("5fd6a4"), 1.4, true)
			_shape([0, 0, 15.4, -4, 11.6, -11], Color("5fd6a4"), 0.0)
			_shape([-12, 6, -7.6, 2.6, -3, 5, 0, 2.6, 0, 10, -3, 7.6, -7.6, 10], WHITE, 1.2)
		"harbor_stars": # a captain's cap
			_shape([-20, 2, -18, -9, -8, -15, 8, -15, 18, -9, 20, 2, 12, 5, -12, 5], WHITE)
			_shape([-14, 1, 14, 1, 15, 9, -15, 9], Color("2f4a78"))
			_shape([-15, 9, 15, 9, 11, 16, 0, 18.4, -11, 16], INK)
			StarRow.star(self, Vector2(0, -3.4), 7.4, INK)
			StarRow.star(self, Vector2(0, -3.4), 5.4, GOLD)
		"nosy": # a magnifying glass over a keyhole
			_line([8, 8, 19, 19], INK, 9.0)
			_line([9, 9, 18, 18], Color("a8683a"), 5.0)
			_ball(-3, -4, 14.5, GOLD)
			_ball(-3, -4, 11.0, Color("d8ecff"), 1.6)
			_ball(-3, -7, 3.6, INK, 0.0)
			_shape([-4.6, -6, -1.4, -6, 0.6, 3, -6.6, 3], INK, 0.0)
			_line([-10, -8, -7, -11.6], WHITE, 2.2)
		"secrets": # a purple flame that never goes out
			_shape([0, -23, 6, -13, 9, -17, 14, -4, 15, 6, 10, 15, 0, 19, -10, 15, -15, 6, -13, -4, -8, -10, -5, -7], Color("7a3df0"))
			_shape([1, -8, 6, 0, 8, 8, 4, 14, -3, 14.4, -8, 9, -7, 2, -3, 4], Color("b48bff"), 0.0)
			_shape([0, 3, 4, 9, 1, 14, -3, 13, -3.6, 8], WHITE, 0.0)
		"skills": # a black belt
			_shape([-5, 3, 2, 3, -5, 22, -13, 20], Color("2b2b3d"))
			_shape([-2, 3, 5, 3, 14, 19, 6, 22], Color("2b2b3d"))
			_line([-10, 13.6, -4, 15.4], GOLD, 2.4)
			_line([4, 15.6, 10, 13], GOLD, 2.4)
			_shape([-23, -9, 23, -9, 23, 2, -23, 2], Color("2b2b3d"))
			_line([-20, -5.4, 20, -5.4], Color(1, 1, 1, 0.25), 1.5)
			_shape([-7, -11, 7, -11, 8, 5, -8, 5], Color("3c3c56"))
			_line([-6, 3, 6, -9], INK, 2.0)


func _goose(at: Vector2, grow: float) -> void:
	var p := func(numbers: Array) -> Array:
		var moved := []
		for i in numbers.size():
			moved.append(numbers[i] * grow + (at.x if i % 2 == 0 else at.y))
		return moved
	_line(p.call([-3, 15, -3, 20, -7, 20]), Color("d9702a"), 2.4 * grow)
	_line(p.call([4, 15, 4, 20, 0, 20]), Color("d9702a"), 2.4 * grow)
	_shape(p.call([-9, -4, -4, 1, 6, 1, 14, -4, 17, 1, 13, 11, 5, 16, -5, 15, -11, 9]), GOLD)
	for layer: Array in [[4.0, INK], [0.0, GOLD]]:
		_line(p.call([-7, 6, -8, -11]), layer[1], (7.4 + layer[0]) * grow)
		draw_circle(at + Vector2(-8, -13) * grow, (5.4 + layer[0] / 2.0) * grow, layer[1], true, -1.0, true)
	_shape(p.call([-12, -15, -21, -11, -12, -9]), Color("f07a2c"), 1.7 * grow)
	draw_circle(at + Vector2(-9, -14.4) * grow, 1.5 * grow, INK, true, -1.0, true)
	_line(p.call([0, 6, 5, 9, 11, 5]), Color("c98a1c"), 2.4 * grow)


## Two closed eyes and a smile.
func _sleepy(at: Vector2, grow: float) -> void:
	for s: float in [-1.0, 1.0]:
		draw_arc(at + Vector2(s * 5.2, 0) * grow, 2.5 * grow, 0.2, PI - 0.2, 8, INK, 1.8 * grow, true)
	draw_arc(at + Vector2(0, 3) * grow, 2.6 * grow, 0.3, PI - 0.3, 8, INK, 1.8 * grow, true)


func _heart(at: Vector2, big: float) -> void:
	for layer: Array in [[1.35, INK], [1.0, Color("ff5f7a")]]:
		var points := PackedVector2Array()
		for i in 28:
			var t := TAU * i / 28.0
			points.append(at + Vector2(16.0 * pow(sin(t), 3.0), -(13.0 * cos(t) - 5.0 * cos(2.0 * t) - 2.0 * cos(3.0 * t) - cos(4.0 * t))) * big * layer[0] / 14.0)
		draw_colored_polygon(points, layer[1])


func _ball(x: float, y: float, radius: float, color: Color, edge := 2.0) -> void:
	if edge > 0.0:
		draw_circle(Vector2(x, y), radius + edge, INK, true, -1.0, true)
	draw_circle(Vector2(x, y), radius, color, true, -1.0, true)


func _bedsheet(at: Vector2, grow: float) -> void:
	var sheet := []
	for i in 13:
		sheet.append_array([at.x + cos(PI + PI * i / 12.0) * 13.0 * grow, at.y + (-5 + sin(PI + PI * i / 12.0) * 13.0) * grow])
	for point: Array in [[13, 18], [8, 13], [4, 19], [0, 14], [-4, 19], [-8, 13], [-13, 18]]:
		sheet.append_array([at.x + point[0] * grow, at.y + point[1] * grow])
	_shape(sheet, WHITE)
	for s: float in [-1.0, 1.0]:
		draw_colored_polygon(_oval(at + Vector2(s * 4.6, -5) * grow, Vector2(2.4, 3.6) * grow), INK)
	draw_colored_polygon(_oval(at + Vector2(0, 4) * grow, Vector2(3.0, 4.2) * grow), INK)


func _oval(at: Vector2, half: Vector2) -> PackedVector2Array:
	var points := PackedVector2Array()
	for i in 20:
		points.append(at + Vector2.from_angle(TAU * i / 20.0) * half)
	return points


func _closed(points: PackedVector2Array, color: Color, edge: float, ink: Color) -> void:
	draw_colored_polygon(points, color)
	var line := points.duplicate()
	line.append(points[0])
	draw_polyline(line, ink, edge, true)


func _shape(numbers: Array, color: Color, edge := 2.0) -> void:
	var points := _points(numbers)
	if edge <= 0.0:
		draw_colored_polygon(points, color)
		return
	_closed(points, color, edge, INK)
	for at in points: # round corners
		draw_circle(at, edge / 2.0, INK, true, -1.0, true)


func _line(numbers: Array, color: Color, wide: float) -> void:
	var points := _points(numbers)
	draw_polyline(points, color, wide, true)
	for at in points:
		draw_circle(at, wide / 2.0, color, true, -1.0, true)


func _points(numbers: Array) -> PackedVector2Array:
	var points := PackedVector2Array()
	for i in numbers.size() / 2:
		points.append(Vector2(numbers[i * 2], numbers[i * 2 + 1]))
	return points
