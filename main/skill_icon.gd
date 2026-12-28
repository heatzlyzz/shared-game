class_name SkillIcon
extends RefCounted
## Little drawings for the skills and their branches, all in two colors. One unit is 1/40 of their width.


static func draw(on: CanvasItem, id: String, middle: Vector2, wide: float, ink: Color, paper: Color) -> void:
	on.draw_set_transform(middle, 0.0, Vector2.ONE * wide / 40.0)
	match id:
		"soles":
			_shape(on, [-13, -16, 0, -16, 1, -2, 12, 3, 16, 9, 15, 13, -13, 13], ink)
			_line(on, [-13, -9, 0.5, -9], paper, 2.5)
			_line(on, [-14, 16, 16, 16], ink, 3.0)
			_line(on, [2, 1, 6, -2], paper, 2.0)
		"tiptoe":
			for foot: Array in [[Vector2(-7, 5), -0.25], [Vector2(8, -6), 0.25]]:
				var at: Vector2 = foot[0]
				var turned := Transform2D(foot[1], at)
				on.draw_colored_polygon(turned * _oval(Vector2(0, 3), Vector2(5.2, 8)), ink)
				for toe in 4:
					on.draw_circle(turned * Vector2(-4.8 + toe * 3.2, -8.0 - 1.4 * sin((toe + 0.6) / 4.0 * PI)), 1.7, ink, true, -1.0, true)
		"windows":
			on.draw_rect(Rect2(-14, -16, 28, 30), ink)
			on.draw_rect(Rect2(-10.5, -12.5, 21, 10), paper)
			on.draw_rect(Rect2(-10.5, 1, 21, 9.5), Color(paper, 0.55))
			on.draw_rect(Rect2(-1.2, -13, 2.4, 11), ink)
			on.draw_rect(Rect2(-17, 13, 34, 4), ink)
			_shape(on, [0, -1.5, 5, 4.5, 1.8, 4.5, 1.8, 9.5, -1.8, 9.5, -1.8, 4.5, -5, 4.5], ink)
		"pajamas":
			on.draw_circle(Vector2(-3, 1), 15.0, ink, true, -1.0, true)
			on.draw_circle(Vector2(3.5, -2.5), 12.5, paper, true, -1.0, true)
			StarRow.star(on, Vector2(5, -6), 6.0, ink)
			StarRow.star(on, Vector2(12, 5), 4.0, ink)
		"talker":
			on.draw_colored_polygon(_oval(Vector2(0, -3), Vector2(17, 13)), ink)
			_shape(on, [-9, 5, 1, 8, -12, 17], ink)
			for i in 3:
				on.draw_circle(Vector2(-7 + i * 7, -3), 2.3, paper, true, -1.0, true)
		"focus":
			on.draw_rect(Rect2(-17, -9, 34, 22), ink)
			on.draw_rect(Rect2(-7, -14, 14, 6), ink)
			on.draw_circle(Vector2(0, 2), 8.2, paper, true, -1.0, true)
			on.draw_circle(Vector2(0, 2), 5.0, ink, true, -1.0, true)
			on.draw_rect(Rect2(10, -6, 4, 3), paper)
		"gut":
			on.draw_circle(Vector2(0, 11), 7.5, ink, true, -1.0, true)
			_line(on, [0, 10, 0, -13], ink, 8.0)
			on.draw_circle(Vector2(0, -13), 4.0, ink, true, -1.0, true)
			_line(on, [0, 10, 0, -6], paper, 3.0)
			on.draw_circle(Vector2(0, 11), 4.0, paper, true, -1.0, true)
			for i in 3:
				_line(on, [7, -11 + i * 6, 12, -11 + i * 6], ink, 2.2)
		"memory":
			on.draw_set_transform(middle, -0.2, Vector2.ONE * wide / 40.0)
			on.draw_rect(Rect2(-16, -14, 23, 26), ink)
			on.draw_set_transform(middle, 0.12, Vector2.ONE * wide / 40.0)
			on.draw_rect(Rect2(-10, -14, 27, 31), paper)
			on.draw_rect(Rect2(-8, -12, 23, 27), ink)
			on.draw_rect(Rect2(-5.5, -9.5, 18, 16), paper)
			_shape(on, [-5.5, 6.5, 0, -2, 4, 3, 8, -4, 12.5, 6.5], ink)
		"map":
			_line(on, [-15, -14, 15, -14, 15, 14, -15, 14, -15, -14], ink, 3.0)
			_line(on, [-2, -14, -2, -3], ink, 3.0)
			_line(on, [-2, 4, -2, 14], ink, 3.0)
			_line(on, [-2, 4, 8, 4], ink, 3.0)
			on.draw_circle(Vector2(-8.5, -6), 3.3, ink, true, -1.0, true)
			on.draw_circle(Vector2(6.5, -5), 3.3, ink, true, -1.0, true)
			on.draw_arc(Vector2(6.5, -5), 6.0, 0, TAU, 24, ink, 1.5, true)
		"haggler":
			_shape(on, [-16, -2, -2, -16, 15, -16, 15, 1, 1, 15], ink)
			on.draw_circle(Vector2(9.5, -10.5), 2.8, paper, true, -1.0, true)
			on.draw_set_transform(middle, -PI / 4.0, Vector2.ONE * wide / 40.0)
			_words(on, "½", Vector2(-1, 5.5), 18, paper)
		"gentle":
			_line(on, [-8, -8, -8, 6], ink, 5.2)
			_line(on, [-2, -13, -2, 6], ink, 5.2)
			_line(on, [4, -12, 4, 6], ink, 5.2)
			_line(on, [10, -7, 10, 6], ink, 5.0)
			for tip: Vector2 in [Vector2(-8, -8), Vector2(-2, -13), Vector2(4, -12), Vector2(10, -7), Vector2(-15, 1)]:
				on.draw_circle(tip, 2.6, ink, true, -1.0, true)
			_line(on, [-15, 1, -7, 10], ink, 5.2)
			_shape(on, [-10.6, 2, 12.5, 2, 11, 12, 7, 15, -5, 15], ink)
			_line(on, [-6, 11.5, 8.5, 11.5], paper, 2.2)
		"quick":
			_shape(on, [4, -17, -11, 3, -1, 3, -4, 17, 12, -4, 2, -4], ink)
			_line(on, [-17, -8, -9, -8], ink, 2.4)
			_line(on, [-18, 10, -9, 10], ink, 2.4)
		"steady":
			for ring: Array in [[16.0, ink], [12.5, paper], [9.0, ink], [5.5, paper], [2.6, ink]]:
				on.draw_circle(Vector2.ZERO, ring[0], ring[1], true, -1.0, true)
		"insured":
			_shape(on, [0, -17, 14, -12, 13, 3, 8, 11, 0, 17, -8, 11, -13, 3, -14, -12], ink)
			_line(on, [-6, 0, -1, 5, 7, -6], paper, 3.6)
		"tips":
			on.draw_circle(Vector2(0, 0), 16.0, ink, true, -1.0, true)
			on.draw_arc(Vector2.ZERO, 12.6, 0, TAU, 40, paper, 1.8, true)
			_words(on, "$", Vector2(0, 7), 20, paper)
		"climber":
			_line(on, [-15, -17, -15, 17], ink, 3.4)
			_line(on, [15, -17, 15, 17], ink, 3.4)
			_line(on, [-17, -16, 17, -16], ink, 3.4)
			_shape(on, [-10, 6, 1, -4, -6, -4, -6, -10, 11, -10, 11, 7, 5, 7, 5, 0, -6, 11], ink)
		"ghost":
			var sheet := PackedVector2Array()
			for i in 17:
				sheet.append(Vector2(0, -4) + Vector2.from_angle(PI + i / 16.0 * PI) * 13.0)
			sheet.append_array(_points([13, 16, 8.5, 11, 4.3, 16, 0, 11, -4.3, 16, -8.5, 11, -13, 16]))
			on.draw_colored_polygon(sheet, ink)
			for side: float in [-1.0, 1.0]:
				on.draw_colored_polygon(_oval(Vector2(side * 5.0, -5), Vector2(2.7, 4)), paper)
			on.draw_colored_polygon(_oval(Vector2(0, 4), Vector2(2.4, 3)), paper)
		"recall":
			on.draw_arc(Vector2.ZERO, 14.0, -PI * 0.35, PI * 1.35, 40, ink, 3.6, true)
			_shape(on, [-13, -17, -2, -13, -11, -5], ink)
			on.draw_rect(Rect2(-7.5, -6, 15, 12), ink)
			on.draw_rect(Rect2(-5.5, -4, 11, 8), paper)
			_shape(on, [-5.5, 4, -1.5, -1.5, 1, 1.5, 2.8, -0.5, 5.5, 4], ink)
		"fuse":
			on.draw_rect(Rect2(-9, -16, 18, 32), ink)
			on.draw_rect(Rect2(-6, -13, 12, 26), paper)
			on.draw_rect(Rect2(-3.4, 0, 6.8, 10), ink)
			_line(on, [0, -9, 0, -4], ink, 2.0)
			for side: float in [-1.0, 1.0]:
				_line(on, [side * 13, -5, side * 17, -8], ink, 2.4)
				_line(on, [side * 13, 1, side * 18, 1], ink, 2.4)
				_line(on, [side * 13, 7, side * 17, 10], ink, 2.4)
		"arms":
			_line(on, [-17, 9, 5, 9], ink, 5.5)
			_shape(on, [3, 4, 10, 1, 17, 3, 17, 6, 11, 7, 17, 9.5, 16, 13, 9, 14.5, 3, 14], ink)
			_line(on, [-13, -9, 12, -9], ink, 3.0)
			_shape(on, [10, -15, 18, -9, 10, -3], ink)
			_shape(on, [-10, -15, -18, -9, -10, -3], ink)
		"magnet":
			var bow := PackedVector2Array()
			for i in 17:
				bow.append(Vector2(0, 3) + Vector2.from_angle(i / 16.0 * PI) * 13.0)
			bow.append_array(_points([-13, -10, -5.5, -10]))
			for i in 17:
				bow.append(Vector2(0, 3) + Vector2.from_angle(PI - i / 16.0 * PI) * 5.5)
			bow.append_array(_points([5.5, -10, 13, -10]))
			on.draw_colored_polygon(bow, ink)
			on.draw_rect(Rect2(-13.5, -6, 8.5, 2.6), paper)
			on.draw_rect(Rect2(5, -6, 8.5, 2.6), paper)
			StarRow.star(on, Vector2(0, -12), 5.5, ink)
		"animal":
			on.draw_colored_polygon(_oval(Vector2(0, 7), Vector2(9.5, 7.8)), ink)
			for toe: Array in [[-12.0, -1.0, 3.5], [-5.0, -8.0, 3.9], [5.0, -8.0, 3.9], [12.0, -1.0, 3.5]]:
				on.draw_colored_polygon(_oval(Vector2(toe[0], toe[1]), Vector2(toe[2], toe[2] * 1.35)), ink)
		"belly":
			_line(on, [-9, 6, 9, -6], ink, 6.0)
			for end: Vector2 in [Vector2(-13, 5), Vector2(-9, 11), Vector2(13, -5), Vector2(9, -11)]:
				on.draw_circle(end, 5.0, ink, true, -1.0, true)
			_heart(on, Vector2(-8, -10), 6.0, ink)
			_heart(on, Vector2(10, 10), 4.6, ink)
		"songbird":
			on.draw_circle(Vector2(-3, 2), 9.5, ink, true, -1.0, true)
			on.draw_circle(Vector2(3, -6), 6.6, ink, true, -1.0, true)
			_shape(on, [8, -9, 16, -5, 8, -3], ink)
			_shape(on, [-9, -2, -19, -6, -14, 7], ink)
			on.draw_circle(Vector2(4.4, -7), 1.7, paper, true, -1.0, true)
			_shape(on, [-10, 1, 1, 0, -3, 8], paper)
			_line(on, [-5, 10, -6, 16], ink, 2.0)
			_line(on, [0, 10, 0, 16], ink, 2.0)
			_line(on, [13, 3, 13, 13], ink, 2.0)
			on.draw_circle(Vector2(11, 13), 3.0, ink, true, -1.0, true)
		"lullaby":
			_line(on, [-8, 10, -8, -12, 11, -16, 11, 6], ink, 3.6)
			_line(on, [-8, -7, 11, -11], ink, 3.6)
			on.draw_colored_polygon(_oval(Vector2(-12, 11), Vector2(5.6, 4.4)), ink)
			on.draw_colored_polygon(_oval(Vector2(7, 7), Vector2(5.6, 4.4)), ink)
		"sandman":
			_shape(on, [-12, -17, 12, -17, 12, -13, 9.5, -11, 2, 0, 9.5, 11, 12, 13, 12, 17, -12, 17, -12, 13, -9.5, 11, -2, 0, -9.5, -11, -12, -13], ink)
			_shape(on, [-5, -9, 5, -9, 0, -2.5], paper)
			_shape(on, [-6, 12, 0, 5, 6, 12], paper)
		"school":
			_shape(on, [0, -14, 19, -5, 0, 4, -19, -5], ink)
			_shape(on, [-10, 1.5, 0, 6.5, 10, 1.5, 10, 9, 5, 13, -5, 13, -10, 9], ink)
			_line(on, [15.5, -4, 15.5, 9], ink, 2.2)
			on.draw_circle(Vector2(15.5, 10), 3.0, ink, true, -1.0, true)
		"early":
			_line(on, [-18, 9, 18, 9], ink, 3.2)
			var sun := PackedVector2Array()
			for i in 17:
				sun.append(Vector2(0, 6) + Vector2.from_angle(PI + i / 16.0 * PI) * 9.0)
			on.draw_colored_polygon(sun, ink)
			for i in 5:
				var way := Vector2.from_angle(PI + (i + 0.5) / 5.0 * PI)
				on.draw_line(Vector2(0, 6) + way * 12.5, Vector2(0, 6) + way * 18.5, ink, 3.0, true)
			_line(on, [-10, 15, 10, 15], ink, 3.0)
		"bargain":
			_shape(on, [-13, -6, 13, -6, 15.5, 17, -15.5, 17], ink)
			on.draw_arc(Vector2(0, -6), 7.0, PI, TAU, 20, ink, 3.2, true)
			_words(on, "%", Vector2(0, 12), 18, paper)
		"lawyer":
			_line(on, [0, -16, 0, 13], ink, 3.2)
			_line(on, [-14, -10, 14, -10], ink, 3.2)
			_line(on, [-9, 15, 9, 15], ink, 4.0)
			for side: float in [-1.0, 1.0]:
				_line(on, [side * 13, -10, side * 13 - 5, 2], ink, 1.8)
				_line(on, [side * 13, -10, side * 13 + 5, 2], ink, 1.8)
				_shape(on, [side * 13 - 6.5, 2, side * 13 + 6.5, 2, side * 13 + 3, 7, side * 13 - 3, 7], ink)
			on.draw_circle(Vector2(0, -16), 2.8, ink, true, -1.0, true)
		"shadow":
			on.draw_circle(Vector2(-2, 0), 16.0, ink, true, -1.0, true)
			on.draw_circle(Vector2(5, -4), 13.5, paper, true, -1.0, true)
			StarRow.star(on, Vector2(8, -5), 6.0, ink)
		"brain":
			on.draw_circle(Vector2(0, -4), 12.5, ink, true, -1.0, true)
			on.draw_rect(Rect2(-6, 5, 12, 5), ink)
			_line(on, [-5.5, 12.5, 5.5, 12.5], ink, 2.6)
			_line(on, [-3.5, 16.5, 3.5, 16.5], ink, 2.6)
			_line(on, [-5, -4, -2, 0, 0, -5, 2, 0, 5, -4], paper, 2.2)
		"hands":
			draw(on, "gentle", middle, wide, ink, paper)
		"charm":
			_heart(on, Vector2(0, 0), 16.0, ink)
			on.draw_arc(Vector2(-6, -5), 5.0, PI, PI * 1.6, 10, paper, 2.6, true)
		"business":
			on.draw_rect(Rect2(-16, -8, 32, 22), ink)
			_line(on, [-6, -8, -6, -14, 6, -14, 6, -8], ink, 3.0)
			_line(on, [-16, 2, 16, 2], paper, 2.0)
			on.draw_rect(Rect2(-3, -1, 6, 6), paper)
			on.draw_rect(Rect2(-1.4, 0.6, 2.8, 2.8), ink)
	on.draw_set_transform(Vector2.ZERO)


