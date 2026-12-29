class_name CutPaper
extends StyleBox
## Paper and cardboard cut out by hand: a slightly crooked outline, a thick edge, a shadow, and maybe tape and ruled lines.
## Used for every panel and button, so that all screens look like they came out of the same case file.
## Everything random in it comes from the size of the piece, so it looks the same every time.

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
## How many fibres and specks there are, 0 for clean paper.
var grain := 1.0
## Other sheets that stick out behind this one, as colors.
var behind: Array[Color] = []
## Thumbtacks: "tl", "tr" or "top" for one, "ends" for a small one at each end.
var pins: Array[String] = []
## The lower right corner is folded over this far.
var fold := 0.0
## Where a cup of coffee stood, as a part of the size. Outside of 0 to 1 there was none.
var stain := Vector2(-1, -1)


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
	for i in behind.size():
		var turn := (0.012 + 0.006 * i) * (1.0 if i % 2 == 0 else -1.0)
		var place := Transform2D(turn, face.get_center() + Vector2(2.0, 2.0 + i * 2.0)) * Transform2D(0.0, -face.get_center())
		_fill(to, Transform2D(0.0, Vector2(0, 4)) * (place * shape), Color(0.04, 0.03, 0.1, 0.2))
		_fill(to, place * shape, behind[i])
		_line(to, place * shape, edge, edge_width)
	if shadow > 0.0:
		for i in 3:
			_fill(to, Transform2D(0.0, Vector2(0, lip + shadow * (0.4 + i * 0.3))) * _outline(face.grow(i * 1.2)), Color(0.04, 0.03, 0.1, 0.17))
	if lip > 0.0:
		var under := Transform2D(0.0, Vector2(0, rect.end.y - face.end.y)) * shape
		_fill(to, under, color.darkened(0.38))
		_line(to, under, edge.darkened(0.2), edge_width)
		# The side of the cardboard between the two outlines.
		RenderingServer.canvas_item_add_rect(to, Rect2(face.position.x + 1.0, face.end.y - corner - 1.0, face.size.x - 2.0, rect.end.y - face.end.y), color.darkened(0.38))
		if lip >= 3.5:
			_waves(to, Vector2(face.position.x + corner + 3.0, face.end.y), Vector2(face.end.x - corner - 3.0, rect.end.y))
	_fill(to, shape, color)
	if grain > 0.0:
		_grain(to, face)
	if stain.x >= 0.0:
		_stain(to, face.position + face.size * stain)
	if lines > 0.0:
		var y := face.position.y + lines_from
		while y < face.end.y - 6.0:
			RenderingServer.canvas_item_add_line(to, Vector2(face.position.x + 5.0, y), Vector2(face.end.x - 5.0, y + 0.6), Color(0.35, 0.5, 0.75, 0.22), 1.0)
			y += lines
	# Light catches the upper edge.
	if color.a > 0.5:
		RenderingServer.canvas_item_add_line(to, face.position + Vector2(corner + 2.0, 3.0), Vector2(face.end.x - corner - 2.0, face.position.y + 3.0), Color(1, 1, 1, 0.35 if color.v > 0.6 else 0.13), 1.6, true)
	_line(to, shape, edge, edge_width)
	if fold > 0.0:
		_fold(to, face.end)
	if is_notepad:
		_rings(to, face)
	for place in tape:
		_tape(to, face, place)
	for place in pins:
		_pin(to, face, place)


func _outline(rect: Rect2) -> PackedVector2Array:
	var points := PackedVector2Array()
	var corners := [rect.position, Vector2(rect.end.x, rect.position.y), rect.end, Vector2(rect.position.x, rect.end.y)]
	var most := minf(corner, minf(rect.size.x, rect.size.y) * 0.3)
	var cuts: Array[float] = []
	for i in 4: # no two corners are cut alike
		cuts.append(most * (0.72 + 0.28 * sin(i * 2.4 + rect.size.x * 0.07)))
	for side in 4:
		var cut := cuts[side]
		var from: Vector2 = corners[side]
		var way: Vector2 = corners[(side + 1) % 4] - from
		var along := way.normalized()
		var count := maxi(1, roundi((way.length() - cut - cuts[(side + 1) % 4]) / STEP))
		for i in count + 1:
			var at := from + along * lerpf(cut, way.length() - cuts[(side + 1) % 4], float(i) / count)
			# The same every time it is drawn. Never outside the rectangle.
			var stray := absf(sin(side * 12.7 + i * 4.31 + count * 1.9)) * wobble
			if i == 0 or i == count: # further than the cut corner, and the outline crosses itself and is not filled
				stray = minf(stray, cuts[(side + int(i == count)) % 4] * 0.5)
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


