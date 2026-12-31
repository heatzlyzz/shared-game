class_name UiIcon
extends Control
## Small pictures for buttons, drawn with a thick ink outline. They are made on a field of 32 by 32.

var id := ""
var color := UiLook.INK
var fill := UiLook.CREAM


func _init(what: String, wide := 32.0, ink := UiLook.INK, inside := UiLook.CREAM) -> void:
	id = what
	color = ink
	fill = inside
	custom_minimum_size = Vector2(wide, wide)
	size = custom_minimum_size
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func paint(ink: Color, inside: Color) -> void:
	color = ink
	fill = inside
	queue_redraw()


func _draw() -> void:
	draw_set_transform(size / 2.0 - Vector2.ONE * size.x / 2.0, 0.0, Vector2.ONE * size.x / 32.0)
	match id:
		"one": _burglar(Vector2(16, 0), 1.0)
		"crew":
			_burglar(Vector2(7.2, 1.0), 0.76)
			_burglar(Vector2(24.8, 8.0), 0.76)
		"trophy":
			for s: float in [-1.0, 1.0]:
				draw_arc(Vector2(16 + s * 8, 10), 5.0, 0, TAU, 20, color, 2.6, true)
			_shape([Vector2(8, 4), Vector2(24, 4), Vector2(22.5, 14), Vector2(18, 19), Vector2(14, 19), Vector2(9.5, 14)])
			_shape([Vector2(14.3, 19), Vector2(17.7, 19), Vector2(18.4, 24), Vector2(13.6, 24)])
			_shape([Vector2(9.5, 24), Vector2(22.5, 24), Vector2(23.5, 29), Vector2(8.5, 29)])
			_star(Vector2(16, 10.4), 4.2, color)
		"skills":
			for way: Array in [[Vector2(16, 17), Vector2(6, 25)], [Vector2(16, 17), Vector2(26, 25)], [Vector2(16, 17), Vector2(16, 6)]]:
				draw_line(way[0], way[1], color, 3.0, true)
			for at: Vector2 in [Vector2(6, 25), Vector2(26, 25), Vector2(16, 17.5)]:
				_dot(at, 4.6)
			_star(Vector2(16, 7), 8.4, color)
			_star(Vector2(16, 7), 5.4, fill)
		"shop":
			draw_arc(Vector2(16, 10), 5.6, PI, TAU, 18, color, 3.0, true)
			_shape([Vector2(6, 10), Vector2(26, 10), Vector2(28, 28.5), Vector2(4, 28.5)])
			for s: float in [-1.0, 1.0]:
				draw_circle(Vector2(16 + s * 4.6, 18), 3.5, color, true, -1.0, true)
				draw_circle(Vector2(16 + s * 4.6, 18), 1.5, fill, true, -1.0, true)
			draw_line(Vector2(12, 18), Vector2(20, 18), color, 2.4, true)
		"mic":
			draw_arc(Vector2(16, 14), 9.0, 0.0, PI, 20, color, 3.0, true)
			draw_line(Vector2(16, 23), Vector2(16, 28), color, 3.0, true)
			draw_line(Vector2(10, 28.6), Vector2(22, 28.6), color, 3.2, true)
			_shape([Vector2(11.4, 6), Vector2(13.6, 3.4), Vector2(18.4, 3.4), Vector2(20.6, 6), Vector2(20.6, 15), Vector2(18.4, 18), Vector2(13.6, 18), Vector2(11.4, 15)])
			for y: float in [8.0, 12.0]:
				draw_line(Vector2(13, y), Vector2(19, y), color, 1.6, true)
		"settings":
			for i in 8:
				var way := Vector2.from_angle(TAU * i / 8.0)
				draw_line(Vector2(16, 16) + way * 7.0, Vector2(16, 16) + way * 13.6, color, 7.0, true)
			for i in 8:
				var way := Vector2.from_angle(TAU * i / 8.0)
				draw_line(Vector2(16, 16) + way * 7.0, Vector2(16, 16) + way * 11.8, fill, 3.4, true)
			_dot(Vector2(16, 16), 9.4)
			draw_circle(Vector2(16, 16), 3.7, color, true, -1.0, true)
		"quit":
			_shape([Vector2(6, 3.5), Vector2(21, 3.5), Vector2(21, 28.5), Vector2(6, 28.5)])
			draw_circle(Vector2(17.4, 16.5), 1.7, color, true, -1.0, true)
			draw_line(Vector2(19, 16.5), Vector2(29, 16.5), color, 3.2, true)
			draw_polyline(PackedVector2Array([Vector2(25, 12), Vector2(29.4, 16.5), Vector2(25, 21)]), color, 3.2, true)
		"movie":
			_shape([Vector2(4, 13), Vector2(28, 13), Vector2(28, 28), Vector2(4, 28)])
			_shape([Vector2(3.4, 8), Vector2(27, 3), Vector2(28.2, 8.2), Vector2(4.6, 13)])
			for i in 3:
				draw_line(Vector2(9.0 + i * 7, 7.4 - i * 1.4), Vector2(11.4 + i * 7, 11.0 - i * 1.4), color, 2.6, true)
			_shape([Vector2(13.4, 16.6), Vector2(20, 20.5), Vector2(13.4, 24.4)], color)
		"play": _shape([Vector2(7, 3), Vector2(28.5, 16), Vector2(7, 29)])
		"house":
			_shape([Vector2(6.5, 15), Vector2(25.5, 15), Vector2(25.5, 28.5), Vector2(6.5, 28.5)])
			_shape([Vector2(3, 16), Vector2(16, 3.5), Vector2(29, 16)])
			_shape([Vector2(13.2, 20), Vector2(18.8, 20), Vector2(18.8, 28.5), Vector2(13.2, 28.5)], color)
		"star":
			_star(Vector2(16, 17), 15.0, color)
			_star(Vector2(16, 17), 10.8, fill)
		"money":
			for i in 3:
				_oval(Vector2(16, 25 - i * 6.4), Vector2(12, 5.2))
			_oval(Vector2(16, 9.6), Vector2(12, 5.6))
			draw_line(Vector2(16, 6.8), Vector2(16, 12.4), color, 2.4, true)
		"job":
			_shape([Vector2(5.5, 5), Vector2(26.5, 5), Vector2(26.5, 29), Vector2(5.5, 29)])
			_shape([Vector2(11, 2.6), Vector2(21, 2.6), Vector2(21, 7.8), Vector2(11, 7.8)], color)
			for y: float in [13.0, 18.5, 24.0]:
				draw_line(Vector2(10, y), Vector2(22, y), color, 2.3, true)
		"photo":
			_shape([Vector2(4, 4), Vector2(28, 4), Vector2(28, 28), Vector2(4, 28)])
			_shape([Vector2(7.5, 7.5), Vector2(24.5, 7.5), Vector2(24.5, 21), Vector2(7.5, 21)], color)
			draw_circle(Vector2(12.6, 12), 2.3, fill, true, -1.0, true)
			_shape([Vector2(9.5, 20.3), Vector2(16, 13.6), Vector2(22.8, 20.3)], fill, false)
		"music":
			draw_polyline(PackedVector2Array([Vector2(11, 24), Vector2(11, 6.5), Vector2(26, 3.5), Vector2(26, 21)]), color, 3.0, true)
			draw_line(Vector2(11, 11), Vector2(26, 8), color, 4.4, true)
			_oval(Vector2(8, 24.6), Vector2(5.6, 4.6))
			_oval(Vector2(23, 21.6), Vector2(5.6, 4.6))
		"sound":
			_shape([Vector2(3, 11.5), Vector2(9, 11.5), Vector2(17, 4.5), Vector2(17, 27.5), Vector2(9, 20.5), Vector2(3, 20.5)])
			for r: float in [5.5, 11.0]:
				draw_arc(Vector2(17.5, 16), r, -0.8, 0.8, 12, color, 2.8, true)
		"mouse":
			draw_polyline(PackedVector2Array([Vector2(16, 6), Vector2(17.5, 3), Vector2(21, 2), Vector2(24, 3.5)]), color, 2.2, true)
			var body := []
			for i in 24:
				body.append(Vector2(16, 18) + Vector2(cos(TAU * i / 24.0) * 8.6, sin(TAU * i / 24.0) * 11.6))
			_shape(body)
			draw_line(Vector2(8, 15.4), Vector2(24, 15.4), color, 2.2, true)
			draw_line(Vector2(16, 7), Vector2(16, 15), color, 2.2, true)
			draw_line(Vector2(16, 10), Vector2(16, 12.4), color, 4.0, true)
		"ghost":
			var sheet := []
			for i in 13:
				sheet.append(Vector2(16, 13) + Vector2(cos(PI + PI * i / 12.0), sin(PI + PI * i / 12.0)) * 10.0)
			for point: Vector2 in [Vector2(27, 29), Vector2(21.5, 25), Vector2(16, 29), Vector2(10.5, 25), Vector2(5, 29)]:
				sheet.append(point)
			_shape(sheet)
			for s: float in [-1.0, 1.0]:
				draw_circle(Vector2(16 + s * 3.8, 12.6), 2.2, color, true, -1.0, true)
			draw_circle(Vector2(16, 19), 2.4, color, true, -1.0, true)
		"screen":
			_shape([Vector2(3, 5), Vector2(29, 5), Vector2(29, 22), Vector2(3, 22)])
			_shape([Vector2(13, 22), Vector2(19, 22), Vector2(22, 28.5), Vector2(10, 28.5)])
			for s: float in [-1.0, 1.0]:
				draw_polyline(PackedVector2Array([Vector2(16 + s * 9.4, 13), Vector2(16 + s * 9.4, 8.6), Vector2(16 + s * 4.6, 8.6)]), color, 2.0, true)
		"spark":
			for spark: Array in [[Vector2(13, 18), 12.5], [Vector2(25.5, 7.5), 6.5]]:
				for layer: Array in [[spark[1], color], [spark[1] * 0.62, fill]]:
					var points := PackedVector2Array()
					for i in 8:
						points.append(spark[0] + Vector2.from_angle(TAU * i / 8.0) * layer[0] * (1.0 if i % 2 == 0 else 0.34))
					draw_colored_polygon(points, layer[1])
		"hat":
			_shape([Vector2(9, 5.5), Vector2(23, 4.5), Vector2(22.4, 21), Vector2(9.6, 21)])
			draw_line(Vector2(9.6, 17), Vector2(22.4, 17), color, 4.4, true)
			_oval(Vector2(16, 23.6), Vector2(13.6, 4.4))
		"mask":
			_shape([Vector2(3, 10), Vector2(10, 7.6), Vector2(16, 10), Vector2(22, 7.6), Vector2(29, 10), Vector2(28, 18), Vector2(23, 22.5), Vector2(18, 20.6), Vector2(16, 18), Vector2(14, 20.6), Vector2(9, 22.5), Vector2(4, 18)], color)
			for s: float in [-1.0, 1.0]:
				draw_circle(Vector2(16 + s * 6.4, 14.8), 3.5, fill, true, -1.0, true)
				draw_circle(Vector2(16 + s * 6.0, 14.8), 1.4, color, true, -1.0, true)
		"shirt":
			_shape([Vector2(11, 5), Vector2(21, 5), Vector2(29.4, 11), Vector2(26, 17), Vector2(23, 15.4), Vector2(23, 28), Vector2(9, 28), Vector2(9, 15.4), Vector2(6, 17), Vector2(2.6, 11)])
			for y: float in [15.4, 21.0, 26.0]:
				draw_line(Vector2(9.4, y), Vector2(22.6, y), color, 2.7, true)
			draw_arc(Vector2(16, 5), 3.6, 0.2, PI - 0.2, 10, color, 2.2, true)
		"sack":
			_shape([Vector2(13, 9), Vector2(19, 9), Vector2(26, 16), Vector2(28, 23.5), Vector2(24, 28.6), Vector2(8, 28.6), Vector2(4, 23.5), Vector2(6, 16)])
			_shape([Vector2(10.6, 3.4), Vector2(16, 5), Vector2(21.4, 3.4), Vector2(19, 9), Vector2(13, 9)])
			draw_line(Vector2(12, 9.4), Vector2(20, 9.4), color, 3.4, true)
			_star(Vector2(16, 19.6), 5.6, color)
		"back":
			draw_line(Vector2(6, 16), Vector2(28, 16), color, 4.6, true)
			draw_polyline(PackedVector2Array([Vector2(14, 7), Vector2(5, 16), Vector2(14, 25)]), color, 4.6, true)
		"body":
			_shape([Vector2(9, 11), Vector2(23, 11), Vector2(25, 21), Vector2(21, 22), Vector2(20.4, 29.5), Vector2(11.6, 29.5), Vector2(11, 22), Vector2(7, 21)])
			_dot(Vector2(16, 6.6), 5.2)
		"hair":
			_dot(Vector2(16, 18.5), 9.4)
			for i in 7:
				_dot(Vector2(16, 17.5) + Vector2.from_angle(PI + PI * i / 6.0) * 9.6, 4.6)
			for s: float in [-1.0, 1.0]:
				draw_circle(Vector2(16 + s * 3.6, 20), 1.6, color, true, -1.0, true)
		"dye":
			_shape([Vector2(9, 10), Vector2(23, 10), Vector2(25, 14), Vector2(25, 28.5), Vector2(7, 28.5), Vector2(7, 14)])
			_shape([Vector2(8.4, 18), Vector2(13, 16.4), Vector2(19, 19.4), Vector2(23.6, 17.6), Vector2(23.6, 27.2), Vector2(8.4, 27.2)], Color("d1532a"), false)
			_shape([Vector2(10.5, 3.6), Vector2(21.5, 3.6), Vector2(21.5, 10), Vector2(10.5, 10)], Color("b98250"))
		"move":
			for line: Array in [[Vector2(16, 13), Vector2(16, 20)], [Vector2(16, 13.5), Vector2(6.5, 6)], [Vector2(16, 13.5), Vector2(25, 9), Vector2(28, 3)], [Vector2(16, 20), Vector2(9, 24), Vector2(10, 30)], [Vector2(16, 20), Vector2(23, 23), Vector2(27, 28)]]:
				draw_polyline(PackedVector2Array(line), color, 4.4, true)
			_dot(Vector2(16, 7), 4.8)
		"dice":
			_shape([Vector2(16, 2.6), Vector2(28.6, 9), Vector2(28.6, 22.6), Vector2(16, 29.4), Vector2(3.4, 22.6), Vector2(3.4, 9)])
			draw_polyline(PackedVector2Array([Vector2(3.4, 9), Vector2(16, 15.4), Vector2(28.6, 9)]), color, 2.4, true)
			draw_line(Vector2(16, 15.4), Vector2(16, 29.4), color, 2.4, true)
			for at: Vector2 in [Vector2(16, 9), Vector2(7.4, 15.6), Vector2(11.8, 22.6), Vector2(20.4, 18.4), Vector2(24.6, 16.4), Vector2(20.4, 24.6), Vector2(24.6, 22.4)]:
				draw_circle(at, 1.8, color, true, -1.0, true)
		"undo":
			draw_arc(Vector2(17, 18), 9.0, -PI * 0.75, PI * 0.72, 24, color, 4.2, true)
			draw_colored_polygon(PackedVector2Array([Vector2(3, 11.6), Vector2(15, 3), Vector2(15.6, 17)]), color)
		"lock":
			draw_arc(Vector2(16, 12), 6.4, PI, TAU, 18, color, 3.4, true)
			_shape([Vector2(6, 13), Vector2(26, 13), Vector2(26, 28.5), Vector2(6, 28.5)])
			draw_circle(Vector2(16, 20.5), 2.6, color, true, -1.0, true)
		"again":
			draw_arc(Vector2(16, 17), 10.0, -0.9, PI * 1.35, 26, color, 4.0, true)
			draw_colored_polygon(PackedVector2Array([Vector2(3.6, 11.6), Vector2(8.4, 1.6), Vector2(15.4, 10.4)]), color)
		"tip":
			draw_colored_polygon(PackedVector2Array([Vector2(17, 10), Vector2(31.5, 1.5), Vector2(31.5, 30.5), Vector2(17, 22)]), Color(fill, 0.6))
			_shape([Vector2(2, 12.4), Vector2(11, 12.4), Vector2(16, 8), Vector2(16, 24), Vector2(11, 19.6), Vector2(2, 19.6)], Color("d9503f"))
			_shape([Vector2(16, 8), Vector2(19, 8), Vector2(19, 24), Vector2(16, 24)], Color.WHITE)
			draw_line(Vector2(6, 12.6), Vector2(8.6, 12.6), color, 3.6, true)
	draw_set_transform(Vector2.ZERO)


