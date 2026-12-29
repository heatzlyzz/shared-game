class_name PerkPicture
extends Control
## A small drawing of something the crew can take along, on a field of 64 by 64.

const EDGE := 2.6

var id := ""


func _init(what: String, wide: float) -> void:
	id = what
	custom_minimum_size = Vector2.ONE * wide
	size = custom_minimum_size
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _draw() -> void:
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE * size.x / 64.0)
	match id:
		"espresso":
			for i in 3: # steam that shakes
				_line([Vector2(22 + i * 8, 19), Vector2(25 + i * 8, 15), Vector2(21 + i * 8, 10), Vector2(24 + i * 8, 5)], Color("8d95ad"), 2.6)
			draw_arc(Vector2(47, 34), 7.5, -1.7, 1.7, 14, UiLook.INK, 7.5, true)
			draw_arc(Vector2(47, 34), 7.5, -1.6, 1.6, 14, UiLook.CREAM, 3.0, true)
			_shape([Vector2(14, 24), Vector2(48, 24), Vector2(44, 48), Vector2(18, 48)], UiLook.CREAM)
			_shape([Vector2(16, 26), Vector2(46, 26), Vector2(45.4, 30), Vector2(16.6, 30)], Color("5a3420"))
			_oval(Vector2(31, 52), Vector2(24, 4.5), UiLook.SKY)
			for side: float in [-1.0, 1.0]:
				_dot(Vector2(31 + side * 6, 37), 4.4, Color.WHITE)
				draw_circle(Vector2(31 + side * 6, 37), 1.5, UiLook.INK, true, -1.0, true)
		"slippers":
			for at: Vector2 in [Vector2(4, 0), Vector2(26, 9)]:
				for ear: Array in [[-0.35, 13.0], [0.12, 18.0]]:
					var foot := at + Vector2(ear[1], 26)
					var tip := foot + Vector2(sin(ear[0]) * 19.0, -cos(ear[0]) * 19.0)
					draw_line(foot, tip, UiLook.INK, 10.4, true)
					draw_circle(tip, 5.2, UiLook.INK, true, -1.0, true)
					draw_line(foot, tip, UiLook.PINK, 5.4, true)
					draw_circle(tip, 2.7, UiLook.PINK, true, -1.0, true)
				_oval(at + Vector2(17, 35), Vector2(15.5, 10.5), UiLook.PINK)
				_oval(at + Vector2(22, 31), Vector2(8, 5), Color("6b3550"))
				draw_circle(at + Vector2(8, 32), 1.8, UiLook.INK, true, -1.0, true)
				draw_circle(at + Vector2(4.2, 37), 2.2, UiLook.CORAL, true, -1.0, true)
		"rooster":
			_shape([Vector2(38, 34), Vector2(58, 12), Vector2(60, 26), Vector2(56, 40), Vector2(44, 48)], Color("2f7f6a"))
			_oval(Vector2(33, 42), Vector2(18, 13), Color("d9662f"))
			_shape([Vector2(14, 16), Vector2(28, 14), Vector2(36, 34), Vector2(18, 40)], UiLook.SUN)
			for at: Vector2 in [Vector2(14, 9), Vector2(20, 6), Vector2(26, 9)]:
				_dot(at, 4.6, UiLook.BLOOD)
			_dot(Vector2(20, 17), 8.4, UiLook.SUN)
			_shape([Vector2(12.5, 15), Vector2(3, 19), Vector2(12.5, 21.5)], Color("f08a2a"))
			_oval(Vector2(13.4, 27), Vector2(3, 4.6), UiLook.BLOOD)
			_line([Vector2(16.5, 15.5), Vector2(21.5, 15.5)], UiLook.INK, 2.4) # one eye shut: a deal is a deal
			_line([Vector2(28, 54), Vector2(28, 61), Vector2(23, 61)], UiLook.INK, 2.6)
			_line([Vector2(38, 54), Vector2(38, 61), Vector2(33, 61)], UiLook.INK, 2.6)
			_shape([Vector2(44, 48), Vector2(62, 45), Vector2(63, 55), Vector2(45, 58)], UiLook.MINT)
			_text("$", Vector2(49, 56), 11)
		"parrot":
			_line([Vector2(8, 56), Vector2(56, 56)], Color("8a5a2c"), 5.0)
			_shape([Vector2(28, 44), Vector2(40, 44), Vector2(40, 62), Vector2(34, 58), Vector2(28, 63)], UiLook.BLOOD)
			_oval(Vector2(34, 34), Vector2(14, 19), Color("35a862"))
			_oval(Vector2(41, 38), Vector2(8, 13), Color("2f62a8"))
			_dot(Vector2(30, 17), 11.5, Color("35a862"))
			_dot(Vector2(27, 15.5), 5.6, Color.WHITE)
			draw_circle(Vector2(26, 15.5), 2.2, UiLook.INK, true, -1.0, true)
			_shape([Vector2(20, 14), Vector2(10, 15), Vector2(11, 25), Vector2(18, 21)], UiLook.SUN)
			_text("!", Vector2(1, 17), 18, UiLook.BLOOD)
			_text("!", Vector2(6, 11), 13, UiLook.BLOOD)
		"ruler":
			var bend := []
			for i in 15:
				bend.append(Vector2(5 + i * 3.8, 34 + sin(i * 0.62) * 11.0))
			_line(bend, UiLook.INK, 20.0)
			_line(bend, UiLook.SUN, 15.0)
			for i in range(1, 14):
				var along: Vector2 = (bend[i + 1] - bend[i - 1]).normalized()
				var up := Vector2(along.y, -along.x)
				draw_line(bend[i] + up * 7.0, bend[i] + up * (0.5 if i % 3 == 0 else 3.5), UiLook.INK, 1.7, true)
		"lawyer":
			_line([Vector2(24, 22), Vector2(24, 14), Vector2(40, 14), Vector2(40, 22)], UiLook.INK, 4.6)
			_shape([Vector2(7, 21), Vector2(57, 21), Vector2(59, 52), Vector2(5, 52)], Color("9a5a30"))
			_shape([Vector2(7, 21), Vector2(57, 21), Vector2(58, 34), Vector2(6, 34)], Color("b8713f"))
			_shape([Vector2(27, 30), Vector2(37, 30), Vector2(37, 39), Vector2(27, 39)], UiLook.SUN)
			_shape([Vector2(41, 9), Vector2(54, 5), Vector2(59, 21), Vector2(45, 21)], UiLook.PAPER)
			_line([Vector2(46, 11), Vector2(54, 8.6)], UiLook.FADED, 1.6)
			_line([Vector2(47, 15), Vector2(55, 12.6)], UiLook.FADED, 1.6)
			_text("LARRY", Vector2(13, 49), 11, UiLook.CREAM)
		"milk":
			_shape([Vector2(17, 14), Vector2(47, 14), Vector2(43, 58), Vector2(21, 58)], Color("d7ecff"))
			_shape([Vector2(18.6, 25), Vector2(45.4, 25), Vector2(42, 56), Vector2(22, 56)], Color.WHITE)
			for i in 3:
				_text("z", Vector2(41 + i * 6, 14 - i * 3), 11 + i * 3, Color("2f62a8"))
			for side: float in [-1.0, 1.0]:
				draw_arc(Vector2(32 + side * 5.5, 37), 3.4, 0.2, PI - 0.2, 10, UiLook.INK, 2.0, true)
			draw_arc(Vector2(32, 44), 3.2, 0.2, PI - 0.2, 10, UiLook.INK, 2.0, true)
		"sausages":
			for i in 3:
				var at := Vector2(13 + i * 16, 17 + 4.0 * sin(i * 2.0))
				draw_line(at, at + Vector2(3, 17), UiLook.INK, 14.6, true)
				for end: Vector2 in [at, at + Vector2(3, 17)]:
					draw_circle(end, 7.3, UiLook.INK, true, -1.0, true)
				draw_line(at, at + Vector2(3, 17), Color("c4543c"), 9.6, true)
				for end: Vector2 in [at, at + Vector2(3, 17)]:
					draw_circle(end, 4.8, Color("c4543c"), true, -1.0, true)
				draw_line(at + Vector2(-2, 1), at + Vector2(0, 12), Color(1, 1, 1, 0.45), 2.0, true)
			_shape([Vector2(5, 33), Vector2(59, 33), Vector2(55, 60), Vector2(9, 60)], Color("4a5590"))
			_line([Vector2(9, 38), Vector2(55, 38)], UiLook.CREAM, 1.4)
		"danger":
			_shape([Vector2(25, 15), Vector2(39, 15), Vector2(43, 7), Vector2(32, 10), Vector2(21, 7)], Color("cfa36a"))
			_oval(Vector2(32, 39), Vector2(23, 21), Color("cfa36a"))
			_line([Vector2(23, 18), Vector2(41, 18)], UiLook.BLOOD, 4.0)
			_shape([Vector2(32, 25), Vector2(47, 51), Vector2(17, 51)], UiLook.SUN)
			_text("!", Vector2(28.4, 49), 22)
		"radio":
			_line([Vector2(44, 22), Vector2(56, 4)], UiLook.INK, 2.6)
			_dot(Vector2(56, 4), 3.0, UiLook.CORAL)
			_shape([Vector2(5, 21), Vector2(59, 21), Vector2(59, 54), Vector2(5, 54)], UiLook.CORAL)
			for x: float in [18.0, 46.0]:
				_dot(Vector2(x, 40), 9.6, Color("3a3f63"))
				_dot(Vector2(x, 40), 3.6, UiLook.CREAM)
			_shape([Vector2(17, 25), Vector2(47, 25), Vector2(47, 29), Vector2(17, 29)], UiLook.CREAM)
			for at: Vector2 in [Vector2(12, 12), Vector2(28, 8)]:
				_line([at + Vector2(4, 0), at + Vector2(4, -7), at + Vector2(9, -5)], UiLook.INK, 2.2)
				draw_circle(at + Vector2(1.6, 0.6), 3.0, UiLook.INK, true, -1.0, true)


func _shape(points: Array, paint: Color) -> void:
	var outline := PackedVector2Array(points)
	draw_colored_polygon(outline, paint)
	outline.append(outline[0])
	outline.append(outline[1])
	draw_polyline(outline, UiLook.INK, EDGE, true)


func _line(points: Array, paint: Color, wide: float) -> void:
	draw_polyline(PackedVector2Array(points), paint, wide, true)


func _dot(at: Vector2, radius: float, paint: Color) -> void:
	draw_circle(at, radius, UiLook.INK, true, -1.0, true)
	draw_circle(at, radius - EDGE * 0.8, paint, true, -1.0, true)


func _oval(at: Vector2, half: Vector2, paint: Color) -> void:
	var points := []
	for i in 28:
		points.append(at + Vector2.from_angle(TAU * i / 28.0) * half)
	_shape(points, paint)


func _text(text: String, at: Vector2, font_size: int, paint := UiLook.INK) -> void:
	draw_string(UiLook.heading(), at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, paint)