## Short fibres in cardboard, a few specks in paper.
func _grain(to: RID, face: Rect2) -> void:
	var random := RandomNumberGenerator.new()
	random.seed = int(face.size.x) * 31 + int(face.size.y)
	var is_board := lip > 0.0
	var points := PackedVector2Array()
	var paints := PackedColorArray()
	for i in clampi(int(face.size.x * face.size.y / (420.0 if is_board else 1500.0) * grain), 3, 170):
		var at := face.position + Vector2(random.randf_range(0.03, 0.97), random.randf_range(0.08, 0.92)) * face.size
		var long := random.randf_range(1.5, 6.0) if is_board else random.randf_range(1.0, 4.0)
		long = minf(long, face.end.x - corner - at.x)
		if long < 1.0:
			continue
		points.append_array([at, at + Vector2(long, 0).rotated(random.randf_range(-0.9, 0.9) if is_board else 0.0)])
		paints.append(Color(color.darkened(0.55), random.randf_range(0.07, 0.2)) if i % 3 else Color(1, 1, 1, random.randf_range(0.06, 0.2)))
	if points.size() > 1:
		RenderingServer.canvas_item_add_multiline(to, points, paints, 1.2, true)


## The waves inside cardboard, seen from the side.
func _waves(to: RID, from: Vector2, until: Vector2) -> void:
	var points := PackedVector2Array()
	var x := from.x
	while x < until.x - 4.0:
		points.append_array([Vector2(x, until.y - 2.0), Vector2(x + 2.6, from.y + 1.6)])
		x += 5.2
	if points.size() > 1:
		RenderingServer.canvas_item_add_multiline(to, points, PackedColorArray([Color(color.lightened(0.1), 0.42)]), 1.3, true)


func _fold(to: RID, end: Vector2) -> void:
	var a := end - Vector2(fold, 0)
	var b := end - Vector2(0, fold)
	_fill(to, PackedVector2Array([a + Vector2(0, 1), end + Vector2(1, 1), b + Vector2(1, 0)]), Color(0.1, 0.08, 0.2, 0.5))
	var flap := PackedVector2Array([a, b, end - Vector2(fold, fold) * 0.93])
	_fill(to, flap, color.darkened(0.13))
	_line(to, flap, edge, edge_width)


func _stain(to: RID, at: Vector2) -> void:
	for ring: Array in [[25.0, 0.5, 5.4, 3.2, 0.2], [23.5, 2.0, 3.6, 1.6, 0.14], [27.0, 4.0, 1.4, 1.4, 0.16]]:
		var points := PackedVector2Array()
		for i in 25:
			points.append(at + Vector2.from_angle(ring[1] + ring[2] * i / 24.0) * (ring[0] + sin(i * 1.7) * 0.5))
		RenderingServer.canvas_item_add_polyline(to, points, PackedColorArray([Color(0.55, 0.32, 0.12, ring[4])]), ring[3], true)


func _pin(to: RID, face: Rect2, place: String) -> void:
	if place == "ends":
		for s: float in [-1.0, 1.0]:
			var at := Vector2(face.get_center().x + s * (face.size.x / 2.0 - 15.0), face.position.y + 13.0 + s)
			RenderingServer.canvas_item_add_circle(to, at + Vector2(2, 3.4), 5.4, Color(0.05, 0.03, 0.1, 0.3), true)
			var paint := Color("e0523f") if s < 0.0 else Color("3f7fd0")
			RenderingServer.canvas_item_add_circle(to, at, 5.6, paint.darkened(0.45), true)
			RenderingServer.canvas_item_add_circle(to, at + Vector2(-0.4, -0.9), 4.5, paint, true)
			RenderingServer.canvas_item_add_circle(to, at + Vector2(-1.4, -2.2), 1.7, Color(1, 1, 1, 0.65), true)
		return
	var tip := {"tl": face.position + Vector2(15, 12), "tr": Vector2(face.end.x - 15, face.position.y + 12), "top": Vector2(face.get_center().x, face.position.y + 9)}[place] as Vector2
	RenderingServer.canvas_item_add_circle(to, tip + Vector2(3, 5), 6.6, Color(0.05, 0.03, 0.1, 0.3), true)
	RenderingServer.canvas_item_add_circle(to, tip, 7.2, Color("8f2418"), true)
	RenderingServer.canvas_item_add_circle(to, tip + Vector2(-0.6, -1.2), 6.0, Color("ff6a55"), true)
	RenderingServer.canvas_item_add_circle(to, tip + Vector2(-1.0, -2.0), 3.6, Color("ff8d7a"), true)
	RenderingServer.canvas_item_add_circle(to, tip + Vector2(-2.4, -3.4), 1.4, Color(1, 1, 1, 0.8), true)
