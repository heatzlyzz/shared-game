class_name CutPaper
extends StyleBox
## Paper and cardboard cut out by hand: a slightly crooked outline, a thick edge, a shadow, and maybe tape and ruled lines.
## Used for every panel and button, so that all screens look like they came out of the same case file.

const STEP := 46.0

var color := Color("f7ead0")
var edge := Color("8a6a3c")
var edge_width := 1.6
## How thick the cardboard looks at the bottom.
var lip := 0.0
## How far the outline strays from a straight line.
var wobble := 1.6
## Size of the cut corners.
var corner := 7.0
var shadow := 6.0
## Distance between ruled lines like in a notebook, 0 for none, and where they start.
var lines := 0.0
var lines_from := 40.0
## Strips of tape: "tl", "tr" or "top".
var tape: Array[String] = []
## Rings along the top, like a notepad.
var is_notepad := false
## Pushed down, for pressed buttons.
var is_down := false


static func make(fill: Color, sides := 16.0, ends := 10.0) -> CutPaper:
	var box := CutPaper.new()
	box.color = fill
	box.content_margin_left = sides
	box.content_margin_right = sides
	box.content_margin_top = ends
	box.content_margin_bottom = ends
	return box


func _draw(to: RID, rect: Rect2) -> void:
	if rect.size.x < 4.0 or rect.size.y < 4.0:
		return
	var face := rect
	face.size.y -= lip
	if is_down:
		face.position.y += lip * 0.7
	var shape := _outline(face)
	if shadow > 0.0:
		for i in 3:
			_fill(to, Transform2D(0.0, Vector2(0, lip + shadow * (0.4 + i * 0.3))) * _outline(face.grow(i * 1.2)), Color(0.04, 0.03, 0.1, 0.17))
	if lip > 0.0:
		var under := Transform2D(0.0, Vector2(0, rect.end.y - face.end.y)) * shape
		_fill(to, under, color.darkened(0.38))
		_line(to, under, edge.darkened(0.2), edge_width)
		# The side of the cardboard between the two outlines.
		RenderingServer.canvas_item_add_rect(to, Rect2(face.position.x + 1.0, face.end.y - corner - 1.0, face.size.x - 2.0, rect.end.y - face.end.y), color.darkened(0.38))
	_fill(to, shape, color)
	if lines > 0.0:
		var y := face.position.y + lines_from
		while y < face.end.y - 6.0:
			RenderingServer.canvas_item_add_line(to, Vector2(face.position.x + 5.0, y), Vector2(face.end.x - 5.0, y + 0.6), Color(0.35, 0.5, 0.75, 0.22), 1.0)
			y += lines
	# Light catches the upper edge.
	RenderingServer.canvas_item_add_line(to, face.position + Vector2(corner + 2.0, 3.0), Vector2(face.end.x - corner - 2.0, face.position.y + 3.0), Color(1, 1, 1, 0.35 if color.v > 0.6 else 0.13), 1.6, true)
	_line(to, shape, edge, edge_width)
	if is_notepad:
		_rings(to, face)
	for place in tape:
		_tape(to, face, place)


func _outline(rect: Rect2) -> PackedVector2Array:
	var points := PackedVector2Array()
	var corners := [rect.position, Vector2(rect.end.x, rect.position.y), rect.end, Vector2(rect.position.x, rect.end.y)]
	var cut := minf(corner, minf(rect.size.x, rect.size.y) * 0.3)
	for side in 4:
		var from: Vector2 = corners[side]
		var way: Vector2 = corners[(side + 1) % 4] - from
		var along := way.normalized()
		var count := maxi(1, roundi((way.length() - 2.0 * cut) / STEP))
		for i in count + 1:
			var at := from + along * lerpf(cut, way.length() - cut, float(i) / count)
			# The same every time it is drawn. Never outside the rectangle.
			var stray := absf(sin(side * 12.7 + i * 4.31 + count * 1.9)) * wobble
			points.append(at + along.orthogonal() * -stray)
	return points


func _fill(to: RID, points: PackedVector2Array, paint: Color) -> void:
	RenderingServer.canvas_item_add_polygon(to, points, PackedColorArray([paint]))


func _line(to: RID, points: PackedVector2Array, paint: Color, width: float) -> void:
	if width <= 0.0:
		return
	var closed := points.duplicate()
	closed.append(points[0])
	RenderingServer.canvas_item_add_polyline(to, closed, PackedColorArray([paint]), width, true)


func _rings(to: RID, face: Rect2) -> void:
	var count := maxi(3, roundi(face.size.x / 26.0))
	for i in count:
		var x := face.position.x + face.size.x * (i + 0.5) / count
		RenderingServer.canvas_item_add_circle(to, Vector2(x, face.position.y + 8.0), 3.4, Color(0.1, 0.08, 0.2, 0.75), true)
		RenderingServer.canvas_item_add_line(to, Vector2(x, face.position.y + 7.0), Vector2(x, face.position.y - 6.0), Color("5a5f78"), 4.2, true)
		RenderingServer.canvas_item_add_line(to, Vector2(x - 0.6, face.position.y + 6.0), Vector2(x - 0.6, face.position.y - 5.0), Color("c9d0e4"), 1.7, true)


func _tape(to: RID, face: Rect2, place: String) -> void:
	var at := {"tl": face.position + Vector2(16, 5), "tr": Vector2(face.end.x - 16, face.position.y + 5), "top": Vector2(face.get_center().x, face.position.y + 1)}[place] as Vector2
	var turn := {"tl": -0.62, "tr": 0.6, "top": -0.05}[place] as float
	var half := Vector2(31, 9.5)
	var strip := PackedVector2Array()
	for i in 5: # torn ends
		strip.append(Vector2(half.x + (2.5 if i % 2 else 0.0), lerpf(-half.y, half.y, i / 4.0)))
	for i in 5:
		strip.append(Vector2(-half.x - (2.5 if i % 2 else 0.0), lerpf(half.y, -half.y, i / 4.0)))
	_fill(to, Transform2D(turn, at + Vector2(0, 2)) * strip, Color(0.05, 0.03, 0.1, 0.2))
	_fill(to, Transform2D(turn, at) * strip, Color(1.0, 0.86, 0.5, 0.82))
	var shine := Transform2D(turn, at) * PackedVector2Array([Vector2(-half.x, -4), Vector2(half.x, -4)])
	RenderingServer.canvas_item_add_line(to, shine[0], shine[1], Color(1, 1, 1, 0.35), 3.0, true)