## A head with a beanie and a mask.
func _burglar(at: Vector2, grow: float) -> void:
	var p := func(x: float, y: float) -> Vector2: return at + Vector2(x, y) * grow
	draw_circle(p.call(0, 17), 11.2 * grow, color, true, -1.0, true)
	draw_circle(p.call(0, 17), 9.0 * grow, fill, true, -1.0, true)
	var cap := PackedVector2Array()
	for i in 13:
		cap.append(p.call(cos(PI + PI * i / 12.0) * 11.4, 13.5 + sin(PI + PI * i / 12.0) * 9.6))
	draw_colored_polygon(cap, color)
	draw_circle(p.call(0, 3.6), 3.2 * grow, color, true, -1.0, true)
	draw_circle(p.call(0, 3.6), 1.5 * grow, fill, true, -1.0, true)
	draw_line(p.call(-9.6, 17.6), p.call(9.6, 17.6), color, 6.2 * grow, true)
	for s: float in [-1.0, 1.0]:
		draw_circle(p.call(s * 4.1, 17.6), 2.2 * grow, fill, true, -1.0, true)
	draw_arc(p.call(0, 20.4), 3.4 * grow, 0.45, PI - 0.45, 10, color, 1.7 * grow, true)


func _shape(points: Array, inside: Variant = null, has_edge := true) -> void:
	var shape := PackedVector2Array(points)
	draw_colored_polygon(shape, fill if inside == null else inside)
	if has_edge:
		shape.append(shape[0])
		draw_polyline(shape, color, 2.4, true)
		for at: Vector2 in points:
			draw_circle(at, 1.2, color, true, -1.0, true)


func _dot(at: Vector2, radius: float) -> void:
	draw_circle(at, radius, color, true, -1.0, true)
	draw_circle(at, radius - 2.3, fill, true, -1.0, true)


func _oval(at: Vector2, half: Vector2) -> void:
	for layer: Array in [[half, color], [half - Vector2(2.3, 2.1), fill]]:
		var points := PackedVector2Array()
		for i in 24:
			points.append(at + Vector2.from_angle(TAU * i / 24.0) * layer[0])
		draw_colored_polygon(points, layer[1])


func _star(at: Vector2, radius: float, paint_color: Color) -> void:
	var points := PackedVector2Array()
	for i in 10:
		points.append(at + Vector2.from_angle(-PI / 2.0 + TAU * i / 10.0) * radius * (1.0 if i % 2 == 0 else 0.5))
	draw_colored_polygon(points, paint_color)