static func _shape(on: CanvasItem, numbers: Array, color: Color) -> void:
	on.draw_colored_polygon(_points(numbers), color)


static func _line(on: CanvasItem, numbers: Array, color: Color, wide: float) -> void:
	on.draw_polyline(_points(numbers), color, wide, true)


static func _points(numbers: Array) -> PackedVector2Array:
	var made := PackedVector2Array()
	for i in range(0, numbers.size(), 2):
		made.append(Vector2(numbers[i], numbers[i + 1]))
	return made


static func _oval(middle: Vector2, half: Vector2) -> PackedVector2Array:
	var made := PackedVector2Array()
	for i in 32:
		made.append(middle + Vector2.from_angle(i / 32.0 * TAU) * half)
	return made


static func _words(on: CanvasItem, text: String, at: Vector2, font_size: int, color: Color) -> void:
	on.draw_string(UiLook.heading(), at - Vector2(20, 0), text, HORIZONTAL_ALIGNMENT_CENTER, 40, font_size, color)


static func _heart(on: CanvasItem, middle: Vector2, half: float, color: Color) -> void:
	var made := PackedVector2Array()
	for i in 40:
		var a := i / 40.0 * TAU
		made.append(middle + Vector2(16.0 * pow(sin(a), 3.0), -13.0 * cos(a) + 5.0 * cos(2.0 * a) + 2.0 * cos(3.0 * a) + cos(4.0 * a)) * half / 16.0)
	on.draw_colored_polygon(made, color)
